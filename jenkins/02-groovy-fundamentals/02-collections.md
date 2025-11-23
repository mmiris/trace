# 集合操作详解

> 掌握 Groovy 中的 List 和 Map，提升 Pipeline 数据处理能力

## 为什么集合如此重要？

在 Jenkins Pipeline 中，你经常需要：
- 处理多个服务器的部署列表
- 管理配置参数的键值对
- 批量处理文件或任务
- 动态生成并行任务

**熟练使用集合操作可以让你的 Pipeline 更加灵活和强大！**

## List（列表）

### 创建 List

```groovy
// Python 风格对比
// Python: servers = ['server1', 'server2', 'server3']

// Groovy: 完全一样！
def servers = ['server1', 'server2', 'server3']
echo "Servers: ${servers}"

// 空列表
def empty = []

// 多种类型混合（不推荐，但可以）
def mixed = [1, 'string', true, [nested: 'value']]

// 明确类型（可选）
List<String> names = ['Alice', 'Bob', 'Charlie']
```

### 访问元素

```groovy
node {
    stage('List Access') {
        def fruits = ['apple', 'banana', 'cherry', 'date']
        
        // 索引访问（从 0 开始）
        echo fruits[0]        // apple
        echo fruits[1]        // banana
        echo fruits[-1]       // date (最后一个)
        echo fruits[-2]       // cherry (倒数第二个)
        
        // 范围访问（切片）
        echo fruits[0..2]     // [apple, banana, cherry]
        echo fruits[1..-1]    // [banana, cherry, date]
        
        // 获取大小
        echo "Total: ${fruits.size()}"
    }
}
```

### 添加和删除元素

```groovy
node {
    stage('List Modification') {
        def list = ['a', 'b', 'c']
        
        // 添加元素
        list.add('d')              // [a, b, c, d]
        list << 'e'                // [a, b, c, d, e] (推荐)
        list += 'f'                // [a, b, c, d, e, f]
        
        // 批量添加
        list.addAll(['g', 'h'])    // [a, b, c, d, e, f, g, h]
        list += ['i', 'j']         // [a, b, c, d, e, f, g, h, i, j]
        
        // 插入到指定位置
        list.add(0, 'first')       // [first, a, b, c, ...]
        
        // 删除元素
        list.remove('first')       // 删除指定元素
        list.removeAt(0)          // 删除指定索引
        
        // 清空
        list.clear()
        
        echo "Final list: ${list}"
    }
}
```

### List 常用方法

```groovy
node {
    stage('List Methods') {
        def numbers = [1, 2, 3, 4, 5]
        
        // 检查元素
        echo numbers.contains(3)       // true
        echo (3 in numbers)           // true (推荐)
        
        // 查找索引
        echo numbers.indexOf(3)        // 2
        
        // 反转
        echo numbers.reverse()         // [5, 4, 3, 2, 1]
        
        // 排序
        def unsorted = [3, 1, 4, 1, 5]
        echo unsorted.sort()           // [1, 1, 3, 4, 5]
        
        // 去重
        echo unsorted.unique()         // [3, 1, 4, 5]
        
        // 连接为字符串
        echo numbers.join(', ')        // "1, 2, 3, 4, 5"
        
        // 子列表
        echo numbers.subList(1, 4)     // [2, 3, 4]
    }
}
```

### List 遍历

```groovy
node {
    stage('List Iteration') {
        def servers = ['web1', 'web2', 'web3']
        
        // 方法 1: each（最常用）
        servers.each { server ->
            echo "Deploying to ${server}"
            sh "deploy.sh ${server}"
        }
        
        // 方法 2: eachWithIndex（需要索引时）
        servers.eachWithIndex { server, index ->
            echo "${index + 1}. Deploying to ${server}"
        }
        
        // 方法 3: for 循环
        for (server in servers) {
            echo "Server: ${server}"
        }
        
        // 方法 4: for 循环带索引
        for (int i = 0; i < servers.size(); i++) {
            echo "${i}: ${servers[i]}"
        }
    }
}
```

