# Jenkins 是什么？

> 理解 Jenkins 的核心概念和在 CI/CD 中的作用

## 什么是 Jenkins？

**Jenkins** 是一个开源的自动化服务器，主要用于：
- **持续集成 (CI)**：自动构建和测试代码
- **持续交付 (CD)**：自动部署应用
- **任务自动化**：定时任务、批处理等

### 类比理解（从 Python 和 Shell 的角度）

如果你用过 cron + shell 脚本来自动化任务，Jenkins 就像是一个**超级增强版的 cron**：

```bash
# 传统方式：cron + shell
# crontab:
0 2 * * * /home/user/backup.sh

# 问题：
# - 没有日志界面
# - 失败了不知道为什么
# - 没有重试机制
# - 不能并行执行
# - 不能可视化进度
```

```groovy
// Jenkins Pipeline 方式
node {
    stage('Backup') {
        try {
            sh '/home/user/backup.sh'
            echo '备份成功！'
        } catch (e) {
            echo '备份失败：' + e.toString()
            // 发送告警
            // 重试机制
        }
    }
}

// 优势：
// ✅ 完整的 Web 界面
// ✅ 详细的日志记录
// ✅ 错误处理和重试
// ✅ 可视化流程
// ✅ 并行执行
// ✅ 权限管理
```

## Jenkins 核心概念

### 1. Master 和 Agent

```
┌─────────────────┐
│  Jenkins Master │  ← Web 界面、调度、管理
└────────┬────────┘
         │
    ┌────┴────┐
    │         │
┌───▼───┐ ┌──▼────┐
│Agent 1│ │Agent 2│  ← 实际执行构建的机器
└───────┘ └───────┘
```

- **Master**: Jenkins 服务器，提供 Web 界面，调度任务
- **Agent**: 执行任务的节点（可以是同一台机器，也可以是远程机器）

### 2. Job 和 Pipeline

| 概念 | 说明 | 类比 |
|------|------|------|
| **Job** | Jenkins 中的任务单元 | 像一个 Python 脚本 |
| **Pipeline** | 一系列步骤的组合 | 像一个包含多个函数的程序 |
| **Stage** | Pipeline 中的阶段 | 像函数中的逻辑块 |
| **Step** | 最小的执行单元 | 像一行代码 |

### 3. Workspace（工作空间）

每个 Job 都有自己的工作目录：

```bash
# Jenkins 工作空间结构
$JENKINS_HOME/
├── workspace/
│   ├── my-job/          ← Job "my-job" 的工作空间
│   │   ├── src/
│   │   ├── build/
│   │   └── ...
│   └── another-job/     ← 另一个 Job 的工作空间
│       └── ...
├── jobs/                ← Job 配置和历史
└── ...
```

**类比**：就像每次运行 Python 脚本时的当前目录 (`os.getcwd()`)。

## Pipeline 类型对比

### 声明式 Pipeline (Declarative)

```groovy
// 声明式 - 像配置文件
pipeline {
    agent any
    stages {
        stage('Build') {
            steps {
                echo 'Building...'
            }
        }
    }
}
```

**特点**：
- ✅ 结构清晰，易于理解
- ✅ 有固定的语法结构
- ❌ 灵活性有限
- ❌ 复杂逻辑难以实现

### 脚本式 Pipeline (Scripted) ⭐

```groovy
// 脚本式 - 像编程
node {
    stage('Build') {
        echo 'Building...'
        
        // 可以写任意 Groovy 代码
        env.BRANCH_NAME = 'master'
        
        // 条件判断
        if (env.BRANCH_NAME == 'master') {
            echo 'Building master branch'
        }
    }
}
```

**特点**：
- ✅ 高度灵活，像写程序
- ✅ 可以使用完整的 Groovy 语法
- ✅ 可以实现复杂逻辑
- ✅ 适合高度自定义需求
- ⚠️ 需要学习 Groovy

## 为什么选择脚本式 Pipeline？

### 场景 1：动态生成步骤

