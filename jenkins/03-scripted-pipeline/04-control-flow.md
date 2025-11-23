# 控制流

> 掌握 Pipeline 中的条件判断、循环和并行执行

## 条件语句

### if-else 基础

```groovy
node {
    stage('Conditional Build') {
        def branch = env.BRANCH_NAME
        
        if (branch == 'master') {
            echo "Building production version"
            sh 'mvn clean package -Pprod'
        } else if (branch == 'develop') {
            echo "Building staging version"
            sh 'mvn clean package -Pstaging'
        } else {
            echo "Building development version"
            sh 'mvn clean package -Pdev'
        }
    }
}
```

### 三元运算符

```groovy
node {
    stage('Ternary Operator') {
        def branch = env.BRANCH_NAME
        
        // 基本三元运算符
        def environment = (branch == 'master') ? 'prod' : 'dev'
        echo "Environment: ${environment}"
        
        // 嵌套三元运算符
        def env = (branch == 'master') ? 'prod' : 
                  (branch == 'develop') ? 'staging' : 
                  'dev'
        
        echo "Environment: ${env}"
        
        // 实际用例
        def skipTests = params.SKIP_TESTS ? '-DskipTests' : ''
        sh "mvn clean package ${skipTests}"
    }
}
```

### Elvis 运算符（?: ）

```groovy
node {
    stage('Elvis Operator') {
        // 提供默认值
        def version = params.VERSION ?: '1.0.0'
        def environment = env.DEPLOY_ENV ?: 'dev'
        
        echo "Version: ${version}"
        echo "Environment: ${environment}"
        
        // 实际用例
        def buildNum = env.BUILD_NUMBER ?: 'local'
        def tag = "v${version}-build${buildNum}"
        
        sh "docker build -t myapp:${tag} ."
    }
}
```

### switch-case

```groovy
node {
    stage('Switch Case') {
        def environment = params.ENVIRONMENT
        
        switch(environment) {
            case 'dev':
                echo "Deploying to development"
                sh './deploy-dev.sh'
                break
            
            case 'staging':
                echo "Deploying to staging"
                sh './deploy-staging.sh'
                break
            
            case 'prod':
                echo "Deploying to production"
                input message: "Confirm production deployment?"
                sh './deploy-prod.sh'
                break
            
            default:
                error("Unknown environment: ${environment}")
        }
    }
}
```

### 条件 stage 执行

```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh 'mvn clean package'
    }
    
    // 只在特定条件下执行
    if (env.BRANCH_NAME == 'master') {
        stage('Deploy to Production') {
            input message: "Deploy to production?"
            sh './deploy-prod.sh'
        }
    }
    
    // 使用函数包装
    if (shouldDeployToStaging()) {
        stage('Deploy to Staging') {
            sh './deploy-staging.sh'
        }
    }
}

def shouldDeployToStaging() {
    return env.BRANCH_NAME == 'develop' && params.AUTO_DEPLOY
}
```

### when 条件（模拟 Declarative 语法）

```groovy
def when(condition, Closure body) {
    if (condition) {
        body()
    }
}

node {
    stage('Build') {
        sh 'mvn clean package'
    }
    
    when(env.BRANCH_NAME == 'master') {
        stage('Deploy to Production') {
            sh './deploy-prod.sh'
        }
    }
    
    when(params.RUN_TESTS) {
        stage('Run Tests') {
            sh 'mvn test'
        }
    }
}
```

## 循环

### for 循环

```groovy
node {
    stage('For Loop') {
        // 基本 for 循环
        for (int i = 0; i < 3; i++) {
            echo "Iteration ${i}"
        }
        
        // 遍历列表
        def servers = ['server1', 'server2', 'server3']
        for (server in servers) {
            echo "Deploying to ${server}"
            sh "deploy.sh ${server}"
        }
        
        // 遍历范围
        for (i in 1..5) {
            echo "Number: ${i}"
        }
    }
}
```

### each 循环（推荐）

