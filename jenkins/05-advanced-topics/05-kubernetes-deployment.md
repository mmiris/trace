# Kubernetes 部署

> 使用 Jenkins Pipeline 自动化 Kubernetes 应用部署

## 前置准备

### 安装 kubectl

在 Jenkins 节点上安装 kubectl：

```bash
# 下载
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

# 安装
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# 验证
kubectl version --client
```

### 配置 kubeconfig

1. 获取 kubeconfig 文件
2. 在 Jenkins 中添加凭证：
   - **Manage Jenkins → Credentials**
   - **Add Credentials → Secret file**
   - **ID**: `kubeconfig-prod`
   - **File**: 上传 kubeconfig 文件

## 基础部署

### 简单部署

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    
    stage('Build Docker Image') {
        sh "docker build -t myapp:${version} ."
        sh "docker push myregistry.com/myapp:${version}"
    }
    
    stage('Deploy to Kubernetes') {
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    set image deployment/myapp \\
                    myapp=myregistry.com/myapp:${version} \\
                    -n production
            """
            
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    rollout status deployment/myapp \\
                    -n production
            """
        }
    }
}
```

### 使用 kubectl apply

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    
    stage('Checkout') {
        checkout scm
    }
    
    stage('Update Manifest') {
        sh """
            sed -i 's|IMAGE_TAG|${version}|g' k8s/deployment.yaml
        """
    }
    
    stage('Deploy') {
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    apply -f k8s/ \\
                    -n production
            """
        }
    }
}
```

## Kubernetes 资源文件

### Deployment

**k8s/deployment.yaml**:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myapp
  labels:
    app: myapp
spec:
  replicas: 3
  selector:
    matchLabels:
      app: myapp
  template:
    metadata:
      labels:
        app: myapp
        version: IMAGE_TAG
    spec:
      containers:
      - name: myapp
        image: myregistry.com/myapp:IMAGE_TAG
        ports:
        - containerPort: 8080
        resources:
          requests:
            cpu: 100m
            memory: 256Mi
          limits:
            cpu: 500m
            memory: 512Mi
        livenessProbe:
          httpGet:
            path: /health
            port: 8080
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /ready
            port: 8080
          initialDelaySeconds: 5
          periodSeconds: 5
```

### Service

**k8s/service.yaml**:
```yaml
apiVersion: v1
kind: Service
metadata:
  name: myapp
spec:
  selector:
    app: myapp
  ports:
  - protocol: TCP
    port: 80
    targetPort: 8080
  type: LoadBalancer
```

### ConfigMap

**k8s/configmap.yaml**:
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: myapp-config
data:
  APP_ENV: production
  LOG_LEVEL: info
  DATABASE_HOST: postgres.default.svc.cluster.local
```

### Secret

```groovy
stage('Create Secret') {
    withCredentials([
        string(credentialsId: 'db-password', variable: 'DB_PASS'),
        string(credentialsId: 'api-key', variable: 'API_KEY')
    ]) {
        sh """
            kubectl --kubeconfig=\$KUBECONFIG create secret generic myapp-secret \\
                --from-literal=database-password=\$DB_PASS \\
                --from-literal=api-key=\$API_KEY \\
                --dry-run=client -o yaml \\
                | kubectl --kubeconfig=\$KUBECONFIG apply -f - -n production
        """
    }
}
```

## 部署策略

