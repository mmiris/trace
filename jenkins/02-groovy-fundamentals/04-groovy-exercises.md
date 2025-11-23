# Groovy 实战练习

> 通过实际练习巩固 Groovy 基础知识

## 如何使用本练习

1. **尝试自己完成**：不要直接看答案
2. **在 Jenkins 中测试**：创建一个测试 Pipeline 运行代码
3. **理解原理**：不只是记住答案，要理解为什么这样写
4. **扩展练习**：尝试改进和扩展题目

## 练习 1：基础语法

### 题目 1.1：变量和字符串

编写一个函数 `buildInfo`，接受应用名称和版本号，返回格式化的构建信息。

```groovy
// 期望输出：
// Application: myapp
// Version: 1.0.0
// Build: #123
// Date: 2025-10-25

def buildInfo(appName, version) {
    // 你的代码
}

// 测试
echo buildInfo("myapp", "1.0.0")
```

<details>
<summary>💡 提示</summary>

使用字符串插值 `${variable}`，通过 `env.BUILD_NUMBER` 获取构建号。
</details>

<details>
<summary>✅ 答案</summary>

```groovy
def buildInfo(appName, version) {
    def buildNum = env.BUILD_NUMBER ?: 'unknown'
    def date = new Date().format('yyyy-MM-dd')
    
    return """
Application: ${appName}
Version: ${version}
Build: #${buildNum}
Date: ${date}
""".trim()
}

node {
    echo buildInfo("myapp", "1.0.0")
}
```
</details>

### 题目 1.2：条件判断

编写函数 `getEnvironment`，根据分支名称返回部署环境：
- `master` → `production`
- `develop` → `staging`
- 其他 → `development`

```groovy
def getEnvironment(branch) {
    // 你的代码
}

// 测试
echo getEnvironment("master")     // production
echo getEnvironment("develop")    // staging
echo getEnvironment("feature-x")  // development
```

<details>
<summary>✅ 答案</summary>

```groovy
def getEnvironment(branch) {
    if (branch == 'master') {
        return 'production'
    } else if (branch == 'develop') {
        return 'staging'
    } else {
        return 'development'
    }
}

// 或使用三元运算符
def getEnvironment2(branch) {
    branch == 'master' ? 'production' : 
    branch == 'develop' ? 'staging' : 
    'development'
}

// 或使用 switch
def getEnvironment3(branch) {
    switch(branch) {
        case 'master':
            return 'production'
        case 'develop':
            return 'staging'
        default:
            return 'development'
    }
}
```
</details>

## 练习 2：集合操作

### 题目 2.1：List 过滤

有一个服务器列表，筛选出所有生产环境的服务器（名称包含 `prod`）。

```groovy
def servers = [
    'dev-web-1',
    'prod-web-1',
    'prod-web-2',
    'staging-api-1',
    'prod-api-1'
]

def prodServers = // 你的代码

echo prodServers  // [prod-web-1, prod-web-2, prod-api-1]
```

<details>
<summary>✅ 答案</summary>

```groovy
def servers = [
    'dev-web-1',
    'prod-web-1',
    'prod-web-2',
    'staging-api-1',
    'prod-api-1'
]

// 方法 1: findAll
def prodServers = servers.findAll { it.contains('prod') }

// 方法 2: grep (使用正则)
def prodServers2 = servers.grep(~/.*prod.*/)

echo prodServers  // [prod-web-1, prod-web-2, prod-api-1]
```
</details>

### 题目 2.2：List 转换

将服务器列表转换为 URL 列表，格式：`http://[server]:8080`

```groovy
def servers = ['web1', 'web2', 'api1']

def urls = // 你的代码

echo urls  // [http://web1:8080, http://web2:8080, http://api1:8080]
```

<details>
<summary>✅ 答案</summary>

```groovy
def servers = ['web1', 'web2', 'api1']

def urls = servers.collect { "http://${it}:8080" }

echo urls
```
</details>

### 题目 2.3：Map 操作

创建一个配置 Map，包含多个环境的设置，编写函数获取指定环境的配置。

```groovy
def configs = [
    dev: [host: 'dev.example.com', port: 8080],
    staging: [host: 'staging.example.com', port: 8080],
    prod: [host: 'example.com', port: 443]
]

def getConfig(env) {
    // 你的代码，如果环境不存在返回默认配置
}

echo getConfig('prod')      // [host:example.com, port:443]
echo getConfig('unknown')   // 默认配置
```

<details>
<summary>✅ 答案</summary>