```groovy
node {
    stage('Each Loop') {
        def servers = ['server1', 'server2', 'server3']
        
        // 基本 each
        servers.each { server ->
            echo "Processing ${server}"
            sh "deploy.sh ${server}"
        }
        
        // each with index
        servers.eachWithIndex { server, index ->
            echo "${index + 1}. Deploying to ${server}"
            sh "deploy.sh ${server}"
        }
        
        // 遍历 Map
        def environments = [
            dev: 'dev.example.com',
            staging: 'staging.example.com',
            prod: 'example.com'
        ]
        
        environments.each { env, url ->
            echo "Environment: ${env}, URL: ${url}"
        }
    }
}
```

### while 循环

```groovy
node {
    stage('While Loop') {
        def attempt = 0
        def maxAttempts = 5
        def success = false
        
        while (attempt < maxAttempts && !success) {
            attempt++
            
            try {
                echo "Attempt ${attempt}/${maxAttempts}"
                sh 'curl -f https://api.example.com/health'
                success = true
            } catch (Exception e) {
                if (attempt < maxAttempts) {
                    echo "Failed, retrying..."
                    sleep(10)
                } else {
                    error("All attempts failed")
                }
            }
        }
    }
}
```

### 循环控制

```groovy
node {
    stage('Loop Control') {
        def servers = ['server1', 'server2', 'server3', 'server4']
        
        // 使用 break（需要标签）
        def found = false
        for (server in servers) {
            if (server == 'server3') {
                echo "Found ${server}"
                found = true
                break
            }
        }
        
        // 使用 continue
        servers.each { server ->
            if (server == 'server2') {
                echo "Skipping ${server}"
                return  // 在闭包中，return 等同于 continue
            }
            
            echo "Processing ${server}"
        }
        
        // 提前退出（使用异常）
        try {
            servers.each { server ->
                if (server == 'server3') {
                    throw new Exception("Stop at ${server}")
                }
                echo "Processing ${server}"
            }
        } catch (Exception e) {
            echo "Loop stopped: ${e.getMessage()}"
        }
    }
}
```

## 并行执行

### parallel 基础

```groovy
node {
    stage('Parallel Tests') {
        parallel(
            'Unit Tests': {
                echo "Running unit tests"
                sh 'mvn test'
            },
            'Integration Tests': {
                echo "Running integration tests"
                sh 'mvn verify -Pintegration'
            },
            'Code Quality': {
                echo "Running code quality checks"
                sh 'sonar-scanner'
            }
        )
    }
}
```

### 动态并行任务

```groovy
node {
    stage('Dynamic Parallel') {
        def servers = ['server1', 'server2', 'server3']
        
        // 生成并行任务 Map
        def parallelStages = [:]
        
        servers.each { server ->
            parallelStages["Deploy to ${server}"] = {
                node {
                    echo "Deploying to ${server}"
                    sh "deploy.sh ${server}"
                    
                    echo "Health check for ${server}"
                    sh "health-check.sh ${server}"
                }
            }
        }
        
        // 执行并行任务
        parallel parallelStages
    }
}
```

### 并行构建矩阵

```groovy
node {
    stage('Matrix Build') {
        def platforms = ['linux', 'windows', 'mac']
        def javaVersions = ['8', '11', '17']
        
        def builds = [:]
        
        platforms.each { platform ->
            javaVersions.each { version ->
                def key = "${platform}-java${version}"
                
                builds[key] = {
                    node(platform) {
                        stage("Build ${key}") {
                            echo "Building on ${platform} with Java ${version}"
                            
                            checkout scm
                            
                            sh """
                                export JAVA_HOME=/opt/java${version}
                                mvn clean package
                            """
                            
                            archiveArtifacts artifacts: "target/*.jar"
                        }
                    }
                }
            }
        }
        
        parallel builds
    }
}
```

### 并行错误处理

