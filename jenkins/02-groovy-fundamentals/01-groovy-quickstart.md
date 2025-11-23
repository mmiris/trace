# Groovy 快速入门

> 从 Python 和 Shell 视角快速学习 Groovy

## 为什么要学 Groovy？

Jenkins 脚本式 Pipeline 本质上就是 **Groovy 代码**。掌握 Groovy，你就能：
- 编写灵活的 Pipeline 逻辑
- 理解 Jenkins 文档中的示例
- 调试和解决 Pipeline 问题
- 实现复杂的自定义需求

## Python vs Groovy 完整对照

### 1. 变量和数据类型

#### Python
```python
# Python - 动态类型
name = "Jenkins"
age = 10
price = 99.99
is_active = True
nothing = None

# 类型转换
num_str = str(123)
num_int = int("123")
```

#### Groovy
```groovy
// Groovy - 也是动态类型
def name = "Jenkins"
def age = 10
def price = 99.99
def isActive = true
def nothing = null

// 类型转换
def numStr = 123.toString()
def numInt = "123".toInteger()

// 也可以显式声明类型（可选）
String explicitString = "Hello"
Integer explicitInt = 42
```

#### 在 Jenkins 中使用
```groovy
node {
    stage('Variables') {
        // 定义变量
        def appName = "myapp"
        def version = "1.0.${BUILD_NUMBER}"
        def isDeploy = true
        
        echo "App: ${appName}"
        echo "Version: ${version}"
        
        if (isDeploy) {
            echo "Will deploy"
        }
    }
}
```

### 2. 字符串操作

#### Python
```python
# Python 字符串
name = "Jenkins"
version = "2.0"

# 字符串拼接
msg1 = "Hello " + name
msg2 = f"Hello {name} v{version}"  # f-string (Python 3.6+)
msg3 = "Hello {} v{}".format(name, version)

# 多行字符串
multiline = """
Line 1
Line 2
Line 3
"""

# 字符串方法
upper = name.upper()
lower = name.lower()
replaced = name.replace("J", "j")
```

#### Groovy
```groovy
// Groovy 字符串
def name = "Jenkins"
def version = "2.0"

// 字符串拼接
def msg1 = "Hello " + name
def msg2 = "Hello ${name} v${version}"  // GString
def msg3 = "Hello $name v$version"      // 简化写法

// 单引号 vs 双引号
def str1 = 'No interpolation: ${name}'  // 普通字符串
def str2 = "With interpolation: ${name}" // GString

// 多行字符串
def multiline = '''
Line 1
Line 2
Line 3
'''

// 字符串方法
def upper = name.toUpperCase()
def lower = name.toLowerCase()
def replaced = name.replace("J", "j")
```

#### 在 Jenkins 中使用
```groovy
node {
    stage('Strings') {
        def appName = "myapp"
        def version = "1.0.0"
        
        // 双引号：支持插值
        echo "Building ${appName} version ${version}"
        
        // 单引号：不支持插值
        sh 'echo "Current dir: $(pwd)"'  // Shell 变量
        
        // 多行字符串（用于 Shell 脚本）
        sh """
            echo "Groovy var: ${appName}"
            echo "Shell var: \$HOME"
        """
    }
}
```

### 3. 列表 (List)

#### Python
```python
# Python 列表
numbers = [1, 2, 3, 4, 5]
mixed = [1, "hello", 3.14, True]

# 访问
first = numbers[0]
last = numbers[-1]
subset = numbers[1:3]

# 操作
numbers.append(6)
numbers.extend([7, 8])
numbers.insert(0, 0)
numbers.remove(3)
length = len(numbers)

# 遍历
for num in numbers:
    print(num)

# 列表推导
squared = [x**2 for x in numbers]
evens = [x for x in numbers if x % 2 == 0]
```

#### Groovy
```groovy
// Groovy 列表
def numbers = [1, 2, 3, 4, 5]
def mixed = [1, "hello", 3.14, true]

// 访问
def first = numbers[0]
def last = numbers[-1]
def subset = numbers[1..2]  // 注意：包含结束索引

// 操作
numbers.add(6)
numbers << 7              // 等同于 add
numbers.addAll([8, 9])
numbers.remove(3)
def length = numbers.size()

// 遍历
numbers.each { num ->
    println num
}

// 转换（类似列表推导）
def squared = numbers.collect { it * it }
def evens = numbers.findAll { it % 2 == 0 }
```

