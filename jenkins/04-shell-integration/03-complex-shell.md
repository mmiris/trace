# 复杂 Shell 脚本嵌套

> 在 Jenkinsfile 中编写和管理复杂的 Shell 脚本

## 为什么需要复杂 Shell 脚本？

在实际工作中，你经常会遇到：
- 需要执行多步骤的复杂操作
- 需要编写包含逻辑判断的脚本
- 需要处理文件、目录和系统配置
- 需要调用多个外部工具和命令

**将 Shell 脚本能力与 Jenkins 结合，可以实现强大的自动化！**

## Here Document 语法

### 基础 Here Document

```groovy
node {
    stage('Basic Here Document') {
        // 使用三引号（'''）开始多行 Shell 脚本
        sh '''
            #!/bin/bash
            echo "This is a multi-line"
            echo "Shell script"
            echo "in Jenkinsfile"
        '''
        
        // 也可以使用双引号（"""）支持变量插值
        def appName = "myapp"
        sh """
            echo "Building ${appName}"
            docker build -t ${appName} .
        """
    }
}
```

### Here Document 的区别

```groovy
node {
    stage('Quote Differences') {
        def groovyVar = "from-groovy"
        
        // 单引号：不进行 Groovy 插值
        sh '''
            echo "Groovy var: ${groovyVar}"
            # 输出：Groovy var: ${groovyVar}（字面量）
            
            SHELL_VAR="from-shell"
            echo "Shell var: $SHELL_VAR"
            # 输出：Shell var: from-shell
        '''
        
        // 双引号：进行 Groovy 插值
        sh """
            echo "Groovy var: ${groovyVar}"
            # 输出：Groovy var: from-groovy
            
            SHELL_VAR="from-shell"
            echo "Shell var: \$SHELL_VAR"
            # 需要转义 $ 才能使用 Shell 变量
        """
    }
}
```

## 复杂脚本结构

### 带函数的脚本

```groovy
node {
    stage('Script with Functions') {
        sh '''
            #!/bin/bash
            set -e
            
            # 定义函数
            log_info() {
                echo "[INFO] $(date '+%Y-%m-%d %H:%M:%S') - $1"
            }
            
            log_error() {
                echo "[ERROR] $(date '+%Y-%m-%d %H:%M:%S') - $1" >&2
            }
            
            check_file() {
                if [ ! -f "$1" ]; then
                    log_error "File not found: $1"
                    return 1
                fi
                log_info "File exists: $1"
                return 0
            }
            
            # 使用函数
            log_info "Starting deployment"
            
            if check_file "app.jar"; then
                log_info "Deploying app.jar"
                # 部署逻辑
            else
                log_error "Deployment failed"
                exit 1
            fi
            
            log_info "Deployment completed"
        '''
    }
}
```

### 带错误处理的脚本

```groovy
node {
    stage('Error Handling Script') {
        sh '''
            #!/bin/bash
            
            # 设置错误处理
            set -euo pipefail
            
            # 错误陷阱
            trap 'echo "Error on line $LINENO"; exit 1' ERR
            
            # 清理陷阱
            cleanup() {
                echo "Cleaning up..."
                rm -f /tmp/temp_file
            }
            trap cleanup EXIT
            
            # 主逻辑
            echo "Step 1: Download"
            wget -O /tmp/temp_file https://example.com/file || {
                echo "Download failed"
                exit 1
            }
            
            echo "Step 2: Process"
            process_file /tmp/temp_file || {
                echo "Processing failed"
                exit 1
            }
            
            echo "Step 3: Deploy"
            deploy_file /tmp/temp_file || {
                echo "Deployment failed"
                exit 1
            }
            
            echo "All steps completed successfully"
        '''
    }
}
```

### 复杂条件逻辑

