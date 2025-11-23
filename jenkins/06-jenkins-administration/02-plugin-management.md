# 插件管理

> 管理 Jenkins 插件，扩展 Jenkins 功能

## 插件基础

### 什么是插件？

Jenkins 插件（Plugin）扩展 Jenkins 的功能：
- 版本控制系统集成（Git、SVN）
- 构建工具支持（Maven、Gradle）
- 通知系统（Email、Slack）
- 云服务集成（Docker、Kubernetes）
- Pipeline 功能扩展

### 插件目录

```bash
/var/jenkins_home/plugins/
├── git.jpi                    # 插件包
├── git/                       # 解压后的插件
│   ├── META-INF/
│   ├── WEB-INF/
│   └── *.class
├── workflow-aggregator.jpi
├── workflow-aggregator/
└── ...
```

## 插件安装

### 方式 1：在线安装

**Manage Jenkins → Manage Plugins → Available**

1. 搜索插件名称
2. 勾选插件
3. 点击 "Install without restart" 或 "Download now and install after restart"

### 方式 2：上传安装

**Manage Jenkins → Manage Plugins → Advanced**

1. 下载插件 `.hpi` 或 `.jpi` 文件
2. 上传文件
3. 重启 Jenkins

### 方式 3：手动安装

```bash
# 下载插件
cd /var/jenkins_home/plugins/
wget https://updates.jenkins.io/download/plugins/git/latest/git.hpi

# 重启 Tomcat
/opt/tomcat/bin/shutdown.sh
/opt/tomcat/bin/startup.sh
```

### 方式 4：Jenkins CLI

```bash
java -jar jenkins-cli.jar -s http://localhost:8080/jenkins/ \\
    -auth admin:password \\
    install-plugin git

java -jar jenkins-cli.jar -s http://localhost:8080/jenkins/ \\
    -auth admin:password \\
    safe-restart
```

## 必备插件

### 核心插件

1. **Git Plugin** - Git 集成
2. **Pipeline** - Pipeline 支持
3. **Credentials Binding** - 凭证绑定
4. **Email Extension** - 增强邮件通知
5. **Workspace Cleanup** - 工作空间清理

### Pipeline 相关

1. **Pipeline: Stage View** - 可视化 Stage
2. **Blue Ocean** - 现代化 UI
3. **Pipeline Utility Steps** - 实用步骤
4. **Pipeline: Multibranch** - 多分支 Pipeline
5. **Pipeline: GitHub Groovy Libraries** - 共享库

### 构建工具

1. **Maven Integration** - Maven 支持
2. **Gradle** - Gradle 支持
3. **NodeJS** - Node.js 支持
4. **Ant** - Ant 支持

### Docker 相关

1. **Docker Pipeline** - Docker 集成
2. **Docker** - Docker 支持
3. **Kubernetes** - K8s 集成
4. **Kubernetes CLI** - kubectl 命令

### 版本控制

1. **Git** - Git 支持
2. **GitHub** - GitHub 集成
3. **GitLab** - GitLab 集成
4. **Bitbucket** - Bitbucket 集成

### 通知和报告

1. **Email Extension** - 邮件通知
2. **Slack Notification** - Slack 通知
3. **HTML Publisher** - HTML 报告
4. **JUnit** - 测试报告
5. **Cobertura** - 代码覆盖率

### 安全和凭证

1. **Credentials** - 凭证管理
2. **Credentials Binding** - 凭证绑定
3. **LDAP** - LDAP 认证
4. **Role-based Authorization Strategy** - 基于角色的授权

### 实用工具

1. **Timestamper** - 时间戳
2. **AnsiColor** - 彩色输出
3. **Build Timeout** - 构建超时
4. **Config File Provider** - 配置文件管理
5. **SSH Agent** - SSH 密钥

## 插件更新

### 检查更新

**Manage Jenkins → Manage Plugins → Updates**

- 查看可更新的插件
- 选择要更新的插件
- 点击 "Download now and install after restart"

### 自动更新

不推荐在生产环境！

**Manage Jenkins → Manage Plugins → Advanced**

- 勾选 "Check now" 按钮检查更新

### 更新策略

**最佳实践**：
1. **测试环境先更新** - 验证兼容性
2. **备份** - 更新前备份 Jenkins
3. **阅读变更日志** - 了解新功能和破坏性更改
4. **分批更新** - 不要一次更新所有插件

## 插件依赖

### 查看依赖

**Manage Jenkins → Manage Plugins → Installed**

点击插件名称查看：
- 依赖哪些插件
- 被哪些插件依赖

### 依赖问题

**场景：卸载插件时**

```
Cannot uninstall plugin A because:
- Plugin B depends on it
- Plugin C depends on it
```

