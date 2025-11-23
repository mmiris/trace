# 系统配置

> 配置 Jenkins 系统设置和全局工具

## Jenkins 目录结构

### JENKINS_HOME 详解

```bash
/var/jenkins_home/
├── config.xml               # Jenkins 主配置文件
├── jenkins.model.JenkinsLocationConfiguration.xml  # URL 配置
├── hudson.tasks.Maven.xml   # Maven 配置
├── credentials.xml          # 凭证（加密）
├── jobs/                    # 所有 Job
│   └── my-project/
│       ├── config.xml      # Job 配置
│       ├── builds/         # 构建历史
│       │   ├── 1/
│       │   ├── 2/
│       │   └── lastSuccessfulBuild -> 2/
│       ├── workspace/      # 工作空间
│       └── nextBuildNumber # 下一个构建号
├── users/                   # 用户配置
│   └── admin/
│       └── config.xml
├── plugins/                 # 插件
│   ├── git.jpi
│   ├── git/               # 解压后的插件
│   └── workflow-aggregator.jpi
├── nodes/                   # Agent 配置
│   └── agent1/
│       └── config.xml
├── secrets/                 # 密钥文件
│   ├── master.key
│   ├── hudson.util.Secret
│   └── credentials.xml
├── workspace/              # 所有 workspace
├── logs/                   # 日志文件
├── updates/                # 更新中心数据
└── tools/                  # 自动安装的工具
    ├── hudson.model.JDK/
    ├── hudson.tasks.Maven.MavenInstallation/
    └── hudson.plugins.git.GitTool/
```

## 全局工具配置

### JDK 配置

**Manage Jenkins → Global Tool Configuration → JDK**

#### 方式 1：使用系统已安装的 JDK

```groovy
// 在 Pipeline 中使用
node {
    def javaHome = tool name: 'JDK11', type: 'jdk'
    env.JAVA_HOME = javaHome
    env.PATH = "${javaHome}/bin:${env.PATH}"
    
    sh 'java -version'
    sh 'javac -version'
}
```

**配置步骤**：
1. **Name**: `JDK11`
2. **JAVA_HOME**: `/usr/lib/jvm/java-11-openjdk-amd64`
3. 取消勾选 "Install automatically"

#### 方式 2：自动安装 JDK

```groovy
// 让 Jenkins 自动下载并安装
node {
    def javaHome = tool name: 'JDK-11-Auto', type: 'jdk'
    env.JAVA_HOME = javaHome
    sh 'java -version'
}
```

