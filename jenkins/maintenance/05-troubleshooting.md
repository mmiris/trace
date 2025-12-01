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

下一章，我们将提供一些“救命”的脚本和附录，方便你直接复制粘贴。
