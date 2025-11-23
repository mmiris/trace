# 动态 Pipeline

> 根据配置文件和条件动态生成 Pipeline 逻辑

## 为什么需要动态 Pipeline？

**问题场景**：
- 10 个微服务，每个都需要类似的构建流程
- 不同项目需要不同的测试步骤
- 根据分支/环境调整部署策略

**传统方式（重复代码）**：
```groovy
// 每个项目都要写一遍
node {
    stage('Build Service1') { ... }
    stage('Test Service1') { ... }
    stage('Deploy Service1') { ... }
}
```

**动态方式（配置驱动）**：
```groovy
// config.json: ["service1", "service2", ...]
def config = readJSON file: 'config.json'
config.each { service ->
    stage("Build ${service}") { ... }
}
```

## 从配置文件生成 Pipeline

### JSON 配置

**配置文件 (pipeline-config.json)**:
```json
{
  "services": [
    {
      "name": "user-service",
      "buildTool": "maven",
      "testCommand": "mvn test",
      "deployEnv": "production"
    },
    {
      "name": "order-service",
      "buildTool": "gradle",
      "testCommand": "./gradlew test",
      "deployEnv": "staging"
    },
    {
      "name": "payment-service",
      "buildTool": "npm",
      "testCommand": "npm test",
      "deployEnv": "production"
    }
  ]
}
```

**Jenkinsfile**:
```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Load Config') {
        def config = readJSON file: 'pipeline-config.json'
        
        config.services.each { service ->
            stage("Build ${service.name}") {
                echo "Building ${service.name} with ${service.buildTool}"
                
                switch(service.buildTool) {
                    case 'maven':
                        sh 'mvn clean package'
                        break
                    case 'gradle':
                        sh './gradlew build'
                        break
                    case 'npm':
                        sh 'npm install && npm run build'
                        break
                }
            }
            
            stage("Test ${service.name}") {
                sh service.testCommand
            }
            
            stage("Deploy ${service.name}") {
                if (service.deployEnv) {
                    sh "./deploy.sh ${service.name} ${service.deployEnv}"
                }
            }
        }
    }
}
```

### YAML 配置

**配置文件 (pipeline-config.yaml)**:
```yaml
environments:
  - name: dev
    servers:
      - dev-server-1
      - dev-server-2
    replicas: 1
    approve: false
    
  - name: staging
    servers:
      - staging-server-1
      - staging-server-2
    replicas: 2
    approve: true
    
  - name: production
    servers:
      - prod-server-1
      - prod-server-2
      - prod-server-3
    replicas: 3
    approve: true
    healthCheck: true
```

**Jenkinsfile**:
```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh 'docker build -t myapp:${BUILD_NUMBER} .'
    }
    
    stage('Deploy') {
        def config = readYaml file: 'pipeline-config.yaml'
        
        config.environments.each { env ->
            stage("Deploy to ${env.name}") {
                if (env.approve) {
                    input message: "Deploy to ${env.name}?"
                }
                
                echo "Deploying to ${env.name} with ${env.replicas} replicas"
                
                env.servers.each { server ->
                    sh """
                        ssh ${server} 'docker pull myapp:${BUILD_NUMBER}'
                        ssh ${server} 'docker run -d myapp:${BUILD_NUMBER}'
                    """
                }
                
                if (env.healthCheck) {
                    retry(3) {
                        env.servers.each { server ->
                            sh "curl -f http://${server}/health"
                        }
                    }
                }
            }
        }
    }
}
```

## 动态并行任务

### 从列表生成并行任务

```groovy
node {
    def microservices = [
        'user-service',
        'order-service',
        'payment-service',
        'notification-service'
    ]
    
    stage('Build All Services') {
        def tasks = [:]
        
        microservices.each { service ->
            def currentService = service  // 闭包变量
            
            tasks["Build ${currentService}"] = {
                dir(currentService) {
                    checkout scm
                    sh 'mvn clean package'
                    archiveArtifacts 'target/*.jar'
                }
            }
        }
        
        parallel tasks
    }
}
```

### 矩阵构建（多维度）

