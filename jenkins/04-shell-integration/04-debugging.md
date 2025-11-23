# 调试技巧大全

> 让你的 Pipeline 问题无所遁形 - Jenkins 专业调试指南

## 调试的黄金法则

1. **逐步测试**：从简单到复杂，逐步添加代码
2. **打印一切**：使用 echo 和 set -x 打印所有信息
3. **保存日志**：将输出保存到文件便于分析
4. **隔离问题**：注释掉部分代码，定位问题位置
5. **查看完整日志**：不要只看摘要，要看完整的 Console Output
6. **使用 Replay**：Jenkins 的杀手级调试功能
7. **善用插件**：Timestamp、AnsiColor 等让日志更易读

## Jenkins 特有的调试功能 ⭐

### 1. Replay（重放）- 最强大的调试工具

**Replay** 允许你修改 Pipeline 代码并立即重新运行，无需提交代码或配置 Job。

#### 如何使用 Replay

1. 在构建历史中点击某次构建
2. 左侧菜单中点击 **"Replay"**
3. 修改 Pipeline 代码
4. 点击 **"Run"** 重新执行

#### Replay 的优势

```groovy
// 原始代码
node {
    stage('Build') {
        sh 'mvn clean package'
    }
}

// 在 Replay 中快速测试修改，无需提交代码：
// - 添加 echo 调试信息
// - 修改命令参数
// - 注释掉某些步骤
// - 添加错误处理

// 修改后的代码（在 Replay 中）
node {
    stage('Build') {
        echo "DEBUG: Starting build..."
        echo "WORKSPACE: ${WORKSPACE}"
        echo "BUILD_NUMBER: ${BUILD_NUMBER}"
        
        // 添加调试信息
        sh 'pwd'
        sh 'ls -la'
        sh 'env | sort'
        
        // 原始命令
        sh 'mvn clean package'
        
        echo "DEBUG: Build completed"
    }
}
```

#### Replay 最佳实践

```groovy
// 技巧 1: 使用 Replay 逐步启用代码
node {
    stage('Test Stage 1') {
        echo "Stage 1 works"
    }
    
    // 先注释掉，在 Replay 中逐步启用
    // stage('Test Stage 2') {
    //     echo "Stage 2 works"
    // }
    
    // stage('Test Stage 3') {
    //     echo "Stage 3 works"
    // }
}

// 技巧 2: 使用 Replay 测试不同参数
node {
    stage('Test') {
        def timeout = 300  // 在 Replay 中快速修改这个值
        
        sh "timeout ${timeout} ./run-tests.sh"
    }
}

// 技巧 3: 使用 Replay 添加详细日志
node {
    stage('Deploy') {
        // 在 Replay 中临时添加详细日志
        echo "=".multiply(50)
        echo "DEBUG: Deployment configuration"
        echo "=".multiply(50)
        echo "APP_NAME: myapp"
        echo "VERSION: 1.0.0"
        echo "=".multiply(50)
        
        sh './deploy.sh'
    }
}
```

### 2. Timestamp Wrapper - 显示每行日志的时间

使用 **Timestamps** 插件，在日志中显示精确的时间戳。

#### 安装插件
```
Manage Jenkins → Manage Plugins → Available → 搜索 "Timestamper"
```

#### 使用方法

```groovy
// 方法 1: 包装整个 Pipeline
timestamps {
    node {
        stage('Build') {
            echo "This will have timestamp"
            sh 'sleep 5'
            echo "After 5 seconds"
        }
    }
}

// 方法 2: 包装特定部分
node {
    timestamps {
        stage('Timed Section') {
            echo "Start"
            sh 'sleep 2'
            echo "After 2 seconds"
            sh 'sleep 3'
            echo "After 3 more seconds"
        }
    }
}

// 日志输出示例：
// [2025-10-25 10:30:45] Start
// [2025-10-25 10:30:47] After 2 seconds
// [2025-10-25 10:30:50] After 3 more seconds
```

#### 性能分析利器

