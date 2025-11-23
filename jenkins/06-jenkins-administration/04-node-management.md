# 节点管理

> 配置和管理 Jenkins 构建节点（Agent）

## Master-Agent 架构

### 为什么需要 Agent？

**问题**：
- Master 资源有限
- 不同项目需要不同环境
- 需要在不同操作系统上构建

**解决方案**：
- Master：调度、管理、UI
- Agent：执行实际构建

### 架构图

```
                   Jenkins Master
                   (调度和管理)
                        |
        +---------------+---------------+
        |               |               |
    Agent 1         Agent 2         Agent 3
    (Linux)         (Windows)       (macOS)
```

## 添加构建节点

### 方式 1：通过 SSH（推荐）

**适用于**：Linux/Unix Agent

**Manage Jenkins → Manage Nodes and Clouds → New Node**

**配置**：
```
Name: linux-agent-1
Description: Ubuntu 20.04 build agent
Number of executors: 2
Remote root directory: /home/jenkins
Labels: linux ubuntu maven
Usage: Use this node as much as possible

Launch method: Launch agents via SSH
Host: 192.168.1.100
Credentials: jenkins-ssh-key
Host Key Verification Strategy: Known hosts file
```

**准备 Agent 机器**：
```bash
# 创建 jenkins 用户
sudo useradd -m -s /bin/bash jenkins

# 设置密码或配置 SSH 密钥
sudo mkdir -p /home/jenkins/.ssh
sudo vi /home/jenkins/.ssh/authorized_keys
# 粘贴 Master 的公钥

sudo chown -R jenkins:jenkins /home/jenkins/.ssh
sudo chmod 700 /home/jenkins/.ssh
sudo chmod 600 /home/jenkins/.ssh/authorized_keys

# 安装 Java
sudo apt-get update
sudo apt-get install -y openjdk-11-jdk

# 测试连接
ssh jenkins@192.168.1.100 'java -version'
```

### 方式 2：通过 JNLP

**适用于**：Windows Agent，或无法使用 SSH

**Master 配置**：
```
Launch method: Launch agent by connecting it to the master
```

**Agent 机器操作**：
1. 下载 `agent.jar`：
   ```
   http://jenkins-master:8080/jenkins/jnlpJars/agent.jar
   ```

2. 运行 Agent：
   ```bash
   java -jar agent.jar \
       -jnlpUrl http://jenkins-master:8080/jenkins/computer/agent1/jenkins-agent.jnlp \
       -secret YOUR_SECRET \
       -workDir /home/jenkins
   ```

### 方式 3：作为 Windows 服务

**Windows Agent 配置**：

1. 在 Master 上配置节点（Launch method: JNLP）

2. 在 Agent 机器上：
   ```powershell
   # 下载 agent.jar
   Invoke-WebRequest -Uri "http://jenkins-master:8080/jenkins/jnlpJars/agent.jar" -OutFile "agent.jar"
   
   # 安装为服务
   java -jar agent.jar \
       -jnlpUrl http://jenkins-master:8080/jenkins/computer/windows-agent-1/jenkins-agent.jnlp \
       -secret YOUR_SECRET \
       install
   
   # 启动服务
   net start jenkinsslave
   ```

## 节点配置

### 基本配置

**Name（名称）**：
```
linux-builder-1
```

**Description（描述）**：
```
Ubuntu 20.04, 8GB RAM, 4 CPU cores
Purpose: Java/Maven builds
```

**Number of executors（执行器数量）**：
```
2  # 根据 CPU 核心数决定，通常是核心数的 1-2 倍
```

**Remote root directory（远程工作目录）**：
```
/home/jenkins  # Agent 的工作目录
```

**Labels（标签）**：
```
linux ubuntu java11 maven docker
```

**Usage（使用策略）**：
- **Use this node as much as possible**：尽可能使用（默认）
- **Only build jobs with label expressions matching this node**：只运行匹配标签的 Job

### 环境变量

**Node Properties → Environment variables**：

```
JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
MAVEN_HOME=/opt/maven
NODE_ENV=production
```

### 工具位置

**Node Properties → Tool Locations**：

指定该节点上工具的特定位置：
```
JDK: JDK11 → /usr/lib/jvm/java-11-openjdk-amd64
Maven: Maven3.8 → /opt/maven
Git: Default → /usr/bin/git
```

## 节点标签

### 什么是标签？

标签用于将 Job 分配到特定节点。