#### 在 Jenkins 中使用
```groovy
node {
    stage('Lists') {
        def environments = ['dev', 'test', 'staging', 'prod']
        
        echo "Total environments: ${environments.size()}"
        
        // 遍历部署到每个环境
        environments.each { env ->
            echo "Deploying to ${env}..."
            sh "deploy.sh ${env}"
        }
        
        // 只部署到生产环境
        def prodEnvs = environments.findAll { it.contains('prod') }
        echo "Production environments: ${prodEnvs}"
    }
}
```

### 4. 字典/映射 (Map)

#### Python
```python
# Python 字典
person = {
    'name': 'John',
    'age': 30,
    'city': 'New York'
}

# 访问
name = person['name']
age = person.get('age')

# 添加/修改
person['email'] = 'john@example.com'
person['age'] = 31

# 遍历
for key, value in person.items():
    print(f"{key}: {value}")

# 检查键是否存在
if 'name' in person:
    print('Name exists')
```

#### Groovy
```groovy
// Groovy Map
def person = [
    name: 'John',
    age: 30,
    city: 'New York'
]

// 访问
def name = person.name       // 方式1
def age = person['age']      // 方式2

// 添加/修改
person.email = 'john@example.com'
person['age'] = 31

// 遍历
person.each { key, value ->
    println "${key}: ${value}"
}

// 检查键是否存在
if (person.containsKey('name')) {
    println 'Name exists'
}
```

#### 在 Jenkins 中使用
```groovy
node {
    stage('Maps') {
        // 环境配置
        def config = [
            dev: [
                host: 'dev.example.com',
                port: 8080
            ],
            prod: [
                host: 'prod.example.com',
                port: 80
            ]
        ]
        
        def env = 'dev'
        def host = config[env].host
        def port = config[env].port
        
        echo "Deploying to ${host}:${port}"
        sh "curl http://${host}:${port}/health"
    }
}
```

### 5. 条件判断

#### Python
```python
# Python if/elif/else
if x > 0:
    print("Positive")
elif x < 0:
    print("Negative")
else:
    print("Zero")

# 三元运算符
result = "yes" if condition else "no"
```

#### Groovy
```groovy
// Groovy if/else if/else
if (x > 0) {
    println "Positive"
} else if (x < 0) {
    println "Negative"
} else {
    println "Zero"
}

// 三元运算符
def result = condition ? "yes" : "no"

// Elvis 运算符（默认值）
def value = someVar ?: "default"
```

#### 在 Jenkins 中使用
```groovy
node {
    stage('Conditional') {
        def branch = env.BRANCH_NAME
        
        if (branch == 'master' || branch == 'main') {
            echo "Main branch - deploying to production"
            sh './deploy-prod.sh'
        } else if (branch == 'develop') {
            echo "Develop branch - deploying to staging"
            sh './deploy-staging.sh'
        } else if (branch.startsWith('feature/')) {
            echo "Feature branch - running tests only"
            sh './run-tests.sh'
        } else {
            echo "Unknown branch - skipping deployment"
        }
        
        // 使用三元运算符
        def environment = (branch == 'master') ? 'prod' : 'dev'
        echo "Environment: ${environment}"
    }
}
```

### 6. 循环

#### Python
```python
# Python for 循环
for i in range(5):
    print(i)

for item in items:
    print(item)

# while 循环
i = 0
while i < 5:
    print(i)
    i += 1
```

#### Groovy
```groovy
// Groovy for 循环
for (i = 0; i < 5; i++) {
    println i
}

for (item in items) {
    println item
}

// each 方法（推荐）
items.each { item ->
    println item
}

// 范围
(0..4).each { i ->
    println i
}

// while 循环
def i = 0
while (i < 5) {
    println i
    i++
}
```

#### 在 Jenkins 中使用
```groovy
node {
    stage('Loops') {
        def services = ['api', 'web', 'worker', 'db']
        
        // 遍历服务
        services.each { service ->
            echo "Checking ${service}..."
            sh "systemctl status ${service}"
        }
        
        // 重试机制
        def attempts = 0
        def maxAttempts = 3
        def success = false
        
        while (attempts < maxAttempts && !success) {
            attempts++
            echo "Attempt ${attempts}/${maxAttempts}"
            
            try {
                sh './deploy.sh'
                success = true
            } catch (Exception e) {
                echo "Failed: ${e.getMessage()}"
                if (attempts < maxAttempts) {
                    sleep 10
                }
            }
        }
    }
}
```

### 7. 函数

