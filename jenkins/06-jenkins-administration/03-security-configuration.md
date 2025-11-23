# 安全配置

> 保护 Jenkins 系统，配置认证和授权

## 为什么需要安全配置？

**不配置安全的风险**：
- 任何人都可以访问 Jenkins
- 任何人都可以修改配置
- 任何人都可以查看敏感信息
- 任何人都可以触发构建

## 启用安全

### 初次配置

**Manage Jenkins → Configure Global Security**

### 安全域（Authentication）

选择用户认证方式：

#### 1. Jenkins 自己的用户数据库

**最简单的方式**：

配置：
- ✓ Enable security
- Security Realm: **Jenkins' own user database**
- ✓ Allow users to sign up

**创建管理员**：
1. 第一次启动时设置管理员密码
2. 或使用初始密码（在 `/var/jenkins_home/secrets/initialAdminPassword`）

**添加用户**：
- **Manage Jenkins → Manage Users → Create User**

#### 2. LDAP

**适合企业环境**：

配置：
```
Server: ldap://ldap.mycompany.com
Root DN: dc=mycompany,dc=com
User search base: ou=users
Manager DN: cn=admin,dc=mycompany,dc=com
Manager Password: ********
```

**测试**：
```
Test LDAP settings
Username: testuser
Password: ********
```

#### 3. Unix 用户/组数据库

**使用系统用户**：

配置：
- Security Realm: **Unix user/group database**

要求：
- Jenkins 运行在 Linux/Unix 系统
- 用户必须存在于系统中

### 授权策略（Authorization）

选择权限控制方式：

#### 1. 任何用户可以做任何事（不推荐）

**危险！仅用于测试环境**

#### 2. 登录用户可以做任何事

**适合小团队**：
- 需要登录才能访问
- 所有登录用户有全部权限

#### 3. 矩阵授权策略

**推荐！精细化权限控制**：

**Manage Jenkins → Configure Global Security → Authorization**

选择 **Matrix-based security**

**权限类型**：

| 权限 | 说明 |
|------|------|
| Overall - Administer | 完全管理权限 |
| Overall - Read | 查看 Jenkins |
| Job - Build | 触发构建 |
| Job - Cancel | 取消构建 |
| Job - Configure | 配置 Job |
| Job - Create | 创建 Job |
| Job - Delete | 删除 Job |
| Job - Read | 查看 Job |
| Run - Delete | 删除构建记录 |
| View - Configure | 配置视图 |
| View - Create | 创建视图 |
| SCM - Tag | 打 Tag |

**示例配置**：

```groovy
// 管理员（admin）：所有权限
admin: [Overall: Administer]

// 开发团队（developers）：构建和查看
developers: [Overall: Read, Job: Build, Job: Read, Job: Cancel]

// 运维团队（ops）：部署权限
ops: [Overall: Read, Job: Build, Job: Read, Job: Configure]

// 只读用户（guests）：只能查看
guests: [Overall: Read, Job: Read]
```

#### 4. 项目矩阵授权策略

**Job 级别权限控制**：

选择 **Project-based Matrix Authorization Strategy**

在每个 Job 中配置：
```groovy
properties([
    authorizationMatrix([
        'USER:admin:hudson.model.Item.Build',
        'GROUP:developers:hudson.model.Item.Read',
        'GROUP:ops:hudson.model.Item.Configure'
    ])
])
```

#### 5. 基于角色的授权（推荐！）

**需要插件**: Role-based Authorization Strategy

**Manage Jenkins → Manage and Assign Roles**

**定义角色**：
1. **Manage Roles**：
   - 创建角色（如：admin, developer, operator, viewer）
   - 分配权限

2. **Assign Roles**：
   - 将用户/组分配到角色

**示例**：

```
Role: admin
├── Overall: Administer
└── 所有权限

Role: developer
├── Overall: Read
├── Job: Build, Cancel, Read
└── View: Read

Role: operator
├── Overall: Read
├── Job: Build, Cancel, Configure, Read
└── Node: Connect, Disconnect

Role: viewer
├── Overall: Read
└── Job: Read
```

## 凭证管理

### 凭证类型

**Manage Jenkins → Manage Credentials**

#### 1. Username with password

**用途**：
- Git 仓库认证
- SSH 连接
- 数据库连接

