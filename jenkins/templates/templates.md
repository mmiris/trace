# Jenkinsfile 模板库

> 可以直接复制使用的实用模板

## 模板列表

1. [基础 Pipeline 模板](#1-基础-pipeline-模板)
2. [Java Web 应用 CI/CD](#2-java-web-应用-cicd)
3. [Docker 构建和部署](#3-docker-构建和部署)
4. [多环境部署](#4-多环境部署)
5. [并行执行](#5-并行执行)
6. [参数化构建](#6-参数化构建)
7. [定时构建](#7-定时构建)
8. [Git 工作流](#8-git-工作流)

---

## 1. 基础 Pipeline 模板

适合入门和简单任务。

```groovy
// Jenkinsfile - Basic Template
node {
    // 定义变量
    def appName = "myapp"
    def version = "1.0.${BUILD_NUMBER}"
    
    try {
        // 阶段 1: 准备
        stage('Prepare') {
            echo "开始构建 ${appName} 版本 ${version}"
            echo "工作目录: ${WORKSPACE}"
            
            // 清理工作空间（可选）
            deleteDir()
        }
        
        // 阶段 2: 检出代码
        stage('Checkout') {
            echo "检出代码..."
            checkout scm
        }
        
        // 阶段 3: 构建
        stage('Build') {
            echo "构建中..."
            sh '''
                echo "执行构建命令..."
                # 这里添加你的构建命令
            '''
        }
        
        // 阶段 4: 测试
        stage('Test') {
            echo "运行测试..."
            sh '''
                echo "执行测试命令..."
                # 这里添加你的测试命令
            '''
        }
        
        // 阶段 5: 部署
        stage('Deploy') {
            echo "部署中..."
            sh '''
                echo "执行部署命令..."
                # 这里添加你的部署命令
            '''
        }
        
        // 成功通知
        echo "构建成功！✅"
        
    } catch (Exception e) {
        // 失败处理
        echo "构建失败！❌"
        echo "错误信息: ${e.getMessage()}"
        throw e
        
    } finally {
        // 清理工作（无论成功失败都执行）
        echo "清理工作..."
    }
}
```

---

## 2. Java Web 应用 CI/CD

使用 Maven 构建 Java Web 应用并部署到 Tomcat。

```groovy
// Jenkinsfile - Java Web Application
node {
    def appName = "mywebapp"
    def version = "1.0.${BUILD_NUMBER}"
    def mavenHome = tool 'maven-3.8'  // 需要在 Jenkins 中配置
    def tomcatPath = "/opt/tomcat"
    def deployHost = "app-server.example.com"
    
    stage('Checkout') {
        echo "检出代码..."
        checkout scm
    }
    
    stage('Build') {
        echo "Maven 编译..."
        sh """
            ${mavenHome}/bin/mvn clean compile \\
                -DskipTests \\
                -Dversion=${version}
        """
    }
    
    stage('Unit Test') {
        echo "运行单元测试..."
        sh "${mavenHome}/bin/mvn test"
        
        // 发布测试报告
        junit '**/target/surefire-reports/*.xml'
    }
    
    stage('Package') {
        echo "打包应用..."
        sh "${mavenHome}/bin/mvn package -DskipTests"
        
        // 检查产物
        sh """
            if [ ! -f target/${appName}.war ]; then
                echo "ERROR: WAR file not found!"
                exit 1
            fi
            ls -lh target/${appName}.war
        """
    }
    
    stage('Deploy to Test') {
        echo "部署到测试环境..."
        sh """
            #!/bin/bash
            set -e
            
            echo "停止 Tomcat..."
            ssh jenkins@${deployHost} "sudo systemctl stop tomcat"
            
            echo "备份旧版本..."
            ssh jenkins@${deployHost} "
                if [ -f ${tomcatPath}/webapps/${appName}.war ]; then
                    sudo mv ${tomcatPath}/webapps/${appName}.war \\
                         ${tomcatPath}/webapps/${appName}.war.bak.\$(date +%Y%m%d%H%M%S)
                fi
            "
            
            echo "上传新版本..."
            scp target/${appName}.war jenkins@${deployHost}:${tomcatPath}/webapps/
            
            echo "启动 Tomcat..."
            ssh jenkins@${deployHost} "sudo systemctl start tomcat"
            
            echo "等待应用启动..."
            sleep 30
            
            echo "健康检查..."
            curl -f http://${deployHost}:8080/${appName}/health || exit 1
            
            echo "部署成功！✅"
        """
    }
    
    stage('Smoke Test') {
        echo "冒烟测试..."
        sh """
            # 测试关键功能
            curl -f http://${deployHost}:8080/${appName}/api/status
            echo "冒烟测试通过！"
        """
    }
}
```

---

## 3. Docker 构建和部署

构建 Docker 镜像并推送到镜像仓库。

```groovy
// Jenkinsfile - Docker Build and Deploy
node {
    def appName = "myapp"
    def version = "${BUILD_NUMBER}"
    def gitCommit = ""
    def dockerRegistry = "registry.example.com"
    def imageName = "${dockerRegistry}/${appName}"
    
    stage('Checkout') {
        echo "检出代码..."
        checkout scm
        
        // 获取 Git commit ID
        gitCommit = sh(
            returnStdout: true,
            script: 'git rev-parse --short HEAD'
        ).trim()
        
        echo "Git Commit: ${gitCommit}"
    }
    
    stage('Build Application') {
        echo "构建应用..."
        sh '''
            # 根据你的应用类型添加构建命令
            npm install
            npm run build
        '''
    }
    
    stage('Build Docker Image') {
        echo "构建 Docker 镜像..."
        sh """
            docker build \\
                --build-arg VERSION=${version} \\
                --build-arg GIT_COMMIT=${gitCommit} \\
                -t ${imageName}:${version} \\
                -t ${imageName}:${gitCommit} \\
                -t ${imageName}:latest \\
                .
        """
        
        // 检查镜像
        sh "docker images | grep ${appName}"
    }
    
    stage('Test Docker Image') {
        echo "测试 Docker 镜像..."
        sh """
            # 启动容器测试
            docker run -d --name ${appName}-test ${imageName}:${version}
            
            # 等待启动
            sleep 10
            
            # 健康检查
            docker exec ${appName}-test curl -f http://localhost:8080/health || exit 1
            
            # 清理测试容器
            docker stop ${appName}-test
            docker rm ${appName}-test
        """
    }
    
    stage('Push to Registry') {
        echo "推送到镜像仓库..."
        
        // 使用凭证登录
        withCredentials([usernamePassword(
            credentialsId: 'docker-registry',
            usernameVariable: 'USERNAME',
            passwordVariable: 'PASSWORD'
        )]) {
            sh """
                echo \$PASSWORD | docker login ${dockerRegistry} -u \$USERNAME --password-stdin
                
                docker push ${imageName}:${version}
                docker push ${imageName}:${gitCommit}
                docker push ${imageName}:latest
                
                docker logout ${dockerRegistry}
            """
        }
    }
    
    stage('Deploy to Kubernetes') {
        echo "部署到 Kubernetes..."
        sh """
            # 更新部署
            kubectl set image deployment/${appName} \\
                ${appName}=${imageName}:${version} \\
                --record
            
            # 等待 rollout 完成
            kubectl rollout status deployment/${appName} --timeout=300s
            
            # 验证部署
            kubectl get pods -l app=${appName}
        """
    }
}
```

---

## 4. 多环境部署

支持部署到多个环境（dev, test, staging, production）。

```groovy
// Jenkinsfile - Multi-Environment Deployment
properties([
    parameters([
        choice(
            name: 'ENVIRONMENT',
            choices: ['dev', 'test', 'staging', 'production'],
            description: '选择部署环境'
        ),
        booleanParam(
            name: 'SKIP_TESTS',
            defaultValue: false,
            description: '跳过测试？'
        )
    ])
])

node {
    def appName = "myapp"
    def version = "1.0.${BUILD_NUMBER}"
    def environment = params.ENVIRONMENT
    
    // 环境配置
    def envConfig = [
        'dev': [
            host: 'dev-server.example.com',
            port: 8080,
            dbHost: 'dev-db.example.com'
        ],
        'test': [
            host: 'test-server.example.com',
            port: 8080,
            dbHost: 'test-db.example.com'
        ],
        'staging': [
            host: 'staging-server.example.com',
            port: 8080,
            dbHost: 'staging-db.example.com'
        ],
        'production': [
            host: 'prod-server.example.com',
            port: 8080,
            dbHost: 'prod-db.example.com'
        ]
    ]
    
    def config = envConfig[environment]
    
    stage('Checkout') {
        echo "检出代码..."
        checkout scm
    }
    
    stage('Build') {
        echo "构建 ${environment} 环境版本..."
        sh """
            echo "Building for ${environment}..."
            # 构建命令
        """
    }
    
    stage('Test') {
        if (!params.SKIP_TESTS) {
            echo "运行测试..."
            sh 'npm test'
        } else {
            echo "跳过测试（根据参数）"
        }
    }
    
    stage('Deploy to ' + environment.toUpperCase()) {
        echo "部署到 ${environment} 环境..."
        
        // Production 需要额外确认
        if (environment == 'production') {
            input message: "确认部署到生产环境？", ok: "部署"
        }
        
        sh """
            #!/bin/bash
            set -e
            
            echo "部署到: ${config.host}"
            echo "数据库: ${config.dbHost}"
            
            # 部署命令
            scp target/${appName}.jar jenkins@${config.host}:/opt/app/
            
            ssh jenkins@${config.host} "
                sudo systemctl restart ${appName}
                sleep 10
                curl -f http://localhost:${config.port}/health
            "
            
            echo "部署到 ${environment} 完成！✅"
        """
    }
    
    stage('Verify') {
        echo "验证部署..."
        sh """
            curl -f http://${config.host}:${config.port}/health
            curl -f http://${config.host}:${config.port}/api/version
        """
    }
}
```

---

## 5. 并行执行

并行运行多个任务以加快构建速度。

```groovy
// Jenkinsfile - Parallel Execution
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Parallel Build') {
        parallel (
            'Build Frontend': {
                echo "构建前端..."
                sh '''
                    cd frontend
                    npm install
                    npm run build
                '''
            },
            'Build Backend': {
                echo "构建后端..."
                sh '''
                    cd backend
                    mvn clean package
                '''
            },
            'Build Mobile': {
                echo "构建移动端..."
                sh '''
                    cd mobile
                    ./gradlew build
                '''
            }
        )
    }
    
    stage('Parallel Tests') {
        parallel (
            'Unit Tests': {
                echo "单元测试..."
                sh 'npm run test:unit'
            },
            'Integration Tests': {
                echo "集成测试..."
                sh 'npm run test:integration'
            },
            'E2E Tests': {
                echo "端到端测试..."
                sh 'npm run test:e2e'
            }
        )
    }
    
    stage('Deploy') {
        echo "所有构建和测试完成，开始部署..."
        sh './deploy.sh'
    }
}
```

---

## 6. 参数化构建

允许用户在构建时选择参数。

```groovy
// Jenkinsfile - Parameterized Build
properties([
    parameters([
        string(
            name: 'VERSION',
            defaultValue: '1.0.0',
            description: '版本号'
        ),
        choice(
            name: 'BUILD_TYPE',
            choices: ['release', 'debug'],
            description: '构建类型'
        ),
        booleanParam(
            name: 'RUN_TESTS',
            defaultValue: true,
            description: '是否运行测试'
        ),
        text(
            name: 'DEPLOY_NOTES',
            defaultValue: '',
            description: '部署说明'
        )
    ])
])

node {
    stage('Show Parameters') {
        echo "版本: ${params.VERSION}"
        echo "构建类型: ${params.BUILD_TYPE}"
        echo "运行测试: ${params.RUN_TESTS}"
        echo "部署说明: ${params.DEPLOY_NOTES}"
    }
    
    stage('Build') {
        echo "使用参数构建..."
        sh """
            ./build.sh \\
                --version ${params.VERSION} \\
                --type ${params.BUILD_TYPE}
        """
    }
    
    stage('Test') {
        if (params.RUN_TESTS) {
            echo "运行测试..."
            sh './run-tests.sh'
        } else {
            echo "跳过测试"
        }
    }
}
```

---

## 7. 定时构建

定时触发构建（类似 cron）。

```groovy
// Jenkinsfile - Scheduled Build
properties([
    pipelineTriggers([
        // 每天凌晨 2 点构建
        cron('0 2 * * *'),
        
        // 或者每周一早上 8 点
        // cron('0 8 * * 1'),
        
        // 或者每隔 4 小时
        // cron('0 */4 * * *')
    ])
])

node {
    stage('Nightly Build') {
        echo "执行每日构建..."
        echo "构建时间: ${new Date()}"
        
        checkout scm
        
        sh '''
            # 完整构建
            ./build.sh --full
            
            # 运行所有测试
            ./test.sh --all
            
            # 生成报告
            ./generate-report.sh
        '''
    }
}
```

---

## 8. Git 工作流

根据不同分支执行不同操作。

```groovy
// Jenkinsfile - Git Workflow
node {
    def gitBranch = env.BRANCH_NAME ?: 'unknown'
    def gitCommit = ""
    
    stage('Checkout') {
        checkout scm
        
        gitCommit = sh(
            returnStdout: true,
            script: 'git rev-parse --short HEAD'
        ).trim()
        
        echo "分支: ${gitBranch}"
        echo "提交: ${gitCommit}"
    }
    
    stage('Build') {
        echo "构建 ${gitBranch} 分支..."
        sh './build.sh'
    }
    
    stage('Test') {
        echo "测试..."
        sh './test.sh'
    }
    
    // 根据分支决定后续操作
    if (gitBranch == 'master' || gitBranch == 'main') {
        stage('Deploy to Production') {
            echo "主分支，部署到生产环境..."
            input message: "确认部署到生产环境？", ok: "部署"
            sh './deploy-prod.sh'
        }
    } else if (gitBranch == 'develop') {
        stage('Deploy to Development') {
            echo "开发分支，部署到开发环境..."
            sh './deploy-dev.sh'
        }
    } else if (gitBranch.startsWith('feature/')) {
        stage('Feature Branch') {
            echo "功能分支，只构建和测试，不部署"
        }
    } else if (gitBranch.startsWith('hotfix/')) {
        stage('Deploy Hotfix') {
            echo "热修复分支，快速部署..."
            sh './deploy-hotfix.sh'
        }
    }
}
```

---

## 使用方法

1. 选择合适的模板
2. 复制到你的 Jenkins Pipeline Job
3. 根据实际情况修改变量和命令
4. 测试运行

## 下一步

有了这些模板，你可以快速开始编写自己的 Pipeline！

- 根据实际需求组合使用这些模板
- 添加错误处理和通知
- 优化性能和可维护性

**查看更多**：[实战项目 →](../07-real-world-projects/README.md)
