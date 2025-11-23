# 第四阶段：Shell 集成与调试

> 在 Jenkinsfile 中高效嵌套和管理 Shell 脚本

## 本阶段目标

- 掌握在 Pipeline 中执行 Shell 的各种方式
- 理解 Groovy 和 Shell 之间的数据传递
- 学会处理复杂的 Shell 脚本嵌套
- 掌握实用的调试技巧
- 能够优雅地处理错误和异常

## 学习时长

预计 2-3 周（这是工作中最常用的部分！）

## 课程列表

1. **[在 Pipeline 中执行 Shell](./01-execute-shell.md)**  
   sh 步骤详解、单行/多行脚本、返回值处理
   
2. **[变量传递技巧](./02-variable-passing.md)**  
   Groovy ↔ Shell 数据交换的各种方法
   
3. **[复杂 Shell 脚本嵌套](./03-complex-shell.md)**  
   Here Document、转义处理、外部脚本调用
   
4. **[调试技巧](./04-debugging.md)** ⭐ 重要！  
   实用的调试方法和工具
   
5. **[错误处理最佳实践](./05-error-handling.md)**  
   捕获错误、重试机制、通知告警

## 为什么这部分最重要？

在实际工作中，**80% 的 Pipeline 代码都是 Shell 脚本**：

```groovy
node {
    stage('Build') {
        // 10 行 Groovy
        def version = "1.0.0"
        def app = "myapp"
        
        // 100+ 行 Shell 脚本！
        sh '''
            #!/bin/bash
            set -e
            
            # 编译
            mvn clean package
            
            # 测试
            ./run-tests.sh
            
            # 打包
            docker build -t ${app}:${version} .
            
            # 部署
            kubectl apply -f deployment.yaml
            
            # ... 更多 Shell 命令
        '''
    }
}
```

## 核心知识点

### 1. sh 步骤的三种返回方式

```groovy
node {
    stage('Shell Returns') {
        // 1. 默认：只返回退出码（0=成功）
        sh 'echo "Hello"'
        
        // 2. 返回标准输出
        def output = sh(returnStdout: true, script: 'echo "Hello"').trim()
        echo "Output: ${output}"
        
        // 3. 返回退出状态
        def status = sh(returnStatus: true, script: 'exit 1')
        echo "Status: ${status}"
    }
}
```

### 2. 变量传递的黄金法则

**Groovy → Shell**: 使用字符串插值或环境变量

```groovy
node {
    stage('Groovy to Shell') {
        def version = "1.0.0"
        def app = "myapp"
        
        // 方法 1：字符串插值（简单变量）
        sh "echo Version: ${version}"
        
        // 方法 2：环境变量（复杂情况）
        withEnv(["VERSION=${version}", "APP=${app}"]) {
            sh '''
                echo "Building ${APP} version ${VERSION}"
            '''
        }
    }
}
```

**Shell → Groovy**: 使用 returnStdout

```groovy
node {
    stage('Shell to Groovy') {
        // 获取 Shell 输出
        def gitCommit = sh(
            returnStdout: true,
            script: 'git rev-parse HEAD'
        ).trim()
        
        echo "Commit: ${gitCommit}"
        
        // 使用输出
        def image = "myapp:${gitCommit}"
        sh "docker build -t ${image} ."
    }
}
```

### 3. 引号和转义的陷阱

```groovy
node {
    stage('Quotes') {
        def var = "test"
        
        // ❌ 错误：Shell 看到的是 $var（未定义）
        sh 'echo $var'
        
        // ✅ 正确：Groovy 插值
        sh "echo ${var}"
        
        // ✅ 或使用环境变量
        withEnv(["VAR=${var}"]) {
            sh 'echo $VAR'
        }
        
        // 复杂情况：混合使用
        sh """
            # Groovy 变量
            echo "Groovy var: ${var}"
            
            # Shell 变量
            SHELL_VAR="hello"
            echo "Shell var: \$SHELL_VAR"
        """
    }
}
```

### 4. 多行 Shell 脚本

```groovy
node {
    stage('Multi-line Shell') {
        // 使用三引号
        sh '''
            #!/bin/bash
            set -e  # 遇到错误立即退出
            
            echo "Starting deployment..."
            
            # 可以使用 Shell 变量
            APP_NAME="myapp"
            VERSION="1.0.0"
            
            echo "Deploying ${APP_NAME} v${VERSION}"
            
            # 可以使用 Shell 函数
            deploy() {
                local target=$1
                echo "Deploying to ${target}"
            }
            
            deploy "production"
        '''
    }
}
```

## 实战示例

### 示例 1：构建和部署脚本

