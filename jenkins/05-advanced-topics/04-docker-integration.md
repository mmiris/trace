# Docker 集成

> 在 Jenkins Pipeline 中使用 Docker 构建、测试和部署

## 为什么在 Pipeline 中使用 Docker？

**好处**：
1. **隔离环境**: 每个构建在独立容器中运行
2. **一致性**: 开发、测试、生产环境一致
3. **并行构建**: 轻松并行运行不同版本测试
4. **清理简单**: 构建完自动清理，不留垃圾

## 基础 Docker 操作

### 构建镜像

```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build Docker Image') {
        sh 'docker build -t myapp:latest .'
        
        // 使用构建参数
        sh """
            docker build \\
                --build-arg VERSION=${env.BUILD_NUMBER} \\
                --build-arg BUILD_DATE=\$(date -u +"%Y-%m-%dT%H:%M:%SZ") \\
                -t myapp:${env.BUILD_NUMBER} \\
                .
        """
    }
}
```

### 推送镜像

```groovy
node {
    stage('Build and Push') {
        // 构建
        sh "docker build -t myregistry.com/myapp:${env.BUILD_NUMBER} ."
        
        // 登录
        withCredentials([
            usernamePassword(
                credentialsId: 'docker-registry',
                usernameVariable: 'DOCKER_USER',
                passwordVariable: 'DOCKER_PASS'
            )
        ]) {
            sh """
                echo \$DOCKER_PASS | docker login myregistry.com \\
                    -u \$DOCKER_USER --password-stdin
            """
        }
        
        // 推送
        sh "docker push myregistry.com/myapp:${env.BUILD_NUMBER}"
        sh "docker tag myregistry.com/myapp:${env.BUILD_NUMBER} myregistry.com/myapp:latest"
        sh "docker push myregistry.com/myapp:latest"
    }
}
```

### 运行容器

```groovy
node {
    stage('Run Tests in Container') {
        // 运行容器并执行测试
        sh """
            docker run --rm \\
                -v \$(pwd):/workspace \\
                -w /workspace \\
                maven:3.8-openjdk-11 \\
                mvn test
        """
    }
}
```

## Docker Pipeline 插件

### docker.image() - 使用镜像

```groovy
node {
    stage('Test with Maven') {
        docker.image('maven:3.8-openjdk-11').inside {
            sh 'mvn --version'
            sh 'mvn clean test'
        }
    }
}
```

### 挂载卷

```groovy
node {
    stage('Build') {
        docker.image('maven:3.8-openjdk-11').inside('-v /root/.m2:/root/.m2') {
            // Maven 本地仓库被挂载，加速构建
            sh 'mvn clean package'
        }
    }
}
```

### 多个容器

```groovy
node {
    stage('Test') {
        // 使用不同版本的 Java 测试
        docker.image('openjdk:8').inside {
            sh 'java -version'
            sh 'mvn test'
        }
        
        docker.image('openjdk:11').inside {
            sh 'java -version'
            sh 'mvn test'
        }
        
        docker.image('openjdk:17').inside {
            sh 'java -version'
            sh 'mvn test'
        }
    }
}
```

### docker.build() - 构建镜像

```groovy
node {
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        def customImage = docker.build("myapp:${env.BUILD_NUMBER}")
        
        // 使用自定义 Dockerfile
        def customImage2 = docker.build(
            "myapp:${env.BUILD_NUMBER}",
            "-f Dockerfile.production ."
        )
    }
}
```

### 推送到仓库

```groovy
node {
    stage('Build and Push') {
        def customImage = docker.build("myregistry.com/myapp:${env.BUILD_NUMBER}")
        
        docker.withRegistry('https://myregistry.com', 'docker-registry-creds') {
            customImage.push()
            customImage.push('latest')
        }
    }
}
```

## 实战示例

### 示例 1：完整的 Docker 构建流程

