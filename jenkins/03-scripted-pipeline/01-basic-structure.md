# Pipeline 基本结构

> 理解 Scripted Pipeline 的核心组成部分

## Scripted vs Declarative Pipeline

Jenkins Pipeline 有两种语法：

### Declarative Pipeline（声明式）
```groovy
pipeline {
    agent any
    stages {
        stage('Build') {
            steps {
                sh 'mvn clean package'
            }
        }
    }
}
```

**特点**：
- ✅ 结构化、更严格
- ✅ 适合简单标准化的 Pipeline
- ✅ 更好的语法检查
- ❌ 灵活性较低

### Scripted Pipeline（脚本式）
```groovy
node {
    stage('Build') {
        sh 'mvn clean package'
    }
}
```

**特点**：
- ✅ 完全的 Groovy 语言能力
- ✅ 极高的灵活性
- ✅ 适合复杂逻辑
- ❌ 需要更多编程知识

**本教程专注于 Scripted Pipeline**，因为你已经熟悉 Shell 脚本，需要更大的灵活性！

## 核心概念：node 和 stage

### node - 执行节点

```groovy
// 基本用法：在任意可用节点上执行
node {
    echo "Running on ${env.NODE_NAME}"
}

// 指定标签：在特定节点上执行
node('linux') {
    echo "Running on Linux node"
}

node('docker') {
    echo "Running on node with Docker"
}

// 多个标签（AND 关系）
node('linux && docker') {
    echo "Running on Linux node with Docker"
}
```

**node 的作用**：
1. 分配一个执行节点（executor）
2. 创建工作空间（workspace）
3. 在 node 块内的代码在该节点上执行

### stage - 阶段划分

```groovy
node {
    stage('Build') {
        echo "Building..."
        sh 'mvn clean package'
    }
    
    stage('Test') {
        echo "Testing..."
        sh 'mvn test'
    }
    
    stage('Deploy') {
        echo "Deploying..."
        sh './deploy.sh'
    }
}
```

**stage 的作用**：
1. 逻辑上划分 Pipeline 阶段
2. 在 Jenkins UI 中显示进度
3. 便于定位问题
4. 可以看到每个阶段的耗时

### node 和 stage 的组合

```groovy
// 模式 1：一个 node 包含多个 stage（最常见）
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh 'mvn clean package'
    }
    
    stage('Test') {
        sh 'mvn test'
    }
}

// 模式 2：不同 stage 在不同 node 上执行
stage('Build') {
    node('linux') {
        checkout scm
        sh 'mvn clean package'
        stash name: 'build-artifacts', includes: 'target/*.jar'
    }
}

stage('Deploy') {
    node('production') {
        unstash 'build-artifacts'
        sh './deploy.sh'
    }
}

// 模式 3：嵌套 node（较少用）
node('master') {
    stage('Prepare') {
        echo "Preparing on master"
    }
    
    node('worker') {
        stage('Build') {
            echo "Building on worker"
        }
    }
}
```

## 完整的 Pipeline 结构

### 最小化 Pipeline

```groovy
node {
    stage('Hello') {
        echo 'Hello, Jenkins!'
    }
}
```

### 标准结构

```groovy
// 可选：设置 Pipeline 属性
properties([
    buildDiscarder(logRotator(numToKeepStr: '10')),
    disableConcurrentBuilds()
])

node {
    try {
        // 签出代码
        stage('Checkout') {
            checkout scm
        }
        
        // 构建
        stage('Build') {
            sh 'mvn clean package'
        }
        
        // 测试
        stage('Test') {
            sh 'mvn test'
            junit 'target/surefire-reports/*.xml'
        }
        
        // 部署
        stage('Deploy') {
            sh './deploy.sh'
        }
        
        // 成功通知
        currentBuild.result = 'SUCCESS'
        
    } catch (Exception e) {
        // 失败处理
        currentBuild.result = 'FAILURE'
        echo "Build failed: ${e.getMessage()}"
        throw e
        
    } finally {
        // 清理
        cleanWs()
    }
}
```

### 企业级结构