### 1. 滚动更新（Rolling Update）

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    
    stage('Deploy') {
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            // 更新镜像
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    set image deployment/myapp \\
                    myapp=myapp:${version} \\
                    -n production
            """
            
            // 等待滚动更新完成
            timeout(time: 10, unit: 'MINUTES') {
                sh """
                    kubectl --kubeconfig=\$KUBECONFIG \\
                        rollout status deployment/myapp \\
                        -n production
                """
            }
            
            echo "✅ Rolling update completed"
        }
    }
}
```

### 2. 蓝绿部署（Blue-Green）

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    
    stage('Get Current Version') {
        def currentColor = sh(
            returnStdout: true,
            script: """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    get svc myapp -n production \\
                    -o jsonpath='{.spec.selector.version}'
            """
        ).trim()
        
        def newColor = currentColor == 'blue' ? 'green' : 'blue'
        
        echo "Current: ${currentColor}, New: ${newColor}"
        env.NEW_COLOR = newColor
        env.OLD_COLOR = currentColor
    }
    
    stage('Deploy New Version') {
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            sh """
                # 部署新版本
                kubectl --kubeconfig=\$KUBECONFIG \\
                    set image deployment/myapp-${env.NEW_COLOR} \\
                    myapp=myapp:${version} \\
                    -n production
                
                # 扩容
                kubectl --kubeconfig=\$KUBECONFIG \\
                    scale deployment/myapp-${env.NEW_COLOR} \\
                    --replicas=3 \\
                    -n production
                
                # 等待就绪
                kubectl --kubeconfig=\$KUBECONFIG \\
                    rollout status deployment/myapp-${env.NEW_COLOR} \\
                    -n production
            """
        }
    }
    
    stage('Smoke Tests') {
        // 测试新版本
        sh "./smoke-tests.sh ${env.NEW_COLOR}"
    }
    
    stage('Switch Traffic') {
        input message: "Switch traffic to ${env.NEW_COLOR}?"
        
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            sh """
                # 切换 Service
                kubectl --kubeconfig=\$KUBECONFIG \\
                    patch svc myapp -n production \\
                    -p '{"spec":{"selector":{"version":"${env.NEW_COLOR}"}}}'
            """
        }
    }
    
    stage('Scale Down Old Version') {
        sleep 60  // 等待连接迁移
        
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    scale deployment/myapp-${env.OLD_COLOR} \\
                    --replicas=0 \\
                    -n production
            """
        }
        
        echo "✅ Blue-Green deployment completed"
    }
}
```

### 3. 金丝雀部署（Canary）

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    def canaryPercentage = 10  // 10% 流量
    
    stage('Deploy Canary') {
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            // 部署 Canary 版本
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    set image deployment/myapp-canary \\
                    myapp=myapp:${version} \\
                    -n production
                
                # 设置 Canary 副本数
                kubectl --kubeconfig=\$KUBECONFIG \\
                    scale deployment/myapp-canary \\
                    --replicas=1 \\
                    -n production
            """
        }
    }
    
    stage('Monitor Canary') {
        echo "Monitoring canary for 10 minutes..."
        sleep 600
        
        // 检查错误率
        def errorRate = sh(
            returnStdout: true,
            script: './check-error-rate.sh canary'
        ).trim().toFloat()
        
        if (errorRate > 5.0) {
            error("Canary error rate too high: ${errorRate}%")
        }
    }
    
    stage('Promote Canary') {
        input message: "Promote canary to production?"
        
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            // 更新主 Deployment
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    set image deployment/myapp \\
                    myapp=myapp:${version} \\
                    -n production
                
                kubectl --kubeconfig=\$KUBECONFIG \\
                    rollout status deployment/myapp \\
                    -n production
            """
            
            // 缩容 Canary
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    scale deployment/myapp-canary \\
                    --replicas=0 \\
                    -n production
            """
        }
        
        echo "✅ Canary promoted successfully"
    }
}
```

## Helm 部署

### 安装 Helm

```bash
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
```

### 使用 Helm Chart

**Jenkinsfile**:
```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    def chartVersion = "1.0.0"
    
    stage('Checkout') {
        checkout scm
    }
    
    stage('Build and Push') {
        sh "docker build -t myapp:${version} ."
        sh "docker push myregistry.com/myapp:${version}"
    }
    
    stage('Deploy with Helm') {
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            sh """
                helm upgrade --install myapp ./helm/myapp \\
                    --kubeconfig \$KUBECONFIG \\
                    --namespace production \\
                    --set image.tag=${version} \\
                    --set replicaCount=3 \\
                    --wait \\
                    --timeout 10m
            """
        }
    }
}
```

### Helm Chart 结构

```
helm/myapp/
├── Chart.yaml
├── values.yaml
├── values-dev.yaml
├── values-prod.yaml
└── templates/
    ├── deployment.yaml
    ├── service.yaml
    ├── configmap.yaml
    └── ingress.yaml
```

**values.yaml**:
```yaml
replicaCount: 3

image:
  repository: myregistry.com/myapp
  tag: latest
  pullPolicy: IfNotPresent

service:
  type: LoadBalancer
  port: 80
  targetPort: 8080

resources:
  requests:
    cpu: 100m
    memory: 256Mi
  limits:
    cpu: 500m
    memory: 512Mi

env:
  APP_ENV: production
  LOG_LEVEL: info
```