```groovy
node {
    def app
    def version = "1.0.${env.BUILD_NUMBER}"
    
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build Application') {
        // 在 Maven 容器中构建
        docker.image('maven:3.8-openjdk-11').inside('-v /root/.m2:/root/.m2') {
            sh 'mvn clean package -DskipTests'
        }
    }
    
    stage('Run Tests') {
        // 并行测试
        parallel(
            'Unit Tests': {
                docker.image('maven:3.8-openjdk-11').inside {
                    sh 'mvn test'
                    junit 'target/surefire-reports/*.xml'
                }
            },
            'Integration Tests': {
                docker.image('maven:3.8-openjdk-11').inside {
                    sh 'mvn verify -P integration-tests'
                    junit 'target/failsafe-reports/*.xml'
                }
            }
        )
    }
    
    stage('Build Docker Image') {
        app = docker.build("myapp:${version}")
    }
    
    stage('Test Docker Image') {
        app.inside {
            sh 'curl -f http://localhost:8080/health || exit 1'
        }
    }
    
    stage('Push to Registry') {
        docker.withRegistry('https://registry.hub.docker.com', 'dockerhub-creds') {
            app.push("${version}")
            app.push('latest')
        }
    }
    
    stage('Deploy') {
        sh """
            kubectl set image deployment/myapp \\
                myapp=myapp:${version} \\
                -n production
        """
    }
}
```

### 示例 2：多阶段构建

**Dockerfile**:
```dockerfile
# 构建阶段
FROM maven:3.8-openjdk-11 AS builder
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
RUN mvn clean package -DskipTests

# 运行阶段
FROM openjdk:11-jre-slim
WORKDIR /app
COPY --from=builder /app/target/*.jar app.jar
EXPOSE 8080
CMD ["java", "-jar", "app.jar"]
```

**Jenkinsfile**:
```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build Multi-Stage Image') {
        def app = docker.build(
            "myapp:${version}",
            "--target builder ."  // 只构建到 builder 阶段（测试用）
        )
        
        // 运行测试
        app.inside {
            sh 'mvn test'
        }
        
        // 构建完整镜像
        def finalImage = docker.build("myapp:${version}", ".")
        
        // 推送
        docker.withRegistry('https://registry.hub.docker.com', 'dockerhub-creds') {
            finalImage.push("${version}")
            finalImage.push('latest')
        }
    }
}
```

### 示例 3：Docker Compose

**docker-compose.test.yml**:
```yaml
version: '3.8'

services:
  app:
    build: .
    ports:
      - "8080:8080"
    depends_on:
      - db
      - redis
    environment:
      DATABASE_URL: postgresql://db:5432/testdb
      REDIS_URL: redis://redis:6379
      
  db:
    image: postgres:13
    environment:
      POSTGRES_DB: testdb
      POSTGRES_USER: test
      POSTGRES_PASSWORD: test
      
  redis:
    image: redis:6
```

**Jenkinsfile**:
```groovy
node {
    try {
        stage('Checkout') {
            checkout scm
        }
        
        stage('Build') {
            sh 'docker-compose -f docker-compose.test.yml build'
        }
        
        stage('Start Services') {
            sh 'docker-compose -f docker-compose.test.yml up -d'
            
            // 等待服务就绪
            sleep 10
        }
        
        stage('Run Tests') {
            sh '''
                docker-compose -f docker-compose.test.yml exec -T app \\
                    sh -c "mvn test"
            '''
        }
        
        stage('Integration Tests') {
            sh '''
                docker-compose -f docker-compose.test.yml exec -T app \\
                    sh -c "mvn verify -P integration-tests"
            '''
        }
        
        stage('Collect Logs') {
            sh 'docker-compose -f docker-compose.test.yml logs > test-logs.txt'
            archiveArtifacts 'test-logs.txt'
        }
        
    } finally {
        stage('Cleanup') {
            sh 'docker-compose -f docker-compose.test.yml down -v'
        }
    }
}
```

### 示例 4：多版本测试矩阵

