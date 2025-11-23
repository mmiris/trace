# 变量和环境

> 掌握 Pipeline 中的变量作用域和环境变量管理

## 变量定义

### 基本变量

```groovy
node {
    stage('Variables') {
        // def 定义变量（局部作用域）
        def appName = 'myapp'
        def version = '1.0.0'
        def isProduction = true
        
        echo "App: ${appName}"
        echo "Version: ${version}"
        echo "Production: ${isProduction}"
        
        // 不使用 def（全局作用域，不推荐）
        globalVar = 'accessible everywhere'
    }
    
    stage('Access Global') {
        echo globalVar  // 可以访问
        // echo appName  // 错误！appName 是局部变量
    }
}
```

### 变量类型

```groovy
node {
    stage('Variable Types') {
        // 字符串
        def str1 = 'single quotes'
        def str2 = "double quotes with ${str1}"
        def str3 = """
multi
line
string
        """
        
        // 数字
        def intNum = 42
        def floatNum = 3.14
        
        // 布尔
        def isTrue = true
        def isFalse = false
        
        // 列表
        def list = ['item1', 'item2', 'item3']
        
        // Map
        def map = [
            key1: 'value1',
            key2: 'value2'
        ]
        
        // null
        def empty = null
    }
}
```

### 变量作用域

```groovy
def globalVar = 'global'  // Pipeline 级别

node {
    def nodeVar = 'in node'  // node 级别
    
    stage('Stage 1') {
        def stageVar = 'in stage 1'  // stage 级别
        
        echo globalVar  // ✅ 可访问
        echo nodeVar    // ✅ 可访问
        echo stageVar   // ✅ 可访问
    }
    
    stage('Stage 2') {
        echo globalVar  // ✅ 可访问
        echo nodeVar    // ✅ 可访问
        // echo stageVar  // ❌ 不可访问
    }
}

// 实际建议
def buildInfo = [:]  // 在顶层定义共享数据

node {
    stage('Build') {
        buildInfo.version = '1.0.0'
        buildInfo.commit = sh(
            returnStdout: true,
            script: 'git rev-parse HEAD'
        ).trim()
    }
    
    stage('Deploy') {
        echo "Deploying version ${buildInfo.version}"
        echo "Commit: ${buildInfo.commit}"
    }
}
```

## 环境变量

### Jenkins 内置环境变量

```groovy
node {
    stage('Built-in Variables') {
        // 构建信息
        echo "Build Number: ${env.BUILD_NUMBER}"
        echo "Build ID: ${env.BUILD_ID}"
        echo "Build URL: ${env.BUILD_URL}"
        echo "Build Tag: ${env.BUILD_TAG}"
        
        // Job 信息
        echo "Job Name: ${env.JOB_NAME}"
        echo "Job Base Name: ${env.JOB_BASE_NAME}"
        echo "Jenkins URL: ${env.JENKINS_URL}"
        
        // 工作空间
        echo "Workspace: ${env.WORKSPACE}"
        echo "Node Name: ${env.NODE_NAME}"
        
        // Git 信息（如果配置了 Git）
        echo "Branch: ${env.BRANCH_NAME}"
        echo "Git Commit: ${env.GIT_COMMIT}"
        echo "Git URL: ${env.GIT_URL}"
        
        // 其他
        echo "Executor Number: ${env.EXECUTOR_NUMBER}"
        echo "Java Home: ${env.JAVA_HOME}"
    }
}
```

### 常用环境变量列表

```groovy
node {
    stage('Environment Variables') {
        echo """
========================================
Jenkins Environment Variables
========================================
BUILD_NUMBER:     ${env.BUILD_NUMBER}
BUILD_ID:         ${env.BUILD_ID}
BUILD_URL:        ${env.BUILD_URL}
JOB_NAME:         ${env.JOB_NAME}
WORKSPACE:        ${env.WORKSPACE}
JENKINS_HOME:     ${env.JENKINS_HOME}
BRANCH_NAME:      ${env.BRANCH_NAME ?: 'N/A'}
CHANGE_ID:        ${env.CHANGE_ID ?: 'N/A'}
GIT_COMMIT:       ${env.GIT_COMMIT ?: 'N/A'}
GIT_BRANCH:       ${env.GIT_BRANCH ?: 'N/A'}
========================================
        """
    }
}
```

