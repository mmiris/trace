# 备份与恢复

> 保护 Jenkins 数据，确保业务连续性

## 为什么需要备份？

**风险**：
- 硬件故障
- 人为误操作
- 系统升级失败
- 安全事件
- 数据损坏

**备份内容**：
- Job 配置
- 构建历史
- 插件
- 系统配置
- 凭证
- 用户数据

## 需要备份什么？

### 必备（最重要）

```bash
$JENKINS_HOME/
├── config.xml                          # ✅ Jenkins 主配置
├── jobs/                               # ✅ 所有 Job 配置
│   └── */config.xml
├── users/                              # ✅ 用户配置
├── credentials.xml                     # ✅ 凭证
├── secrets/                            # ✅ 密钥文件
│   ├── master.key
│   ├── hudson.util.Secret
│   └── credentials.xml
├── plugins/*.jpi                       # ✅ 已安装插件
└── *.xml                              # ✅ 各种配置文件
```

### 可选（根据需要）

```bash
$JENKINS_HOME/
├── jobs/*/builds/                      # ⚠️ 构建历史（很大）
├── workspace/                          # ❌ 工作空间（不需要）
├── logs/                              # ⚠️ 日志（可选）
└── war/                               # ❌ WAR 文件（不需要）
```

## 备份方法

### 方式 1：手动备份（简单）

**完整备份**：
```bash
#!/bin/bash

JENKINS_HOME="/var/jenkins_home"
BACKUP_DIR="/backup/jenkins"
DATE=$(date +%Y%m%d_%H%M%S)

# 创建备份目录
mkdir -p $BACKUP_DIR

# 停止 Jenkins（可选，但更安全）
/opt/tomcat/bin/shutdown.sh

# 备份
tar -czf $BACKUP_DIR/jenkins_backup_$DATE.tar.gz \
    --exclude='workspace' \
    --exclude='war' \
    --exclude='cache' \
    --exclude='logs' \
    --exclude='*.log' \
    $JENKINS_HOME

# 启动 Jenkins
/opt/tomcat/bin/startup.sh

echo "Backup completed: jenkins_backup_$DATE.tar.gz"
```

**配置备份（不含构建历史）**：
```bash
#!/bin/bash

JENKINS_HOME="/var/jenkins_home"
BACKUP_DIR="/backup/jenkins"
DATE=$(date +%Y%m%d_%H%M%S)

# 备份关键配置
tar -czf $BACKUP_DIR/jenkins_config_$DATE.tar.gz \
    $JENKINS_HOME/config.xml \
    $JENKINS_HOME/jobs/*/config.xml \
    $JENKINS_HOME/users/ \
    $JENKINS_HOME/secrets/ \
    $JENKINS_HOME/credentials.xml \
    $JENKINS_HOME/plugins/*.jpi \
    $JENKINS_HOME/*.xml

echo "Config backup completed: jenkins_config_$DATE.tar.gz"
```

### 方式 2：定时备份（推荐）

**crontab 配置**：
```bash
# 编辑 crontab
crontab -e

# 每天凌晨 2 点备份
0 2 * * * /opt/scripts/jenkins_backup.sh

# 每周日凌晨 3 点完整备份
0 3 * * 0 /opt/scripts/jenkins_full_backup.sh
```

**备份脚本** (`/opt/scripts/jenkins_backup.sh`):
```bash
#!/bin/bash

set -e

# 配置
JENKINS_HOME="/var/jenkins_home"
BACKUP_DIR="/backup/jenkins"
RETENTION_DAYS=30
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="jenkins_backup_$DATE.tar.gz"

# 创建备份目录
mkdir -p $BACKUP_DIR

# 日志
LOG_FILE="$BACKUP_DIR/backup.log"
echo "=== Backup started at $(date) ===" >> $LOG_FILE

# 备份（不停止 Jenkins）
tar -czf $BACKUP_DIR/$BACKUP_FILE \
    --exclude='workspace' \
    --exclude='war' \
    --exclude='cache' \
    --exclude='logs' \
    --exclude='*.log' \
    --exclude='builds/*/archive' \
    $JENKINS_HOME 2>> $LOG_FILE

# 检查备份文件
if [ -f "$BACKUP_DIR/$BACKUP_FILE" ]; then
    SIZE=$(du -h "$BACKUP_DIR/$BACKUP_FILE" | cut -f1)
    echo "Backup successful: $BACKUP_FILE ($SIZE)" >> $LOG_FILE
else
    echo "Backup failed!" >> $LOG_FILE
    exit 1
fi

# 删除旧备份
find $BACKUP_DIR -name "jenkins_backup_*.tar.gz" -mtime +$RETENTION_DAYS -delete
echo "Old backups cleaned up" >> $LOG_FILE

echo "=== Backup completed at $(date) ===" >> $LOG_FILE
```

