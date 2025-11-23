# Jenkins + Groovy 脚本式 Pipeline 完全教程

> 从零基础到精通 Jenkins 脚本式 Pipeline 和 Groovy，真实贴合工作场景

## 📚 课程简介

本教程专为需要在 Jenkins 中编写复杂脚本式 Pipeline 的工程师设计。课程涵盖从 Jenkins 基础到高级 Groovy 编程，以及在 Jenkinsfile 中嵌套 Shell 脚本的所有实战技能。

**适合人群：**
- 会 Python 和 Shell 基础，需要学习 Jenkins 和 Groovy
- 工作中需要编写复杂的脚本式 Jenkinsfile
- 需要高度自定义 Pipeline 结构
- 需要管理 Ubuntu + Tomcat 上的 Jenkins

## 🎯 学习目标

完成本课程后，你将能够：

✅ 熟练编写复杂的脚本式 Jenkinsfile  
✅ 掌握 Groovy 语法和在 Jenkins 中的应用  
✅ 在 Pipeline 中高效嵌套和管理 Shell 脚本  
✅ 调试和排查 Pipeline 问题  
✅ 管理和配置 Jenkins 系统（Ubuntu + Tomcat）  
✅ 实现并行执行、错误处理、参数化构建等高级特性  
✅ 编写可维护、可复用的 Pipeline 代码  

## 🗺️ 学习路线图

```
第一阶段：基础入门 (1-2周)
    ├─ Jenkins 核心概念
    ├─ 环境搭建 (Ubuntu + Tomcat)
    ├─ Groovy 基础语法
    └─ 第一个 Pipeline

第二阶段：脚本式 Pipeline 核心 (2-3周)
    ├─ node 和 stage
    ├─ 常用步骤 (sh, echo, checkout 等)
    ├─ 变量和环境变量
    └─ 条件判断和循环

第三阶段：Shell 集成与调试 (2-3周)
    ├─ 在 Pipeline 中嵌套 Shell
    ├─ 变量传递和数据交换
    ├─ 调试技巧和最佳实践
    └─ 错误处理

第四阶段：高级特性 (3-4周)
    ├─ 并行执行
    ├─ 共享库 (Shared Library)
    ├─ 参数化构建
    ├─ 动态生成 Pipeline
    └─ 构建后操作

第五阶段：Jenkins 管理 (1-2周)
    ├─ 系统配置
    ├─ 插件管理
    ├─ 安全和权限
    ├─ Tomcat 部署和维护
    └─ 备份和恢复

第六阶段：实战项目 (持续)
    ├─ 真实场景案例
    ├─ 最佳实践
    └─ 问题排查手册
```

## 📖 课程目录

### [第一阶段：基础入门](./01-basics/README.md)

1. **[Jenkins 是什么？](./01-basics/01-what-is-jenkins.md)**
   - Jenkins 核心概念
   - Pipeline 类型对比（声明式 vs 脚本式）
   - 为什么选择脚本式 Pipeline

2. **[环境搭建](./01-basics/02-environment-setup.md)**
   - Ubuntu 系统准备
   - Tomcat 安装和配置
   - Jenkins 安装（通过 Tomcat）
   - 初始化配置

3. **[Jenkins 基础操作](./01-basics/03-jenkins-basics.md)**
   - Web 界面导航
   - 创建第一个 Job
   - 理解构建历史和日志
   - 工作空间 (workspace) 概念

### [第二阶段：Groovy 基础](./02-groovy-fundamentals/README.md)

1. **[Groovy 快速入门](./02-groovy-fundamentals/01-groovy-quickstart.md)**
   - 从 Python 到 Groovy（对比学习）
   - 基本语法和数据类型
   - 变量声明和作用域
   - 字符串操作

2. **[Groovy 集合操作](./02-groovy-fundamentals/02-collections.md)**
   - List（列表）
   - Map（字典）
   - 遍历和操作
   - 实用方法

3. **[Groovy 函数和闭包](./02-groovy-fundamentals/03-functions-closures.md)**
   - 函数定义和调用
   - 闭包 (Closure) 概念
   - 闭包在 Pipeline 中的应用

4. **[Groovy 实战练习](./02-groovy-fundamentals/04-groovy-exercises.md)**
   - 练习题
   - 常见问题和技巧

### [第三阶段：脚本式 Pipeline 核心](./03-scripted-pipeline/README.md)

1. **[Pipeline 基本结构](./03-scripted-pipeline/01-basic-structure.md)**
   - node 节点
   - stage 阶段
   - step 步骤
   - 完整示例