```groovy
def configs = [
    dev: [host: 'dev.example.com', port: 8080],
    staging: [host: 'staging.example.com', port: 8080],
    prod: [host: 'example.com', port: 443]
]

def getConfig(env) {
    def defaultConfig = [host: 'localhost', port: 8080]
    return configs[env] ?: defaultConfig
}

node {
    echo getConfig('prod').toString()
    echo getConfig('unknown').toString()
}
```
</details>

### 题目 2.4：复杂数据处理

给定构建结果列表，计算统计信息：总数、成功数、失败数、平均耗时。

```groovy
def results = [
    [name: 'unit-tests', status: 'SUCCESS', duration: 120],
    [name: 'integration-tests', status: 'SUCCESS', duration: 300],
    [name: 'e2e-tests', status: 'FAILURE', duration: 180],
    [name: 'security-scan', status: 'SUCCESS', duration: 240]
]

def getStats(results) {
    // 你的代码
}

// 期望返回：
// [total: 4, success: 3, failure: 1, avgDuration: 210]
```

<details>
<summary>✅ 答案</summary>

```groovy
def results = [
    [name: 'unit-tests', status: 'SUCCESS', duration: 120],
    [name: 'integration-tests', status: 'SUCCESS', duration: 300],
    [name: 'e2e-tests', status: 'FAILURE', duration: 180],
    [name: 'security-scan', status: 'SUCCESS', duration: 240]
]

def getStats(results) {
    def total = results.size()
    def success = results.count { it.status == 'SUCCESS' }
    def failure = results.count { it.status == 'FAILURE' }
    def avgDuration = results.sum { it.duration } / total
    
    return [
        total: total,
        success: success,
        failure: failure,
        avgDuration: avgDuration
    ]
}

node {
    echo getStats(results).toString()
}
```
</details>

## 练习 3：函数和闭包

### 题目 3.1：高阶函数

编写 `times` 函数，接受数字 n 和一个闭包，执行闭包 n 次。

```groovy
def times(int n, Closure action) {
    // 你的代码
}

// 测试
times(3) {
    echo "Hello"
}

// 输出：
// Hello
// Hello
// Hello
```

<details>
<summary>✅ 答案</summary>

```groovy
def times(int n, Closure action) {
    (1..n).each { action() }
}

// 或带索引
def timesWithIndex(int n, Closure action) {
    (1..n).each { i -> action(i) }
}

node {
    times(3) {
        echo "Hello"
    }
    
    timesWithIndex(3) { i ->
        echo "Iteration ${i}"
    }
}
```
</details>

### 题目 3.2：函数组合

编写 `retry` 函数，自动重试失败的操作，支持配置重试次数和延迟。

```groovy
def retry(int maxAttempts, int delaySeconds, Closure action) {
    // 你的代码
}

// 测试
node {
    retry(3, 5) {
        sh 'curl -f https://api.example.com'
    }
}
```

<details>
<summary>✅ 答案</summary>

```groovy
def retry(int maxAttempts, int delaySeconds, Closure action) {
    def attempt = 0
    
    while (attempt < maxAttempts) {
        attempt++
        
        try {
            echo "Attempt ${attempt}/${maxAttempts}"
            action()
            echo "Success!"
            return
        } catch (Exception e) {
            if (attempt >= maxAttempts) {
                echo "All attempts failed"
                throw e
            }
            
            echo "Attempt ${attempt} failed: ${e.getMessage()}"
            echo "Waiting ${delaySeconds} seconds before retry..."
            sleep(delaySeconds)
        }
    }
}

node {
    retry(3, 5) {
        sh 'curl -f https://api.example.com'
    }
}
```
</details>

### 题目 3.3：闭包作用域

解释以下代码的输出，并修复问题。

```groovy
node {
    def closures = []
    
    for (int i = 0; i < 3; i++) {
        closures << { echo "Number: ${i}" }
    }
    
    closures.each { it() }
    
    // 为什么输出都是 3？如何修复？
}
```

<details>
<summary>✅ 答案和解释</summary>

**问题**：所有闭包都引用同一个变量 `i`，当闭包执行时，循环已经结束，`i` 的值是 3。

**解决方案**：

```groovy
node {
    def closures = []
    
    // 方法 1: 使用 each 而不是 for
    (0..2).each { i ->
        closures << { echo "Number: ${i}" }
    }
    
    closures.each { it() }
    
    // 方法 2: 创建局部变量副本
    closures = []
    for (int i = 0; i < 3; i++) {
        def index = i  // 创建局部副本
        closures << { echo "Number: ${index}" }
    }
    
    closures.each { it() }
}
```
</details>

## 练习 4：实战项目

### 题目 4.1：部署脚本

编写完整的部署脚本，要求：
1. 支持多个环境（dev, staging, prod）
2. 支持多个服务器部署
3. 包含健康检查
4. 失败自动回滚