**创建**：
```
Kind: Username with password
Scope: Global
Username: myuser
Password: ********
ID: my-credentials
Description: Git repository credentials
```

**使用**：
```groovy
node {
    stage('Checkout') {
        git credentialsId: 'my-credentials',
            url: 'https://github.com/mycompany/myrepo.git'
    }
}
```

#### 2. SSH Username with private key

**用途**：
- Git SSH 认证
- SSH 远程执行

**创建**：
```
Kind: SSH Username with private key
Username: git
Private Key: Enter directly (或 From a file)
Passphrase: ******** (如果私钥有密码)
ID: git-ssh-key
```

**使用**：
```groovy
node {
    stage('Checkout') {
        git credentialsId: 'git-ssh-key',
            url: 'git@github.com:mycompany/myrepo.git'
    }
    
    stage('Deploy') {
        sshagent(['git-ssh-key']) {
            sh '''
                ssh user@server 'bash -s' < deploy.sh
            '''
        }
    }
}
```

#### 3. Secret text

**用途**：
- API Token
- 密码
- 密钥

**创建**：
```
Kind: Secret text
Secret: abc123token
ID: api-token
```

**使用**：
```groovy
node {
    stage('Deploy') {
        withCredentials([
            string(credentialsId: 'api-token', variable: 'API_TOKEN')
        ]) {
            sh '''
                curl -H "Authorization: Bearer $API_TOKEN" \\
                    https://api.example.com/deploy
            '''
        }
    }
}
```

#### 4. Secret file

**用途**：
- Kubeconfig
- 证书文件
- 配置文件

**创建**：
```
Kind: Secret file
File: 上传文件
ID: kubeconfig-prod
```

**使用**：
```groovy
node {
    stage('Deploy') {
        withCredentials([
            file(credentialsId: 'kubeconfig-prod', variable: 'KUBECONFIG')
        ]) {
            sh '''
                kubectl --kubeconfig=$KUBECONFIG get pods
            '''
        }
    }
}
```

#### 5. Certificate

**用途**：
- SSL/TLS 证书
- 客户端证书

### 凭证域（Credential Domains）

**全局域**：所有 Job 可用

**特定域**：
```
Domain Name: production
Domain Specification: Hostname (*.prod.mycompany.com)
```

### 凭证安全

**加密存储**：
- 凭证加密存储在 `$JENKINS_HOME/secrets/`
- 使用 `master.key` 和 `hudson.util.Secret` 加密

**最佳实践**：
1. 使用 Credentials Plugin
2. 不要在代码中硬编码密码
3. 使用最小权限原则
4. 定期轮换密钥
5. 审计凭证使用

## CSRF 保护

**默认启用（推荐保持）**

**Manage Jenkins → Configure Global Security**

- ✓ Prevent Cross Site Request Forgery exploits
- Crumb Algorithm: Default

**什么是 CSRF？**
攻击者诱导用户执行非预期操作。

**影响**：
- API 调用需要 crumb token
- Webhook 需要认证

**获取 crumb（如果需要 API 调用）**：
```bash
CRUMB=$(curl -s -u admin:password \
    'http://jenkins.example.com/crumbIssuer/api/xml?xpath=concat(//crumbRequestField,":",//crumb)')

curl -X POST -u admin:password \
    -H "$CRUMB" \
    http://jenkins.example.com/job/my-job/build
```

## 脚本安全

**Manage Jenkins → Configure Global Security → Script Security**

### 脚本审批

**In-process Script Approval**：
- Pipeline 中使用的非白名单方法需要审批
- 管理员审批后才能执行

**示例**：
```groovy
// 这个方法可能需要审批
@NonCPS
def myMethod() {
    // ...
}
```

**审批流程**：
1. 执行 Pipeline
2. 遇到未审批方法时暂停
3. 管理员审批（Manage Jenkins → In-process Script Approval）
4. 重新运行

### 沙箱

**Pipeline 默认在沙箱中运行**：
- 限制可用的 Groovy 方法
- 防止恶意代码

**禁用沙箱（不推荐）**：
```groovy
// 在 Pipeline 配置中
@Library('my-library') _

// 或在 Jenkinsfile 中（需要管理员权限）
```

## Agent 到 Master 安全

**Manage Jenkins → Configure Global Security**