```groovy
timestamps {
    node {
        def startTime = System.currentTimeMillis()
        
        stage('Checkout') {
            def stageStart = System.currentTimeMillis()
            checkout scm
            def duration = (System.currentTimeMillis() - stageStart) / 1000
            echo "Checkout took ${duration}s"
        }
        
        stage('Build') {
            def stageStart = System.currentTimeMillis()
            sh 'mvn clean package'
            def duration = (System.currentTimeMillis() - stageStart) / 1000
            echo "Build took ${duration}s"
        }
        
        stage('Test') {
            def stageStart = System.currentTimeMillis()
            sh 'mvn test'
            def duration = (System.currentTimeMillis() - stageStart) / 1000
            echo "Test took ${duration}s"
        }
        
        def totalDuration = (System.currentTimeMillis() - startTime) / 1000
        echo "Total pipeline took ${totalDuration}s"
    }
}
```

### 3. AnsiColor - 彩色日志输出

使用 **AnsiColor** 插件让日志更易读，支持颜色高亮。

#### 安装插件
```
Manage Jenkins → Manage Plugins → Available → 搜索 "AnsiColor"
```

#### 使用方法

```groovy
// 包装 Pipeline
ansiColor('xterm') {
    node {
        stage('Colorful Logs') {
            // Shell 命令的颜色会自动显示
            sh '''
                echo -e "\\033[32mSuccess message in green\\033[0m"
                echo -e "\\033[33mWarning message in yellow\\033[0m"
                echo -e "\\033[31mError message in red\\033[0m"
            '''
        }
    }
}

// 实用示例：彩色状态输出
ansiColor('xterm') {
    node {
        stage('Health Check') {
            def services = ['api', 'web', 'db']
            
            services.each { service ->
                def status = sh(
                    returnStatus: true,
                    script: "systemctl is-active ${service}"
                )
                
                if (status == 0) {
                    sh "echo -e '\\033[32m✓ ${service} is running\\033[0m'"
                } else {
                    sh "echo -e '\\033[31m✗ ${service} is NOT running\\033[0m'"
                }
            }
        }
    }
}
```

#### 自定义彩色输出函数

```groovy
def colorEcho(String color, String message) {
    def colors = [
        red: '\\033[31m',
        green: '\\033[32m',
        yellow: '\\033[33m',
        blue: '\\033[34m',
        magenta: '\\033[35m',
        cyan: '\\033[36m',
        reset: '\\033[0m'
    ]
    
    sh "echo -e '${colors[color]}${message}${colors.reset}'"
}

ansiColor('xterm') {
    node {
        stage('Colored Output') {
            colorEcho('green', '✓ Build successful')
            colorEcho('yellow', '⚠ Warning: deprecated API')
            colorEcho('red', '✗ Test failed')
            colorEcho('blue', 'ℹ Information message')
        }
    }
}
```

### 4. Build Timeout - 防止构建挂起

使用 **Timeout** 防止 Pipeline 无限期等待。

```groovy
// 全局超时
timeout(time: 30, unit: 'MINUTES') {
    node {
        stage('Build') {
            sh 'mvn clean package'
        }
    }
}

// 分阶段超时
node {
    stage('Quick Build') {
        timeout(time: 5, unit: 'MINUTES') {
            sh 'make build'
        }
    }
    
    stage('Long Test') {
        timeout(time: 30, unit: 'MINUTES') {
            sh 'make test'
        }
    }
}

// 超时后执行清理
try {
    timeout(time: 10, unit: 'MINUTES') {
        sh './long-running-task.sh'
    }
} catch (org.jenkinsci.plugins.workflow.steps.FlowInterruptedException e) {
    echo "Task timed out!"
    // 执行清理
    sh 'pkill -f long-running-task'
}
```

### 5. Input Step - 暂停并检查

使用 `input` 暂停 Pipeline，方便查看当前状态。

```groovy
node {
    stage('Build') {
        sh 'mvn clean package'
        
        // 暂停，让你有时间检查构建产物
        input message: 'Check build artifacts before continuing', 
              ok: 'Continue'
        
        // 可以在这期间：
        // - 查看工作空间文件
        // - 检查日志
        // - 手动测试
    }
    
    stage('Deploy') {
        // 生产部署前需要确认
        input message: 'Deploy to production?',
              ok: 'Deploy',
              submitter: 'admin,ops-team'  // 只有特定用户能确认
        
        sh './deploy-prod.sh'
    }
}
```

