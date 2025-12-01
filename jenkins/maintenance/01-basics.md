# 第 1 章：Jenkins 与 CI/CD 基础概念详解

本章旨在为运维人员提供 Jenkins 的核心概念图谱。理解这些概念是进行故障排查和系统维护的前提。

## 1. Jenkins 是什么？

Jenkins 是一个开源的自动化服务器，基于 Java 开发。它主要用于：
- **持续集成 (CI)**：频繁地将代码集成到主干，自动触发构建和测试，尽早发现错误。
- **持续交付/部署 (CD)**：自动化将软件发布到各种环境（测试、预发、生产）。
- **任务调度**：执行定时任务、运维脚本等。

在你们的环境中，Jenkins 不仅仅是一个运行脚本的工具，更是一个**调度中心**，负责管理计算资源（节点/容器）并协调复杂的构建流程。

## 2. 核心架构组件

### 2.1 Master (Controller)
Jenkins 的大脑。在你们的架构中，Master 运行在 Tomcat 容器中。
- **职责**：
  - 处理 HTTP 请求（Web UI）。
  - 存储配置（Jobs, Nodes, Users）。
  - 调度构建任务到节点（Agent）。
  - 记录构建结果和日志。
  - 管理插件。
- **关键路径**：`$JENKINS_HOME`。这是 Master 的心脏，所有数据都在这里。
- **性能瓶颈**：Master 是单点的（即使有多个 Master，每个 Master 也是独立的单点）。过多的构建历史、过大的日志、过多的并发任务都会拖慢 Master。

### 2.2 Node (Agent / Slave)
Jenkins 的手脚。实际执行构建任务的地方。
- **静态节点 (Static Node)**：
  - 长期存在的物理机或虚拟机。
  - 通过 SSH 连接。
  - 在你们的环境中，静态节点作为“宿主机”，用于启动 Docker 容器。
- **动态节点 (Dynamic Agent)**：
  - 按需创建，用完即毁。
  - 在你们的环境中，表现为在静态节点上启动的 Docker 容器。
- **Executor (执行器)**：
  - Node 上的并发槽位。一个 Node 可以有多个 Executor。
  - 例如，如果一个静态节点有 4 个 Executor，它最多可以同时运行 4 个 Jenkins Job（或者 4 个 Pipeline 的 stage）。

### 2.3 Job (Project / Item)
Jenkins 中的任务单元。
- **Freestyle Project**：老式的配置方式，通过 UI 点击配置。不推荐用于复杂流程。
- **Pipeline Project**：现代化的配置方式，通过代码（Jenkinsfile）定义流程。这是你们团队的主流。

## 3. Pipeline 详解

Pipeline 是 Jenkins 的核心，它将构建过程定义为代码。

### 3.1 Scripted Pipeline (脚本式)
你们团队主要使用的模式。
- **基于 Groovy**：完全遵循 Groovy 语法，非常灵活，像写程序一样写流水线。
- **结构**：
  ```groovy
  node('static-node-label') { // 分配节点
      stage('Checkout') {
          checkout scm
      }
      stage('Build') {
          // 逻辑控制
          if (env.BRANCH_NAME == 'main') {
              sh './build.sh'
          }
      }
  }
  ```
- **优点**：极高的灵活性，可以编写复杂的逻辑（循环、异常处理、动态变量）。
- **缺点**：语法门槛高，容易写出复杂的“面条代码”，非结构化，可视化效果不如声明式。

### 3.2 Declarative Pipeline (声明式)
- **结构化**：使用 `pipeline { ... }` 块包裹。
- **语法严格**：只能使用预定义的指令（agent, stages, steps）。
- **结构**：
  ```groovy
  pipeline {
      agent any
      stages {
          stage('Build') {
              steps {
                  sh './build.sh'
              }
          }
      }
  }
  ```
- **对比**：脚本式是“命令式编程”（告诉 Jenkins 怎么做），声明式是“声明式编程”（告诉 Jenkins 要什么）。

## 4. 关键术语与机制