### 打印所有环境变量

有时候需要调试，想看到所有的 env 变量。有以下几种方法：

**方法 1：使用 Groovy 遍历所有 env**

```groovy
node {
    stage('Print All Env Variables') {
        // 方式 1：打印所有环境变量
        echo "=== All Environment Variables ==="
        env.getEnvironment().each { key, value ->
            echo "${key}=${value}"
        }
    }
}
```

**方法 2：使用 Shell 命令**

```groovy
node {
    stage('Print All Env Variables') {
        // 方式 2：使用 env 命令（更简洁）
        sh 'env | sort'
        
        // 或者使用 printenv
        sh 'printenv | sort'
        
        // 只显示 Jenkins 相关的环境变量
        sh 'env | grep -E "^(BUILD|JOB|JENKINS|GIT|WORKSPACE)"'
    }
}
```

**方法 3：结合 Groovy 和 Shell**

```groovy
node {
    stage('Print Env Variables') {
        // 先在 Groovy 中打印
        echo "=== Jenkins Build Info ==="
        println "Build Number: ${env.BUILD_NUMBER}"
        println "Job Name: ${env.JOB_NAME}"
        println "Workspace: ${env.WORKSPACE}"
        
        // 再在 Shell 中打印
        echo "=== All System Environment Variables ==="
        sh 'env | sort'
    }
}
```

**方法 4：格式化输出**

```groovy
node {
    stage('Print Env Variables Formatted') {
        // 将环境变量导出到文件
        def envVars = []
        env.getEnvironment().each { key, value ->
            envVars << "${key}=${value}"
        }
        
        // 按键排序
        envVars.sort().each { echo it }
        
        // 或者保存到文件
        writeFile file: 'env-dump.txt', text: envVars.sort().join('\n')
        
        echo "Environment variables saved to: ${env.WORKSPACE}/env-dump.txt"
    }
}
```

**方法 5：分类打印环境变量**

```groovy
node {
    stage('Print Env Variables Categorized') {
        def env_dict = env.getEnvironment()
        
        // Jenkins 相关
        echo "=== Jenkins Build Variables ==="
        ['BUILD_NUMBER', 'BUILD_ID', 'BUILD_URL', 'JOB_NAME', 'NODE_NAME', 'EXECUTOR_NUMBER'].each { key ->
            echo "${key}: ${env_dict.get(key, 'N/A')}"
        }
        
        // 工作空间
        echo "\n=== Workspace ==="
        ['WORKSPACE', 'JENKINS_HOME'].each { key ->
            echo "${key}: ${env_dict.get(key, 'N/A')}"
        }
        
        // Git 信息
        echo "\n=== Git Information ==="
        ['GIT_COMMIT', 'GIT_BRANCH', 'GIT_URL', 'BRANCH_NAME'].each { key ->
            echo "${key}: ${env_dict.get(key, 'N/A')}"
        }
        
        // 系统信息
        echo "\n=== System ==="
        ['JAVA_HOME', 'PATH', 'HOME', 'USER'].each { key ->
            echo "${key}: ${env_dict.get(key, 'N/A')}"
        }
    }
}
```

**实用示例：快速调试脚本**