### 6. Pipeline Script Console - 运行时调试

在构建过程中打开 Script Console 进行调试。

#### 访问方式
```
构建页面 → Paused for Input → Pipeline Steps → Script Console
```

#### 在 Console 中可以执行的代码

```groovy
// 查看当前环境变量
println env.getEnvironment()

// 查看工作空间内容
new File(env.WORKSPACE).eachFile { file ->
    println file.name
}

// 查看所有变量
println binding.variables

// 执行 Shell 命令
def output = ['sh', '-c', 'ls -la'].execute().text
println output
```

## 调试工具和方法

### 1. Echo 调试法（最简单）

```groovy
node {
    stage('Debug with Echo') {
        def myVar = "test"
        echo "======================================"
        echo "调试信息开始"
        echo "======================================"
        
        // 打印变量
        echo "Variable value: ${myVar}"
        
        // 打印变量类型
        echo "Variable type: ${myVar.getClass()}"
        
        // 打印环境变量
        echo "NODE_NAME: ${env.NODE_NAME}"
        echo "WORKSPACE: ${env.WORKSPACE}"
        echo "BUILD_NUMBER: ${env.BUILD_NUMBER}"
        
        // 打印所有环境变量
        echo "All environment variables:"
        env.getEnvironment().each { key, value ->
            echo "${key} = ${value}"
        }
        
        echo "======================================"
        echo "调试信息结束"
        echo "======================================"
    }
}
```

### 2. Shell 脚本调试（set -x）

```groovy
node {
    stage('Debug Shell') {
        sh '''
            #!/bin/bash
            set -x  # 打印每一条执行的命令
            set -e  # 遇到错误立即退出
            
            echo "Starting deployment..."
            
            # 每条命令执行前都会打印出来
            cd /tmp
            pwd
            ls -la
            
            # 可以看到变量的值
            APP_NAME="myapp"
            echo "App name is: ${APP_NAME}"
        '''
    }
}
```

### 3. 查看完整环境信息

```groovy
node {
    stage('Environment Info') {
        echo "=============== System Info ==============="
        sh 'uname -a'
        sh 'cat /etc/os-release'
        
        echo "=============== User Info ==============="
        sh 'whoami'
        sh 'id'
        sh 'groups'
        
        echo "=============== Directory Info ==============="
        sh 'pwd'
        sh 'ls -la'
        
        echo "=============== Environment Variables ==============="
        sh 'env | sort'
        
        echo "=============== Disk Usage ==============="
        sh 'df -h'
        
        echo "=============== Memory Info ==============="
        sh 'free -h'
        
        echo "=============== Process Info ==============="
        sh 'ps aux | head -20'
    }
}
```

### 4. 捕获并打印 Shell 输出

```groovy
node {
    stage('Capture Output') {
        // 方法 1：直接捕获
        def output = sh(
            returnStdout: true,
            script: 'ls -la'
        )
        echo "Command output:"
        echo output
        
        // 方法 2：保存到文件再读取
        sh 'ls -la > output.txt'
        def fileContent = readFile 'output.txt'
        echo "File content:"
        echo fileContent
        
        // 方法 3：捕获错误输出
        sh '''
            command_that_fails > stdout.log 2> stderr.log || true
        '''
        def stdout = readFile 'stdout.log'
        def stderr = readFile 'stderr.log'
        echo "STDOUT: ${stdout}"
        echo "STDERR: ${stderr}"
    }
}
```

### 5. 使用 try-catch 捕获详细错误

```groovy
node {
    stage('Error Handling') {
        try {
            sh 'command_that_might_fail'
        } catch (Exception e) {
            echo "======================================"
            echo "错误详情："
            echo "======================================"
            echo "错误消息: ${e.getMessage()}"
            echo "错误类型: ${e.getClass()}"
            echo "堆栈跟踪:"
            e.printStackTrace()
            
            // 可以选择继续或失败
            // throw e  // 重新抛出，Pipeline 失败
            echo "已捕获错误，继续执行"
        }
    }
}
```

### 6. 分段测试法