```groovy
// Pipeline 配置
properties([
    parameters([
        choice(name: 'ENVIRONMENT', choices: ['dev', 'staging', 'prod']),
        string(name: 'VERSION', defaultValue: '1.0.0')
    ]),
    buildDiscarder(logRotator(numToKeepStr: '30', daysToKeepStr: '60'))
])

// 全局变量
def buildInfo = [:]

node {
    try {
        // 初始化
        stage('Initialize') {
            echo "=========================================="
            echo "Pipeline started"
            echo "Environment: ${params.ENVIRONMENT}"
            echo "Version: ${params.VERSION}"
            echo "=========================================="
            
            buildInfo.startTime = System.currentTimeMillis()
            buildInfo.branch = env.BRANCH_NAME
            buildInfo.buildNumber = env.BUILD_NUMBER
        }
        
        // 签出
        stage('Checkout') {
            checkout scm
            buildInfo.gitCommit = sh(
                returnStdout: true,
                script: 'git rev-parse HEAD'
            ).trim()
        }
        
        // 构建
        stage('Build') {
            sh """
                mvn clean package -DskipTests \
                    -Dversion=${params.VERSION}
            """
            archiveArtifacts artifacts: 'target/*.jar'
        }
        
        // 测试
        stage('Test') {
            parallel(
                'Unit Tests': {
                    sh 'mvn test'
                },
                'Integration Tests': {
                    sh 'mvn verify -Pintegration-tests'
                }
            )
            
            junit 'target/surefire-reports/*.xml'
        }
        
        // 代码质量
        stage('Quality') {
            sh 'mvn sonar:sonar'
        }
        
        // 部署
        stage('Deploy') {
            if (params.ENVIRONMENT == 'prod') {
                input message: "Deploy to production?"
            }
            
            sh "./deploy.sh ${params.ENVIRONMENT}"
        }
        
        // 验证
        stage('Verify') {
            retry(3) {
                sh "./health-check.sh ${params.ENVIRONMENT}"
            }
        }
        
        // 记录成功
        currentBuild.result = 'SUCCESS'
        buildInfo.endTime = System.currentTimeMillis()
        buildInfo.duration = buildInfo.endTime - buildInfo.startTime
        
        echo "Build completed successfully in ${buildInfo.duration}ms"
        
    } catch (Exception e) {
        currentBuild.result = 'FAILURE'
        echo "Build failed: ${e.getMessage()}"
        
        // 发送通知
        emailext(
            subject: "Build Failed: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
            body: "Build failed: ${e.getMessage()}",
            to: 'team@example.com'
        )
        
        throw e
        
    } finally {
        // 清理工作空间
        stage('Cleanup') {
            cleanWs()
        }
        
        // 记录构建信息
        if (buildInfo.gitCommit) {
            echo """
========================================
Build Information
========================================
Branch: ${buildInfo.branch}
Build: #${buildInfo.buildNumber}
Commit: ${buildInfo.gitCommit}
Duration: ${buildInfo.duration}ms
Result: ${currentBuild.result}
========================================
            """
        }
    }
}
```

## workspace - 工作空间

### 理解 workspace

```groovy
node {
    // workspace 是 node 自动分配的工作目录
    echo "Workspace: ${env.WORKSPACE}"
    // 输出类似：/var/jenkins_home/workspace/my-job
    
    // 所有文件操作都在 workspace 中
    sh 'pwd'  // 显示当前目录就是 workspace
    sh 'ls -la'
    
    // 创建文件
    writeFile file: 'test.txt', text: 'Hello'
    
    // 读取文件
    def content = readFile 'test.txt'
    echo content
}
```

### dir - 切换目录

```groovy
node {
    // 在子目录中执行
    dir('subdir') {
        sh 'pwd'  // /var/jenkins_home/workspace/my-job/subdir
        sh 'ls'
    }
    
    // 回到 workspace
    sh 'pwd'  // /var/jenkins_home/workspace/my-job
    
    // 实际用例：多模块项目
    dir('frontend') {
        sh 'npm install'
        sh 'npm run build'
    }
    
    dir('backend') {
        sh 'mvn clean package'
    }
}
```

### ws - 自定义工作空间

```groovy
// 使用自定义工作空间
ws('/tmp/my-custom-workspace') {
    echo "Working in custom workspace: ${env.WORKSPACE}"
    sh 'pwd'
}

// 用例：避免路径过长问题
ws("C:\\short\\path") {
    // Windows 构建，避免路径太长
    checkout scm
    bat 'build.bat'
}
```

## currentBuild - 构建对象

### 访问构建信息

```groovy
node {
    stage('Build Info') {
        echo "Job Name: ${currentBuild.fullDisplayName}"
        echo "Build Number: ${currentBuild.number}"
        echo "Build URL: ${currentBuild.absoluteUrl}"
        echo "Result: ${currentBuild.result}"
        echo "Duration: ${currentBuild.durationString}"
        
        // 修改构建信息
        currentBuild.description = "Version 1.0.0"
        currentBuild.displayName = "#${env.BUILD_NUMBER} - Production"
        
        // 设置构建结果
        currentBuild.result = 'SUCCESS'  // SUCCESS, UNSTABLE, FAILURE, ABORTED
    }
}
```

### 实用技巧

```groovy
node {
    stage('Build') {
        try {
            sh 'mvn clean package'
        } catch (Exception e) {
            // 设置为不稳定而不是失败
            currentBuild.result = 'UNSTABLE'
            echo "Build is unstable: ${e.getMessage()}"
        }
    }
    
    stage('Deploy') {
        // 根据构建结果决定是否部署
        if (currentBuild.result == 'SUCCESS') {
            sh './deploy.sh'
        } else {
            echo "Skipping deployment due to build status: ${currentBuild.result}"
        }
    }
}
```

