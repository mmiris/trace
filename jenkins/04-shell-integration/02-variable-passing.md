# 变量传递技巧

> 掌握 Groovy 和 Shell 之间的数据交换艺术

## 为什么变量传递很重要？

在实际工作中，你经常需要：
- 将 Groovy 变量传递给 Shell 脚本
- 从 Shell 脚本获取输出到 Groovy
- 在多个 stage 之间传递数据
- 处理复杂的数据结构

**掌握变量传递是编写复杂 Pipeline 的关键！**

## 核心概念

### 两种环境

```
┌─────────────────────────────────┐
│      Jenkins Pipeline           │
│   (Groovy 运行环境)              │
│                                 │
│  def version = "1.0.0"          │
│  def appName = "myapp"          │
│                                 │
│         ↕  数据传递              │
│                                 │
│  sh 'echo "Building..."'        │
│                                 │
│      Shell 执行环境               │
│  (系统 Shell，如 bash)           │
└─────────────────────────────────┘
```

## 方法 1：字符串插值（最常用）

### 基本用法

```groovy
node {
    stage('String Interpolation') {
        def appName = "myapp"
        def version = "1.0.0"
        
        // ✅ 使用双引号和 ${} 语法
        sh "echo Building ${appName} version ${version}"
        sh "docker build -t ${appName}:${version} ."
        
        // ❌ 错误：单引号不支持插值
        sh 'echo Building ${appName} version ${version}'
        // Shell 看到的是字面量：Building ${appName} version ${version}
    }
}
```

### 复杂表达式

```groovy
node {
    stage('Complex Interpolation') {
        def buildNum = env.BUILD_NUMBER
        def branch = env.BRANCH_NAME
        
        // 可以在 ${} 中执行表达式
        sh "echo Tag: ${appName}-${branch.replace('/', '-')}-${buildNum}"
        
        // 三元运算符
        def env = (branch == 'master') ? 'prod' : 'dev'
        sh "deploy.sh ${env}"
        
        // 调用方法
        sh "echo Uppercase: ${appName.toUpperCase()}"
    }
}
```

### 陷阱和解决方案

```groovy
node {
    stage('Interpolation Pitfalls') {
        def password = "P@ssw0rd"
        
        // ⚠️ 问题：密码包含特殊字符
        // sh "mysql -p${password}"  // 可能会有问题
        
        // ✅ 解决方案 1：使用 shellescape (如果可用)
        sh "mysql -p'${password}'"
        
        // ✅ 解决方案 2：使用凭证
        withCredentials([string(credentialsId: 'db-password', variable: 'PASS')]) {
            sh 'mysql -p$PASS'
        }
        
        // ⚠️ 问题：变量包含空格
        def message = "Hello World"
        sh "echo ${message}"  // 可能被解析为两个参数
        
        // ✅ 解决方案：使用引号
        sh "echo '${message}'"
        sh "echo \"${message}\""
    }
}
```

## 方法 2：环境变量（推荐用于复杂情况）

### 使用 withEnv

```groovy
node {
    stage('Using withEnv') {
        def appName = "myapp"
        def version = "1.0.0"
        def environment = "production"
        
        // 设置环境变量
        withEnv([
            "APP_NAME=${appName}",
            "VERSION=${version}",
            "ENVIRONMENT=${environment}"
        ]) {
            // Shell 中使用 $VAR_NAME
            sh '''
                echo "App: $APP_NAME"
                echo "Version: $VERSION"
                echo "Environment: $ENVIRONMENT"
                
                # 可以在脚本中自由使用
                docker build -t $APP_NAME:$VERSION .
                deploy.sh $APP_NAME $ENVIRONMENT
            '''
        }
    }
}
```

### 多行 Shell 脚本

```groovy
node {
    stage('Complex Shell Script') {
        def config = [
            appName: 'myapp',
            version: '1.0.0',
            replicas: 3,
            memory: '2Gi'
        ]
        
        withEnv([
            "APP=${config.appName}",
            "VER=${config.version}",
            "REPLICAS=${config.replicas}",
            "MEM=${config.memory}"
        ]) {
            sh '''
                #!/bin/bash
                set -e
                
                echo "==================================="
                echo "Deployment Configuration"
                echo "==================================="
                echo "Application: $APP"
                echo "Version: $VER"
                echo "Replicas: $REPLICAS"
                echo "Memory: $MEM"
                echo "==================================="
                
                # 使用变量
                kubectl create deployment $APP \\
                    --image=$APP:$VER \\
                    --replicas=$REPLICAS
                
                kubectl set resources deployment/$APP \\
                    --limits=memory=$MEM
                
                # 等待部署完成
                kubectl rollout status deployment/$APP
                
                echo "Deployment completed!"
            '''
        }
    }
}
```