```groovy
node {
    // 从简单的开始测试
    stage('Test 1 - Basic') {
        echo "Test 1 passed"
    }
    
    stage('Test 2 - With Variable') {
        def var = "test"
        echo "Variable: ${var}"
        echo "Test 2 passed"
    }
    
    stage('Test 3 - Simple Shell') {
        sh 'echo "Hello"'
        echo "Test 3 passed"
    }
    
    stage('Test 4 - Complex Shell') {
        sh '''
            echo "Starting complex operation..."
            # 逐步添加更多命令
        '''
        echo "Test 4 passed"
    }
    
    // 逐步添加更多阶段，定位问题
}
```

### 7. 检查文件和目录

```groovy
node {
    stage('Check Files') {
        echo "当前目录内容："
        sh 'ls -la'
        
        echo "检查特定文件是否存在："
        sh '''
            if [ -f "pom.xml" ]; then
                echo "pom.xml 存在"
                cat pom.xml
            else
                echo "pom.xml 不存在"
            fi
        '''
        
        echo "查找特定类型的文件："
        sh 'find . -name "*.java" -type f'
        
        echo "检查目录权限："
        sh 'ls -ld .'
    }
}
```

### 8. 测试变量传递

```groovy
node {
    stage('Variable Passing Test') {
        // Groovy 变量
        def groovyVar = "Hello from Groovy"
        echo "Groovy variable: ${groovyVar}"
        
        // 传递给 Shell - 方法 1
        sh "echo 'Received in shell: ${groovyVar}'"
        
        // 传递给 Shell - 方法 2
        withEnv(["MY_VAR=${groovyVar}"]) {
            sh 'echo "Env variable: $MY_VAR"'
        }
        
        // 从 Shell 返回
        def shellOutput = sh(
            returnStdout: true,
            script: 'echo "Hello from Shell"'
        ).trim()
        echo "Received from shell: ${shellOutput}"
    }
}
```

### 9. 时间戳和性能分析

```groovy
node {
    stage('Performance Test') {
        // 记录开始时间
        def startTime = System.currentTimeMillis()
        echo "开始时间: ${new Date(startTime)}"
        
        // 执行操作
        sh 'sleep 5'
        
        // 记录结束时间
        def endTime = System.currentTimeMillis()
        echo "结束时间: ${new Date(endTime)}"
        
        // 计算耗时
        def duration = (endTime - startTime) / 1000
        echo "执行耗时: ${duration} 秒"
    }
}
```

### 10. Blue Ocean 可视化调试

Blue Ocean 提供了更好的可视化界面：

1. 安装 Blue Ocean 插件
2. 访问：`http://your-jenkins/blue`
3. 可以看到：
   - 每个 stage 的执行时间
   - 并行执行的可视化
   - 更清晰的日志输出
   - 失败节点的高亮

```groovy
// Blue Ocean 友好的 Pipeline
node {
    stage('Checkout') {
        echo "检出代码..."
        checkout scm
    }
    
    stage('Build') {
        echo "构建中..."
        sh 'mvn clean package'
    }
    
    stage('Test') {
        echo "测试中..."
        sh 'mvn test'
    }
    
    // 在 Blue Ocean 中可以清晰看到每个 stage 的状态
}
```

## 常见问题调试

### 问题 1: 变量未定义

```groovy
// ❌ 错误示例
node {
    stage('Build') {
        sh 'echo $MY_VAR'  // MY_VAR 未定义
    }
}

// ✅ 调试方法
node {
    stage('Build') {
        // 检查变量是否定义
        echo "MY_VAR is: ${env.MY_VAR}"
        
        // 使用默认值
        def myVar = env.MY_VAR ?: 'default_value'
        echo "Using: ${myVar}"
    }
}
```

### 问题 2: 权限错误

```groovy
node {
    stage('Permission Debug') {
        // 检查当前用户
        sh 'whoami'
        sh 'id'
        
        // 检查文件权限
        sh 'ls -la /path/to/file'
        
        // 检查目录权限
        sh 'ls -ld /path/to/directory'
        
        // 尝试访问
        sh 'cat /path/to/file || echo "无法读取文件"'
    }
}
```

### 问题 3: 命令找不到