```groovy
node {
    def versions = [
        [java: '8', node: '14'],
        [java: '11', node: '16'],
        [java: '17', node: '18']
    ]
    
    stage('Checkout') {
        checkout scm
        stash name: 'source', includes: '**'
    }
    
    stage('Matrix Tests') {
        def tasks = [:]
        
        versions.each { v ->
            def javaVersion = v.java
            def nodeVersion = v.node
            
            tasks["Java ${javaVersion} + Node ${nodeVersion}"] = {
                node {
                    unstash 'source'
                    
                    // 后端测试
                    docker.image("openjdk:${javaVersion}").inside {
                        sh 'java -version'
                        sh 'mvn test'
                    }
                    
                    // 前端测试
                    docker.image("node:${nodeVersion}").inside {
                        sh 'node --version'
                        sh 'npm install'
                        sh 'npm test'
                    }
                }
            }
        }
        
        parallel tasks
    }
}
```

### 示例 5：Docker-in-Docker (DinD)

```groovy
node {
    stage('Build Docker Image in Docker') {
        docker.image('docker:20-dind').inside(
            '--privileged ' +
            '-v /var/run/docker.sock:/var/run/docker.sock'
        ) {
            sh 'docker --version'
            sh 'docker build -t myapp:latest .'
            sh 'docker images'
        }
    }
}
```

### 示例 6：Docker 缓存优化

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    
    stage('Build with Cache') {
        // 使用 BuildKit 和缓存
        sh """
            export DOCKER_BUILDKIT=1
            
            docker build \\
                --cache-from myapp:latest \\
                --build-arg BUILDKIT_INLINE_CACHE=1 \\
                -t myapp:${version} \\
                .
        """
    }
    
    stage('Build with Registry Cache') {
        sh """
            docker pull myregistry.com/myapp:latest || true
            
            docker build \\
                --cache-from myregistry.com/myapp:latest \\
                -t myapp:${version} \\
                .
        """
    }
}
```

## 高级技巧

### 1. 自定义 Docker 网络

```groovy
node {
    def networkName = "jenkins-${env.BUILD_NUMBER}"
    
    try {
        stage('Create Network') {
            sh "docker network create ${networkName}"
        }
        
        stage('Start Services') {
            sh """
                docker run -d \\
                    --name db-${env.BUILD_NUMBER} \\
                    --network ${networkName} \\
                    postgres:13
                
                docker run -d \\
                    --name app-${env.BUILD_NUMBER} \\
                    --network ${networkName} \\
                    -e DATABASE_HOST=db-${env.BUILD_NUMBER} \\
                    myapp:latest
            """
        }
        
        stage('Run Tests') {
            sh """
                docker run --rm \\
                    --network ${networkName} \\
                    -e APP_HOST=app-${env.BUILD_NUMBER} \\
                    test-runner:latest
            """
        }
        
    } finally {
        stage('Cleanup') {
            sh """
                docker stop app-${env.BUILD_NUMBER} db-${env.BUILD_NUMBER} || true
                docker rm app-${env.BUILD_NUMBER} db-${env.BUILD_NUMBER} || true
                docker network rm ${networkName} || true
            """
        }
    }
}
```

### 2. Docker 资源限制

```groovy
node {
    stage('Limited Resources Test') {
        docker.image('myapp:latest').inside(
            '--memory=512m ' +
            '--memory-swap=512m ' +
            '--cpus=1.0'
        ) {
            sh './run-tests.sh'
        }
    }
}
```

### 3. 健康检查

```groovy
node {
    stage('Deploy and Health Check') {
        def containerId = sh(
            returnStdout: true,
            script: '''
                docker run -d \\
                    --name myapp-${BUILD_NUMBER} \\
                    --health-cmd='curl -f http://localhost:8080/health || exit 1' \\
                    --health-interval=5s \\
                    --health-retries=5 \\
                    myapp:latest
            '''
        ).trim()
        
        // 等待健康检查通过
        timeout(time: 2, unit: 'MINUTES') {
            waitUntil {
                def health = sh(
                    returnStdout: true,
                    script: "docker inspect --format='{{.State.Health.Status}}' ${containerId}"
                ).trim()
                
                return health == 'healthy'
            }
        }
        
        echo "✅ Container is healthy"
    }
}
```

### 4. 镜像扫描

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    
    stage('Build') {
        sh "docker build -t myapp:${version} ."
    }
    
    stage('Security Scan') {
        // 使用 Trivy 扫描
        docker.image('aquasec/trivy:latest').inside(
            '-v /var/run/docker.sock:/var/run/docker.sock'
        ) {
            sh "trivy image --severity HIGH,CRITICAL myapp:${version}"
        }
    }
    
    stage('Vulnerability Report') {
        docker.image('aquasec/trivy:latest').inside(
            '-v /var/run/docker.sock:/var/run/docker.sock'
        ) {
            sh """
                trivy image \\
                    --format json \\
                    --output trivy-report.json \\
                    myapp:${version}
            """
        }
        
        archiveArtifacts 'trivy-report.json'
    }
}
```

