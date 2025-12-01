# Groovy 开发环境搭建完整指南

> 为 Jenkins Pipeline 开发打造专业的 Groovy 开发环境

## 目录
- [环境概述](#环境概述)
- [Java 环境配置](#java-环境配置)
- [Groovy 安装与配置](#groovy-安装与配置)
- [IDE 和编辑器配置](#ide-和编辑器配置)
- [Jenkins 开发环境](#jenkins-开发环境)
- [开发工具和插件](#开发工具和插件)
- [项目结构和最佳实践](#项目结构和最佳实践)
- [调试和测试环境](#调试和测试环境)

## 环境概述

### 为什么需要专门的 Groovy 开发环境？

```mermaid
graph TB
    A[Jenkins Pipeline 开发] --> B[Groovy 语言支持]
    A --> C[Jenkins API 集成]
    A --> D[调试和测试]
    
    B --> E[语法高亮]
    B --> F[代码补全]
    B --> G[错误检查]
    
    C --> H[Jenkins 共享库]
    C --> I[Pipeline 语法]
    C --> J[插件 API]
    
    D --> K[本地测试]
    D --> L[Pipeline 调试]
    D --> M[单元测试]
```

### 开发环境组件

| 组件 | 作用 | 推荐版本 |
|------|------|----------|
| **Java JDK** | Groovy 运行时基础 | OpenJDK 21 |
| **Groovy** | 语言环境 | 4.0+ |
| **IDE** | 开发工具 | IntelliJ IDEA / VS Code |
| **Jenkins** | 测试环境 | LTS 版本 |
| **Docker** | 容器化环境 | 最新稳定版 |

## Java 环境配置

### 1. 检查现有 Java 环境

```bash
# 检查 Java 版本
java --version
javac --version

# 查看 JAVA_HOME
echo $JAVA_HOME

# 查看所有 Java 版本 (macOS)
/usr/libexec/java_home -V
```

### 2. 安装 OpenJDK（推荐）

#### macOS 安装
```bash
# 使用 Homebrew 安装
brew install openjdk@21

# 设置默认版本
sudo ln -sfn /opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk \
    /Library/Java/JavaVirtualMachines/openjdk-21.jdk

# 设置环境变量
echo 'export JAVA_HOME="/opt/homebrew/opt/openjdk@21"' >> ~/.zshrc
echo 'export PATH="$JAVA_HOME/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

#### Ubuntu/Debian 安装
```bash
# 更新包列表
sudo apt update

# 安装 OpenJDK
sudo apt install openjdk-21-jdk openjdk-21-jre

# 配置默认版本
sudo update-alternatives --config java
sudo update-alternatives --config javac

# 设置 JAVA_HOME
echo 'export JAVA_HOME="/usr/lib/jvm/java-21-openjdk-amd64"' >> ~/.bashrc
source ~/.bashrc
```

#### CentOS/RHEL 安装
```bash
# 安装 OpenJDK
sudo dnf install java-21-openjdk java-21-openjdk-devel

# 设置 JAVA_HOME
echo 'export JAVA_HOME="/usr/lib/jvm/java-21-openjdk"' >> ~/.bashrc
source ~/.bashrc
```

### 3. 验证 Java 安装

```bash
# 验证安装
java --version
javac --version
echo $JAVA_HOME

# 编译运行测试
cat > HelloJava.java << 'EOF'
public class HelloJava {
    public static void main(String[] args) {
        System.out.println("Java environment is ready!");
    }
}
EOF

javac HelloJava.java
java HelloJava
```

## Groovy 安装与配置

### 1. 使用 SDKMAN 安装（推荐）

```bash
# 安装 SDKMAN
curl -s "https://get.sdkman.io" | bash
source "$HOME/.sdkman/bin/sdkman-init.sh"

# 安装 Groovy
sdk list groovy
sdk install groovy 4.0.15

# 验证安装
groovy --version
```

### 2. 使用包管理器安装

#### macOS (Homebrew)
```bash
brew install groovy
```

#### Ubuntu/Debian
```bash
# 添加 Groovy 仓库
sudo apt-key adv --keyserver keyserver.ubuntu.com --recv-keys F7E26CA0
echo "deb http://groovy.jfrog.io/artifactory/libs-release-local/org/apache/groovy apt-get main" | \
    sudo tee /etc/apt/sources.list.d/groovy.list

sudo apt update
sudo apt install groovy
```

### 3. 手动安装

```bash
# 下载 Groovy
GROOVY_VERSION="4.0.15"
wget "https://archive.apache.org/dist/groovy/${GROOVY_VERSION}/distribution/apache-groovy-binary-${GROOVY_VERSION}.zip"

# 解压安装
sudo unzip "apache-groovy-binary-${GROOVY_VERSION}.zip" -d /opt/
sudo ln -s "/opt/groovy-${GROOVY_VERSION}" /opt/groovy

# 设置环境变量
echo 'export GROOVY_HOME="/opt/groovy"' >> ~/.bashrc
echo 'export PATH="$GROOVY_HOME/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### 4. 验证 Groovy 安装

```bash
# 检查版本
groovy --version

# 运行简单脚本
echo 'println "Hello, Groovy!"' | groovy

# 创建测试脚本
cat > hello.groovy << 'EOF'
@Grab('org.apache.commons:commons-lang3:3.12.0')
import org.apache.commons.lang3.StringUtils

def message = "Hello, Groovy Development Environment!"
println StringUtils.center(message, 60, "=")

// 显示系统信息
println "Groovy Version: ${GroovySystem.version}"
println "Java Version: ${System.getProperty('java.version')}"
println "Operating System: ${System.getProperty('os.name')}"
EOF

groovy hello.groovy
```

## IDE 和编辑器配置

### 1. IntelliJ IDEA（推荐）

#### 安装和配置
```bash
# macOS 安装
brew install --cask intellij-idea-ce

# 或下载 Community Edition
# https://www.jetbrains.com/idea/download/
```

#### 插件安装
1. 打开 IntelliJ IDEA
2. `File` → `Settings` → `Plugins`
3. 搜索并安装以下插件：
   - **Groovy** (内置)
   - **Jenkins Control Plugin**
   - **Pipeline Syntax**
   - **Rainbow Brackets**
   - **GitToolBox**

#### 项目配置
```groovy
// 创建新的 Groovy 项目
// File → New → Project → Groovy → Groovy

// build.gradle 配置示例
plugins {
    id 'groovy'
    id 'application'
}

repositories {
    mavenCentral()
}

dependencies {
    implementation 'org.apache.groovy:groovy-all:4.0.15'
    implementation 'org.jenkins-ci.main:jenkins-core:2.426.1'
    
    testImplementation 'org.spockframework:spock-core:2.3-groovy-4.0'
    testImplementation 'junit:junit:4.13.2'
}

application {
    mainClass = 'Main'
}
```

### 2. Visual Studio Code

#### 安装扩展
```bash
# 安装必要扩展
code --install-extension redhat.java
code --install-extension vscjava.vscode-java-pack
code --install-extension ms-vscode.vscode-groovy
code --install-extension jenkins-x.vscode-jx-tools
```

#### VS Code 配置文件
```json
// .vscode/settings.json
{
    "java.home": "/opt/homebrew/opt/openjdk@11",
    "java.configuration.runtimes": [
        {
            "name": "JavaSE-11",
            "path": "/opt/homebrew/opt/openjdk@11"
        }
    ],
    "groovy.classpath": [
        "/opt/groovy/lib/*.jar"
    ],
    "files.associations": {
        "Jenkinsfile": "groovy",
        "*.jenkinsfile": "groovy",
        "*.pipeline": "groovy"
    }
}
```

```json
// .vscode/launch.json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Debug Groovy",
            "type": "java",
            "request": "launch",
            "mainClass": "Main",
            "projectName": "groovy-jenkins-project"
        }
    ]
}
```

### 3. Vim/Neovim 配置

```vim
" ~/.vimrc 或 ~/.config/nvim/init.vim
Plug 'vim-syntastic/syntastic'
Plug 'martinda/Jenkinsfile-vim-syntax'

" Groovy 语法高亮
au BufNewFile,BufRead *.groovy setf groovy
au BufNewFile,BufRead Jenkinsfile setf groovy
au BufNewFile,BufRead *.jenkinsfile setf groovy

" Syntastic 配置
let g:syntastic_groovy_checkers = ['groovy']
```

## Jenkins 开发环境

### 1. 本地 Jenkins 安装

#### Docker 方式（推荐）
```bash
# 创建 Jenkins 目录
mkdir -p ~/jenkins_home
chmod 777 ~/jenkins_home

# 启动 Jenkins 容器
docker run -d \
  --name jenkins-dev \
  -p 8080:8080 \
  -p 50000:50000 \
  -v ~/jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  jenkins/jenkins:lts

# 查看初始管理员密码
docker exec jenkins-dev cat /var/jenkins_home/secrets/initialAdminPassword
```

#### 传统安装方式
```bash
# macOS
brew install jenkins-lts
brew services start jenkins-lts

# Ubuntu/Debian
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee \
    /usr/share/keyrings/jenkins-keyring.asc > /dev/null
echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
    https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
    /etc/apt/sources.list.d/jenkins.list > /dev/null

sudo apt-get update
sudo apt-get install jenkins
```

### 2. Jenkins 配置

#### 必装插件列表
```bash
# 在 Jenkins 管理界面安装以下插件
# Manage Jenkins → Manage Plugins → Available

# 核心插件
- Pipeline
- Pipeline: Stage View
- Blue Ocean
- Git
- GitHub

# 开发工具插件
- Pipeline Utility Steps
- HTTP Request
- Build Timeout
- Timestamper
- Workspace Cleanup

# 高级功能插件
- Shared Libraries
- Pipeline: Groovy
- Script Security
- Job DSL
```

### 3. Jenkins 共享库设置

```bash
# 创建共享库目录结构
mkdir -p jenkins-shared-library/{src,vars,resources}

# vars/example.groovy - 全局变量
cat > jenkins-shared-library/vars/deployApp.groovy << 'EOF'
def call(Map config) {
    pipeline {
        agent any
        stages {
            stage('Deploy') {
                steps {
                    echo "Deploying ${config.appName} to ${config.environment}"
                    // 部署逻辑
                }
            }
        }
    }
}
EOF

# src/com/company/Utils.groovy - 工具类
mkdir -p jenkins-shared-library/src/com/company
cat > jenkins-shared-library/src/com/company/Utils.groovy << 'EOF'
package com.company

class Utils {
    static String formatMessage(String message) {
        return "[${new Date()}] ${message}"
    }
    
    static boolean isValidEmail(String email) {
        return email.matches(/^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/)
    }
}
EOF
```

## 开发工具和插件

### 1. Gradle 构建工具

```bash
# 安装 Gradle
sdk install gradle 7.6

# 或使用 Homebrew
brew install gradle
```

```groovy
// build.gradle
plugins {
    id 'groovy'
    id 'java-library'
    id 'application'
}

repositories {
    mavenCentral()
    // Jenkins 仓库
    maven {
        url 'https://repo.jenkins-ci.org/public/'
    }
}

dependencies {
    // Groovy 核心
    implementation 'org.apache.groovy:groovy-all:4.0.15'
    
    // Jenkins 相关
    compileOnly 'org.jenkins-ci.main:jenkins-core:2.426.1'
    compileOnly 'org.jenkins-ci.plugins:script-security:1.81'
    compileOnly 'org.jenkins-ci.plugins.workflow:workflow-cps:2.95'
    
    // 测试框架
    testImplementation 'org.spockframework:spock-core:2.3-groovy-4.0'
    testImplementation 'junit:junit:4.13.2'
    testImplementation 'org.mockito:mockito-core:4.11.0'
    
    // 工具库
    implementation 'org.apache.commons:commons-lang3:3.12.0'
    implementation 'com.fasterxml.jackson.core:jackson-databind:2.15.2'
}

// Groovy 编译配置
compileGroovy {
    groovyOptions.configurationScript = file('gradle/groovyCompilerConfig.groovy')
}

application {
    mainClass = 'com.company.Main'
}

// 测试配置
test {
    useJUnitPlatform()
    testLogging {
        events "passed", "skipped", "failed"
    }
}
```

### 2. 代码质量工具

```groovy
// build.gradle 添加质量检查插件
plugins {
    id 'codenarc'
    id 'jacoco'
}

// CodeNarc 配置
codenarc {
    toolVersion = '3.2.0'
    configFile = file('gradle/codenarc.groovy')
}

codenarcMain {
    reports {
        html.enabled = true
        xml.enabled = true
    }
}

// JaCoCo 配置
jacoco {
    toolVersion = "0.8.8"
}

jacocoTestReport {
    reports {
        xml.enabled = true
        html.enabled = true
    }
}
```

```groovy
// gradle/codenarc.groovy
ruleset {
    description 'Jenkins Pipeline Groovy Rules'

    // 基础规则
    ruleset('rulesets/basic.xml')
    ruleset('rulesets/braces.xml')
    ruleset('rulesets/concurrency.xml')
    ruleset('rulesets/convention.xml')
    ruleset('rulesets/design.xml')
    ruleset('rulesets/dry.xml')
    ruleset('rulesets/enhanced.xml')
    ruleset('rulesets/exceptions.xml')
    ruleset('rulesets/formatting.xml')
    ruleset('rulesets/generic.xml')
    ruleset('rulesets/groovyism.xml')
    ruleset('rulesets/imports.xml')
    ruleset('rulesets/logging.xml')
    ruleset('rulesets/naming.xml')
    ruleset('rulesets/security.xml')
    ruleset('rulesets/serialization.xml')
    ruleset('rulesets/size.xml')
    ruleset('rulesets/unnecessary.xml')
    ruleset('rulesets/unused.xml')

    // 自定义规则
    rule('LineLength') {
        length = 120
    }
}
```

### 3. 调试工具

```groovy
// GroovyDebugger.groovy
@Grab('org.apache.groovy:groovy-console:4.0.15')

import groovy.transform.Field
import java.util.logging.*

@Field Logger logger = Logger.getLogger('GroovyDebugger')

class GroovyDebugger {
    static void debugPipeline(Closure pipelineCode) {
        def startTime = System.currentTimeMillis()
        
        try {
            logger.info("开始执行 Pipeline 调试")
            pipelineCode.call()
            logger.info("Pipeline 执行成功")
        } catch (Exception e) {
            logger.severe("Pipeline 执行失败: ${e.message}")
            e.printStackTrace()
        } finally {
            def duration = System.currentTimeMillis() - startTime
            logger.info("执行时间: ${duration}ms")
        }
    }
    
    static void inspectVariable(String name, Object value) {
        logger.info("变量检查 - ${name}: ${value} (类型: ${value?.class?.simpleName})")
    }
}

// 使用示例
GroovyDebugger.debugPipeline {
    def config = [
        appName: 'my-app',
        version: '1.0.0',
        environment: 'staging'
    ]
    
    GroovyDebugger.inspectVariable('config', config)
    
    // 模拟 Pipeline 步骤
    println "构建应用: ${config.appName}"
    println "部署版本: ${config.version}"
    println "目标环境: ${config.environment}"
}
```

## 项目结构和最佳实践

### 1. 标准项目结构

```
jenkins-groovy-project/
├── src/
│   ├── main/
│   │   ├── groovy/
│   │   │   └── com/
│   │   │       └── company/
│   │   │           ├── pipeline/
│   │   │           │   ├── PipelineBuilder.groovy
│   │   │           │   └── StageExecutor.groovy
│   │   │           ├── utils/
│   │   │           │   ├── GitUtils.groovy
│   │   │           │   └── DockerUtils.groovy
│   │   │           └── config/
│   │   │               └── ConfigLoader.groovy
│   │   └── resources/
│   │       ├── templates/
│   │       │   └── Jenkinsfile.template
│   │       └── config/
│   │           └── default.properties
│   └── test/
│       ├── groovy/
│       │   └── com/
│       │       └── company/
│       │           ├── pipeline/
│       │           │   └── PipelineBuilderSpec.groovy
│       │           └── utils/
│       │               └── GitUtilsSpec.groovy
│       └── resources/
│           └── test-data/
├── vars/
│   ├── buildApp.groovy
│   ├── deployApp.groovy
│   └── notifyTeam.groovy
├── jenkins/
│   ├── Jenkinsfile
│   ├── Jenkinsfile.build
│   └── Jenkinsfile.deploy
├── gradle/
│   ├── codenarc.groovy
│   └── groovyCompilerConfig.groovy
├── build.gradle
├── gradle.properties
├── settings.gradle
└── README.md
```

### 2. 配置管理

```groovy
// src/main/groovy/com/company/config/ConfigLoader.groovy
package com.company.config

import groovy.transform.CompileStatic

@CompileStatic
class ConfigLoader {
    
    private static final String DEFAULT_CONFIG = 'default.properties'
    
    static Properties loadConfig(String environment = 'default') {
        Properties props = new Properties()
        
        // 加载默认配置
        def defaultConfigStream = ConfigLoader.class.getClassLoader()
            .getResourceAsStream(DEFAULT_CONFIG)
        if (defaultConfigStream) {
            props.load(defaultConfigStream)
        }
        
        // 加载环境特定配置
        if (environment != 'default') {
            def envConfigStream = ConfigLoader.class.getClassLoader()
                .getResourceAsStream("${environment}.properties")
            if (envConfigStream) {
                Properties envProps = new Properties()
                envProps.load(envConfigStream)
                props.putAll(envProps)
            }
        }
        
        // 环境变量覆盖
        System.getenv().each { key, value ->
            if (key.startsWith('APP_')) {
                def propKey = key.toLowerCase().replace('_', '.')
                props.setProperty(propKey, value)
            }
        }
        
        return props
    }
    
    static String getProperty(String key, String defaultValue = null, String environment = 'default') {
        Properties config = loadConfig(environment)
        return config.getProperty(key, defaultValue)
    }
}
```

### 3. 工具类示例

```groovy
// src/main/groovy/com/company/utils/GitUtils.groovy
package com.company.utils

import groovy.transform.CompileStatic

@CompileStatic
class GitUtils {
    
    static String getCurrentBranch() {
        def process = 'git rev-parse --abbrev-ref HEAD'.execute()
        process.waitFor()
        return process.text.trim()
    }
    
    static String getLatestCommitHash(boolean shortHash = false) {
        def command = shortHash ? 'git rev-parse --short HEAD' : 'git rev-parse HEAD'
        def process = command.execute()
        process.waitFor()
        return process.text.trim()
    }
    
    static List<String> getChangedFiles(String baseBranch = 'origin/main') {
        def process = "git diff --name-only ${baseBranch}".execute()
        process.waitFor()
        return process.text.split('\n').findAll { it.trim() }
    }
    
    static String getCommitMessage(String commitHash = 'HEAD') {
        def process = "git log -1 --pretty=%B ${commitHash}".execute()
        process.waitFor()
        return process.text.trim()
    }
    
    static boolean isCleanWorkingDirectory() {
        def process = 'git status --porcelain'.execute()
        process.waitFor()
        return process.text.trim().isEmpty()
    }
    
    static Map<String, Object> getRepositoryInfo() {
        return [
            branch: getCurrentBranch(),
            commitHash: getLatestCommitHash(),
            shortHash: getLatestCommitHash(true),
            commitMessage: getCommitMessage(),
            isClean: isCleanWorkingDirectory(),
            changedFiles: getChangedFiles()
        ]
    }
}
```

## 调试和测试环境

### 1. Spock 测试框架

```groovy
// src/test/groovy/com/company/utils/GitUtilsSpec.groovy
package com.company.utils

import spock.lang.Specification
import spock.lang.Unroll

class GitUtilsSpec extends Specification {
    
    def "should get current branch"() {
        when:
        def branch = GitUtils.getCurrentBranch()
        
        then:
        branch != null
        branch.length() > 0
    }
    
    def "should get commit hash"() {
        when:
        def fullHash = GitUtils.getLatestCommitHash(false)
        def shortHash = GitUtils.getLatestCommitHash(true)
        
        then:
        fullHash.length() == 40
        shortHash.length() <= 7
        fullHash.startsWith(shortHash)
    }
    
    @Unroll
    def "should validate commit hash format: #hash"() {
        expect:
        hash ==~ /^[a-f0-9]{40}$/
        
        where:
        hash << [
            GitUtils.getLatestCommitHash(),
            // 可以添加更多测试用例
        ]
    }
    
    def "should get repository info"() {
        when:
        def info = GitUtils.getRepositoryInfo()
        
        then:
        info.branch != null
        info.commitHash != null
        info.shortHash != null
        info.commitMessage != null
        info.isClean != null
        info.changedFiles != null
    }
}
```

### 2. Pipeline 测试

```groovy
// src/test/groovy/com/company/pipeline/PipelineTestBase.groovy
package com.company.pipeline

import spock.lang.Specification

abstract class PipelineTestBase extends Specification {
    
    // 模拟 Jenkins Pipeline 环境
    def mockPipelineEnv = [
        env: [:],
        params: [:],
        currentBuild: [
            result: 'SUCCESS',
            currentResult: 'SUCCESS'
        ]
    ]
    
    def setupSpec() {
        // 设置测试环境
        System.setProperty('JENKINS_ENV', 'test')
    }
    
    def setup() {
        // 每个测试前的设置
        mockPipelineEnv.env.clear()
        mockPipelineEnv.params.clear()
    }
    
    def mockEnvVar(String key, String value) {
        mockPipelineEnv.env[key] = value
    }
    
    def mockParameter(String key, Object value) {
        mockPipelineEnv.params[key] = value
    }
}
```

### 3. 本地调试脚本

```groovy
// debug/LocalPipelineRunner.groovy
@Grab('org.yaml:snakeyaml:1.33')

import org.yaml.snakeyaml.Yaml
import groovy.transform.Field

@Field def yaml = new Yaml()

class LocalPipelineRunner {
    
    def env = [:]
    def params = [:]
    def currentBuild = [result: 'SUCCESS']
    def scm = [:]
    
    // 模拟 Jenkins 步骤
    def echo(String message) {
        println "[ECHO] ${new Date().format('HH:mm:ss')} ${message}"
    }
    
    def sh(String script) {
        println "[SH] 执行脚本: ${script}"
        def process = script.execute()
        process.waitFor()
        if (process.exitValue() != 0) {
            throw new RuntimeException("脚本执行失败: ${process.err.text}")
        }
        return process.text
    }
    
    def readFile(String fileName) {
        return new File(fileName).text
    }
    
    def writeFile(Map args) {
        new File(args.file).text = args.text
    }
    
    def stage(String name, Closure body) {
        println "\n[STAGE] ${name}"
        println "=" * 50
        def startTime = System.currentTimeMillis()
        
        try {
            body.delegate = this
            body.resolveStrategy = Closure.DELEGATE_FIRST
            body()
            def duration = System.currentTimeMillis() - startTime
            println "[STAGE] ${name} 完成 (${duration}ms)"
        } catch (Exception e) {
            println "[STAGE] ${name} 失败: ${e.message}"
            throw e
        }
    }
    
    def parallel(Map stages) {
        println "\n[PARALLEL] 并行执行阶段"
        stages.each { name, closure ->
            println "[PARALLEL] 启动阶段: ${name}"
            // 简化实现，实际可以使用 GPars 进行真正的并行
            stage(name, closure)
        }
    }
    
    // 加载并执行 Jenkinsfile
    def runJenkinsfile(String jenkinsfilePath) {
        def jenkinsfileContent = new File(jenkinsfilePath).text
        
        // 简单的 DSL 解析（生产环境需要更复杂的实现）
        def script = new GroovyShell(this.class.classLoader).parse(jenkinsfileContent)
        script.binding = new Binding([
            env: env,
            params: params,
            currentBuild: currentBuild,
            scm: scm,
            echo: this.&echo,
            sh: this.&sh,
            readFile: this.&readFile,
            writeFile: this.&writeFile,
            stage: this.&stage,
            parallel: this.&parallel
        ])
        
        script.run()
    }
}

// 使用示例
def runner = new LocalPipelineRunner()

// 设置环境变量
runner.env.BRANCH_NAME = 'main'
runner.env.BUILD_NUMBER = '123'

// 设置参数
runner.params.DEPLOY_ENV = 'staging'

try {
    // 运行 Jenkinsfile
    runner.runJenkinsfile('jenkins/Jenkinsfile')
    println "\n✅ Pipeline 执行成功"
} catch (Exception e) {
    println "\n❌ Pipeline 执行失败: ${e.message}"
    System.exit(1)
}
```

### 4. 环境验证脚本

```bash
#!/bin/bash
# scripts/verify-environment.sh

set -e

echo "🔍 验证 Groovy 开发环境..."

# 检查 Java
echo "📋 检查 Java 环境..."
if command -v java &> /dev/null; then
    echo "✅ Java: $(java --version | head -n 1)"
    echo "   JAVA_HOME: $JAVA_HOME"
else
    echo "❌ Java 未安装"
    exit 1
fi

# 检查 Groovy
echo "📋 检查 Groovy 环境..."
if command -v groovy &> /dev/null; then
    echo "✅ Groovy: $(groovy --version | head -n 1)"
else
    echo "❌ Groovy 未安装"
    exit 1
fi

# 检查 Gradle
echo "📋 检查 Gradle 环境..."
if command -v gradle &> /dev/null; then
    echo "✅ Gradle: $(gradle --version | grep Gradle | head -n 1)"
else
    echo "⚠️  Gradle 未安装（可选）"
fi

# 检查 Docker
echo "📋 检查 Docker 环境..."
if command -v docker &> /dev/null; then
    echo "✅ Docker: $(docker --version)"
else
    echo "⚠️  Docker 未安装（可选）"
fi

# 检查 Jenkins
echo "📋 检查 Jenkins 环境..."
if curl -s -f http://localhost:8080 > /dev/null; then
    echo "✅ Jenkins 运行中 (http://localhost:8080)"
else
    echo "⚠️  Jenkins 未运行或不可访问"
fi

# 运行简单的 Groovy 脚本测试
echo "📋 运行 Groovy 脚本测试..."
cat > /tmp/test.groovy << 'EOF'
@Grab('org.apache.commons:commons-lang3:3.12.0')
import org.apache.commons.lang3.StringUtils

println "Groovy 环境测试成功!"
println "Commons Lang3 可用: ${StringUtils.isNotEmpty('test')}"
EOF

if groovy /tmp/test.groovy; then
    echo "✅ Groovy 脚本测试通过"
else
    echo "❌ Groovy 脚本测试失败"
    exit 1
fi

rm /tmp/test.groovy

echo ""
echo "🎉 Groovy 开发环境验证完成!"
echo "💡 现在可以开始 Jenkins Pipeline 开发了"
```

这个完整的 Groovy 开发环境教程涵盖了从基础环境搭建到高级调试测试的所有方面，特别针对 Jenkins Pipeline 开发进行了优化。你可以根据实际需要选择合适的工具和配置。