### List 高级操作

```groovy
node {
    stage('Advanced List Operations') {
        def numbers = [1, 2, 3, 4, 5]
        
        // collect（类似 Python 的 map）
        def doubled = numbers.collect { it * 2 }
        echo doubled  // [2, 4, 6, 8, 10]
        
        // findAll（类似 Python 的 filter）
        def evens = numbers.findAll { it % 2 == 0 }
        echo evens  // [2, 4]
        
        // find（查找第一个符合条件的）
        def firstEven = numbers.find { it % 2 == 0 }
        echo firstEven  // 2
        
        // any（是否有任何元素符合）
        def hasEven = numbers.any { it % 2 == 0 }
        echo hasEven  // true
        
        // every（是否所有元素都符合）
        def allPositive = numbers.every { it > 0 }
        echo allPositive  // true
        
        // sum（求和）
        def total = numbers.sum()
        echo total  // 15
        
        // max 和 min
        echo numbers.max()  // 5
        echo numbers.min()  // 1
    }
}
```

## Map（映射/字典）

### 创建 Map

```groovy
// Python 风格对比
// Python: config = {'host': 'localhost', 'port': 8080}

// Groovy: 语法略有不同
def config = [
    host: 'localhost',    // 键不需要引号
    port: 8080,
    enabled: true
]

// 使用字符串键（支持特殊字符）
def config2 = [
    'app.name': 'myapp',
    'app.version': '1.0.0'
]

// 空 Map
def empty = [:]

// 明确类型（可选）
Map<String, String> settings = [
    env: 'production',
    region: 'us-east-1'
]
```

### 访问和修改 Map

```groovy
node {
    stage('Map Access') {
        def config = [
            host: 'localhost',
            port: 8080,
            db: [
                name: 'mydb',
                user: 'admin'
            ]
        ]
        
        // 访问元素
        echo config.host              // localhost
        echo config['port']           // 8080
        echo config.db.name           // mydb (嵌套访问)
        echo config['db']['user']     // admin
        
        // 修改值
        config.host = 'production.example.com'
        config['port'] = 9090
        
        // 添加新键
        config.timeout = 30
        config['retries'] = 3
        
        // 删除键
        config.remove('timeout')
        
        // 安全访问（键不存在返回 null）
        echo config.nonexistent  // null
        
        // 带默认值的访问
        def value = config.missing ?: 'default'
        echo value  // default
    }
}
```

### Map 常用方法

```groovy
node {
    stage('Map Methods') {
        def user = [
            name: 'John',
            age: 30,
            city: 'New York'
        ]
        
        // 获取所有键
        echo user.keySet()         // [name, age, city]
        
        // 获取所有值
        echo user.values()         // [John, 30, New York]
        
        // 获取大小
        echo user.size()           // 3
        
        // 检查键是否存在
        echo user.containsKey('name')    // true
        echo ('age' in user)             // true (推荐)
        
        // 检查值是否存在
        echo user.containsValue('John')  // true
        
        // 判断是否为空
        echo user.isEmpty()              // false
        
        // 清空
        user.clear()
    }
}
```

### Map 遍历

```groovy
node {
    stage('Map Iteration') {
        def config = [
            host: 'localhost',
            port: 8080,
            debug: true
        ]
        
        // 方法 1: each（最常用）
        config.each { key, value ->
            echo "${key}: ${value}"
        }
        
        // 方法 2: each with entry
        config.each { entry ->
            echo "${entry.key} = ${entry.value}"
        }
        
        // 方法 3: for 循环
        for (entry in config) {
            echo "${entry.key}: ${entry.value}"
        }
        
        // 方法 4: eachWithIndex
        config.eachWithIndex { entry, index ->
            echo "${index}. ${entry.key}: ${entry.value}"
        }
    }
}
```