```groovy
@NonCPS
def printAllEnv() {
    """
    以下是常用的所有环境变量：
    
    === Jenkins 构建信息 ===
    BUILD_NUMBER:        ${env.BUILD_NUMBER}
    BUILD_ID:            ${env.BUILD_ID}
    BUILD_URL:           ${env.BUILD_URL}
    BUILD_TAG:           ${env.BUILD_TAG}
    BUILD_DISPLAY_NAME:  ${env.BUILD_DISPLAY_NAME}
    
    === Job 信息 ===
    JOB_NAME:            ${env.JOB_NAME}
    JOB_BASE_NAME:       ${env.JOB_BASE_NAME}
    JOB_URL:             ${env.JOB_URL}
    
    === 节点信息 ===
    NODE_NAME:           ${env.NODE_NAME}
    NODE_LABELS:         ${env.NODE_LABELS}
    EXECUTOR_NUMBER:     ${env.EXECUTOR_NUMBER}
    
    === 工作空间 ===
    WORKSPACE:           ${env.WORKSPACE}
    JENKINS_HOME:        ${env.JENKINS_HOME}
    
    === Git 信息 ===
    GIT_COMMIT:          ${env.GIT_COMMIT ?: 'N/A'}
    GIT_BRANCH:          ${env.GIT_BRANCH ?: 'N/A'}
    GIT_URL:             ${env.GIT_URL ?: 'N/A'}
    BRANCH_NAME:         ${env.BRANCH_NAME ?: 'N/A'}
    CHANGE_ID:           ${env.CHANGE_ID ?: 'N/A'}
    CHANGE_AUTHOR:       ${env.CHANGE_AUTHOR ?: 'N/A'}
    
    === 系统信息 ===
    JAVA_HOME:           ${env.JAVA_HOME}
    PATH:                ${env.PATH}
    HOME:                ${env.HOME}
    USER:                ${env.USER}
    
    """
}

node {
    stage('Debug') {
        echo printAllEnv()
        
        // 或者直接打印所有变量
        sh 'echo "=== All Environment Variables ===" && env | sort'
    }
}
```

### 设置环境变量

```groovy
node {
    stage('Set Environment Variables') {
        // 方法 1：使用 env 对象
        env.MY_VAR = 'my value'
        env.VERSION = '1.0.0'
        
        echo "MY_VAR: ${env.MY_VAR}"
        
        // 在 Shell 中使用
        sh 'echo "MY_VAR from shell: $MY_VAR"'
        
        // 方法 2：使用 withEnv
        withEnv(['APP_NAME=myapp', 'PORT=8080']) {
            echo "App: ${env.APP_NAME}"
            echo "Port: ${env.PORT}"
            
            sh '''
                echo "App from shell: $APP_NAME"
                echo "Port from shell: $PORT"
            '''
        }
        
        // withEnv 仅在其块内有效
        // echo env.APP_NAME  // 在这里不可用
    }
}
```

### 环境变量优先级

```groovy
node {
    // 设置全局环境变量
    env.MY_VAR = 'global'
    
    stage('Priority') {
        echo "Global: ${env.MY_VAR}"  // global
        
        // withEnv 覆盖全局变量
        withEnv(['MY_VAR=local']) {
            echo "Local: ${env.MY_VAR}"  // local
        }
        
        echo "After withEnv: ${env.MY_VAR}"  // global
    }
}
```

## 参数化构建

### 定义参数

```groovy
properties([
    parameters([
        // 字符串参数
        string(
            name: 'VERSION',
            defaultValue: '1.0.0',
            description: 'Version to deploy'
        ),
        
        // 选择参数
        choice(
            name: 'ENVIRONMENT',
            choices: ['dev', 'staging', 'prod'],
            description: 'Target environment'
        ),
        
        // 布尔参数
        booleanParam(
            name: 'RUN_TESTS',
            defaultValue: true,
            description: 'Run tests before deployment'
        ),
        
        // 文本参数（多行）
        text(
            name: 'RELEASE_NOTES',
            defaultValue: '',
            description: 'Release notes'
        ),
        
        // 密码参数
        password(
            name: 'API_KEY',
            defaultValue: '',
            description: 'API Key'
        )
    ])
])

node {
    stage('Use Parameters') {
        echo "Version: ${params.VERSION}"
        echo "Environment: ${params.ENVIRONMENT}"
        echo "Run tests: ${params.RUN_TESTS}"
        
        if (params.RUN_TESTS) {
            echo "Running tests..."
            sh 'mvn test'
        }
        
        sh "./deploy.sh ${params.ENVIRONMENT} ${params.VERSION}"
    }
}
```

