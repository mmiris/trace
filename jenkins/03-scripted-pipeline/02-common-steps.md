# 常用步骤

> 掌握 Jenkins Pipeline 中最常用的内置步骤

## 基础步骤

### echo - 打印输出

```groovy
node {
    stage('Echo Examples') {
        // 简单输出
        echo "Hello, Jenkins!"
        
        // 输出变量
        def version = "1.0.0"
        echo "Version: ${version}"
        
        // 输出环境变量
        echo "Build number: ${env.BUILD_NUMBER}"
        echo "Workspace: ${env.WORKSPACE}"
        
        // 多行输出
        echo """
========================================
Build Information
========================================
Job: ${env.JOB_NAME}
Build: #${env.BUILD_NUMBER}
Branch: ${env.BRANCH_NAME}
========================================
        """
    }
}
```

### sh - 执行 Shell 命令

```groovy
node {
    stage('Shell Examples') {
        // 基本命令
        sh 'echo "Hello from shell"'
        sh 'ls -la'
        sh 'pwd'
        
        // 多行命令
        sh '''
            echo "Line 1"
            echo "Line 2"
            echo "Line 3"
        '''
        
        // 捕获输出
        def output = sh(
            returnStdout: true,
            script: 'git rev-parse HEAD'
        ).trim()
        echo "Git commit: ${output}"
        
        // 捕获退出码
        def status = sh(
            returnStatus: true,
            script: 'test -f config.json'
        )
        
        if (status == 0) {
            echo "File exists"
        } else {
            echo "File not found"
        }
        
        // 使用变量
        def branch = "master"
        sh "git checkout ${branch}"
        
        // 设置环境变量
        withEnv(['JAVA_HOME=/opt/java11']) {
            sh 'echo $JAVA_HOME'
            sh 'java -version'
        }
    }
}
```

### bat - Windows 批处理命令

```groovy
node('windows') {
    stage('Windows Commands') {
        // 基本命令
        bat 'echo Hello from Windows'
        bat 'dir'
        
        // 多行命令
        bat '''
            echo Building...
            mvn clean package
            echo Done
        '''
        
        // 捕获输出
        def output = bat(
            returnStdout: true,
            script: '@echo off && git rev-parse HEAD'
        ).trim()
        
        echo "Commit: ${output}"
    }
}
```

### error - 终止 Pipeline

```groovy
node {
    stage('Error Example') {
        def isValid = false
        
        if (!isValid) {
            error("Validation failed!")
            // Pipeline 在此停止，状态为 FAILURE
        }
        
        echo "This won't be executed"
    }
}
```

## 文件操作

### readFile - 读取文件

```groovy
node {
    stage('Read Files') {
        // 读取文本文件
        def content = readFile 'README.md'
        echo content
        
        // 读取配置文件
        def config = readFile 'config.txt'
        def lines = config.split('\n')
        lines.each { line ->
            echo "Line: ${line}"
        }
        
        // 指定编码
        def utf8Content = readFile encoding: 'UTF-8', file: 'data.txt'
    }
}
```

### writeFile - 写入文件

```groovy
node {
    stage('Write Files') {
        // 写入文本文件
        writeFile file: 'output.txt', text: 'Hello, World!'
        
        // 写入多行
        writeFile file: 'config.txt', text: """
host=localhost
port=8080
debug=true
        """
        
        // 指定编码
        writeFile encoding: 'UTF-8', file: 'data.txt', text: '中文内容'
        
        // 实际用例：生成配置文件
        def config = [
            appName: 'myapp',
            version: '1.0.0',
            environment: 'production'
        ]
        
        def configText = """
APP_NAME=${config.appName}
VERSION=${config.version}
ENVIRONMENT=${config.environment}
        """
        
        writeFile file: 'app.conf', text: configText
        sh 'cat app.conf'
    }
}
```

### readJSON - 读取 JSON

```groovy
node {
    stage('Read JSON') {
        // 从文件读取
        def config = readJSON file: 'config.json'
        echo "App name: ${config.app.name}"
        echo "Version: ${config.app.version}"
        
        // 从字符串读取
        def jsonString = '{"name":"myapp","version":"1.0.0"}'
        def data = readJSON text: jsonString
        echo "Name: ${data.name}"
    }
}
```

### writeJSON - 写入 JSON

