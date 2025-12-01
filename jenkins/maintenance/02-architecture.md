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

下一章，我们将提供具体的 Linux 命令集，帮助你执行上述的排查和维护工作。