```groovy
node {
    stage('Complex Conditions') {
        sh '''
            #!/bin/bash
            set -e
            
            # 环境检测
            if [ -f "Dockerfile" ]; then
                echo "Docker build detected"
                BUILD_TYPE="docker"
            elif [ -f "pom.xml" ]; then
                echo "Maven build detected"
                BUILD_TYPE="maven"
            elif [ -f "package.json" ]; then
                echo "Node.js build detected"
                BUILD_TYPE="node"
            else
                echo "Unknown project type"
                exit 1
            fi
            
            # 根据类型执行
            case $BUILD_TYPE in
                docker)
                    docker build -t myapp:latest .
                    docker push myapp:latest
                    ;;
                maven)
                    mvn clean package
                    mvn deploy
                    ;;
                node)
                    npm install
                    npm run build
                    npm publish
                    ;;
                *)
                    echo "Unsupported build type"
                    exit 1
                    ;;
            esac
        '''
    }
}
```

## 循环和数组处理

### 文件遍历

```groovy
node {
    stage('File Iteration') {
        sh '''
            #!/bin/bash
            set -e
            
            # 遍历文件
            for file in src/**/*.java; do
                echo "Processing $file"
                # 编译检查
                javac -d /tmp "$file"
            done
            
            # 遍历目录
            for dir in */; do
                if [ -f "${dir}Dockerfile" ]; then
                    echo "Building Docker image for ${dir}"
                    cd "$dir"
                    docker build -t "app-${dir%/}" .
                    cd ..
                fi
            done
            
            # 读取文件行
            while IFS= read -r line; do
                echo "Deploying to server: $line"
                ssh "$line" "deploy.sh"
            done < servers.txt
        '''
    }
}
```

### 数组操作

```groovy
node {
    stage('Array Operations') {
        sh '''
            #!/bin/bash
            set -e
            
            # 定义数组
            SERVERS=(
                "server1.example.com"
                "server2.example.com"
                "server3.example.com"
            )
            
            # 遍历数组
            for server in "${SERVERS[@]}"; do
                echo "Deploying to $server"
                scp app.jar "$server:/opt/app/"
                ssh "$server" "systemctl restart app"
                
                # 等待服务启动
                sleep 5
                
                # 健康检查
                if curl -f "http://$server:8080/health"; then
                    echo "$server is healthy"
                else
                    echo "$server health check failed"
                    exit 1
                fi
            done
            
            echo "All servers deployed successfully"
        '''
    }
}
```

### 关联数组（Bash 4+）

```groovy
node {
    stage('Associative Arrays') {
        sh '''
            #!/bin/bash
            set -e
            
            # 声明关联数组
            declare -A ENVIRONMENTS=(
                [dev]="dev.example.com"
                [staging]="staging.example.com"
                [prod]="prod.example.com"
            )
            
            # 遍历关联数组
            for env in "${!ENVIRONMENTS[@]}"; do
                server="${ENVIRONMENTS[$env]}"
                echo "Deploying to $env environment: $server"
                
                # 部署逻辑
                scp -r build/ "$server:/opt/app/"
                ssh "$server" "systemctl restart app-$env"
            done
        '''
    }
}
```

## 并行执行和后台任务

### 后台进程

```groovy
node {
    stage('Background Processes') {
        sh '''
            #!/bin/bash
            set -e
            
            # 启动后台进程
            echo "Starting background services"
            
            # 启动数据库
            docker run -d --name test-db -p 5432:5432 postgres &
            DB_PID=$!
            
            # 启动 Redis
            docker run -d --name test-redis -p 6379:6379 redis &
            REDIS_PID=$!
            
            # 等待服务就绪
            echo "Waiting for services..."
            sleep 10
            
            # 运行测试
            echo "Running tests"
            mvn test
            
            # 清理
            echo "Cleaning up"
            docker stop test-db test-redis
            docker rm test-db test-redis
        '''
    }
}
```

### 并行任务

```groovy
node {
    stage('Parallel Tasks') {
        sh '''
            #!/bin/bash
            set -e
            
            # 定义任务函数
            build_frontend() {
                echo "Building frontend..."
                cd frontend
                npm install
                npm run build
                echo "Frontend build completed"
            }
            
            build_backend() {
                echo "Building backend..."
                cd backend
                mvn clean package
                echo "Backend build completed"
            }
            
            # 并行执行
            build_frontend &
            FRONTEND_PID=$!
            
            build_backend &
            BACKEND_PID=$!
            
            # 等待所有任务完成
            wait $FRONTEND_PID
            FRONTEND_STATUS=$?
            
            wait $BACKEND_PID
            BACKEND_STATUS=$?
            
            # 检查结果
            if [ $FRONTEND_STATUS -ne 0 ]; then
                echo "Frontend build failed"
                exit 1
            fi
            
            if [ $BACKEND_STATUS -ne 0 ]; then
                echo "Backend build failed"
                exit 1
            fi
            
            echo "All builds completed successfully"
        '''
    }
}
```