```groovy
node {
    stage('Write JSON') {
        def data = [
            app: [
                name: 'myapp',
                version: '1.0.0'
            ],
            build: [
                number: env.BUILD_NUMBER,
                timestamp: new Date().format('yyyy-MM-dd HH:mm:ss')
            ]
        ]
        
        writeJSON file: 'build-info.json', json: data, pretty: 4
        
        // 读取验证
        sh 'cat build-info.json'
    }
}
```

### readYaml / writeYaml - YAML 操作

```groovy
node {
    stage('YAML Operations') {
        // 读取 YAML
        def config = readYaml file: 'config.yaml'
        echo "Database: ${config.database.host}"
        
        // 写入 YAML
        def data = [
            database: [
                host: 'localhost',
                port: 3306
            ],
            app: [
                port: 8080,
                workers: 4
            ]
        ]
        
        writeYaml file: 'output.yaml', data: data
    }
}
```

### readProperties - 读取 Properties

```groovy
node {
    stage('Read Properties') {
        // 读取 properties 文件
        def props = readProperties file: 'build.properties'
        
        echo "App: ${props['app.name']}"
        echo "Version: ${props['app.version']}"
        
        // 从字符串读取
        def text = '''
app.name=myapp
app.version=1.0.0
        '''
        
        def data = readProperties text: text
        echo data['app.name']
    }
}
```

### fileExists - 检查文件存在

```groovy
node {
    stage('File Checks') {
        if (fileExists('Dockerfile')) {
            echo "Dockerfile found"
            sh 'docker build -t myapp .'
        } else {
            echo "No Dockerfile, using Maven"
            sh 'mvn clean package'
        }
        
        // 检查多个文件
        def hasPackageJson = fileExists('package.json')
        def hasPomXml = fileExists('pom.xml')
        
        if (hasPackageJson) {
            echo "Node.js project detected"
        } else if (hasPomXml) {
            echo "Maven project detected"
        }
    }
}
```

### deleteDir / cleanWs - 清理目录

```groovy
node {
    stage('Cleanup') {
        // 删除当前目录所有内容
        deleteDir()
        
        // 或使用 cleanWs（更推荐）
        cleanWs()
        
        // 保留特定文件
        cleanWs(
            deleteDirs: true,
            patterns: [
                [pattern: 'target/**', type: 'EXCLUDE'],
                [pattern: '.git/**', type: 'EXCLUDE']
            ]
        )
    }
}
```

## 代码管理

### checkout - 检出代码

```groovy
node {
    stage('Checkout') {
        // 检出 SCM（配置的源码管理）
        checkout scm
        
        // 检出指定分支
        checkout([
            $class: 'GitSCM',
            branches: [[name: '*/master']],
            userRemoteConfigs: [[url: 'https://github.com/user/repo.git']]
        ])
        
        // 检出特定 commit
        checkout([
            $class: 'GitSCM',
            branches: [[name: 'abc123']],
            userRemoteConfigs: [[url: 'https://github.com/user/repo.git']]
        ])
    }
}
```

### git - Git 操作

```groovy
node {
    stage('Git Operations') {
        // 克隆仓库
        git url: 'https://github.com/user/repo.git', branch: 'master'
        
        // 使用凭证
        git(
            url: 'https://github.com/user/repo.git',
            branch: 'develop',
            credentialsId: 'github-credentials'
        )
        
        // 获取 Git 信息
        def gitCommit = sh(
            returnStdout: true,
            script: 'git rev-parse HEAD'
        ).trim()
        
        def gitBranch = sh(
            returnStdout: true,
            script: 'git rev-parse --abbrev-ref HEAD'
        ).trim()
        
        echo "Commit: ${gitCommit}"
        echo "Branch: ${gitBranch}"
    }
}
```

## 构建触发

### build - 触发其他 Job

```groovy
node {
    stage('Trigger Other Jobs') {
        // 基本触发
        build job: 'downstream-job'
        
        // 传递参数
        build(
            job: 'deploy-job',
            parameters: [
                string(name: 'ENVIRONMENT', value: 'production'),
                string(name: 'VERSION', value: '1.0.0')
            ]
        )
        
        // 等待完成并获取结果
        def result = build(
            job: 'test-job',
            wait: true,
            propagate: false  // 不因下游失败而失败
        )
        
        echo "Downstream build result: ${result.result}"
        
        // 不等待
        build(
            job: 'async-job',
            wait: false
        )
    }
}
```

## 用户交互

### input - 用户输入