```groovy
node {
    stage('Command Not Found Debug') {
        // 检查命令是否存在
        sh 'which docker || echo "Docker not found"'
        sh 'which mvn || echo "Maven not found"'
        
        // 检查 PATH
        sh 'echo $PATH'
        
        // 手动指定完整路径
        sh '/usr/local/bin/docker version'
    }
}
```

### 问题 4: 网络连接问题

```groovy
node {
    stage('Network Debug') {
        // 测试连通性
        sh 'ping -c 3 google.com || echo "无法连接到 google.com"'
        
        // 测试端口
        sh 'nc -zv github.com 443 || echo "无法连接到 GitHub"'
        
        // 检查 DNS
        sh 'nslookup github.com || dig github.com'
        
        // 检查代理设置
        sh 'env | grep -i proxy'
    }
}
```

### 问题 5: Shell 脚本语法错误

```groovy
node {
    stage('Shell Syntax Debug') {
        // 先在本地测试 Shell 脚本
        // 然后在 Pipeline 中使用
        
        sh '''
            #!/bin/bash
            set -e  # 错误时退出
            set -x  # 打印命令
            
            # 检查语法
            bash -n /path/to/script.sh || echo "语法错误"
            
            # 执行脚本
            /path/to/script.sh
        '''
    }
}
```

## 调试技巧总结

| 技巧 | 何时使用 | 示例 |
|------|---------|------|
| echo | 随时随地 | `echo "Debug: ${var}"` |
| set -x | Shell 脚本复杂 | `set -x` 在脚本开头 |
| try-catch | 预期可能失败 | `try { } catch { }` |
| returnStdout | 需要获取输出 | `sh(returnStdout: true, ...)` |
| 分段测试 | 定位问题位置 | 注释部分代码 |
| env 打印 | 环境问题 | `sh 'env \| sort'` |
| Blue Ocean | 可视化调试 | 查看执行流程 |

### 7. Pipeline Syntax Generator - 代码生成器

Jenkins 提供的交互式代码生成工具。

#### 访问方式
```
Pipeline Job → Pipeline Syntax（左侧菜单）
或直接访问: http://your-jenkins/job/your-job/pipeline-syntax/
```

#### 使用场景

```groovy
// 不确定怎么写 checkout 代码？
// 使用 Syntax Generator:
// 1. 选择 "checkout: Check out from version control"
// 2. 填写 Git URL、分支等
// 3. 点击 "Generate Pipeline Script"
// 4. 复制生成的代码

// 生成的代码示例：
checkout([
    $class: 'GitSCM',
    branches: [[name: '*/master']],
    userRemoteConfigs: [[
        url: 'https://github.com/user/repo.git',
        credentialsId: 'github-credentials'
    ]]
])

// 不确定 withCredentials 怎么用？
// Syntax Generator 会生成正确的代码：
withCredentials([
    usernamePassword(
        credentialsId: 'docker-hub',
        usernameVariable: 'DOCKER_USER',
        passwordVariable: 'DOCKER_PASS'
    )
]) {
    sh 'docker login -u $DOCKER_USER -p $DOCKER_PASS'
}
```

### 8. Blue Ocean - 可视化调试

Blue Ocean 提供现代化的可视化界面，极大改善调试体验。

#### 安装
```
Manage Jenkins → Manage Plugins → Available → "Blue Ocean"
```

#### 访问
```
http://your-jenkins/blue
```

#### Blue Ocean 的优势

```groovy
node {
    // 在 Blue Ocean 中每个 stage 都有独立的日志视图
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh 'mvn clean package'
    }
    
    stage('Test') {
        parallel (
            'Unit Tests': {
                sh 'mvn test'
            },
            'Integration Tests': {
                sh 'mvn integration-test'
            }
        )
        // Blue Ocean 会并排显示并行执行的日志
    }
    
    stage('Deploy') {
        sh './deploy.sh'
    }
}

// Blue Ocean 提供：
// ✓ 每个 stage 的执行时间
// ✓ 并行执行的可视化
// ✓ 失败节点的高亮
// ✓ 更清晰的日志分组
// ✓ Git 提交信息和变更
```

