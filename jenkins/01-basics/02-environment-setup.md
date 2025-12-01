# 环境搭建：Ubuntu + Tomcat + Jenkins

> 在 Ubuntu 系统上通过 Tomcat 部署 Jenkins

## 环境要求

- **操作系统**: Ubuntu 20.04+ (本教程基于 Ubuntu 22.04)
- **Java**: OpenJDK 11 或 17
- **Tomcat**: 10.x (推荐)
- **内存**: 最少 2GB，推荐 4GB+
- **磁盘**: 最少 10GB 可用空间

## 完整安装流程

### 步骤 1：更新系统

```bash
sudo apt update
sudo apt upgrade -y
```

### 步骤 2：安装 Java

```bash
# 安装 OpenJDK 21
sudo apt install openjdk-21-jdk -y

# 验证安装
java -version
# 应该看到：openjdk version "21.x.x"

# 设置 JAVA_HOME
echo 'export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64' | sudo tee -a /etc/environment
source /etc/environment

# 验证
echo $JAVA_HOME
```

### 步骤 3：创建 Tomcat 用户

```bash
# 创建专门的用户运行 Tomcat（安全最佳实践）
sudo useradd -m -U -d /opt/tomcat -s /bin/false tomcat
```

### 步骤 4：下载和安装 Tomcat

> **注意**：建议使用 **Tomcat 10**。虽然旧版 Jenkins 基于 Java EE (javax.servlet)，但较新的 Jenkins 版本（如 2.479+）在 JDK 21 环境下与 Tomcat 10 (Jakarta EE) 配合良好。如果遇到 `NoClassDefFoundError: jakarta/servlet/...` 错误，请务必使用 Tomcat 10。

```bash
# 下载 Tomcat 10 (检查最新版本: https://tomcat.apache.org/download-10.cgi)
cd /tmp
# 使用 archive.apache.org 确保版本稳定
wget https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.33/bin/apache-tomcat-10.1.33.tar.gz

# 解压到 /opt/tomcat
sudo tar -xzf apache-tomcat-10.1.33.tar.gz -C /opt/tomcat --strip-components=1

# 设置权限
sudo chown -R tomcat:tomcat /opt/tomcat/
sudo chmod +x /opt/tomcat/bin/*.sh
```

### 步骤 5：配置 Tomcat

#### 5.1 创建 systemd 服务文件

```bash
sudo nano /etc/systemd/system/tomcat.service
```

添加以下内容：

```ini
[Unit]
Description=Apache Tomcat Web Application Container
After=network.target

[Service]
Type=forking

User=tomcat
Group=tomcat

Environment="JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64"
Environment="JAVA_OPTS=-Djava.security.egd=file:///dev/urandom -Djava.awt.headless=true"

# Jenkins 需要更多内存
Environment="CATALINA_OPTS=-Xms512M -Xmx2048M -server -XX:+UseParallelGC"
Environment="CATALINA_PID=/opt/tomcat/temp/tomcat.pid"
Environment="CATALINA_HOME=/opt/tomcat"
Environment="CATALINA_BASE=/opt/tomcat"

ExecStart=/opt/tomcat/bin/startup.sh
ExecStop=/opt/tomcat/bin/shutdown.sh

RestartSec=10
Restart=always

[Install]
WantedBy=multi-user.target
```

#### 5.2 启动 Tomcat

```bash
# 重新加载 systemd
sudo systemctl daemon-reload

# 启动 Tomcat
sudo systemctl start tomcat

# 设置开机自启
sudo systemctl enable tomcat

# 检查状态
sudo systemctl status tomcat
```

#### 5.3 验证 Tomcat

```bash
# 测试 Tomcat 是否运行
curl http://localhost:8080

# 应该看到 Tomcat 欢迎页面的 HTML
```

### 步骤 6：下载和部署 Jenkins

```bash
# 下载 Jenkins WAR 文件 (检查最新版本: https://www.jenkins.io/download/)
cd /tmp
# 注意：get.jenkins.io 有时会重定向，如果 wget 失败，尝试使用 curl -L
wget https://get.jenkins.io/war-stable/2.528.2/jenkins.war

# 部署到 Tomcat
sudo mkdir -p /opt/tomcat/webapps/jenkins
sudo cp jenkins.war /opt/tomcat/webapps/jenkins.war

# 设置权限
sudo chown tomcat:tomcat /opt/tomcat/webapps/jenkins.war

# 重启 Tomcat 以部署 Jenkins
sudo systemctl restart tomcat
```

### 步骤 7：等待 Jenkins 启动

```bash
# Jenkins 首次启动需要一些时间（1-3 分钟）
# 查看 Tomcat 日志，等待 Jenkins 完全启动
sudo tail -f /opt/tomcat/logs/catalina.out

# 看到类似这样的信息表示启动成功：
# INFO: Jenkins is fully up and running
```

### 步骤 8：初始化 Jenkins

#### 8.1 获取初始密码

```bash
# Jenkins 首次启动会生成一个初始密码
sudo cat /var/lib/jenkins/secrets/initialAdminPassword

# 或者从 Tomcat 日志中查找
sudo grep -A 5 "initialAdminPassword" /opt/tomcat/logs/catalina.out
```

#### 8.2 访问 Jenkins Web 界面

打开浏览器，访问：

```
http://your-server-ip:8080/jenkins
```