```groovy
node {
    stage('Parallel with Error Handling') {
        def results = [:]
        def tasks = [
            'Task 1': { sh 'task1.sh' },
            'Task 2': { sh 'task2.sh' },
            'Task 3': { sh 'task3.sh' }
        ]
        
        def parallelTasks = [:]
        
        tasks.each { name, task ->
            parallelTasks[name] = {
                try {
                    echo "Running ${name}"
                    task()
                    results[name] = 'SUCCESS'
                } catch (Exception e) {
                    echo "${name} failed: ${e.getMessage()}"
                    results[name] = 'FAILURE'
                }
            }
        }
        
        parallel parallelTasks
        
        // 评估结果
        echo "Results: ${results}"
        
        def failures = results.findAll { k, v -> v == 'FAILURE' }
        if (failures) {
            error("${failures.size()} task(s) failed: ${failures.keySet()}")
        }
    }
}
```

### failFast 选项

```groovy
node {
    stage('Parallel with Fail Fast') {
        parallel(
            failFast: true,  // 一个失败就停止所有
            'Task 1': {
                sleep 5
                echo "Task 1 completed"
            },
            'Task 2': {
                sleep 2
                error("Task 2 failed")
            },
            'Task 3': {
                sleep 10
                echo "Task 3 completed"  // 不会执行
            }
        )
    }
}
```

## 异常处理与控制流

### try-catch 高级用法

```groovy
node {
    stage('Advanced Error Handling') {
        def stages = ['Build', 'Test', 'Deploy']
        def failedStage = null
        
        try {
            stages.each { stageName ->
                stage(stageName) {
                    try {
                        echo "Executing ${stageName}"
                        
                        if (stageName == 'Test') {
                            // 模拟失败
                            sh 'exit 1'
                        }
                        
                    } catch (Exception e) {
                        failedStage = stageName
                        throw e
                    }
                }
            }
            
        } catch (Exception e) {
            echo "Pipeline failed at stage: ${failedStage}"
            echo "Error: ${e.getMessage()}"
            
            // 根据失败的阶段采取不同行动
            if (failedStage == 'Build') {
                echo "Build failed, notifying developers"
            } else if (failedStage == 'Test') {
                echo "Tests failed, archiving test reports"
                archiveArtifacts artifacts: 'target/surefire-reports/**'
            }
            
            currentBuild.result = 'FAILURE'
            throw e
        }
    }
}
```

### 自定义控制流函数

```groovy
// 重试函数
def retryWithDelay(int attempts, int delay, Closure action) {
    def attempt = 0
    
    while (attempt < attempts) {
        attempt++
        
        try {
            echo "Attempt ${attempt}/${attempts}"
            action()
            return
        } catch (Exception e) {
            if (attempt >= attempts) {
                throw e
            }
            echo "Failed, waiting ${delay}s before retry"
            sleep(delay)
        }
    }
}

// 超时执行
def executeWithTimeout(int minutes, Closure action) {
    timeout(time: minutes, unit: 'MINUTES') {
        action()
    }
}

// 条件执行
def executeIf(condition, Closure action) {
    if (condition) {
        action()
    }
}

node {
    stage('Deploy') {
        retryWithDelay(3, 10) {
            sh 'curl -f https://api.example.com/deploy'
        }
    }
    
    stage('Test') {
        executeWithTimeout(30) {
            sh 'mvn test'
        }
    }
    
    executeIf(env.BRANCH_NAME == 'master') {
        stage('Deploy to Production') {
            sh './deploy-prod.sh'
        }
    }
}
```

## 实战示例

### 示例 1：智能部署流程