### 嵌套 withEnv

```groovy
node {
    stage('Nested Environment') {
        // 全局环境变量
        withEnv(['GLOBAL_VAR=global']) {
            echo "Global: ${env.GLOBAL_VAR}"
            
            // 局部环境变量
            withEnv(['LOCAL_VAR=local']) {
                echo "Local: ${env.LOCAL_VAR}"
                echo "Global: ${env.GLOBAL_VAR}"
                
                sh '''
                    echo "In shell:"
                    echo "Global: $GLOBAL_VAR"
                    echo "Local: $LOCAL_VAR"
                '''
            }
            
            // LOCAL_VAR 在这里不可用
            echo "After local scope: ${env.LOCAL_VAR}"  // null
        }
    }
}
```

## 方法 3：从 Shell 返回数据到 Groovy

### 返回标准输出

```groovy
node {
    stage('Return Stdout') {
        // 基本用法
        def output = sh(
            returnStdout: true,
            script: 'echo "Hello from Shell"'
        ).trim()
        
        echo "Received: ${output}"
        
        // 实际示例：获取 Git commit
        def gitCommit = sh(
            returnStdout: true,
            script: 'git rev-parse --short HEAD'
        ).trim()
        
        echo "Git commit: ${gitCommit}"
        
        // 使用返回的值
        def imageTag = "${appName}:${gitCommit}"
        sh "docker build -t ${imageTag} ."
    }
}
```

### 返回退出状态码

```groovy
node {
    stage('Return Status') {
        // 获取退出码
        def status = sh(
            returnStatus: true,
            script: 'test -f config.json'
        )
        
        if (status == 0) {
            echo "config.json exists"
        } else {
            echo "config.json not found"
        }
        
        // 实际示例：检查服务状态
        def serviceStatus = sh(
            returnStatus: true,
            script: 'systemctl is-active myservice'
        )
        
        if (serviceStatus == 0) {
            echo "Service is running"
        } else {
            echo "Service is not running, starting..."
            sh 'systemctl start myservice'
        }
    }
}
```

### 处理多行输出

```groovy
node {
    stage('Multi-line Output') {
        // 获取多行输出
        def files = sh(
            returnStdout: true,
            script: 'ls -1 *.txt'
        ).trim()
        
        // 转换为列表
        def fileList = files.split('\n')
        
        echo "Found ${fileList.size()} files"
        
        fileList.each { file ->
            echo "Processing ${file}"
            sh "cat ${file}"
        }
    }
}
```

### 解析 Shell 输出

```groovy
node {
    stage('Parse Output') {
        // 获取 JSON 输出
        def jsonOutput = sh(
            returnStdout: true,
            script: 'curl -s https://api.example.com/status'
        ).trim()
        
        // 解析 JSON
        def status = readJSON text: jsonOutput
        echo "Status: ${status.state}"
        echo "Version: ${status.version}"
        
        // 获取键值对输出
        def envVars = sh(
            returnStdout: true,
            script: 'cat config.env'
        ).trim()
        
        // 解析为 Map
        def config = [:]
        envVars.split('\n').each { line ->
            def parts = line.split('=')
            if (parts.size() == 2) {
                config[parts[0]] = parts[1]
            }
        }
        
        echo "Config: ${config}"
    }
}
```

## 方法 4：使用文件传递数据

### 写入文件

```groovy
node {
    stage('Write to File') {
        // Groovy 写入文件
        def config = [
            appName: 'myapp',
            version: '1.0.0',
            replicas: 3
        ]
        
        // 方法 1：writeFile
        writeFile file: 'config.txt', text: """
APP_NAME=${config.appName}
VERSION=${config.version}
REPLICAS=${config.replicas}
"""
        
        // 方法 2：writeJSON
        writeJSON file: 'config.json', json: config
        
        // Shell 读取文件
        sh '''
            echo "Reading from file:"
            source config.txt
            echo "App: $APP_NAME"
            
            echo "Reading JSON:"
            cat config.json
        '''
    }
}
```

### 读取文件

