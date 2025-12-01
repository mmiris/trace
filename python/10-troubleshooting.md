# 常见问题与解决方案

> Python CI/CD 工具开发中的问题诊断与解决

## 目录
- [环境配置问题](#环境配置问题)
- [依赖管理问题](#依赖管理问题)
- [性能问题诊断](#性能问题诊断)
- [部署相关问题](#部署相关问题)
- [测试问题解决](#测试问题解决)
- [监控和日志问题](#监控和日志问题)
- [安全问题处理](#安全问题处理)
- [最佳实践总结](#最佳实践总结)

## 环境配置问题

### 1. Python 版本兼容性问题

**问题描述**: 代码在不同 Python 版本间表现不一致

```python
# 问题示例：Python 3.8 vs 3.11 的差异
# Python 3.8 中不支持的语法
def process_data(items: list[str]) -> dict[str, int]:  # ❌ Python 3.8 不支持
    return {item: len(item) for item in items}

# 解决方案：使用 typing 模块
from typing import Dict, List

def process_data(items: List[str]) -> Dict[str, int]:  # ✅ 兼容所有版本
    return {item: len(item) for item in items}
```

**诊断步骤**:

```bash
# 检查 Python 版本
python --version
python -c "import sys; print(sys.version_info)"

# 检查环境中的 Python 版本
uv python list

# 使用 tox 测试多版本兼容性
uv add tox --dev
```

**解决方案配置**:

```toml
# pyproject.toml
[project]
requires-python = ">=3.9"

[tool.ruff.lint]
select = ["UP"]  # pyupgrade 规则，自动升级语法

[dependency-groups]
test = [
    "tox>=4.0.0",
]

# tox.ini
[tox]
envlist = py39,py310,py311,py312

[testenv]
deps = 
    pytest>=7.0.0
    pytest-cov>=4.0.0
commands = pytest tests/
```

### 2. 环境变量管理问题

**问题**: 不同环境下配置不一致，敏感信息泄露

**解决方案**:

```python
"""环境变量管理最佳实践"""

import os
from typing import Optional, Dict, Any
from pydantic import BaseSettings, Field, validator
from pathlib import Path
import json


class EnvironmentConfig(BaseSettings):
    """环境配置管理"""
    
    # 基础配置
    environment: str = Field(default="development", env="ENVIRONMENT")
    debug: bool = Field(default=False, env="DEBUG")
    log_level: str = Field(default="INFO", env="LOG_LEVEL")
    
    # 数据库配置
    database_url: str = Field(..., env="DATABASE_URL")
    redis_url: str = Field(default="redis://localhost:6379/0", env="REDIS_URL")
    
    # API 密钥
    github_token: Optional[str] = Field(default=None, env="GITHUB_TOKEN")
    docker_registry_token: Optional[str] = Field(default=None, env="DOCKER_TOKEN")
    
    # Kubernetes 配置
    kubeconfig_path: str = Field(default="~/.kube/config", env="KUBECONFIG")
    
    @validator("environment")
    def validate_environment(cls, v):
        allowed_envs = ["development", "testing", "staging", "production"]
        if v not in allowed_envs:
            raise ValueError(f"Environment must be one of: {allowed_envs}")
        return v
    
    @validator("database_url")
    def validate_database_url(cls, v):
        if not v.startswith(("postgresql://", "postgresql+asyncpg://")):
            raise ValueError("Database URL must be a PostgreSQL connection string")
        return v
    
    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"
        case_sensitive = False


class SecretManager:
    """敏感信息管理"""
    
    def __init__(self, secrets_file: Optional[Path] = None):
        self.secrets_file = secrets_file or Path("secrets.json")
        self._secrets: Dict[str, str] = {}
        self._load_secrets()
    
    def _load_secrets(self):
        """加载秘钥文件"""
        if self.secrets_file.exists():
            try:
                with open(self.secrets_file, 'r') as f:
                    self._secrets = json.load(f)
            except (json.JSONDecodeError, IOError) as e:
                print(f"Warning: Failed to load secrets file: {e}")
    
    def get_secret(self, key: str, default: Optional[str] = None) -> Optional[str]:
        """获取秘钥，优先从环境变量，然后从文件"""
        # 先从环境变量获取
        env_value = os.getenv(key)
        if env_value:
            return env_value
        
        # 再从秘钥文件获取
        return self._secrets.get(key, default)
    
    def set_secret(self, key: str, value: str):
        """设置秘钥到文件"""
        self._secrets[key] = value
        self._save_secrets()
    
    def _save_secrets(self):
        """保存秘钥到文件"""
        with open(self.secrets_file, 'w') as f:
            json.dump(self._secrets, f, indent=2)


# 使用示例
def create_config() -> EnvironmentConfig:
    """创建配置实例"""
    try:
        return EnvironmentConfig()
    except Exception as e:
        print(f"Configuration error: {e}")
        print("Please check your environment variables or .env file")
        raise


# 环境检查脚本
def check_environment():
    """环境检查脚本"""
    required_vars = [
        "DATABASE_URL",
        "REDIS_URL", 
        "GITHUB_TOKEN"
    ]
    
    missing_vars = []
    for var in required_vars:
        if not os.getenv(var):
            missing_vars.append(var)
    
    if missing_vars:
        print("❌ Missing required environment variables:")
        for var in missing_vars:
            print(f"   - {var}")
        return False
    
    print("✅ All required environment variables are set")
    return True


if __name__ == "__main__":
    check_environment()
```

### 3. 虚拟环境问题

**问题**: 依赖冲突、环境污染

```bash
# 常见问题诊断
# 1. 检查当前环境
which python
pip list

# 2. 清理并重建环境
rm -rf .venv
uv sync

# 3. 验证环境
uv run python -c "import sys; print(sys.path)"
```

**最佳实践**:

```bash
# 项目环境管理脚本
#!/bin/bash
# scripts/env-setup.sh

set -e

echo "🔧 Setting up development environment..."

# 检查 uv 是否安装
if ! command -v uv &> /dev/null; then
    echo "❌ uv not found. Installing..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.cargo/bin:$PATH"
fi

# 检查 Python 版本
REQUIRED_PYTHON="3.11"
if ! uv python list | grep -q "$REQUIRED_PYTHON"; then
    echo "📦 Installing Python $REQUIRED_PYTHON..."
    uv python install "$REQUIRED_PYTHON"
fi

# 创建虚拟环境
echo "🐍 Creating virtual environment..."
uv sync --all-extras --dev

# 安装 pre-commit hooks
echo "🔧 Installing pre-commit hooks..."
uv run pre-commit install

# 运行环境检查
echo "🧪 Running environment checks..."
uv run python scripts/check_environment.py

echo "✅ Environment setup complete!"
echo "💡 Activate environment: source .venv/bin/activate"
```

## 依赖管理问题

### 1. 依赖版本冲突

**问题**: 不同包要求不兼容的版本

```bash
# 诊断冲突
uv tree
uv sync --resolution=lowest  # 测试最低版本兼容性
```

**解决方案**:

```toml
# pyproject.toml - 版本约束策略
[project]
dependencies = [
    # 保守策略：锁定主版本
    "fastapi>=0.104.0,<1.0.0",
    "sqlalchemy>=2.0.0,<3.0.0",
    
    # 宽松策略：兼容更新
    "pydantic>=2.4.0",
    "httpx>=0.24.0",
    
    # 精确版本：关键依赖
    "uvloop==0.19.0",
]

# 开发依赖分组
[dependency-groups]
test = [
    "pytest>=7.4.0",
    "pytest-asyncio>=0.21.0",
    "pytest-cov>=4.1.0",
]

lint = [
    "ruff>=0.1.0",
    "mypy>=1.5.0",
]
```

### 2. 依赖安全漏洞

**问题**: 使用了有安全漏洞的包

**检查工具**:

```bash
# 安装安全检查工具
uv add safety bandit --dev

# 检查依赖安全漏洞
uv run safety check

# 检查代码安全问题
uv run bandit -r src/
```

**自动化安全检查**:

```python
"""自动化安全检查脚本"""

import subprocess
import json
import sys
from typing import List, Dict, Any
from pathlib import Path


class SecurityChecker:
    """安全检查器"""
    
    def __init__(self):
        self.issues: List[Dict[str, Any]] = []
    
    def check_dependencies(self) -> bool:
        """检查依赖安全性"""
        try:
            result = subprocess.run(
                ["uv", "run", "safety", "check", "--json"],
                capture_output=True,
                text=True,
                check=False
            )
            
            if result.returncode != 0 and result.stdout:
                vulnerabilities = json.loads(result.stdout)
                for vuln in vulnerabilities:
                    self.issues.append({
                        "type": "dependency_vulnerability",
                        "package": vuln.get("package"),
                        "version": vuln.get("installed_version"),
                        "vulnerability": vuln.get("vulnerability"),
                        "severity": "high"
                    })
                return False
            
            return True
            
        except (subprocess.CalledProcessError, json.JSONDecodeError) as e:
            self.issues.append({
                "type": "security_check_error",
                "error": str(e),
                "severity": "medium"
            })
            return False
    
    def check_code_security(self) -> bool:
        """检查代码安全性"""
        try:
            result = subprocess.run(
                ["uv", "run", "bandit", "-r", "src/", "-f", "json"],
                capture_output=True,
                text=True,
                check=False
            )
            
            if result.returncode != 0 and result.stdout:
                bandit_report = json.loads(result.stdout)
                for issue in bandit_report.get("results", []):
                    self.issues.append({
                        "type": "code_security_issue",
                        "file": issue.get("filename"),
                        "line": issue.get("line_number"),
                        "test_id": issue.get("test_id"),
                        "issue": issue.get("issue_text"),
                        "severity": issue.get("issue_severity")
                    })
                return False
            
            return True
            
        except (subprocess.CalledProcessError, json.JSONDecodeError) as e:
            self.issues.append({
                "type": "code_security_check_error",
                "error": str(e),
                "severity": "medium"
            })
            return False
    
    def generate_report(self) -> str:
        """生成安全报告"""
        if not self.issues:
            return "✅ No security issues found"
        
        report = ["🚨 Security Issues Found:", ""]
        
        # 按严重程度分组
        high_issues = [i for i in self.issues if i.get("severity") == "high"]
        medium_issues = [i for i in self.issues if i.get("severity") == "medium"]
        low_issues = [i for i in self.issues if i.get("severity") == "low"]
        
        for severity, issues in [("HIGH", high_issues), ("MEDIUM", medium_issues), ("LOW", low_issues)]:
            if issues:
                report.append(f"## {severity} SEVERITY ({len(issues)} issues)")
                for issue in issues:
                    if issue["type"] == "dependency_vulnerability":
                        report.append(f"- 📦 {issue['package']} v{issue['version']}: {issue['vulnerability']}")
                    elif issue["type"] == "code_security_issue":
                        report.append(f"- 🔍 {issue['file']}:{issue['line']} - {issue['issue']}")
                report.append("")
        
        return "\n".join(report)


def main():
    """主函数"""
    checker = SecurityChecker()
    
    print("🔍 Running security checks...")
    
    # 检查依赖
    print("  Checking dependencies...")
    deps_ok = checker.check_dependencies()
    
    # 检查代码
    print("  Checking code...")
    code_ok = checker.check_code_security()
    
    # 生成报告
    report = checker.generate_report()
    print("\n" + report)
    
    # 根据结果退出
    if not (deps_ok and code_ok):
        sys.exit(1)
    
    print("✅ All security checks passed!")


if __name__ == "__main__":
    main()
```

## 性能问题诊断

### 1. 内存泄漏问题

**诊断工具**:

```python
"""内存泄漏诊断工具"""

import tracemalloc
import gc
import psutil
import asyncio
from typing import Dict, Any, List
import time
from functools import wraps


class MemoryProfiler:
    """内存分析器"""
    
    def __init__(self):
        self.snapshots: List[tracemalloc.Snapshot] = []
        self.process = psutil.Process()
    
    def start_profiling(self):
        """开始内存分析"""
        tracemalloc.start(25)  # 记录前25个调用栈帧
        gc.collect()  # 强制垃圾回收
    
    def take_snapshot(self, name: str = None):
        """拍摄内存快照"""
        snapshot = tracemalloc.take_snapshot()
        snapshot.name = name or f"snapshot_{len(self.snapshots)}"
        snapshot.timestamp = time.time()
        self.snapshots.append(snapshot)
        return snapshot
    
    def compare_snapshots(self, snap1_idx: int = -2, snap2_idx: int = -1) -> str:
        """比较两个快照"""
        if len(self.snapshots) < 2:
            return "Need at least 2 snapshots to compare"
        
        snap1 = self.snapshots[snap1_idx]
        snap2 = self.snapshots[snap2_idx]
        
        top_stats = snap2.compare_to(snap1, 'lineno')
        
        lines = [f"Memory comparison: {getattr(snap1, 'name', 'Unknown')} -> {getattr(snap2, 'name', 'Unknown')}"]
        lines.append("Top 10 memory differences:")
        
        for index, stat in enumerate(top_stats[:10], 1):
            lines.append(f"{index:2d}. {stat}")
        
        return "\n".join(lines)
    
    def get_memory_usage(self) -> Dict[str, Any]:
        """获取当前内存使用情况"""
        memory_info = self.process.memory_info()
        memory_percent = self.process.memory_percent()
        
        current, peak = tracemalloc.get_traced_memory()
        
        return {
            "rss_mb": memory_info.rss / 1024 / 1024,
            "vms_mb": memory_info.vms / 1024 / 1024,
            "memory_percent": memory_percent,
            "traced_current_mb": current / 1024 / 1024,
            "traced_peak_mb": peak / 1024 / 1024
        }


def memory_monitor(func):
    """内存监控装饰器"""
    @wraps(func)
    async def async_wrapper(*args, **kwargs):
        profiler = MemoryProfiler()
        profiler.start_profiling()
        
        profiler.take_snapshot(f"{func.__name__}_start")
        start_memory = profiler.get_memory_usage()
        
        try:
            result = await func(*args, **kwargs)
        finally:
            profiler.take_snapshot(f"{func.__name__}_end")
            end_memory = profiler.get_memory_usage()
            
            memory_diff = end_memory["rss_mb"] - start_memory["rss_mb"]
            if memory_diff > 10:  # 超过10MB增长
                print(f"⚠️  Memory warning in {func.__name__}: +{memory_diff:.2f}MB")
                print(profiler.compare_snapshots())
        
        return result
    
    @wraps(func)
    def sync_wrapper(*args, **kwargs):
        profiler = MemoryProfiler()
        profiler.start_profiling()
        
        profiler.take_snapshot(f"{func.__name__}_start")
        start_memory = profiler.get_memory_usage()
        
        try:
            result = func(*args, **kwargs)
        finally:
            profiler.take_snapshot(f"{func.__name__}_end")
            end_memory = profiler.get_memory_usage()
            
            memory_diff = end_memory["rss_mb"] - start_memory["rss_mb"]
            if memory_diff > 10:
                print(f"⚠️  Memory warning in {func.__name__}: +{memory_diff:.2f}MB")
                print(profiler.compare_snapshots())
        
        return result
    
    return async_wrapper if asyncio.iscoroutinefunction(func) else sync_wrapper


# 使用示例
@memory_monitor
async def potentially_leaky_function():
    """可能存在内存泄漏的函数"""
    data = []
    for i in range(100000):
        data.append(f"data_{i}" * 100)  # 创建大量字符串
    
    # 模拟一些处理
    await asyncio.sleep(0.1)
    
    # 故意不清理 data（可能导致内存泄漏）
    return len(data)
```

### 2. 异步性能问题

**问题**: 异步代码没有充分利用并发性

```python
"""异步性能优化示例"""

import asyncio
import aiohttp
import time
from typing import List, Dict, Any
from concurrent.futures import ThreadPoolExecutor


# ❌ 错误示例：串行执行异步操作
async def slow_api_calls_serial(urls: List[str]) -> List[Dict[str, Any]]:
    """串行 API 调用（慢）"""
    results = []
    async with aiohttp.ClientSession() as session:
        for url in urls:
            async with session.get(url) as response:
                data = await response.json()
                results.append(data)
    return results


# ✅ 正确示例：并发执行异步操作
async def fast_api_calls_concurrent(urls: List[str]) -> List[Dict[str, Any]]:
    """并发 API 调用（快）"""
    async with aiohttp.ClientSession() as session:
        async def fetch_url(url):
            async with session.get(url) as response:
                return await response.json()
        
        # 并发执行所有请求
        results = await asyncio.gather(*[fetch_url(url) for url in urls])
        return results


# ✅ 更好的示例：带限流的并发执行
class AsyncRateLimiter:
    """异步限流器"""
    
    def __init__(self, max_concurrent: int = 10, rate_limit: float = 1.0):
        self.semaphore = asyncio.Semaphore(max_concurrent)
        self.rate_limit = rate_limit
        self.last_call_time = 0.0
    
    async def __aenter__(self):
        await self.semaphore.acquire()
        
        # 实现速率限制
        now = time.time()
        time_since_last = now - self.last_call_time
        if time_since_last < self.rate_limit:
            await asyncio.sleep(self.rate_limit - time_since_last)
        
        self.last_call_time = time.time()
        return self
    
    async def __aexit__(self, exc_type, exc_val, exc_tb):
        self.semaphore.release()


async def optimized_api_calls(urls: List[str]) -> List[Dict[str, Any]]:
    """优化的 API 调用"""
    limiter = AsyncRateLimiter(max_concurrent=5, rate_limit=0.1)
    
    async def fetch_with_limit(session, url):
        async with limiter:
            try:
                async with session.get(url, timeout=aiohttp.ClientTimeout(total=10)) as response:
                    return {"url": url, "status": response.status, "data": await response.json()}
            except Exception as e:
                return {"url": url, "error": str(e)}
    
    async with aiohttp.ClientSession() as session:
        tasks = [fetch_with_limit(session, url) for url in urls]
        results = await asyncio.gather(*tasks, return_exceptions=True)
        
        # 处理异常结果
        clean_results = []
        for result in results:
            if isinstance(result, Exception):
                clean_results.append({"error": str(result)})
            else:
                clean_results.append(result)
        
        return clean_results
```

## 部署相关问题

### 1. Docker 构建问题

**问题**: 镜像构建慢、体积大

```dockerfile
# ❌ 低效的 Dockerfile
FROM python:3.11
COPY . /app
WORKDIR /app
RUN pip install -r requirements.txt
CMD ["python", "main.py"]
```

**✅ 优化的 Dockerfile**:

```dockerfile
# 多阶段构建
FROM python:3.11-slim as builder

# 安装系统依赖
RUN apt-get update && apt-get install -y \
    build-essential \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# 安装 uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

# 创建虚拟环境
WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev

# 生产阶段
FROM python:3.11-slim as runtime

# 只安装运行时依赖
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# 创建非 root 用户
RUN useradd --create-home --shell /bin/bash app
USER app
WORKDIR /home/app

# 复制虚拟环境
COPY --from=builder --chown=app:app /app/.venv /home/app/.venv
ENV PATH="/home/app/.venv/bin:$PATH"

# 复制应用代码
COPY --chown=app:app src/ ./src/
COPY --chown=app:app pyproject.toml ./

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# 启动应用
EXPOSE 8000
CMD ["python", "-m", "src.main"]
```

### 2. Kubernetes 部署问题

**问题**: Pod 启动失败、资源不足

```yaml
# ❌ 不完整的部署配置
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: my-app
  template:
    metadata:
      labels:
        app: my-app
    spec:
      containers:
      - name: my-app
        image: my-app:latest
        ports:
        - containerPort: 8000
```

**✅ 完整的生产配置**:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
  labels:
    app: my-app
    version: v1.0.0
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 1
      maxSurge: 1
  selector:
    matchLabels:
      app: my-app
  template:
    metadata:
      labels:
        app: my-app
        version: v1.0.0
      annotations:
        prometheus.io/scrape: "true"
        prometheus.io/port: "8000"
        prometheus.io/path: "/metrics"
    spec:
      # 安全上下文
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000
        fsGroup: 1000
      
      # 容器配置
      containers:
      - name: my-app
        image: my-app:v1.0.0
        imagePullPolicy: Always
        
        ports:
        - name: http
          containerPort: 8000
          protocol: TCP
        
        # 环境变量
        env:
        - name: ENVIRONMENT
          value: "production"
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: app-secrets
              key: database-url
        
        # 资源限制
        resources:
          requests:
            cpu: "100m"
            memory: "128Mi"
          limits:
            cpu: "500m"
            memory: "512Mi"
        
        # 健康检查
        livenessProbe:
          httpGet:
            path: /health
            port: http
          initialDelaySeconds: 30
          periodSeconds: 10
          timeoutSeconds: 5
          failureThreshold: 3
        
        readinessProbe:
          httpGet:
            path: /ready
            port: http
          initialDelaySeconds: 5
          periodSeconds: 5
          timeoutSeconds: 3
          failureThreshold: 3
        
        # 启动探针（Kubernetes 1.16+）
        startupProbe:
          httpGet:
            path: /health
            port: http
          initialDelaySeconds: 10
          periodSeconds: 5
          timeoutSeconds: 3
          failureThreshold: 30
        
        # 安全上下文
        securityContext:
          allowPrivilegeEscalation: false
          readOnlyRootFilesystem: true
          capabilities:
            drop:
            - ALL
        
        # 挂载卷
        volumeMounts:
        - name: tmp
          mountPath: /tmp
        - name: config
          mountPath: /app/config
          readOnly: true
      
      # 卷定义
      volumes:
      - name: tmp
        emptyDir: {}
      - name: config
        configMap:
          name: app-config
      
      # 调度配置
      affinity:
        podAntiAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            podAffinityTerm:
              labelSelector:
                matchExpressions:
                - key: app
                  operator: In
                  values:
                  - my-app
              topologyKey: kubernetes.io/hostname

---
apiVersion: v1
kind: Service
metadata:
  name: my-app
  labels:
    app: my-app
spec:
  type: ClusterIP
  ports:
  - port: 80
    targetPort: http
    protocol: TCP
    name: http
  selector:
    app: my-app

---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: my-app
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
    cert-manager.io/cluster-issuer: "letsencrypt-prod"
spec:
  tls:
  - hosts:
    - my-app.example.com
    secretName: my-app-tls
  rules:
  - host: my-app.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: my-app
            port:
              number: 80
```

## 最佳实践总结

### 1. 开发流程最佳实践

```mermaid
flowchart TD
    A[功能需求] --> B[设计方案]
    B --> C[编写测试]
    C --> D[实现功能]
    D --> E[代码审查]
    E --> F[集成测试]
    F --> G[部署测试环境]
    G --> H[用户验收测试]
    H --> I[部署生产环境]
    I --> J[监控和维护]
    
    E -->|不通过| C
    F -->|失败| D
    H -->|不通过| G
```

### 2. 代码质量检查清单

```python
"""代码质量检查清单实现"""

from typing import Dict, List, Any
import subprocess
import json
from pathlib import Path


class QualityGate:
    """质量门禁检查器"""
    
    def __init__(self):
        self.checks = {
            "formatting": self._check_formatting,
            "linting": self._check_linting,
            "type_checking": self._check_type_checking,
            "testing": self._check_testing,
            "coverage": self._check_coverage,
            "security": self._check_security,
        }
        self.results: Dict[str, Dict[str, Any]] = {}
    
    def run_all_checks(self) -> bool:
        """运行所有检查"""
        all_passed = True
        
        for check_name, check_func in self.checks.items():
            print(f"🔍 Running {check_name} check...")
            try:
                passed, message = check_func()
                self.results[check_name] = {
                    "passed": passed,
                    "message": message
                }
                
                if passed:
                    print(f"✅ {check_name}: PASS")
                else:
                    print(f"❌ {check_name}: FAIL - {message}")
                    all_passed = False
                    
            except Exception as e:
                print(f"💥 {check_name}: ERROR - {str(e)}")
                self.results[check_name] = {
                    "passed": False,
                    "message": f"Check failed with error: {str(e)}"
                }
                all_passed = False
        
        return all_passed
    
    def _check_formatting(self) -> tuple[bool, str]:
        """检查代码格式"""
        result = subprocess.run(
            ["uv", "run", "ruff", "format", "--check", "."],
            capture_output=True,
            text=True
        )
        return result.returncode == 0, result.stdout or result.stderr
    
    def _check_linting(self) -> tuple[bool, str]:
        """检查代码规范"""
        result = subprocess.run(
            ["uv", "run", "ruff", "check", "."],
            capture_output=True,
            text=True
        )
        return result.returncode == 0, result.stdout or result.stderr
    
    def _check_type_checking(self) -> tuple[bool, str]:
        """检查类型注解"""
        result = subprocess.run(
            ["uv", "run", "mypy", "src/"],
            capture_output=True,
            text=True
        )
        return result.returncode == 0, result.stdout or result.stderr
    
    def _check_testing(self) -> tuple[bool, str]:
        """检查测试"""
        result = subprocess.run(
            ["uv", "run", "pytest", "tests/", "-v"],
            capture_output=True,
            text=True
        )
        return result.returncode == 0, result.stdout or result.stderr
    
    def _check_coverage(self) -> tuple[bool, str]:
        """检查测试覆盖率"""
        result = subprocess.run(
            ["uv", "run", "pytest", "tests/", "--cov=src", "--cov-report=json"],
            capture_output=True,
            text=True
        )
        
        if result.returncode != 0:
            return False, "Tests failed"
        
        # 检查覆盖率
        try:
            with open("coverage.json", "r") as f:
                coverage_data = json.load(f)
                coverage_percent = coverage_data["totals"]["percent_covered"]
                
                if coverage_percent < 80:
                    return False, f"Coverage {coverage_percent:.1f}% < 80%"
                
                return True, f"Coverage: {coverage_percent:.1f}%"
                
        except (FileNotFoundError, json.JSONDecodeError, KeyError):
            return False, "Failed to read coverage report"
    
    def _check_security(self) -> tuple[bool, str]:
        """检查安全性"""
        # 检查依赖漏洞
        safety_result = subprocess.run(
            ["uv", "run", "safety", "check"],
            capture_output=True,
            text=True
        )
        
        if safety_result.returncode != 0:
            return False, "Security vulnerabilities found in dependencies"
        
        # 检查代码安全
        bandit_result = subprocess.run(
            ["uv", "run", "bandit", "-r", "src/", "-ll"],
            capture_output=True,
            text=True
        )
        
        if bandit_result.returncode != 0:
            return False, "Security issues found in code"
        
        return True, "No security issues found"
    
    def generate_report(self) -> str:
        """生成质量报告"""
        passed_checks = sum(1 for result in self.results.values() if result["passed"])
        total_checks = len(self.results)
        
        report = [
            "📊 Quality Gate Report",
            "=" * 50,
            f"Passed: {passed_checks}/{total_checks}",
            ""
        ]
        
        for check_name, result in self.results.items():
            status = "✅ PASS" if result["passed"] else "❌ FAIL"
            report.append(f"{check_name:15} {status}")
            if not result["passed"]:
                report.append(f"                └─ {result['message']}")
        
        return "\n".join(report)


def main():
    """主函数"""
    quality_gate = QualityGate()
    
    print("🚀 Running quality gate checks...\n")
    
    all_passed = quality_gate.run_all_checks()
    
    print("\n" + quality_gate.generate_report())
    
    if all_passed:
        print("\n🎉 All quality checks passed!")
        exit(0)
    else:
        print("\n💥 Some quality checks failed!")
        exit(1)


if __name__ == "__main__":
    main()
```

### 3. 部署前检查清单

- [ ] 所有测试通过
- [ ] 代码覆盖率 ≥ 80%
- [ ] 无安全漏洞
- [ ] 性能基准测试通过
- [ ] 文档更新完整
- [ ] 版本号正确标记
- [ ] 数据库迁移脚本准备
- [ ] 回滚方案准备
- [ ] 监控告警配置
- [ ] 日志聚合配置

这套完整的 Python CI/CD 工具开发教程到此结束。通过10个章节的深入讲解，我们覆盖了从环境搭建到生产部署的全流程，希望能帮助开发者构建高质量、可靠的 CI/CD 自动化工具。

---

*教程完成于 2025年11月30日*