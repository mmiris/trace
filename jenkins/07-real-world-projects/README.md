# 阶段 7：实战项目

> 综合运用所学知识，完成真实项目案例

## 学习目标

通过实战项目，你将：
- 整合前面学到的所有知识
- 构建完整的 CI/CD 流程
- 解决实际问题
- 掌握最佳实践
- 积累项目经验

## 项目列表

### [项目 1: Java Web 应用 CI/CD](./01-java-web-cicd.md)
**技术栈**: Java + Maven + Spring Boot + Docker
- Git 集成
- Maven 构建
- 单元测试和集成测试
- Docker 镜像构建
- 多环境部署
- 邮件通知

**难度**: ⭐⭐⭐☆☆

### [项目 2: 前后端分离应用部署](./02-fullstack-deployment.md)
**技术栈**: Vue.js + Node.js + MySQL + Nginx
- 前端构建 (npm)
- 后端构建 (Node.js)
- 数据库迁移
- Nginx 配置
- 健康检查
- 回滚机制

**难度**: ⭐⭐⭐⭐☆

### [项目 3: 微服务 Pipeline](./03-microservices-pipeline.md)
**技术栈**: Spring Cloud + Docker + Kubernetes
- Monorepo 管理
- 服务依赖检测
- 并行构建多个服务
- 服务编排
- Kubernetes 部署
- 金丝雀发布

**难度**: ⭐⭐⭐⭐⭐

### [项目 4: Python 数据处理流程](./04-python-data-pipeline.md)
**技术栈**: Python + pandas + PostgreSQL
- Python 环境管理
- 数据质量检查
- ETL 流程
- 定时任务
- 错误处理和重试
- 数据监控

**难度**: ⭐⭐⭐☆☆

## 实战技能矩阵

| 项目 | Groovy | Shell | Docker | K8s | 并行 | 共享库 |
|------|--------|-------|--------|-----|------|--------|
| 项目1 | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| 项目2 | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| 项目3 | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| 项目4 | ✅ | ✅ | ✅ | ❌ | ✅ | ❌ |

## 学习路径

```
项目 1 (基础)
    ↓
项目 2 (进阶)
    ↓
项目 3 (高级) + 项目 4 (实用)
```

## 项目准备

### 环境要求

**Jenkins**:
- Jenkins 2.x
- 必需插件：Git, Pipeline, Docker, Credentials

**构建工具**:
- JDK 11+
- Maven 3.8+
- Node.js 16+
- Python 3.9+
- Docker 20+

**基础设施**:
- Git 仓库（GitHub/GitLab）
- Docker Registry
- Kubernetes 集群（项目 3）

### 共享库准备

创建共享库用于所有项目：

**vars/standardBuild.groovy**:
```groovy
def call(Map config) {
    node {
        try {
            stage('Checkout') {
                checkout scm
            }
            
            stage('Build') {
                sh config.buildCommand
            }
            
            if (config.runTests) {
                stage('Test') {
                    sh config.testCommand
                }
            }
            
            if (config.dockerImage) {
                stage('Docker Build') {
                    sh "docker build -t ${config.dockerImage} ."
                }
            }
            
            currentBuild.result = 'SUCCESS'
        } catch (Exception e) {
            currentBuild.result = 'FAILURE'
            throw e
        }
    }
}
```

## 最佳实践汇总

### 1. Pipeline 结构

```groovy
@Library('my-shared-library') _

properties([
    parameters([...]),
    buildDiscarder(logRotator(...))
])

node {
    try {
        stage('Checkout') { }
        stage('Build') { }
        stage('Test') { }
        stage('Deploy') { }
        
        currentBuild.result = 'SUCCESS'
    } catch (Exception e) {
        currentBuild.result = 'FAILURE'
        throw e
    } finally {
        // 通知、清理
    }
}
```

### 2. 错误处理

```groovy
try {
    // 主要逻辑
} catch (Exception e) {
    echo "Error: ${e.getMessage()}"
    currentBuild.result = 'FAILURE'
    throw e
} finally {
    // 清理和通知
    cleanWs()
    sendNotification(currentBuild.result)
}
```

