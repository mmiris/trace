# CI/CD 工具开发专题

> 构建高质量、可扩展的 CI/CD 自动化工具

## 目录
- [CI 工具设计原则](#ci-工具设计原则)
- [架构设计模式](#架构设计模式)
- [核心组件开发](#核心组件开发)
- [常用集成库](#常用集成库)
- [配置管理](#配置管理)
- [错误处理策略](#错误处理策略)
- [日志与监控](#日志与监控)
- [扩展性设计](#扩展性设计)

## CI 工具设计原则

### SOLID 原则在 CI 工具中的应用

```mermaid
graph TD
    A[SOLID 原则] --> B[单一职责<br/>Single Responsibility]
    A --> C[开闭原则<br/>Open/Closed]
    A --> D[里氏替换<br/>Liskov Substitution]
    A --> E[接口隔离<br/>Interface Segregation]
    A --> F[依赖倒置<br/>Dependency Inversion]
    
    B --> B1[每个类只负责一个功能]
    C --> C1[对扩展开放，对修改关闭]
    D --> D1[子类可以替换父类]
    E --> E1[客户端不应依赖不需要的接口]
    F --> F1[高层模块不依赖低层模块]
```

### 设计原则实践

```python
# 单一职责原则示例
class GitRepository:
    """专门负责 Git 操作的类"""
    
    def clone(self, url: str, path: Path) -> None:
        """克隆仓库"""
        pass
    
    def checkout(self, branch: str) -> None:
        """切换分支"""
        pass
    
    def get_commit_info(self, commit_hash: str) -> CommitInfo:
        """获取提交信息"""
        pass


class DockerBuilder:
    """专门负责 Docker 构建的类"""
    
    def build_image(self, dockerfile: Path, tag: str) -> str:
        """构建镜像"""
        pass
    
    def push_image(self, tag: str) -> None:
        """推送镜像"""
        pass


# 开闭原则示例
from abc import ABC, abstractmethod

class DeploymentProvider(ABC):
    """部署提供者抽象基类"""
    
    @abstractmethod
    async def deploy(self, config: DeploymentConfig) -> DeploymentResult:
        pass


class KubernetesProvider(DeploymentProvider):
    """Kubernetes 部署提供者"""
    
    async def deploy(self, config: DeploymentConfig) -> DeploymentResult:
        # Kubernetes 特定的部署逻辑
        pass


class DockerComposeProvider(DeploymentProvider):
    """Docker Compose 部署提供者"""
    
    async def deploy(self, config: DeploymentConfig) -> DeploymentResult:
        # Docker Compose 特定的部署逻辑
        pass
```

## 架构设计模式

### 插件架构模式

```python
"""插件架构实现示例"""

from typing import Dict, Type, Any
import importlib
import inspect
from abc import ABC, abstractmethod


class PluginInterface(ABC):
    """插件接口定义"""
    
    @property
    @abstractmethod
    def name(self) -> str:
        pass
    
    @abstractmethod
    async def execute(self, context: Dict[str, Any]) -> Dict[str, Any]:
        pass


class PluginRegistry:
    """插件注册表"""
    
    def __init__(self):
        self._plugins: Dict[str, Type[PluginInterface]] = {}
    
    def register(self, plugin_class: Type[PluginInterface]) -> None:
        """注册插件"""
        plugin_instance = plugin_class()
        self._plugins[plugin_instance.name] = plugin_class
    
    def get_plugin(self, name: str) -> Type[PluginInterface]:
        """获取插件"""
        if name not in self._plugins:
            raise ValueError(f"Plugin '{name}' not found")
        return self._plugins[name]
    
    def list_plugins(self) -> list[str]:
        """列出所有插件"""
        return list(self._plugins.keys())
    
    def auto_discover(self, package_name: str) -> None:
        """自动发现插件"""
        try:
            module = importlib.import_module(package_name)
            for name, obj in inspect.getmembers(module):
                if (inspect.isclass(obj) and 
                    issubclass(obj, PluginInterface) and 
                    obj is not PluginInterface):
                    self.register(obj)
        except ImportError:
            pass


# 插件示例
class GitClonePlugin(PluginInterface):
    """Git 克隆插件"""
    
    @property
    def name(self) -> str:
        return "git_clone"
    
    async def execute(self, context: Dict[str, Any]) -> Dict[str, Any]:
        repo_url = context["repo_url"]
        target_dir = context["target_dir"]
        
        # 执行 git clone 逻辑
        result = await self._clone_repository(repo_url, target_dir)
        
        return {
            "status": "success",
            "cloned_path": result["path"],
            "commit_hash": result["commit"]
        }
    
    async def _clone_repository(self, url: str, path: str) -> Dict[str, Any]:
        # 实际的克隆实现
        pass


# 使用示例
async def main():
    registry = PluginRegistry()
    registry.register(GitClonePlugin)
    
    # 自动发现插件
    registry.auto_discover("ci_tools.plugins")
    
    # 执行插件
    git_plugin_class = registry.get_plugin("git_clone")
    git_plugin = git_plugin_class()
    
    context = {
        "repo_url": "https://github.com/user/repo.git",
        "target_dir": "/tmp/repo"
    }
    
    result = await git_plugin.execute(context)
    print(f"Clone result: {result}")
```

### 管道模式 (Pipeline Pattern)

```python
"""CI 管道模式实现"""

from typing import List, Dict, Any, Optional
from enum import Enum
import asyncio
from dataclasses import dataclass
from datetime import datetime


class StageStatus(Enum):
    PENDING = "pending"
    RUNNING = "running"
    SUCCESS = "success"
    FAILED = "failed"
    SKIPPED = "skipped"


@dataclass
class StageResult:
    status: StageStatus
    message: str
    duration: float
    artifacts: Dict[str, Any] = None
    
    def __post_init__(self):
        if self.artifacts is None:
            self.artifacts = {}


class PipelineStage(ABC):
    """管道阶段抽象基类"""
    
    def __init__(self, name: str, retry_count: int = 0):
        self.name = name
        self.retry_count = retry_count
        self.status = StageStatus.PENDING
    
    @abstractmethod
    async def execute(self, context: Dict[str, Any]) -> StageResult:
        pass
    
    async def run(self, context: Dict[str, Any]) -> StageResult:
        """执行阶段，包含重试逻辑"""
        attempts = 0
        last_error = None
        
        while attempts <= self.retry_count:
            try:
                start_time = datetime.now()
                self.status = StageStatus.RUNNING
                
                result = await self.execute(context)
                
                duration = (datetime.now() - start_time).total_seconds()
                result.duration = duration
                
                self.status = result.status
                return result
                
            except Exception as e:
                attempts += 1
                last_error = e
                
                if attempts <= self.retry_count:
                    await asyncio.sleep(2 ** attempts)  # 指数退避
                    continue
        
        # 所有重试都失败
        self.status = StageStatus.FAILED
        return StageResult(
            status=StageStatus.FAILED,
            message=f"Failed after {attempts} attempts: {str(last_error)}",
            duration=0.0
        )


class Pipeline:
    """CI 管道"""
    
    def __init__(self, name: str, stages: List[PipelineStage]):
        self.name = name
        self.stages = stages
        self.context: Dict[str, Any] = {}
        self.results: List[StageResult] = []
    
    async def execute(self, initial_context: Dict[str, Any] = None) -> bool:
        """执行管道"""
        if initial_context:
            self.context.update(initial_context)
        
        for stage in self.stages:
            print(f"执行阶段: {stage.name}")
            
            result = await stage.run(self.context)
            self.results.append(result)
            
            if result.status == StageStatus.FAILED:
                print(f"阶段 {stage.name} 失败: {result.message}")
                return False
            
            # 将阶段结果添加到上下文
            self.context[f"{stage.name}_result"] = result.artifacts
            
            print(f"阶段 {stage.name} 完成: {result.status.value}")
        
        return True
    
    def get_summary(self) -> Dict[str, Any]:
        """获取执行摘要"""
        total_duration = sum(r.duration for r in self.results)
        success_count = sum(1 for r in self.results if r.status == StageStatus.SUCCESS)
        
        return {
            "pipeline": self.name,
            "total_stages": len(self.stages),
            "successful_stages": success_count,
            "total_duration": total_duration,
            "status": "success" if success_count == len(self.stages) else "failed"
        }


# 具体阶段实现示例
class CheckoutStage(PipelineStage):
    """代码检出阶段"""
    
    async def execute(self, context: Dict[str, Any]) -> StageResult:
        repo_url = context.get("repo_url")
        if not repo_url:
            raise ValueError("repo_url is required")
        
        # 模拟 git clone
        await asyncio.sleep(1)
        
        return StageResult(
            status=StageStatus.SUCCESS,
            message="Repository checked out successfully",
            artifacts={
                "workspace_path": "/tmp/workspace",
                "commit_hash": "abc123"
            }
        )


class BuildStage(PipelineStage):
    """构建阶段"""
    
    async def execute(self, context: Dict[str, Any]) -> StageResult:
        checkout_result = context.get("checkout_result")
        if not checkout_result:
            raise ValueError("Checkout stage must run first")
        
        # 模拟构建过程
        await asyncio.sleep(2)
        
        return StageResult(
            status=StageStatus.SUCCESS,
            message="Build completed successfully",
            artifacts={
                "build_artifacts": ["app.jar", "config.json"],
                "build_version": "1.0.0-abc123"
            }
        )


class TestStage(PipelineStage):
    """测试阶段"""
    
    async def execute(self, context: Dict[str, Any]) -> StageResult:
        build_result = context.get("build_result")
        if not build_result:
            raise ValueError("Build stage must run first")
        
        # 模拟测试过程
        await asyncio.sleep(1.5)
        
        return StageResult(
            status=StageStatus.SUCCESS,
            message="All tests passed",
            artifacts={
                "test_results": {
                    "total": 150,
                    "passed": 150,
                    "failed": 0
                },
                "coverage": 85.6
            }
        )


# 使用示例
async def run_ci_pipeline():
    """运行 CI 管道示例"""
    stages = [
        CheckoutStage("checkout", retry_count=2),
        BuildStage("build", retry_count=1),
        TestStage("test")
    ]
    
    pipeline = Pipeline("main-ci-pipeline", stages)
    
    context = {
        "repo_url": "https://github.com/user/project.git",
        "branch": "main"
    }
    
    success = await pipeline.execute(context)
    summary = pipeline.get_summary()
    
    print(f"Pipeline result: {'SUCCESS' if success else 'FAILED'}")
    print(f"Summary: {summary}")
    
    return success
```

## 核心组件开发

### 配置管理组件

```python
"""配置管理模块"""

from typing import Dict, Any, Optional, Union
from pathlib import Path
import yaml
import json
import os
from dataclasses import dataclass, field
from pydantic import BaseModel, Field, validator


class ConfigError(Exception):
    """配置错误"""
    pass


@dataclass
class EnvironmentConfig:
    """环境配置"""
    name: str
    variables: Dict[str, str] = field(default_factory=dict)
    secrets: Dict[str, str] = field(default_factory=dict)
    
    def get_env_var(self, key: str, default: str = None) -> str:
        """获取环境变量"""
        return self.variables.get(key, os.getenv(key, default))


class CIConfig(BaseModel):
    """CI 配置模型"""
    
    version: str = Field("1.0", description="Configuration version")
    name: str = Field(..., description="Pipeline name")
    
    # 环境配置
    environments: Dict[str, Dict[str, Any]] = Field(default_factory=dict)
    
    # 构建配置
    build: Dict[str, Any] = Field(default_factory=dict)
    
    # 部署配置
    deploy: Dict[str, Any] = Field(default_factory=dict)
    
    # 通知配置
    notifications: Dict[str, Any] = Field(default_factory=dict)
    
    @validator('version')
    def validate_version(cls, v):
        if not v or v not in ['1.0', '2.0']:
            raise ValueError('Version must be 1.0 or 2.0')
        return v
    
    def get_environment_config(self, env_name: str) -> EnvironmentConfig:
        """获取环境配置"""
        if env_name not in self.environments:
            raise ConfigError(f"Environment '{env_name}' not found")
        
        env_data = self.environments[env_name]
        return EnvironmentConfig(
            name=env_name,
            variables=env_data.get('variables', {}),
            secrets=env_data.get('secrets', {})
        )


class ConfigManager:
    """配置管理器"""
    
    def __init__(self, config_path: Optional[Path] = None):
        self.config_path = config_path or Path("ci-config.yml")
        self._config: Optional[CIConfig] = None
    
    def load_config(self, path: Optional[Path] = None) -> CIConfig:
        """加载配置文件"""
        config_file = path or self.config_path
        
        if not config_file.exists():
            raise ConfigError(f"Configuration file {config_file} not found")
        
        try:
            with open(config_file, 'r', encoding='utf-8') as f:
                if config_file.suffix.lower() in ['.yml', '.yaml']:
                    data = yaml.safe_load(f)
                elif config_file.suffix.lower() == '.json':
                    data = json.load(f)
                else:
                    raise ConfigError(f"Unsupported config file format: {config_file.suffix}")
            
            self._config = CIConfig(**data)
            return self._config
            
        except Exception as e:
            raise ConfigError(f"Failed to load configuration: {str(e)}")
    
    def save_config(self, config: CIConfig, path: Optional[Path] = None) -> None:
        """保存配置文件"""
        config_file = path or self.config_path
        
        try:
            with open(config_file, 'w', encoding='utf-8') as f:
                if config_file.suffix.lower() in ['.yml', '.yaml']:
                    yaml.dump(config.dict(), f, default_flow_style=False, indent=2)
                elif config_file.suffix.lower() == '.json':
                    json.dump(config.dict(), f, indent=2)
            
            self._config = config
            
        except Exception as e:
            raise ConfigError(f"Failed to save configuration: {str(e)}")
    
    @property
    def config(self) -> CIConfig:
        """获取当前配置"""
        if self._config is None:
            self._config = self.load_config()
        return self._config
    
    def merge_configs(self, *config_files: Path) -> CIConfig:
        """合并多个配置文件"""
        merged_data = {}
        
        for config_file in config_files:
            with open(config_file, 'r', encoding='utf-8') as f:
                if config_file.suffix.lower() in ['.yml', '.yaml']:
                    data = yaml.safe_load(f)
                else:
                    data = json.load(f)
            
            # 深度合并配置
            merged_data = self._deep_merge(merged_data, data)
        
        return CIConfig(**merged_data)
    
    def _deep_merge(self, dict1: Dict, dict2: Dict) -> Dict:
        """深度合并字典"""
        result = dict1.copy()
        
        for key, value in dict2.items():
            if key in result and isinstance(result[key], dict) and isinstance(value, dict):
                result[key] = self._deep_merge(result[key], value)
            else:
                result[key] = value
        
        return result


# 配置文件示例
SAMPLE_CONFIG = """
version: "1.0"
name: "my-ci-pipeline"

environments:
  development:
    variables:
      DEBUG: "true"
      LOG_LEVEL: "debug"
    secrets:
      API_KEY: "${DEV_API_KEY}"
  
  production:
    variables:
      DEBUG: "false"
      LOG_LEVEL: "info"
    secrets:
      API_KEY: "${PROD_API_KEY}"

build:
  dockerfile: "Dockerfile"
  context: "."
  args:
    BUILD_ENV: "${ENVIRONMENT}"
  
deploy:
  kubernetes:
    namespace: "default"
    replicas: 3
    resources:
      requests:
        cpu: "100m"
        memory: "128Mi"
      limits:
        cpu: "500m"
        memory: "512Mi"

notifications:
  slack:
    webhook_url: "${SLACK_WEBHOOK}"
    channel: "#ci-cd"
  email:
    recipients: ["team@example.com"]
"""
```

### 任务调度器

```python
"""任务调度器实现"""

import asyncio
from typing import List, Dict, Any, Callable, Optional
from dataclasses import dataclass
from datetime import datetime, timedelta
from enum import Enum
import heapq
import uuid


class TaskStatus(Enum):
    PENDING = "pending"
    RUNNING = "running"
    COMPLETED = "completed"
    FAILED = "failed"
    CANCELLED = "cancelled"


@dataclass
class Task:
    id: str
    name: str
    func: Callable
    args: tuple = ()
    kwargs: dict = None
    priority: int = 0
    max_retries: int = 0
    retry_delay: float = 1.0
    timeout: Optional[float] = None
    status: TaskStatus = TaskStatus.PENDING
    created_at: datetime = None
    started_at: Optional[datetime] = None
    completed_at: Optional[datetime] = None
    result: Any = None
    error: Optional[Exception] = None
    retries: int = 0
    
    def __post_init__(self):
        if self.kwargs is None:
            self.kwargs = {}
        if self.created_at is None:
            self.created_at = datetime.now()
        if not self.id:
            self.id = str(uuid.uuid4())
    
    def __lt__(self, other):
        return self.priority > other.priority  # 高优先级先执行


class TaskScheduler:
    """任务调度器"""
    
    def __init__(self, max_workers: int = 4):
        self.max_workers = max_workers
        self._task_queue: List[Task] = []
        self._running_tasks: Dict[str, Task] = {}
        self._completed_tasks: Dict[str, Task] = {}
        self._workers: List[asyncio.Task] = []
        self._shutdown = False
    
    def submit_task(
        self,
        name: str,
        func: Callable,
        *args,
        priority: int = 0,
        max_retries: int = 0,
        timeout: Optional[float] = None,
        **kwargs
    ) -> str:
        """提交任务"""
        task = Task(
            id=str(uuid.uuid4()),
            name=name,
            func=func,
            args=args,
            kwargs=kwargs,
            priority=priority,
            max_retries=max_retries,
            timeout=timeout
        )
        
        heapq.heappush(self._task_queue, task)
        return task.id
    
    async def start(self):
        """启动调度器"""
        self._shutdown = False
        self._workers = [
            asyncio.create_task(self._worker(f"worker-{i}"))
            for i in range(self.max_workers)
        ]
    
    async def stop(self):
        """停止调度器"""
        self._shutdown = True
        
        # 等待所有 worker 完成
        await asyncio.gather(*self._workers, return_exceptions=True)
    
    async def _worker(self, worker_name: str):
        """工作线程"""
        while not self._shutdown:
            try:
                # 获取任务
                task = await self._get_next_task()
                if task is None:
                    await asyncio.sleep(0.1)
                    continue
                
                # 执行任务
                await self._execute_task(task, worker_name)
                
            except Exception as e:
                print(f"Worker {worker_name} error: {e}")
    
    async def _get_next_task(self) -> Optional[Task]:
        """获取下一个任务"""
        if not self._task_queue:
            return None
        
        task = heapq.heappop(self._task_queue)
        self._running_tasks[task.id] = task
        return task
    
    async def _execute_task(self, task: Task, worker_name: str):
        """执行任务"""
        try:
            task.status = TaskStatus.RUNNING
            task.started_at = datetime.now()
            
            print(f"[{worker_name}] 开始执行任务: {task.name}")
            
            # 执行任务函数
            if task.timeout:
                result = await asyncio.wait_for(
                    self._run_task_func(task),
                    timeout=task.timeout
                )
            else:
                result = await self._run_task_func(task)
            
            # 任务成功
            task.result = result
            task.status = TaskStatus.COMPLETED
            task.completed_at = datetime.now()
            
            print(f"[{worker_name}] 任务完成: {task.name}")
            
        except Exception as e:
            # 任务失败，检查是否需要重试
            task.error = e
            task.retries += 1
            
            if task.retries <= task.max_retries:
                print(f"[{worker_name}] 任务失败，第 {task.retries} 次重试: {task.name}")
                
                # 延迟后重新加入队列
                await asyncio.sleep(task.retry_delay * task.retries)
                task.status = TaskStatus.PENDING
                heapq.heappush(self._task_queue, task)
                return
            else:
                task.status = TaskStatus.FAILED
                task.completed_at = datetime.now()
                print(f"[{worker_name}] 任务最终失败: {task.name}, 错误: {e}")
        
        finally:
            # 移动任务到完成列表
            self._running_tasks.pop(task.id, None)
            self._completed_tasks[task.id] = task
    
    async def _run_task_func(self, task: Task) -> Any:
        """运行任务函数"""
        if asyncio.iscoroutinefunction(task.func):
            return await task.func(*task.args, **task.kwargs)
        else:
            # 在线程池中运行同步函数
            loop = asyncio.get_event_loop()
            return await loop.run_in_executor(
                None, 
                lambda: task.func(*task.args, **task.kwargs)
            )
    
    def get_task_status(self, task_id: str) -> Optional[TaskStatus]:
        """获取任务状态"""
        if task_id in self._running_tasks:
            return self._running_tasks[task_id].status
        elif task_id in self._completed_tasks:
            return self._completed_tasks[task_id].status
        else:
            # 检查队列中的任务
            for task in self._task_queue:
                if task.id == task_id:
                    return task.status
        return None
    
    def get_task_result(self, task_id: str) -> Any:
        """获取任务结果"""
        if task_id in self._completed_tasks:
            task = self._completed_tasks[task_id]
            if task.status == TaskStatus.COMPLETED:
                return task.result
            elif task.status == TaskStatus.FAILED:
                raise task.error
        return None
    
    def get_queue_status(self) -> Dict[str, int]:
        """获取队列状态"""
        return {
            "pending": len(self._task_queue),
            "running": len(self._running_tasks),
            "completed": len([t for t in self._completed_tasks.values() 
                           if t.status == TaskStatus.COMPLETED]),
            "failed": len([t for t in self._completed_tasks.values() 
                         if t.status == TaskStatus.FAILED])
        }


# 使用示例
async def sample_task(name: str, duration: int) -> str:
    """示例异步任务"""
    print(f"任务 {name} 开始执行...")
    await asyncio.sleep(duration)
    return f"任务 {name} 完成"


def sync_task(name: str, value: int) -> int:
    """示例同步任务"""
    import time
    print(f"同步任务 {name} 开始执行...")
    time.sleep(1)
    return value * 2


async def main_scheduler_example():
    """调度器使用示例"""
    scheduler = TaskScheduler(max_workers=2)
    await scheduler.start()
    
    try:
        # 提交任务
        task1_id = scheduler.submit_task(
            "async_task_1", 
            sample_task, 
            "Task1", 2, 
            priority=1
        )
        
        task2_id = scheduler.submit_task(
            "async_task_2", 
            sample_task, 
            "Task2", 1, 
            priority=2  # 更高优先级
        )
        
        task3_id = scheduler.submit_task(
            "sync_task", 
            sync_task, 
            "SyncTask", 42,
            max_retries=2
        )
        
        # 等待任务完成
        while scheduler.get_task_status(task1_id) != TaskStatus.COMPLETED:
            await asyncio.sleep(0.1)
        
        # 获取结果
        result1 = scheduler.get_task_result(task1_id)
        result2 = scheduler.get_task_result(task2_id)
        result3 = scheduler.get_task_result(task3_id)
        
        print(f"结果: {result1}, {result2}, {result3}")
        
        # 检查队列状态
        status = scheduler.get_queue_status()
        print(f"队列状态: {status}")
        
    finally:
        await scheduler.stop()


if __name__ == "__main__":
    asyncio.run(main_scheduler_example())
```

这是第六章的前半部分，包含了 CI 工具的设计原则、架构模式、配置管理和任务调度等核心内容。由于内容较长，我将继续创建第六章的后半部分以及其他章节。
