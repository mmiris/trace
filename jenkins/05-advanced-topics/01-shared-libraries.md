# 共享库（Shared Libraries）

> 创建可重用的 Pipeline 代码库，提升团队效率

## 为什么需要共享库？

在多个项目中，你会发现很多重复的 Pipeline 代码：
- 相同的部署逻辑
- 相同的通知机制
- 相同的错误处理
- 相同的工具函数

**共享库让你一次编写，到处使用！**

## 共享库结构

### 标准目录结构

```
my-shared-library/
├── vars/                    # 全局变量（Pipeline 步骤）
│   ├── deployToK8s.groovy
│   ├── sendNotification.groovy
│   └── buildDocker.groovy
├── src/                     # Groovy 类库
│   └── org/
│       └── mycompany/
│           ├── Build.groovy
│           └── Deploy.groovy
└── resources/               # 资源文件
    ├── templates/
    │   └── Jenkinsfile.template
    └── scripts/
        └── deploy.sh
```

### vars/ - 全局步骤

`vars/` 目录中的文件定义全局可用的步骤：

```groovy
// vars/sayHello.groovy
def call(String name = 'World') {
    echo "Hello, ${name}!"
}
```

使用：
```groovy
@Library('my-shared-library') _

pipeline {
    agent any
    stages {
        stage('Hello') {
            steps {
                sayHello('Jenkins')
            }
        }
    }
}
```

### src/ - Groovy 类

`src/` 目录中的文件是标准 Groovy 类：

```groovy
// src/org/mycompany/Build.groovy
package org.mycompany

class Build {
    def script
    
    Build(script) {
        this.script = script
    }
    
    def mvn(String goals) {
        script.sh "mvn ${goals}"
    }
    
    def docker(String image, String tag) {
        script.sh "docker build -t ${image}:${tag} ."
    }
}
```

使用：
```groovy
@Library('my-shared-library') _
import org.mycompany.Build

node {
    def build = new Build(this)
    build.mvn('clean package')
    build.docker('myapp', '1.0.0')
}
```

### resources/ - 资源文件

```groovy
// vars/loadTemplate.groovy
def call(String templateName) {
    def template = libraryResource "templates/${templateName}"
    return template
}
```

使用：
```groovy
def template = loadTemplate('deployment.yaml')
writeFile file: 'deployment.yaml', text: template
```

## 创建共享库

### 步骤 1：创建 Git 仓库

```bash
mkdir jenkins-shared-library
cd jenkins-shared-library
git init

mkdir -p vars src/org/mycompany resources

git add .
git commit -m "Initial commit"
git remote add origin https://github.com/mycompany/jenkins-shared-library.git
git push -u origin master
```

### 步骤 2：编写库代码

**vars/deployApp.groovy**:
```groovy
def call(Map config) {
    node {
        stage('Checkout') {
            checkout scm
        }
        
        stage('Build') {
            sh "mvn clean package"
        }
        
        stage('Test') {
            sh "mvn test"
            junit 'target/surefire-reports/*.xml'
        }
        
        stage('Deploy') {
            sh "./deploy.sh ${config.environment}"
        }
        
        stage('Verify') {
            retry(3) {
                sh "./health-check.sh ${config.environment}"
            }
        }
    }
}
```

**vars/sendSlackNotification.groovy**:
```groovy
def call(String status, String message = '') {
    def color = status == 'SUCCESS' ? 'good' : 'danger'
    def emoji = status == 'SUCCESS' ? ':white_check_mark:' : ':x:'
    
    slackSend(
        channel: '#ci-cd',
        color: color,
        message: """
${emoji} *${status}*: ${env.JOB_NAME} #${env.BUILD_NUMBER}
${message}
<${env.BUILD_URL}|View Build>
        """
    )
}
```