### Agent → Master Access Control

**建议启用**：
- 限制 Agent 可以调用的 Master 方法
- 防止恶意 Agent

**配置**：
- Enable Agent → Master Access Control
- 配置白名单规则

## 审计日志

**需要插件**: Audit Trail Plugin

**Manage Jenkins → Configure System → Audit Trail**

**日志内容**：
- 用户登录/登出
- Job 配置更改
- Job 执行
- 系统配置更改

**配置示例**：
```
Log File: /var/log/jenkins/audit.log
Log Rotation: 30 days
Log Format: 
[%date{yyyy-MM-dd HH:mm:ss}] %username %message
```

## 实战示例

### 示例 1：完整的安全配置

```groovy
// Groovy 脚本配置（Script Console）
import jenkins.model.*
import hudson.security.*

def instance = Jenkins.getInstance()

// 启用安全
def hudsonRealm = new HudsonPrivateSecurityRealm(false)
hudsonRealm.createAccount("admin", "admin123")
instance.setSecurityRealm(hudsonRealm)

// 配置授权
def strategy = new FullControlOnceLoggedInAuthorizationStrategy()
strategy.setAllowAnonymousRead(false)
instance.setAuthorizationStrategy(strategy)

// 保存
instance.save()
```

### 示例 2：批量创建用户

```groovy
import jenkins.model.*
import hudson.security.*

def users = [
    [username: 'alice', password: 'pass123', fullName: 'Alice Smith'],
    [username: 'bob', password: 'pass456', fullName: 'Bob Jones'],
    [username: 'charlie', password: 'pass789', fullName: 'Charlie Brown']
]

def realm = Jenkins.instance.getSecurityRealm()

users.each { user ->
    realm.createAccount(user.username, user.password)
    println "Created user: ${user.username}"
}

Jenkins.instance.save()
```

### 示例 3：Pipeline 中使用多个凭证

```groovy
node {
    stage('Deploy') {
        withCredentials([
            usernamePassword(
                credentialsId: 'db-credentials',
                usernameVariable: 'DB_USER',
                passwordVariable: 'DB_PASS'
            ),
            string(
                credentialsId: 'api-token',
                variable: 'API_TOKEN'
            ),
            file(
                credentialsId: 'kubeconfig',
                variable: 'KUBECONFIG'
            )
        ]) {
            sh '''
                # 使用数据库凭证
                mysql -u $DB_USER -p$DB_PASS < migration.sql
                
                # 使用 API Token
                curl -H "Authorization: Bearer $API_TOKEN" \\
                    https://api.example.com/deploy
                
                # 使用 kubeconfig
                kubectl --kubeconfig=$KUBECONFIG apply -f deployment.yaml
            '''
        }
    }
}
```

## 安全检查清单

### 基础安全
- [ ] 启用安全认证
- [ ] 配置合适的授权策略
- [ ] 更改默认管理员密码
- [ ] 禁用匿名访问（生产环境）

### 凭证管理
- [ ] 所有密码使用 Credentials
- [ ] 定期轮换密钥
- [ ] 使用最小权限原则
- [ ] 审计凭证使用

### 网络安全
- [ ] 使用 HTTPS（Nginx/Apache 反向代理）
- [ ] 启用 CSRF 保护
- [ ] 配置防火墙规则
- [ ] 限制访问 IP（如果可能）

### 系统安全
- [ ] 定期更新 Jenkins 和插件
- [ ] 启用审计日志
- [ ] 配置 Agent 安全
- [ ] 限制脚本权限

### 数据安全
- [ ] 定期备份
- [ ] 加密备份数据
- [ ] 安全存储备份
- [ ] 测试恢复流程

## 小结

安全配置的关键点：

1. **认证**: Jenkins 数据库、LDAP、Unix 用户
2. **授权**: 矩阵授权、基于角色的授权
3. **凭证**: 统一管理敏感信息
4. **CSRF**: 防止跨站请求伪造
5. **脚本安全**: 沙箱和审批机制
6. **审计**: 记录所有操作

**最佳实践**：
- 使用最小权限原则
- 定期审查权限
- 启用审计日志
- 使用 HTTPS
- 定期更新系统
- 培训用户安全意识

**下一步**：[节点管理 →](./04-node-management.md)
