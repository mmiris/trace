# 监控与性能优化

> 监控 Jenkins 性能，优化系统效率

## 性能监控

### 系统信息

**Manage Jenkins → System Information**

查看：
- Java 版本和参数
- 系统属性
- 环境变量
- 插件信息
- 内存使用

### 负载统计

**Manage Jenkins → Load Statistics**

监控：
- Executor 使用情况
- 队列长度
- 在线/离线节点数

### 系统日志

**Manage Jenkins → System Log**

查看：
- 所有日志
- 特定级别日志（INFO, WARNING, ERROR)
- 自定义日志记录器

**添加日志记录器**：
```
Logger: hudson.model.Run
Level: FINE
```

## 性能指标

### 关键指标

**1. 构建队列时间**
```groovy
// 监控脚本
Jenkins.instance.queue.items.each { item ->
    def waitTime = System.currentTimeMillis() - item.inQueueSince
    println "Job: ${item.task.name}, Wait time: ${waitTime}ms"
}
```

**2. 构建执行时间**
```groovy
// 获取最近构建的平均执行时间
def job = Jenkins.instance.getItem('my-job')
def recent = job.builds.limit(10)
def totalTime = recent.sum { it.duration } / recent.size()
println "Average build time: ${totalTime}ms"
```

**3. 节点利用率**
```groovy
// 监控节点使用情况
Jenkins.instance.computers.each { computer ->
    def total = computer.numExecutors
    def busy = computer.countBusy()
    def usage = (busy / total * 100).round(2)
    println "${computer.name}: ${usage}% (${busy}/${total})"
}
```

### 监控插件

**Monitoring Plugin**

**安装**: Manage Jenkins → Manage Plugins → Monitoring

**功能**：
- JVM 监控
- HTTP 统计
- SQL 统计
- 系统错误

**访问**: http://jenkins/monitoring

## 性能问题诊断

### 问题 1：Jenkins 响应慢

**症状**：
- 页面加载慢
- 操作延迟
- 构建启动慢

**诊断**：

```bash
# 查看 Java 进程
jps -v

# 查看 JVM 堆内存
jmap -heap <pid>

# 生成堆转储
jmap -dump:live,format=b,file=heap.bin <pid>

# 查看线程
jstack <pid> > threads.txt

# 查看 GC 日志
tail -f /opt/tomcat/logs/gc.log
```

**可能原因**：
1. 内存不足
2. 磁盘 I/O 慢
3. 插件太多
4. 构建历史太多
5. 工作空间太大

### 问题 2：内存溢出

**症状**：
```
java.lang.OutOfMemoryError: Java heap space
```

**解决**：

1. **增加堆内存**
```bash
# 编辑 /opt/tomcat/bin/setenv.sh
export CATALINA_OPTS="$CATALINA_OPTS -Xms4096m -Xmx8192m"
```

2. **分析内存泄漏**
```bash
# 生成堆转储
jmap -dump:format=b,file=heap.hprof <pid>

# 使用 jhat 分析
jhat heap.hprof

# 或使用 Eclipse MAT
```

### 问题 3：CPU 使用率高

**症状**：
- CPU 100%
- 系统卡顿

**诊断**：
```bash
# 查看 CPU 使用
top -p <jenkins-pid>

# 查看线程 CPU
top -H -p <jenkins-pid>

# 生成线程转储
jstack <pid> > threads.txt
```

**常见原因**：
1. 过多并发构建
2. 插件死循环
3. 不当的 Pipeline 脚本

## JVM 优化

### 堆内存设置

```bash
# /opt/tomcat/bin/setenv.sh

# 初始堆大小（建议：物理内存的 25-50%）
export CATALINA_OPTS="$CATALINA_OPTS -Xms4096m"

# 最大堆大小
export CATALINA_OPTS="$CATALINA_OPTS -Xmx8192m"

# 元空间大小
export CATALINA_OPTS="$CATALINA_OPTS -XX:MaxMetaspaceSize=512m"
```

### GC 优化

