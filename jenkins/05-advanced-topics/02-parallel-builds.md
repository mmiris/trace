# 并行构建与矩阵构建

> 大幅缩短构建时间，提升效率

## 为什么需要并行？

**顺序执行的问题**：
```groovy
node {
    stage('Test on Java 8') {
        sh 'mvn test -Djava.version=8'    // 10 分钟
    }
    stage('Test on Java 11') {
        sh 'mvn test -Djava.version=11'   // 10 分钟
    }
    stage('Test on Java 17') {
        sh 'mvn test -Djava.version=17'   // 10 分钟
    }
}
// 总时间：30 分钟
```

**并行执行**：
```groovy
node {
    parallel(
        'Java 8': {
            sh 'mvn test -Djava.version=8'
        },
        'Java 11': {
            sh 'mvn test -Djava.version=11'
        },
        'Java 17': {
            sh 'mvn test -Djava.version=17'
        }
    )
}
// 总时间：10 分钟！
```

## 基础并行

### 简单并行

```groovy
node {
    stage('Parallel Stage') {
        parallel(
            'Task 1': {
                echo 'Running task 1'
                sh 'sleep 5'
                echo 'Task 1 complete'
            },
            'Task 2': {
                echo 'Running task 2'
                sh 'sleep 5'
                echo 'Task 2 complete'
            },
            'Task 3': {
                echo 'Running task 3'
                sh 'sleep 5'
                echo 'Task 3 complete'
            }
        )
    }
}
```

### 并行测试

```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh 'mvn clean package -DskipTests'
    }
    
    stage('Parallel Tests') {
        parallel(
            'Unit Tests': {
                sh 'mvn test'
                junit 'target/surefire-reports/*.xml'
            },
            'Integration Tests': {
                sh 'mvn verify -P integration-tests'
                junit 'target/failsafe-reports/*.xml'
            },
            'Code Quality': {
                sh 'mvn sonar:sonar'
            }
        )
    }
}
```

### 并行部署到多个环境

```groovy
node {
    stage('Build') {
        sh 'docker build -t myapp:latest .'
    }
    
    stage('Deploy to Test Environments') {
        parallel(
            'Deploy to Test-1': {
                sh './deploy.sh test-1 latest'
            },
            'Deploy to Test-2': {
                sh './deploy.sh test-2 latest'
            },
            'Deploy to Test-3': {
                sh './deploy.sh test-3 latest'
            }
        )
    }
}
```

## 动态并行任务

### 从列表生成并行任务

```groovy
node {
    def environments = ['test-1', 'test-2', 'test-3', 'test-4']
    
    stage('Build') {
        sh 'docker build -t myapp:latest .'
    }
    
    stage('Deploy') {
        def tasks = [:]
        
        for (env in environments) {
            def currentEnv = env  // 重要！避免闭包问题
            
            tasks["Deploy to ${currentEnv}"] = {
                echo "Deploying to ${currentEnv}"
                sh "./deploy.sh ${currentEnv} latest"
                sh "./health-check.sh ${currentEnv}"
            }
        }
        
        parallel tasks
    }
}
```

### 从配置文件生成

```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Load Config') {
        def config = readJSON file: 'deploy-config.json'
        // config.json: {"environments": ["dev", "qa", "staging"]}
        
        def tasks = [:]
        
        config.environments.each { env ->
            tasks["Deploy to ${env}"] = {
                echo "Deploying to ${env}"
                sh "./deploy.sh ${env}"
            }
        }
        
        parallel tasks
    }
}
```

## 矩阵构建

### 多版本测试

```groovy
node {
    def javaVersions = ['8', '11', '17']
    def osTypes = ['linux', 'windows']
    
    stage('Matrix Build') {
        def tasks = [:]
        
        for (java in javaVersions) {
            for (os in osTypes) {
                def currentJava = java
                def currentOS = os
                def taskName = "Java ${currentJava} on ${currentOS}"
                
                tasks[taskName] = {
                    node(currentOS) {
                        stage("Test ${taskName}") {
                            echo "Testing Java ${currentJava} on ${currentOS}"
                            sh "java -version"
                            sh "mvn test -Djava.version=${currentJava}"
                        }
                    }
                }
            }
        }
        
        parallel tasks
    }
}
```

### 多浏览器测试

```groovy
node {
    def browsers = ['chrome', 'firefox', 'safari', 'edge']
    
    stage('Build') {
        sh 'npm install'
        sh 'npm run build'
    }
    
    stage('E2E Tests') {
        def tasks = [:]
        
        browsers.each { browser ->
            tasks["Test on ${browser}"] = {
                sh "npm run test:e2e -- --browser=${browser}"
            }
        }
        
        parallel tasks
    }
}
```

