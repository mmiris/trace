# 错误处理和重试机制

> 构建健壮可靠的 CI/CD Pipeline

## 为什么错误处理如此重要？

在生产环境中，Pipeline 会遇到各种问题：
- 网络临时故障
- 资源暂时不可用
- 外部服务间歇性失败
- 并发冲突

**良好的错误处理可以让你的 Pipeline 更加健壮和可靠！**

## 错误处理层次

```
┌─────────────────────────────────────┐
│   Pipeline 级别错误处理               │
│   (try-catch, post actions)         │
├─────────────────────────────────────┤
│   Stage 级别错误处理                 │
│   (stage error handling)            │
├─────────────────────────────────────┤
│   Step 级别错误处理                  │
│   (catchError, retry)               │
├─────────────────────────────────────┤
│   Shell 脚本错误处理                 │
│   (set -e, trap)                    │
└─────────────────────────────────────┘
```

## Try-Catch 基础

### 基本用法

```groovy
node {
    stage('Try-Catch Basic') {
        try {
            // 可能失败的操作
            sh 'exit 1'
            echo "This won't be executed"
        } catch (Exception e) {
            // 捕获异常
            echo "Caught error: ${e.getMessage()}"
            echo "Build will continue"
        }
        
        echo "This will be executed"
    }
}
```

### 不同类型的异常

```groovy
node {
    stage('Exception Types') {
        try {
            sh 'exit 1'
        } catch (hudson.AbortException e) {
            // Shell 命令失败
            echo "Shell command failed: ${e}"
        } catch (Exception e) {
            // 其他异常
            echo "Other error: ${e}"
        }
    }
}
```

### 重新抛出异常

```groovy
node {
    stage('Rethrow Exception') {
        try {
            sh 'exit 1'
        } catch (Exception e) {
            echo "Caught error: ${e.getMessage()}"
            
            // 记录错误但继续抛出
            emailext subject: "Build Failed",
                     body: "Error: ${e.getMessage()}",
                     to: "team@example.com"
            
            // 重新抛出异常，标记构建失败
            throw e
        }
    }
}
```

## finally 块

```groovy
node {
    stage('Finally Block') {
        try {
            echo "Starting deployment"
            sh './deploy.sh'
        } catch (Exception e) {
            echo "Deployment failed: ${e}"
            currentBuild.result = 'FAILURE'
        } finally {
            // 无论成功还是失败都会执行
            echo "Cleaning up"
            sh '''
                docker-compose down
                rm -f temp_files/*
            '''
        }
    }
}
```

## catchError - 捕获但不失败

```groovy
node {
    stage('CatchError Example') {
        // 继续执行即使失败
        catchError(buildResult: 'SUCCESS', stageResult: 'FAILURE') {
            sh 'exit 1'
        }
        
        echo "This will still execute"
        
        // 实际用例：可选的清理步骤
        catchError(buildResult: 'SUCCESS', stageResult: 'UNSTABLE') {
            sh './optional-cleanup.sh'
        }
    }
}
```

### catchError 配置选项

```groovy
node {
    stage('CatchError Options') {
        // buildResult: 构建最终状态
        // stageResult: 当前 stage 状态
        
        catchError(
            buildResult: 'UNSTABLE',  // SUCCESS, UNSTABLE, FAILURE
            stageResult: 'FAILURE',
            message: 'Tests failed but build continues'
        ) {
            sh 'npm test'
        }
        
        // 即使测试失败，也继续部署到测试环境
        catchError(buildResult: 'SUCCESS') {
            sh 'deploy-to-test.sh'
        }
    }
}
```

## 重试机制

### retry - 简单重试

```groovy
node {
    stage('Simple Retry') {
        // 最多重试 3 次
        retry(3) {
            sh 'curl -f https://api.example.com/deploy'
        }
        
        // 实际用例：网络请求
        retry(5) {
            sh '''
                wget https://example.com/file.tar.gz || {
                    echo "Download failed, retrying..."
                    sleep 5
                    exit 1
                }
            '''
        }
    }
}
```