**src/org/mycompany/Docker.groovy**:
```groovy
package org.mycompany

class Docker implements Serializable {
    def script
    
    Docker(script) {
        this.script = script
    }
    
    def build(String image, String tag, String dockerfile = 'Dockerfile') {
        script.sh "docker build -f ${dockerfile} -t ${image}:${tag} ."
    }
    
    def push(String image, String tag) {
        script.sh "docker push ${image}:${tag}"
    }
    
    def run(String image, String tag, Map options = [:]) {
        def cmd = "docker run"
        
        if (options.detach) {
            cmd += " -d"
        }
        
        if (options.ports) {
            options.ports.each { host, container ->
                cmd += " -p ${host}:${container}"
            }
        }
        
        if (options.env) {
            options.env.each { key, value ->
                cmd += " -e ${key}=${value}"
            }
        }
        
        cmd += " ${image}:${tag}"
        
        script.sh cmd
    }
}
```

### 步骤 3：配置 Jenkins

1. **Jenkins → Manage Jenkins → Configure System**
2. **找到 Global Pipeline Libraries**
3. **添加库**：
   - Name: `my-shared-library`
   - Default version: `master`
   - Retrieval method: Modern SCM
   - Source Code Management: Git
   - Project Repository: `https://github.com/mycompany/jenkins-shared-library.git`

## 使用共享库

### 基本使用

```groovy
@Library('my-shared-library') _

// 使用 vars/ 中的步骤
deployApp(environment: 'production')
```

### 指定版本

```groovy
// 使用特定分支
@Library('my-shared-library@develop') _

// 使用特定标签
@Library('my-shared-library@v1.0.0') _

// 使用特定 commit
@Library('my-shared-library@abc1234') _
```

### 导入类

```groovy
@Library('my-shared-library') _
import org.mycompany.Docker

node {
    def docker = new Docker(this)
    
    stage('Build') {
        docker.build('myapp', '1.0.0')
    }
    
    stage('Push') {
        docker.push('myapp', '1.0.0')
    }
    
    stage('Run') {
        docker.run('myapp', '1.0.0', [
            detach: true,
            ports: [8080: 8080],
            env: [
                'JAVA_OPTS': '-Xmx512m',
                'ENV': 'production'
            ]
        ])
    }
}
```

### 多个库

```groovy
@Library(['library1', 'library2']) _

// 或分别导入
@Library('library1') _
@Library('library2') _
```

## 实战示例

### 示例 1：标准化部署流程

**vars/standardDeploy.groovy**:
```groovy
def call(Map config) {
    // 设置默认值
    config.buildTool = config.buildTool ?: 'maven'
    config.testCommand = config.testCommand ?: 'test'
    config.deployScript = config.deployScript ?: './deploy.sh'
    
    node {
        def buildInfo = [:]
        
        try {
            stage('Checkout') {
                checkout scm
                buildInfo.commit = sh(
                    returnStdout: true,
                    script: 'git rev-parse HEAD'
                ).trim()
            }
            
            stage('Build') {
                switch(config.buildTool) {
                    case 'maven':
                        sh 'mvn clean package -DskipTests'
                        break
                    case 'gradle':
                        sh './gradlew clean build -x test'
                        break
                    case 'npm':
                        sh 'npm install && npm run build'
                        break
                    default:
                        error("Unsupported build tool: ${config.buildTool}")
                }
                
                archiveArtifacts artifacts: config.artifacts ?: '**/*.jar'
            }
            
            stage('Test') {
                switch(config.buildTool) {
                    case 'maven':
                        sh "mvn ${config.testCommand}"
                        junit 'target/surefire-reports/*.xml'
                        break
                    case 'gradle':
                        sh "./gradlew ${config.testCommand}"
                        junit 'build/test-results/test/*.xml'
                        break
                    case 'npm':
                        sh "npm run ${config.testCommand}"
                        break
                }
            }
            
            if (config.environment) {
                stage("Deploy to ${config.environment}") {
                    if (config.environment == 'prod') {
                        input message: "Deploy to production?"
                    }
                    
                    sh "${config.deployScript} ${config.environment}"
                }
                
                stage('Verify') {
                    retry(5) {
                        sleep 10
                        sh "./health-check.sh ${config.environment}"
                    }
                }
            }
            
            currentBuild.result = 'SUCCESS'
            sendSlackNotification('SUCCESS', "Deployed ${buildInfo.commit}")
            
        } catch (Exception e) {
            currentBuild.result = 'FAILURE'
            sendSlackNotification('FAILURE', "Error: ${e.getMessage()}")
            throw e
        }
    }
}
```

