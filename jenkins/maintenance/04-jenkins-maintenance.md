# 第 4 章：Jenkins 日常维护与操作详解

本章详细介绍 Jenkins 管理员必须掌握的核心维护技能。Jenkins 不是“安装后不管”的软件，它需要定期的呵护才能保持稳定。

## 1. 备份与恢复 (Backup & Restore)

**黄金法则**：没有备份，就不要做任何升级或配置变更。

### 1.1 备份什么？
Jenkins 的所有状态都存储在 `$JENKINS_HOME` 目录下。
*   **核心配置**: `config.xml` (主配置), `*.xml` (其他全局配置)。
*   **任务配置**: `jobs/<job_name>/config.xml`。
*   **用户数据**: `users/`。
*   **插件**: `plugins/` (虽然可以重新下载，但备份能保证版本一致)。
*   **凭据**: `credentials.xml` 和 `secrets/` (丢失 `secrets` 目录会导致所有加密凭据无法解密！)。
*   **构建历史**: `jobs/<job_name>/builds/` (通常体积巨大，可选择性备份)。

### 1.2 备份策略
由于你们使用 Tomcat 部署，Jenkins 只是一个 WAR 包，数据与程序是分离的。

#### 方案 A：冷备份（最安全，需停机）
适用于月度维护或重大升级前。
```bash
# 1. 停止 Tomcat
sudo systemctl stop tomcat

# 2. 打包 JENKINS_HOME (排除构建历史以减小体积)
# 假设 JENKINS_HOME 为 /var/lib/jenkins
tar --exclude='jobs/*/builds/*' \
    --exclude='jobs/*/workspace' \
    -czf /backup/jenkins_config_$(date +%F).tar.gz \
    -C /var/lib/jenkins .

# 3. 启动 Tomcat
sudo systemctl start tomcat
```

#### 方案 B：热备份（使用 ThinBackup 插件）
推荐安装 **ThinBackup** 插件。
*   **配置**: `Manage Jenkins` -> `ThinBackup` -> `Settings`。
*   **设置**:
    *   Backup directory: `/backup/jenkins` (确保 jenkins 用户有写权限)。
    *   Backup schedule: `0 2 * * *` (每天凌晨 2 点)。
    *   Check "Backup build results" (如果磁盘够大)。
    *   Check "Backup 'next build number'" (防止构建号回退)。

### 1.3 恢复流程
1.  **停止服务**: `sudo systemctl stop tomcat`。
2.  **清理旧数据**: `rm -rf $JENKINS_HOME/*` (建议先 mv 备份)。
3.  **解压备份**: `tar -xzf /backup/jenkins_config_xxxx.tar.gz -C $JENKINS_HOME`。
4.  **修复权限**: `chown -R jenkins:jenkins $JENKINS_HOME` (**这一步至关重要**)。
5.  **启动服务**: `sudo systemctl start tomcat`。

## 2. 升级流程 (Upgrade Procedure)

Jenkins 社区发布非常频繁（LTS 版本通常每月一个小版本）。

### 2.1 升级前的准备
1.  **阅读 Changelog**: 重点关注 "Security Fixes" 和 "Breaking Changes"。
2.  **检查插件兼容性**: 在 `Manage Jenkins` -> `Manage Plugins` 页面，如果有红色警告提示插件与新版本不兼容，先解决插件问题。
3.  **全量备份**: 执行上述的冷备份。

### 2.2 WAR 包升级步骤 (Tomcat 环境)
1.  **下载新版 WAR**:
    ```bash
    wget https://get.jenkins.io/war-stable/latest/jenkins.war
    ```
2.  **停止 Tomcat**:
    ```bash
    sudo systemctl stop tomcat
    ```
3.  **替换 WAR 包**:
    ```bash
    # 备份旧 WAR
    mv /usr/local/tomcat/webapps/jenkins.war /usr/local/tomcat/webapps/jenkins.war.bak
    
    # 移除解压目录 (Tomcat 会自动重新解压)
    rm -rf /usr/local/tomcat/webapps/jenkins
    
    # 放置新 WAR
    cp ./jenkins.war /usr/local/tomcat/webapps/
    ```
4.  **启动 Tomcat**:
    ```bash
    sudo systemctl start tomcat
    ```
5.  **验证**: 观察 `catalina.out` 日志，直到看到 `Jenkins is fully up and running`。

## 3. 插件管理 (Plugin Management)

插件是 Jenkins 的双刃剑：提供了功能，也带来了不稳定性。

### 3.1 安装原则
*   **最小化原则**: 不需要用的插件不要装。
*   **LTS 原则**: 尽量使用社区维护活跃的插件，避免使用多年未更新的插件。

### 3.2 插件升级
*   **不要点击 "Select All"**: 永远不要一次性升级所有插件。
*   **分批升级**: 每次只升级 3-5 个插件，优先升级核心插件（如 Git, Pipeline, Credentials）。
*   **依赖关系**: Jenkins 会自动处理依赖，但有时会失败。如果升级后启动失败，检查日志中的 `DependencyError`。

### 3.3 纠错：插件导致无法启动
如果安装了坏插件导致 Jenkins 启动崩溃：
1.  进入 `$JENKINS_HOME/plugins`。
2.  找到对应插件的 `.jpi` 文件和目录。
3.  创建一个空文件 `<plugin-name>.jpi.disabled`。
4.  重启 Jenkins。

## 4. 凭据管理 (Credentials)

### 4.1 安全最佳实践
*   **Scope**: 尽量使用 "System" 级别存储仅供 Master 使用的凭据，使用 "Global" 存储 Job 需要的凭据。
*   **Masking**: Jenkins 会自动在日志中将凭据内容替换为 `****`。但不要试图通过 `echo` 打印凭据变量来调试，Jenkins 可能会漏掉某些变体。
*   **定期轮换**: 配合公司安全策略，定期更新 SSH Key 和 Token。

### 4.2 在 Pipeline 中使用
```groovy
// 错误做法：硬编码
sh 'docker login -u myuser -p mypassword'

// 正确做法：withCredentials
withCredentials([usernamePassword(credentialsId: 'docker-hub-creds', usernameVariable: 'USER', passwordVariable: 'PASS')]) {
    sh 'docker login -u $USER -p $PASS'
}
```

## 5. 磁盘清理与垃圾回收 (Housekeeping)

### 5.1 自动丢弃旧构建
每个 Job 都应该配置 "Discard old builds"（丢弃旧构建）。
*   **策略**: 保留最近 10-20 个构建，或保留最近 7 天的构建。
*   **Pipeline 写法**:
    ```groovy
    options {
        buildDiscarder(logRotator(numToKeepStr: '20'))
    }
    ```

### 5.2 Workspace 清理
Workspace 不会自动清理，会无限增长。
*   **Pipeline 结束时清理**:
    ```groovy
    post {
        always {
            cleanWs() // 需要 Workspace Cleanup Plugin
        }
    }
    ```
*   **定期清理脚本**: 见第 3 章的运维脚本。

## 6. 安全加固 (Security Hardening)

*   **禁止匿名访问**: 确保 `Configure Global Security` 中，`Authorization` 策略不是 "Anyone can do anything"。
*   **Agent 到 Master 的安全**: 确保 JNLP 端口（50000）不暴露给公网，只允许内网 Agent 连接。
*   **脚本审批 (Script Approval)**: 非管理员用户编写的 Groovy 脚本（如在 Pipeline 中使用 `new File()`）需要管理员在 `Manage Jenkins` -> `In-process Script Approval` 中批准。不要盲目批准！

下一章，我们将进入最实用的部分：常见报错与故障排查指南。