### 4.1 Workspace (工作空间)
- **定义**：Jenkins 在 Node 上为每个 Job 分配的文件目录。
- **路径**：通常位于 `~/.jenkins/workspace/<job-name>`。
- **重要性**：代码检出、编译生成的文件都在这里。
- **维护**：Workspace 不会自动清理（除非配置了策略）。磁盘空间满通常是因为 Workspace 堆积。
- **并发问题**：如果多个构建并发运行且使用了同一个 Workspace，会发生文件冲突。Jenkins 通常会通过 `@2`, `@3` 后缀来隔离并发构建的 Workspace。

### 4.2 Build (构建)
- Job 的一次执行记录。
- 包含：控制台日志 (Console Output)、构建产物 (Artifacts)、测试报告、构建状态 (Success, Failure, Unstable, Aborted)。

### 4.3 Plugin (插件)
- Jenkins 的灵魂。几乎所有功能（Git, Docker, Pipeline, SSH, Email）都由插件提供。
- **依赖地狱**：插件之间有复杂的版本依赖关系。升级插件是运维的高风险操作。

### 4.4 Credentials (凭据)
- 安全存储敏感信息（密码、SSH Key、Token）。
- **Scope**：System（仅管理员可见）、Global（所有 Job 可用）。
- **ID**：在 Pipeline 中通过 ID 引用凭据，避免明文硬编码。

### 4.5 Downstream / Upstream (下游 / 上游)
- **Upstream**：触发当前 Job 的 Job。
- **Downstream**：被当前 Job 触发的 Job。
- 这种链式关系构成了传统的构建链，但在 Pipeline 时代，通常在一个 Pipeline 内完成所有步骤。

## 5. 你们的特殊架构概念

### 5.1 JNLP (Java Network Launch Protocol)
- **传统用途**：Java Web Start。
- **Jenkins 用途**：Agent 与 Master 通信的一种协议（基于 TCP）。
- **工作流**：
  1. Master 开启一个专用端口（默认 50000，可配置）。
  2. Agent 启动（运行 `agent.jar`）。
  3. Agent 主动连接 Master 的 JNLP 端口。
  4. 建立连接后，Master 通过此通道发送指令，Agent 执行并返回日志。
- **在容器中的应用**：你们的容器启动后，内部运行 `agent.jar` 连接回 Master。这被称为“Inbound Agent”。

### 5.2 Docker in Docker (DinD) vs Docker outside of Docker (DooD)
- **DooD (你们可能在用的)**：在容器内挂载宿主机的 `/var/run/docker.sock`。
  - 效果：容器内执行 `docker` 命令，实际是操作宿主机的 Docker Daemon。
  - 优点：不需要特权模式，利用宿主机缓存。
  - 缺点：容器内创建的文件，在宿主机上可能属于 root，导致清理困难（权限问题）。
- **DinD**：容器内运行一个独立的 Docker Daemon。
  - 需要 `--privileged` 权限，安全性较差，通常不推荐。

### 5.3 Master 共享静态节点
- **隔离性**：多个 Master 连接同一个静态节点。
- **风险**：
  - **端口冲突**：如果两个 Master 调度的任务都试图绑定同一个宿主机端口。
  - **资源争抢**：CPU/内存无隔离。
  - **文件冲突**：必须确保每个 Master 使用不同的 `Remote Root Directory`（例如 `/home/jenkins_m1` vs `/home/jenkins_m2`）。

## 6. 常用环境变量 (Environment Variables)

在 Pipeline 中经常使用的全局变量，运维排查时也需要关注：

- `BUILD_NUMBER`: 当前构建号。
- `JOB_NAME`: 项目名称。
- `WORKSPACE`: 当前工作目录的绝对路径。
- `JENKINS_URL`: Jenkins 的完整 URL。
- `NODE_NAME`: 运行当前构建的节点名称。
- `GIT_COMMIT`: 当前检出的 Git commit hash。
- `BRANCH_NAME`: 当前分支名（多分支流水线中）。

## 7. 总结

理解了上述概念，你就理解了 Jenkins 的“骨架”。
- **Master** 是大脑，存数据、发指令。
- **Node** 是肌肉，干脏活累活。
- **Pipeline** 是神经，传导逻辑。
- **Workspace** 是工作台，堆放物料。

下一章，我们将深入剖析你们具体的**Tomcat + 多 Master + 静态节点 + 容器**架构，并揭示其中的运维细节。