**使用 G1GC（推荐）**：
```bash
# G1 垃圾回收器
export CATALINA_OPTS="$CATALINA_OPTS -XX:+UseG1GC"

# G1 堆区域大小
export CATALINA_OPTS="$CATALINA_OPTS -XX:G1HeapRegionSize=16m"

# G1 最大 GC 暂停时间
export CATALINA_OPTS="$CATALINA_OPTS -XX:MaxGCPauseMillis=200"

# GC 日志
export CATALINA_OPTS="$CATALINA_OPTS -XX:+PrintGCDetails"
export CATALINA_OPTS="$CATALINA_OPTS -XX:+PrintGCDateStamps"
export CATALINA_OPTS="$CATALINA_OPTS -Xloggc:/opt/tomcat/logs/gc.log"
export CATALINA_OPTS="$CATALINA_OPTS -XX:+UseGCLogFileRotation"
export CATALINA_OPTS="$CATALINA_OPTS -XX:NumberOfGCLogFiles=5"
export CATALINA_OPTS="$CATALINA_OPTS -XX:GCLogFileSize=20M"
```

**JVM 完整配置示例**：
```bash
#!/bin/sh
# /opt/tomcat/bin/setenv.sh

# 基础内存设置
export CATALINA_OPTS="$CATALINA_OPTS -Xms4096m"
export CATALINA_OPTS="$CATALINA_OPTS -Xmx8192m"
export CATALINA_OPTS="$CATALINA_OPTS -XX:MaxMetaspaceSize=512m"

# GC 设置
export CATALINA_OPTS="$CATALINA_OPTS -XX:+UseG1GC"
export CATALINA_OPTS="$CATALINA_OPTS -XX:MaxGCPauseMillis=200"
export CATALINA_OPTS="$CATALINA_OPTS -XX:ParallelGCThreads=4"
export CATALINA_OPTS="$CATALINA_OPTS -XX:ConcGCThreads=2"
export CATALINA_OPTS="$CATALINA_OPTS -XX:InitiatingHeapOccupancyPercent=45"

# GC 日志
export CATALINA_OPTS="$CATALINA_OPTS -XX:+PrintGCDetails"
export CATALINA_OPTS="$CATALINA_OPTS -XX:+PrintGCDateStamps"
export CATALINA_OPTS="$CATALINA_OPTS -Xloggc:/opt/tomcat/logs/gc.log"
export CATALINA_OPTS="$CATALINA_OPTS -XX:+UseGCLogFileRotation"
export CATALINA_OPTS="$CATALINA_OPTS -XX:NumberOfGCLogFiles=10"
export CATALINA_OPTS="$CATALINA_OPTS -XX:GCLogFileSize=50M"

# OOM 时生成堆转储
export CATALINA_OPTS="$CATALINA_OPTS -XX:+HeapDumpOnOutOfMemoryError"
export CATALINA_OPTS="$CATALINA_OPTS -XX:HeapDumpPath=/var/log/jenkins/"

# Jenkins 设置
export CATALINA_OPTS="$CATALINA_OPTS -DJENKINS_HOME=/var/jenkins_home"
export CATALINA_OPTS="$CATALINA_OPTS -Dhudson.footerURL=http://jenkins.mycompany.com"

# 其他优化
export CATALINA_OPTS="$CATALINA_OPTS -Djava.awt.headless=true"
export CATALINA_OPTS="$CATALINA_OPTS -Dfile.encoding=UTF-8"
export CATALINA_OPTS="$CATALINA_OPTS -Dsun.jnu.encoding=UTF-8"
export CATALINA_OPTS="$CATALINA_OPTS -Dorg.apache.jasper.compiler.disablejsr199=true"
```

## Jenkins 优化

### 1. 限制构建历史

**全局设置**：
```groovy
// Script Console
import jenkins.model.Jenkins
import hudson.tasks.LogRotator

Jenkins.instance.getAllItems(Job.class).each { job ->
    if (job.logRotator == null) {
        job.logRotator = new LogRotator(-1, 10, -1, 5)
        job.save()
    }
}
```