## 外部脚本管理

### 调用外部脚本文件

```groovy
node {
    stage('External Scripts') {
        // 方法 1：直接执行
        sh './scripts/deploy.sh production'
        
        // 方法 2：Source 方式
        sh '''
            source ./scripts/common.sh
            deploy_to_environment "production"
        '''
        
        // 方法 3：传递参数
        def environment = "staging"
        def version = "1.0.0"
        sh "./scripts/deploy.sh ${environment} ${version}"
    }
}
```

### 脚本模板化

```groovy
def generateDeployScript(config) {
    return """
#!/bin/bash
set -euo pipefail

APP_NAME="${config.appName}"
VERSION="${config.version}"
ENVIRONMENT="${config.environment}"
SERVERS="${config.servers.join(' ')}"

echo "Deploying \$APP_NAME version \$VERSION to \$ENVIRONMENT"

for server in \$SERVERS; do
    echo "Deploying to \$server"
    scp target/\$APP_NAME-\$VERSION.jar \$server:/opt/app/
    ssh \$server "systemctl restart \$APP_NAME"
done

echo "Deployment completed"
"""
}

node {
    stage('Deploy') {
        def config = [
            appName: 'myapp',
            version: '1.0.0',
            environment: 'production',
            servers: ['server1', 'server2', 'server3']
        ]
        
        // 生成脚本
        def script = generateDeployScript(config)
        writeFile file: 'deploy.sh', text: script
        
        // 执行脚本
        sh 'chmod +x deploy.sh'
        sh './deploy.sh'
    }
}
```

## 高级技巧

### 1. 动态脚本生成

```groovy
node {
    stage('Dynamic Script') {
        // 读取配置
        def servers = readJSON file: 'servers.json'
        
        // 生成部署脚本
        def scriptLines = ['#!/bin/bash', 'set -e']
        
        servers.each { server ->
            scriptLines << "echo 'Deploying to ${server.name}'"
            scriptLines << "scp app.jar ${server.host}:/opt/app/"
            scriptLines << "ssh ${server.host} 'systemctl restart app'"
        }
        
        def script = scriptLines.join('\n')
        
        // 执行
        sh script
    }
}
```

### 2. 脚本输出解析

```groovy
node {
    stage('Parse Script Output') {
        // 执行复杂脚本并捕获输出
        def output = sh(returnStdout: true, script: '''
            #!/bin/bash
            
            # 执行部署
            deploy.sh
            
            # 输出结果（JSON格式）
            cat <<EOF
{
    "status": "success",
    "servers": ["server1", "server2"],
    "duration": 120
}
EOF
        ''').trim()
        
        // 解析输出
        def result = readJSON text: output
        echo "Status: ${result.status}"
        echo "Servers: ${result.servers}"
        echo "Duration: ${result.duration}s"
    }
}
```

### 3. 脚本库管理

```groovy
// vars/shellLib.groovy
def deployApp(config) {
    sh """
        #!/bin/bash
        set -euo pipefail
        
        source ${WORKSPACE}/scripts/common.sh
        
        log_info "Starting deployment"
        deploy_to_environment "${config.environment}" "${config.version}"
        
        log_info "Running health checks"
        for server in ${config.servers.join(' ')}; do
            health_check \$server
        done
        
        log_info "Deployment completed"
    """
}

// Jenkinsfile
@Library('my-library') _

node {
    stage('Deploy') {
        shellLib.deployApp([
            environment: 'production',
            version: '1.0.0',
            servers: ['server1', 'server2']
        ])
    }
}
```

## 实战示例

### 示例 1：完整的 CI/CD 脚本