2. **[常用 Pipeline 步骤](./03-scripted-pipeline/02-common-steps.md)**
   - echo - 输出信息
   - sh - 执行 Shell 命令
   - checkout - 代码检出
   - dir - 切换目录
   - writeFile / readFile - 文件操作

3. **[变量和环境变量](./03-scripted-pipeline/03-variables-env.md)**
   - 定义和使用变量
   - 环境变量
   - 参数传递
   - env 对象

4. **[控制流程](./03-scripted-pipeline/04-control-flow.md)**
   - if/else 条件判断
   - try/catch/finally 异常处理
   - for/while 循环
   - switch 语句

5. **[实战：构建一个简单的 CI Pipeline](./03-scripted-pipeline/05-first-ci-pipeline.md)**
   - 代码检出
   - 编译
   - 测试
   - 部署

### [第四阶段：Shell 集成与调试](./04-shell-integration/README.md)

1. **[在 Pipeline 中执行 Shell](./04-shell-integration/01-execute-shell.md)**
   - sh 步骤详解
   - 单行 vs 多行脚本
   - 返回值处理
   - 脚本模板

2. **[变量传递技巧](./04-shell-integration/02-variable-passing.md)**
   - Groovy 变量到 Shell
   - Shell 输出到 Groovy
   - 环境变量共享
   - 文件传递数据

3. **[复杂 Shell 脚本嵌套](./04-shell-integration/03-complex-shell.md)**
   - Here Document 语法
   - 转义和引号处理
   - 多脚本协作
   - 外部脚本调用

4. **[调试技巧](./04-shell-integration/04-debugging.md)**
   - 打印调试信息
   - 使用 set -x 追踪执行
   - 查看环境变量
   - 分段测试
   - Blue Ocean 可视化

5. **[错误处理最佳实践](./04-shell-integration/05-error-handling.md)**
   - 捕获 Shell 错误
   - 自定义错误处理
   - 失败重试机制
   - 通知和告警

### [第五阶段：高级特性](./05-advanced-topics/README.md)

1. **[并行执行](./05-advanced-topics/01-parallel-execution.md)**
   - parallel 语法
   - 并行策略
   - 资源管理
   - 实战案例

2. **[参数化构建](./05-advanced-topics/02-parameterized-builds.md)**
   - 定义参数
   - 使用参数
   - 动态参数
   - 最佳实践

3. **[共享库 (Shared Library)](./05-advanced-topics/03-shared-library.md)**
   - 什么是共享库
   - 创建共享库
   - 使用共享库
   - 代码复用

4. **[动态 Pipeline](./05-advanced-topics/04-dynamic-pipeline.md)**
   - 动态生成 stage
   - 读取配置文件
   - 条件执行
   - 矩阵构建

5. **[构建后操作](./05-advanced-topics/05-post-build.md)**
   - 发送通知
   - 归档产物
   - 清理工作空间
   - 集成外部系统

6. **[凭证管理](./05-advanced-topics/06-credentials.md)**
   - 凭证类型
   - 在 Pipeline 中使用凭证
   - 安全最佳实践

### [第六阶段：Jenkins 管理](./06-jenkins-administration/README.md)

1. **[系统配置](./06-jenkins-administration/01-system-configuration.md)**
   - 全局配置
   - 节点管理
   - 工具配置
   - 系统信息

2. **[插件管理](./06-jenkins-administration/02-plugin-management.md)**
   - 安装插件
   - 更新插件
   - 必备插件推荐
   - 插件故障排查

3. **[Tomcat 部署和维护](./06-jenkins-administration/03-tomcat-deployment.md)**
   - Tomcat 配置优化
   - Jenkins WAR 部署
   - 内存和性能调优
   - 日志管理

4. **[安全和权限](./06-jenkins-administration/04-security.md)**
   - 用户和角色管理
   - 基于角色的访问控制
   - LDAP 集成
   - 审计日志

5. **[备份和恢复](./06-jenkins-administration/05-backup-restore.md)**
   - 备份策略
   - 关键目录和文件
   - 恢复步骤
   - 灾难恢复计划

6. **[性能优化](./06-jenkins-administration/06-performance-tuning.md)**
   - 构建性能优化
   - 系统资源监控
   - 常见性能问题
   - 最佳实践

7. **[故障排查](./06-jenkins-administration/07-troubleshooting.md)**
   - 常见问题和解决方案
   - 日志分析
   - 诊断工具
   - 问题排查流程

