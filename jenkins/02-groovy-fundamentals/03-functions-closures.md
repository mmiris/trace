# 函数和闭包

> 深入理解闭包，编写更优雅的 Pipeline 代码

## 为什么闭包如此重要？

在 Jenkins Pipeline 中，你会频繁看到和使用闭包：
- `stage { }` - 闭包定义 stage 内容
- `node { }` - 闭包定义在哪里执行
- `parallel { }` - 闭包定义并行任务
- `each { }` - 闭包定义遍历操作

**理解闭包是掌握 Groovy 和 Pipeline 的关键！**

## 函数基础

### 定义函数

```groovy
// Python 对比
// Python:
//   def greet(name):
//       return f"Hello, {name}"

// Groovy: 几乎一样
def greet(name) {
    return "Hello, ${name}"
}

// 调用
echo greet("World")  // Hello, World

// return 可以省略（最后一个表达式自动返回）
def add(a, b) {
    a + b  // 自动返回
}

echo add(3, 5)  // 8
```

### 参数类型和默认值

```groovy
// 带类型声明（可选但推荐）
def multiply(int a, int b) {
    a * b
}

// 默认参数值
def greet(name = "Guest") {
    "Hello, ${name}"
}

echo greet()         // Hello, Guest
echo greet("Alice")  // Hello, Alice

// 多个默认参数
def createServer(host, port = 8080, ssl = false) {
    [host: host, port: port, ssl: ssl]
}

echo createServer("localhost")           // [host:localhost, port:8080, ssl:false]
echo createServer("example.com", 443, true)  // [host:example.com, port:443, ssl:true]
```

### 函数在 Pipeline 中

```groovy
// 定义可重用函数
def deployToServer(server, appPath) {
    echo "Deploying to ${server}"
    sh """
        scp ${appPath} ${server}:/opt/app/
        ssh ${server} 'systemctl restart app'
    """
}

def healthCheck(server, port = 8080) {
    def url = "http://${server}:${port}/health"
    retry(3) {
        sh "curl -f ${url}"
    }
    echo "Health check passed for ${server}"
}

node {
    stage('Build') {
        sh 'mvn clean package'
    }
    
    stage('Deploy') {
        def servers = ['server1', 'server2', 'server3']
        
        servers.each { server ->
            deployToServer(server, 'target/app.jar')
            healthCheck(server)
        }
    }
}
```

## 闭包（Closure）入门

### 什么是闭包？

```groovy
// 闭包是一个可以传递的代码块
def closure = { 
    echo "This is a closure"
}

// 调用闭包
closure()  // This is a closure

// 或使用 call()
closure.call()  // This is a closure
```

### 闭包 vs 函数

```groovy
// 函数：有名字的代码块
def myFunction() {
    echo "This is a function"
}

// 闭包：可以赋值给变量的代码块
def myClosure = {
    echo "This is a closure"
}

// 关键区别：闭包可以作为参数传递！
def executeTask(task) {
    echo "Starting task"
    task()  // 执行传入的闭包
    echo "Task completed"
}

executeTask {
    echo "Doing something"
}
```

### 闭包参数

```groovy
node {
    stage('Closure Parameters') {
        // 单个参数（使用默认名称 it）
        def greet = { 
            echo "Hello, ${it}"
        }
        greet("World")  // Hello, World
        
        // 明确声明参数
        def greet2 = { name ->
            echo "Hello, ${name}"
        }
        greet2("Alice")  // Hello, Alice
        
        // 多个参数
        def calculate = { a, b ->
            echo "Result: ${a + b}"
        }
        calculate(3, 5)  // Result: 8
        
        // 带类型的参数
        def multiply = { int a, int b ->
            a * b
        }
        echo multiply(4, 5)  // 20
    }
}
```

## 闭包的强大之处

### 1. 作为参数传递

```groovy
// 这就是为什么 each、collect 等如此灵活！
def numbers = [1, 2, 3, 4, 5]

// each 接受一个闭包
numbers.each { num ->
    echo "Number: ${num}"
}

// collect 也接受闭包
def doubled = numbers.collect { it * 2 }
echo doubled  // [2, 4, 6, 8, 10]

// findAll 也接受闭包
def evens = numbers.findAll { it % 2 == 0 }
echo evens  // [2, 4]
```