#### Python
```python
# Python 函数
def greet(name):
    return f"Hello, {name}"

def add(a, b):
    return a + b

# 默认参数
def power(base, exponent=2):
    return base ** exponent

# Lambda
square = lambda x: x ** 2
```

#### Groovy
```groovy
// Groovy 函数
def greet(name) {
    return "Hello, ${name}"
}

def add(a, b) {
    return a + b
}

// 可以省略 return（最后一个表达式自动返回）
def multiply(a, b) {
    a * b
}

// 默认参数
def power(base, exponent = 2) {
    base ** exponent
}

// 闭包（类似 lambda）
def square = { x -> x * x }
```

#### 在 Jenkins 中使用
```groovy
// 定义可复用的函数
def buildApp(String appName, String version) {
    echo "Building ${appName} version ${version}"
    sh """
        mvn clean package \\
            -DappName=${appName} \\
            -Dversion=${version}
    """
}

def deployApp(String appName, String environment) {
    echo "Deploying ${appName} to ${environment}"
    sh "./deploy.sh ${appName} ${environment}"
}

// 使用函数
node {
    def appName = "myapp"
    def version = "1.0.${BUILD_NUMBER}"
    
    stage('Build') {
        buildApp(appName, version)
    }
    
    stage('Deploy') {
        deployApp(appName, 'production')
    }
}
```

### 8. 异常处理

#### Python
```python
# Python try/except/finally
try:
    result = risky_operation()
except ValueError as e:
    print(f"ValueError: {e}")
except Exception as e:
    print(f"Error: {e}")
finally:
    cleanup()
```

#### Groovy
```groovy
// Groovy try/catch/finally
try {
    def result = riskyOperation()
} catch (NumberFormatException e) {
    println "NumberFormatException: ${e.message}"
} catch (Exception e) {
    println "Error: ${e.message}"
} finally {
    cleanup()
}
```

#### 在 Jenkins 中使用
```groovy
node {
    try {
        stage('Build') {
            sh 'mvn clean package'
        }
        
        stage('Test') {
            sh 'mvn test'
        }
        
        stage('Deploy') {
            sh './deploy.sh'
        }
        
        // 成功
        echo "Pipeline succeeded! ✅"
        
    } catch (Exception e) {
        // 失败
        echo "Pipeline failed! ❌"
        echo "Error: ${e.getMessage()}"
        
        // 发送通知
        emailext (
            subject: "Build Failed: ${JOB_NAME} #${BUILD_NUMBER}",
            body: "Error: ${e.getMessage()}",
            to: 'team@example.com'
        )
        
        throw e  // 重新抛出，标记构建失败
        
    } finally {
        // 无论成功失败都执行
        echo "Cleaning up..."
        deleteDir()
    }
}
```

## Groovy 特有功能

### 1. 闭包 (Closure)

闭包是 Groovy 最强大的特性之一，Pipeline 中到处都在使用。

```groovy
// 基本闭包
def greet = { name ->
    "Hello, ${name}"
}
println greet("Jenkins")

// 隐式参数 it
def square = { it * it }
println square(5)  // 25

// 多参数闭包
def add = { a, b ->
    a + b
}
println add(3, 4)  // 7

// 在 Jenkins 中的应用
node {
    stage('Closure Example') {
        def tasks = ['compile', 'test', 'package']
        
        // each 接受一个闭包
        tasks.each { task ->
            echo "Running ${task}..."
        }
        
        // parallel 也使用闭包
        parallel (
            'Build Frontend': {
                echo "Building frontend..."
            },
            'Build Backend': {
                echo "Building backend..."
            }
        )
    }
}
```

### 2. GString（字符串插值）

```groovy
def name = "Jenkins"
def version = 2.0

// GString - 支持插值
def msg1 = "Hello ${name} v${version}"
def msg2 = "Result: ${1 + 1}"  // 可以执行表达式

// 调用方法
def msg3 = "Uppercase: ${name.toUpperCase()}"

// 在 Jenkins 中
node {
    stage('GString') {
        def appName = "myapp"
        def buildNum = env.BUILD_NUMBER
        
        // 用于 Shell 命令
        sh "docker build -t ${appName}:${buildNum} ."
        
        // 注意：Shell 变量需要转义
        sh """
            APP_NAME="${appName}"
            echo "Building \$APP_NAME"  // Shell 变量用 \$
        """
    }
}
```

### 3. 范围 (Range)

```groovy
// 创建范围
def range1 = 1..5      // 包含结束
def range2 = 1..<5     // 不包含结束

// 遍历范围
(1..3).each { i ->
    println "Iteration ${i}"
}

// 在 Jenkins 中
node {
    stage('Range Example') {
        // 重复操作
        (1..3).each { attempt ->
            echo "Attempt ${attempt}"
            sh './test.sh'
        }
    }
}
```

