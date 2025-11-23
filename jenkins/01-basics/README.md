# 第一阶段：基础入门

> 建立 Jenkins 和 Groovy 的基础认知，搭建学习环境

## 本阶段目标

- 理解 Jenkins 的核心概念和工作原理
- 在 Ubuntu + Tomcat 上成功部署 Jenkins
- 掌握 Jenkins Web 界面的基本操作
- 理解脚本式 Pipeline 的优势
- 创建并运行你的第一个 Pipeline

## 学习时长

预计 1-2 周（每天 1-2 小时）

## 课程列表

1. **[Jenkins 是什么？](./01-what-is-jenkins.md)**  
   了解 Jenkins 的定位、核心概念、Pipeline 类型对比
   
2. **[环境搭建](./02-environment-setup.md)**  
   在 Ubuntu 上通过 Tomcat 部署 Jenkins，完成初始化配置
   
3. **[Jenkins 基础操作](./03-jenkins-basics.md)**  
   掌握 Web 界面导航、Job 创建、日志查看等基本操作

## 学习路径

```
开始
  ↓
理解 Jenkins 概念
  ↓
搭建环境 (Ubuntu + Tomcat + Jenkins)
  ↓
熟悉 Jenkins 界面
  ↓
创建第一个 Freestyle Job
  ↓
创建第一个 Pipeline Job
  ↓
理解 Pipeline 执行流程
  ↓
完成阶段练习
  ↓
进入第二阶段 →
```

## 核心知识点

### 1. Jenkins 核心概念
- Master/Agent 架构
- Job/Pipeline 的区别
- Workspace（工作空间）
- Build（构建）
- Plugin（插件）

### 2. Pipeline 类型
| 类型 | 语法 | 灵活性 | 适用场景 |
|------|------|--------|---------|
| 声明式 | declarative | 受限 | 标准流程，简单场景 |
| 脚本式 | scripted | 高度灵活 | 复杂逻辑，自定义需求 ✅ |

### 3. 基本操作
- 创建 Job
- 配置参数
- 执行构建
- 查看日志
- 管理工作空间

## 快速上手检查清单

完成以下任务，确保你已经掌握了本阶段内容：

- [ ] 理解 Jenkins 的作用和核心概念
- [ ] 在 Ubuntu 上成功安装 Jenkins（Tomcat 方式）
- [ ] 能够登录 Jenkins 并导航界面
- [ ] 创建并运行一个 Freestyle Job
- [ ] 创建并运行一个简单的脚本式 Pipeline
- [ ] 能够查看构建日志和工作空间
- [ ] 理解脚本式 Pipeline 的基本结构

## 阶段练习

### 练习 1：Hello Jenkins
创建一个脚本式 Pipeline，打印 "Hello Jenkins" 和当前日期。

<details>
<summary>查看答案</summary>

```groovy
node {
    stage('Hello') {
        echo 'Hello Jenkins!'
        sh 'date'
    }
}
```
</details>

### 练习 2：简单构建
创建一个 Pipeline，包含三个 stage：准备、构建、清理。

<details>
<summary>查看答案</summary>

```groovy
node {
    stage('Prepare') {
        echo 'Preparing...'
        sh 'pwd'
        sh 'ls -la'
    }
    
    stage('Build') {
        echo 'Building...'
        sh 'echo "Building project" > build.log'
    }
    
    stage('Cleanup') {
        echo 'Cleaning up...'
        sh 'rm -f build.log'
    }
}
```
</details>

### 练习 3：环境信息
创建一个 Pipeline，显示所有环境变量和系统信息。

<details>
<summary>查看答案</summary>

```groovy
node {
    stage('Environment Info') {
        echo 'Environment Variables:'
        sh 'env | sort'
        
        echo 'System Info:'
        sh 'uname -a'
        sh 'cat /etc/os-release'
        
        echo 'Disk Usage:'
        sh 'df -h'
    }
}
```
</details>

## 常见问题

### Q1: Tomcat 和 Jenkins 有什么关系？
A: Tomcat 是一个 Java Web 应用服务器，Jenkins 可以作为 WAR 包部署在 Tomcat 中运行。这是企业环境中常见的部署方式。

### Q2: 为什么要用脚本式 Pipeline 而不是声明式？
A: 脚本式 Pipeline 基于 Groovy，提供了更高的灵活性，可以实现复杂的逻辑、动态生成步骤、高度自定义流程，更适合复杂的企业场景。

### Q3: node 和 stage 是什么？
A: `node` 指定在哪个节点（机器）上执行，`stage` 是逻辑上的阶段划分，方便查看构建进度。

### Q4: Jenkins 的工作空间在哪里？
A: 默认在 `$JENKINS_HOME/workspace/<job-name>/`，每个 Job 有独立的工作空间。

## 下一步

完成本阶段后，你应该：
1. 有一个可用的 Jenkins 环境
2. 理解 Jenkins 的基本概念
3. 能够创建简单的 Pipeline

准备好后，进入 **[第二阶段：Groovy 基础 →](../02-groovy-fundamentals/README.md)**