## 实战示例

### 示例 1：多环境部署

```groovy
properties([
    parameters([
        choice(
            name: 'ENVIRONMENT',
            choices: ['dev', 'staging', 'prod'],
            description: 'Target environment'
        )
    ])
])

def envConfig = [
    dev: [
        node: 'linux',
        url: 'https://dev.example.com'
    ],
    staging: [
        node: 'linux',
        url: 'https://staging.example.com'
    ],
    prod: [
        node: 'production',
        url: 'https://example.com'
    ]
]

def config = envConfig[params.ENVIRONMENT]

node(config.node) {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh 'mvn clean package'
    }
    
    stage('Deploy') {
        if (params.ENVIRONMENT == 'prod') {
            input message: "Deploy to production?"
        }
        
        sh "./deploy.sh ${params.ENVIRONMENT}"
    }
    
    stage('Verify') {
        sh "curl -f ${config.url}/health"
    }
}
```

### 示例 2：矩阵构建

```groovy
def platforms = ['linux', 'windows', 'mac']
def versions = ['java-8', 'java-11', 'java-17']

stage('Matrix Build') {
    def builds = [:]
    
    platforms.each { platform ->
        versions.each { version ->
            def key = "${platform}-${version}"
            
            builds[key] = {
                node(platform) {
                    stage("Build ${key}") {
                        echo "Building on ${platform} with ${version}"
                        
                        checkout scm
                        
                        sh """
                            export JAVA_HOME=/opt/${version}
                            mvn clean package
                        """
                        
                        archiveArtifacts artifacts: "target/*-${key}.jar"
                    }
                }
            }
        }
    }
    
    parallel builds
}
```

### 示例 3：条件执行

```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh 'mvn clean package'
    }
    
    // 只在主分支执行部署
    if (env.BRANCH_NAME == 'master') {
        stage('Deploy to Production') {
            input message: "Deploy to production?"
            sh './deploy-prod.sh'
        }
    } else if (env.BRANCH_NAME == 'develop') {
        stage('Deploy to Staging') {
            sh './deploy-staging.sh'
        }
    } else {
        stage('Deploy to Dev') {
            sh './deploy-dev.sh'
        }
    }
    
    // 只在 Pull Request 执行代码审查
    if (env.CHANGE_ID) {
        stage('Code Review') {
            sh 'sonar-scanner -Dsonar.pullrequest.key=${CHANGE_ID}'
        }
    }
}
```

### 示例 4：资源锁定

```groovy
// 使用 Lockable Resources 插件
stage('Deploy') {
    lock(resource: 'production-deployment', quantity: 1) {
        node('production') {
            echo "Acquired lock, deploying..."
            sh './deploy.sh'
            
            // 部署完成后自动释放锁
        }
    }
}

// 多个资源锁
lock(resources: ['database', 'cache'], quantity: 2) {
    node {
        echo "Acquired both database and cache locks"
        sh './migration.sh'
    }
}
```

## 最佳实践

### 1. 合理划分 stage

```groovy
// ❌ 不好：所有操作在一个 stage
node {
    stage('Everything') {
        checkout scm
        sh 'mvn clean package'
        sh 'mvn test'
        sh './deploy.sh'
    }
}

// ✅ 好：清晰的阶段划分
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh 'mvn clean package'
    }
    
    stage('Test') {
        sh 'mvn test'
    }
    
    stage('Deploy') {
        sh './deploy.sh'
    }
}
```

### 2. 使用 try-catch-finally

```groovy
node {
    try {
        stage('Build') {
            sh 'mvn clean package'
        }
    } catch (Exception e) {
        currentBuild.result = 'FAILURE'
        throw e
    } finally {
        stage('Cleanup') {
            cleanWs()
        }
    }
}
```

### 3. 设置超时

```groovy
// 整个 Pipeline 超时
timeout(time: 1, unit: 'HOURS') {
    node {
        stage('Build') {
            sh 'mvn clean package'
        }
    }
}

// 单个 stage 超时
node {
    stage('Build') {
        timeout(time: 30, unit: 'MINUTES') {
            sh 'mvn clean package'
        }
    }
}
```

### 4. 添加时间戳

```groovy
// 使用 timestamps 插件
timestamps {
    node {
        stage('Build') {
            echo "Starting build"
            sh 'mvn clean package'
        }
    }
}
```

## 小结

Pipeline 基本结构的关键点：

1. **node**: 分配执行节点，创建工作空间
2. **stage**: 划分逻辑阶段，便于查看进度
3. **workspace**: node 自动分配的工作目录
4. **currentBuild**: 访问和修改构建信息
5. **结构化**: 使用 try-catch-finally 处理错误
6. **超时控制**: 防止 Pipeline 无限运行

**下一步**：[常用步骤 →](./02-common-steps.md)