### 9. Stage View 和 Pipeline Steps

查看 Pipeline 执行的详细步骤。

#### 在构建页面：
- **Stage View**: 显示所有 stage 的状态和耗时
- **Pipeline Steps**: 显示每个步骤的详细信息

```groovy
node {
    // 每个 stage 在 Stage View 中显示为一列
    stage('Prepare') {
        echo "Preparing..."
    }
    
    stage('Build') {
        echo "Building..."
        sh 'make build'
    }
    
    stage('Test') {
        echo "Testing..."
        sh 'make test'
    }
    
    // 点击失败的 stage 可以快速定位问题
}
```

### 10. Console Output 增强

让 Console Output 更易读的技巧。

```groovy
node {
    stage('Enhanced Logging') {
        // 技巧 1: 使用分隔符
        echo "=" * 80
        echo "开始构建"
        echo "=" * 80
        
        // 技巧 2: 使用 label 参数
        sh(
            label: 'Build Application',
            script: 'mvn clean package'
        )
        
        // 技巧 3: 结构化日志
        def logSection(String title, Closure body) {
            echo "\n" + "+" + "-" * 78 + "+"
            echo "| ${title.padRight(76)} |"
            echo "+" + "-" * 78 + "+"
            body()
            echo "+" + "-" * 78 + "+\n"
        }
        
        logSection("Compilation") {
            sh 'javac *.java'
        }
        
        logSection("Testing") {
            sh 'java org.junit.runner.JUnitCore TestSuite'
        }
    }
}

// 输出示例：
// +------------------------------------------------------------------------------+
// | Compilation                                                                  |
// +------------------------------------------------------------------------------+
// javac *.java
// +------------------------------------------------------------------------------+
```

### 11. 诊断插件和工具

#### Support Plugin - 生成诊断包

```
Manage Jenkins → System Information → Download Support Bundle
```

包含：
- 系统配置
- 插件列表
- 日志文件
- 线程转储
- 堆转储

#### Pipeline: Groovy Libraries - 查看共享库

```
Manage Jenkins → Configure System → Global Pipeline Libraries
```

查看和调试共享库代码。

### 12. Script Approval - 脚本审批

解决脚本审批问题。

```groovy
// 有些 Groovy 代码需要管理员审批
node {
    stage('Script Approval') {
        // 如果遇到 "Scripts not permitted to use..." 错误
        // 1. 去 Manage Jenkins → In-process Script Approval
        // 2. 审批待处理的脚本签名
        // 3. 重新运行构建
        
        // 或者使用已批准的方法
        def files = sh(
            returnStdout: true,
            script: 'find . -name "*.java"'
        ).trim()
        
        echo "Found files: ${files}"
    }
}
```

## 高级调试技巧

### 1. 使用环境变量标记调试模式

```groovy
node {
    def isDebug = env.DEBUG == 'true'
    
    if (isDebug) {
        echo "DEBUG MODE ENABLED"
        echo "All environment variables:"
        sh 'env | sort'
    }
    
    stage('Build') {
        if (isDebug) {
            echo "DEBUG: Starting build..."
            sh 'ls -la'
        }
        
        sh 'mvn clean package'
        
        if (isDebug) {
            echo "DEBUG: Build artifacts:"
            sh 'ls -la target/'
        }
    }
}

// 运行时设置: DEBUG=true
```

### 2. 条件性详细日志

```groovy
def verboseLog = env.VERBOSE == 'true'

def log(String message, boolean verbose = false) {
    if (!verbose || verboseLog) {
        echo message
    }
}

node {
    stage('Build') {
        log("Starting build")  // 总是显示
        log("Checking dependencies...", true)  // 只在 VERBOSE 模式显示
        sh 'mvn clean package'
        log("Build complete")
    }
}
```

### 3. 保存调试快照