```groovy
node {
    stage('Build') {
        sh 'mvn clean package'
    }
    
    stage('Deploy') {
        // 简单确认
        input message: "Deploy to production?"
        
        sh './deploy-prod.sh'
    }
}

// 带参数的输入
node {
    stage('Deploy') {
        def userInput = input(
            message: 'Deploy configuration',
            parameters: [
                choice(
                    name: 'ENVIRONMENT',
                    choices: ['dev', 'staging', 'prod'],
                    description: 'Target environment'
                ),
                string(
                    name: 'VERSION',
                    defaultValue: '1.0.0',
                    description: 'Version to deploy'
                ),
                booleanParam(
                    name: 'RUN_TESTS',
                    defaultValue: true,
                    description: 'Run tests before deployment'
                )
            ]
        )
        
        echo "Environment: ${userInput.ENVIRONMENT}"
        echo "Version: ${userInput.VERSION}"
        echo "Run tests: ${userInput.RUN_TESTS}"
        
        if (userInput.RUN_TESTS) {
            sh 'mvn test'
        }
        
        sh "./deploy.sh ${userInput.ENVIRONMENT} ${userInput.VERSION}"
    }
}

// 设置超时
timeout(time: 5, unit: 'MINUTES') {
    input message: "Proceed?"
}
```

### milestone - 里程碑

```groovy
// 用于处理并发构建，旧构建自动取消
node {
    stage('Build') {
        milestone 1
        sh 'mvn clean package'
    }
    
    stage('Test') {
        milestone 2
        sh 'mvn test'
    }
    
    stage('Deploy') {
        milestone 3
        input message: "Deploy?"
        sh './deploy.sh'
    }
}
// 如果新构建到达 milestone 2，旧构建在 milestone 1 会被自动取消
```

## 制品管理

### archiveArtifacts - 归档制品

```groovy
node {
    stage('Build') {
        sh 'mvn clean package'
        
        // 归档 JAR 文件
        archiveArtifacts artifacts: 'target/*.jar'
        
        // 归档多种文件
        archiveArtifacts artifacts: 'target/*.jar, target/*.war'
        
        // 使用通配符
        archiveArtifacts(
            artifacts: 'target/**/*.jar',
            fingerprint: true,  // 记录指纹
            allowEmptyArchive: false
        )
        
        // 归档并排除特定文件
        archiveArtifacts(
            artifacts: 'dist/**/*',
            excludes: 'dist/**/*.log'
        )
    }
}
```

### stash / unstash - 暂存文件

```groovy
// 在不同 node 之间传递文件
node('linux') {
    stage('Build') {
        checkout scm
        sh 'mvn clean package'
        
        // 暂存构建产物
        stash name: 'built-app', includes: 'target/*.jar'
    }
}

node('windows') {
    stage('Test on Windows') {
        // 恢复暂存的文件
        unstash 'built-app'
        
        bat 'java -jar target\\app.jar --test'
    }
}

// 暂存多个文件
stash(
    name: 'build-artifacts',
    includes: 'target/*.jar, dist/**/*',
    excludes: '**/*.log'
)
```

## 测试报告

### junit - JUnit 测试报告

```groovy
node {
    stage('Test') {
        sh 'mvn test'
        
        // 发布测试报告
        junit 'target/surefire-reports/*.xml'
        
        // 配置选项
        junit(
            testResults: 'target/surefire-reports/*.xml',
            allowEmptyResults: true,
            keepLongStdio: true
        )
    }
}
```

### publishHTML - 发布 HTML 报告

```groovy
node {
    stage('Generate Report') {
        sh 'mvn site'
        
        publishHTML([
            reportDir: 'target/site',
            reportFiles: 'index.html',
            reportName: 'Maven Site',
            keepAll: true,
            alwaysLinkToLastBuild: true
        ])
    }
}
```

## 通知

### emailext - 发送邮件

```groovy
node {
    try {
        stage('Build') {
            sh 'mvn clean package'
        }
        
        // 成功邮件
        emailext(
            subject: "✅ Build Success: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
            body: """
Build ${env.BUILD_NUMBER} completed successfully.

Build URL: ${env.BUILD_URL}
            """,
            to: 'team@example.com'
        )
        
    } catch (Exception e) {
        // 失败邮件
        emailext(
            subject: "❌ Build Failed: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
            body: """
Build ${env.BUILD_NUMBER} failed.

Error: ${e.getMessage()}
Build URL: ${env.BUILD_URL}
            """,
            to: 'team@example.com',
            attachLog: true
        )
        
        throw e
    }
}
```