**使用不同环境**:
```groovy
stage('Deploy to Staging') {
    sh """
        helm upgrade --install myapp ./helm/myapp \\
            --kubeconfig \$KUBECONFIG \\
            --namespace staging \\
            --values helm/myapp/values-staging.yaml \\
            --set image.tag=${version} \\
            --wait
    """
}

stage('Deploy to Production') {
    input message: "Deploy to production?"
    
    sh """
        helm upgrade --install myapp ./helm/myapp \\
            --kubeconfig \$KUBECONFIG \\
            --namespace production \\
            --values helm/myapp/values-prod.yaml \\
            --set image.tag=${version} \\
            --wait
    """
}
```

## 实战示例

### 示例 1：完整的 K8s 部署流程

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    def namespace = params.ENVIRONMENT ?: 'dev'
    
    try {
        stage('Checkout') {
            checkout scm
        }
        
        stage('Build') {
            sh 'mvn clean package'
        }
        
        stage('Build Docker Image') {
            sh "docker build -t myregistry.com/myapp:${version} ."
            sh "docker push myregistry.com/myapp:${version}"
        }
        
        stage('Update Manifests') {
            sh """
                find k8s/ -name '*.yaml' -exec sed -i 's|IMAGE_TAG|${version}|g' {} +
            """
        }
        
        stage('Deploy to Kubernetes') {
            withCredentials([
                file(credentialsId: "kubeconfig-${namespace}", variable: 'KUBECONFIG')
            ]) {
                // 应用配置
                sh """
                    kubectl --kubeconfig=\$KUBECONFIG apply -f k8s/ -n ${namespace}
                """
                
                // 等待部署完成
                timeout(time: 10, unit: 'MINUTES') {
                    sh """
                        kubectl --kubeconfig=\$KUBECONFIG \\
                            rollout status deployment/myapp \\
                            -n ${namespace}
                    """
                }
            }
        }
        
        stage('Verify Deployment') {
            withCredentials([
                file(credentialsId: "kubeconfig-${namespace}", variable: 'KUBECONFIG')
            ]) {
                // 检查 Pod 状态
                def pods = sh(
                    returnStdout: true,
                    script: """
                        kubectl --kubeconfig=\$KUBECONFIG \\
                            get pods -l app=myapp -n ${namespace} \\
                            -o jsonpath='{.items[*].status.phase}'
                    """
                ).trim()
                
                if (!pods.contains('Running')) {
                    error("Deployment failed: ${pods}")
                }
                
                // 健康检查
                retry(5) {
                    sleep 10
                    sh "./health-check.sh ${namespace}"
                }
            }
        }
        
        stage('Smoke Tests') {
            sh "./smoke-tests.sh ${namespace}"
        }
        
        currentBuild.result = 'SUCCESS'
        echo "✅ Deployment successful"
        
    } catch (Exception e) {
        currentBuild.result = 'FAILURE'
        
        stage('Rollback') {
            withCredentials([
                file(credentialsId: "kubeconfig-${namespace}", variable: 'KUBECONFIG')
            ]) {
                sh """
                    kubectl --kubeconfig=\$KUBECONFIG \\
                        rollout undo deployment/myapp \\
                        -n ${namespace}
                """
            }
        }
        
        throw e
    }
}
```

### 示例 2：多集群部署

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    def clusters = [
        [name: 'us-west', kubeconfig: 'kubeconfig-us-west'],
        [name: 'us-east', kubeconfig: 'kubeconfig-us-east'],
        [name: 'eu-west', kubeconfig: 'kubeconfig-eu-west']
    ]
    
    stage('Build and Push') {
        sh "docker build -t myapp:${version} ."
        sh "docker push myregistry.com/myapp:${version}"
    }
    
    stage('Deploy to All Clusters') {
        def tasks = [:]
        
        clusters.each { cluster ->
            tasks["Deploy to ${cluster.name}"] = {
                node {
                    withCredentials([
                        file(credentialsId: cluster.kubeconfig, variable: 'KUBECONFIG')
                    ]) {
                        sh """
                            kubectl --kubeconfig=\$KUBECONFIG \\
                                set image deployment/myapp \\
                                myapp=myregistry.com/myapp:${version} \\
                                -n production
                            
                            kubectl --kubeconfig=\$KUBECONFIG \\
                                rollout status deployment/myapp \\
                                -n production
                        """
                        
                        echo "✅ Deployed to ${cluster.name}"
                    }
                }
            }
        }
        
        parallel tasks
    }
}
```