```groovy
node {
    def APP_NAME = "myapp"
    def VERSION = "1.0.${BUILD_NUMBER}"
    def DOCKER_REGISTRY = "registry.example.com"
    
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build') {
        sh """
            #!/bin/bash
            set -ex  # -e: 错误退出, -x: 打印命令
            
            echo "============================================"
            echo "Building ${APP_NAME} version ${VERSION}"
            echo "============================================"
            
            # 编译
            mvn clean package -DskipTests
            
            # 检查产物
            if [ ! -f target/${APP_NAME}.war ]; then
                echo "ERROR: Build artifact not found!"
                exit 1
            fi
            
            echo "Build successful!"
        """
    }
    
    stage('Docker') {
        sh """
            #!/bin/bash
            set -ex
            
            # 构建镜像
            docker build \\
                --build-arg VERSION=${VERSION} \\
                -t ${DOCKER_REGISTRY}/${APP_NAME}:${VERSION} \\
                -t ${DOCKER_REGISTRY}/${APP_NAME}:latest \\
                .
            
            # 推送镜像
            docker push ${DOCKER_REGISTRY}/${APP_NAME}:${VERSION}
            docker push ${DOCKER_REGISTRY}/${APP_NAME}:latest
        """
    }
    
    stage('Deploy') {
        // 从 Shell 获取信息
        def podCount = sh(
            returnStdout: true,
            script: 'kubectl get pods -l app=${APP_NAME} | wc -l'
        ).trim()
        
        echo "Current pods: ${podCount}"
        
        sh """
            #!/bin/bash
            set -ex
            
            # 更新部署
            kubectl set image deployment/${APP_NAME} \\
                ${APP_NAME}=${DOCKER_REGISTRY}/${APP_NAME}:${VERSION}
            
            # 等待部署完成
            kubectl rollout status deployment/${APP_NAME} --timeout=300s
            
            # 验证
            kubectl get pods -l app=${APP_NAME}
        """
    }
}
```

### 示例 2：数据库迁移脚本

```groovy
node {
    def DB_HOST = "db.example.com"
    def DB_NAME = "mydb"
    def DB_USER = "dbuser"
    
    stage('Database Migration') {
        // 使用凭证
        withCredentials([string(credentialsId: 'db-password', variable: 'DB_PASS')]) {
            sh '''
                #!/bin/bash
                set -e
                
                echo "Running database migration..."
                
                # 备份数据库
                echo "Backing up database..."
                mysqldump -h ${DB_HOST} -u ${DB_USER} -p${DB_PASS} ${DB_NAME} \\
                    > backup_$(date +%Y%m%d_%H%M%S).sql
                
                # 运行迁移
                echo "Running migrations..."
                mysql -h ${DB_HOST} -u ${DB_USER} -p${DB_PASS} ${DB_NAME} \\
                    < migrations/001_add_users_table.sql
                
                # 验证
                echo "Verifying migration..."
                mysql -h ${DB_HOST} -u ${DB_USER} -p${DB_PASS} ${DB_NAME} \\
                    -e "SHOW TABLES;"
                
                echo "Migration completed successfully!"
            '''
        }
    }
}
```

### 示例 3：复杂的监控脚本

```groovy
node {
    stage('Health Check') {
        def services = ['api', 'web', 'worker']
        
        services.each { service ->
            echo "Checking ${service}..."
            
            def status = sh(
                returnStdout: true,
                script: """
                    #!/bin/bash
                    
                    # 检查服务状态
                    if systemctl is-active --quiet ${service}; then
                        echo "RUNNING"
                    else
                        echo "STOPPED"
                    fi
                """
            ).trim()
            
            echo "${service}: ${status}"
            
            if (status != "RUNNING") {
                error "${service} is not running!"
            }
        }
    }
}
```

## 调试技巧速查

### 1. 打印所有信息

```groovy
node {
    stage('Debug') {
        // 打印所有环境变量
        sh 'env | sort'
        
        // 打印当前目录内容
        sh 'pwd && ls -la'
        
        // 打印 Groovy 变量
        def myVar = "test"
        echo "Groovy variable: ${myVar}"
    }
}
```

### 2. 使用 set -x 追踪执行

```groovy
node {
    stage('Trace') {
        sh '''
            #!/bin/bash
            set -x  # 打印每条命令
            
            echo "Starting..."
            cd /tmp
            touch test.txt
            ls -la test.txt
            rm test.txt
        '''
    }
}
```

### 3. 分段测试

```groovy
node {
    stage('Test Part 1') {
        sh 'echo "Part 1 works"'
    }
    
    stage('Test Part 2') {
        sh 'echo "Part 2 works"'
    }
    
    // 逐步添加更多部分...
}
```

### 4. 保存中间结果

```groovy
node {
    stage('Save Output') {
        sh '''
            # 保存输出到文件
            command_that_might_fail > output.log 2>&1 || true
        '''
        
        // 读取文件查看
        def output = readFile 'output.log'
        echo "Output was: ${output}"
    }
}
```

## 快速参考

### sh 步骤常用参数

```groovy
// 基本用法
sh 'command'

// 返回输出
sh(returnStdout: true, script: 'command')

// 返回状态码
sh(returnStatus: true, script: 'command')

// 指定编码
sh(encoding: 'UTF-8', script: 'command')

// 指定标签（日志中显示）
sh(label: 'Build Docker Image', script: 'docker build .')
```

### 错误处理模板

```groovy
node {
    stage('With Error Handling') {
        try {
            sh 'command_that_might_fail'
        } catch (Exception e) {
            echo "Command failed: ${e.getMessage()}"
            // 继续或者失败
            // throw e  // 重新抛出
        }
    }
}
```

## 快速上手检查清单

- [ ] 能够在 Pipeline 中执行简单 Shell 命令
- [ ] 理解如何从 Groovy 传递变量到 Shell
- [ ] 理解如何从 Shell 返回数据到 Groovy
- [ ] 能够编写多行 Shell 脚本
- [ ] 掌握基本的调试技巧
- [ ] 能够处理 Shell 执行错误

## 下一步

掌握 Shell 集成后，你将能够：
- ✅ 在 Pipeline 中高效使用 Shell 脚本
- ✅ 处理复杂的构建和部署逻辑
- ✅ 调试和解决 Pipeline 问题

**继续学习**：[第五阶段：高级特性 →](../05-advanced-topics/README.md)