### 方式 3：使用插件

**ThinBackup Plugin**

**安装**：
Manage Jenkins → Manage Plugins → Available → ThinBackup

**配置**：
Manage Jenkins → ThinBackup → Settings

```
Backup directory: /backup/jenkins/thinbackup
Backup schedule: 0 2 * * *  (每天 2:00 AM)
Max number of backup sets: 10
Backup Build Results: No  (节省空间)
Backup Next Build Number: Yes
Backup Build Archive: No
Clean up differential backups: Yes
```

**手动备份**：
Manage Jenkins → ThinBackup → Backup Now

**恢复**：
Manage Jenkins → ThinBackup → Restore

### 方式 4：配置即代码（推荐）

**使用 Git 管理配置**：

```bash
#!/bin/bash

# Jenkins 配置 Git 仓库
cd /var/jenkins_home

# 初始化 Git（首次）
git init
git config user.name "Jenkins Backup"
git config user.email "jenkins@example.com"

# .gitignore
cat > .gitignore << 'EOF'
# 忽略不需要版本控制的文件
workspace/
builds/
war/
cache/
logs/
*.log
*.tmp
*.lock

# 但保留 Job 配置
!jobs/*/config.xml
EOF

# 提交配置
git add .
git commit -m "Jenkins config backup $(date)"

# 推送到远程仓库
git push origin master
```

**定时任务**：
```bash
# 每小时提交一次配置更改
0 * * * * cd /var/jenkins_home && /opt/scripts/git_backup.sh
```

## 远程备份

### 备份到网络存储

**NFS**：
```bash
# 挂载 NFS
sudo mount -t nfs nfs-server:/backup /mnt/backup

# 备份
tar -czf /mnt/backup/jenkins_backup_$(date +%Y%m%d).tar.gz /var/jenkins_home
```

**rsync**：
```bash
#!/bin/bash

rsync -avz \
    --exclude='workspace' \
    --exclude='war' \
    --exclude='cache' \
    /var/jenkins_home/ \
    backup-server:/backup/jenkins/
```

### 备份到云存储

**AWS S3**：
```bash
#!/bin/bash

# 安装 AWS CLI
# apt-get install awscli

# 配置凭证
aws configure

# 备份到 S3
BACKUP_FILE="jenkins_backup_$(date +%Y%m%d).tar.gz"
tar -czf /tmp/$BACKUP_FILE /var/jenkins_home

aws s3 cp /tmp/$BACKUP_FILE s3://my-jenkins-backups/
rm /tmp/$BACKUP_FILE
```

**阿里云 OSS**：
```bash
#!/bin/bash

# 安装 ossutil
# wget http://gosspublic.alicdn.com/ossutil/1.7.0/ossutil64
# chmod +x ossutil64

# 配置
./ossutil64 config

# 备份
BACKUP_FILE="jenkins_backup_$(date +%Y%m%d).tar.gz"
tar -czf /tmp/$BACKUP_FILE /var/jenkins_home

./ossutil64 cp /tmp/$BACKUP_FILE oss://my-jenkins-backups/
rm /tmp/$BACKUP_FILE
```

## 恢复

### 完整恢复

**场景**：Jenkins 完全损坏，需要全新安装

**步骤**：

1. **安装 Jenkins**（相同版本）
```bash
# 部署 Jenkins WAR 到 Tomcat
cp jenkins.war /opt/tomcat/webapps/
```

2. **停止 Jenkins**
```bash
/opt/tomcat/bin/shutdown.sh
```

3. **恢复备份**
```bash
# 清空现有数据
rm -rf /var/jenkins_home/*

# 解压备份
tar -xzf jenkins_backup_20240125.tar.gz -C /

# 设置权限
chown -R tomcat:tomcat /var/jenkins_home
```

4. **启动 Jenkins**
```bash
/opt/tomcat/bin/startup.sh
```

5. **验证**
- 检查 Job 是否存在
- 检查插件是否正常
- 检查凭证是否恢复
- 运行测试构建

### 部分恢复

**恢复单个 Job**：
```bash
# 从备份中提取 Job 配置
tar -xzf jenkins_backup.tar.gz \
    var/jenkins_home/jobs/my-job/config.xml

# 复制到 Jenkins
cp var/jenkins_home/jobs/my-job/config.xml \
    /var/jenkins_home/jobs/my-job/

# 重新加载配置
curl -X POST http://admin:password@localhost:8080/jenkins/reload
```