```groovy
node {
    stage('Build and Deploy') {
        sh '''
            #!/bin/bash
            set -euo pipefail
            
            # ===========================
            # 配置
            # ===========================
            APP_NAME="myapp"
            VERSION=$(git describe --tags --always)
            ENVIRONMENT=${DEPLOY_ENV:-staging}
            
            # ===========================
            # 辅助函数
            # ===========================
            log() {
                echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
            }
            
            check_command() {
                if ! command -v $1 &> /dev/null; then
                    log "ERROR: $1 not found"
                    exit 1
                fi
            }
            
            # ===========================
            # 前置检查
            # ===========================
            log "Checking prerequisites"
            check_command docker
            check_command kubectl
            check_command git
            
            # ===========================
            # 构建
            # ===========================
            log "Building application"
            docker build -t $APP_NAME:$VERSION .
            docker tag $APP_NAME:$VERSION $APP_NAME:latest
            
            # ===========================
            # 测试
            # ===========================
            log "Running tests"
            docker run --rm $APP_NAME:$VERSION npm test
            
            # ===========================
            # 推送
            # ===========================
            log "Pushing to registry"
            docker push $APP_NAME:$VERSION
            docker push $APP_NAME:latest
            
            # ===========================
            # 部署
            # ===========================
            log "Deploying to $ENVIRONMENT"
            kubectl config use-context $ENVIRONMENT
            kubectl set image deployment/$APP_NAME $APP_NAME=$APP_NAME:$VERSION
            kubectl rollout status deployment/$APP_NAME
            
            # ===========================
            # 验证
            # ===========================
            log "Verifying deployment"
            ENDPOINT=$(kubectl get service $APP_NAME -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
            
            for i in {1..30}; do
                if curl -f "http://$ENDPOINT/health"; then
                    log "Health check passed"
                    break
                fi
                log "Waiting for service to be ready... ($i/30)"
                sleep 10
            done
            
            log "Deployment completed successfully"
        '''
    }
}
```

### 示例 2：数据库迁移脚本

```groovy
node {
    stage('Database Migration') {
        withCredentials([
            usernamePassword(
                credentialsId: 'db-credentials',
                usernameVariable: 'DB_USER',
                passwordVariable: 'DB_PASS'
            )
        ]) {
            sh '''
                #!/bin/bash
                set -euo pipefail
                
                DB_HOST="db.example.com"
                DB_NAME="myapp"
                
                # ===========================
                # 备份
                # ===========================
                echo "Creating backup"
                BACKUP_FILE="backup_$(date +%Y%m%d_%H%M%S).sql"
                mysqldump -h $DB_HOST -u $DB_USER -p$DB_PASS $DB_NAME > $BACKUP_FILE
                
                # 上传备份
                aws s3 cp $BACKUP_FILE s3://backups/$BACKUP_FILE
                
                # ===========================
                # 执行迁移
                # ===========================
                echo "Running migrations"
                
                # 获取当前版本
                CURRENT_VERSION=$(mysql -h $DB_HOST -u $DB_USER -p$DB_PASS $DB_NAME -N -e "SELECT MAX(version) FROM schema_migrations")
                echo "Current database version: $CURRENT_VERSION"
                
                # 执行迁移脚本
                for migration in migrations/*.sql; do
                    MIGRATION_VERSION=$(basename $migration .sql)
                    
                    if [ "$MIGRATION_VERSION" -gt "$CURRENT_VERSION" ]; then
                        echo "Applying migration: $migration"
                        mysql -h $DB_HOST -u $DB_USER -p$DB_PASS $DB_NAME < $migration
                        
                        # 记录版本
                        mysql -h $DB_HOST -u $DB_USER -p$DB_PASS $DB_NAME -e \
                            "INSERT INTO schema_migrations (version) VALUES ($MIGRATION_VERSION)"
                    fi
                done
                
                # ===========================
                # 验证
                # ===========================
                echo "Verifying migrations"
                NEW_VERSION=$(mysql -h $DB_HOST -u $DB_USER -p$DB_PASS $DB_NAME -N -e "SELECT MAX(version) FROM schema_migrations")
                echo "New database version: $NEW_VERSION"
                
                if [ "$NEW_VERSION" -eq "$CURRENT_VERSION" ]; then
                    echo "No migrations were applied"
                else
                    echo "Successfully applied $((NEW_VERSION - CURRENT_VERSION)) migrations"
                fi
            '''
        }
    }
}
```