**配置步骤**：
1. **Name**: `JDK-11-Auto`
2. 勾选 "Install automatically"
3. **Add Installer** → Extract *.zip/*.tar.gz
4. **Download URL**: JDK 下载链接

### Maven 配置

**Manage Jenkins → Global Tool Configuration → Maven**

#### 使用系统 Maven

```groovy
node {
    def mvnHome = tool name: 'Maven3.8', type: 'maven'
    env.PATH = "${mvnHome}/bin:${env.PATH}"
    
    sh 'mvn --version'
    sh 'mvn clean package'
}
```

**配置**：
1. **Name**: `Maven3.8`
2. **MAVEN_HOME**: `/opt/maven`
3. 取消勾选 "Install automatically"

#### 自动安装 Maven

**配置**：
1. **Name**: `Maven3.8-Auto`
2. 勾选 "Install automatically"
3. **Version**: 选择 Maven 版本（如 3.8.6）

### Git 配置

**Manage Jenkins → Global Tool Configuration → Git**

#### 使用系统 Git

```groovy
node {
    // 使用默认 git
    checkout scm
    
    sh 'git --version'
    sh 'git log -1'
}
```

**配置**：
1. **Name**: `Default`
2. **Path to Git executable**: `git`（或 `/usr/bin/git`）

#### 不同版本的 Git

```groovy
node {
    def gitTool = tool name: 'Git-2.30', type: 'git'
    env.PATH = "${gitTool}/bin:${env.PATH}"
    
    sh 'git --version'
}
```

### Node.js 配置

**需要插件**: NodeJS Plugin

**配置**：
1. **Name**: `Node16`
2. **Version**: 16.x.x
3. 勾选 "Install automatically"

```groovy
node {
    def nodejs = tool name: 'Node16', type: 'nodejs'
    env.PATH = "${nodejs}/bin:${env.PATH}"
    
    sh 'node --version'
    sh 'npm --version'
    sh 'npm install'
    sh 'npm run build'
}
```

## 系统配置

### Jenkins URL

**Manage Jenkins → Configure System → Jenkins Location**

```
Jenkins URL: http://jenkins.mycompany.com/jenkins
System Admin e-mail address: jenkins@mycompany.com
```

**为什么重要**？
- 邮件通知中的链接
- Git webhook 回调地址
- API 访问地址

### 环境变量

**Manage Jenkins → Configure System → Global properties → Environment variables**

```
Name: DEPLOYMENT_ENV
Value: production

Name: ARTIFACTORY_URL
Value: https://artifactory.mycompany.com

Name: DOCKER_REGISTRY
Value: registry.mycompany.com
```

**使用**：
```groovy
node {
    echo "Deployment environment: ${env.DEPLOYMENT_ENV}"
    echo "Artifactory: ${env.ARTIFACTORY_URL}"
    
    sh """
        docker push ${env.DOCKER_REGISTRY}/myapp:latest
    """
}
```

### 邮件配置

**Manage Jenkins → Configure System → E-mail Notification**

#### SMTP 配置

```
SMTP server: smtp.gmail.com
Default user e-mail suffix: @mycompany.com
```

**高级设置**：
```
Use SMTP Authentication: ✓
User Name: jenkins@mycompany.com
Password: ********
Use SSL: ✓
SMTP Port: 465
```

**测试配置**：
```
Test e-mail recipient: your-email@mycompany.com
```

#### 扩展邮件配置

**需要插件**: Email Extension Plugin

**Manage Jenkins → Configure System → Extended E-mail Notification**

```
SMTP server: smtp.gmail.com
SMTP Port: 465
Default Content Type: HTML (text/html)
Default Recipients: team@mycompany.com
Default Subject: $PROJECT_NAME - Build # $BUILD_NUMBER - $BUILD_STATUS!
```

**使用**：
```groovy
node {
    try {
        // 构建逻辑
        stage('Build') {
            sh 'mvn clean package'
        }
        
        currentBuild.result = 'SUCCESS'
    } catch (Exception e) {
        currentBuild.result = 'FAILURE'
        throw e
    } finally {
        emailext (
            subject: "${env.JOB_NAME} - Build #${env.BUILD_NUMBER} - ${currentBuild.result}",
            body: """
                <p>Build Status: ${currentBuild.result}</p>
                <p>Job: ${env.JOB_NAME}</p>
                <p>Build Number: ${env.BUILD_NUMBER}</p>
                <p>Build URL: ${env.BUILD_URL}</p>
            """,
            to: 'team@mycompany.com',
            mimeType: 'text/html'
        )
    }
}
```

## Tomcat 配置

### Tomcat 内存配置

**创建或编辑 `/opt/tomcat/bin/setenv.sh`**:

```bash
#!/bin/sh

# JVM 内存设置
export CATALINA_OPTS="$CATALINA_OPTS -Xms2048m"
export CATALINA_OPTS="$CATALINA_OPTS -Xmx4096m"
export CATALINA_OPTS="$CATALINA_OPTS -XX:MaxMetaspaceSize=512m"

# GC 设置
export CATALINA_OPTS="$CATALINA_OPTS -XX:+UseG1GC"
export CATALINA_OPTS="$CATALINA_OPTS -XX:+PrintGCDetails"
export CATALINA_OPTS="$CATALINA_OPTS -XX:+PrintGCDateStamps"
export CATALINA_OPTS="$CATALINA_OPTS -Xloggc:/opt/tomcat/logs/gc.log"

# Jenkins 主目录
export CATALINA_OPTS="$CATALINA_OPTS -DJENKINS_HOME=/var/jenkins_home"

# 其他设置
export CATALINA_OPTS="$CATALINA_OPTS -Dfile.encoding=UTF-8"
export CATALINA_OPTS="$CATALINA_OPTS -Djava.awt.headless=true"
```

```bash
chmod +x /opt/tomcat/bin/setenv.sh
```

### Tomcat 端口配置

**编辑 `/opt/tomcat/conf/server.xml`**:

```xml
<!-- HTTP 连接器 -->
<Connector port="8080" protocol="HTTP/1.1"
           connectionTimeout="20000"
           redirectPort="8443"
           maxThreads="200"
           minSpareThreads="25"
           enableLookups="false"
           acceptCount="100"
           URIEncoding="UTF-8" />

<!-- AJP 连接器（如果使用 Nginx/Apache） -->
<Connector port="8009" protocol="AJP/1.3" redirectPort="8443" />
```

### Tomcat 上下文路径

**部署 Jenkins 到 /jenkins 路径**:

方式 1：重命名 WAR 文件
```bash
mv jenkins.war /opt/tomcat/webapps/jenkins.war
```

方式 2：使用 Context 文件
```xml
<!-- /opt/tomcat/conf/Catalina/localhost/jenkins.xml -->
<Context path="/jenkins" docBase="/opt/tomcat/webapps/jenkins.war">
</Context>
```

### Tomcat 日志

```bash
# 实时查看 Tomcat 日志
tail -f /opt/tomcat/logs/catalina.out

# Jenkins 日志
tail -f /var/jenkins_home/jenkins.log

# 访问日志
tail -f /opt/tomcat/logs/localhost_access_log.2024-01-15.txt
```

## 反向代理配置

### Nginx 配置

**/etc/nginx/sites-available/jenkins**:
```nginx
upstream jenkins {
    server 127.0.0.1:8080 fail_timeout=0;
}

server {
    listen 80;
    server_name jenkins.mycompany.com;
    
    # 重定向到 HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name jenkins.mycompany.com;
    
    # SSL 证书
    ssl_certificate /etc/ssl/certs/jenkins.crt;
    ssl_certificate_key /etc/ssl/private/jenkins.key;
    
    location / {
        proxy_set_header Host $host:$server_port;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        proxy_pass http://jenkins;
        proxy_read_timeout 90;
        proxy_redirect http://jenkins https://jenkins.mycompany.com;
        
        # WebSocket 支持（用于日志流）
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        
        # 大文件上传
        client_max_body_size 100m;
    }
}
```