### 动态参数

```groovy
// 根据条件设置不同的参数
def getParameters() {
    def params = [
        string(name: 'VERSION', defaultValue: '1.0.0')
    ]
    
    // 只在主分支显示生产环境选项
    if (env.BRANCH_NAME == 'master') {
        params << choice(
            name: 'ENVIRONMENT',
            choices: ['staging', 'prod']
        )
    } else {
        params << choice(
            name: 'ENVIRONMENT',
            choices: ['dev']
        )
    }
    
    return params
}

properties([
    parameters(getParameters())
])

node {
    stage('Deploy') {
        echo "Deploying to ${params.ENVIRONMENT}"
    }
}
```

### 参数验证

```groovy
properties([
    parameters([
        string(name: 'VERSION'),
        choice(name: 'ENVIRONMENT', choices: ['dev', 'staging', 'prod'])
    ])
])

node {
    stage('Validate Parameters') {
        // 验证版本格式
        if (!params.VERSION.matches(/\d+\.\d+\.\d+/)) {
            error("Invalid version format: ${params.VERSION}")
        }
        
        // 验证环境
        def validEnvs = ['dev', 'staging', 'prod']
        if (!(params.ENVIRONMENT in validEnvs)) {
            error("Invalid environment: ${params.ENVIRONMENT}")
        }
        
        echo "Parameters validated successfully"
    }
    
    stage('Deploy') {
        sh "./deploy.sh ${params.ENVIRONMENT} ${params.VERSION}"
    }
}
```

## 配置管理

### 从文件加载配置

```groovy
node {
    stage('Load Configuration') {
        checkout scm
        
        // 从 JSON 加载
        def config = readJSON file: 'config.json'
        
        echo "App: ${config.app.name}"
        echo "Version: ${config.app.version}"
        
        // 从 YAML 加载
        def yamlConfig = readYaml file: 'config.yaml'
        
        // 从 Properties 加载
        def props = readProperties file: 'build.properties'
        echo "Property: ${props['key']}"
    }
}
```

### 环境特定配置

```groovy
def loadConfig(environment) {
    def configFile = "config/${environment}.json"
    
    if (!fileExists(configFile)) {
        error("Configuration file not found: ${configFile}")
    }
    
    return readJSON file: configFile
}

properties([
    parameters([
        choice(name: 'ENVIRONMENT', choices: ['dev', 'staging', 'prod'])
    ])
])

node {
    stage('Load Config') {
        checkout scm
        
        def config = loadConfig(params.ENVIRONMENT)
        
        echo "Database: ${config.database.host}"
        echo "API URL: ${config.api.url}"
        
        // 设置为环境变量
        env.DB_HOST = config.database.host
        env.API_URL = config.api.url
    }
    
    stage('Deploy') {
        sh '''
            echo "Deploying with:"
            echo "  DB_HOST: $DB_HOST"
            echo "  API_URL: $API_URL"
        '''
    }
}
```

### 配置优先级

```groovy
def getConfig(environment) {
    // 默认配置
    def config = [
        database: [
            host: 'localhost',
            port: 3306
        ],
        app: [
            port: 8080
        ]
    ]
    
    // 加载环境特定配置
    def envConfigFile = "config/${environment}.json"
    if (fileExists(envConfigFile)) {
        def envConfig = readJSON file: envConfigFile
        
        // 合并配置（环境配置覆盖默认配置）
        config = config + envConfig
    }
    
    return config
}

node {
    def config = getConfig('prod')
    echo "Final config: ${config}"
}
```

## 凭证和密钥

### 使用 Jenkins 凭证