### 2. 访问外部变量（闭包特性）

```groovy
node {
    stage('Closure Scope') {
        def multiplier = 10
        
        // 闭包可以访问外部变量
        def multiply = { num ->
            num * multiplier  // 访问外部的 multiplier
        }
        
        echo multiply(5)  // 50
        
        // 实际用例：配置驱动
        def environment = 'production'
        
        def deployConfig = { server ->
            echo "Deploying to ${server} in ${environment} mode"
            sh "deploy.sh ${server} --env=${environment}"
        }
        
        deployConfig('server1')
    }
}
```

### 3. 代码块作为参数（DSL 风格）

```groovy
// 这就是 Pipeline 语法的基础！
def withRetry(int attempts, Closure action) {
    def attempt = 0
    def success = false
    
    while (attempt < attempts && !success) {
        attempt++
        try {
            echo "Attempt ${attempt}/${attempts}"
            action()  // 执行传入的闭包
            success = true
        } catch (Exception e) {
            if (attempt >= attempts) {
                throw e
            }
            sleep(5)
        }
    }
}

node {
    stage('Deploy with Retry') {
        // 使用我们的函数
        withRetry(3) {
            sh 'curl -f https://api.example.com/deploy'
        }
    }
}
```

## 实战示例：构建 DSL

### 示例 1：资源管理器

```groovy
class Resource {
    String name
    Closure acquire
    Closure release
    boolean acquired = false
}

def withResource(String name, Closure acquireAction, Closure releaseAction, Closure body) {
    def resource = new Resource(
        name: name,
        acquire: acquireAction,
        release: releaseAction
    )
    
    try {
        echo "Acquiring resource: ${resource.name}"
        resource.acquire()
        resource.acquired = true
        
        body()  // 执行用户代码
        
    } finally {
        if (resource.acquired) {
            echo "Releasing resource: ${resource.name}"
            resource.release()
        }
    }
}

node {
    stage('Using Resources') {
        withResource('database',
            // 获取资源
            { sh 'docker run -d --name test-db postgres' },
            // 释放资源
            { sh 'docker rm -f test-db' }
        ) {
            // 使用资源
            echo "Running tests with database"
            sh 'npm test'
        }
    }
}
```

### 示例 2：计时器

```groovy
def measureTime(String name, Closure action) {
    def startTime = System.currentTimeMillis()
    
    try {
        echo "▶ Starting: ${name}"
        def result = action()
        return result
    } finally {
        def duration = System.currentTimeMillis() - startTime
        echo "⏱ ${name} completed in ${duration}ms"
    }
}

node {
    stage('Timed Operations') {
        measureTime('Maven Build') {
            sh 'mvn clean package'
        }
        
        measureTime('Docker Build') {
            sh 'docker build -t myapp .'
        }
        
        measureTime('Integration Tests') {
            sh 'npm run test:integration'
        }
    }
}
```

### 示例 3：条件执行

```groovy
def executeIf(condition, Closure action) {
    if (condition) {
        echo "Condition met, executing action"
        action()
    } else {
        echo "Condition not met, skipping action"
    }
}

def executeUnless(condition, Closure action) {
    executeIf(!condition, action)
}

node {
    stage('Conditional Deployment') {
        def isProd = env.BRANCH_NAME == 'master'
        def isTest = env.BRANCH_NAME == 'develop'
        
        executeIf(isProd) {
            echo "Deploying to production"
            sh 'deploy-prod.sh'
        }
        
        executeIf(isTest) {
            echo "Deploying to test environment"
            sh 'deploy-test.sh'
        }
        
        executeUnless(isProd || isTest) {
            echo "Feature branch, skipping deployment"
        }
    }
}
```

### 示例 4：批量操作