```groovy
def deploymentStages = [
    dev: {
        echo "Deploying to dev (automatic)"
        sh './deploy.sh dev'
    },
    staging: {
        echo "Deploying to staging"
        input message: "Deploy to staging?"
        sh './deploy.sh staging'
    },
    prod: {
        echo "Deploying to production"
        input message: "Deploy to production?", submitter: 'ops-team'
        sh './deploy.sh prod'
    }
}

node {
    stage('Build') {
        checkout scm
        sh 'mvn clean package'
    }
    
    stage('Test') {
        sh 'mvn test'
    }
    
    // 根据分支决定部署目标
    def environment = 'dev'
    
    if (env.BRANCH_NAME == 'master') {
        environment = 'prod'
    } else if (env.BRANCH_NAME == 'develop') {
        environment = 'staging'
    }
    
    stage("Deploy to ${environment}") {
        deploymentStages[environment]()
    }
    
    // 验证部署
    stage('Verify') {
        retryWithDelay(5, 10) {
            sh "./health-check.sh ${environment}"
        }
    }
}
```

### 示例 2：分批部署

```groovy
def batchDeploy(servers, batchSize) {
    def batches = servers.collate(batchSize)
    
    batches.eachWithIndex { batch, index ->
        stage("Deploy Batch ${index + 1}") {
            echo "Deploying to batch ${index + 1}: ${batch}"
            
            def parallelDeploys = [:]
            
            batch.each { server ->
                parallelDeploys["Deploy to ${server}"] = {
                    node {
                        echo "Deploying to ${server}"
                        sh "deploy.sh ${server}"
                        
                        echo "Verifying ${server}"
                        retry(3) {
                            sh "health-check.sh ${server}"
                        }
                    }
                }
            }
            
            parallel parallelDeploys
            
            // 等待这批服务器稳定
            if (index < batches.size() - 1) {
                echo "Waiting 30s before next batch"
                sleep(30)
            }
        }
    }
}

node {
    stage('Build') {
        sh 'mvn clean package'
    }
    
    stage('Deploy') {
        def servers = [
            'web1', 'web2', 'web3', 'web4', 'web5',
            'web6', 'web7', 'web8', 'web9', 'web10'
        ]
        
        // 每批 3 台服务器
        batchDeploy(servers, 3)
    }
}
```

### 示例 3：条件测试执行

```groovy
def testSuites = [
    unit: [
        enabled: true,
        command: 'mvn test'
    ],
    integration: [
        enabled: params.RUN_INTEGRATION_TESTS,
        command: 'mvn verify -Pintegration'
    ],
    e2e: [
        enabled: env.BRANCH_NAME in ['master', 'develop'],
        command: 'npm run test:e2e'
    ],
    performance: [
        enabled: env.BRANCH_NAME == 'master',
        command: './performance-tests.sh'
    ]
]

node {
    stage('Build') {
        checkout scm
        sh 'mvn clean package -DskipTests'
    }
    
    stage('Tests') {
        def parallelTests = [:]
        
        testSuites.each { name, config ->
            if (config.enabled) {
                parallelTests["${name} tests"] = {
                    node {
                        try {
                            echo "Running ${name} tests"
                            sh config.command
                        } catch (Exception e) {
                            echo "${name} tests failed: ${e.getMessage()}"
                            currentBuild.result = 'UNSTABLE'
                        }
                    }
                }
            } else {
                echo "Skipping ${name} tests (not enabled)"
            }
        }
        
        if (parallelTests) {
            parallel parallelTests
        } else {
            echo "No tests enabled"
        }
    }
}
```

### 示例 4：灰度发布