**示例标签**：
```
linux, ubuntu, ubuntu20.04
windows, windows10
java8, java11, java17
maven, gradle, npm
docker, kubernetes
gpu, high-memory, ssd
```

### 在 Pipeline 中使用标签

```groovy
// 在 linux 节点上运行
node('linux') {
    stage('Build') {
        sh 'mvn clean package'
    }
}

// 在有 docker 标签的节点上运行
node('docker') {
    stage('Build Docker Image') {
        sh 'docker build -t myapp .'
    }
}

// 多个标签（AND）
node('linux && docker') {
    stage('Build on Linux with Docker') {
        sh 'docker build -t myapp .'
    }
}

// 多个标签（OR）
node('linux || ubuntu') {
    stage('Build on Linux or Ubuntu') {
        sh 'make build'
    }
}
```

### 标签表达式

**支持的操作符**：
- `&&`：AND
- `||`：OR
- `!`：NOT
- `()`：分组

**示例**：
```groovy
// Linux 节点且有 Docker
node('linux && docker') { }

// Linux 或 macOS
node('linux || macos') { }

// 有 Java 但没有 Docker
node('java && !docker') { }

// 复杂表达式
node('(linux || ubuntu) && docker && !gpu') { }
```

## 节点监控

### 查看节点状态

**Manage Jenkins → Manage Nodes and Clouds**

**节点状态**：
- ✓ **Online**：在线可用
- ✗ **Offline**：离线不可用
- ⚠️ **Temporarily Offline**：临时离线
- 🔧 **Idle**：空闲

### 节点信息

点击节点查看：
- 系统信息（OS、架构、Java 版本）
- 磁盘空间
- 响应时间
- 构建历史
- 负载统计

### 监控脚本

**Script Console**：
```groovy
import jenkins.model.Jenkins

Jenkins.instance.computers.each { computer ->
    println """
    Node: ${computer.name}
    Offline: ${computer.offline}
    Idle: ${computer.idle}
    Executors: ${computer.numExecutors}
    Busy Executors: ${computer.countBusy()}
    Disk Space: ${computer.getChannel()?.call(new hudson.node_monitors.DiskSpaceMonitor.DiskSpace.GetDiskSpace())}
    """
}
```

## 节点维护

### 临时下线

**原因**：
- 系统维护
- 软件更新
- 硬件问题

**操作**：
1. 点击节点
2. **Mark this node temporarily offline**
3. 输入原因（可选）

**Pipeline 行为**：
- 正在运行的构建继续
- 新构建不会分配到该节点

### 断开连接

**强制断开**：
1. 点击节点
2. **Disconnect**

**区别**：
- Temporarily offline：节点正常，但不接受新构建
- Disconnect：断开连接，终止所有构建

### 重新连接

**在线节点**：
1. 点击节点
2. **Bring this node back online**

**离线节点**：
1. 点击节点
2. **Launch agent**

## 云节点

### Docker Cloud

**需要插件**: Docker Plugin

**Manage Jenkins → Manage Nodes and Clouds → Configure Clouds**

**配置**：
```
Name: docker-cloud
Docker Host URI: unix:///var/run/docker.sock
Enabled: ✓

Docker Template:
  Labels: docker-agent
  Docker Image: jenkins/inbound-agent:latest
  Connect method: Attach Docker container
  User: jenkins
  Pull strategy: Pull once and update latest
  Remove volumes: ✓
  Pull timeout: 300
  
  Container settings:
    Volumes: /var/run/docker.sock:/var/run/docker.sock
    Environment: JENKINS_URL=http://jenkins-master:8080
```

**使用**：
```groovy
node('docker-agent') {
    stage('Build in Docker Container') {
        sh 'java -version'
        sh 'mvn clean package'
    }
}
```

### Kubernetes Cloud

**需要插件**: Kubernetes Plugin

**配置**：
```
Name: kubernetes
Kubernetes URL: https://kubernetes.default.svc
Kubernetes Namespace: jenkins
Credentials: kubeconfig
Jenkins URL: http://jenkins.jenkins.svc.cluster.local:8080

Pod Templates:
  Name: maven
  Labels: maven
  Containers:
    - Name: maven
      Docker Image: maven:3.8-openjdk-11
      Working Directory: /home/jenkins/agent
      Command: sleep
      Arguments: 99999
```

**使用**：
```groovy
podTemplate(
    label: 'maven',
    containers: [
        containerTemplate(
            name: 'maven',
            image: 'maven:3.8-openjdk-11',
            command: 'sleep',
            args: '99999'
        )
    ]
) {
    node('maven') {
        stage('Build') {
            container('maven') {
                sh 'mvn clean package'
            }
        }
    }
}
```