```groovy
node {
    def config = [
        javaVersions: ['8', '11', '17'],
        osTypes: ['linux', 'windows'],
        profiles: ['dev', 'prod']
    ]
    
    stage('Matrix Build') {
        def tasks = [:]
        
        config.javaVersions.each { java ->
            config.osTypes.each { os ->
                config.profiles.each { profile ->
                    def taskName = "Java${java}-${os}-${profile}"
                    
                    tasks[taskName] = {
                        node(os) {
                            checkout scm
                            sh """
                                export JAVA_HOME=/usr/lib/jvm/java-${java}
                                mvn clean test -P${profile}
                            """
                            junit 'target/surefire-reports/*.xml'
                        }
                    }
                }
            }
        }
        
        parallel tasks
    }
}
```

## 条件逻辑

### 基于分支的动态逻辑

```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    def branch = env.BRANCH_NAME
    def isDevelop = branch == 'develop'
    def isMaster = branch == 'master'
    def isRelease = branch.startsWith('release/')
    
    stage('Build') {
        sh 'mvn clean package'
    }
    
    if (isDevelop || isRelease) {
        stage('Deploy to Staging') {
            sh './deploy.sh staging'
        }
        
        stage('Integration Tests') {
            sh 'mvn verify -P integration-tests'
        }
    }
    
    if (isMaster) {
        stage('Deploy to Production') {
            input message: 'Deploy to production?'
            sh './deploy.sh production'
        }
        
        stage('Smoke Tests') {
            sh './smoke-tests.sh production'
        }
    }
}
```

### 基于环境变量

```groovy
node {
    def deployEnv = env.DEPLOY_ENV ?: 'dev'
    def skipTests = env.SKIP_TESTS == 'true'
    def runPerformanceTests = env.PERFORMANCE_TESTS == 'true'
    
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh 'mvn clean package'
    }
    
    if (!skipTests) {
        stage('Unit Tests') {
            sh 'mvn test'
        }
        
        stage('Integration Tests') {
            sh 'mvn verify -P integration-tests'
        }
    }
    
    stage("Deploy to ${deployEnv}") {
        sh "./deploy.sh ${deployEnv}"
    }
    
    if (runPerformanceTests) {
        stage('Performance Tests') {
            sh 'jmeter -n -t test-plan.jmx'
        }
    }
}
```

### 基于文件变化

```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    // 检测哪些服务有变化
    def changedServices = sh(
        returnStdout: true,
        script: '''
            git diff --name-only HEAD~1 HEAD | \
            grep -oP '^services/\\K[^/]+' | \
            sort -u
        '''
    ).trim().split('\n')
    
    echo "Changed services: ${changedServices}"
    
    changedServices.each { service ->
        stage("Build ${service}") {
            dir("services/${service}") {
                sh 'mvn clean package'
            }
        }
        
        stage("Test ${service}") {
            dir("services/${service}") {
                sh 'mvn test'
            }
        }
        
        stage("Deploy ${service}") {
            sh "./deploy.sh ${service}"
        }
    }
}
```

## 模板 Pipeline

### 通用模板

**vars/standardPipeline.groovy** (共享库):
```groovy
def call(Map config) {
    node {
        try {
            stage('Checkout') {
                checkout scm
            }
            
            if (config.preBuild) {
                stage('Pre-Build') {
                    config.preBuild()
                }
            }
            
            stage('Build') {
                switch(config.buildTool) {
                    case 'maven':
                        sh 'mvn clean package'
                        break
                    case 'gradle':
                        sh './gradlew build'
                        break
                    case 'npm':
                        sh 'npm install && npm run build'
                        break
                    default:
                        error "Unknown build tool: ${config.buildTool}"
                }
            }
            
            if (config.runTests) {
                stage('Tests') {
                    sh config.testCommand
                    
                    if (config.junitReports) {
                        junit config.junitReports
                    }
                }
            }
            
            if (config.deployEnv) {
                stage("Deploy to ${config.deployEnv}") {
                    if (config.approveDeployment) {
                        input message: "Deploy to ${config.deployEnv}?"
                    }
                    
                    sh "./deploy.sh ${config.deployEnv}"
                }
            }
            
            if (config.postDeploy) {
                stage('Post-Deploy') {
                    config.postDeploy()
                }
            }
            
            currentBuild.result = 'SUCCESS'
            
        } catch (Exception e) {
            currentBuild.result = 'FAILURE'
            throw e
        } finally {
            if (config.notifications) {
                sendNotification(currentBuild.result)
            }
        }
    }
}
```