## failFast 选项

### 快速失败

```groovy
node {
    stage('Parallel Tests') {
        parallel(
            failFast: true,  // 任何一个失败立即停止
            'Test 1': {
                sh 'mvn test -Dtest=Suite1'
            },
            'Test 2': {
                sh 'mvn test -Dtest=Suite2'
            },
            'Test 3': {
                sh 'mvn test -Dtest=Suite3'
            }
        )
    }
}
```

### 不快速失败（默认）

```groovy
node {
    stage('Parallel Tests') {
        parallel(
            failFast: false,  // 即使某个失败也继续执行其他任务
            'Test 1': {
                sh 'mvn test -Dtest=Suite1'
            },
            'Test 2': {
                sh 'exit 1'  // 这个会失败
            },
            'Test 3': {
                sh 'mvn test -Dtest=Suite3'  // 但这个继续执行
            }
        )
    }
}
```

## 并行阶段

### 在不同节点上并行

```groovy
stage('Parallel Builds') {
    parallel(
        'Build on Linux': {
            node('linux') {
                checkout scm
                sh 'make build'
            }
        },
        'Build on Windows': {
            node('windows') {
                checkout scm
                bat 'build.bat'
            }
        },
        'Build on Mac': {
            node('mac') {
                checkout scm
                sh 'make build'
            }
        }
    )
}
```

### 嵌套并行

```groovy
node {
    stage('Setup') {
        checkout scm
        sh 'mvn clean compile'
    }
    
    stage('Parallel Tests') {
        parallel(
            'Backend Tests': {
                parallel(
                    'Unit Tests': {
                        sh 'mvn test -Dtest=*UnitTest'
                    },
                    'Integration Tests': {
                        sh 'mvn test -Dtest=*IntegrationTest'
                    }
                )
            },
            'Frontend Tests': {
                parallel(
                    'Unit Tests': {
                        sh 'npm run test:unit'
                    },
                    'E2E Tests': {
                        sh 'npm run test:e2e'
                    }
                )
            }
        )
    }
}
```

## 实战示例