**解决**：
1. 先卸载依赖它的插件
2. 或者保留该插件

## 插件配置

### 全局配置

**Manage Jenkins → Configure System**

插件添加的配置项会出现在这里。

例如：
- Git 配置（Git Plugin）
- Docker 配置（Docker Plugin）
- Kubernetes 配置（Kubernetes Plugin）

### Job 配置

插件提供的功能在 Job 配置中使用。

例如：
- 构建步骤
- 构建后操作
- 触发器

## 故障排查

### 问题 1：插件安装失败

**症状**：
```
Failed to install plugin
```

**解决**：
1. 检查网络连接
2. 检查更新站点 URL
3. 手动下载并上传安装

### 问题 2：插件依赖冲突

**症状**：
```
Plugin A requires plugin B version >= 2.0
But version 1.5 is installed
```

**解决**：
1. 更新依赖插件
2. 或者降级主插件

### 问题 3：插件导致 Jenkins 启动失败

**症状**：
Jenkins 无法启动，日志显示插件错误

**解决**：
```bash
# 禁用问题插件
cd /var/jenkins_home/plugins/
mv problematic-plugin.jpi problematic-plugin.jpi.disabled

# 重启 Jenkins
/opt/tomcat/bin/shutdown.sh
/opt/tomcat/bin/startup.sh
```

### 问题 4：插件版本不兼容

**症状**：
更新插件后功能异常

**解决**：
```bash
# 恢复旧版本插件
cd /var/jenkins_home/plugins/
rm plugin-name.jpi
cp backup/plugin-name.jpi ./

# 重启 Jenkins
```

## 插件开发

### 简单插件示例

如果你想开发自己的插件：

**pom.xml**:
```xml
<project>
    <parent>
        <groupId>org.jenkins-ci.plugins</groupId>
        <artifactId>plugin</artifactId>
        <version>4.40</version>
    </parent>
    
    <artifactId>my-plugin</artifactId>
    <version>1.0-SNAPSHOT</version>
    <packaging>hpi</packaging>
    
    <name>My Jenkins Plugin</name>
</project>
```

**HelloWorldBuilder.java**:
```java
public class HelloWorldBuilder extends Builder {
    private final String name;
    
    @DataBoundConstructor
    public HelloWorldBuilder(String name) {
        this.name = name;
    }
    
    @Override
    public boolean perform(AbstractBuild build, Launcher launcher, BuildListener listener) {
        listener.getLogger().println("Hello, " + name + "!");
        return true;
    }
}
```

## 更新站点

### 默认更新站点

```
https://updates.jenkins.io/update-center.json
```

### 配置镜像站点

**Manage Jenkins → Manage Plugins → Advanced**

**中国镜像**：
```
https://mirrors.tuna.tsinghua.edu.cn/jenkins/updates/update-center.json
```

### 离线更新

如果没有互联网连接：

1. 下载更新中心 JSON
```bash
wget https://updates.jenkins.io/update-center.json
```

2. 修改更新站点 URL
```
file:///path/to/update-center.json
```

## 常用插件推荐

### 开发团队

- Git
- GitHub
- Pipeline
- Blue Ocean
- Docker Pipeline
- Kubernetes
- Slack Notification

### 运维团队

- SSH Agent
- Ansible
- Configuration as Code
- Job DSL
- Monitoring
- Metrics

### 测试团队

- JUnit
- HTML Publisher
- Cobertura
- Performance Plugin
- Test Results Analyzer

## 脚本管理

### 列出所有插件

```groovy
Jenkins.instance.pluginManager.plugins.each {
    println "${it.shortName}: ${it.version}"
}
```

### 检查插件状态

```groovy
Jenkins.instance.pluginManager.plugins.each {
    println "${it.shortName}: enabled=${it.enabled}, active=${it.active}"
}
```

### 批量禁用插件

```groovy
def pluginsToDisable = ['plugin1', 'plugin2']

Jenkins.instance.pluginManager.plugins.each {
    if (it.shortName in pluginsToDisable) {
        it.disable()
        println "Disabled ${it.shortName}"
    }
}

// 需要重启
```

## 小结

插件管理的关键点：

1. **安装方式**: 在线、上传、手动、CLI
2. **必备插件**: Git、Pipeline、Docker、Credentials
3. **更新策略**: 测试后更新，备份第一
4. **依赖管理**: 理解插件依赖关系
5. **故障排查**: 常见问题和解决方法

**最佳实践**：
- 只安装必要的插件
- 定期更新（但不要自动更新）
- 测试环境验证
- 备份后再更新
- 记录插件列表

**下一步**：[安全配置 →](./03-security-configuration.md)