**使用模板**:
```groovy
@Library('my-shared-library') _

standardPipeline(
    buildTool: 'maven',
    runTests: true,
    testCommand: 'mvn test',
    junitReports: 'target/surefire-reports/*.xml',
    deployEnv: 'production',
    approveDeployment: true,
    notifications: true,
    preBuild: {
        echo 'Running pre-build steps'
        sh 'npm install'
    },
    postDeploy: {
        echo 'Running post-deploy steps'
        sh './smoke-tests.sh'
    }
)
```

## 实战示例

### 示例 1：多项目单体仓库 (Monorepo)

**配置文件 (monorepo-config.json)**:
```json
{
  "projects": [
    {
      "path": "frontend",
      "buildTool": "npm",
      "buildCommand": "npm run build",
      "testCommand": "npm test",
      "dockerImage": "myapp/frontend"
    },
    {
      "path": "backend",
      "buildTool": "maven",
      "buildCommand": "mvn package",
      "testCommand": "mvn test",
      "dockerImage": "myapp/backend"
    },
    {
      "path": "worker",
      "buildTool": "python",
      "buildCommand": "python setup.py build",
      "testCommand": "pytest",
      "dockerImage": "myapp/worker"
    }
  ]
}
```

**Jenkinsfile**:
```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    def config = readJSON file: 'monorepo-config.json'
    
    // 检测变化
    def changedPaths = sh(
        returnStdout: true,
        script: 'git diff --name-only HEAD~1 HEAD'
    ).trim().split('\n')
    
    def changedProjects = config.projects.findAll { project ->
        changedPaths.any { it.startsWith(project.path) }
    }
    
    if (!changedProjects) {
        echo "No projects changed, skipping build"
        return
    }
    
    echo "Building changed projects: ${changedProjects.collect { it.path }}"
    
    // 并行构建
    def tasks = [:]
    
    changedProjects.each { project ->
        def currentProject = project
        
        tasks["Build ${currentProject.path}"] = {
            dir(currentProject.path) {
                stage("Build ${currentProject.path}") {
                    sh currentProject.buildCommand
                }
                
                stage("Test ${currentProject.path}") {
                    sh currentProject.testCommand
                }
                
                stage("Docker ${currentProject.path}") {
                    def version = "${env.BUILD_NUMBER}"
                    sh """
                        docker build -t ${currentProject.dockerImage}:${version} .
                        docker push ${currentProject.dockerImage}:${version}
                    """
                }
            }
        }
    }
    
    parallel tasks
}
```

### 示例 2：多环境部署

**配置文件 (environments.yaml)**:
```yaml
environments:
  dev:
    namespace: dev
    replicas: 1
    resources:
      cpu: "100m"
      memory: "256Mi"
    approve: false
    
  staging:
    namespace: staging
    replicas: 2
    resources:
      cpu: "200m"
      memory: "512Mi"
    approve: true
    canary:
      enabled: true
      percentage: 20
    
  production:
    namespace: prod
    replicas: 5
    resources:
      cpu: "500m"
      memory: "1Gi"
    approve: true
    canary:
      enabled: true
      percentage: 10
    blueGreen: true
```