### 5. 多架构构建

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    def platforms = ['linux/amd64', 'linux/arm64', 'linux/arm/v7']
    
    stage('Setup Buildx') {
        sh '''
            docker buildx create --name multiarch --use || true
            docker buildx inspect --bootstrap
        '''
    }
    
    stage('Build Multi-Arch') {
        sh """
            docker buildx build \\
                --platform ${platforms.join(',')} \\
                -t myregistry.com/myapp:${version} \\
                --push \\
                .
        """
    }
}
```

## 最佳实践

### 1. 使用 .dockerignore

**.dockerignore**:
```
.git
.gitignore
node_modules
target
*.log
*.tmp
.env
.DS_Store
```

### 2. 优化 Dockerfile

```dockerfile
# ✅ 好：利用缓存
FROM node:16
WORKDIR /app

# 先复制依赖文件（变化少）
COPY package*.json ./
RUN npm install

# 再复制源代码（变化多）
COPY . .
RUN npm run build

# ❌ 坏：每次都重新安装依赖
FROM node:16
WORKDIR /app
COPY . .
RUN npm install
RUN npm run build
```

### 3. 清理资源

```groovy
node {
    try {
        // 构建和测试
        stage('Build') {
            docker.build('myapp:test')
        }
        
    } finally {
        // 清理
        stage('Cleanup') {
            sh '''
                # 删除悬挂镜像
                docker image prune -f
                
                # 删除旧的构建镜像
                docker images | grep myapp | grep -v latest | awk '{print $3}' | xargs -r docker rmi || true
            '''
        }
    }
}
```

### 4. 使用固定版本

```groovy
// ❌ 不好：使用 latest
docker.image('maven:latest').inside { ... }

// ✅ 好：使用具体版本
docker.image('maven:3.8.6-openjdk-11').inside { ... }
```

## 常见问题

### 问题 1：权限问题

```groovy
// 在 Docker 中运行时文件属主变成 root

stage('Build') {
    docker.image('maven:3.8-openjdk-11').inside("-u root") {
        sh 'mvn package'
    }
}

stage('Fix Permissions') {
    sh "sudo chown -R \$(id -u):\$(id -g) target/"
}
```

### 问题 2：网络问题

```groovy
// 容器无法访问宿主机服务

docker.image('maven:3.8-openjdk-11').inside(
    '--network host'  // 使用主机网络
) {
    sh 'mvn test'
}
```

### 问题 3：磁盘空间

```groovy
stage('Check Disk Space') {
    sh 'df -h'
    
    // 清理未使用的镜像和容器
    sh 'docker system prune -f'
    
    sh 'df -h'
}
```

## 小结

Docker 集成的关键点：

1. **基础操作**: build, push, run
2. **Pipeline 插件**: docker.image(), docker.build()
3. **隔离环境**: 每个构建独立容器
4. **并行测试**: 多版本、多环境测试
5. **资源管理**: 限制资源、清理镜像

**实战建议**：
- 使用固定版本的基础镜像
- 优化 Dockerfile 利用缓存
- 使用 .dockerignore 减小构建上下文
- 定期清理旧镜像
- 扫描镜像安全漏洞

**下一步**：[Kubernetes 部署 →](./05-kubernetes-deployment.md)