### 3. 凭证使用

```groovy
withCredentials([
    usernamePassword(credentialsId: 'git-creds', ...),
    string(credentialsId: 'api-token', ...),
    file(credentialsId: 'kubeconfig', ...)
]) {
    // 使用凭证
}
```

### 4. 并行执行

```groovy
stage('Parallel Tasks') {
    parallel(
        failFast: true,
        'Task 1': { },
        'Task 2': { },
        'Task 3': { }
    )
}
```

### 5. 条件执行

```groovy
if (env.BRANCH_NAME == 'master') {
    stage('Deploy to Production') {
        input message: 'Deploy?'
        // 部署逻辑
    }
}
```

## 项目完成检查

### 项目 1 完成标准
- [ ] 从 Git 自动拉取代码
- [ ] Maven 构建成功
- [ ] 单元测试通过
- [ ] Docker 镜像构建成功
- [ ] 部署到开发环境
- [ ] 部署到生产环境（需审批）
- [ ] 构建失败发送邮件通知

### 项目 2 完成标准
- [ ] 前端和后端并行构建
- [ ] 前端静态文件部署到 Nginx
- [ ] 后端 API 部署
- [ ] 数据库迁移自动执行
- [ ] 健康检查通过
- [ ] 失败自动回滚

### 项目 3 完成标准
- [ ] 检测变化的服务
- [ ] 只构建变化的服务
- [ ] 所有服务并行构建
- [ ] 部署到 Kubernetes
- [ ] 实施金丝雀发布
- [ ] 监控和告警

### 项目 4 完成标准
- [ ] Python 虚拟环境自动创建
- [ ] 数据质量检查
- [ ] ETL 流程执行
- [ ] 数据验证
- [ ] 错误重试机制
- [ ] 执行报告生成

## 故障排查指南

### 常见问题

**问题 1: Git clone 失败**
```
Error: Could not connect to repository
```
解决：
- 检查 Git URL 是否正确
- 检查凭证配置
- 检查网络连接

**问题 2: Docker build 失败**
```
Error: Cannot connect to Docker daemon
```
解决：
- 检查 Docker 服务状态
- 检查用户权限
- 检查 Docker socket

**问题 3: 部署失败**
```
Error: Connection refused
```
解决：
- 检查目标服务器可达性
- 检查 SSH 密钥
- 检查防火墙规则

## 扩展练习

完成基础项目后，尝试以下扩展：

### 扩展 1: 添加代码质量检查
- SonarQube 集成
- 代码覆盖率报告
- 静态代码分析

### 扩展 2: 添加安全扫描
- 依赖漏洞扫描
- Docker 镜像扫描
- 密钥检测

### 扩展 3: 性能测试
- JMeter 集成
- 性能基准测试
- 性能趋势报告

### 扩展 4: 自动化测试
- Selenium UI 测试
- API 测试
- 集成测试

## 学习资源

### 官方文档
- [Jenkins 官方文档](https://www.jenkins.io/doc/)
- [Pipeline 语法](https://www.jenkins.io/doc/book/pipeline/syntax/)
- [插件索引](https://plugins.jenkins.io/)

### 社区资源
- [Jenkins 用户组](https://www.meetup.com/topics/jenkins/)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/jenkins)
- [GitHub 示例](https://github.com/topics/jenkins-pipeline)

### 书籍推荐
- "Jenkins 2: Up and Running" - Brent Laster
- "Learning Continuous Integration with Jenkins" - Nikhil Pathania
- "Pipeline as Code" - Kennedy Torkura

## 下一步

选择一个项目开始实战：

1. **[Java Web 应用 CI/CD →](./01-java-web-cicd.md)** - 适合 Java 开发者
2. **[前后端分离应用 →](./02-fullstack-deployment.md)** - 适合全栈开发者
3. **[微服务 Pipeline →](./03-microservices-pipeline.md)** - 适合架构师
4. **[Python 数据流程 →](./04-python-data-pipeline.md)** - 适合数据工程师

---

准备好实战了吗？选择一个项目，开始动手吧！🚀

**完成所有项目后，你将成为 Jenkins + Groovy 专家！**