## 实战示例

### 示例 1：配置多个构建环境

```groovy
// 不同环境的并行构建
stage('Multi-Platform Build') {
    parallel(
        'Linux Build': {
            node('linux') {
                checkout scm
                sh 'make build'
            }
        },
        'Windows Build': {
            node('windows') {
                checkout scm
                bat 'build.bat'
            }
        },
        'macOS Build': {
            node('macos') {
                checkout scm
                sh 'make build'
            }
        }
    )
}
```

### 示例 2：根据标签选择节点

```groovy
node {
    def buildNode = ''
    
    stage('Determine Build Node') {
        if (params.USE_GPU) {
            buildNode = 'gpu'
        } else if (params.REQUIRE_SSD) {
            buildNode = 'ssd'
        } else {
            buildNode = 'linux'
        }
        
        echo "Building on node with label: ${buildNode}"
    }
    
    stage('Build') {
        node(buildNode) {
            checkout scm
            sh 'make build'
        }
    }
}
```

### 示例 3：动态 Docker Agent

```groovy
node {
    stage('Build in Custom Docker Image') {
        docker.image('maven:3.8-openjdk-11').inside {
            checkout scm
            sh 'mvn clean package'
        }
    }
    
    stage('Test in Different Environments') {
        parallel(
            'Java 8': {
                docker.image('openjdk:8').inside {
                    sh 'java -version'
                    sh 'mvn test'
                }
            },
            'Java 11': {
                docker.image('openjdk:11').inside {
                    sh 'java -version'
                    sh 'mvn test'
                }
            },
            'Java 17': {
                docker.image('openjdk:17').inside {
                    sh 'java -version'
                    sh 'mvn test'
                }
            }
        )
    }
}
```

## 故障排查

### 问题 1：Agent 无法连接

**症状**：
```
Agent is offline
Connection refused
```

**检查**：
```bash
# 在 Master 上测试连接
ssh jenkins@agent-host 'java -version'

# 检查防火墙
sudo ufw status

# 检查 SSH 服务
sudo systemctl status sshd

# 查看 Jenkins Agent 日志
tail -f /var/jenkins_home/logs/slaves/agent1.log
```

### 问题 2：Agent 磁盘空间不足

**症状**：
```
No space left on device
```

**解决**：
```bash
# 检查磁盘空间
df -h /home/jenkins

# 清理工作空间
cd /home/jenkins/workspace
rm -rf */

# 清理旧构建
find /home/jenkins -name "builds" -type d -mtime +30 -exec rm -rf {} +
```

### 问题 3：Agent 性能问题

**症状**：
- 构建缓慢
- 系统负载高

**检查**：
```bash
# CPU 使用率
top

# 内存使用
free -h

# 磁盘 I/O
iostat -x 1

# 网络
iftop
```

**优化**：
- 减少 executor 数量
- 增加内存
- 使用 SSD
- 启用构建缓存

## 最佳实践

1. **不在 Master 上运行构建**
   ```groovy
   // ✅ 好：在 Agent 上运行
   node('linux') {
       stage('Build') {
           sh 'make build'
       }
   }
   
   // ❌ 坏：在 Master 上运行（默认）
   node {
       stage('Build') {
           sh 'make build'
       }
   }
   ```

2. **使用标签**
   - 为每个 Agent 配置有意义的标签
   - 在 Pipeline 中明确指定所需环境

3. **合理设置 Executor 数量**
   ```
   CPU 核心数 <= Executors <= CPU 核心数 * 2
   ```

4. **监控 Agent 健康**
   - 定期检查磁盘空间
   - 监控 CPU 和内存使用
   - 设置告警

5. **使用云节点**
   - 按需创建
   - 自动扩展
   - 节省成本

## 小结

节点管理的关键点：

1. **架构**: Master 负责调度，Agent 负责执行
2. **连接方式**: SSH、JNLP、Docker、Kubernetes
3. **标签**: 用于 Job 分配到特定节点
4. **云节点**: Docker 和 Kubernetes 动态节点
5. **监控**: 定期检查节点状态和资源

**最佳实践**：
- Master 只做调度，不做构建
- 使用标签管理不同环境
- 启用云节点按需扩展
- 定期监控和维护
- 设置合理的 executor 数量

**下一步**：[备份与恢复 →](./05-backup-restore.md)