<details>
<summary>✅ 答案</summary>

```groovy
def deployConfig = [
    dev: [
        servers: ['dev-web-1', 'dev-web-2'],
        port: 8080,
        healthPath: '/health'
    ],
    staging: [
        servers: ['staging-web-1', 'staging-web-2'],
        port: 8080,
        healthPath: '/health'
    ],
    prod: [
        servers: ['prod-web-1', 'prod-web-2', 'prod-web-3'],
        port: 443,
        healthPath: '/health'
    ]
]

def deploy(environment, artifactPath) {
    def config = deployConfig[environment]
    if (!config) {
        error("Unknown environment: ${environment}")
    }
    
    echo "Deploying to ${environment}"
    
    def deployedServers = []
    
    try {
        config.servers.each { server ->
            echo "Deploying to ${server}"
            
            // 备份当前版本
            sh "ssh ${server} 'cp /opt/app/app.jar /opt/app/app.jar.backup'"
            
            // 部署新版本
            sh "scp ${artifactPath} ${server}:/opt/app/app.jar"
            sh "ssh ${server} 'systemctl restart app'"
            
            // 等待服务启动
            sleep(10)
            
            // 健康检查
            def healthUrl = "http://${server}:${config.port}${config.healthPath}"
            retry(5) {
                sh "curl -f ${healthUrl}"
            }
            
            deployedServers << server
            echo "${server} deployed successfully"
        }
        
        echo "Deployment to ${environment} completed successfully"
        
    } catch (Exception e) {
        echo "Deployment failed: ${e.getMessage()}"
        
        // 回滚已部署的服务器
        deployedServers.each { server ->
            echo "Rolling back ${server}"
            try {
                sh "ssh ${server} 'mv /opt/app/app.jar.backup /opt/app/app.jar'"
                sh "ssh ${server} 'systemctl restart app'"
            } catch (Exception rollbackError) {
                echo "Rollback failed for ${server}: ${rollbackError.getMessage()}"
            }
        }
        
        throw e
    }
}

node {
    stage('Build') {
        sh 'mvn clean package'
    }
    
    stage('Deploy to Dev') {
        deploy('dev', 'target/app.jar')
    }
    
    stage('Deploy to Staging') {
        input message: "Deploy to staging?"
        deploy('staging', 'target/app.jar')
    }
    
    stage('Deploy to Production') {
        input message: "Deploy to production?"
        deploy('prod', 'target/app.jar')
    }
}
```
</details>

### 题目 4.2：并行测试执行器

编写并行测试执行器，要求：
1. 支持多种测试类型（单元、集成、E2E）
2. 并行执行所有测试
3. 收集所有测试结果
4. 生成汇总报告

<details>
<summary>✅ 答案</summary>

```groovy
class TestResult {
    String name
    String status
    int duration
    String message
}

def runTests() {
    def testSuites = [
        'Unit Tests': {
            runTestSuite('unit', 'npm run test:unit')
        },
        'Integration Tests': {
            runTestSuite('integration', 'npm run test:integration')
        },
        'E2E Tests': {
            runTestSuite('e2e', 'npm run test:e2e')
        },
        'Security Scan': {
            runTestSuite('security', 'npm run test:security')
        }
    ]
    
    def results = [:]
    def parallelStages = [:]
    
    testSuites.each { name, testClosure ->
        parallelStages[name] = {
            node {
                def result = testClosure()
                results[name] = result
            }
        }
    }
    
    parallel parallelStages
    
    return results
}

def runTestSuite(name, command) {
    def startTime = System.currentTimeMillis()
    def result = new TestResult(name: name)
    
    try {
        echo "Running ${name} tests"
        sh command
        result.status = 'PASSED'
        result.message = 'All tests passed'
    } catch (Exception e) {
        result.status = 'FAILED'
        result.message = e.getMessage()
    } finally {
        result.duration = System.currentTimeMillis() - startTime
    }
    
    return result
}

def generateReport(results) {
    def total = results.size()
    def passed = results.count { k, v -> v.status == 'PASSED' }
    def failed = results.count { k, v -> v.status == 'FAILED' }
    def totalDuration = results.sum { k, v -> v.duration }
    
    def report = """
========================================
Test Results Summary
========================================
Total Suites: ${total}
Passed: ${passed}
Failed: ${failed}
Total Duration: ${totalDuration}ms
========================================

Details:
"""
    
    results.each { name, result ->
        def icon = result.status == 'PASSED' ? '✅' : '❌'
        report += "${icon} ${name}: ${result.status} (${result.duration}ms)\n"
        if (result.status == 'FAILED') {
            report += "   Error: ${result.message}\n"
        }
    }
    
    return report
}

node {
    stage('Setup') {
        checkout scm
        sh 'npm install'
    }
    
    stage('Run Tests') {
        def results = runTests()
        
        def report = generateReport(results)
        echo report
        
        writeFile file: 'test-report.txt', text: report
        archiveArtifacts artifacts: 'test-report.txt'
        
        // 如果有失败，标记构建为失败
        def hasFailed = results.any { k, v -> v.status == 'FAILED' }
        if (hasFailed) {
            error("Some tests failed")
        }
    }
}
```
</details>