```groovy
def canaryDeploy(servers, canaryPercent) {
    def canaryCount = Math.max(1, (servers.size() * canaryPercent / 100).toInteger())
    def canaryServers = servers.take(canaryCount)
    def remainingServers = servers.drop(canaryCount)
    
    stage('Deploy Canary') {
        echo "Deploying to ${canaryCount} canary servers (${canaryPercent}%)"
        
        canaryServers.each { server ->
            echo "Deploying to canary: ${server}"
            sh "deploy.sh ${server}"
        }
        
        echo "Canary deployment completed"
    }
    
    stage('Monitor Canary') {
        echo "Monitoring canary servers for 5 minutes"
        sleep(300)
        
        // 检查错误率
        def errorRate = sh(
            returnStdout: true,
            script: './check-error-rate.sh'
        ).trim().toFloat()
        
        if (errorRate > 5.0) {
            error("Canary error rate too high: ${errorRate}%")
        }
        
        echo "✅ Canary looks healthy (error rate: ${errorRate}%)"
    }
    
    stage('Full Deployment') {
        input message: "Proceed with full deployment?"
        
        def parallelDeploys = [:]
        
        remainingServers.each { server ->
            parallelDeploys["Deploy to ${server}"] = {
                node {
                    sh "deploy.sh ${server}"
                }
            }
        }
        
        parallel parallelDeploys
    }
}

node {
    stage('Build') {
        sh 'mvn clean package'
    }
    
    stage('Canary Deployment') {
        def servers = (1..10).collect { "web${it}" }
        canaryDeploy(servers, 20)  // 20% 灰度
    }
}
```

### 示例 5：复杂条件控制

```groovy
def shouldDeploy() {
    // 只在工作日部署
    def dayOfWeek = new Date().format('EEEE')
    if (!(dayOfWeek in ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'])) {
        echo "Skipping deployment on ${dayOfWeek}"
        return false
    }
    
    // 只在工作时间部署
    def hour = new Date().format('HH').toInteger()
    if (hour < 9 || hour > 17) {
        echo "Skipping deployment outside business hours (${hour}:00)"
        return false
    }
    
    // 检查是否有其他部署正在进行
    def runningDeployments = sh(
        returnStdout: true,
        script: 'kubectl get deployments -o json | jq ".items[].status.conditions[] | select(.type==\\"Progressing\\" and .status==\\"True\\")" | wc -l'
    ).trim().toInteger()
    
    if (runningDeployments > 0) {
        echo "Other deployments in progress: ${runningDeployments}"
        return false
    }
    
    return true
}

node {
    stage('Build') {
        checkout scm
        sh 'mvn clean package'
    }
    
    if (shouldDeploy()) {
        stage('Deploy') {
            echo "All conditions met, deploying..."
            sh './deploy.sh'
        }
    } else {
        echo "Deployment conditions not met, skipping"
    }
}
```

## 最佳实践

### 1. 使用函数封装复杂逻辑

```groovy
// ❌ 不好：复杂逻辑直接写在 Pipeline 中
node {
    if (env.BRANCH_NAME == 'master' && params.DEPLOY_PROD && !params.SKIP_TESTS) {
        // ... 部署逻辑
    }
}

// ✅ 好：封装为函数
def shouldDeployToProduction() {
    return env.BRANCH_NAME == 'master' && 
           params.DEPLOY_PROD && 
           !params.SKIP_TESTS
}

node {
    if (shouldDeployToProduction()) {
        stage('Deploy to Production') {
            // ... 部署逻辑
        }
    }
}
```

### 2. 避免深层嵌套

```groovy
// ❌ 不好：深层嵌套
node {
    if (condition1) {
        if (condition2) {
            if (condition3) {
                // ... 操作
            }
        }
    }
}

// ✅ 好：提前返回
node {
    if (!condition1) return
    if (!condition2) return
    if (!condition3) return
    
    // ... 操作
}
```

### 3. 并行任务使用独立 node

```groovy
// ✅ 好：每个并行任务使用独立 node
parallel(
    'Task 1': {
        node {
            // Task 1 的操作
        }
    },
    'Task 2': {
        node {
            // Task 2 的操作
        }
    }
)
```

## 小结

控制流的关键点：

1. **条件**: if-else, switch, 三元运算符, Elvis 运算符
2. **循环**: for, each, while，优先使用 each
3. **并行**: parallel 执行多个任务，动态生成并行任务
4. **异常**: try-catch-finally 处理错误
5. **自定义**: 封装常用控制流模式为函数
6. **最佳实践**: 避免深层嵌套，使用函数简化逻辑

**下一步**：[高级主题 →](../05-advanced-topics/README.md)