### Map 高级操作

```groovy
node {
    stage('Advanced Map Operations') {
        def config = [
            host: 'localhost',
            port: 8080,
            timeout: 30,
            retries: 3
        ]
        
        // collect（转换）
        def strings = config.collect { k, v -> "${k}=${v}" }
        echo strings  // [host=localhost, port=8080, ...]
        
        // findAll（过滤）
        def numbers = config.findAll { k, v -> v instanceof Integer }
        echo numbers  // [port:8080, timeout:30, retries:3]
        
        // find（查找第一个）
        def firstNumber = config.find { k, v -> v instanceof Integer }
        echo firstNumber  // [port, 8080]
        
        // any（是否有任何匹配）
        def hasPort = config.any { k, v -> k == 'port' }
        echo hasPort  // true
        
        // every（是否全部匹配）
        def allStrings = config.every { k, v -> v instanceof String }
        echo allStrings  // false
        
        // 合并 Map
        def defaults = [timeout: 60, retries: 5, debug: false]
        def merged = defaults + config  // config 覆盖 defaults
        echo merged
    }
}
```

## 实战示例

### 示例 1：批量服务器部署

```groovy
node {
    stage('Deploy to Servers') {
        def servers = [
            [name: 'web1', host: '192.168.1.10', port: 8080],
            [name: 'web2', host: '192.168.1.11', port: 8080],
            [name: 'web3', host: '192.168.1.12', port: 8080]
        ]
        
        // 遍历部署
        servers.each { server ->
            echo "Deploying to ${server.name} (${server.host}:${server.port})"
            
            sh """
                scp app.jar ${server.host}:/opt/app/
                ssh ${server.host} "systemctl restart app"
            """
            
            // 健康检查
            def healthUrl = "http://${server.host}:${server.port}/health"
            retry(3) {
                sh "curl -f ${healthUrl}"
            }
            
            echo "${server.name} deployed successfully"
        }
    }
}
```

### 示例 2：动态生成并行任务

```groovy
node {
    stage('Parallel Builds') {
        def modules = ['frontend', 'backend', 'api', 'worker']
        
        // 生成并行任务 Map
        def parallelStages = [:]
        
        modules.each { module ->
            parallelStages["Build ${module}"] = {
                node {
                    echo "Building ${module}"
                    sh """
                        cd ${module}
                        npm install
                        npm run build
                        npm test
                    """
                }
            }
        }
        
        // 执行并行任务
        parallel parallelStages
    }
}
```

### 示例 3：配置管理

```groovy
def getEnvironmentConfig(env) {
    def configs = [
        dev: [
            url: 'https://dev.example.com',
            db: 'dev-db.example.com',
            replicas: 1,
            resources: [cpu: '100m', memory: '256Mi']
        ],
        staging: [
            url: 'https://staging.example.com',
            db: 'staging-db.example.com',
            replicas: 2,
            resources: [cpu: '500m', memory: '512Mi']
        ],
        prod: [
            url: 'https://example.com',
            db: 'prod-db.example.com',
            replicas: 5,
            resources: [cpu: '2000m', memory: '4Gi']
        ]
    ]
    
    return configs[env]
}

node {
    stage('Deploy') {
        def env = params.ENVIRONMENT ?: 'dev'
        def config = getEnvironmentConfig(env)
        
        echo "Deploying to ${env}"
        echo "URL: ${config.url}"
        echo "Database: ${config.db}"
        echo "Replicas: ${config.replicas}"
        
        // 使用配置
        withEnv([
            "APP_URL=${config.url}",
            "DB_HOST=${config.db}",
            "REPLICAS=${config.replicas}",
            "CPU=${config.resources.cpu}",
            "MEMORY=${config.resources.memory}"
        ]) {
            sh '''
                kubectl create deployment myapp \\
                    --image=myapp:latest \\
                    --replicas=$REPLICAS
                
                kubectl set resources deployment/myapp \\
                    --requests=cpu=$CPU,memory=$MEMORY
                
                kubectl set env deployment/myapp \\
                    APP_URL=$APP_URL \\
                    DB_HOST=$DB_HOST
            '''
        }
    }
}
```