```groovy
node {
    def saveDebugSnapshot(String stage) {
        def timestamp = new Date().format('yyyyMMdd-HHmmss')
        def snapshotDir = "debug-${stage}-${timestamp}"
        
        sh """
            mkdir -p ${snapshotDir}
            
            # 保存环境变量
            env > ${snapshotDir}/env.txt
            
            # 保存目录结构
            ls -laR > ${snapshotDir}/files.txt
            
            # 保存进程信息
            ps aux > ${snapshotDir}/processes.txt
            
            # 保存系统信息
            uname -a > ${snapshotDir}/system.txt
            df -h > ${snapshotDir}/disk.txt
            free -h > ${snapshotDir}/memory.txt
        """
        
        archiveArtifacts artifacts: "${snapshotDir}/**", allowEmptyArchive: true
    }
    
    stage('Build') {
        try {
            sh 'mvn clean package'
        } catch (Exception e) {
            saveDebugSnapshot('build')
            throw e
        }
    }
}
```

### 4. 使用 Groovy Sandbox 测试

在 Script Console 中测试 Groovy 代码：

```groovy
// Manage Jenkins → Script Console

// 测试字符串操作
def str = "Hello Jenkins"
println str.toUpperCase()

// 测试列表操作
def list = [1, 2, 3, 4, 5]
def doubled = list.collect { it * 2 }
println doubled

// 测试 Map 操作
def config = [name: 'myapp', version: '1.0.0']
config.each { k, v ->
    println "${k}: ${v}"
}

// 测试文件操作（谨慎使用）
def workspace = "/var/lib/jenkins/workspace/myjob"
new File(workspace).eachFile { file ->
    println file.name
}
```

### 5. 远程调试 Pipeline

当 Pipeline 在 Agent 上执行时：

```groovy
node('remote-agent') {
    stage('Remote Debug') {
        // 打印 Agent 信息
        echo "Running on: ${env.NODE_NAME}"
        echo "Workspace: ${env.WORKSPACE}"
        
        // 检查 Agent 环境
        sh '''
            echo "Hostname: $(hostname)"
            echo "User: $(whoami)"
            echo "Home: $HOME"
            echo "Path: $PATH"
        '''
        
        // 测试网络连通性
        sh '''
            ping -c 3 master-jenkins-host
            curl -I http://master-jenkins-host:8080
        '''
        
        // 检查 Agent 资源
        sh '''
            echo "Disk Usage:"
            df -h
            echo "Memory:"
            free -h
            echo "CPU:"
            top -bn1 | head -20
        '''
    }
}
```

## 调试 Checklist

遇到问题时，按顺序检查：

### Level 1: 基础检查
- [ ] 查看完整的 Console Output
- [ ] 检查是 Groovy 错误还是 Shell 错误
- [ ] 使用 Replay 功能快速测试修改
- [ ] 查看 Stage View 定位失败阶段

### Level 2: 环境检查
- [ ] 打印相关变量的值
- [ ] 检查文件和目录是否存在
- [ ] 检查权限问题
- [ ] 检查网络连接
- [ ] 查看环境变量

### Level 3: 深入调试
- [ ] 使用 set -x 追踪 Shell 执行
- [ ] 使用 timestamps 插件查看时间
- [ ] 使用 ansiColor 让日志更清晰
- [ ] 分段测试，注释掉部分代码
- [ ] 在 Script Console 中测试 Groovy 代码

### Level 4: 高级诊断
- [ ] 使用 input 暂停检查状态
- [ ] 保存调试快照
- [ ] 查看 Blue Ocean 可视化
- [ ] 检查 Script Approval
- [ ] 下载 Support Bundle

## 实用调试模板

```groovy
// 复制这个模板用于调试
node {
    stage('Debug Info') {
        echo "========================================="
        echo "调试信息"
        echo "========================================="
        
        echo "环境变量:"
        sh 'env | sort'
        
        echo "当前目录:"
        sh 'pwd && ls -la'
        
        echo "系统信息:"
        sh 'uname -a'
        
        echo "========================================="
    }
    
    stage('Your Code Here') {
        try {
            // 你的代码
            echo "执行你的代码..."
        } catch (Exception e) {
            echo "错误: ${e.getMessage()}"
            throw e
        }
    }
}
```

## 下一步

掌握这些调试技巧后，你将能够：
- ✅ 快速定位 Pipeline 问题
- ✅ 理解 Pipeline 的执行过程
- ✅ 解决各种常见错误

**继续学习**：[错误处理最佳实践 →](./05-error-handling.md)