```groovy
def batchProcess(List items, int batchSize, Closure processor) {
    items.collate(batchSize).eachWithIndex { batch, index ->
        echo "Processing batch ${index + 1} (${batch.size()} items)"
        processor(batch)
    }
}

node {
    stage('Batch Deployment') {
        def servers = [
            'web1', 'web2', 'web3', 'web4', 'web5',
            'web6', 'web7', 'web8', 'web9', 'web10'
        ]
        
        // 每批 3 个服务器
        batchProcess(servers, 3) { batch ->
            echo "Deploying to batch: ${batch}"
            
            batch.each { server ->
                sh "deploy.sh ${server}"
            }
            
            // 等待这批服务器就绪
            sleep(10)
            
            // 验证这批服务器
            batch.each { server ->
                sh "verify.sh ${server}"
            }
        }
    }
}
```

### 示例 5：重试策略

```groovy
def retryWithStrategy(Map config, Closure action) {
    def attempts = config.attempts ?: 3
    def delay = config.delay ?: 5
    def backoff = config.backoff ?: 1.5
    def onRetry = config.onRetry ?: { attempt -> }
    
    def attempt = 0
    def currentDelay = delay
    
    while (attempt < attempts) {
        attempt++
        
        try {
            echo "Attempt ${attempt}/${attempts}"
            return action()
        } catch (Exception e) {
            if (attempt >= attempts) {
                echo "All ${attempts} attempts failed"
                throw e
            }
            
            echo "Attempt ${attempt} failed: ${e.getMessage()}"
            onRetry(attempt)
            
            echo "Waiting ${currentDelay} seconds before retry"
            sleep(currentDelay)
            
            currentDelay = (currentDelay * backoff).toInteger()
        }
    }
}

node {
    stage('Deploy with Advanced Retry') {
        retryWithStrategy(
            attempts: 5,
            delay: 10,
            backoff: 2,
            onRetry: { attempt ->
                if (attempt == 3) {
                    echo "Multiple failures, sending alert"
                    // 发送通知
                }
            }
        ) {
            sh 'curl -f https://api.example.com/deploy'
        }
    }
}
```

## 闭包委托（Delegate）

这是 Pipeline DSL 的核心机制！

```groovy
class BuildConfig {
    String appName
    String version
    List<String> stages = []
    
    def stage(String name) {
        stages << name
        echo "Added stage: ${name}"
    }
}

def buildDSL(Closure definition) {
    def config = new BuildConfig()
    
    // 设置闭包的委托对象
    definition.delegate = config
    definition.resolveStrategy = Closure.DELEGATE_FIRST
    definition()
    
    return config
}

node {
    // 使用 DSL
    def config = buildDSL {
        appName = 'myapp'
        version = '1.0.0'
        
        stage 'Build'
        stage 'Test'
        stage 'Deploy'
    }
    
    echo "App: ${config.appName}"
    echo "Version: ${config.version}"
    echo "Stages: ${config.stages}"
}
```

## 闭包组合

```groovy
// 组合多个闭包
def composeFunctions(Closure... functions) {
    return { input ->
        def result = input
        functions.each { fn ->
            result = fn(result)
        }
        return result
    }
}

node {
    stage('Function Composition') {
        def addOne = { it + 1 }
        def multiplyByTwo = { it * 2 }
        def square = { it * it }
        
        // 组合函数：(x + 1) * 2 ^ 2
        def combined = composeFunctions(addOne, multiplyByTwo, square)
        
        echo combined(3)  // ((3 + 1) * 2) ^ 2 = 64
    }
}
```

## 实战：构建完整的 Pipeline Helper