```groovy
node {
    stage('Use Credentials') {
        // 用户名密码
        withCredentials([
            usernamePassword(
                credentialsId: 'github-creds',
                usernameVariable: 'GIT_USER',
                passwordVariable: 'GIT_PASS'
            )
        ]) {
            // 在 Groovy 中使用
            echo "User: ${GIT_USER}"
            // 注意：密码不会在日志中显示
            
            // 在 Shell 中使用
            sh '''
                git clone https://${GIT_USER}:${GIT_PASS}@github.com/user/repo.git
            '''
        }
        
        // 字符串凭证（API Token 等）
        withCredentials([
            string(credentialsId: 'api-token', variable: 'API_TOKEN')
        ]) {
            sh 'curl -H "Authorization: Bearer ${API_TOKEN}" https://api.example.com'
        }
        
        // SSH 密钥
        withCredentials([
            sshUserPrivateKey(
                credentialsId: 'ssh-key',
                keyFileVariable: 'SSH_KEY',
                usernameVariable: 'SSH_USER'
            )
        ]) {
            sh '''
                ssh -i ${SSH_KEY} ${SSH_USER}@server "ls -la"
            '''
        }
        
        // 文件凭证
        withCredentials([
            file(credentialsId: 'kubeconfig', variable: 'KUBECONFIG')
        ]) {
            sh 'kubectl --kubeconfig=${KUBECONFIG} get pods'
        }
    }
}
```

### 安全最佳实践

```groovy
node {
    stage('Security Best Practices') {
        // ✅ 好：使用 withCredentials
        withCredentials([
            string(credentialsId: 'api-key', variable: 'API_KEY')
        ]) {
            sh 'curl -H "X-API-Key: ${API_KEY}" https://api.example.com'
        }
        
        // ❌ 不好：直接在代码中写密钥
        // sh 'curl -H "X-API-Key: secret123" https://api.example.com'
        
        // ❌ 不好：从参数传递密钥（会显示在日志中）
        // sh "curl -H \"X-API-Key: ${params.API_KEY}\" https://api.example.com"
        
        // ✅ 好：使用掩码防止密钥泄露
        wrap([$class: 'MaskPasswordsBuildWrapper', 
              varPasswordPairs: [[password: env.SECRET_KEY]]]) {
            echo "Secret: ${env.SECRET_KEY}"  // 会被掩码为 ****
        }
    }
}
```

## 实战示例

### 示例 1：多环境配置管理

```groovy
def configs = [
    dev: [
        apiUrl: 'https://dev-api.example.com',
        dbHost: 'dev-db.example.com',
        replicas: 1,
        resources: [cpu: '100m', memory: '256Mi']
    ],
    staging: [
        apiUrl: 'https://staging-api.example.com',
        dbHost: 'staging-db.example.com',
        replicas: 2,
        resources: [cpu: '500m', memory: '512Mi']
    ],
    prod: [
        apiUrl: 'https://api.example.com',
        dbHost: 'prod-db.example.com',
        replicas: 5,
        resources: [cpu: '2000m', memory: '4Gi']
    ]
]

properties([
    parameters([
        choice(name: 'ENVIRONMENT', choices: ['dev', 'staging', 'prod']),
        string(name: 'VERSION', defaultValue: '1.0.0')
    ])
])

node {
    def config = configs[params.ENVIRONMENT]
    
    stage('Configure') {
        echo "Environment: ${params.ENVIRONMENT}"
        echo "API URL: ${config.apiUrl}"
        echo "Database: ${config.dbHost}"
        echo "Replicas: ${config.replicas}"
        
        // 设置环境变量
        env.API_URL = config.apiUrl
        env.DB_HOST = config.dbHost
        env.REPLICAS = config.replicas
        env.CPU = config.resources.cpu
        env.MEMORY = config.resources.memory
    }
    
    stage('Deploy') {
        withCredentials([
            usernamePassword(
                credentialsId: 'k8s-creds',
                usernameVariable: 'K8S_USER',
                passwordVariable: 'K8S_PASS'
            )
        ]) {
            sh '''
                kubectl create deployment myapp \\
                    --image=myapp:${VERSION} \\
                    --replicas=${REPLICAS}
                
                kubectl set env deployment/myapp \\
                    API_URL=${API_URL} \\
                    DB_HOST=${DB_HOST}
                
                kubectl set resources deployment/myapp \\
                    --requests=cpu=${CPU},memory=${MEMORY}
            '''
        }
    }
}
```