```groovy
node {
    stage('Read from File') {
        // Shell 写入文件
        sh '''
            echo "RESULT=success" > result.txt
            echo "BUILD_TIME=$(date)" >> result.txt
            echo '{"status":"ok","code":0}' > result.json
        '''
        
        // Groovy 读取文件
        def resultText = readFile 'result.txt'
        echo "Result: ${resultText}"
        
        // 读取 JSON
        def resultJson = readJSON file: 'result.json'
        echo "Status: ${resultJson.status}"
        echo "Code: ${resultJson.code}"
    }
}
```

### 大量数据传递

```groovy
node {
    stage('Large Data Transfer') {
        // 生成大量数据
        def data = []
        (1..100).each { i ->
            data << [id: i, name: "item${i}"]
        }
        
        // 写入文件
        writeJSON file: 'data.json', json: data
        
        // Shell 处理
        sh '''
            # 使用 jq 处理 JSON
            jq '.[] | select(.id > 50)' data.json > filtered.json
        '''
        
        // 读取处理后的数据
        def filtered = readJSON file: 'filtered.json'
        echo "Filtered items: ${filtered.size()}"
    }
}
```

## 方法 5：使用 Properties 文件

```groovy
node {
    stage('Properties File') {
        // Shell 生成 properties
        sh '''
            cat > build.properties <<EOF
app.name=myapp
app.version=1.0.0
build.number=${BUILD_NUMBER}
build.date=$(date +%Y%m%d)
EOF
        '''
        
        // Groovy 读取 properties
        def props = readProperties file: 'build.properties'
        
        echo "App: ${props['app.name']}"
        echo "Version: ${props['app.version']}"
        echo "Build: ${props['build.number']}"
        echo "Date: ${props['build.date']}"
        
        // 使用 properties
        def imageTag = "${props['app.name']}:${props['app.version']}"
        sh "docker build -t ${imageTag} ."
    }
}
```

## 转义和特殊字符处理

### Shell 特殊字符

```groovy
node {
    stage('Special Characters') {
        def message = "Hello\nWorld"  // 包含换行
        def path = "/path/to/file"    // 包含斜杠
        def regex = ".*\\.txt\$"      // 正则表达式
        
        // ⚠️ 直接插值可能有问题
        // sh "echo ${message}"
        
        // ✅ 使用环境变量
        withEnv(["MESSAGE=${message}"]) {
            sh 'echo "$MESSAGE"'
        }
        
        // ✅ 或使用 writeFile
        writeFile file: 'message.txt', text: message
        sh 'cat message.txt'
    }
}
```

### 引号处理

```groovy
node {
    stage('Quotes') {
        def query = "SELECT * FROM users WHERE name='John'"
        
        // ⚠️ 问题：引号冲突
        // sh "mysql -e '${query}'"
        
        // ✅ 解决方案 1：转义
        sh "mysql -e \"${query}\""
        
        // ✅ 解决方案 2：使用文件
        writeFile file: 'query.sql', text: query
        sh 'mysql < query.sql'
        
        // ✅ 解决方案 3：使用环境变量
        withEnv(["QUERY=${query}"]) {
            sh 'mysql -e "$QUERY"'
        }
    }
}
```

### Groovy vs Shell 变量

```groovy
node {
    stage('Variable Confusion') {
        def groovyVar = "groovy"
        
        // 混合使用时要小心
        sh """
            # Groovy 变量：使用 ${var}
            echo "Groovy var: ${groovyVar}"
            
            # Shell 变量：使用 \\$var (转义 $)
            SHELL_VAR="shell"
            echo "Shell var: \$SHELL_VAR"
            
            # 或者使用单引号（不插值）
            echo 'Shell var: $SHELL_VAR'
            
            # 混合使用
            echo "Groovy: ${groovyVar}, Shell: \$SHELL_VAR"
        """
    }
}
```

## 实战示例

### 示例 1：配置驱动的部署

```groovy
node {
    stage('Config-Driven Deployment') {
        // 读取配置
        def config = readJSON file: 'deploy-config.json'
        
        // 遍历环境
        config.environments.each { env ->
            stage("Deploy to ${env.name}") {
                withEnv([
                    "ENV_NAME=${env.name}",
                    "APP_NAME=${config.app.name}",
                    "VERSION=${config.app.version}",
                    "REPLICAS=${env.replicas}",
                    "HOST=${env.host}",
                    "PORT=${env.port}"
                ]) {
                    sh '''
                        echo "Deploying to $ENV_NAME"
                        echo "Host: $HOST:$PORT"
                        echo "Replicas: $REPLICAS"
                        
                        kubectl config use-context $ENV_NAME
                        kubectl set image deployment/$APP_NAME \\
                            $APP_NAME=$APP_NAME:$VERSION
                        kubectl scale deployment/$APP_NAME --replicas=$REPLICAS
                    '''
                }
            }
        }
    }
}
```