**恢复插件**：
```bash
# 提取插件
tar -xzf jenkins_backup.tar.gz var/jenkins_home/plugins/

# 复制插件
cp -r var/jenkins_home/plugins/*.jpi /var/jenkins_home/plugins/

# 重启 Jenkins
/opt/tomcat/bin/shutdown.sh && /opt/tomcat/bin/startup.sh
```

## 灾难恢复计划

### 恢复时间目标（RTO）

**目标**：2 小时内恢复服务

**准备**：
1. 文档化恢复步骤
2. 测试恢复流程
3. 准备备用环境
4. 保持备份最新

### 恢复点目标（RPO）

**目标**：最多丢失 1 天数据

**策略**：
- 每天完整备份
- 每小时增量备份
- 实时配置同步（Git）

### 恢复流程

```bash
#!/bin/bash
# disaster_recovery.sh

set -e

echo "=== Jenkins Disaster Recovery ==="

# 1. 准备环境
echo "1. Preparing environment..."
sudo apt-get update
sudo apt-get install -y openjdk-11-jdk

# 2. 安装 Tomcat
echo "2. Installing Tomcat..."
# ... (省略 Tomcat 安装步骤)

# 3. 恢复备份
echo "3. Restoring backup..."
LATEST_BACKUP=$(ls -t /backup/jenkins/jenkins_backup_*.tar.gz | head -1)
echo "Using backup: $LATEST_BACKUP"

tar -xzf $LATEST_BACKUP -C /
chown -R tomcat:tomcat /var/jenkins_home

# 4. 启动服务
echo "4. Starting Jenkins..."
/opt/tomcat/bin/startup.sh

# 5. 等待启动
echo "5. Waiting for Jenkins to start..."
for i in {1..60}; do
    if curl -s http://localhost:8080/jenkins/ > /dev/null; then
        echo "Jenkins is up!"
        break
    fi
    sleep 5
done

echo "=== Recovery completed ==="
```

## 迁移 Jenkins

### 迁移到新服务器

**步骤**：

1. **在旧服务器备份**
```bash
tar -czf jenkins_migration.tar.gz /var/jenkins_home
```

2. **传输到新服务器**
```bash
scp jenkins_migration.tar.gz user@new-server:/tmp/
```

3. **在新服务器安装 Jenkins**
```bash
# 安装 Java 和 Tomcat
# 部署 Jenkins WAR
```

4. **恢复数据**
```bash
tar -xzf /tmp/jenkins_migration.tar.gz -C /
chown -R tomcat:tomcat /var/jenkins_home
```

5. **更新配置**
```bash
# 更新 Jenkins URL
vi /var/jenkins_home/jenkins.model.JenkinsLocationConfiguration.xml

# 更新 Agent 配置（如果 IP 变化）
vi /var/jenkins_home/nodes/*/config.xml
```

6. **启动 Jenkins**
```bash
/opt/tomcat/bin/startup.sh
```

## 测试备份

**定期测试恢复**：

```bash
#!/bin/bash
# test_restore.sh

# 1. 创建测试环境
docker run -d -p 9090:8080 --name jenkins-test jenkins/jenkins:lts

# 2. 等待启动
sleep 30

# 3. 恢复备份
docker cp jenkins_backup.tar.gz jenkins-test:/tmp/
docker exec jenkins-test tar -xzf /tmp/jenkins_backup.tar.gz -C /

# 4. 重启
docker restart jenkins-test

# 5. 验证
sleep 30
curl -f http://localhost:9090/ && echo "✅ Restore test passed" || echo "❌ Restore test failed"

# 6. 清理
docker stop jenkins-test
docker rm jenkins-test
```

## 备份检查清单

### 每日
- [ ] 自动备份成功执行
- [ ] 备份文件生成
- [ ] 备份大小合理
- [ ] 日志无错误

### 每周
- [ ] 验证备份完整性
- [ ] 测试恢复流程（测试环境）
- [ ] 检查存储空间
- [ ] 清理旧备份

### 每月
- [ ] 完整恢复测试
- [ ] 更新恢复文档
- [ ] 审查备份策略
- [ ] 验证远程备份

## 小结

备份与恢复的关键点：

1. **备份内容**: 配置、Job、凭证、插件
2. **备份方法**: 手动、定时、插件、Git
3. **远程备份**: NFS、rsync、S3、OSS
4. **恢复流程**: 完整恢复、部分恢复
5. **灾难恢复**: RTO、RPO、恢复流程
6. **测试**: 定期测试备份可用性

**最佳实践**：
- 每天自动备份
- 保留多个版本
- 远程存储备份
- 定期测试恢复
- 文档化流程
- 监控备份状态

**下一步**：[监控与性能优化 →](./06-monitoring-performance.md)