**Jenkinsfile**:
```groovy
node {
    def version = "v${env.BUILD_NUMBER}"
    
    stage('Build') {
        checkout scm
        sh "docker build -t myapp:${version} ."
        sh "docker push myapp:${version}"
    }
    
    def config = readYaml file: 'environments.yaml'
    def targetEnv = params.ENVIRONMENT ?: 'dev'
    def envConfig = config.environments[targetEnv]
    
    if (!envConfig) {
        error "Unknown environment: ${targetEnv}"
    }
    
    stage("Deploy to ${targetEnv}") {
        if (envConfig.approve) {
            input message: "Deploy to ${targetEnv}?"
        }
        
        if (envConfig.canary?.enabled) {
            stage('Canary Deployment') {
                def canaryReplicas = Math.ceil(
                    envConfig.replicas * envConfig.canary.percentage / 100
                )
                
                echo "Deploying ${canaryReplicas} canary replicas"
                
                sh """
                    kubectl set image deployment/myapp-canary \\
                        myapp=myapp:${version} \\
                        -n ${envConfig.namespace}
                    
                    kubectl scale deployment/myapp-canary \\
                        --replicas=${canaryReplicas} \\
                        -n ${envConfig.namespace}
                """
                
                input message: "Promote canary to full deployment?"
            }
        }
        
        if (envConfig.blueGreen) {
            stage('Blue-Green Deployment') {
                def currentColor = sh(
                    returnStdout: true,
                    script: "kubectl get svc myapp -n ${envConfig.namespace} -o jsonpath='{.spec.selector.version}'"
                ).trim()
                
                def newColor = currentColor == 'blue' ? 'green' : 'blue'
                
                echo "Current: ${currentColor}, Deploying: ${newColor}"
                
                sh """
                    kubectl set image deployment/myapp-${newColor} \\
                        myapp=myapp:${version} \\
                        -n ${envConfig.namespace}
                    
                    kubectl scale deployment/myapp-${newColor} \\
                        --replicas=${envConfig.replicas} \\
                        -n ${envConfig.namespace}
                    
                    kubectl rollout status deployment/myapp-${newColor} \\
                        -n ${envConfig.namespace}
                """
                
                input message: "Switch traffic to ${newColor}?"
                
                sh """
                    kubectl patch svc myapp \\
                        -n ${envConfig.namespace} \\
                        -p '{"spec":{"selector":{"version":"${newColor}"}}}'
                    
                    kubectl scale deployment/myapp-${currentColor} \\
                        --replicas=0 \\
                        -n ${envConfig.namespace}
                """
            }
        } else {
            stage('Rolling Update') {
                sh """
                    kubectl set image deployment/myapp \\
                        myapp=myapp:${version} \\
                        -n ${envConfig.namespace}
                    
                    kubectl set resources deployment/myapp \\
                        --requests=cpu=${envConfig.resources.cpu},memory=${envConfig.resources.memory} \\
                        -n ${envConfig.namespace}
                    
                    kubectl scale deployment/myapp \\
                        --replicas=${envConfig.replicas} \\
                        -n ${envConfig.namespace}
                    
                    kubectl rollout status deployment/myapp \\
                        -n ${envConfig.namespace}
                """
            }
        }
    }
}
```

### 示例 3：测试矩阵

**配置文件 (test-matrix.json)**:
```json
{
  "matrix": {
    "python": ["3.8", "3.9", "3.10", "3.11"],
    "django": ["3.2", "4.0", "4.1"],
    "database": ["postgresql", "mysql"]
  },
  "exclude": [
    {"python": "3.8", "django": "4.1"},
    {"python": "3.11", "django": "3.2"}
  ]
}
```

**Jenkinsfile**:
```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    def config = readJSON file: 'test-matrix.json'
    def tasks = [:]
    
    config.matrix.python.each { pythonVer ->
        config.matrix.django.each { djangoVer ->
            config.matrix.database.each { db ->
                // 检查是否在排除列表中
                def excluded = config.exclude.any { exc ->
                    (exc.python == null || exc.python == pythonVer) &&
                    (exc.django == null || exc.django == djangoVer) &&
                    (exc.database == null || exc.database == db)
                }
                
                if (excluded) {
                    echo "Skipping Python ${pythonVer} + Django ${djangoVer} + ${db}"
                    return
                }
                
                def taskName = "Py${pythonVer}-Django${djangoVer}-${db}"
                
                tasks[taskName] = {
                    node {
                        unstash 'source'
                        
                        sh """
                            docker run --rm \\
                                -e PYTHON_VERSION=${pythonVer} \\
                                -e DJANGO_VERSION=${djangoVer} \\
                                -e DATABASE=${db} \\
                                -v \$(pwd):/app \\
                                python:${pythonVer} \\
                                bash -c "
                                    pip install django==${djangoVer}
                                    cd /app
                                    python manage.py test --database=${db}
                                "
                        """
                    }
                }
            }
        }
    }
    
    stage('Matrix Tests') {
        parallel tasks
    }
}
```

### 示例 4：动态流水线阶段

**配置文件 (pipeline-stages.yaml)**:
```yaml
stages:
  - name: checkout
    type: scm
    enabled: true
    
  - name: lint
    type: shell
    enabled: true
    commands:
      - npm run lint
      - flake8 .
    
  - name: unit-tests
    type: shell
    enabled: true
    parallel: true
    tasks:
      - name: frontend
        command: npm test
        reports: coverage/frontend
      - name: backend
        command: pytest
        reports: coverage/backend
    
  - name: build
    type: shell
    enabled: true
    commands:
      - npm run build
      - mvn package
    
  - name: security-scan
    type: shell
    enabled: ${SECURITY_SCAN_ENABLED}
    commands:
      - trivy image myapp:${BUILD_NUMBER}
    
  - name: integration-tests
    type: shell
    enabled: ${RUN_INTEGRATION_TESTS}
    commands:
      - docker-compose up -d
      - npm run test:integration
      - docker-compose down
    
  - name: deploy
    type: deploy
    enabled: true
    environments:
      - staging
      - production
```