### 示例 2：动态生成配置文件

```groovy
node {
    stage('Generate Config') {
        def config = [
            database: [
                host: 'db.example.com',
                port: 3306,
                name: 'mydb'
            ],
            app: [
                port: 8080,
                workers: 4
            ]
        ]
        
        // 生成配置文件
        def configContent = """
[database]
host=${config.database.host}
port=${config.database.port}
name=${config.database.name}

[app]
port=${config.app.port}
workers=${config.app.workers}
"""
        
        writeFile file: 'app.conf', text: configContent
        
        // 部署配置
        sh '''
            echo "Generated config:"
            cat app.conf
            
            # 复制到目标位置
            scp app.conf server:/etc/app/app.conf
            
            # 重启应用
            ssh server "systemctl restart app"
        '''
    }
}
```

### 示例 3：收集和报告构建信息

```groovy
def collectBuildInfo() {
    def info = [:]
    
    // 从 Groovy 收集
    info.buildNumber = env.BUILD_NUMBER
    info.buildUrl = env.BUILD_URL
    info.jobName = env.JOB_NAME
    
    // 从 Shell 收集
    info.gitCommit = sh(
        returnStdout: true,
        script: 'git rev-parse HEAD'
    ).trim()
    
    info.gitBranch = sh(
        returnStdout: true,
        script: 'git rev-parse --abbrev-ref HEAD'
    ).trim()
    
    info.buildTime = sh(
        returnStdout: true,
        script: 'date "+%Y-%m-%d %H:%M:%S"'
    ).trim()
    
    return info
}

node {
    stage('Build') {
        sh 'mvn clean package'
        
        // 收集信息
        def buildInfo = collectBuildInfo()
        
        // 生成报告
        def report = """
========================================
Build Information
========================================
Job: ${buildInfo.jobName}
Build #: ${buildInfo.buildNumber}
URL: ${buildInfo.buildUrl}
Git Branch: ${buildInfo.gitBranch}
Git Commit: ${buildInfo.gitCommit}
Build Time: ${buildInfo.buildTime}
========================================
"""
        
        // 保存报告
        writeFile file: 'build-info.txt', text: report
        archiveArtifacts artifacts: 'build-info.txt'
        
        echo report
    }
}
```

## 最佳实践

### 1. 优先使用环境变量

```groovy
// ❌ 不推荐：复杂的字符串插值
sh "complex-command --arg1=${var1} --arg2=${var2} --arg3=${var3}"

// ✅ 推荐：使用环境变量
withEnv(["VAR1=${var1}", "VAR2=${var2}", "VAR3=${var3}"]) {
    sh 'complex-command --arg1=$VAR1 --arg2=$VAR2 --arg3=$VAR3'
}
```

### 2. 使用 trim() 清理输出

```groovy
// ✅ 总是使用 trim()
def output = sh(returnStdout: true, script: 'command').trim()

// 避免多余的空白字符
```

### 3. 处理空值和默认值

```groovy
// 使用 Elvis 运算符
def value = env.MY_VAR ?: "default"

// 检查空值
if (env.MY_VAR) {
    echo "MY_VAR is set: ${env.MY_VAR}"
} else {
    echo "MY_VAR is not set"
}
```

### 4. 敏感数据使用凭证

```groovy
// ❌ 不要直接在代码中暴露敏感信息
def password = "secret123"
sh "mysql -p${password}"

// ✅ 使用 Jenkins 凭证
withCredentials([string(credentialsId: 'db-pass', variable: 'PASS')]) {
    sh 'mysql -p$PASS'
}
```

## 小结

变量传递的关键点：

1. **Groovy → Shell**: 使用 `"${var}"` 或 `withEnv`
2. **Shell → Groovy**: 使用 `returnStdout` 或 `returnStatus`
3. **复杂数据**: 使用文件（JSON、Properties）
4. **特殊字符**: 使用环境变量或文件
5. **敏感数据**: 使用 Jenkins 凭证

**下一步**：[复杂 Shell 脚本嵌套 →](./03-complex-shell.md)