### 示例 2：动态环境变量

```groovy
def buildEnvVars = [:]

node {
    stage('Collect Build Info') {
        // 收集构建信息
        buildEnvVars.BUILD_TIME = new Date().format('yyyy-MM-dd HH:mm:ss')
        buildEnvVars.BUILD_USER = currentBuild.getBuildCauses('hudson.model.Cause$UserIdCause')[0]?.userId ?: 'system'
        
        checkout scm
        
        buildEnvVars.GIT_COMMIT = sh(
            returnStdout: true,
            script: 'git rev-parse HEAD'
        ).trim()
        
        buildEnvVars.GIT_BRANCH = sh(
            returnStdout: true,
            script: 'git rev-parse --abbrev-ref HEAD'
        ).trim()
        
        buildEnvVars.GIT_AUTHOR = sh(
            returnStdout: true,
            script: 'git log -1 --format="%an"'
        ).trim()
    }
    
    stage('Build') {
        // 将构建信息注入到应用
        def envVarsList = buildEnvVars.collect { k, v -> "${k}=${v}" }
        
        withEnv(envVarsList) {
            sh '''
                echo "Building with:"
                echo "  Build Time: ${BUILD_TIME}"
                echo "  Build User: ${BUILD_USER}"
                echo "  Git Commit: ${GIT_COMMIT}"
                echo "  Git Branch: ${GIT_BRANCH}"
                echo "  Git Author: ${GIT_AUTHOR}"
                
                # 将信息写入构建产物
                cat > build-info.properties <<EOF
build.time=${BUILD_TIME}
build.user=${BUILD_USER}
git.commit=${GIT_COMMIT}
git.branch=${GIT_BRANCH}
git.author=${GIT_AUTHOR}
EOF
                
                mvn clean package
            '''
        }
        
        archiveArtifacts artifacts: 'build-info.properties'
    }
}
```

### 示例 3：配置验证

```groovy
def validateConfig(config) {
    def errors = []
    
    // 验证必需字段
    if (!config.appName) {
        errors << "Missing required field: appName"
    }
    
    if (!config.version) {
        errors << "Missing required field: version"
    }
    
    // 验证格式
    if (config.version && !config.version.matches(/\d+\.\d+\.\d+/)) {
        errors << "Invalid version format: ${config.version}"
    }
    
    // 验证范围
    if (config.replicas && (config.replicas < 1 || config.replicas > 10)) {
        errors << "Replicas must be between 1 and 10, got: ${config.replicas}"
    }
    
    if (errors) {
        error("Configuration validation failed:\n" + errors.join('\n'))
    }
    
    echo "✅ Configuration validated successfully"
}

node {
    stage('Load and Validate Config') {
        def config = readJSON file: 'config.json'
        validateConfig(config)
        
        echo "Using configuration: ${config}"
    }
}
```

## 小结

变量和环境的关键点：

1. **变量作用域**: 使用 `def` 定义局部变量，顶层定义共享变量
2. **环境变量**: 通过 `env` 对象访问，使用 `withEnv` 设置
3. **参数化**: 使用 `properties` 和 `parameters` 定义构建参数
4. **配置管理**: 从文件加载配置，支持多环境
5. **凭证安全**: 使用 `withCredentials` 安全访问敏感信息
6. **最佳实践**: 避免硬编码，使用配置文件和参数

**下一步**：[控制流 →](./04-control-flow.md)
