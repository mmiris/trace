# Jenkins + Groovy 快速参考手册

> 常用语法和命令速查

## 目录

- [Pipeline 基本结构](#pipeline-基本结构)
- [常用步骤](#常用步骤)
- [Groovy 基础语法](#groovy-基础语法)
- [Shell 集成](#shell-集成)
- [环境变量](#环境变量)
- [错误处理](#错误处理)
- [并行执行](#并行执行)
- [凭证管理](#凭证管理)
- [常用插件步骤](#常用插件步骤)
- [调试技巧](#调试技巧)

---

## Pipeline 基本结构

```groovy
// 最基本的 Pipeline
node {
    stage('Stage Name') {
        // 步骤
    }
}

// 指定节点标签
node('linux') {
    stage('Stage Name') {
        // 在 linux 节点上执行
    }
}

// 在特定目录中执行
node {
    dir('/path/to/directory') {
        // 在指定目录执行
    }
}
```

---

## 常用步骤

### 输出和打印

```groovy
echo "Hello Jenkins"
println "This is Groovy println"
```

### 执行 Shell

```groovy
// 基本执行
sh 'ls -la'
sh 'echo "Hello"'

// 返回输出
def output = sh(returnStdout: true, script: 'pwd').trim()

// 返回状态码
def status = sh(returnStatus: true, script: 'exit 1')

// 多行脚本
sh '''
    #!/bin/bash
    echo "Line 1"
    echo "Line 2"
'''

// 带标签（日志中显示）
sh(label: 'Deploy Application', script: './deploy.sh')
```

### 文件操作

```groovy
// 写文件
writeFile file: 'test.txt', text: 'Hello World'

// 读文件
def content = readFile 'test.txt'

// 读 JSON
def json = readJSON file: 'config.json'

// 读 YAML
def yaml = readYaml file: 'config.yaml'

// 检查文件是否存在
if (fileExists('test.txt')) {
    echo 'File exists'
}

// 归档产物
archiveArtifacts artifacts: '**/target/*.jar', fingerprint: true

// 删除文件
sh 'rm file.txt'
```

### 目录操作

```groovy
// 切换目录
dir('src') {
    sh 'ls'
}

// 获取当前目录
echo "Current dir: ${pwd()}"

// 创建目录
sh 'mkdir -p /path/to/dir'

// 删除目录及内容
deleteDir()  // 清空当前目录
```

### 代码检出

```groovy
// 从 SCM 检出
checkout scm

// 从 Git 检出（指定分支）
checkout([
    $class: 'GitSCM',
    branches: [[name: '*/master']],
    userRemoteConfigs: [[url: 'https://github.com/user/repo.git']]
])
```

### 睡眠和等待

```groovy
// 睡眠（秒）
sleep 10

// 睡眠（分钟）
sleep time: 5, unit: 'MINUTES'

// 等待用户输入
input message: 'Deploy to production?', ok: 'Deploy'

// 带参数的输入
def userInput = input(
    message: 'Choose environment',
    parameters: [
        choice(name: 'ENV', choices: ['dev', 'test', 'prod'])
    ]
)
```

### 构建其他 Job

```groovy
// 触发其他 Job
build job: 'other-job'

// 带参数触发
build job: 'other-job', parameters: [
    string(name: 'VERSION', value: '1.0.0')
]

// 等待完成并获取结果
def buildResult = build job: 'other-job', wait: true
echo "Build number: ${buildResult.number}"
```

---

## Groovy 基础语法

### 变量

```groovy
// 定义变量
def myVar = "value"
def number = 42
def flag = true

// 字符串插值
def name = "Jenkins"
echo "Hello ${name}"  // Hello Jenkins

// 多行字符串
def multiline = '''
    Line 1
    Line 2
'''

// GString vs String
def str1 = 'single'   // String
def str2 = "double"   // GString (支持插值)
```

### 列表 (List)

```groovy
// 创建列表
def list = [1, 2, 3, 4, 5]
def empty = []

// 访问元素
echo list[0]        // 第一个元素
echo list[-1]       // 最后一个元素
echo list[1..3]     // 子列表

// 添加元素
list.add(6)
list << 7           // 等同于 add

// 常用方法
list.size()         // 长度
list.each { item -> echo "${item}" }  // 遍历
list.collect { it * 2 }  // 转换
list.find { it > 3 }     // 查找
list.findAll { it > 3 }  // 查找所有
list.join(', ')          // 连接成字符串
```

### 映射 (Map)

```groovy
// 创建 Map
def map = [
    name: 'Jenkins',
    version: '2.0',
    port: 8080
]

// 访问
echo map.name       // 方式1
echo map['name']    // 方式2

// 添加/修改
map.newKey = 'value'
map['another'] = 123

// 遍历
map.each { key, value ->
    echo "${key} = ${value}"
}
```

### 条件判断

```groovy
if (condition) {
    // ...
} else if (otherCondition) {
    // ...
} else {
    // ...
}

// 三元运算符
def result = condition ? "yes" : "no"

// Elvis 运算符（默认值）
def value = someVar ?: "default"

// Switch
switch (value) {
    case 'a':
        echo 'A'
        break
    case 'b':
        echo 'B'
        break
    default:
        echo 'Default'
}
```

### 循环

```groovy
// for 循环
for (i = 0; i < 5; i++) {
    echo "${i}"
}

// 遍历列表
def list = [1, 2, 3]
for (item in list) {
    echo "${item}"
}

// each 方法（推荐）
list.each { item ->
    echo "${item}"
}

// while
def i = 0
while (i < 5) {
    echo "${i}"
    i++
}
```

### 函数

```groovy
// 定义函数
def myFunction(param1, param2) {
    return param1 + param2
}

// 调用
def result = myFunction(10, 20)

// 闭包
def myClosure = { param ->
    echo "Param: ${param}"
}

myClosure("test")

// 带默认参数
def greet(name = "World") {
    echo "Hello ${name}"
}
```

---

## Shell 集成

### Groovy 变量传递给 Shell

```groovy
def version = "1.0.0"
def app = "myapp"

// 方法 1: 字符串插值（双引号）
sh "echo Version: ${version}"

// 方法 2: 环境变量
withEnv(["VERSION=${version}", "APP=${app}"]) {
    sh '''
        echo "Version: $VERSION"
        echo "App: $APP"
    '''
}
```

### Shell 输出传递给 Groovy

```groovy
// 捕获输出
def output = sh(
    returnStdout: true,
    script: 'ls -la'
).trim()

echo "Output: ${output}"

// 捕获状态码
def status = sh(
    returnStatus: true,
    script: 'exit 1'
)

if (status == 0) {
    echo "Success"
} else {
    echo "Failed with status: ${status}"
}
```

### 转义规则

```groovy
// Groovy 变量用 ${var}
def groovyVar = "test"
sh "echo ${groovyVar}"

// Shell 变量用 \$var (转义 $)
sh '''
    SHELL_VAR="value"
    echo \$SHELL_VAR
'''

// 混合使用
sh """
    echo "Groovy: ${groovyVar}"
    SHELL_VAR="hello"
    echo "Shell: \$SHELL_VAR"
"""
```

---

## 环境变量

### 常用内置环境变量

```groovy
env.BUILD_NUMBER        // 构建编号
env.BUILD_ID            // 构建 ID
env.BUILD_URL           // 构建 URL
env.JOB_NAME            // Job 名称
env.WORKSPACE           // 工作空间路径
env.JENKINS_HOME        // Jenkins 主目录
env.NODE_NAME           // 节点名称
env.BRANCH_NAME         // Git 分支名（多分支 Pipeline）
env.GIT_COMMIT          // Git commit hash
```

### 设置环境变量

```groovy
// 方法 1: 直接设置
env.MY_VAR = "value"

// 方法 2: withEnv
withEnv(['MY_VAR=value', 'ANOTHER=123']) {
    sh 'echo $MY_VAR'
}

// 方法 3: 环境块（声明式）
// environment {
//     MY_VAR = "value"
// }
```

### 获取环境变量

```groovy
// 获取
echo env.PATH
echo "${env.WORKSPACE}"

// 检查是否存在
if (env.MY_VAR) {
    echo "MY_VAR exists"
}

// 使用默认值
def value = env.MY_VAR ?: "default"
```

---

## 错误处理

### try-catch-finally

```groovy
try {
    sh 'command_that_might_fail'
} catch (Exception e) {
    echo "Error: ${e.getMessage()}"
    // 可以选择继续或重新抛出
    // throw e
} finally {
    echo "Cleanup..."
}
```

### 错误时继续

```groovy
// 忽略错误
sh 'command || true'

// 或
def status = sh(returnStatus: true, script: 'command')
if (status != 0) {
    echo "Command failed but continuing..."
}
```

### 主动失败

```groovy
// 立即失败
error "Build failed: reason"

// 条件失败
if (someCondition) {
    error "Condition not met"
}
```

### 重试机制

```groovy
// 重试 3 次
retry(3) {
    sh 'unstable_command'
}

// 超时控制
timeout(time: 30, unit: 'MINUTES') {
    sh 'long_running_command'
}
```

---

## 并行执行

```groovy
parallel (
    'Task 1': {
        echo "Running task 1"
        sh 'task1.sh'
    },
    'Task 2': {
        echo "Running task 2"
        sh 'task2.sh'
    },
    'Task 3': {
        echo "Running task 3"
        sh 'task3.sh'
    }
)

// 失败快速模式
parallel failFast: true, (
    'Job A': { sh 'job-a.sh' },
    'Job B': { sh 'job-b.sh' }
)
```

---

## 凭证管理

```groovy
// 用户名密码
withCredentials([usernamePassword(
    credentialsId: 'my-credentials',
    usernameVariable: 'USERNAME',
    passwordVariable: 'PASSWORD'
)]) {
    sh '''
        echo "User: $USERNAME"
        # 使用 $PASSWORD
    '''
}

// SSH Key
withCredentials([sshUserPrivateKey(
    credentialsId: 'ssh-key',
    keyFileVariable: 'SSH_KEY'
)]) {
    sh 'ssh -i $SSH_KEY user@host command'
}

// 文本凭证
withCredentials([string(
    credentialsId: 'api-token',
    variable: 'API_TOKEN'
)]) {
    sh 'curl -H "Authorization: Bearer $API_TOKEN" api.example.com'
}

// 文件凭证
withCredentials([file(
    credentialsId: 'config-file',
    variable: 'CONFIG'
)]) {
    sh 'cat $CONFIG'
}
```

---

## 常用插件步骤

### JUnit 测试报告

```groovy
// 发布测试结果
junit '**/target/surefire-reports/*.xml'
junit testResults: '**/test-results/*.xml', allowEmptyResults: true
```

### 邮件通知

```groovy
emailext (
    subject: "Build ${BUILD_NUMBER} - ${currentBuild.result}",
    body: "Check console output at ${BUILD_URL}",
    to: 'team@example.com'
)
```

### Slack 通知

```groovy
slackSend (
    color: 'good',
    message: "Build #${BUILD_NUMBER} succeeded"
)
```

### Git 操作

```groovy
// 获取分支名
def branch = sh(returnStdout: true, script: 'git rev-parse --abbrev-ref HEAD').trim()

// 获取 commit hash
def commit = sh(returnStdout: true, script: 'git rev-parse HEAD').trim()

// 获取 commit 消息
def message = sh(returnStdout: true, script: 'git log -1 --pretty=%B').trim()
```

---

## 调试技巧

### 打印调试信息

```groovy
// 打印变量
echo "Variable: ${myVar}"

// 打印对象
echo myVar.getClass().toString()
echo myVar.dump()

// 打印所有环境变量
env.getEnvironment().each { key, value ->
    echo "${key} = ${value}"
}
```

### Shell 调试

```groovy
sh '''
    #!/bin/bash
    set -x  # 打印每条命令
    set -e  # 遇到错误退出
    
    echo "Debugging..."
'''
```

### 分段测试

```groovy
node {
    stage('Test 1') { echo "Test 1" }
    stage('Test 2') { echo "Test 2" }
    // 逐步添加更多 stage
}
```

---

## 有用的代码片段

### 获取时间戳

```groovy
def timestamp = new Date().format('yyyyMMdd-HHmmss')
echo "Timestamp: ${timestamp}"
```

### 判断分支

```groovy
if (env.BRANCH_NAME == 'master') {
    echo "Main branch"
} else if (env.BRANCH_NAME.startsWith('feature/')) {
    echo "Feature branch"
}
```

### 动态生成 stage

```groovy
def environments = ['dev', 'test', 'prod']

environments.each { env ->
    stage("Deploy to ${env}") {
        echo "Deploying to ${env}"
    }
}
```

### 检查文件变化

```groovy
def changes = sh(
    returnStdout: true,
    script: 'git diff --name-only HEAD~1'
).trim()

echo "Changed files: ${changes}"
```

---

## 快速参考卡片

| 需求 | 代码 |
|------|------|
| 打印信息 | `echo "message"` |
| 执行 shell | `sh 'command'` |
| 获取输出 | `sh(returnStdout: true, script: 'cmd').trim()` |
| 定义变量 | `def var = "value"` |
| 字符串插值 | `"Hello ${name}"` |
| 列表遍历 | `list.each { item -> }` |
| 错误处理 | `try { } catch (e) { }` |
| 并行执行 | `parallel ( 'A': { }, 'B': { } )` |
| 环境变量 | `env.VAR_NAME` |
| 睡眠等待 | `sleep 10` |
| 文件读写 | `readFile 'file'` / `writeFile file: 'f', text: 't'` |
| 切换目录 | `dir('path') { }` |
| 用户输入 | `input message: 'msg'` |

---

## 更多资源

- **Jenkins 文档**: https://www.jenkins.io/doc/
- **Pipeline 语法**: https://www.jenkins.io/doc/book/pipeline/syntax/
- **Pipeline 步骤参考**: https://www.jenkins.io/doc/pipeline/steps/
- **Groovy 文档**: https://groovy-lang.org/documentation.html

---

**提示**：将此文档保存为书签，编写 Pipeline 时随时查阅！