### 示例 3：数据库迁移

```groovy
node {
    def version = "1.0.${env.BUILD_NUMBER}"
    
    stage('Build') {
        sh "docker build -t myapp:${version} ."
        sh "docker push myregistry.com/myapp:${version}"
    }
    
    stage('Database Migration') {
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            // 创建一次性 Job 执行迁移
            sh """
                cat <<EOF | kubectl --kubeconfig=\$KUBECONFIG apply -f -
apiVersion: batch/v1
kind: Job
metadata:
  name: db-migration-${env.BUILD_NUMBER}
  namespace: production
spec:
  template:
    spec:
      containers:
      - name: migration
        image: myregistry.com/myapp:${version}
        command: ['./migrate.sh']
        env:
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: database-secret
              key: url
      restartPolicy: Never
  backoffLimit: 3
EOF
            """
            
            // 等待 Job 完成
            timeout(time: 5, unit: 'MINUTES') {
                sh """
                    kubectl --kubeconfig=\$KUBECONFIG wait \\
                        --for=condition=complete \\
                        job/db-migration-${env.BUILD_NUMBER} \\
                        -n production
                """
            }
            
            echo "✅ Database migration completed"
        }
    }
    
    stage('Deploy Application') {
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    set image deployment/myapp \\
                    myapp=myregistry.com/myapp:${version} \\
                    -n production
            """
        }
    }
}
```

## 监控和日志

### 查看 Pod 日志

```groovy
stage('Get Logs') {
    withCredentials([
        file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
    ]) {
        sh """
            kubectl --kubeconfig=\$KUBECONFIG logs \\
                -l app=myapp \\
                -n production \\
                --tail=100
        """ || true  // 不要因为日志失败而中断
    }
}
```

### 导出事件

```groovy
stage('Get Events') {
    withCredentials([
        file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
    ]) {
        sh """
            kubectl --kubeconfig=\$KUBECONFIG get events \\
                -n production \\
                --sort-by='.lastTimestamp' \\
                > k8s-events.txt
        """
        
        archiveArtifacts 'k8s-events.txt'
    }
}
```

## 故障恢复

### 自动回滚

```groovy
stage('Deploy') {
    try {
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    set image deployment/myapp \\
                    myapp=myapp:${version} \\
                    -n production
            """
            
            timeout(time: 10, unit: 'MINUTES') {
                sh """
                    kubectl --kubeconfig=\$KUBECONFIG \\
                        rollout status deployment/myapp \\
                        -n production
                """
            }
            
            // 验证部署
            sh "./health-check.sh"
        }
        
    } catch (Exception e) {
        echo "❌ Deployment failed, rolling back..."
        
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            sh """
                kubectl --kubeconfig=\$KUBECONFIG \\
                    rollout undo deployment/myapp \\
                    -n production
            """
        }
        
        throw e
    }
}
```

## 最佳实践

1. **使用命名空间隔离环境**
2. **设置资源限制**
3. **配置健康检查**
4. **使用 ConfigMap 和 Secret**
5. **版本化镜像标签（不要用 latest）**
6. **实施滚动更新策略**
7. **监控和日志收集**
8. **定期备份**

## 小结

Kubernetes 部署的关键点：

1. **基础部署**: kubectl set image, apply
2. **部署策略**: 滚动更新、蓝绿、金丝雀
3. **Helm**: 包管理和模板化
4. **多集群**: 并行部署到多个集群
5. **监控**: 日志、事件、健康检查
6. **回滚**: 自动回滚失败的部署

**实战建议**：
- 从简单的滚动更新开始
- 逐步引入蓝绿/金丝雀部署
- 使用 Helm 管理复杂应用
- 自动化健康检查和回滚
- 做好监控和告警

**阶段 5 完成！** 继续学习 [Stage 6: Jenkins 管理](../06-jenkins-administration/README.md)