使用：
```groovy
@Library('my-shared-library') _

standardDeploy(
    buildTool: 'maven',
    testCommand: 'test',
    artifacts: 'target/*.jar',
    environment: 'production'
)
```

### 示例 2：Docker 构建和推送

**vars/dockerBuildPush.groovy**:
```groovy
def call(Map config) {
    node {
        stage('Checkout') {
            checkout scm
        }
        
        def version = config.version ?: env.BUILD_NUMBER
        def imageName = config.imageName ?: env.JOB_BASE_NAME.toLowerCase()
        def registry = config.registry ?: ''
        def fullImage = registry ? "${registry}/${imageName}" : imageName
        
        stage('Build Docker Image') {
            sh "docker build -t ${fullImage}:${version} ."
            sh "docker tag ${fullImage}:${version} ${fullImage}:latest"
        }
        
        stage('Push to Registry') {
            if (config.credentialsId) {
                withCredentials([
                    usernamePassword(
                        credentialsId: config.credentialsId,
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS'
                    )
                ]) {
                    sh """
                        echo \$DOCKER_PASS | docker login ${registry} -u \$DOCKER_USER --password-stdin
                        docker push ${fullImage}:${version}
                        docker push ${fullImage}:latest
                    """
                }
            } else {
                sh "docker push ${fullImage}:${version}"
                sh "docker push ${fullImage}:latest"
            }
        }
        
        return [
            image: fullImage,
            version: version
        ]
    }
}
```

使用：
```groovy
@Library('my-shared-library') _

def imageInfo = dockerBuildPush(
    imageName: 'myapp',
    version: '1.0.0',
    registry: 'docker.io/mycompany',
    credentialsId: 'dockerhub-creds'
)

echo "Built image: ${imageInfo.image}:${imageInfo.version}"
```

### 示例 3：Kubernetes 部署

**vars/deployToK8s.groovy**:
```groovy
def call(Map config) {
    node {
        stage('Deploy to Kubernetes') {
            withCredentials([
                file(credentialsId: config.kubeconfig, variable: 'KUBECONFIG')
            ]) {
                // 更新 deployment
                sh """
                    kubectl --kubeconfig=\$KUBECONFIG \\
                        set image deployment/${config.deployment} \\
                        ${config.container}=${config.image}:${config.version} \\
                        -n ${config.namespace}
                """
                
                // 等待 rollout 完成
                timeout(time: 10, unit: 'MINUTES') {
                    sh """
                        kubectl --kubeconfig=\$KUBECONFIG \\
                            rollout status deployment/${config.deployment} \\
                            -n ${config.namespace}
                    """
                }
                
                // 验证部署
                def pods = sh(
                    returnStdout: true,
                    script: """
                        kubectl --kubeconfig=\$KUBECONFIG \\
                            get pods -l app=${config.deployment} \\
                            -n ${config.namespace} \\
                            -o jsonpath='{.items[*].status.phase}'
                    """
                ).trim()
                
                if (!pods.contains('Running')) {
                    error("Deployment verification failed: ${pods}")
                }
                
                echo "✅ Deployment successful!"
            }
        }
    }
}
```

使用：
```groovy
@Library('my-shared-library') _

deployToK8s(
    kubeconfig: 'k8s-prod',
    namespace: 'production',
    deployment: 'myapp',
    container: 'myapp',
    image: 'myapp',
    version: '1.0.0'
)
```

### 示例 4：通用工具类