## 凭证管理

### withCredentials - 使用凭证

```groovy
node {
    stage('Use Credentials') {
        // 用户名密码
        withCredentials([
            usernamePassword(
                credentialsId: 'docker-hub',
                usernameVariable: 'DOCKER_USER',
                passwordVariable: 'DOCKER_PASS'
            )
        ]) {
            sh '''
                docker login -u $DOCKER_USER -p $DOCKER_PASS
                docker push myapp:latest
            '''
        }
        
        // 字符串凭证
        withCredentials([
            string(credentialsId: 'api-token', variable: 'API_TOKEN')
        ]) {
            sh 'curl -H "Authorization: Bearer $API_TOKEN" https://api.example.com'
        }
        
        // SSH 私钥
        withCredentials([
            sshUserPrivateKey(
                credentialsId: 'ssh-key',
                keyFileVariable: 'SSH_KEY'
            )
        ]) {
            sh 'ssh -i $SSH_KEY user@server "deploy.sh"'
        }
        
        // 多个凭证
        withCredentials([
            usernamePassword(
                credentialsId: 'db-creds',
                usernameVariable: 'DB_USER',
                passwordVariable: 'DB_PASS'
            ),
            string(
                credentialsId: 'api-key',
                variable: 'API_KEY'
            )
        ]) {
            sh './deploy.sh'
        }
    }
}
```

## 实战示例

### 示例 1：完整的 CI/CD Pipeline

```groovy
properties([
    parameters([
        choice(name: 'ENVIRONMENT', choices: ['dev', 'staging', 'prod'])
    ])
])

node {
    def appName = 'myapp'
    def version = ''
    
    try {
        stage('Checkout') {
            checkout scm
            
            version = sh(
                returnStdout: true,
                script: 'git describe --tags --always'
            ).trim()
            
            echo "Building version: ${version}"
        }
        
        stage('Build') {
            sh 'mvn clean package -DskipTests'
            archiveArtifacts artifacts: 'target/*.jar'
        }
        
        stage('Test') {
            sh 'mvn test'
            junit 'target/surefire-reports/*.xml'
        }
        
        stage('Docker Build') {
            sh "docker build -t ${appName}:${version} ."
            sh "docker tag ${appName}:${version} ${appName}:latest"
        }
        
        stage('Push to Registry') {
            withCredentials([
                usernamePassword(
                    credentialsId: 'docker-hub',
                    usernameVariable: 'USER',
                    passwordVariable: 'PASS'
                )
            ]) {
                sh '''
                    docker login -u $USER -p $PASS
                    docker push ${appName}:${version}
                    docker push ${appName}:latest
                '''
            }
        }
        
        stage('Deploy') {
            if (params.ENVIRONMENT == 'prod') {
                input message: "Deploy to production?"
            }
            
            sh "./deploy.sh ${params.ENVIRONMENT} ${version}"
        }
        
        stage('Verify') {
            retry(5) {
                sleep 10
                sh "./health-check.sh ${params.ENVIRONMENT}"
            }
        }
        
        currentBuild.result = 'SUCCESS'
        
        emailext(
            subject: "✅ Deployment Success: ${appName} ${version}",
            body: "Successfully deployed ${appName} ${version} to ${params.ENVIRONMENT}",
            to: 'team@example.com'
        )
        
    } catch (Exception e) {
        currentBuild.result = 'FAILURE'
        
        emailext(
            subject: "❌ Deployment Failed: ${appName}",
            body: "Deployment failed: ${e.getMessage()}",
            to: 'team@example.com',
            attachLog: true
        )
        
        throw e
        
    } finally {
        stage('Cleanup') {
            sh 'docker system prune -f'
            cleanWs()
        }
    }
}
```

## 小结

常用步骤分类：

1. **基础步骤**: echo, sh, bat, error
2. **文件操作**: readFile, writeFile, readJSON, writeJSON, fileExists
3. **代码管理**: checkout, git
4. **构建触发**: build
5. **用户交互**: input, milestone
6. **制品管理**: archiveArtifacts, stash, unstash
7. **测试报告**: junit, publishHTML
8. **通知**: emailext
9. **凭证管理**: withCredentials

**下一步**：[变量和环境 →](./03-variables-environment.md)