### 示例 4：数据转换和处理

```groovy
node {
    stage('Process Build Results') {
        // 模拟构建结果
        def buildResults = [
            [module: 'frontend', status: 'SUCCESS', time: 120],
            [module: 'backend', status: 'SUCCESS', time: 180],
            [module: 'api', status: 'FAILURE', time: 90],
            [module: 'worker', status: 'SUCCESS', time: 150]
        ]
        
        // 统计信息
        def totalTime = buildResults.sum { it.time }
        def avgTime = totalTime / buildResults.size()
        
        echo "Total build time: ${totalTime}s"
        echo "Average build time: ${avgTime}s"
        
        // 筛选失败的模块
        def failures = buildResults.findAll { it.status == 'FAILURE' }
        
        if (failures) {
            echo "Failed modules:"
            failures.each { failure ->
                echo "  - ${failure.module} (${failure.time}s)"
            }
            error("Build failed for ${failures.size()} module(s)")
        }
        
        // 生成报告
        def report = buildResults.collect { result ->
            def icon = result.status == 'SUCCESS' ? '✓' : '✗'
            "${icon} ${result.module}: ${result.status} (${result.time}s)"
        }.join('\n')
        
        echo "Build Report:\n${report}"
        
        // 保存为文件
        writeFile file: 'build-report.txt', text: report
        archiveArtifacts artifacts: 'build-report.txt'
    }
}
```

### 示例 5：动态参数化构建

```groovy
def generateBuildParams() {
    def environments = ['dev', 'staging', 'prod']
    def versions = ['1.0.0', '1.1.0', '2.0.0']
    
    return [
        choice(
            name: 'ENVIRONMENT',
            choices: environments.join('\n'),
            description: 'Target environment'
        ),
        choice(
            name: 'VERSION',
            choices: versions.join('\n'),
            description: 'Version to deploy'
        )
    ]
}

properties([
    parameters(generateBuildParams())
])

node {
    stage('Build') {
        def env = params.ENVIRONMENT
        def version = params.VERSION
        
        echo "Building version ${version} for ${env}"
        
        // 构建逻辑
        sh "docker build -t myapp:${version} ."
        sh "docker tag myapp:${version} myapp:${env}-latest"
    }
}
```

### 示例 6：复杂的数据结构处理

```groovy
node {
    stage('Process Microservices') {
        def services = [
            frontend: [
                repo: 'frontend-repo',
                dockerfile: 'Dockerfile',
                ports: [80, 443],
                env: [
                    API_URL: 'https://api.example.com',
                    DEBUG: 'false'
                ],
                dependencies: ['api']
            ],
            api: [
                repo: 'api-repo',
                dockerfile: 'Dockerfile',
                ports: [8080],
                env: [
                    DB_HOST: 'db.example.com',
                    CACHE_HOST: 'redis.example.com'
                ],
                dependencies: ['database', 'cache']
            ],
            worker: [
                repo: 'worker-repo',
                dockerfile: 'Dockerfile.worker',
                ports: [],
                env: [
                    QUEUE_URL: 'rabbitmq.example.com'
                ],
                dependencies: ['queue']
            ]
        ]
        
        // 构建依赖图
        def buildOrder = []
        def built = []
        
        // 简单的拓扑排序
        while (built.size() < services.size()) {
            services.each { name, config ->
                if (!(name in built)) {
                    def canBuild = config.dependencies.every { dep ->
                        dep in built || !(dep in services.keySet())
                    }
                    
                    if (canBuild) {
                        buildOrder << name
                        built << name
                    }
                }
            }
        }
        
        echo "Build order: ${buildOrder}"
        
        // 按顺序构建
        buildOrder.each { serviceName ->
            def service = services[serviceName]
            
            stage("Build ${serviceName}") {
                echo "Building ${serviceName}"
                
                // 克隆仓库
                sh "git clone ${service.repo} ${serviceName}"
                
                // 构建 Docker 镜像
                dir(serviceName) {
                    sh "docker build -f ${service.dockerfile} -t ${serviceName}:latest ."
                }
                
                // 显示环境变量
                echo "Environment variables:"
                service.env.each { key, value ->
                    echo "  ${key}: ${value}"
                }
                
                // 显示端口
                if (service.ports) {
                    echo "Exposed ports: ${service.ports.join(', ')}"
                }
            }
        }
    }
}
```

