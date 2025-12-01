# 第 6 章：附录与实用脚本库

本章提供了一组经过验证的脚本和模板，你可以直接复制粘贴使用。这些工具将极大地提高你的运维效率。

## 1. Jenkins Script Console 脚本 (Groovy)

**使用方法**: 登录 Jenkins -> `Manage Jenkins` -> `Script Console` -> 粘贴代码 -> 点击 `Run`。

### 1.1 批量打印节点状态
快速查看哪些节点离线，以及离线原因。

```groovy
println "节点状态检查："
jenkins.model.Jenkins.instance.nodes.each { node ->
    def computer = node.toComputer()
    def status = computer.offline ? "OFFLINE (${computer.offlineCauseReason})" : "ONLINE"
    println "${node.nodeName}: ${status}"
}
```

### 1.2 强制清理构建队列
当大量任务卡在队列中无法取消时使用。

```groovy
def q = jenkins.model.Jenkins.instance.queue
def items = q.items
println "正在清理 ${items.length} 个队列任务..."
q.clear()
println "队列已清空。"
```

### 1.3 打印系统信息
快速获取 Master 的环境信息，用于填写工单或排查问题。

```groovy
println "Jenkins Version: ${jenkins.model.Jenkins.instance.version}"
println "Java Version: ${System.getProperty('java.version')}"
println "Java Home: ${System.getProperty('java.home')}"
println "OS: ${System.getProperty('os.name')} ${System.getProperty('os.arch')} ${System.getProperty('os.version')}"
println "User: ${System.getProperty('user.name')}"
println "User Home: ${System.getProperty('user.home')}"
```

## 2. Linux 运维脚本 (Shell)

**使用方法**: 保存为 `.sh` 文件，赋予执行权限 (`chmod +x`)，配合 crontab 使用。

### 2.1 静态节点磁盘清理 (Docker & Workspace)
此脚本应部署在**静态节点**上，定期运行（如每周日）。

```bash
#!/bin/bash
# cleanup_node.sh
# 警告：此脚本会删除未使用的 Docker 镜像和容器，以及旧的 Workspace。

LOG_FILE="/var/log/jenkins_cleanup.log"

echo "Starting cleanup at $(date)" >> $LOG_FILE

# 1. 清理 Docker (删除停止的容器、未使用的网络、悬空的镜像)
# 注意：如果你有手动停止但想保留的容器，请不要加 -a
echo "Pruning Docker system..." >> $LOG_FILE
docker system prune -f >> $LOG_FILE 2>&1

# 2. 清理超过 7 天未修改的 Workspace 目录
# 假设 Workspace 路径为 /home/jenkins/workspace
WORKSPACE_DIR="/home/jenkins/workspace"
if [ -d "$WORKSPACE_DIR" ]; then
    echo "Cleaning old workspaces in $WORKSPACE_DIR..." >> $LOG_FILE
    # 查找并删除 7 天前修改过的目录
    find "$WORKSPACE_DIR" -maxdepth 1 -type d -mtime +7 -exec rm -rf {} \; >> $LOG_FILE 2>&1
else
    echo "Workspace directory not found: $WORKSPACE_DIR" >> $LOG_FILE
fi

echo "Cleanup finished at $(date)" >> $LOG_FILE
echo "----------------------------------------" >> $LOG_FILE
```

### 2.2 检查 Master 磁盘并告警
简单的磁盘监控脚本，如果磁盘使用率超过 85% 则发送邮件（需配置 mail 命令）。

```bash
#!/bin/bash
# check_disk.sh
THRESHOLD=85
PARTITION="/var/lib/jenkins" # 或者是 /
CURRENT=$(df -h "$PARTITION" | grep / | awk '{ print $5 }' | sed 's/%//g')

if [ "$CURRENT" -gt "$THRESHOLD" ]; then
    echo "CRITICAL: Jenkins Disk Usage is at ${CURRENT}% on ${HOSTNAME}" | mail -s "Jenkins Disk Alert" admin@example.com
fi
```

## 3. Jenkinsfile 模板 (Scripted Pipeline)

这是符合你们架构（Scripted Pipeline + Docker Agent）的标准模板。

```groovy
node('static-node-label') { // 1. 分配静态节点
    def dockerImage = 'maven:3.8-openjdk-11'
    
    try {
        stage('Prepare') {
            // 清理工作区，避免旧文件干扰
            cleanWs()
            checkout scm
        }

        // 2. 启动容器
        docker.image(dockerImage).inside('-v /home/jenkins/.m2:/root/.m2') { 
            stage('Build') {
                sh 'mvn clean package -DskipTests'
            }
            
            stage('Test') {
                sh 'mvn test'
            }
        }
        
        stage('Deploy') {
            // 部署步骤通常在容器外或另一个专门的容器中执行
            sh './deploy.sh'
        }
        
        currentBuild.result = 'SUCCESS'
        
    } catch (Exception e) {
        currentBuild.result = 'FAILURE'
        echo "Build failed: ${e.message}"
        // 发送失败通知
        // mail to: 'team@example.com', subject: "Failed: ${env.JOB_NAME}", body: "Check console: ${env.BUILD_URL}"
        throw e
    } finally {
        stage('Cleanup') {
            // 总是清理，保持环境整洁
            cleanWs()
        }
    }
}
```

## 4. 监控检查清单 (Monitoring Checklist)

如果你要建立监控系统（如 Prometheus + Grafana），请重点关注以下指标：

| 组件 | 指标 | 阈值建议 | 说明 |
| :--- | :--- | :--- | :--- |
| **Master** | Heap Memory Usage | > 85% | 堆内存即将耗尽，可能导致 OOM |
| **Master** | CPU Load | > 80% | 负载过高，可能导致 UI 卡顿 |
| **Master** | Queue Length | > 10 (持续) | 任务积压，说明节点资源不足 |
| **Master** | Disk Space ($JENKINS_HOME) | > 90% | **致命风险**，必须立即处理 |
| **Node** | Status (Offline/Online) | Offline | 节点掉线，需告警 |
| **Node** | Disk Space | > 90% | 导致无法拉取镜像或创建 Workspace |
| **Tomcat** | Thread Count | > 200 | 并发请求过多 |

## 5. 推荐阅读资源

*   **Jenkins 官方文档**: [https://www.jenkins.io/doc/](https://www.jenkins.io/doc/)
*   **Jenkins Pipeline 语法参考**: [https://www.jenkins.io/doc/book/pipeline/syntax/](https://www.jenkins.io/doc/book/pipeline/syntax/)
*   **Groovy 语言文档**: [http://groovy-lang.org/documentation.html](http://groovy-lang.org/documentation.html)