### 带延迟的重试

```groovy
node {
    stage('Retry with Delay') {
        def attempt = 0
        def maxAttempts = 3
        def success = false
        
        while (attempt < maxAttempts && !success) {
            attempt++
            
            try {
                echo "Attempt ${attempt}/${maxAttempts}"
                sh 'deploy.sh'
                success = true
            } catch (Exception e) {
                if (attempt < maxAttempts) {
                    echo "Failed, waiting before retry..."
                    sleep(time: 30, unit: 'SECONDS')
                } else {
                    throw e
                }
            }
        }
    }
}
```

### 指数退避重试

```groovy
def retryWithBackoff(int maxAttempts, Closure action) {
    def attempt = 0
    def delay = 1
    
    while (attempt < maxAttempts) {
        attempt++
        
        try {
            echo "Attempt ${attempt}/${maxAttempts}"
            action()
            return true
        } catch (Exception e) {
            if (attempt < maxAttempts) {
                echo "Failed, waiting ${delay} seconds before retry..."
                sleep(delay)
                delay = delay * 2  // 指数退避：1, 2, 4, 8, ...
            } else {
                echo "All attempts failed"
                throw e
            }
        }
    }
}

node {
    stage('Exponential Backoff') {
        retryWithBackoff(5) {
            sh 'curl -f https://api.example.com/deploy'
        }
    }
}
```

## timeout - 超时控制

### 基本超时

```groovy
node {
    stage('Basic Timeout') {
        // 5 分钟超时
        timeout(time: 5, unit: 'MINUTES') {
            sh 'long-running-task.sh'
        }
        
        // 不同单位
        timeout(time: 30, unit: 'SECONDS') {
            sh 'quick-task.sh'
        }
        
        timeout(time: 1, unit: 'HOURS') {
            sh 'very-long-task.sh'
        }
    }
}
```

### 超时与重试组合

```groovy
node {
    stage('Timeout with Retry') {
        retry(3) {
            timeout(time: 2, unit: 'MINUTES') {
                sh '''
                    echo "Starting deployment"
                    ./deploy.sh
                    echo "Deployment completed"
                '''
            }
        }
    }
}
```

### 超时后的操作

```groovy
node {
    stage('Timeout with Cleanup') {
        try {
            timeout(time: 5, unit: 'MINUTES') {
                sh './long-task.sh'
            }
        } catch (org.jenkinsci.plugins.workflow.steps.FlowInterruptedException e) {
            echo "Task timed out"
            
            // 清理操作
            sh '''
                killall long-task.sh || true
                cleanup.sh
            '''
            
            throw e
        }
    }
}
```

## Shell 脚本中的错误处理

### set 命令选项

```groovy
node {
    stage('Shell Error Handling') {
        sh '''
            #!/bin/bash
            
            # 核心错误处理设置
            set -e    # 遇到错误立即退出
            set -u    # 使用未定义变量时退出
            set -o pipefail  # 管道中任何命令失败都算失败
            
            # 组合形式
            set -euo pipefail
            
            # 示例
            ls /nonexistent  # 会导致脚本退出
            echo "This won't execute"
        '''
    }
}
```

### trap - 错误陷阱

```groovy
node {
    stage('Error Trap') {
        sh '''
            #!/bin/bash
            set -e
            
            # 设置错误陷阱
            trap 'echo "Error on line $LINENO"' ERR
            
            # 更详细的陷阱
            trap 'echo "Error occurred:"; echo "  Exit code: $?"; echo "  Line: $LINENO"; exit 1' ERR
            
            # 清理陷阱
            cleanup() {
                echo "Performing cleanup"
                rm -f /tmp/temp_*
                docker-compose down || true
            }
            trap cleanup EXIT
            
            # 脚本逻辑
            echo "Starting process"
            some_command
            echo "Process completed"
        '''
    }
}
```

### 命令级别的错误处理