### 题目 4.3：配置驱动的 Pipeline

创建一个配置驱动的 Pipeline，从 JSON 文件读取配置并执行。

配置文件 `pipeline-config.json`:
```json
{
  "stages": [
    {
      "name": "Build",
      "steps": [
        {"type": "sh", "command": "mvn clean package"},
        {"type": "archive", "artifacts": "target/*.jar"}
      ]
    },
    {
      "name": "Test",
      "parallel": [
        {"name": "Unit Tests", "command": "mvn test"},
        {"name": "Integration Tests", "command": "mvn verify"}
      ]
    },
    {
      "name": "Deploy",
      "condition": "branch == 'master'",
      "steps": [
        {"type": "sh", "command": "kubectl apply -f deployment.yaml"}
      ]
    }
  ]
}
```

<details>
<summary>✅ 答案</summary>

```groovy
def loadPipelineConfig() {
    def configText = readFile 'pipeline-config.json'
    return readJSON text: configText
}

def executeStep(step) {
    switch(step.type) {
        case 'sh':
            sh step.command
            break
        case 'archive':
            archiveArtifacts artifacts: step.artifacts
            break
        case 'echo':
            echo step.message
            break
        default:
            echo "Unknown step type: ${step.type}"
    }
}

def evaluateCondition(condition) {
    if (!condition) {
        return true
    }
    
    // 简单的条件评估
    def branch = env.BRANCH_NAME
    
    // 使用 Groovy 的 evaluate
    return evaluate(condition)
}

def executePipeline(config) {
    config.stages.each { stageConfig ->
        stage(stageConfig.name) {
            // 检查条件
            if (!evaluateCondition(stageConfig.condition)) {
                echo "Skipping stage ${stageConfig.name} (condition not met)"
                return
            }
            
            // 检查是否是并行执行
            if (stageConfig.parallel) {
                def parallelStages = [:]
                
                stageConfig.parallel.each { parallelConfig ->
                    parallelStages[parallelConfig.name] = {
                        node {
                            sh parallelConfig.command
                        }
                    }
                }
                
                parallel parallelStages
                
            } else if (stageConfig.steps) {
                // 顺序执行步骤
                stageConfig.steps.each { step ->
                    executeStep(step)
                }
            }
        }
    }
}

node {
    stage('Load Config') {
        checkout scm
        def config = loadPipelineConfig()
        
        echo "Pipeline configuration loaded"
        echo "Total stages: ${config.stages.size()}"
        
        executePipeline(config)
    }
}
```
</details>

## 挑战题

### 挑战 1：动态 Pipeline 生成器

编写一个系统，根据仓库内容自动检测项目类型并生成对应的 Pipeline。

要求：
- 检测 `pom.xml` → Maven 项目
- 检测 `package.json` → Node.js 项目
- 检测 `Dockerfile` → Docker 项目
- 自动生成构建、测试、部署步骤

<details>
<summary>💡 提示</summary>

使用 `fileExists()` 检查文件，根据文件类型返回不同的构建策略。
</details>

### 挑战 2：智能重试系统

编写智能重试系统，特点：
- 根据错误类型决定是否重试
- 实现指数退避
- 记录所有重试历史
- 支持重试回调

### 挑战 3：Pipeline 监控和告警

创建 Pipeline 监控系统：
- 记录每个 stage 的执行时间
- 与历史数据对比，发现异常
- 超过阈值自动告警
- 生成性能趋势报告

## 学习建议

1. **逐个完成练习**：不要跳过基础题
2. **多次实践**：在真实 Jenkins 环境中运行
3. **理解而非记忆**：理解每个概念的原理
4. **扩展练习**：基于题目创建自己的变体
5. **阅读文档**：查阅 Groovy 官方文档深入学习

## 下一步

完成这些练习后，你应该：
- ✅ 熟练使用 Groovy 基本语法
- ✅ 掌握 List 和 Map 操作
- ✅ 理解函数和闭包
- ✅ 能编写实用的 Pipeline 辅助函数

**继续学习**：[Scripted Pipeline 核心 →](../03-scripted-pipeline/README.md)