**src/org/mycompany/Utils.groovy**:
```groovy
package org.mycompany

class Utils implements Serializable {
    def script
    
    Utils(script) {
        this.script = script
    }
    
    def getGitInfo() {
        return [
            commit: script.sh(
                returnStdout: true,
                script: 'git rev-parse HEAD'
            ).trim(),
            branch: script.sh(
                returnStdout: true,
                script: 'git rev-parse --abbrev-ref HEAD'
            ).trim(),
            author: script.sh(
                returnStdout: true,
                script: 'git log -1 --format="%an"'
            ).trim()
        ]
    }
    
    def retryWithBackoff(int maxAttempts, Closure action) {
        def attempt = 0
        def delay = 1
        
        while (attempt < maxAttempts) {
            attempt++
            
            try {
                script.echo "Attempt ${attempt}/${maxAttempts}"
                action()
                return
            } catch (Exception e) {
                if (attempt >= maxAttempts) {
                    throw e
                }
                script.echo "Failed, waiting ${delay}s"
                script.sleep(delay)
                delay = delay * 2
            }
        }
    }
    
    def loadConfig(String environment) {
        def configFile = "config/${environment}.json"
        
        if (!script.fileExists(configFile)) {
            script.error("Config not found: ${configFile}")
        }
        
        return script.readJSON(file: configFile)
    }
}
```

使用：
```groovy
@Library('my-shared-library') _
import org.mycompany.Utils

node {
    def utils = new Utils(this)
    
    stage('Get Git Info') {
        def gitInfo = utils.getGitInfo()
        echo "Commit: ${gitInfo.commit}"
        echo "Branch: ${gitInfo.branch}"
        echo "Author: ${gitInfo.author}"
    }
    
    stage('Deploy') {
        utils.retryWithBackoff(5) {
            sh 'curl -f https://api.example.com/deploy'
        }
    }
    
    stage('Load Config') {
        def config = utils.loadConfig('production')
        echo "Config: ${config}"
    }
}
```

## 版本管理

### 使用语义化版本

```groovy
// 开发版本
@Library('my-shared-library@develop') _

// 稳定版本
@Library('my-shared-library@v1.0.0') _

// 最新版本
@Library('my-shared-library@master') _
```

### Git 标签策略

```bash
# 创建版本标签
git tag -a v1.0.0 -m "Version 1.0.0"
git push origin v1.0.0

# 创建预发布版本
git tag -a v1.1.0-rc1 -m "Release Candidate 1"
git push origin v1.1.0-rc1
```

## 最佳实践

### 1. 保持向后兼容

```groovy
// ✅ 好：保持兼容性
def call(Map config) {
    // 旧参数兼容
    config.environment = config.environment ?: config.env
    
    // 提供默认值
    config.timeout = config.timeout ?: 10
}
```

### 2. 充分的文档

```groovy
/**
 * 部署应用到指定环境
 * 
 * @param config 配置参数
 *   - environment: 目标环境 (必需)
 *   - version: 版本号 (可选，默认使用 BUILD_NUMBER)
 *   - skipTests: 是否跳过测试 (可选，默认 false)
 * 
 * 示例：
 * deployApp(
 *     environment: 'production',
 *     version: '1.0.0',
 *     skipTests: false
 * )
 */
def call(Map config) {
    // 实现...
}
```

### 3. 错误处理

```groovy
def call(Map config) {
    // 验证必需参数
    if (!config.environment) {
        error("Parameter 'environment' is required")
    }
    
    // 验证参数值
    def validEnvs = ['dev', 'staging', 'prod']
    if (!(config.environment in validEnvs)) {
        error("Invalid environment: ${config.environment}. Must be one of: ${validEnvs}")
    }
    
    // 实现...
}
```

### 4. 测试

创建测试 Pipeline：

```groovy
// test/Jenkinsfile
@Library('my-shared-library') _

node {
    stage('Test Deploy Function') {
        try {
            deployApp(environment: 'test')
            echo "✅ Test passed"
        } catch (Exception e) {
            echo "❌ Test failed: ${e.getMessage()}"
            throw e
        }
    }
}
```

## 小结

共享库的关键点：

1. **结构**: vars/, src/, resources/ 三个目录
2. **vars/**: 定义全局可用的 Pipeline 步骤
3. **src/**: 编写可重用的 Groovy 类
4. **版本**: 使用 Git 标签管理版本
5. **最佳实践**: 文档、测试、向后兼容

**下一步**：[并行构建 →](./02-parallel-builds.md)