### 示例 1：多环境部署

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    def environments = [
        [name: 'dev', replicas: 1, approve: false],
        [name: 'qa', replicas: 2, approve: false],
        [name: 'staging', replicas: 3, approve: true]
    ]
    
    stage('Build') {
        checkout scm
        sh "docker build -t myapp:${version} ."
        sh "docker push myapp:${version}"
    }
    
    stage('Deploy to All Environments') {
        def tasks = [:]
        
        environments.each { env ->
            def currentEnv = env
            
            tasks["Deploy to ${currentEnv.name}"] = {
                stage("${currentEnv.name}") {
                    if (currentEnv.approve) {
                        input message: "Deploy to ${currentEnv.name}?"
                    }
                    
                    echo "Deploying to ${currentEnv.name}"
                    sh """
                        kubectl set image deployment/myapp \\
                            myapp=myapp:${version} \\
                            -n ${currentEnv.name}
                        
                        kubectl scale deployment/myapp \\
                            --replicas=${currentEnv.replicas} \\
                            -n ${currentEnv.name}
                    """
                    
                    timeout(time: 5, unit: 'MINUTES') {
                        sh """
                            kubectl rollout status deployment/myapp \\
                                -n ${currentEnv.name}
                        """
                    }
                    
                    echo "✅ Deployed to ${currentEnv.name}"
                }
            }
        }
        
        parallel tasks
    }
}
```

### 示例 2：多架构构建

```groovy
node {
    def architectures = ['amd64', 'arm64', 'armv7']
    def version = "1.0.${env.BUILD_NUMBER}"
    def imageName = "myapp"
    
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build Multi-Arch Images') {
        def tasks = [:]
        
        architectures.each { arch ->
            tasks["Build ${arch}"] = {
                sh """
                    docker buildx build \\
                        --platform linux/${arch} \\
                        -t ${imageName}:${version}-${arch} \\
                        --push \\
                        .
                """
            }
        }
        
        parallel tasks
    }
    
    stage('Create Manifest') {
        def manifestCmd = "docker manifest create ${imageName}:${version}"
        
        architectures.each { arch ->
            manifestCmd += " ${imageName}:${version}-${arch}"
        }
        
        sh manifestCmd
        sh "docker manifest push ${imageName}:${version}"
        
        echo "✅ Multi-arch image published: ${imageName}:${version}"
    }
}
```

### 示例 3：并行测试套件

```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh 'mvn clean package -DskipTests'
        stash name: 'app', includes: '**'
    }
    
    stage('Parallel Test Suites') {
        def testSuites = [
            'UserTests',
            'ProductTests',
            'OrderTests',
            'PaymentTests',
            'ShippingTests'
        ]
        
        def tasks = [:]
        
        testSuites.each { suite ->
            tasks["Test ${suite}"] = {
                node {
                    unstash 'app'
                    
                    try {
                        sh "mvn test -Dtest=${suite}"
                        junit "target/surefire-reports/${suite}*.xml"
                    } catch (Exception e) {
                        echo "❌ ${suite} failed: ${e.getMessage()}"
                        currentBuild.result = 'UNSTABLE'
                    }
                }
            }
        }
        
        parallel tasks
    }
}
```

### 示例 4：数据库迁移并行测试

```groovy
node {
    def databases = ['mysql', 'postgresql', 'oracle']
    
    stage('Checkout') {
        checkout scm
    }
    
    stage('Test Migrations') {
        def tasks = [:]
        
        databases.each { db ->
            tasks["Test ${db}"] = {
                node {
                    unstash 'app'
                    
                    def containerId = sh(
                        returnStdout: true,
                        script: "docker run -d ${db}:latest"
                    ).trim()
                    
                    try {
                        // 等待数据库启动
                        sleep 10
                        
                        // 获取数据库连接信息
                        def dbHost = sh(
                            returnStdout: true,
                            script: "docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' ${containerId}"
                        ).trim()
                        
                        // 运行迁移
                        sh """
                            export DB_HOST=${dbHost}
                            export DB_TYPE=${db}
                            ./run-migrations.sh
                        """
                        
                        echo "✅ ${db} migration successful"
                    } finally {
                        // 清理容器
                        sh "docker stop ${containerId}"
                        sh "docker rm ${containerId}"
                    }
                }
            }
        }
        
        parallel tasks
    }
}
```

### 示例 5：性能测试（不同负载）

```groovy
node {
    def loadLevels = [
        [name: 'Light', users: 10, duration: 60],
        [name: 'Medium', users: 50, duration: 120],
        [name: 'Heavy', users: 100, duration: 180]
    ]
    
    stage('Deploy Test Environment') {
        sh './deploy-test.sh'
    }
    
    stage('Performance Tests') {
        def tasks = [:]
        
        loadLevels.each { load ->
            tasks["${load.name} Load"] = {
                echo "Running ${load.name} load test"
                echo "Users: ${load.users}, Duration: ${load.duration}s"
                
                sh """
                    jmeter -n \\
                        -t test-plan.jmx \\
                        -Jusers=${load.users} \\
                        -Jduration=${load.duration} \\
                        -l results-${load.name}.jtl \\
                        -e -o reports/${load.name}
                """
                
                archiveArtifacts "reports/${load.name}/**"
                publishHTML([
                    reportDir: "reports/${load.name}",
                    reportFiles: 'index.html',
                    reportName: "${load.name} Load Test Report"
                ])
            }
        }
        
        parallel tasks
    }
}
```

## 资源管理

### 限制并发数

```groovy
node {
    def tasks = [:]
    def maxConcurrent = 3
    
    // 假设有 10 个任务
    (1..10).each { i ->
        tasks["Task ${i}"] = {
            echo "Running task ${i}"
            sh "sleep 5"
        }
    }
    
    // 使用 lock 限制并发
    tasks.each { name, task ->
        task = {
            lock(resource: 'parallel-limit', quantity: 1) {
                task()
            }
        }
    }
    
    parallel tasks
}
```

### 节点资源分配

```groovy
def runParallelBuilds() {
    def tasks = [:]
    
    // 每个任务请求特定资源
    tasks['CPU Intensive'] = {
        node('high-cpu') {
            sh 'make compile'
        }
    }
    
    tasks['Memory Intensive'] = {
        node('high-memory') {
            sh 'npm run build'
        }
    }
    
    tasks['GPU Task'] = {
        node('gpu') {
            sh 'python train.py'
        }
    }
    
    parallel tasks
}