```groovy
class PipelineHelper {
    def script
    
    PipelineHelper(script) {
        this.script = script
    }
    
    def stage(String name, Closure body) {
        script.stage(name) {
            def startTime = System.currentTimeMillis()
            
            try {
                script.echo "═══════════════════════════════"
                script.echo "  Stage: ${name}"
                script.echo "═══════════════════════════════"
                
                body()
                
                def duration = System.currentTimeMillis() - startTime
                script.echo "✅ Stage '${name}' completed in ${duration}ms"
                
            } catch (Exception e) {
                def duration = System.currentTimeMillis() - startTime
                script.echo "❌ Stage '${name}' failed after ${duration}ms"
                script.echo "Error: ${e.getMessage()}"
                throw e
            }
        }
    }
    
    def parallel(Map stages) {
        def parallelStages = [:]
        
        stages.each { name, body ->
            parallelStages[name] = {
                stage(name, body)
            }
        }
        
        script.parallel parallelStages
    }
    
    def retry(int attempts, Closure action) {
        def attempt = 0
        
        while (attempt < attempts) {
            attempt++
            
            try {
                script.echo "Attempt ${attempt}/${attempts}"
                action()
                return
            } catch (Exception e) {
                if (attempt >= attempts) {
                    throw e
                }
                script.echo "Failed, retrying..."
                script.sleep(5)
            }
        }
    }
    
    def withNotification(Closure action) {
        try {
            action()
            sendNotification('SUCCESS', 'Build succeeded')
        } catch (Exception e) {
            sendNotification('FAILURE', "Build failed: ${e.getMessage()}")
            throw e
        }
    }
    
    def sendNotification(status, message) {
        def color = status == 'SUCCESS' ? 'good' : 'danger'
        script.echo "📧 Notification: [${status}] ${message}"
        
        // 实际发送通知
        // script.slackSend(color: color, message: message)
    }
}

// 使用 Helper
def helper = new PipelineHelper(this)

node {
    helper.withNotification {
        helper.stage('Build') {
            sh 'mvn clean package'
        }
        
        helper.parallel(
            'Unit Tests': {
                sh 'mvn test'
            },
            'Integration Tests': {
                sh 'mvn verify'
            },
            'Code Quality': {
                sh 'sonar-scanner'
            }
        )
        
        helper.stage('Deploy') {
            helper.retry(3) {
                sh 'kubectl apply -f deployment.yaml'
            }
        }
    }
}
```

## 闭包陷阱和最佳实践

### 1. 变量作用域

```groovy
node {
    stage('Variable Scope') {
        def x = 10
        
        def closure = {
            // 闭包可以访问外部变量
            echo "x = ${x}"
            
            // 可以修改外部变量
            x = 20
        }
        
        closure()
        echo "x after closure: ${x}"  // 20
        
        // ⚠️ 注意：循环中的闭包陷阱
        def closures = []
        
        // ❌ 错误示例
        for (int i = 0; i < 3; i++) {
            closures << { echo "i = ${i}" }
        }
        
        closures.each { it() }  // 都输出 3！
        
        // ✅ 正确做法：使用不可变副本
        closures = []
        (0..2).each { i ->
            def index = i  // 创建局部副本
            closures << { echo "index = ${index}" }
        }
        
        closures.each { it() }  // 正确输出 0, 1, 2
    }
}
```

### 2. 使用 call() 方法

```groovy
// 闭包的两种调用方式
def myClosure = { echo "Hello" }

myClosure()       // 方式 1
myClosure.call()  // 方式 2（显式调用）

// 带参数
def greet = { name -> echo "Hello, ${name}" }

greet("World")         // 方式 1
greet.call("World")    // 方式 2
```

### 3. 返回值

```groovy
node {
    stage('Closure Return Values') {
        // 最后一个表达式自动返回
        def add = { a, b -> a + b }
        def result = add(3, 5)
        echo "Result: ${result}"  // 8
        
        // 显式 return
        def max = { a, b ->
            if (a > b) {
                return a
            } else {
                return b
            }
        }
        echo "Max: ${max(10, 20)}"  // 20
    }
}
```

## 小结

函数和闭包的关键点：

1. **函数**: 定义可重用的代码块，使用 `def` 关键字
2. **闭包**: 可以传递的代码块，能访问外部变量
3. **闭包参数**: 单参数用 `it`，多参数显式声明
4. **作为参数**: 闭包可以作为参数传递，构建 DSL
5. **委托机制**: Pipeline DSL 的核心，理解 delegate
6. **作用域**: 注意闭包中的变量作用域，特别是循环

**闭包是 Groovy 最强大的特性之一，也是理解 Pipeline 语法的关键！**

**下一步**：[Groovy 练习题 →](./04-groovy-exercises.md)