**Job 级别**：
```groovy
properties([
    buildDiscarder(
        logRotator(
            numToKeepStr: '10',
            artifactNumToKeepStr: '5'
        )
    )
])
```

### 2. 清理工作空间

**定期清理**：
```groovy
// Script Console
import hudson.model.*

Jenkins.instance.getAllItems(Job.class).each { job ->
    if (job instanceof AbstractProject) {
        def workspace = job.someWorkspace
        if (workspace != null && workspace.exists()) {
            def size = workspace.length()
            if (size > 1024 * 1024 * 1024) {  // > 1GB
                workspace.deleteRecursive()
                println "Cleaned ${job.name}: ${size / 1024 / 1024}MB"
            }
        }
    }
}
```

**在 Pipeline 中**：
```groovy
node {
    try {
        // 构建步骤
    } finally {
        cleanWs()  // 需要 Workspace Cleanup 插件
    }
}
```

### 3. 优化插件

**卸载不用的插件**：
```bash
# 列出所有插件
java -jar jenkins-cli.jar -s http://localhost:8080/jenkins/ \
    -auth admin:password list-plugins

# 卸载插件
java -jar jenkins-cli.jar -s http://localhost:8080/jenkins/ \
    -auth admin:password disable-plugin plugin-name
```

**常见性能杀手插件**：
- 过时的插件
- 大量图表插件
- 重量级报告插件

### 4. 数据库优化（如果使用）

**清理数据库**：
```sql
-- 删除旧构建记录
DELETE FROM builds WHERE timestamp < DATE_SUB(NOW(), INTERVAL 90 DAY);

-- 优化表
OPTIMIZE TABLE builds;
OPTIMIZE TABLE jobs;
```

## Pipeline 性能优化

### 1. 避免不必要的 checkout

```groovy
// ❌ 不好：每个 stage 都 checkout
node {
    stage('Build') {
        checkout scm
        sh 'mvn compile'
    }
    stage('Test') {
        checkout scm  // 重复！
        sh 'mvn test'
    }
}

// ✅ 好：只 checkout 一次
node {
    checkout scm
    
    stage('Build') {
        sh 'mvn compile'
    }
    stage('Test') {
        sh 'mvn test'
    }
}
```

### 2. 使用并行构建

```groovy
// ❌ 顺序执行 (慢)
stage('Tests') {
    sh 'npm run test:unit'
    sh 'npm run test:integration'
    sh 'npm run test:e2e'
}

// ✅ 并行执行 (快)
stage('Tests') {
    parallel(
        'Unit': { sh 'npm run test:unit' },
        'Integration': { sh 'npm run test:integration' },
        'E2E': { sh 'npm run test:e2e' }
    )
}
```

### 3. 使用 stash/unstash

```groovy
// ✅ 在节点间共享文件
node('builder') {
    checkout scm
    sh 'mvn package'
    stash name: 'app', includes: 'target/*.jar'
}

node('tester') {
    unstash 'app'
    sh './test.sh'
}
```

### 4. 缓存依赖

```groovy
// Maven 缓存
node {
    docker.image('maven:3.8-openjdk-11').inside(
        '-v /root/.m2:/root/.m2'  // 挂载 Maven 本地仓库
    ) {
        sh 'mvn clean package'
    }
}

// npm 缓存
node {
    docker.image('node:16').inside(
        '-v /root/.npm:/root/.npm'  // 挂载 npm 缓存
    ) {
        sh 'npm install'
        sh 'npm run build'
    }
}
```

### 5. 设置超时

```groovy
// 避免卡住的构建
timeout(time: 30, unit: 'MINUTES') {
    node {
        // 构建步骤
    }
}
```

## Tomcat 性能优化

### 连接器优化

**编辑 `/opt/tomcat/conf/server.xml`**:
```xml
<Connector port="8080" protocol="HTTP/1.1"
           connectionTimeout="20000"
           maxThreads="200"
           minSpareThreads="25"
           maxConnections="10000"
           acceptCount="100"
           enableLookups="false"
           redirectPort="8443"
           URIEncoding="UTF-8"
           compression="on"
           compressionMinSize="2048"
           compressableMimeType="text/html,text/xml,text/plain,application/json" />
```