runParallelBuilds()
```

## 错误处理

### 收集所有错误

```groovy
node {
    def errors = []
    
    stage('Parallel Tests') {
        def tasks = [:]
        
        ['Test1', 'Test2', 'Test3'].each { test ->
            tasks[test] = {
                try {
                    sh "mvn test -Dtest=${test}"
                } catch (Exception e) {
                    errors.add("${test}: ${e.getMessage()}")
                }
            }
        }
        
        parallel tasks
    }
    
    stage('Report') {
        if (errors) {
            echo "❌ Errors occurred:"
            errors.each { error ->
                echo "  - ${error}"
            }
            error("Build failed with ${errors.size()} error(s)")
        } else {
            echo "✅ All tests passed"
        }
    }
}
```

### 部分失败继续

```groovy
node {
    def results = [:]
    
    stage('Deploy') {
        def tasks = [:]
        
        ['env1', 'env2', 'env3'].each { env ->
            tasks["Deploy ${env}"] = {
                try {
                    sh "./deploy.sh ${env}"
                    results[env] = 'SUCCESS'
                } catch (Exception e) {
                    results[env] = 'FAILED'
                    echo "❌ ${env} deployment failed: ${e.getMessage()}"
                }
            }
        }
        
        parallel tasks
    }
    
    stage('Summary') {
        def successful = results.findAll { k, v -> v == 'SUCCESS' }
        def failed = results.findAll { k, v -> v == 'FAILED' }
        
        echo "Successful: ${successful.keySet()}"
        echo "Failed: ${failed.keySet()}"
        
        if (failed) {
            currentBuild.result = 'UNSTABLE'
        }
    }
}
```

## 性能优化

### 1. 合理分组

```groovy
// ❌ 不好：太多小任务
parallel(
    'Test 1': { sh 'test1' },
    'Test 2': { sh 'test2' },
    // ... 50 个小任务
)

// ✅ 好：分组执行
parallel(
    'Group 1': {
        sh 'test1'
        sh 'test2'
        // ... 相关的 10 个测试
    },
    'Group 2': {
        sh 'test11'
        sh 'test12'
        // ... 另外 10 个测试
    }
)
```

### 2. 使用 stash/unstash

```groovy
node {
    stage('Build') {
        sh 'mvn package'
        stash name: 'app', includes: 'target/*.jar'
    }
    
    stage('Parallel Tests') {
        parallel(
            'Test 1': {
                node {
                    unstash 'app'
                    sh './test1.sh'
                }
            },
            'Test 2': {
                node {
                    unstash 'app'
                    sh './test2.sh'
                }
            }
        )
    }
}
```

### 3. 避免资源竞争

```groovy
// ❌ 不好：可能的文件冲突
parallel(
    'Task 1': {
        writeFile file: 'output.txt', text: 'data1'
    },
    'Task 2': {
        writeFile file: 'output.txt', text: 'data2'
    }
)

// ✅ 好：使用独立的文件
parallel(
    'Task 1': {
        writeFile file: 'output-1.txt', text: 'data1'
    },
    'Task 2': {
        writeFile file: 'output-2.txt', text: 'data2'
    }
)
```

## 监控和可视化

### 添加时间戳

```groovy
timestamps {
    node {
        stage('Parallel') {
            parallel(
                'Task 1': {
                    echo 'Task 1 start'
                    sh 'sleep 10'
                    echo 'Task 1 end'
                },
                'Task 2': {
                    echo 'Task 2 start'
                    sh 'sleep 5'
                    echo 'Task 2 end'
                }
            )
        }
    }
}
```

### 性能统计

```groovy
node {
    def startTime = System.currentTimeMillis()
    def taskTimes = [:]
    
    stage('Parallel Tasks') {
        def tasks = [:]
        
        ['Task1', 'Task2', 'Task3'].each { taskName ->
            tasks[taskName] = {
                def taskStart = System.currentTimeMillis()
                
                sh "sleep ${(Math.random() * 10).toInteger()}"
                
                def taskEnd = System.currentTimeMillis()
                taskTimes[taskName] = taskEnd - taskStart
            }
        }
        
        parallel tasks
    }
    
    stage('Report') {
        def totalTime = System.currentTimeMillis() - startTime
        
        echo "Performance Report:"
        echo "Total time: ${totalTime}ms"
        
        taskTimes.each { task, time ->
            echo "${task}: ${time}ms (${(time/totalTime*100).round(2)}%)"
        }
    }
}
```

## 小结

并行构建的关键点：

1. **基础**: 使用 `parallel()` 执行并发任务
2. **动态**: 从列表/配置动态生成任务
3. **矩阵**: 多维度组合测试
4. **failFast**: 控制失败策略
5. **资源**: 合理分配和限制资源
6. **错误**: 妥善处理并行任务中的错误

**实战建议**：
- 识别可并行的任务（测试、部署、构建）
- 考虑资源限制（CPU、内存、网络）
- 注意文件/资源冲突
- 使用 stash/unstash 共享数据
- 添加监控和统计

**下一步**：[动态 Pipeline →](./03-dynamic-pipelines.md)
