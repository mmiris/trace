# 测试与质量保证

> 构建可靠、高质量的 Python CI/CD 工具

## 目录
- [测试策略设计](#测试策略设计)
- [Pytest 深度应用](#pytest-深度应用)
- [测试数据管理](#测试数据管理)
- [集成测试策略](#集成测试策略)
- [性能测试](#性能测试)
- [质量门禁](#质量门禁)
- [持续集成测试](#持续集成测试)
- [测试报告和分析](#测试报告和分析)

## 测试策略设计

### 测试金字塔在 CI 工具中的应用

```mermaid
pyramid
    title 测试金字塔
    left Unit Tests
        Unit tests form the foundation
        Fast, isolated, numerous
        Focus on individual functions/classes
    
    middle Integration Tests  
        Integration tests in the middle
        Test component interactions
        API calls, database operations
    
    right E2E Tests
        End-to-end tests at the top
        Full pipeline execution
        Real deployment scenarios
```

### 测试分层策略

```python
"""测试分层策略实现"""

import pytest
from abc import ABC, abstractmethod
from typing import Dict, Any, List
from dataclasses import dataclass
from pathlib import Path


@dataclass
class TestLevel:
    """测试级别定义"""
    name: str
    description: str
    execution_time_limit: int  # 秒
    isolation_level: str
    dependency_level: str


# 定义测试级别
TEST_LEVELS = {
    "unit": TestLevel(
        name="unit",
        description="单元测试 - 测试单个函数或类",
        execution_time_limit=1,
        isolation_level="high",
        dependency_level="none"
    ),
    "integration": TestLevel(
        name="integration", 
        description="集成测试 - 测试组件间交互",
        execution_time_limit=10,
        isolation_level="medium",
        dependency_level="external_services"
    ),
    "e2e": TestLevel(
        name="e2e",
        description="端到端测试 - 完整流程测试",
        execution_time_limit=300,
        isolation_level="low",
        dependency_level="full_environment"
    )
}


class TestStrategy:
    """测试策略管理器"""
    
    def __init__(self):
        self.levels = TEST_LEVELS
    
    def get_test_selection(self, changed_files: List[Path]) -> Dict[str, List[str]]:
        """根据变更文件选择测试"""
        selection = {
            "unit": [],
            "integration": [],
            "e2e": []
        }
        
        for file_path in changed_files:
            if file_path.suffix == ".py":
                if "core" in str(file_path):
                    # 核心模块变更，需要全面测试
                    selection["unit"].extend(self._get_unit_tests_for_file(file_path))
                    selection["integration"].extend(self._get_integration_tests())
                    selection["e2e"].extend(self._get_critical_e2e_tests())
                elif "api" in str(file_path):
                    # API 变更，需要接口测试
                    selection["unit"].extend(self._get_unit_tests_for_file(file_path))
                    selection["integration"].extend(self._get_api_tests())
                else:
                    # 普通文件，只需单元测试
                    selection["unit"].extend(self._get_unit_tests_for_file(file_path))
        
        return selection
    
    def _get_unit_tests_for_file(self, file_path: Path) -> List[str]:
        """获取文件对应的单元测试"""
        test_file = f"test_{file_path.stem}.py"
        return [f"tests/unit/{test_file}"]
    
    def _get_integration_tests(self) -> List[str]:
        """获取集成测试"""
        return ["tests/integration/"]
    
    def _get_api_tests(self) -> List[str]:
        """获取 API 测试"""
        return ["tests/integration/test_api.py"]
    
    def _get_critical_e2e_tests(self) -> List[str]:
        """获取关键端到端测试"""
        return ["tests/e2e/test_critical_paths.py"]
```

## Pytest 深度应用

### 高级 Fixture 设计

```python
"""高级 Fixture 设计模式"""

import pytest
import asyncio
import tempfile
import shutil
from pathlib import Path
from typing import Generator, Dict, Any
from unittest.mock import Mock, AsyncMock
from contextlib import asynccontextmanager

# Fixture 作用域管理
@pytest.fixture(scope="session")
def event_loop():
    """会话级别的事件循环"""
    loop = asyncio.new_event_loop()
    yield loop
    loop.close()


@pytest.fixture(scope="session")
def temp_workspace() -> Generator[Path, None, None]:
    """会话级别的临时工作空间"""
    temp_dir = tempfile.mkdtemp(prefix="ci_test_")
    workspace = Path(temp_dir)
    
    # 创建基本目录结构
    (workspace / "src").mkdir()
    (workspace / "tests").mkdir()
    (workspace / "config").mkdir()
    
    yield workspace
    
    # 清理
    shutil.rmtree(temp_dir)


@pytest.fixture(scope="function")
def isolated_workspace(temp_workspace: Path) -> Generator[Path, None, None]:
    """函数级别的独立工作空间"""
    import uuid
    isolated_dir = temp_workspace / f"isolated_{uuid.uuid4().hex[:8]}"
    isolated_dir.mkdir()
    
    yield isolated_dir
    
    # 清理（可选，session fixture 会整体清理）
    if isolated_dir.exists():
        shutil.rmtree(isolated_dir)


# 参数化 Fixture
@pytest.fixture(params=[
    {"name": "small", "size": 10},
    {"name": "medium", "size": 100},
    {"name": "large", "size": 1000}
])
def test_dataset(request) -> Dict[str, Any]:
    """参数化测试数据集"""
    return request.param


# 异步 Fixture
@pytest.fixture
async def mock_http_client():
    """异步 HTTP 客户端 Mock"""
    import httpx
    
    async with httpx.AsyncClient() as client:
        # 设置默认响应
        client.get = AsyncMock(return_value=httpx.Response(200, json={"status": "ok"}))
        client.post = AsyncMock(return_value=httpx.Response(201))
        
        yield client


# 复合 Fixture
@pytest.fixture
async def ci_environment(isolated_workspace: Path, mock_http_client):
    """完整的 CI 测试环境"""
    from ci_deploy_tool.config import ConfigManager
    from ci_deploy_tool.core.deployment import DeploymentConfig
    
    # 创建配置
    config_file = isolated_workspace / "ci-config.yml"
    config_file.write_text("""
version: "1.0"
name: "test-pipeline"
environments:
  test:
    variables:
      ENV: "test"
""")
    
    config_manager = ConfigManager(config_file)
    config = config_manager.load_config()
    
    return {
        "workspace": isolated_workspace,
        "config": config,
        "http_client": mock_http_client,
        "config_manager": config_manager
    }


# Factory Fixture
@pytest.fixture
def deployment_factory():
    """部署配置工厂"""
    def _create_deployment(name: str, **kwargs):
        from ci_deploy_tool.core.deployment import DeploymentConfig
        
        defaults = {
            "version": "1.0.0",
            "environment": "test",
            "image": f"{name}:latest",
            "replicas": 1
        }
        defaults.update(kwargs)
        
        return DeploymentConfig(name=name, **defaults)
    
    return _create_deployment
```

### 高级测试技巧

```python
"""高级测试技巧示例"""

import pytest
import asyncio
from unittest.mock import Mock, AsyncMock, patch, MagicMock
from contextlib import asynccontextmanager
import time
from typing import Any, Dict


class TestAdvancedTechniques:
    """高级测试技巧演示"""
    
    @pytest.mark.asyncio
    async def test_async_context_manager(self, ci_environment):
        """测试异步上下文管理器"""
        from ci_deploy_tool.core.deployment import Deployment
        
        @asynccontextmanager
        async def mock_deployment_context():
            print("进入部署上下文")
            try:
                yield {"deployment_id": "test-123"}
            finally:
                print("退出部署上下文")
        
        async with mock_deployment_context() as context:
            assert context["deployment_id"] == "test-123"
    
    @pytest.mark.parametrize("environment,expected_replicas", [
        ("development", 1),
        ("staging", 2), 
        ("production", 3),
    ])
    async def test_environment_scaling(self, environment, expected_replicas, deployment_factory):
        """参数化测试环境扩缩容"""
        deployment = deployment_factory(
            name="test-app",
            environment=environment,
            replicas=expected_replicas
        )
        
        assert deployment.replicas == expected_replicas
        assert deployment.environment == environment
    
    @pytest.mark.timeout(5)
    async def test_with_timeout(self):
        """带超时的测试"""
        # 模拟长时间运行的操作
        await asyncio.sleep(1)
        assert True
    
    @pytest.mark.slow
    async def test_slow_operation(self):
        """标记为慢速测试"""
        # 这个测试可以通过 -m "not slow" 跳过
        await asyncio.sleep(2)
        assert True
    
    def test_mock_with_side_effect(self):
        """使用 side_effect 的 Mock 测试"""
        mock_function = Mock(side_effect=[
            ValueError("第一次调用失败"),
            "第二次调用成功",
            Exception("第三次调用异常")
        ])
        
        # 第一次调用抛出 ValueError
        with pytest.raises(ValueError):
            mock_function()
        
        # 第二次调用成功
        result = mock_function()
        assert result == "第二次调用成功"
        
        # 第三次调用抛出 Exception
        with pytest.raises(Exception):
            mock_function()
    
    @patch('ci_deploy_tool.integrations.docker.DockerClient')
    async def test_docker_integration_with_patch(self, mock_docker_client):
        """使用 patch 装饰器测试 Docker 集成"""
        from ci_deploy_tool.integrations.docker import DockerBuilder
        
        # 配置 Mock
        mock_client = Mock()
        mock_docker_client.return_value = mock_client
        mock_client.images.build.return_value = (Mock(id="image-123"), [])
        
        # 执行测试
        builder = DockerBuilder()
        image_id = await builder.build_image(".", "test:latest")
        
        # 验证
        assert image_id == "image-123"
        mock_client.images.build.assert_called_once()
    
    def test_property_mock(self):
        """测试属性 Mock"""
        from ci_deploy_tool.core.deployment import DeploymentConfig
        
        config = DeploymentConfig(
            name="test",
            version="1.0.0",
            environment="test",
            image="test:1.0.0"
        )
        
        # Mock 属性
        with patch.object(type(config), 'replicas', new_callable=PropertyMock) as mock_replicas:
            mock_replicas.return_value = 5
            assert config.replicas == 5
    
    async def test_async_mock_with_context(self):
        """异步 Mock 与上下文管理器结合"""
        mock_client = AsyncMock()
        
        # 配置异步上下文管理器
        async_context = AsyncMock()
        async_context.__aenter__.return_value = mock_client
        mock_client.get = AsyncMock(return_value={"status": "success"})
        
        async with async_context as client:
            response = await client.get("/api/status")
            assert response["status"] == "success"


# 自定义断言
def assert_deployment_config_valid(config):
    """自定义部署配置断言"""
    assert config.name, "部署名称不能为空"
    assert config.version, "版本不能为空"
    assert config.image, "镜像不能为空"
    assert config.replicas > 0, "副本数必须大于 0"
    assert config.environment in ["development", "staging", "production"], \
        "环境必须是 development, staging 或 production"


# 测试数据构造器
class TestDataBuilder:
    """测试数据构造器"""
    
    def __init__(self):
        self._data = {}
    
    def with_name(self, name: str):
        self._data["name"] = name
        return self
    
    def with_version(self, version: str):
        self._data["version"] = version
        return self
    
    def with_replicas(self, replicas: int):
        self._data["replicas"] = replicas
        return self
    
    def build(self):
        from ci_deploy_tool.core.deployment import DeploymentConfig
        
        defaults = {
            "name": "test-app",
            "version": "1.0.0",
            "environment": "test",
            "image": "test:latest",
            "replicas": 1
        }
        defaults.update(self._data)
        
        return DeploymentConfig(**defaults)


@pytest.fixture
def deployment_builder():
    """部署配置构造器 Fixture"""
    return TestDataBuilder()


class TestBuilderPattern:
    """测试构造器模式使用"""
    
    def test_builder_pattern(self, deployment_builder):
        """使用构造器模式创建测试数据"""
        config = (deployment_builder
                 .with_name("my-app")
                 .with_version("2.0.0")
                 .with_replicas(3)
                 .build())
        
        assert config.name == "my-app"
        assert config.version == "2.0.0"
        assert config.replicas == 3
```

## 测试数据管理

### 测试数据工厂

```python
"""测试数据工厂模式实现"""

from typing import Dict, Any, List, Optional
import json
import yaml
from pathlib import Path
from datetime import datetime, timedelta
import random
import string
from dataclasses import dataclass, field


@dataclass
class TestDataTemplate:
    """测试数据模板"""
    name: str
    template: Dict[str, Any]
    variables: Dict[str, Any] = field(default_factory=dict)
    
    def render(self, **kwargs) -> Dict[str, Any]:
        """渲染模板"""
        context = {**self.variables, **kwargs}
        return self._render_recursive(self.template, context)
    
    def _render_recursive(self, obj, context):
        """递归渲染对象"""
        if isinstance(obj, dict):
            return {k: self._render_recursive(v, context) for k, v in obj.items()}
        elif isinstance(obj, list):
            return [self._render_recursive(item, context) for item in obj]
        elif isinstance(obj, str) and obj.startswith("${") and obj.endswith("}"):
            var_name = obj[2:-1]
            return context.get(var_name, obj)
        else:
            return obj


class TestDataFactory:
    """测试数据工厂"""
    
    def __init__(self, data_dir: Optional[Path] = None):
        self.data_dir = data_dir or Path("tests/fixtures")
        self.templates: Dict[str, TestDataTemplate] = {}
        self._load_templates()
    
    def _load_templates(self):
        """加载数据模板"""
        if not self.data_dir.exists():
            return
        
        for template_file in self.data_dir.glob("*.yml"):
            with open(template_file, 'r', encoding='utf-8') as f:
                data = yaml.safe_load(f)
                
            template_name = template_file.stem
            self.templates[template_name] = TestDataTemplate(
                name=template_name,
                template=data.get('template', {}),
                variables=data.get('variables', {})
            )
    
    def create_deployment_config(self, **overrides) -> Dict[str, Any]:
        """创建部署配置数据"""
        defaults = {
            "name": self._random_string(8),
            "version": f"1.0.{random.randint(0, 100)}",
            "environment": random.choice(["development", "staging", "production"]),
            "image": f"app:{self._random_string(6)}",
            "replicas": random.randint(1, 5),
            "resources": {
                "requests": {
                    "cpu": f"{random.randint(100, 500)}m",
                    "memory": f"{random.randint(128, 512)}Mi"
                },
                "limits": {
                    "cpu": f"{random.randint(500, 1000)}m",
                    "memory": f"{random.randint(512, 1024)}Mi"
                }
            }
        }
        
        defaults.update(overrides)
        return defaults
    
    def create_pipeline_config(self, **overrides) -> Dict[str, Any]:
        """创建流水线配置数据"""
        defaults = {
            "name": f"pipeline-{self._random_string(6)}",
            "stages": [
                {
                    "name": "checkout",
                    "type": "git",
                    "config": {
                        "repo": f"https://github.com/user/{self._random_string(8)}.git"
                    }
                },
                {
                    "name": "build",
                    "type": "docker",
                    "config": {
                        "dockerfile": "Dockerfile",
                        "context": "."
                    }
                },
                {
                    "name": "test",
                    "type": "command",
                    "config": {
                        "command": "pytest tests/"
                    }
                }
            ],
            "triggers": {
                "push": {"branches": ["main", "develop"]},
                "pull_request": {"branches": ["main"]}
            }
        }
        
        defaults.update(overrides)
        return defaults
    
    def create_test_result(self, **overrides) -> Dict[str, Any]:
        """创建测试结果数据"""
        total_tests = random.randint(50, 200)
        passed_tests = random.randint(int(total_tests * 0.8), total_tests)
        failed_tests = total_tests - passed_tests
        
        defaults = {
            "timestamp": datetime.now().isoformat(),
            "duration": random.uniform(30.0, 300.0),
            "tests": {
                "total": total_tests,
                "passed": passed_tests,
                "failed": failed_tests,
                "skipped": random.randint(0, 5)
            },
            "coverage": {
                "percentage": random.uniform(75.0, 95.0),
                "lines_covered": random.randint(800, 1200),
                "lines_total": random.randint(1000, 1500)
            },
            "files": [
                {
                    "path": f"tests/test_{self._random_string(8)}.py",
                    "status": random.choice(["passed", "failed"]),
                    "duration": random.uniform(0.1, 5.0)
                }
                for _ in range(random.randint(10, 30))
            ]
        }
        
        defaults.update(overrides)
        return defaults
    
    def create_deployment_history(self, count: int = 10) -> List[Dict[str, Any]]:
        """创建部署历史数据"""
        history = []
        base_time = datetime.now() - timedelta(days=30)
        
        for i in range(count):
            deployment_time = base_time + timedelta(days=i * 3, hours=random.randint(0, 23))
            
            status = random.choice(["success", "failed", "rolled_back"])
            
            deployment = {
                "id": f"deploy-{i+1:03d}",
                "version": f"1.{i}.0",
                "environment": random.choice(["staging", "production"]),
                "status": status,
                "started_at": deployment_time.isoformat(),
                "completed_at": (deployment_time + timedelta(minutes=random.randint(5, 30))).isoformat(),
                "duration": random.randint(300, 1800),
                "deployer": random.choice(["alice", "bob", "charlie"]),
                "changes": [
                    f"feat: {self._random_string(20)}" for _ in range(random.randint(1, 3))
                ]
            }
            
            if status == "failed":
                deployment["error"] = f"Deployment failed: {self._random_string(30)}"
            
            history.append(deployment)
        
        return sorted(history, key=lambda x: x["started_at"], reverse=True)
    
    def _random_string(self, length: int) -> str:
        """生成随机字符串"""
        return ''.join(random.choices(string.ascii_lowercase + string.digits, k=length))
    
    def save_test_data(self, name: str, data: Any, format: str = "json"):
        """保存测试数据到文件"""
        self.data_dir.mkdir(parents=True, exist_ok=True)
        
        if format == "json":
            file_path = self.data_dir / f"{name}.json"
            with open(file_path, 'w', encoding='utf-8') as f:
                json.dump(data, f, indent=2, ensure_ascii=False, default=str)
        elif format == "yaml":
            file_path = self.data_dir / f"{name}.yml"
            with open(file_path, 'w', encoding='utf-8') as f:
                yaml.dump(data, f, default_flow_style=False, allow_unicode=True)
        
        return file_path
    
    def load_test_data(self, name: str) -> Any:
        """从文件加载测试数据"""
        json_file = self.data_dir / f"{name}.json"
        yaml_file = self.data_dir / f"{name}.yml"
        
        if json_file.exists():
            with open(json_file, 'r', encoding='utf-8') as f:
                return json.load(f)
        elif yaml_file.exists():
            with open(yaml_file, 'r', encoding='utf-8') as f:
                return yaml.safe_load(f)
        else:
            raise FileNotFoundError(f"Test data file not found: {name}")


# Pytest Fixture
@pytest.fixture
def test_data_factory():
    """测试数据工厂 Fixture"""
    return TestDataFactory()


# 使用示例
class TestDataFactoryUsage:
    """测试数据工厂使用示例"""
    
    def test_create_deployment_config(self, test_data_factory):
        """测试创建部署配置"""
        config = test_data_factory.create_deployment_config(
            name="my-app",
            environment="production"
        )
        
        assert config["name"] == "my-app"
        assert config["environment"] == "production"
        assert "version" in config
        assert "replicas" in config
    
    def test_create_pipeline_config(self, test_data_factory):
        """测试创建流水线配置"""
        config = test_data_factory.create_pipeline_config()
        
        assert "name" in config
        assert "stages" in config
        assert len(config["stages"]) >= 3  # checkout, build, test
        
        # 验证阶段结构
        for stage in config["stages"]:
            assert "name" in stage
            assert "type" in stage
            assert "config" in stage
    
    def test_deployment_history(self, test_data_factory):
        """测试部署历史数据"""
        history = test_data_factory.create_deployment_history(5)
        
        assert len(history) == 5
        
        # 验证排序（最新的在前面）
        timestamps = [h["started_at"] for h in history]
        assert timestamps == sorted(timestamps, reverse=True)
        
        # 验证数据结构
        for deployment in history:
            assert "id" in deployment
            assert "version" in deployment
            assert "status" in deployment
            assert deployment["status"] in ["success", "failed", "rolled_back"]
```

继续下一部分...