### 4. 安全导航运算符 (?.)

```groovy
// 避免 NullPointerException
def user = null
def name = user?.name  // 返回 null，不抛异常

// 在 Jenkins 中
node {
    stage('Safe Navigation') {
        def config = readJSON file: 'config.json'
        
        // 安全访问可能不存在的键
        def timeout = config?.timeout ?: 300  // 默认 300
        
        echo "Timeout: ${timeout}"
    }
}
```

## 实战练习

### 练习 1：数据转换

将 Python 代码转换为 Groovy：

```python
# Python
services = ['api', 'web', 'db']
for service in services:
    if service != 'db':
        print(f"Starting {service}")
```

<details>
<summary>查看答案</summary>

```groovy
// Groovy
def services = ['api', 'web', 'db']
services.each { service ->
    if (service != 'db') {
        println "Starting ${service}"
    }
}

// 或使用 findAll
services.findAll { it != 'db' }.each { service ->
    println "Starting ${service}"
}
```
</details>

### 练习 2：配置读取

在 Jenkins Pipeline 中读取配置并使用：

```groovy
// config.json
{
    "app": "myapp",
    "version": "1.0.0",
    "environments": ["dev", "test", "prod"]
}

// TODO: 读取配置并部署到所有环境
```

<details>
<summary>查看答案</summary>

```groovy
node {
    stage('Deploy') {
        def config = readJSON file: 'config.json'
        
        echo "Deploying ${config.app} v${config.version}"
        
        config.environments.each { env ->
            echo "Deploying to ${env}..."
            sh "./deploy.sh ${config.app} ${env}"
        }
    }
}
```
</details>

### 练习 3：错误处理和重试

实现一个带重试机制的部署函数：

<details>
<summary>查看答案</summary>

```groovy
def deployWithRetry(appName, maxAttempts = 3) {
    def attempt = 0
    def success = false
    
    while (attempt < maxAttempts && !success) {
        attempt++
        echo "Deployment attempt ${attempt}/${maxAttempts}"
        
        try {
            sh "./deploy.sh ${appName}"
            success = true
            echo "Deployment succeeded!"
        } catch (Exception e) {
            echo "Deployment failed: ${e.getMessage()}"
            if (attempt < maxAttempts) {
                echo "Waiting before retry..."
                sleep 30
            } else {
                throw e
            }
        }
    }
}

node {
    stage('Deploy') {
        deployWithRetry('myapp', 3)
    }
}
```
</details>

## 常见陷阱

### 1. 字符串插值的陷阱

```groovy
def var = "test"

// ❌ 错误：单引号不支持插值
sh 'echo ${var}'  // Shell 看到的是字面量 ${var}

// ✅ 正确：使用双引号
sh "echo ${var}"  // Shell 看到的是 test

// ✅ 或使用环境变量
withEnv(["VAR=${var}"]) {
    sh 'echo $VAR'
}
```

### 2. 作用域问题

```groovy
// ❌ 错误：变量在 stage 外部无法访问
node {
    stage('Build') {
        def version = "1.0.0"
    }
    stage('Deploy') {
        echo version  // 错误！version 未定义
    }
}

// ✅ 正确：在外部定义变量
node {
    def version = "1.0.0"
    
    stage('Build') {
        echo "Building ${version}"
    }
    stage('Deploy') {
        echo "Deploying ${version}"
    }
}
```

### 3. 列表索引

```groovy
def list = [1, 2, 3, 4, 5]

// Python: list[1:3] 返回 [2, 3]
// Groovy: list[1..2] 返回 [2, 3]
// Groovy: list[1..<3] 返回 [2, 3]

// 注意 Groovy 的范围包含结束索引
```

## 小结

Groovy 和 Python 非常相似，主要区别：

| 特性 | Python | Groovy |
|------|--------|--------|
| 变量定义 | `x = 10` | `def x = 10` |
| 字符串插值 | `f"{x}"` | `"${x}"` |
| 函数 | `def func():` | `def func() {` |
| Lambda/闭包 | `lambda x: x*2` | `{ x -> x*2 }` |
| 列表推导 | `[x*2 for x in list]` | `list.collect { it*2 }` |
| 过滤 | `[x for x in list if x>0]` | `list.findAll { it>0 }` |

**下一步**：[集合操作详解 →](./02-collections.md)