```groovy
node {
    stage('Command Error Handling') {
        sh '''
            #!/bin/bash
            set -e
            
            # 方法 1：使用 || 
            curl https://api.example.com || {
                echo "API call failed"
                exit 1
            }
            
            # 方法 2：检查退出码
            if ! docker pull myimage:latest; then
                echo "Docker pull failed"
                exit 1
            fi
            
            # 方法 3：捕获并检查
            OUTPUT=$(command 2>&1) || {
                echo "Command failed: $OUTPUT"
                exit 1
            }
            
            # 方法 4：允许失败但记录
            deploy.sh || {
                FAILED=true
                echo "Deployment failed but continuing"
            }
            
            if [ "$FAILED" = "true" ]; then
                echo "Some operations failed"
                exit 1
            fi
        '''
    }
}
```

## post 块 - Pipeline 级别错误处理

### 基本 post 块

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
    
    post {
        always {
            // 总是执行
            echo "This always runs"
            cleanWs()
        }
        
        success {
            // 成功时执行
            echo "Build succeeded!"
            emailext to: "team@example.com",
                     subject: "Build Success",
                     body: "Build ${env.BUILD_NUMBER} succeeded"
        }
        
        failure {
            // 失败时执行
            echo "Build failed!"
            emailext to: "team@example.com",
                     subject: "Build Failed",
                     body: "Build ${env.BUILD_NUMBER} failed"
        }
        
        unstable {
            // 不稳定时执行（如测试失败）
            echo "Build is unstable"
        }
        
        aborted {
            // 被取消时执行
            echo "Build was aborted"
        }
        
        changed {
            // 状态改变时执行
            echo "Build status changed"
        }
    }
}
```

### stage 级别的 post

```groovy
pipeline {
    agent any
    
    stages {
        stage('Test') {
            steps {
                sh 'npm test'
            }
            
            post {
                failure {
                    echo "Tests failed"
                    archiveArtifacts artifacts: 'test-reports/**'
                }
                
                success {
                    echo "Tests passed"
                }
            }
        }
        
        stage('Deploy') {
            steps {
                sh './deploy.sh'
            }
            
            post {
                failure {
                    echo "Deployment failed, rolling back"
                    sh './rollback.sh'
                }
            }
        }
    }
}
```

## 实战示例

### 示例 1：健壮的部署 Pipeline

```groovy
def deployWithRetry(environment, maxAttempts = 3) {
    def attempt = 0
    def deployed = false
    
    while (attempt < maxAttempts && !deployed) {
        attempt++
        
        try {
            echo "Deployment attempt ${attempt}/${maxAttempts} to ${environment}"
            
            timeout(time: 10, unit: 'MINUTES') {
                sh """
                    set -euo pipefail
                    
                    echo "Deploying to ${environment}"
                    ./deploy.sh ${environment}
                    
                    echo "Verifying deployment"
                    ./verify-deployment.sh ${environment}
                """
            }
            
            deployed = true
            echo "Deployment successful"
            
        } catch (org.jenkinsci.plugins.workflow.steps.FlowInterruptedException e) {
            echo "Deployment timed out"
            
            // 清理
            sh "./cleanup.sh ${environment} || true"
            
            if (attempt >= maxAttempts) {
                throw new Exception("Deployment timed out after ${maxAttempts} attempts")
            }
            
        } catch (Exception e) {
            echo "Deployment failed: ${e.getMessage()}"
            
            // 回滚
            try {
                sh "./rollback.sh ${environment}"
            } catch (Exception rollbackError) {
                echo "Rollback also failed: ${rollbackError.getMessage()}"
            }
            
            if (attempt < maxAttempts) {
                def waitTime = attempt * 30
                echo "Waiting ${waitTime} seconds before retry"
                sleep(waitTime)
            } else {
                throw new Exception("Deployment failed after ${maxAttempts} attempts")
            }
        }
    }
    
    return deployed
}