### 线程池优化

```xml
<Executor name="tomcatThreadPool"
          namePrefix="catalina-exec-"
          maxThreads="200"
          minSpareThreads="25"
          prestartminSpareThreads="true"
          maxQueueSize="100" />

<Connector executor="tomcatThreadPool"
           port="8080" protocol="HTTP/1.1"
           connectionTimeout="20000"
           redirectPort="8443" />
```

## 监控脚本

### 性能监控脚本

```bash
#!/bin/bash
# monitor_jenkins.sh

JENKINS_PID=$(pgrep -f jenkins.war)

echo "=== Jenkins Performance Monitor ==="
echo "Timestamp: $(date)"
echo

# CPU 使用
echo "CPU Usage:"
ps -p $JENKINS_PID -o %cpu,%mem,cmd | tail -n 1
echo

# 内存使用
echo "Memory Usage:"
jmap -heap $JENKINS_PID | grep -E "Heap|used"
echo

# 线程数
echo "Thread Count:"
jstack $JENKINS_PID | grep "java.lang.Thread.State" | wc -l
echo

# GC 统计
echo "GC Statistics:"
jstat -gc $JENKINS_PID | tail -n 1
echo

# 磁盘空间
echo "Disk Usage:"
df -h /var/jenkins_home
echo

# 队列长度
echo "Build Queue:"
curl -s http://admin:password@localhost:8080/jenkins/queue/api/json | \
    jq '.items | length'
echo

# 执行器使用
echo "Executor Usage:"
curl -s http://admin:password@localhost:8080/jenkins/computer/api/json | \
    jq '.computer[] | {name: .displayName, busy: .numExecutors, idle: .idle}'
```

### 告警脚本

```bash
#!/bin/bash
# alert_jenkins.sh

# 阈值
MAX_MEMORY_PERCENT=80
MAX_DISK_PERCENT=85
MAX_QUEUE_LENGTH=10

# 检查内存
MEMORY_USAGE=$(jmap -heap $JENKINS_PID | grep "used" | awk '{print $4}' | tr -d '%')
if [ $MEMORY_USAGE -gt $MAX_MEMORY_PERCENT ]; then
    echo "ALERT: Memory usage is ${MEMORY_USAGE}%"
    # 发送告警邮件或通知
fi

# 检查磁盘
DISK_USAGE=$(df -h /var/jenkins_home | tail -n 1 | awk '{print $5}' | tr -d '%')
if [ $DISK_USAGE -gt $MAX_DISK_PERCENT ]; then
    echo "ALERT: Disk usage is ${DISK_USAGE}%"
fi

# 检查队列
QUEUE_LENGTH=$(curl -s http://localhost:8080/jenkins/queue/api/json | jq '.items | length')
if [ $QUEUE_LENGTH -gt $MAX_QUEUE_LENGTH ]; then
    echo "ALERT: Build queue length is $QUEUE_LENGTH"
fi
```

## 小结

监控与性能优化的关键点：

1. **监控**: 系统信息、负载统计、性能指标
2. **JVM 优化**: 堆内存、GC 配置
3. **Jenkins 优化**: 限制历史、清理空间、优化插件
4. **Pipeline 优化**: 并行、缓存、超时
5. **Tomcat 优化**: 连接器、线程池

**最佳实践**：
- 定期监控性能指标
- 合理配置 JVM 参数
- 清理旧数据和工作空间
- 优化 Pipeline 执行
- 使用并行构建
- 启用缓存机制
- 设置资源限制

**性能检查清单**：
- [ ] JVM 堆内存充足
- [ ] GC 暂停时间合理
- [ ] 磁盘空间充足
- [ ] CPU 使用率正常
- [ ] 构建队列长度合理
- [ ] 定期清理数据
- [ ] 插件数量适中

---

**🎉 Stage 6 完成！**

你已经掌握了 Jenkins 系统管理的全部内容。现在可以继续学习 [Stage 7: 实战项目](../07-real-world-projects/README.md)，综合运用所学知识！