### [第七阶段：实战项目](./07-real-world-projects/README.md)

1. **[项目 1：Java Web 应用 CI/CD](./07-real-world-projects/01-java-web-cicd.md)**
   - Maven 构建
   - 单元测试
   - Docker 打包
   - 部署到 Tomcat

2. **[项目 2：多环境部署 Pipeline](./07-real-world-projects/02-multi-env-deployment.md)**
   - 开发/测试/生产环境
   - 环境配置管理
   - 审批流程
   - 回滚机制

3. **[项目 3：微服务构建 Pipeline](./07-real-world-projects/03-microservices-pipeline.md)**
   - 多仓库管理
   - 服务依赖处理
   - 并行构建
   - 服务编排

4. **[项目 4：自动化测试集成](./07-real-world-projects/04-automated-testing.md)**
   - 单元测试
   - 集成测试
   - 性能测试
   - 测试报告

5. **[项目 5：复杂 Shell 脚本集成](./07-real-world-projects/05-complex-shell-integration.md)**
   - 数据库迁移脚本
   - 系统监控脚本
   - 批量操作脚本
   - 最佳实践

## 🛠️ 辅助资源

### [图表和示意图](./diagrams/README.md)
- Pipeline 执行流程图
- Jenkins 架构图
- Groovy 对象模型
- Shell 集成模式

### [练习题库](./exercises/README.md)
- 按难度分级的练习题
- 真实场景模拟
- 答案和详解

### [模板库](./templates/README.md)
- 常用 Jenkinsfile 模板
- Shell 脚本模板
- 配置文件模板
- 最佳实践示例

## 🎓 学习建议

1. **循序渐进**：按照课程顺序学习，每个阶段都要动手实践
2. **多做笔记**：记录重点和遇到的问题
3. **实践为主**：每学完一个章节，立即在 Jenkins 中实践
4. **查看日志**：养成看完整日志的习惯，理解执行过程
5. **调试技巧**：掌握各种调试方法，遇到问题不要慌
6. **代码复用**：建立自己的代码片段库
7. **持续学习**：关注 Jenkins 和 Groovy 的更新

## 📊 预估学习时间

- **快速上手**：1-2 周（能写简单 Pipeline）
- **熟练使用**：1-2 月（能处理大部分工作场景）
- **精通掌握**：3-6 月（能设计复杂架构，解决各种问题）

## 🔧 调试工具和技巧速查

| 工具/技巧 | 用途 | 使用场景 |
|---------|------|---------|
| `echo` | 打印变量和信息 | 追踪执行流程 |
| `set -x` | Shell 脚本追踪 | 查看每条命令执行 |
| `env` | 查看环境变量 | 排查环境问题 |
| Blue Ocean | 可视化 Pipeline | 直观看到执行流程 |
| Replay | 重新执行并修改 | 快速测试修改 |
| Pipeline Syntax | 生成步骤代码 | 学习和参考 |
| Script Console | 执行 Groovy 脚本 | 调试和管理 |

## 📝 快速参考

### 最常用的 Pipeline 步骤

```groovy
// 节点和阶段
node('label') { }
stage('name') { }

// 输出和 Shell
echo "message"
sh "command"
sh returnStdout: true, script: "command"

// 环境变量
env.VAR_NAME
withEnv(['VAR=value']) { }

// 文件操作
writeFile file: 'file.txt', text: 'content'
def content = readFile 'file.txt'

// 目录操作
dir('path') { }

// 错误处理
try { } catch (e) { } finally { }

// 并行执行
parallel (
    'job1': { },
    'job2': { }
)
```

### 常用 Groovy 语法

```groovy
// 变量
def var = "value"
String str = "text"

// 列表
def list = [1, 2, 3]
list.each { item -> println item }

// 映射
def map = [key: 'value']
map.each { k, v -> println "${k}=${v}" }

// 函数
def myFunc(param) {
    return param * 2
}

// 闭包
def closure = { param ->
    println param
}
```

## 🆘 获取帮助

- Jenkins 官方文档：https://www.jenkins.io/doc/
- Groovy 官方文档：https://groovy-lang.org/documentation.html
- Pipeline 步骤参考：https://www.jenkins.io/doc/pipeline/steps/
- 社区支持：https://community.jenkins.io/

## 📅 更新日志

- 2025-10-25: 创建初始课程框架

---

**开始学习：** [第一阶段：基础入门 →](./01-basics/README.md)