**Jenkinsfile**:
```groovy
node {
    def config = readYaml file: 'pipeline-stages.yaml'
    
    config.stages.each { stageConfig ->
        // 评估 enabled 条件
        def enabled = stageConfig.enabled
        if (enabled instanceof String) {
            enabled = env[enabled.replaceAll('[\\$\\{\\}]', '')] == 'true'
        }
        
        if (!enabled) {
            echo "Skipping stage: ${stageConfig.name}"
            return
        }
        
        stage(stageConfig.name) {
            switch(stageConfig.type) {
                case 'scm':
                    checkout scm
                    stash name: 'source', includes: '**'
                    break
                    
                case 'shell':
                    if (stageConfig.parallel && stageConfig.tasks) {
                        def tasks = [:]
                        
                        stageConfig.tasks.each { task ->
                            tasks[task.name] = {
                                sh task.command
                                
                                if (task.reports) {
                                    publishHTML([
                                        reportDir: task.reports,
                                        reportFiles: 'index.html',
                                        reportName: "${task.name} Report"
                                    ])
                                }
                            }
                        }
                        
                        parallel tasks
                    } else {
                        stageConfig.commands.each { cmd ->
                            sh cmd
                        }
                    }
                    break
                    
                case 'deploy':
                    stageConfig.environments.each { env ->
                        stage("Deploy to ${env}") {
                            sh "./deploy.sh ${env}"
                        }
                    }
                    break
            }
        }
    }
}
```

## 最佳实践

### 1. 配置验证

```groovy
def validateConfig(Map config) {
    def required = ['buildTool', 'testCommand']
    
    required.each { field ->
        if (!config[field]) {
            error "Missing required field: ${field}"
        }
    }
    
    def validBuildTools = ['maven', 'gradle', 'npm']
    if (!(config.buildTool in validBuildTools)) {
        error "Invalid buildTool: ${config.buildTool}. Must be one of: ${validBuildTools}"
    }
}

node {
    def config = readJSON file: 'config.json'
    validateConfig(config)
    
    // 继续执行...
}
```

### 2. 默认值

```groovy
def loadConfigWithDefaults(String configFile) {
    def defaults = [
        buildTool: 'maven',
        runTests: true,
        testCommand: 'mvn test',
        skipTests: false,
        deployEnv: null
    ]
    
    if (fileExists(configFile)) {
        def config = readJSON file: configFile
        return defaults + config  // 合并配置
    }
    
    return defaults
}

node {
    def config = loadConfigWithDefaults('config.json')
    echo "Using config: ${config}"
}
```

### 3. 环境特定配置

```groovy
def loadEnvironmentConfig(String env) {
    def commonConfig = readYaml file: 'config/common.yaml'
    def envConfig = readYaml file: "config/${env}.yaml"
    
    // 深度合并
    return mergeConfig(commonConfig, envConfig)
}

def mergeConfig(Map base, Map override) {
    def result = base.clone()
    
    override.each { key, value ->
        if (value instanceof Map && result[key] instanceof Map) {
            result[key] = mergeConfig(result[key], value)
        } else {
            result[key] = value
        }
    }
    
    return result
}

node {
    def env = params.ENVIRONMENT ?: 'dev'
    def config = loadEnvironmentConfig(env)
    
    echo "Config for ${env}: ${config}"
}
```

## 小结

动态 Pipeline 的关键点：

1. **配置驱动**: 使用 JSON/YAML 定义流程
2. **动态生成**: 根据配置生成 stages 和 tasks
3. **条件逻辑**: 基于分支、环境、变化动态执行
4. **模板化**: 创建可重用的 Pipeline 模板
5. **验证**: 验证配置完整性和正确性

**实战建议**：
- 从简单配置开始，逐步增加复杂度
- 使用版本控制管理配置文件
- 提供配置文档和示例
- 添加配置验证和默认值
- 考虑向后兼容性

**下一步**：[Docker 集成 →](./04-docker-integration.md)