## List vs Map 选择指南

### 使用 List 当：
- 需要有序集合
- 需要通过索引访问
- 元素可以重复
- 示例：服务器列表、构建步骤、文件列表

### 使用 Map 当：
- 需要键值对存储
- 需要快速查找
- 需要配置管理
- 示例：配置项、环境变量、服务器属性

## 性能提示

```groovy
node {
    stage('Performance Tips') {
        // ✅ 好：使用 << 添加元素（效率高）
        def list = []
        (1..1000).each { list << it }
        
        // ❌ 避免：频繁使用 + 操作（每次创建新对象）
        // def list = []
        // (1..1000).each { list = list + [it] }
        
        // ✅ 好：使用 findAll 一次过滤
        def evens = (1..1000).findAll { it % 2 == 0 }
        
        // ❌ 避免：多次遍历
        // def evens = []
        // (1..1000).each { if (it % 2 == 0) evens << it }
        
        // ✅ 好：使用 in 检查元素存在
        def exists = 500 in evens
        
        // ❌ 避免：使用 contains（较慢）
        // def exists = evens.contains(500)
    }
}
```

## 常见陷阱

### 1. 引用 vs 复制

```groovy
node {
    stage('Reference vs Copy') {
        def original = [1, 2, 3]
        
        // 引用（不是复制）
        def reference = original
        reference << 4
        echo original  // [1, 2, 3, 4] - 原始列表也改变了！
        
        // 复制
        def copy = original.clone()
        copy << 5
        echo original  // [1, 2, 3, 4] - 原始列表不变
        echo copy      // [1, 2, 3, 4, 5]
    }
}
```

### 2. 空列表判断

```groovy
node {
    stage('Empty Check') {
        def list = []
        
        // ✅ 推荐
        if (list.isEmpty()) {
            echo "List is empty"
        }
        
        // ✅ 也可以（Groovy Truth）
        if (!list) {
            echo "List is empty"
        }
        
        // ❌ 不推荐
        if (list.size() == 0) {
            echo "List is empty"
        }
    }
}
```

### 3. Map 键的陷阱

```groovy
node {
    stage('Map Key Gotchas') {
        // 键默认是字符串
        def map = [key: 'value']
        echo map.key      // value
        echo map['key']   // value
        
        // 使用变量作为键需要括号
        def keyName = 'dynamic'
        def map2 = [(keyName): 'value']
        echo map2.dynamic  // value
        
        // 带特殊字符的键必须用引号
        def map3 = [
            'app.name': 'myapp',
            'app.version': '1.0.0'
        ]
        echo map3['app.name']  // myapp
        // echo map3.app.name  // 错误！
    }
}
```

## 小结

集合操作的关键点：

1. **List**: 有序集合，使用 `[]` 创建，支持索引访问
2. **Map**: 键值对集合，使用 `[:]` 创建，快速查找
3. **遍历**: 优先使用 `each`，需要索引用 `eachWithIndex`
4. **转换**: 使用 `collect` 转换，`findAll` 过滤
5. **性能**: 使用 `<<` 添加元素，避免频繁创建新对象

**下一步**：[函数和闭包 →](./03-functions-closures.md)
