# 真实项目案例

> 完整的 Python CI/CD 工具开发实战

## 目录
- [项目概述](#项目概述)
- [项目架构设计](#项目架构设计)
- [核心功能实现](#核心功能实现)
- [部署与集成](#部署与集成)
- [监控与运维](#监控与运维)
- [性能优化实战](#性能优化实战)
- [问题解决案例](#问题解决案例)
- [经验总结](#经验总结)

## 项目概述

### CloudDeploy：云原生部署自动化工具

一个生产级别的 CI/CD 自动化部署工具，支持 Kubernetes、Docker Compose 等多种部署目标。

```mermaid
graph TB
    A[开发者推送代码] --> B[Webhook 触发]
    B --> C[代码检出]
    C --> D[单元测试]
    D --> E[代码质量检查]
    E --> F[构建 Docker 镜像]
    F --> G[安全扫描]
    G --> H[部署到测试环境]
    H --> I[集成测试]
    I --> J{测试通过?}
    J -->|是| K[部署到生产环境]
    J -->|否| L[通知开发者]
    K --> M[健康检查]
    M --> N[部署完成]
```

### 技术栈选择

- **核心框架**: FastAPI + SQLAlchemy + Celery
- **数据库**: PostgreSQL + Redis
- **消息队列**: RabbitMQ
- **容器化**: Docker + Kubernetes
- **监控**: Prometheus + Grafana
- **日志**: ELK Stack

## 项目架构设计

### 整体架构图

```mermaid
graph TB
    subgraph "客户端层"
        CLI[CLI 工具]
        WebUI[Web 界面]
        API[REST API]
    end
    
    subgraph "应用层"
        Gateway[API 网关]
        Auth[认证服务]
        Pipeline[流水线服务]
        Deploy[部署服务]
        Monitor[监控服务]
    end
    
    subgraph "基础设施层"
        DB[(PostgreSQL)]
        Cache[(Redis)]
        MQ[RabbitMQ]
        Storage[对象存储]
    end
    
    subgraph "部署目标"
        K8s[Kubernetes]
        Docker[Docker Compose]
        VM[虚拟机]
    end
    
    CLI --> Gateway
    WebUI --> Gateway
    API --> Gateway
    
    Gateway --> Auth
    Gateway --> Pipeline
    Gateway --> Deploy
    Gateway --> Monitor
    
    Pipeline --> DB
    Pipeline --> Cache
    Pipeline --> MQ
    
    Deploy --> K8s
    Deploy --> Docker
    Deploy --> VM
```

### 核心模块设计

```python
"""CloudDeploy 核心架构设计"""

from abc import ABC, abstractmethod
from typing import Dict, Any, List, Optional
from dataclasses import dataclass
from enum import Enum
import asyncio
from sqlalchemy.ext.asyncio import AsyncSession
from pydantic import BaseModel


class DeploymentStrategy(Enum):
    """部署策略"""
    BLUE_GREEN = "blue_green"
    ROLLING = "rolling"
    CANARY = "canary"
    RECREATE = "recreate"


class EnvironmentType(Enum):
    """环境类型"""
    DEVELOPMENT = "development"
    TESTING = "testing"
    STAGING = "staging"
    PRODUCTION = "production"


@dataclass
class DeploymentConfig:
    """部署配置"""
    app_name: str
    version: str
    environment: EnvironmentType
    strategy: DeploymentStrategy
    replicas: int
    resources: Dict[str, Any]
    env_vars: Dict[str, str]
    health_check: Dict[str, Any]
    rollback_config: Dict[str, Any]


class DeploymentProvider(ABC):
    """部署提供者抽象接口"""
    
    @abstractmethod
    async def validate_config(self, config: DeploymentConfig) -> bool:
        """验证部署配置"""
        pass
    
    @abstractmethod
    async def deploy(self, config: DeploymentConfig) -> str:
        """执行部署"""
        pass
    
    @abstractmethod
    async def rollback(self, deployment_id: str, target_version: str = None) -> bool:
        """回滚部署"""
        pass
    
    @abstractmethod
    async def get_deployment_status(self, deployment_id: str) -> Dict[str, Any]:
        """获取部署状态"""
        pass
    
    @abstractmethod
    async def scale(self, deployment_id: str, replicas: int) -> bool:
        """扩缩容"""
        pass


class KubernetesProvider(DeploymentProvider):
    """Kubernetes 部署提供者"""
    
    def __init__(self, kubeconfig_path: str, namespace: str = "default"):
        self.kubeconfig_path = kubeconfig_path
        self.namespace = namespace
        self._k8s_client = None
    
    async def validate_config(self, config: DeploymentConfig) -> bool:
        """验证 K8s 部署配置"""
        # 验证必要字段
        if not config.app_name or not config.version:
            return False
        
        # 验证资源配置
        if not config.resources:
            return False
        
        # 验证副本数
        if config.replicas < 1:
            return False
        
        return True
    
    async def deploy(self, config: DeploymentConfig) -> str:
        """执行 K8s 部署"""
        deployment_manifest = self._generate_deployment_manifest(config)
        service_manifest = self._generate_service_manifest(config)
        
        # 应用部署配置
        deployment_id = await self._apply_k8s_resources([
            deployment_manifest,
            service_manifest
        ])
        
        # 等待部署就绪
        await self._wait_for_deployment_ready(deployment_id)
        
        return deployment_id
    
    def _generate_deployment_manifest(self, config: DeploymentConfig) -> Dict[str, Any]:
        """生成 Deployment 清单"""
        return {
            "apiVersion": "apps/v1",
            "kind": "Deployment",
            "metadata": {
                "name": f"{config.app_name}-{config.version}",
                "namespace": self.namespace,
                "labels": {
                    "app": config.app_name,
                    "version": config.version,
                    "environment": config.environment.value
                }
            },
            "spec": {
                "replicas": config.replicas,
                "strategy": self._get_k8s_strategy(config.strategy),
                "selector": {
                    "matchLabels": {
                        "app": config.app_name,
                        "version": config.version
                    }
                },
                "template": {
                    "metadata": {
                        "labels": {
                            "app": config.app_name,
                            "version": config.version
                        }
                    },
                    "spec": {
                        "containers": [{
                            "name": config.app_name,
                            "image": f"{config.app_name}:{config.version}",
                            "ports": [{"containerPort": 8080}],
                            "env": [
                                {"name": k, "value": v} 
                                for k, v in config.env_vars.items()
                            ],
                            "resources": config.resources,
                            "livenessProbe": config.health_check.get("liveness"),
                            "readinessProbe": config.health_check.get("readiness")
                        }]
                    }
                }
            }
        }
    
    def _get_k8s_strategy(self, strategy: DeploymentStrategy) -> Dict[str, Any]:
        """转换为 K8s 部署策略"""
        strategy_map = {
            DeploymentStrategy.ROLLING: {
                "type": "RollingUpdate",
                "rollingUpdate": {
                    "maxUnavailable": "25%",
                    "maxSurge": "25%"
                }
            },
            DeploymentStrategy.RECREATE: {
                "type": "Recreate"
            }
        }
        return strategy_map.get(strategy, strategy_map[DeploymentStrategy.ROLLING])
    
    async def _apply_k8s_resources(self, manifests: List[Dict[str, Any]]) -> str:
        """应用 K8s 资源"""
        # 实际实现中会使用 kubernetes-client
        # 这里只是示例
        import uuid
        deployment_id = str(uuid.uuid4())
        
        # 模拟应用资源
        await asyncio.sleep(2)
        
        return deployment_id
    
    async def _wait_for_deployment_ready(self, deployment_id: str):
        """等待部署就绪"""
        # 轮询检查部署状态
        for _ in range(30):  # 最多等待5分钟
            status = await self.get_deployment_status(deployment_id)
            if status.get("ready", False):
                return
            await asyncio.sleep(10)
        
        raise TimeoutError("Deployment not ready within timeout")


class PipelineEngine:
    """流水线执行引擎"""
    
    def __init__(self, db_session: AsyncSession):
        self.db_session = db_session
        self.deployment_providers = {
            "kubernetes": KubernetesProvider("/path/to/kubeconfig"),
            "docker-compose": DockerComposeProvider()  # 假设实现了这个类
        }
    
    async def execute_pipeline(self, pipeline_config: Dict[str, Any]) -> str:
        """执行流水线"""
        pipeline_id = await self._create_pipeline_execution(pipeline_config)
        
        try:
            # 执行各个阶段
            for stage in pipeline_config["stages"]:
                await self._execute_stage(pipeline_id, stage)
            
            await self._update_pipeline_status(pipeline_id, "success")
            
        except Exception as e:
            await self._update_pipeline_status(pipeline_id, "failed", str(e))
            raise
        
        return pipeline_id
    
    async def _execute_stage(self, pipeline_id: str, stage_config: Dict[str, Any]):
        """执行单个阶段"""
        stage_type = stage_config["type"]
        
        if stage_type == "deploy":
            await self._execute_deploy_stage(pipeline_id, stage_config)
        elif stage_type == "test":
            await self._execute_test_stage(pipeline_id, stage_config)
        elif stage_type == "build":
            await self._execute_build_stage(pipeline_id, stage_config)
        else:
            raise ValueError(f"Unknown stage type: {stage_type}")
    
    async def _execute_deploy_stage(self, pipeline_id: str, stage_config: Dict[str, Any]):
        """执行部署阶段"""
        provider_name = stage_config.get("provider", "kubernetes")
        deployment_config = DeploymentConfig(**stage_config["config"])
        
        provider = self.deployment_providers.get(provider_name)
        if not provider:
            raise ValueError(f"Unknown deployment provider: {provider_name}")
        
        # 验证配置
        if not await provider.validate_config(deployment_config):
            raise ValueError("Invalid deployment configuration")
        
        # 执行部署
        deployment_id = await provider.deploy(deployment_config)
        
        # 记录部署信息
        await self._record_deployment(pipeline_id, deployment_id, deployment_config)
```

## 核心功能实现

### 1. Webhook 处理系统

```python
"""Webhook 处理系统实现"""

from fastapi import FastAPI, Request, HTTPException, BackgroundTasks
from pydantic import BaseModel
import hashlib
import hmac
import json
from typing import Dict, Any
import asyncio


class WebhookPayload(BaseModel):
    """Webhook 载荷"""
    repository: Dict[str, Any]
    ref: str
    commits: List[Dict[str, Any]]
    pusher: Dict[str, Any]


class WebhookProcessor:
    """Webhook 处理器"""
    
    def __init__(self, secret_key: str, pipeline_engine: PipelineEngine):
        self.secret_key = secret_key
        self.pipeline_engine = pipeline_engine
    
    def verify_signature(self, payload: bytes, signature: str) -> bool:
        """验证 Webhook 签名"""
        expected_signature = hmac.new(
            self.secret_key.encode(),
            payload,
            hashlib.sha256
        ).hexdigest()
        
        return hmac.compare_digest(f"sha256={expected_signature}", signature)
    
    async def process_push_event(self, payload: WebhookPayload) -> str:
        """处理推送事件"""
        # 检查是否需要触发构建
        if not self._should_trigger_build(payload):
            return "Build skipped"
        
        # 构建流水线配置
        pipeline_config = await self._build_pipeline_config(payload)
        
        # 异步执行流水线
        pipeline_id = await self.pipeline_engine.execute_pipeline(pipeline_config)
        
        return pipeline_id
    
    def _should_trigger_build(self, payload: WebhookPayload) -> bool:
        """判断是否应该触发构建"""
        # 检查分支
        if payload.ref not in ["refs/heads/main", "refs/heads/develop"]:
            return False
        
        # 检查提交信息
        for commit in payload.commits:
            if "[skip ci]" in commit.get("message", ""):
                return False
        
        return True
    
    async def _build_pipeline_config(self, payload: WebhookPayload) -> Dict[str, Any]:
        """构建流水线配置"""
        branch = payload.ref.replace("refs/heads/", "")
        repo_name = payload.repository["name"]
        
        # 根据分支确定环境
        environment = "production" if branch == "main" else "staging"
        
        return {
            "name": f"{repo_name}-{branch}-pipeline",
            "repository": payload.repository["clone_url"],
            "branch": branch,
            "environment": environment,
            "stages": [
                {
                    "name": "checkout",
                    "type": "git",
                    "config": {
                        "url": payload.repository["clone_url"],
                        "ref": payload.ref
                    }
                },
                {
                    "name": "build",
                    "type": "docker",
                    "config": {
                        "dockerfile": "Dockerfile",
                        "tag": f"{repo_name}:latest"
                    }
                },
                {
                    "name": "test",
                    "type": "test",
                    "config": {
                        "command": "pytest tests/ --cov=src/"
                    }
                },
                {
                    "name": "deploy",
                    "type": "deploy",
                    "provider": "kubernetes",
                    "config": {
                        "app_name": repo_name,
                        "version": "latest",
                        "environment": environment,
                        "strategy": "rolling",
                        "replicas": 3 if environment == "production" else 1,
                        "resources": {
                            "requests": {"cpu": "100m", "memory": "128Mi"},
                            "limits": {"cpu": "500m", "memory": "512Mi"}
                        },
                        "env_vars": {
                            "ENVIRONMENT": environment,
                            "LOG_LEVEL": "info"
                        },
                        "health_check": {
                            "liveness": {
                                "httpGet": {"path": "/health", "port": 8080},
                                "initialDelaySeconds": 30,
                                "periodSeconds": 10
                            },
                            "readiness": {
                                "httpGet": {"path": "/ready", "port": 8080},
                                "initialDelaySeconds": 5,
                                "periodSeconds": 5
                            }
                        }
                    }
                }
            ]
        }


app = FastAPI()
webhook_processor = WebhookProcessor("your-secret-key", pipeline_engine)


@app.post("/webhook/github")
async def github_webhook(request: Request, background_tasks: BackgroundTasks):
    """GitHub Webhook 端点"""
    # 获取签名
    signature = request.headers.get("X-Hub-Signature-256")
    if not signature:
        raise HTTPException(status_code=400, detail="Missing signature")
    
    # 获取载荷
    payload_bytes = await request.body()
    
    # 验证签名
    if not webhook_processor.verify_signature(payload_bytes, signature):
        raise HTTPException(status_code=403, detail="Invalid signature")
    
    # 解析载荷
    payload_data = json.loads(payload_bytes)
    
    # 检查事件类型
    event_type = request.headers.get("X-GitHub-Event")
    if event_type != "push":
        return {"message": "Event ignored"}
    
    # 处理推送事件
    webhook_payload = WebhookPayload(**payload_data)
    
    # 后台处理
    background_tasks.add_task(
        webhook_processor.process_push_event, 
        webhook_payload
    )
    
    return {"message": "Webhook processed"}
```

### 2. 配置管理系统

```python
"""配置管理系统实现"""

import yaml
from pathlib import Path
from typing import Dict, Any, Optional
from pydantic import BaseSettings, Field
from functools import lru_cache


class DatabaseConfig(BaseSettings):
    """数据库配置"""
    host: str = Field("localhost", env="DB_HOST")
    port: int = Field(5432, env="DB_PORT")
    database: str = Field("clouddeploy", env="DB_NAME")
    username: str = Field("postgres", env="DB_USER")
    password: str = Field("password", env="DB_PASSWORD")
    
    @property
    def url(self) -> str:
        return f"postgresql+asyncpg://{self.username}:{self.password}@{self.host}:{self.port}/{self.database}"


class RedisConfig(BaseSettings):
    """Redis 配置"""
    host: str = Field("localhost", env="REDIS_HOST")
    port: int = Field(6379, env="REDIS_PORT")
    database: int = Field(0, env="REDIS_DB")
    password: Optional[str] = Field(None, env="REDIS_PASSWORD")
    
    @property
    def url(self) -> str:
        if self.password:
            return f"redis://:{self.password}@{self.host}:{self.port}/{self.database}"
        return f"redis://{self.host}:{self.port}/{self.database}"


class KubernetesConfig(BaseSettings):
    """Kubernetes 配置"""
    kubeconfig_path: str = Field("~/.kube/config", env="KUBECONFIG")
    default_namespace: str = Field("default", env="K8S_NAMESPACE")
    timeout: int = Field(300, env="K8S_TIMEOUT")


class AppConfig(BaseSettings):
    """应用配置"""
    debug: bool = Field(False, env="DEBUG")
    log_level: str = Field("INFO", env="LOG_LEVEL")
    secret_key: str = Field("your-secret-key", env="SECRET_KEY")
    webhook_secret: str = Field("webhook-secret", env="WEBHOOK_SECRET")
    
    # 数据库配置
    database: DatabaseConfig = DatabaseConfig()
    
    # 缓存配置
    redis: RedisConfig = RedisConfig()
    
    # Kubernetes 配置
    kubernetes: KubernetesConfig = KubernetesConfig()
    
    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"


@lru_cache()
def get_app_config() -> AppConfig:
    """获取应用配置（缓存）"""
    return AppConfig()


class DynamicConfigManager:
    """动态配置管理器"""
    
    def __init__(self, config_file: Path):
        self.config_file = config_file
        self._config_cache: Dict[str, Any] = {}
        self._load_config()
    
    def _load_config(self):
        """加载配置文件"""
        if self.config_file.exists():
            with open(self.config_file, 'r', encoding='utf-8') as f:
                self._config_cache = yaml.safe_load(f) or {}
    
    def get(self, key: str, default: Any = None) -> Any:
        """获取配置值"""
        keys = key.split('.')
        value = self._config_cache
        
        for k in keys:
            if isinstance(value, dict) and k in value:
                value = value[k]
            else:
                return default
        
        return value
    
    def set(self, key: str, value: Any) -> None:
        """设置配置值"""
        keys = key.split('.')
        config = self._config_cache
        
        # 创建嵌套结构
        for k in keys[:-1]:
            if k not in config or not isinstance(config[k], dict):
                config[k] = {}
            config = config[k]
        
        config[keys[-1]] = value
        self._save_config()
    
    def _save_config(self):
        """保存配置到文件"""
        with open(self.config_file, 'w', encoding='utf-8') as f:
            yaml.dump(self._config_cache, f, default_flow_style=False, indent=2)
    
    def reload(self):
        """重新加载配置"""
        self._load_config()
    
    def get_all(self) -> Dict[str, Any]:
        """获取所有配置"""
        return self._config_cache.copy()
```

### 3. 任务队列系统

```python
"""基于 Celery 的任务队列系统"""

from celery import Celery
from celery.result import AsyncResult
from typing import Dict, Any, Optional
import asyncio
import json
from datetime import datetime, timedelta


# Celery 应用配置
celery_app = Celery(
    'clouddeploy',
    broker='redis://localhost:6379/0',
    backend='redis://localhost:6379/0'
)

celery_app.conf.update(
    task_serializer='json',
    accept_content=['json'],
    result_serializer='json',
    timezone='UTC',
    enable_utc=True,
    task_track_started=True,
    task_time_limit=30 * 60,  # 30 minutes
    task_soft_time_limit=25 * 60,  # 25 minutes
    worker_prefetch_multiplier=1,
    result_expires=3600,  # 1 hour
)


@celery_app.task(bind=True, max_retries=3)
def execute_deployment_task(self, deployment_config: Dict[str, Any]) -> Dict[str, Any]:
    """执行部署任务"""
    try:
        # 这里会调用实际的部署逻辑
        # 为了示例简化，我们模拟部署过程
        
        # 更新任务状态
        self.update_state(
            state='PROGRESS',
            meta={'current': 1, 'total': 4, 'status': 'Starting deployment...'}
        )
        
        import time
        time.sleep(5)  # 模拟部署时间
        
        self.update_state(
            state='PROGRESS', 
            meta={'current': 2, 'total': 4, 'status': 'Building application...'}
        )
        
        time.sleep(10)
        
        self.update_state(
            state='PROGRESS',
            meta={'current': 3, 'total': 4, 'status': 'Deploying to cluster...'}
        )
        
        time.sleep(8)
        
        self.update_state(
            state='PROGRESS',
            meta={'current': 4, 'total': 4, 'status': 'Verifying deployment...'}
        )
        
        time.sleep(3)
        
        return {
            'deployment_id': 'dep-12345',
            'status': 'success',
            'deployed_at': datetime.utcnow().isoformat(),
            'app_name': deployment_config.get('app_name'),
            'version': deployment_config.get('version')
        }
        
    except Exception as exc:
        # 重试机制
        if self.request.retries < self.max_retries:
            # 指数退避
            countdown = 2 ** self.request.retries
            self.retry(countdown=countdown, exc=exc)
        
        # 记录失败
        return {
            'status': 'failed',
            'error': str(exc),
            'failed_at': datetime.utcnow().isoformat()
        }


@celery_app.task
def cleanup_old_deployments(days: int = 7) -> Dict[str, Any]:
    """清理旧部署任务"""
    cutoff_date = datetime.utcnow() - timedelta(days=days)
    
    # 这里实现清理逻辑
    # 删除过期的部署记录、日志等
    
    return {
        'status': 'completed',
        'cleaned_before': cutoff_date.isoformat(),
        'cleaned_count': 0  # 实际清理的数量
    }


@celery_app.task
def health_check_task() -> Dict[str, Any]:
    """健康检查任务"""
    try:
        # 检查各种服务的健康状态
        checks = {
            'database': check_database_health(),
            'redis': check_redis_health(),
            'kubernetes': check_k8s_health()
        }
        
        all_healthy = all(checks.values())
        
        return {
            'status': 'healthy' if all_healthy else 'unhealthy',
            'checks': checks,
            'timestamp': datetime.utcnow().isoformat()
        }
        
    except Exception as exc:
        return {
            'status': 'error',
            'error': str(exc),
            'timestamp': datetime.utcnow().isoformat()
        }


def check_database_health() -> bool:
    """检查数据库健康状态"""
    # 实现数据库连接检查
    return True


def check_redis_health() -> bool:
    """检查 Redis 健康状态"""
    # 实现 Redis 连接检查
    return True


def check_k8s_health() -> bool:
    """检查 Kubernetes 健康状态"""
    # 实现 K8s 集群连接检查
    return True


class TaskManager:
    """任务管理器"""
    
    @staticmethod
    def submit_deployment(deployment_config: Dict[str, Any]) -> str:
        """提交部署任务"""
        result = execute_deployment_task.delay(deployment_config)
        return result.id
    
    @staticmethod
    def get_task_status(task_id: str) -> Dict[str, Any]:
        """获取任务状态"""
        result = AsyncResult(task_id, app=celery_app)
        
        if result.state == 'PENDING':
            response = {
                'state': result.state,
                'status': 'Task is waiting to be processed'
            }
        elif result.state == 'PROGRESS':
            response = {
                'state': result.state,
                'current': result.info.get('current', 0),
                'total': result.info.get('total', 1),
                'status': result.info.get('status', '')
            }
        elif result.state == 'SUCCESS':
            response = {
                'state': result.state,
                'result': result.result
            }
        else:  # FAILURE
            response = {
                'state': result.state,
                'error': str(result.info)
            }
        
        return response
    
    @staticmethod
    def cancel_task(task_id: str) -> bool:
        """取消任务"""
        celery_app.control.revoke(task_id, terminate=True)
        return True
    
    @staticmethod
    def get_active_tasks() -> List[Dict[str, Any]]:
        """获取活跃任务列表"""
        inspect = celery_app.control.inspect()
        active_tasks = inspect.active()
        
        if not active_tasks:
            return []
        
        all_tasks = []
        for worker, tasks in active_tasks.items():
            for task in tasks:
                all_tasks.append({
                    'id': task['id'],
                    'name': task['name'],
                    'worker': worker,
                    'args': task.get('args', []),
                    'kwargs': task.get('kwargs', {}),
                    'time_start': task.get('time_start')
                })
        
        return all_tasks


# Celery Beat 定时任务配置
from celery.schedules import crontab

celery_app.conf.beat_schedule = {
    'health-check-every-5-minutes': {
        'task': 'tasks.health_check_task',
        'schedule': crontab(minute='*/5'),
    },
    'cleanup-old-deployments-daily': {
        'task': 'tasks.cleanup_old_deployments',
        'schedule': crontab(hour=2, minute=0),  # 每天凌晨2点
        'kwargs': {'days': 7}
    },
}
```

继续下一部分...