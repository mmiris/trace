# 阶段 6：Jenkins 管理

> 掌握 Jenkins 系统配置、插件管理、安全设置和性能优化

## 学习目标

完成本阶段后，你将能够：
- 配置和管理 Jenkins 系统
- 安装和管理插件
- 配置安全和权限
- 备份和恢复 Jenkins
- 监控和优化性能
- 管理 Tomcat 上的 Jenkins 部署

## 课程大纲

### [1. 系统配置](./01-system-configuration.md)
- Jenkins 主目录结构
- 全局工具配置（JDK、Maven、Git）
- 系统环境变量
- Jenkins URL 和邮件配置
- Tomcat 配置调整

### [2. 插件管理](./02-plugin-management.md)
- 插件安装和更新
- 常用插件推荐
- 插件依赖管理
- 插件故障排查

### [3. 安全配置](./03-security-configuration.md)
- 用户认证配置
- 授权策略
- 凭证管理
- CSRF 保护
- 脚本安全

### [4. 节点管理](./04-node-management.md)
- Master-Agent 架构
- 添加构建节点
- 节点标签和选择
- 节点监控
- 云节点（Docker/Kubernetes）

### [5. 备份与恢复](./05-backup-restore.md)
- Jenkins 数据备份
- 配置备份策略
- 灾难恢复
- 迁移 Jenkins

### [6. 监控与性能优化](./06-monitoring-performance.md)
- 监控 Jenkins 性能
- 日志管理
- 垃圾回收优化
- Pipeline 性能优化
- Tomcat 性能调优

## 学习路径

```
系统配置 → 插件管理 → 安全配置
    ↓
节点管理 → 备份恢复 → 监控优化
```

## 前置条件

- ✅ 完成阶段 1-5 的学习
- ✅ 有 Linux 系统管理基础
- ✅ 了解 Tomcat 基本配置
- ✅ 有 Jenkins 使用经验

## 实验环境

### 推荐配置

- **操作系统**: Ubuntu 20.04+ / CentOS 7+
- **内存**: 最少 4GB（推荐 8GB+）
- **CPU**: 2 核心（推荐 4+ 核心）
- **磁盘**: 50GB+
- **Tomcat**: 9.x
- **Java**: OpenJDK 11

### Jenkins 安装位置

```bash
# Tomcat 部署
/opt/tomcat/webapps/jenkins.war

# Jenkins 主目录
/var/jenkins_home/
```

## 常用管理命令

### Tomcat 操作

```bash
# 启动
/opt/tomcat/bin/startup.sh

# 停止
/opt/tomcat/bin/shutdown.sh

# 重启
/opt/tomcat/bin/shutdown.sh && /opt/tomcat/bin/startup.sh

# 查看日志
tail -f /opt/tomcat/logs/catalina.out
```

### Jenkins CLI

```bash
# 下载 CLI
wget http://localhost:8080/jenkins/jnlpJars/jenkins-cli.jar

# 使用 CLI
java -jar jenkins-cli.jar -s http://localhost:8080/jenkins/ -auth admin:password help

# 重新加载配置
java -jar jenkins-cli.jar -s http://localhost:8080/jenkins/ -auth admin:password reload-configuration

# 安全重启
java -jar jenkins-cli.jar -s http://localhost:8080/jenkins/ -auth admin:password safe-restart
```

## 重要配置文件

```
/var/jenkins_home/
├── config.xml                    # 主配置文件
├── jobs/                         # 所有 Job 配置
│   └── my-job/
│       ├── config.xml           # Job 配置
│       └── builds/              # 构建历史
├── users/                        # 用户配置
├── plugins/                      # 插件
├── secrets/                      # 凭证和密钥
├── workspace/                    # 工作空间
├── logs/                         # 日志
└── updates/                      # 更新信息
```

## 管理界面导航

```
Jenkins 首页
├── Manage Jenkins                # 系统管理入口
│   ├── Configure System         # 系统配置
│   ├── Configure Global Security # 安全配置
│   ├── Manage Plugins           # 插件管理
│   ├── Manage Nodes and Clouds  # 节点管理
│   ├── Manage Credentials       # 凭证管理
│   ├── System Information       # 系统信息
│   ├── System Log               # 系统日志
│   ├── Script Console           # Groovy 脚本控制台
│   └── Prepare for Shutdown     # 准备关闭
```

## 关键概念

### 1. Jenkins 主目录（JENKINS_HOME）

所有 Jenkins 数据存储位置：
- 配置文件
- Job 定义
- 构建历史
- 插件
- 工作空间

### 2. Master vs Agent

- **Master**: 调度构建、管理配置、展示 UI
- **Agent**: 执行实际的构建任务

### 3. 执行器（Executor）

- 可以同时运行的构建数量
- Master 上默认 2 个
- 可以为每个 Agent 配置不同数量

### 4. 工作空间（Workspace）

- 每个 Job 的工作目录
- 存储源代码和构建产物
- 可以在构建间保留或清理

## 最佳实践

1. **定期备份**: 至少每天备份一次
2. **插件管理**: 定期更新，但先在测试环境验证
3. **安全第一**: 启用认证和授权
4. **资源监控**: 监控 CPU、内存、磁盘使用
5. **日志管理**: 定期清理旧日志
6. **使用 Agent**: 不要在 Master 上运行构建
7. **版本控制**: 将 Jenkins 配置纳入版本控制
8. **文档化**: 记录所有配置更改

## 故障排查

### 常见问题

1. **Tomcat 启动失败**
   ```bash
   # 检查端口占用
   netstat -tunlp | grep 8080
   
   # 检查 Java 版本
   java -version
   
   # 查看日志
   tail -f /opt/tomcat/logs/catalina.out
   ```

2. **Jenkins 启动慢**
   - 检查插件数量（卸载不必要的）
   - 增加 JVM 内存
   - 清理旧的构建历史

3. **内存不足**
   ```bash
   # 增加 Tomcat JVM 内存
   # 编辑 /opt/tomcat/bin/setenv.sh
   export CATALINA_OPTS="-Xms2048m -Xmx4096m"
   ```

4. **磁盘空间不足**
   ```bash
   # 查看空间使用
   du -sh /var/jenkins_home/*
   
   # 清理工作空间
   find /var/jenkins_home/workspace -type d -mtime +30 -exec rm -rf {} +
   
   # 清理旧构建
   find /var/jenkins_home/jobs/*/builds -type d -mtime +90 -exec rm -rf {} +
   ```

## 学习建议

1. **从系统配置开始**: 了解 Jenkins 的基本配置
2. **掌握插件管理**: 插件是 Jenkins 功能扩展的核心
3. **重视安全**: 生产环境必须配置安全措施
4. **实践备份恢复**: 在真正需要之前测试备份
5. **持续监控**: 建立性能监控机制
6. **文档记录**: 记录所有重要配置和操作

## 参考资源

- [Jenkins 官方文档](https://www.jenkins.io/doc/)
- [Jenkins 管理指南](https://www.jenkins.io/doc/book/managing/)
- [Tomcat 文档](https://tomcat.apache.org/tomcat-9.0-doc/)
- [Jenkins CLI 参考](https://www.jenkins.io/doc/book/managing/cli/)

## 下一步

选择一个章节开始学习：

1. [系统配置 →](./01-system-configuration.md) - 配置 Jenkins 系统
2. [插件管理 →](./02-plugin-management.md) - 管理 Jenkins 插件
3. [安全配置 →](./03-security-configuration.md) - 配置安全和权限

---

准备好成为 Jenkins 管理员了吗？让我们开始吧！🚀
