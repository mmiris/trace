# Jenkins 运维与排障手册 (Jenkins Maintenance & Troubleshooting Manual)

**版本**: 1.0
**日期**: 2025-11-25
**适用架构**: Tomcat + 多 Master + 共享静态节点 + Docker 容器化执行

---

## 目录

1.  [概述：为什么需要这本手册](#概述)
2.  [第 1 章：Jenkins 与 CI/CD 基础概念详解](#第-1-章jenkins-与-cicd-基础概念详解)
3.  [第 2 章：架构与部署详解](#第-2-章架构与部署详解tomcat--多-master--静态节点--容器)
4.  [第 3 章：运维所需的 Linux 基础与常用命令](#第-3-章运维所需的-linux-基础与常用命令)
5.  [第 4 章：Jenkins 日常维护与操作详解](#第-4-章jenkins-日常维护与操作详解)
6.  [第 5 章：常见问题、错误与排查步骤详解](#第-5-章常见问题错误与排查步骤详解)
7.  [第 6 章：附录与实用脚本库](#第-6-章附录与实用脚本库)

---

# 概述：为什么需要这本手册

目标读者：对 Jenkins 架构负责的运维或 CI 工程师，尤其是维护由 Tomcat 托管的 Jenkins、多个 master 共享静态节点，并通过容器（JNLP agent）执行作业的团队成员。

本手册目标：

- 讲清楚 Jenkins 与相关组件的基础概念，让不会运维的同事可以上手日常维护。
- 提供可执行的排障步骤和常用命令，覆盖常见问题与修复路径。
- 给出备份/恢复和升级的安全流程，减少升级风险。
- 附录提供实用脚本与 Jenkinsfile 示例，便于复制使用。

使用建议：

- 逐章阅读：先查概念，再看架构与 Linux 基础，最后是具体维护与排查章节。
- 实践驱动：在测试环境（非生产）尝试命令和操作，确认无误后再在生产执行。

安全注意：

- 涉及凭据与密钥的操作要在受控环境执行，避免在公共频道暴露密码或私钥。

---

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

---

# 第 2 章：架构与部署详解（Tomcat + 多 Master + 静态节点 + 容器）

本章深入剖析你们团队的 Jenkins 架构。理解这套架构的数据流和控制流，是解决“为什么任务卡住”或“为什么连接失败”的关键。

## 1. 整体架构图

你们的架构是一个典型的**混合型架构**：Master 集中管理，静态节点作为资源池，容器作为实际执行环境。

```mermaid
graph TB
    subgraph "Master Zone (Tomcat Cluster)"
        M1[Jenkins Master 1<br/>(Tomcat A)]
        M2[Jenkins Master 2<br/>(Tomcat B)]
    end

    subgraph "Static Node Zone (Physical/VM)"
        N1[Static Node 1<br/>(Docker Host)]
        N2[Static Node 2<br/>(Docker Host)]
    end

    subgraph "Execution Zone (Containers)"
        C1[Job Container 1]
        C2[Job Container 2]
    end

    %% Connections
    M1 -- "1. SSH (Port 22)" --> N1
    M2 -- "1. SSH (Port 22)" --> N2
    
    N1 -- "2. docker run" --> C1
    N2 -- "2. docker run" --> C2
    
    C1 -- "3. JNLP (Port 50000)" --> M1
    C2 -- "3. JNLP (Port 50000)" --> M2
```

### 流程解析
1.  **调度 (SSH)**: Master 通过 SSH 连接到静态节点。
2.  **启动 (Docker)**: Master 指挥静态节点执行 `docker run` 启动一个容器。
3.  **回连 (JNLP)**: 容器启动后，内部的 `agent.jar` 通过 JNLP 协议（TCP）反向连接回 Master 的 50000 端口。
4.  **执行**: 连接建立后，Master 将构建指令发送给容器内的 Agent 执行。

## 2. 组件详解与维护要点

### 2.1 Jenkins Master on Tomcat

你们的 Jenkins 是作为 Web 应用（WAR 包）部署在 Tomcat 容器中的。

*   **部署路径**: 通常位于 Tomcat 的 `webapps/ROOT` 或 `webapps/jenkins`。
*   **JENKINS_HOME**: 即使部署在 Tomcat，Jenkins 的数据依然存储在文件系统上。通常通过环境变量 `JENKINS_HOME` 指定，或者默认为 `~/.jenkins`。
    *   *维护重点*: 确认每个 Tomcat 实例对应的 `JENKINS_HOME` 是独立的，绝对不能多个 Master 共享同一个 `JENKINS_HOME`。
*   **JVM 设置**: Tomcat 的 `setenv.sh` 或 `catalina.sh` 中配置了 JVM 参数。
    *   *常见问题*: `java.lang.OutOfMemoryError: Java heap space`。
    *   *建议*: 生产环境 Master 堆内存建议 4GB 起步（`-Xmx4g`）。
*   **URI Encoding**: Tomcat 默认字符集可能导致中文 Job 名称乱码。
    *   *检查*: `server.xml` 中的 Connector 配置应包含 `URIEncoding="UTF-8"`。

### 2.2 多 Master 共享静态节点

这是你们架构中最复杂的部分。多个 Master 同时使用同一台机器作为 Agent。

*   **工作目录隔离**:
    *   Master 1 连接 Node A 时，配置 Remote Root Directory 为 `/home/jenkins_m1/agent`。
    *   Master 2 连接 Node A 时，配置 Remote Root Directory 为 `/home/jenkins_m2/agent`。
    *   *风险*: 如果配置错误，两个 Master 会争抢同一个目录，导致 workspace 锁死或文件被意外删除。
*   **资源竞争**:
    *   Node A 的 CPU 和内存是共享的。如果 Master 1 调度了 10 个重型任务，Master 2 的任务也会变慢。
    *   *监控*: 需要在静态节点上安装监控（如 Node Exporter），关注整体负载。

### 2.3 容器化执行环境 (The Container Workflow)

任务不是直接在静态节点上跑，而是在容器里跑。

*   **镜像 (Image)**: 包含了构建所需的工具（Maven, Node.js, Python 等）。
*   **挂载 (Volume Mounts)**:
    *   **Workspace**: 通常会将静态节点的一个目录挂载到容器内，以便持久化或缓存。
    *   **Docker Socket**: `/var/run/docker.sock` 挂载进去，以便容器内可以执行 docker 命令（DooD 模式）。
    *   **Maven/Gradle Cache**: 挂载 `~/.m2` 或 `~/.gradle` 以加速构建。
*   **网络 (Networking)**:
    *   容器必须能访问 Master 的 IP 和 JNLP 端口。
    *   *常见故障*: 容器网络是隔离的，如果 Master 的防火墙只允许静态节点 IP 访问，而容器出来的 IP 是 NAT 后的或者网段不同，连接就会失败。

## 3. 关键网络端口

| 源 (Source) | 目的 (Destination) | 端口 (Port) | 协议 | 用途 |
| :--- | :--- | :--- | :--- | :--- |
| 用户浏览器 | Master (Tomcat) | 8080 (默认) | HTTP | 访问 Jenkins UI |
| Master | 静态节点 | 22 | SSH | Master 管理节点、启动命令 |
| 容器 (Agent) | Master | 50000 (默认) | TCP | JNLP Agent 回连 Master |
| 静态节点 | Docker Registry | 443/80 | HTTPs | 拉取 Docker 镜像 |

## 4. 常见故障模式 (Failure Modes)

### 4.1 "Jenkins doesn't know the container is running"
*   **现象**: Master 显示任务在等待节点，或者日志显示 "Waiting for agent to connect..."。
*   **原因**: 容器启动了，但 JNLP 连不上 Master。
*   **排查**:
    1.  登录静态节点，`docker ps` 看容器是否活着。
    2.  如果活着，`docker logs <container_id>` 看 agent 日志。通常会看到 `Connection refused` 或 `Unknown host`。
    3.  检查 Master 的 50000 端口是否对容器网络开放。

### 4.2 "No space left on device"
*   **现象**: 构建失败，提示磁盘满。
*   **原因**:
    1.  静态节点磁盘满了（Docker 镜像、容器日志、未清理的 Workspace）。
    2.  Master 磁盘满了（构建日志、构建产物）。
*   **排查**: `df -h` 和 `docker system df`。

### 4.3 "Zombie Containers"
*   **现象**: 任务已经结束或被中止，但静态节点上还有残留的容器在运行。
*   **原因**: Jenkins 强行中断任务时，未能成功发送 kill 信号给 Docker，或者 Docker 没响应。
*   **解决**: 需要定期清理脚本（将在后续章节提供）。

## 5. 维护清单

针对此架构，日常维护需要关注：
1.  **Tomcat 日志**: `catalina.out` (关注 OOM, 插件报错)。
2.  **静态节点负载**: CPU, 内存, 磁盘 IO。
3.  **Docker 清理**: 定期 `docker system prune` 防止磁盘爆满。
4.  **Master 磁盘**: 定期清理旧的构建历史 (`$JENKINS_HOME/jobs/.../builds`)。

---

# 第 3 章：运维所需的 Linux 基础与常用命令

本章不是通用的 Linux 教程，而是专门为维护 Jenkins 编写的“生存指南”。掌握这些命令，你就能应对 90% 的日常运维和排障工作。

## 1. 用户与权限管理 (User & Permissions)

Jenkins 经常因为权限问题（Permission Denied）而构建失败。

### 1.1 核心概念
*   **User (用户)**: 进程的执行身份。Jenkins Master 通常以 `tomcat` 或 `jenkins` 用户运行。
*   **Group (组)**: 用户的集合。
*   **Permission (权限)**: 读 (r=4), 写 (w=2), 执行 (x=1)。

### 1.2 常用命令
*   `id <username>`: 查看用户所属的组（UID/GID）。
    *   *场景*: 检查 Jenkins 用户是否在 `docker` 组里（如果在静态节点上直接运行 docker 命令）。
*   `ls -l <path>`: 查看文件/目录的详细权限。
    *   输出示例: `drwxr-xr-x 2 jenkins jenkins 4096 ...`
    *   解读: `d` (目录), `rwx` (所有者权限), `r-x` (组权限), `r-x` (其他人权限)。
*   `chown -R <user>:<group> <path>`: 修改目录所有者。
    *   *场景*: 修复 Workspace 权限。`chown -R jenkins:jenkins /home/jenkins/workspace`
*   `chmod -R <mode> <path>`: 修改权限模式。
    *   *场景*: 给脚本加执行权限。`chmod +x build.sh`
    *   *场景*: 赋予完全控制权（慎用）。`chmod 777 <path>`

## 2. 进程管理 (Process Management)

当 Jenkins 卡死或 Tomcat 无响应时，你需要操作进程。

### 2.1 查看进程
*   `ps aux | grep java`: 查看所有 Java 进程。
    *   *关键指标*: PID (进程ID), USER (运行用户), %CPU, %MEM。
*   `top` 或 `htop`: 实时监控系统资源。
    *   按 `M` 键按内存排序，按 `P` 键按 CPU 排序。
    *   *场景*: 找出哪个构建任务（Java 进程）吃光了 CPU。

### 2.2 结束进程
*   `kill <PID>`: 发送 TERM 信号（优雅退出）。
*   `kill -9 <PID>`: 发送 KILL 信号（强制杀死）。
    *   *场景*: Tomcat 停不下来时，直接 `kill -9`。

### 2.3 服务管理 (Systemd)
如果你们的 Tomcat 是通过 systemd 管理的（推荐）：
*   `systemctl status tomcat`: 查看状态和最近日志。
*   `systemctl start tomcat`: 启动。
*   `systemctl stop tomcat`: 停止。
*   `systemctl restart tomcat`: 重启。
*   `journalctl -u tomcat -f`: 实时查看 Tomcat 的标准输出日志。

## 3. 磁盘与文件系统 (Disk & Filesystem)

“磁盘满了”是 Jenkins 最常见的死法。

### 3.1 检查空间
*   `df -h`: 查看磁盘分区使用率。
    *   *关注*: `/` (根分区) 和挂载数据盘的目录。
*   `du -sh * | sort -hr`: 查看当前目录下各个子目录的大小（排序）。
    *   *场景*: 进入 `$JENKINS_HOME`，运行此命令，找出哪个 Job 占用了最多空间。

### 3.2 清理文件
*   `rm -rf <path>`: 递归强制删除（**极其危险，请三思**）。
*   *安全清理策略*:
    *   清理 Docker: `docker system prune -a -f` (删除未运行的容器、未使用的镜像、网络)。
    *   清理 Jenkins 构建历史: 在 Jenkins UI 中配置“丢弃旧的构建”。

## 4. 网络排查 (Networking)

当 Agent 连不上 Master，或 Web UI 打不开时。

### 4.1 检查端口
*   `netstat -tlnp` 或 `ss -tlnp`: 查看本机监听的端口。
    *   *场景*: 确认 Tomcat 是否在监听 8080，Jenkins 是否在监听 50000。
*   `lsof -i :8080`: 查看谁占用了 8080 端口。

### 4.2 连通性测试
*   `ping <host>`: 测试 IP 是否可达（ICMP）。
*   `telnet <host> <port>` 或 `nc -vz <host> <port>`: 测试 TCP 端口是否通。
    *   *场景*: 在静态节点上运行 `nc -vz master-ip 50000`。如果显示 `Connection refused`，说明 Master 没监听或防火墙挡住了。如果 `Timed out`，通常是防火墙或网络不通。
*   `curl -v http://<host>:8080`: 模拟 HTTP 请求。
    *   *场景*: 在命令行测试 Jenkins UI 是否响应。

## 5. 日志查看 (Log Analysis)

日志是排错的唯一线索。

### 5.1 常用命令
*   `tail -f <file>`: 实时跟踪文件末尾的更新。
    *   *场景*: `tail -f /var/log/tomcat/catalina.out` 看着日志启动 Tomcat。
*   `grep "ERROR" <file>`: 搜索包含 ERROR 的行。
    *   `grep -C 5 "ERROR" <file>`: 显示匹配行及其前后 5 行（Context）。
*   `less <file>`: 分页查看大文件。
    *   按 `G` 到末尾，按 `g` 到开头，按 `/` 搜索。

### 5.2 关键日志位置
*   **Tomcat/System Log**: `/var/log/tomcat/catalina.out` 或 `/var/log/messages`。
*   **Jenkins Master Log**: `$JENKINS_HOME/logs/` (如果配置了日志记录器)。
*   **Agent Log**: 在静态节点上，通常在 agent 启动命令的输出重定向文件中，或者在容器内的 stdout。

## 6. SSH 技巧 (SSH Tricks)

你们的架构依赖 SSH 连接静态节点。

*   **免密登录**:
    *   虽然你们使用用户名/密码，但推荐使用 SSH Key。
    *   `ssh-keygen -t rsa`: 生成密钥对。
    *   `ssh-copy-id user@host`: 将公钥复制到远程主机。
*   **调试 SSH**:
    *   `ssh -v user@host`: 详细模式，显示连接过程中的每一步（排查认证失败神器）。
*   **远程执行**:
    *   `ssh user@host "command"`: 在远程执行命令并返回结果。
    *   *场景*: `ssh jenkins@static-node "docker ps"` 快速检查节点状态。

## 7. 常用运维脚本片段

### 7.1 批量检查节点磁盘
```bash
#!/bin/bash
NODES=("node1" "node2" "node3")
for node in "${NODES[@]}"; do
    echo "Checking $node..."
    ssh jenkins@$node "df -h /"
done
```

### 7.2 查找大文件
```bash
# 在当前目录下查找大于 100M 的文件
find . -type f -size +100M -exec ls -lh {} \;
```

---

# 第 4 章：Jenkins 日常维护与操作详解

本章详细介绍 Jenkins 管理员必须掌握的核心维护技能。Jenkins 不是“安装后不管”的软件，它需要定期的呵护才能保持稳定。

## 1. 备份与恢复 (Backup & Restore)

**黄金法则**：没有备份，就不要做任何升级或配置变更。

### 1.1 备份什么？
Jenkins 的所有状态都存储在 `$JENKINS_HOME` 目录下。
*   **核心配置**: `config.xml` (主配置), `*.xml` (其他全局配置)。
*   **任务配置**: `jobs/<job_name>/config.xml`。
*   **用户数据**: `users/`。
*   **插件**: `plugins/` (虽然可以重新下载，但备份能保证版本一致)。
*   **凭据**: `credentials.xml` 和 `secrets/` (丢失 `secrets` 目录会导致所有加密凭据无法解密！)。
*   **构建历史**: `jobs/<job_name>/builds/` (通常体积巨大，可选择性备份)。

### 1.2 备份策略
由于你们使用 Tomcat 部署，Jenkins 只是一个 WAR 包，数据与程序是分离的。

#### 方案 A：冷备份（最安全，需停机）
适用于月度维护或重大升级前。
```bash
# 1. 停止 Tomcat
sudo systemctl stop tomcat

# 2. 打包 JENKINS_HOME (排除构建历史以减小体积)
# 假设 JENKINS_HOME 为 /var/lib/jenkins
tar --exclude='jobs/*/builds/*' \
    --exclude='jobs/*/workspace' \
    -czf /backup/jenkins_config_$(date +%F).tar.gz \
    -C /var/lib/jenkins .

# 3. 启动 Tomcat
sudo systemctl start tomcat
```

#### 方案 B：热备份（使用 ThinBackup 插件）
推荐安装 **ThinBackup** 插件。
*   **配置**: `Manage Jenkins` -> `ThinBackup` -> `Settings`。
*   **设置**:
    *   Backup directory: `/backup/jenkins` (确保 jenkins 用户有写权限)。
    *   Backup schedule: `0 2 * * *` (每天凌晨 2 点)。
    *   Check "Backup build results" (如果磁盘够大)。
    *   Check "Backup 'next build number'" (防止构建号回退)。

### 1.3 恢复流程
1.  **停止服务**: `sudo systemctl stop tomcat`。
2.  **清理旧数据**: `rm -rf $JENKINS_HOME/*` (建议先 mv 备份)。
3.  **解压备份**: `tar -xzf /backup/jenkins_config_xxxx.tar.gz -C $JENKINS_HOME`。
4.  **修复权限**: `chown -R jenkins:jenkins $JENKINS_HOME` (**这一步至关重要**)。
5.  **启动服务**: `sudo systemctl start tomcat`。

## 2. 升级流程 (Upgrade Procedure)

Jenkins 社区发布非常频繁（LTS 版本通常每月一个小版本）。

### 2.1 升级前的准备
1.  **阅读 Changelog**: 重点关注 "Security Fixes" 和 "Breaking Changes"。
2.  **检查插件兼容性**: 在 `Manage Jenkins` -> `Manage Plugins` 页面，如果有红色警告提示插件与新版本不兼容，先解决插件问题。
3.  **全量备份**: 执行上述的冷备份。

### 2.2 WAR 包升级步骤 (Tomcat 环境)
1.  **下载新版 WAR**:
    ```bash
    wget https://get.jenkins.io/war-stable/latest/jenkins.war
    ```
2.  **停止 Tomcat**:
    ```bash
    sudo systemctl stop tomcat
    ```
3.  **替换 WAR 包**:
    ```bash
    # 备份旧 WAR
    mv /usr/local/tomcat/webapps/jenkins.war /usr/local/tomcat/webapps/jenkins.war.bak
    
    # 移除解压目录 (Tomcat 会自动重新解压)
    rm -rf /usr/local/tomcat/webapps/jenkins
    
    # 放置新 WAR
    cp ./jenkins.war /usr/local/tomcat/webapps/
    ```
4.  **启动 Tomcat**:
    ```bash
    sudo systemctl start tomcat
    ```
5.  **验证**: 观察 `catalina.out` 日志，直到看到 `Jenkins is fully up and running`。

## 3. 插件管理 (Plugin Management)

插件是 Jenkins 的双刃剑：提供了功能，也带来了不稳定性。

### 3.1 安装原则
*   **最小化原则**: 不需要用的插件不要装。
*   **LTS 原则**: 尽量使用社区维护活跃的插件，避免使用多年未更新的插件。

### 3.2 插件升级
*   **不要点击 "Select All"**: 永远不要一次性升级所有插件。
*   **分批升级**: 每次只升级 3-5 个插件，优先升级核心插件（如 Git, Pipeline, Credentials）。
*   **依赖关系**: Jenkins 会自动处理依赖，但有时会失败。如果升级后启动失败，检查日志中的 `DependencyError`。

### 3.3 纠错：插件导致无法启动
如果安装了坏插件导致 Jenkins 启动崩溃：
1.  进入 `$JENKINS_HOME/plugins`。
2.  找到对应插件的 `.jpi` 文件和目录。
3.  创建一个空文件 `<plugin-name>.jpi.disabled`。
4.  重启 Jenkins。

## 4. 凭据管理 (Credentials)

### 4.1 安全最佳实践
*   **Scope**: 尽量使用 "System" 级别存储仅供 Master 使用的凭据，使用 "Global" 存储 Job 需要的凭据。
*   **Masking**: Jenkins 会自动在日志中将凭据内容替换为 `****`。但不要试图通过 `echo` 打印凭据变量来调试，Jenkins 可能会漏掉某些变体。
*   **定期轮换**: 配合公司安全策略，定期更新 SSH Key 和 Token。

### 4.2 在 Pipeline 中使用
```groovy
// 错误做法：硬编码
sh 'docker login -u myuser -p mypassword'

// 正确做法：withCredentials
withCredentials([usernamePassword(credentialsId: 'docker-hub-creds', usernameVariable: 'USER', passwordVariable: 'PASS')]) {
    sh 'docker login -u $USER -p $PASS'
}
```

## 5. 磁盘清理与垃圾回收 (Housekeeping)

### 5.1 自动丢弃旧构建
每个 Job 都应该配置 "Discard old builds"（丢弃旧构建）。
*   **策略**: 保留最近 10-20 个构建，或保留最近 7 天的构建。
*   **Pipeline 写法**:
    ```groovy
    options {
        buildDiscarder(logRotator(numToKeepStr: '20'))
    }
    ```

### 5.2 Workspace 清理
Workspace 不会自动清理，会无限增长。
*   **Pipeline 结束时清理**:
    ```groovy
    post {
        always {
            cleanWs() // 需要 Workspace Cleanup Plugin
        }
    }
    ```
*   **定期清理脚本**: 见第 3 章的运维脚本。

## 6. 安全加固 (Security Hardening)

*   **禁止匿名访问**: 确保 `Configure Global Security` 中，`Authorization` 策略不是 "Anyone can do anything"。
*   **Agent 到 Master 的安全**: 确保 JNLP 端口（50000）不暴露给公网，只允许内网 Agent 连接。
*   **脚本审批 (Script Approval)**: 非管理员用户编写的 Groovy 脚本（如在 Pipeline 中使用 `new File()`）需要管理员在 `Manage Jenkins` -> `In-process Script Approval` 中批准。不要盲目批准！

---

# 第 5 章：常见问题、错误与排查步骤详解

本章是本手册的“急救箱”。当生产环境出问题时，请直接查阅对应的小节。

## 1. 排查总则 (The Troubleshooting Loop)

遇到任何问题，请遵循以下循环：
1.  **现象 (Symptom)**: 到底哪里坏了？是 UI 打不开，还是构建红了？
2.  **范围 (Scope)**: 是所有 Job 都挂了，还是只有这一个？是所有节点都离线，还是只有 Node A？
3.  **日志 (Logs)**: 永远先看日志！(Tomcat 日志, Jenkins 系统日志, Agent 日志, 构建控制台日志)。
4.  **假设 (Hypothesis)**: "可能是磁盘满了"。
5.  **验证 (Verify)**: 运行 `df -h`。
6.  **修复 (Fix)**: 清理磁盘。

## 2. 场景一：Jenkins UI 无法访问 / 响应极慢

### 现象
浏览器访问 Jenkins URL 转圈圈，或者直接报 502/504 错误。

### 排查步骤
1.  **检查进程**:
    ```bash
    ssh jenkins-master
    ps aux | grep java
    ```
    *   *如果没进程*: Tomcat 挂了。检查 `catalina.out` 最后的报错（可能是 OOM），然后重启。
    *   *如果有进程*: CPU 是否 100%？
2.  **检查负载**:
    ```bash
    top
    ```
    *   如果 Java 进程 CPU 飙高，可能是 GC 频繁或某个 Job 在死循环。
3.  **检查日志**:
    ```bash
    tail -f /var/log/tomcat/catalina.out
    ```
    *   搜索 `OutOfMemoryError`。如果是，说明堆内存不够，需要调整 JVM 参数 `-Xmx`。
    *   搜索 `Deadlock`。
4.  **检查磁盘**:
    ```bash
    df -h
    ```
    *   如果 `/` 或 `$JENKINS_HOME` 所在分区 100%，Jenkins 会停止响应。

## 3. 场景二：静态节点离线 (Node Offline)

### 现象
Job 处于 Pending 状态，提示 "Waiting for next available executor"，节点列表里显示红叉。

### 排查步骤
1.  **查看节点日志**:
    *   在 Jenkins UI 点击该节点 -> `Log`。
    *   *常见错误*: "Authentication failed", "Connection refused", "No route to host"。
2.  **测试 SSH 连接**:
    *   在 Master 上手动 SSH：
    ```bash
    ssh user@static-node-ip
    ```
    *   如果连不上，联系网络组或检查静态节点是否宕机。
    *   如果提示密码错误，检查凭据是否过期。
3.  **检查磁盘空间**:
    *   Jenkins 会监控节点磁盘，如果剩余空间低于阈值（默认 1GB），会自动将节点标记为 Offline。
    *   *解决*: 清理静态节点磁盘。

## 4. 场景三：容器无法启动 / 镜像拉取失败

### 现象
Console Output 显示：
*   `java.io.IOException: Failed to run image 'xxx'`
*   `docker: Error response from daemon: ...`

### 排查步骤
1.  **登录静态节点**: 这一步必须去静态节点上看。
2.  **手动拉取镜像**:
    ```bash
    docker pull <image-name>
    ```
    *   *错误*: `unauthorized: authentication required` -> 凭据不对，或者 `~/.docker/config.json` 没配置。
    *   *错误*: `dial tcp: lookup ...: no such host` -> DNS 配置错，容器无法解析镜像仓库域名。
    *   *错误*: `no space left on device` -> 磁盘满了。
3.  **检查 Docker Daemon**:
    ```bash
    systemctl status docker
    ```

## 5. 场景四：JNLP Agent 无法连接 (Inbound Agent)

### 现象
容器启动了，但 Jenkins 一直卡在 "Waiting for agent to connect..."，最后超时。

### 排查步骤
1.  **检查 Master 端口**:
    *   Master 必须开启 TCP 端口（默认 50000）。
    *   `Manage Jenkins` -> `Security` -> `Agents` -> `TCP port for inbound agents`。确保是 "Fixed" 且端口号正确。
2.  **检查容器日志**:
    *   在静态节点上：`docker logs <container-id>`。
    *   *日志*: `INFO: Locating server among [http://jenkins-url/]` ... `SEVERE: Failed to connect to http://jenkins-url/tcpSlaveAgentListener/`.
    *   *分析*: 容器内部无法访问 Master 的 URL 或 50000 端口。
3.  **网络测试**:
    *   进入容器（如果容器还没死）：
    ```bash
    docker exec -it <container-id> /bin/sh
    nc -vz <master-ip> 50000
    ```
    *   如果通，检查 Jenkins URL 配置是否正确（`Manage Jenkins` -> `System` -> `Jenkins URL`）。Agent 是根据这个 URL 来找 Master 的。

## 6. 场景五：构建任务卡死 (Build Hangs)

### 现象
进度条一直在转，Console Output 不更新，点击 "X" 甚至无法中止。

### 排查步骤
1.  **点击 "Thread Dump"**:
    *   在构建页面左侧点击 "Thread Dump"（如果装了插件）或在 Master 的 `Script Console` 里打印线程堆栈。
    *   查看是否有线程死锁。
2.  **强制终止**:
    *   如果 UI 无法中止，可以在 `Script Console` 运行：
    ```groovy
    Jenkins.instance.getItemByFullName("job-name").getBuildByNumber(123).finish(hudson.model.Result.ABORTED, new java.io.IOException("Aborted by admin"))
    ```
3.  **清理僵尸进程**:
    *   去静态节点上，找到对应的容器或进程，手动 `kill` 或 `docker rm -f`。

## 7. 常见错误代码速查表

| 错误信息片段 | 可能原因 | 解决方案 |
| :--- | :--- | :--- |
| `OutOfMemoryError: Java heap space` | Master 堆内存不足 | 调大 `-Xmx`，重启 Tomcat |
| `No space left on device` | 磁盘满 | 清理 Docker 镜像、Workspace、日志 |
| `Permission denied` | 文件权限错误 | `chown` 修正目录所有者 |
| `Connection refused` | 端口未监听或防火墙 | 检查服务状态和防火墙规则 |
| `script not found` | 路径错误 | 检查 Jenkinsfile 中的 `sh` 路径 |
| `403 No valid crumb was included` | CSRF 校验失败 | 检查 API 调用是否带了 Crumb，或代理配置问题 |

---

# 第 6 章：附录与实用脚本库

本章提供了一组经过验证的脚本和模板，你可以直接复制粘贴使用。这些工具将极大地提高你的运维效率。

## 1. Jenkins Script Console 脚本 (Groovy)

**使用方法**: 登录 Jenkins -> `Manage Jenkins` -> `Script Console` -> 粘贴代码 -> 点击 `Run`。

### 1.1 批量打印节点状态
快速查看哪些节点离线，以及离线原因。

```groovy
println "节点状态检查："
jenkins.model.Jenkins.instance.nodes.each { node ->
    def computer = node.toComputer()
    def status = computer.offline ? "OFFLINE (${computer.offlineCauseReason})" : "ONLINE"
    println "${node.nodeName}: ${status}"
}
```

### 1.2 强制清理构建队列
当大量任务卡在队列中无法取消时使用。

```groovy
def q = jenkins.model.Jenkins.instance.queue
def items = q.items
println "正在清理 ${items.length} 个队列任务..."
q.clear()
println "队列已清空。"
```

### 1.3 打印系统信息
快速获取 Master 的环境信息，用于填写工单或排查问题。

```groovy
println "Jenkins Version: ${jenkins.model.Jenkins.instance.version}"
println "Java Version: ${System.getProperty('java.version')}"
println "Java Home: ${System.getProperty('java.home')}"
println "OS: ${System.getProperty('os.name')} ${System.getProperty('os.arch')} ${System.getProperty('os.version')}"
println "User: ${System.getProperty('user.name')}"
println "User Home: ${System.getProperty('user.home')}"
```

## 2. Linux 运维脚本 (Shell)

**使用方法**: 保存为 `.sh` 文件，赋予执行权限 (`chmod +x`)，配合 crontab 使用。

### 2.1 静态节点磁盘清理 (Docker & Workspace)
此脚本应部署在**静态节点**上，定期运行（如每周日）。

```bash
#!/bin/bash
# cleanup_node.sh
# 警告：此脚本会删除未使用的 Docker 镜像和容器，以及旧的 Workspace。

LOG_FILE="/var/log/jenkins_cleanup.log"

echo "Starting cleanup at $(date)" >> $LOG_FILE

# 1. 清理 Docker (删除停止的容器、未使用的网络、悬空的镜像)
# 注意：如果你有手动停止但想保留的容器，请不要加 -a
echo "Pruning Docker system..." >> $LOG_FILE
docker system prune -f >> $LOG_FILE 2>&1

# 2. 清理超过 7 天未修改的 Workspace 目录
# 假设 Workspace 路径为 /home/jenkins/workspace
WORKSPACE_DIR="/home/jenkins/workspace"
if [ -d "$WORKSPACE_DIR" ]; then
    echo "Cleaning old workspaces in $WORKSPACE_DIR..." >> $LOG_FILE
    # 查找并删除 7 天前修改过的目录
    find "$WORKSPACE_DIR" -maxdepth 1 -type d -mtime +7 -exec rm -rf {} \; >> $LOG_FILE 2>&1
else
    echo "Workspace directory not found: $WORKSPACE_DIR" >> $LOG_FILE
fi

echo "Cleanup finished at $(date)" >> $LOG_FILE
echo "----------------------------------------" >> $LOG_FILE
```

### 2.2 检查 Master 磁盘并告警
简单的磁盘监控脚本，如果磁盘使用率超过 85% 则发送邮件（需配置 mail 命令）。

```bash
#!/bin/bash
# check_disk.sh
THRESHOLD=85
PARTITION="/var/lib/jenkins" # 或者是 /
CURRENT=$(df -h "$PARTITION" | grep / | awk '{ print $5 }' | sed 's/%//g')

if [ "$CURRENT" -gt "$THRESHOLD" ]; then
    echo "CRITICAL: Jenkins Disk Usage is at ${CURRENT}% on ${HOSTNAME}" | mail -s "Jenkins Disk Alert" admin@example.com
fi
```

## 3. Jenkinsfile 模板 (Scripted Pipeline)

这是符合你们架构（Scripted Pipeline + Docker Agent）的标准模板。

```groovy
node('static-node-label') { // 1. 分配静态节点
    def dockerImage = 'maven:3.8-openjdk-11'
    
    try {
        stage('Prepare') {
            // 清理工作区，避免旧文件干扰
            cleanWs()
            checkout scm
        }

        // 2. 启动容器
        docker.image(dockerImage).inside('-v /home/jenkins/.m2:/root/.m2') { 
            stage('Build') {
                sh 'mvn clean package -DskipTests'
            }
            
            stage('Test') {
                sh 'mvn test'
            }
        }
        
        stage('Deploy') {
            // 部署步骤通常在容器外或另一个专门的容器中执行
            sh './deploy.sh'
        }
        
        currentBuild.result = 'SUCCESS'
        
    } catch (Exception e) {
        currentBuild.result = 'FAILURE'
        echo "Build failed: ${e.message}"
        // 发送失败通知
        // mail to: 'team@example.com', subject: "Failed: ${env.JOB_NAME}", body: "Check console: ${env.BUILD_URL}"
        throw e
    } finally {
        stage('Cleanup') {
            // 总是清理，保持环境整洁
            cleanWs()
        }
    }
}
```

## 4. 监控检查清单 (Monitoring Checklist)

如果你要建立监控系统（如 Prometheus + Grafana），请重点关注以下指标：

| 组件 | 指标 | 阈值建议 | 说明 |
| :--- | :--- | :--- | :--- |
| **Master** | Heap Memory Usage | > 85% | 堆内存即将耗尽，可能导致 OOM |
| **Master** | CPU Load | > 80% | 负载过高，可能导致 UI 卡顿 |
| **Master** | Queue Length | > 10 (持续) | 任务积压，说明节点资源不足 |
| **Master** | Disk Space ($JENKINS_HOME) | > 90% | **致命风险**，必须立即处理 |
| **Node** | Status (Offline/Online) | Offline | 节点掉线，需告警 |
| **Node** | Disk Space | > 90% | 导致无法拉取镜像或创建 Workspace |
| **Tomcat** | Thread Count | > 200 | 并发请求过多 |

## 5. 推荐阅读资源

*   **Jenkins 官方文档**: [https://www.jenkins.io/doc/](https://www.jenkins.io/doc/)
*   **Jenkins Pipeline 语法参考**: [https://www.jenkins.io/doc/book/pipeline/syntax/](https://www.jenkins.io/doc/book/pipeline/syntax/)
*   **Groovy 语言文档**: [http://groovy-lang.org/documentation.html](http://groovy-lang.org/documentation.html)