### Apache 配置

```apache
<VirtualHost *:80>
    ServerName jenkins.mycompany.com
    
    ProxyRequests Off
    ProxyPreserveHost On
    
    <Proxy *>
        Order deny,allow
        Allow from all
    </Proxy>
    
    ProxyPass / http://localhost:8080/jenkins/
    ProxyPassReverse / http://localhost:8080/jenkins/
</VirtualHost>
```

## 脚本控制台

**Manage Jenkins → Script Console**

### 常用脚本

#### 1. 查看系统信息

```groovy
println "Jenkins Version: ${Jenkins.instance.version}"
println "Java Version: ${System.getProperty('java.version')}"
println "OS: ${System.getProperty('os.name')}"
println "Jenkins Home: ${System.getenv('JENKINS_HOME')}"
```

#### 2. 列出所有 Job

```groovy
Jenkins.instance.getAllItems(Job.class).each {
    println it.fullName
}
```

#### 3. 批量修改 Job 配置

```groovy
// 为所有 Job 设置构建保留策略
Jenkins.instance.getAllItems(Job.class).each { job ->
    if (job.logRotator == null) {
        job.logRotator = new LogRotator(-1, 10, -1, 5)
        job.save()
        println "Updated ${job.name}"
    }
}
```

#### 4. 清理工作空间

```groovy
import hudson.model.*

Jenkins.instance.getAllItems(Job.class).each { job ->
    if (job instanceof AbstractProject) {
        def workspace = job.someWorkspace
        if (workspace != null) {
            workspace.deleteRecursive()
            println "Cleaned workspace for ${job.name}"
        }
    }
}
```

#### 5. 取消所有正在运行的构建

```groovy
Jenkins.instance.getAllItems(Job.class).each { job ->
    job.builds.findAll { it.isBuilding() }.each { build ->
        build.doStop()
        println "Stopped ${build}"
    }
}
```

## 构建保留策略

### 全局默认策略

**Manage Jenkins → Configure System → Discard old builds**

### Job 级别配置

```groovy
node {
    properties([
        buildDiscarder(
            logRotator(
                numToKeepStr: '10',          // 保留最近 10 个构建
                daysToKeepStr: '30',         // 保留 30 天内的构建
                artifactNumToKeepStr: '5',   // 保留 5 个构建的产物
                artifactDaysToKeepStr: '14'  // 保留 14 天内的产物
            )
        )
    ])
    
    // Job 逻辑
}
```

## 时区配置

### 设置系统时区

```bash
# Ubuntu/Debian
sudo timedatectl set-timezone Asia/Shanghai

# 或使用环境变量（在 setenv.sh 中）
export CATALINA_OPTS="$CATALINA_OPTS -Duser.timezone=Asia/Shanghai"
```

### Jenkins 用户时区

**用户配置 → Configure → User Defined Time Zone**

选择时区：`Asia/Shanghai`

## 小结

系统配置的关键点：

1. **目录结构**: 了解 JENKINS_HOME 结构
2. **全局工具**: 配置 JDK、Maven、Git等
3. **系统设置**: URL、邮件、环境变量
4. **Tomcat 配置**: 内存、端口、日志
5. **反向代理**: Nginx/Apache 配置
6. **脚本控制台**: 批量管理和维护

**最佳实践**：
- 使用固定版本的工具
- 配置合理的 JVM 内存
- 启用 HTTPS（生产环境）
- 定期清理旧构建
- 备份配置文件

**下一步**：[插件管理 →](./02-plugin-management.md)