node {
    try {
        stage('Build') {
            sh 'mvn clean package'
        }
        
        stage('Deploy to Staging') {
            deployWithRetry('staging')
        }
        
        stage('Integration Tests') {
            retry(2) {
                timeout(time: 30, unit: 'MINUTES') {
                    sh 'run-integration-tests.sh'
                }
            }
        }
        
        stage('Deploy to Production') {
            input message: "Deploy to production?"
            deployWithRetry('production', 5)
        }
        
    } catch (Exception e) {
        currentBuild.result = 'FAILURE'
        
        emailext subject: "Pipeline Failed: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                 body: """
Pipeline failed with error: ${e.getMessage()}

Build URL: ${env.BUILD_URL}
                 """,
                 to: "ops@example.com"
        
        throw e
        
    } finally {
        // 清理
        sh '''
            docker-compose down || true
            rm -rf temp/* || true
        '''
    }
}
```

### 示例 2：分级错误处理

```groovy
def executeWithFallback(primary, fallback) {
    try {
        echo "Attempting primary action"
        primary()
    } catch (Exception e) {
        echo "Primary action failed: ${e.getMessage()}"
        echo "Attempting fallback action"
        
        try {
            fallback()
        } catch (Exception fallbackError) {
            echo "Fallback also failed: ${fallbackError.getMessage()}"
            throw new Exception("Both primary and fallback actions failed")
        }
    }
}

node {
    stage('Deploy with Fallback') {
        executeWithFallback(
            // 主要部署方法
            {
                sh 'kubectl apply -f k8s-deployment.yaml'
                sh 'kubectl rollout status deployment/myapp'
            },
            // 备用部署方法
            {
                echo "Using Docker Swarm fallback"
                sh 'docker stack deploy -c docker-compose.yml myapp'
                sleep(30)
                sh 'docker service ls | grep myapp'
            }
        )
    }
}
```

### 示例 3：并行任务错误处理

```groovy
node {
    stage('Parallel Tests') {
        def testResults = [:]
        
        parallel(
            'Unit Tests': {
                try {
                    sh 'npm run test:unit'
                    testResults['unit'] = 'PASSED'
                } catch (Exception e) {
                    testResults['unit'] = 'FAILED'
                    echo "Unit tests failed: ${e.getMessage()}"
                }
            },
            'Integration Tests': {
                try {
                    sh 'npm run test:integration'
                    testResults['integration'] = 'PASSED'
                } catch (Exception e) {
                    testResults['integration'] = 'FAILED'
                    echo "Integration tests failed: ${e.getMessage()}"
                }
            },
            'E2E Tests': {
                try {
                    sh 'npm run test:e2e'
                    testResults['e2e'] = 'PASSED'
                } catch (Exception e) {
                    testResults['e2e'] = 'FAILED'
                    echo "E2E tests failed: ${e.getMessage()}"
                }
            }
        )
        
        // 评估结果
        echo "Test Results: ${testResults}"
        
        def failedTests = testResults.findAll { k, v -> v == 'FAILED' }
        if (failedTests) {
            def failedList = failedTests.keySet().join(', ')
            error("Tests failed: ${failedList}")
        }
    }
}
```

### 示例 4：资源清理保障

```groovy
class ResourceManager {
    def resources = []
    
    def acquire(name, acquireAction, releaseAction) {
        try {
            echo "Acquiring resource: ${name}"
            acquireAction()
            resources << [name: name, release: releaseAction]
        } catch (Exception e) {
            echo "Failed to acquire ${name}: ${e.getMessage()}"
            throw e
        }
    }
    
    def releaseAll() {
        echo "Releasing ${resources.size()} resources"
        resources.reverse().each { resource ->
            try {
                echo "Releasing ${resource.name}"
                resource.release()
            } catch (Exception e) {
                echo "Failed to release ${resource.name}: ${e.getMessage()}"
            }
        }
        resources.clear()
    }
}

node {
    def rm = new ResourceManager()
    
    try {
        stage('Setup Resources') {
            // 获取数据库
            rm.acquire(
                'test-database',
                { sh 'docker run -d --name test-db postgres' },
                { sh 'docker rm -f test-db' }
            )
            
            // 获取 Redis
            rm.acquire(
                'test-redis',
                { sh 'docker run -d --name test-redis redis' },
                { sh 'docker rm -f test-redis' }
            )
            
            // 部署应用
            rm.acquire(
                'test-app',
                { sh 'docker-compose up -d' },
                { sh 'docker-compose down' }
            )
        }
        
        stage('Run Tests') {
            sh 'npm test'
        }
        
    } catch (Exception e) {
        echo "Pipeline failed: ${e.getMessage()}"
        currentBuild.result = 'FAILURE'
        throw e
        
    } finally {
        stage('Cleanup') {
            rm.releaseAll()
        }
    }
}
```

## 错误通知

### Email 通知

```groovy
def sendErrorNotification(String errorMsg) {
    emailext(
        subject: "🔴 Build Failed: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
        body: """
<h2>Build Failed</h2>
<p><strong>Job:</strong> ${env.JOB_NAME}</p>
<p><strong>Build Number:</strong> ${env.BUILD_NUMBER}</p>
<p><strong>Build URL:</strong> <a href="${env.BUILD_URL}">${env.BUILD_URL}</a></p>
<p><strong>Error:</strong></p>
<pre>${errorMsg}</pre>
        """,
        mimeType: 'text/html',
        to: 'team@example.com',
        attachLog: true
    )
}

node {
    try {
        stage('Build') {
            sh 'mvn clean package'
        }
    } catch (Exception e) {
        sendErrorNotification(e.getMessage())
        throw e
    }
}
```

### Slack 通知

```groovy
def sendSlackNotification(String status, String message = '') {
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

node {
    try {
        stage('Build') {
            sh 'mvn clean package'
        }
        sendSlackNotification('SUCCESS')
        
    } catch (Exception e) {
        sendSlackNotification('FAILURE', "Error: ${e.getMessage()}")
        throw e
    }
}
```

## 最佳实践

### 1. 分层错误处理

```groovy
// ❌ 不好：一个大的 try-catch
try {
    stage('Build') { sh 'build.sh' }
    stage('Test') { sh 'test.sh' }
    stage('Deploy') { sh 'deploy.sh' }
} catch (Exception e) {
    echo "Something failed"
}

// ✅ 好：每个 stage 单独处理
stage('Build') {
    try {
        sh 'build.sh'
    } catch (Exception e) {
        echo "Build failed: ${e}"
        throw e
    }
}

stage('Test') {
    try {
        sh 'test.sh'
    } catch (Exception e) {
        echo "Test failed: ${e}"
        archiveArtifacts 'test-reports/**'
        throw e
    }
}
```

### 2. 明确的失败信息

```groovy
// ❌ 不好：模糊的错误信息
catch (Exception e) {
    echo "Error: ${e}"
}

// ✅ 好：详细的上下文信息
catch (Exception e) {
    echo """
==================================
Build Failed!
==================================
Stage: ${env.STAGE_NAME}
Job: ${env.JOB_NAME}
Build: ${env.BUILD_NUMBER}
Error: ${e.getMessage()}
Time: ${new Date()}
==================================
    """
}
```

### 3. 合理使用重试

```groovy
// ❌ 不好：对所有操作都重试
retry(5) {
    sh 'mvn clean install'  // 编译不应该重试
}

// ✅ 好：只对不稳定操作重试
sh 'mvn clean install'

retry(3) {
    sh 'curl -f https://api.example.com/deploy'  // 网络请求可以重试
}
```

### 4. 确保清理

```groovy
// ✅ 总是使用 finally 或 post 清理资源
try {
    sh 'docker-compose up -d'
    sh 'run-tests.sh'
} finally {
    sh 'docker-compose down'
}
```

## 小结

错误处理的关键要点：

1. **分层处理**：Pipeline、Stage、Step、Shell 不同层次
2. **合理重试**：只对临时性故障重试
3. **超时控制**：防止 Pipeline 无限等待
4. **资源清理**：使用 finally 或 post 确保清理
5. **详细日志**：记录足够的上下文信息
6. **及时通知**：失败时立即通知相关人员

**下一步**：[实战项目 →](../06-real-world-projects/README.md)