```groovy
// 声明式：很难实现
// 脚本式：轻松实现
node {
    def environments = ['dev', 'test', 'staging', 'prod']
    
    for (env in environments) {
        stage("Deploy to ${env}") {
            sh "deploy.sh ${env}"
        }
    }
}
```

### 场景 2：复杂的条件逻辑

```groovy
node {
    stage('Check') {
        def result = sh(returnStdout: true, script: 'check_status.sh').trim()
        
        if (result.contains('READY')) {
            stage('Deploy') {
                sh 'deploy.sh'
            }
        } else if (result.contains('PENDING')) {
            echo 'Waiting for ready status...'
            sleep 60
        } else {
            error 'Unknown status'
        }
    }
}
```

### 场景 3：高度自定义的流程

```groovy
node {
    // 读取配置文件
    def config = readJSON file: 'config.json'
    
    // 根据配置动态执行
    for (service in config.services) {
        stage("Build ${service.name}") {
            dir(service.path) {
                sh service.buildCommand
            }
        }
    }
    
    // 并行执行测试
    def testTasks = [:]
    for (test in config.tests) {
        testTasks[test.name] = {
            sh test.command
        }
    }
    parallel testTasks
}
```

## Jenkins 在工作流程中的位置

```
开发者提交代码
      ↓
  [Git 仓库]
      ↓
Jenkins 自动触发  ← webhook 或定时检查
      ↓
[Jenkins Pipeline]
      ├─ 检出代码
      ├─ 编译/构建
      ├─ 运行测试
      ├─ 代码质量检查
      ├─ 打包
      └─ 部署到服务器
      ↓
应用更新完成
      ↓
  发送通知
```

## 实际工作场景示例

### 场景：Java Web 应用的 CI/CD

```groovy
node {
    // 1. 检出代码
    stage('Checkout') {
        checkout scm
    }
    
    // 2. 编译
    stage('Compile') {
        sh 'mvn clean compile'
    }
    
    // 3. 运行测试
    stage('Test') {
        sh 'mvn test'
        junit '**/target/surefire-reports/*.xml'
    }
    
    // 4. 打包
    stage('Package') {
        sh 'mvn package'
    }
    
    // 5. 部署
    stage('Deploy') {
        // 这里嵌套复杂的 Shell 脚本
        sh '''
            #!/bin/bash
            set -e
            
            APP_NAME="myapp"
            TARGET_DIR="/opt/tomcat/webapps"
            
            echo "停止应用..."
            systemctl stop tomcat
            
            echo "备份旧版本..."
            if [ -f ${TARGET_DIR}/${APP_NAME}.war ]; then
                mv ${TARGET_DIR}/${APP_NAME}.war ${TARGET_DIR}/${APP_NAME}.war.bak.$(date +%Y%m%d%H%M%S)
            fi
            
            echo "部署新版本..."
            cp target/${APP_NAME}.war ${TARGET_DIR}/
            
            echo "启动应用..."
            systemctl start tomcat
            
            echo "等待应用启动..."
            sleep 30
            
            echo "健康检查..."
            curl -f http://localhost:8080/${APP_NAME}/health || exit 1
            
            echo "部署成功！"
        '''
    }
    
    // 6. 通知
    stage('Notify') {
        echo "部署完成，发送通知..."
        // 发送邮件、Slack 消息等
    }
}
```

## 关键概念总结

| 概念 | Python/Shell 类比 | 说明 |
|------|------------------|------|
| node | 运行环境 | 选择在哪台机器上执行 |
| stage | 函数或代码块 | 逻辑分组，方便可视化 |
| sh | `os.system()` | 执行 shell 命令 |
| echo | `print()` | 输出信息到日志 |
| env | `os.environ` | 环境变量 |
| def | `def` in Python | 定义变量或函数 |

## 下一步

现在你应该理解了：
- ✅ Jenkins 是什么，能做什么
- ✅ 脚本式 Pipeline 的优势
- ✅ Jenkins 的核心概念
- ✅ Pipeline 在实际工作中的应用

**继续学习**：[环境搭建 →](./02-environment-setup.md)