### 示例 3：多环境配置管理

```groovy
node {
    stage('Configure Environment') {
        def environment = params.ENVIRONMENT
        
        sh """
            #!/bin/bash
            set -euo pipefail
            
            ENVIRONMENT="${environment}"
            
            # ===========================
            # 加载环境配置
            # ===========================
            load_config() {
                local env=\$1
                
                case \$env in
                    dev)
                        export API_URL="https://api.dev.example.com"
                        export DB_HOST="db-dev.example.com"
                        export REPLICAS=1
                        export RESOURCES_CPU="100m"
                        export RESOURCES_MEMORY="256Mi"
                        ;;
                    staging)
                        export API_URL="https://api.staging.example.com"
                        export DB_HOST="db-staging.example.com"
                        export REPLICAS=2
                        export RESOURCES_CPU="500m"
                        export RESOURCES_MEMORY="512Mi"
                        ;;
                    prod)
                        export API_URL="https://api.example.com"
                        export DB_HOST="db.example.com"
                        export REPLICAS=5
                        export RESOURCES_CPU="1000m"
                        export RESOURCES_MEMORY="2Gi"
                        ;;
                    *)
                        echo "Unknown environment: \$env"
                        exit 1
                        ;;
                esac
            }
            
            # ===========================
            # 生成配置文件
            # ===========================
            generate_config() {
                cat > config.yaml <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myapp
spec:
  replicas: \$REPLICAS
  template:
    spec:
      containers:
      - name: myapp
        image: myapp:latest
        env:
        - name: API_URL
          value: "\$API_URL"
        - name: DB_HOST
          value: "\$DB_HOST"
        resources:
          requests:
            cpu: "\$RESOURCES_CPU"
            memory: "\$RESOURCES_MEMORY"
          limits:
            cpu: "\$RESOURCES_CPU"
            memory: "\$RESOURCES_MEMORY"
EOF
            }
            
            # ===========================
            # 部署
            # ===========================
            echo "Configuring for \$ENVIRONMENT environment"
            load_config \$ENVIRONMENT
            generate_config
            
            echo "Generated configuration:"
            cat config.yaml
            
            echo "Applying configuration"
            kubectl apply -f config.yaml
            
            echo "Configuration completed for \$ENVIRONMENT"
        """
    }
}
```

## 调试技巧

### 1. 启用详细输出

```groovy
node {
    stage('Debug Mode') {
        sh '''
            #!/bin/bash
            
            # 启用调试模式
            set -x  # 打印每个命令
            set -e  # 遇到错误立即退出
            set -u  # 使用未定义变量时报错
            set -o pipefail  # 管道中任何命令失败都算失败
            
            # 或使用组合形式
            set -euxo pipefail
            
            # 你的脚本逻辑
            echo "This will be traced"
        '''
    }
}
```

### 2. 添加日志函数

```groovy
node {
    stage('With Logging') {
        sh '''
            #!/bin/bash
            
            # 日志函数
            log_debug() {
                [ "$DEBUG" = "true" ] && echo "[DEBUG] $1"
            }
            
            log_info() {
                echo "[INFO] $(date '+%H:%M:%S') - $1"
            }
            
            log_error() {
                echo "[ERROR] $(date '+%H:%M:%S') - $1" >&2
            }
            
            # 使用
            DEBUG=true
            log_debug "Debug message"
            log_info "Starting process"
            log_error "Something went wrong"
        '''
    }
}
```

## 小结

复杂 Shell 脚本嵌套的关键技巧：

1. **使用 Here Document** (`'''` 或 `"""`) 编写多行脚本
2. **添加错误处理** (`set -euo pipefail`, `trap`)
3. **编写可重用函数** 提高代码复用性
4. **使用循环和数组** 处理批量操作
5. **外部脚本管理** 保持 Jenkinsfile 简洁
6. **添加日志和调试信息** 便于排查问题

**下一步**：[错误处理和重试 →](./05-error-handling.md)
