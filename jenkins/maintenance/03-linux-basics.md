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

下一章，我们将结合这些 Linux 技能，详细讲解 Jenkins 的日常维护任务（备份、升级、插件管理）。