如果是本地：
```
http://localhost:8080/jenkins
```

#### 8.3 解锁 Jenkins

1. 输入步骤 8.1 中获取的初始密码
2. 点击 "Continue"

#### 8.4 安装插件

选择 **"Install suggested plugins"**（推荐）

等待插件安装完成（5-10 分钟）。

**必备插件**（如果没有自动安装，手动安装）：
- Pipeline
- Git
- SSH
- Credentials Binding
- Blue Ocean（可视化 Pipeline）

#### 8.5 创建管理员用户

填写信息：
- Username: `admin`
- Password: `<设置强密码>`
- Full name: `Jenkins Admin`
- E-mail: `your-email@example.com`

点击 "Save and Continue"

#### 8.6 配置 Jenkins URL

保持默认或修改为：
```
http://your-server-ip:8080/jenkins/
```

点击 "Save and Finish"

### 步骤 9：配置 Jenkins

#### 9.1 配置全局工具

导航：**Manage Jenkins → Global Tool Configuration**

**配置 JDK**:
- 取消勾选 "Install automatically"
- Name: `jdk-21`
- JAVA_HOME: `/usr/lib/jvm/java-21-openjdk-amd64`

**配置 Git** (如果需要):
- Name: `Default`
- Path to Git executable: `/usr/bin/git`

#### 9.2 配置系统

导航：**Manage Jenkins → Configure System**

重要设置：
- `# of executors`: 2（根据 CPU 核心数调整）
- `Jenkins URL`: `http://your-server-ip:8080/jenkins/`

### 步骤 10：创建第一个 Pipeline Job

1. 点击 **"New Item"**
2. 输入名称：`test-pipeline`
3. 选择 **"Pipeline"**
4. 点击 **"OK"**
5. 在 **Pipeline** 部分，输入：

```groovy
node {
    stage('Hello') {
        echo 'Hello Jenkins!'
        echo "Running on: ${env.NODE_NAME}"
        echo "Workspace: ${env.WORKSPACE}"
        
        sh 'echo "Current user: $(whoami)"'
        sh 'echo "Current directory: $(pwd)"'
        sh 'date'
        sh 'uname -a'
    }
}
```

6. 点击 **"Save"**
7. 点击 **"Build Now"**
8. 查看 **Console Output**

如果看到 "Finished: SUCCESS"，恭喜！环境搭建成功！

## 常见问题和解决方案

### Q1: Tomcat 启动失败

```bash
# 检查端口是否被占用
sudo netstat -tlnp | grep 8080

# 如果被占用，修改 Tomcat 端口
sudo nano /opt/tomcat/conf/server.xml
# 找到 <Connector port="8080" ... 改为其他端口

# 检查 Java 是否正确安装
java -version

# 查看详细日志
sudo tail -f /opt/tomcat/logs/catalina.out
```

### Q2: Jenkins 启动很慢

```bash
# 增加 Tomcat 内存
sudo nano /etc/systemd/system/tomcat.service

# 修改 CATALINA_OPTS
Environment="CATALINA_OPTS=-Xms1024M -Xmx3072M -server -XX:+UseParallelGC"

# 重启
sudo systemctl daemon-reload
sudo systemctl restart tomcat
```

### Q3: 无法访问 Jenkins

```bash
# 检查防火墙
sudo ufw status
sudo ufw allow 8080/tcp

# 检查 Tomcat 是否运行
sudo systemctl status tomcat

# 检查 Jenkins 是否部署成功
ls -la /opt/tomcat/webapps/jenkins/

# 查看日志
sudo tail -100 /opt/tomcat/logs/catalina.out
```

### Q4: 权限问题

```bash
# 确保 tomcat 用户有权限
sudo chown -R tomcat:tomcat /opt/tomcat/
sudo chown -R tomcat:tomcat /var/lib/jenkins/
```

## 验证安装检查清单

- [ ] Java 已安装且版本正确
- [ ] Tomcat 服务运行正常
- [ ] 可以访问 Tomcat 主页 (http://localhost:8080)
- [ ] Jenkins 已部署到 Tomcat
- [ ] 可以访问 Jenkins 界面 (http://localhost:8080/jenkins)
- [ ] 已完成 Jenkins 初始化
- [ ] 已创建管理员用户
- [ ] 已安装必要插件
- [ ] 成功运行第一个 Pipeline

## 有用的命令

```bash
# Tomcat 管理
sudo systemctl start tomcat      # 启动
sudo systemctl stop tomcat       # 停止
sudo systemctl restart tomcat    # 重启
sudo systemctl status tomcat     # 状态

# 查看日志
sudo tail -f /opt/tomcat/logs/catalina.out  # Tomcat 日志
sudo tail -f /var/log/jenkins/jenkins.log   # Jenkins 日志

# Jenkins 目录
/var/lib/jenkins/                # Jenkins 主目录
/var/lib/jenkins/workspace/      # 工作空间
/var/lib/jenkins/jobs/           # Job 配置

# 备份 Jenkins
sudo tar -czf jenkins-backup-$(date +%Y%m%d).tar.gz /var/lib/jenkins/
```

## 下一步

环境搭建完成！现在你可以：
- ✅ 访问 Jenkins Web 界面
- ✅ 创建和运行 Pipeline
- ✅ 查看构建日志

**继续学习**：[Jenkins 基础操作 →](./03-jenkins-basics.md)
