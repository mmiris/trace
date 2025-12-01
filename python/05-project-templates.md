# 项目模板与最佳实践

> 标准化的 Python 项目结构和开发流程

## 目录
- [项目结构设计](#项目结构设计)
- [CI 工具项目模板](#ci-工具项目模板)
- [配置文件模板](#配置文件模板)
- [开发工作流](#开发工作流)
- [代码质量标准](#代码质量标准)
- [文档规范](#文档规范)
- [发布流程](#发布流程)

## 项目结构设计

### 标准项目结构

```
my-ci-tool/
├── 📁 .github/                  # GitHub 配置
│   ├── workflows/
│   │   ├── test.yml            # CI 测试
│   │   ├── release.yml         # 发布流程
│   │   └── security.yml        # 安全检查
│   ├── ISSUE_TEMPLATE/         # Issue 模板
│   └── PULL_REQUEST_TEMPLATE.md
├── 📁 .vscode/                 # VS Code 配置
│   ├── settings.json
│   ├── tasks.json
│   ├── launch.json
│   └── extensions.json
├── 📁 docs/                    # 项目文档
│   ├── api/                    # API 文档
│   ├── guides/                 # 使用指南
│   └── mkdocs.yml              # 文档配置
├── 📁 src/                     # 源代码
│   └── my_ci_tool/
│       ├── __init__.py
│       ├── cli.py              # CLI 入口
│       ├── core/               # 核心模块
│       ├── integrations/       # 第三方集成
│       └── utils/              # 工具函数
├── 📁 tests/                   # 测试代码
│   ├── unit/                   # 单元测试
│   ├── integration/            # 集成测试
│   ├── fixtures/               # 测试数据
│   └── conftest.py             # pytest 配置
├── 📁 scripts/                 # 开发脚本
│   ├── setup.sh                # 环境设置
│   ├── build.sh                # 构建脚本
│   └── deploy.sh               # 部署脚本
├── 📄 pyproject.toml           # 项目配置
├── 📄 uv.lock                  # 依赖锁定
├── 📄 README.md                # 项目说明
├── 📄 CHANGELOG.md             # 变更日志
├── 📄 LICENSE                  # 开源协议
├── 📄 .gitignore               # Git 忽略
├── 📄 .pre-commit-config.yaml  # 预提交钩子
└── 📄 Makefile                 # 任务自动化
```

## CI 工具项目模板

### 快速创建项目

```bash
# 使用模板创建项目
uv init ci-deploy-tool --app
cd ci-deploy-tool

# 安装基础依赖
uv add click typer rich httpx pydantic python-dotenv
uv add pytest pytest-cov pytest-mock ruff mypy pre-commit --dev
```

### 完整的 pyproject.toml 配置

```toml
[project]
name = "ci-deploy-tool" 
version = "0.1.0"
description = "Modern CI/CD deployment automation tool"
authors = [
    {name = "Your Name", email = "your.email@example.com"}
]
maintainers = [
    {name = "Your Name", email = "your.email@example.com"}
]
readme = "README.md"
license = {file = "LICENSE"}
requires-python = ">=3.9"
keywords = ["ci", "cd", "deployment", "automation", "devops"]
classifiers = [
    "Development Status :: 4 - Beta",
    "Intended Audience :: Developers",
    "Intended Audience :: System Administrators",
    "License :: OSI Approved :: MIT License",
    "Operating System :: OS Independent",
    "Programming Language :: Python :: 3.9",
    "Programming Language :: Python :: 3.10", 
    "Programming Language :: Python :: 3.11",
    "Programming Language :: Python :: 3.12",
    "Topic :: Software Development :: Build Tools",
    "Topic :: System :: Systems Administration",
]

# 核心依赖
dependencies = [
    "click>=8.1.0",
    "typer>=0.9.0",
    "rich>=13.0.0",
    "httpx>=0.24.0",
    "pydantic>=2.4.0",
    "python-dotenv>=1.0.0",
    "pyyaml>=6.0.1",
    "jinja2>=3.1.0",
]

# 可选依赖组
[project.optional-dependencies]
aws = [
    "boto3>=1.28.0",
    "awscli>=1.29.0",
]
azure = [
    "azure-cli>=2.52.0",
    "azure-storage-blob>=12.17.0",
]
gcp = [
    "google-cloud-storage>=2.10.0", 
    "google-auth>=2.23.0",
]
kubernetes = [
    "kubernetes>=27.2.0",
    "pykube-ng>=22.9.0",
]
all = [
    "ci-deploy-tool[aws,azure,gcp,kubernetes]",
]

# 开发依赖组
[dependency-groups]
dev = [
    # 测试工具
    "pytest>=7.4.0",
    "pytest-cov>=4.1.0",
    "pytest-mock>=3.11.0",
    "pytest-asyncio>=0.21.0",
    "pytest-xdist>=3.3.0",
    # 代码质量
    "ruff>=0.1.0", 
    "mypy>=1.5.0",
    "pre-commit>=3.4.0",
    # 开发工具
    "ipython>=8.15.0",
    "httpx>=0.24.0",
]
docs = [
    "mkdocs>=1.5.0",
    "mkdocs-material>=9.2.0",
    "mkdocs-git-revision-date-localized-plugin>=1.2.0",
    "mkdocstrings[python]>=0.23.0",
]
build = [
    "build>=1.0.0",
    "twine>=4.0.0",
]

# 命令行入口
[project.scripts]
ci-deploy = "ci_deploy_tool.cli:main"
deploy = "ci_deploy_tool.commands.deploy:deploy_cmd"
rollback = "ci_deploy_tool.commands.rollback:rollback_cmd"

# 项目链接
[project.urls]
Homepage = "https://github.com/yourname/ci-deploy-tool"
Repository = "https://github.com/yourname/ci-deploy-tool.git"
Documentation = "https://ci-deploy-tool.readthedocs.io/"
Changelog = "https://github.com/yourname/ci-deploy-tool/blob/main/CHANGELOG.md"
"Bug Tracker" = "https://github.com/yourname/ci-deploy-tool/issues"
"Funding" = "https://github.com/sponsors/yourname"

# 构建配置
[build-system]
requires = ["hatchling>=1.18.0"]
build-backend = "hatchling.build"

[tool.hatch.build.targets.wheel]
packages = ["src/ci_deploy_tool"]

# Ruff 配置
[tool.ruff]
line-length = 88
target-version = "py39"
src = ["src", "tests"]

[tool.ruff.lint]
select = [
    "E",    # pycodestyle errors
    "W",    # pycodestyle warnings  
    "F",    # Pyflakes
    "I",    # isort
    "N",    # pep8-naming
    "UP",   # pyupgrade
    "B",    # flake8-bugbear
    "C4",   # flake8-comprehensions
    "SIM",  # flake8-simplify
    "TCH",  # flake8-type-checking
    "RUF",  # Ruff-specific rules
    "S",    # flake8-bandit (security)
    "PTH",  # flake8-use-pathlib
]

ignore = [
    "E501",   # line too long (handled by formatter)
    "S101",   # use of assert
    "S603",   # subprocess call
    "S607",   # partial executable path
]

[tool.ruff.lint.per-file-ignores]
"__init__.py" = ["F401"]
"tests/**/*.py" = ["S101", "D", "PLR2004"]
"scripts/**/*.py" = ["S602", "S605"]

[tool.ruff.lint.isort]
known-first-party = ["ci_deploy_tool"]
force-sort-within-sections = true

# MyPy 配置
[tool.mypy]
python_version = "3.9"
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true
disallow_incomplete_defs = true
check_untyped_defs = true
disallow_untyped_decorators = true
no_implicit_optional = true
warn_redundant_casts = true
warn_unused_ignores = true
warn_no_return = true
warn_unreachable = true
strict_equality = true

[[tool.mypy.overrides]]
module = [
    "boto3.*",
    "botocore.*", 
    "kubernetes.*",
]
ignore_missing_imports = true

# Pytest 配置
[tool.pytest.ini_options]
minversion = "7.0"
addopts = [
    "--cov=ci_deploy_tool",
    "--cov-report=term-missing",
    "--cov-report=html",
    "--cov-report=xml",
    "--strict-markers",
    "--strict-config",
]
testpaths = ["tests"]
filterwarnings = [
    "error",
    "ignore::UserWarning",
    "ignore::DeprecationWarning",
]
markers = [
    "slow: marks tests as slow (deselect with '-m \"not slow\"')",
    "integration: marks tests as integration tests",
    "unit: marks tests as unit tests",
]

# Coverage 配置
[tool.coverage.run]
source = ["src"]
branch = true
omit = [
    "*/tests/*",
    "*/venv/*", 
    "*/.venv/*",
]

[tool.coverage.report]
exclude_lines = [
    "pragma: no cover",
    "def __repr__",
    "if self.debug:",
    "if settings.DEBUG",
    "raise AssertionError",
    "raise NotImplementedError", 
    "if 0:",
    "if __name__ == .__main__.:",
    "class .*\\bProtocol\\):",
    "@(abc\\.)?abstractmethod",
]
```

### 源码结构模板

#### 1. CLI 入口 (`src/ci_deploy_tool/cli.py`)

```python
"""CI Deploy Tool - Command Line Interface."""

import sys
from pathlib import Path
from typing import Optional

import typer
from rich.console import Console
from rich.traceback import install

from ci_deploy_tool import __version__
from ci_deploy_tool.commands import deploy, rollback, status
from ci_deploy_tool.config import load_config
from ci_deploy_tool.logging import setup_logging

# 安装 Rich traceback 处理
install(show_locals=True)

# 创建主应用
app = typer.Typer(
    name="ci-deploy",
    help="🚀 Modern CI/CD deployment automation tool",
    add_completion=False,
)

# 添加子命令
app.add_typer(deploy.app, name="deploy", help="Deploy applications")
app.add_typer(rollback.app, name="rollback", help="Rollback deployments")
app.add_typer(status.app, name="status", help="Check deployment status")

console = Console()


@app.callback()
def main(
    ctx: typer.Context,
    version: bool = typer.Option(False, "--version", help="Show version"),
    config_file: Optional[Path] = typer.Option(
        None, "--config", "-c", help="Configuration file path"
    ),
    verbose: bool = typer.Option(False, "--verbose", "-v", help="Verbose output"),
    debug: bool = typer.Option(False, "--debug", help="Debug mode"),
) -> None:
    """CI Deploy Tool - Modern deployment automation."""
    if version:
        console.print(f"ci-deploy-tool version {__version__}")
        raise typer.Exit()

    # 设置日志
    setup_logging(verbose=verbose, debug=debug)
    
    # 加载配置
    if config_file:
        ctx.obj = load_config(config_file)
    else:
        ctx.obj = load_config()


def cli_main() -> None:
    """Entry point for the CLI."""
    try:
        app()
    except KeyboardInterrupt:
        console.print("\n[yellow]Operation cancelled by user[/yellow]")
        sys.exit(130)
    except Exception as e:
        console.print(f"[red]Error: {e}[/red]")
        sys.exit(1)


if __name__ == "__main__":
    cli_main()
```

#### 2. 核心模块 (`src/ci_deploy_tool/core/__init__.py`)

```python
"""CI Deploy Tool - Core functionality."""

from .deployment import Deployment, DeploymentStatus
from .environment import Environment
from .service import Service

__all__ = [
    "Deployment", 
    "DeploymentStatus",
    "Environment",
    "Service",
]
```

#### 3. 部署器基类 (`src/ci_deploy_tool/core/deployment.py`)

```python
"""Deployment management core functionality."""

import asyncio
from abc import ABC, abstractmethod
from dataclasses import dataclass
from datetime import datetime
from enum import Enum
from pathlib import Path
from typing import Any, Dict, List, Optional

from pydantic import BaseModel, Field


class DeploymentStatus(str, Enum):
    """Deployment status enumeration."""
    
    PENDING = "pending"
    IN_PROGRESS = "in_progress" 
    SUCCESS = "success"
    FAILED = "failed"
    ROLLED_BACK = "rolled_back"


class DeploymentConfig(BaseModel):
    """Deployment configuration model."""
    
    name: str = Field(..., description="Deployment name")
    version: str = Field(..., description="Application version")
    environment: str = Field(..., description="Target environment")
    image: str = Field(..., description="Container image")
    replicas: int = Field(default=1, ge=1, description="Number of replicas")
    resources: Dict[str, Any] = Field(default_factory=dict)
    env_vars: Dict[str, str] = Field(default_factory=dict)
    health_check: Optional[Dict[str, Any]] = None
    

@dataclass
class DeploymentResult:
    """Deployment operation result."""
    
    status: DeploymentStatus
    message: str
    deployment_id: Optional[str] = None
    started_at: Optional[datetime] = None
    completed_at: Optional[datetime] = None
    logs: List[str] = None

    def __post_init__(self):
        if self.logs is None:
            self.logs = []


class BaseDeployment(ABC):
    """Base class for all deployment providers."""
    
    def __init__(self, config: DeploymentConfig) -> None:
        self.config = config
        self._status = DeploymentStatus.PENDING
        self._logs: List[str] = []
    
    @property
    def status(self) -> DeploymentStatus:
        """Current deployment status."""
        return self._status
    
    @property
    def logs(self) -> List[str]:
        """Deployment logs."""
        return self._logs.copy()
    
    def add_log(self, message: str) -> None:
        """Add log message."""
        timestamp = datetime.now().isoformat()
        self._logs.append(f"[{timestamp}] {message}")
    
    @abstractmethod
    async def deploy(self) -> DeploymentResult:
        """Execute deployment."""
        pass
    
    @abstractmethod
    async def rollback(self, version: Optional[str] = None) -> DeploymentResult:
        """Rollback deployment."""
        pass
    
    @abstractmethod
    async def get_status(self) -> DeploymentStatus:
        """Get current deployment status."""
        pass
    
    @abstractmethod
    async def get_logs(self, lines: int = 100) -> List[str]:
        """Get deployment logs."""
        pass


class Deployment:
    """High-level deployment orchestrator."""
    
    def __init__(self, provider: BaseDeployment) -> None:
        self.provider = provider
    
    async def execute(self) -> DeploymentResult:
        """Execute deployment with proper error handling."""
        try:
            self.provider.add_log("Starting deployment...")
            result = await self.provider.deploy()
            
            if result.status == DeploymentStatus.SUCCESS:
                self.provider.add_log("Deployment completed successfully")
            else:
                self.provider.add_log(f"Deployment failed: {result.message}")
            
            return result
            
        except Exception as e:
            error_msg = f"Deployment error: {str(e)}"
            self.provider.add_log(error_msg)
            return DeploymentResult(
                status=DeploymentStatus.FAILED,
                message=error_msg,
                completed_at=datetime.now(),
            )
    
    async def rollback(self, version: Optional[str] = None) -> DeploymentResult:
        """Execute rollback with proper error handling."""
        try:
            self.provider.add_log(f"Starting rollback to version: {version or 'previous'}")
            result = await self.provider.rollback(version)
            
            if result.status == DeploymentStatus.SUCCESS:
                self.provider.add_log("Rollback completed successfully")
            else:
                self.provider.add_log(f"Rollback failed: {result.message}")
            
            return result
            
        except Exception as e:
            error_msg = f"Rollback error: {str(e)}"
            self.provider.add_log(error_msg)
            return DeploymentResult(
                status=DeploymentStatus.FAILED,
                message=error_msg,
                completed_at=datetime.now(),
            )
```

#### 4. 测试示例 (`tests/unit/test_deployment.py`)

```python
"""Unit tests for deployment functionality."""

import pytest
from unittest.mock import AsyncMock, Mock

from ci_deploy_tool.core.deployment import (
    BaseDeployment,
    Deployment,
    DeploymentConfig,
    DeploymentResult,
    DeploymentStatus,
)


class MockDeployment(BaseDeployment):
    """Mock deployment provider for testing."""
    
    async def deploy(self) -> DeploymentResult:
        return DeploymentResult(
            status=DeploymentStatus.SUCCESS,
            message="Mock deployment successful",
            deployment_id="mock-123",
        )
    
    async def rollback(self, version: str = None) -> DeploymentResult:
        return DeploymentResult(
            status=DeploymentStatus.SUCCESS,
            message=f"Rollback to {version or 'previous'} successful",
        )
    
    async def get_status(self) -> DeploymentStatus:
        return DeploymentStatus.SUCCESS
    
    async def get_logs(self, lines: int = 100) -> list[str]:
        return ["Log line 1", "Log line 2"]


@pytest.fixture
def deployment_config():
    """Create test deployment configuration."""
    return DeploymentConfig(
        name="test-app",
        version="1.0.0",
        environment="staging",
        image="test-app:1.0.0",
        replicas=2,
    )


@pytest.fixture
def mock_provider(deployment_config):
    """Create mock deployment provider."""
    return MockDeployment(deployment_config)


@pytest.fixture
def deployment(mock_provider):
    """Create deployment instance."""
    return Deployment(mock_provider)


class TestDeploymentConfig:
    """Test deployment configuration."""
    
    def test_valid_config(self):
        """Test valid configuration creation."""
        config = DeploymentConfig(
            name="test-app",
            version="1.0.0",
            environment="production",
            image="test-app:1.0.0",
        )
        
        assert config.name == "test-app"
        assert config.version == "1.0.0"
        assert config.environment == "production"
        assert config.image == "test-app:1.0.0"
        assert config.replicas == 1  # default value
    
    def test_invalid_replicas(self):
        """Test invalid replica count."""
        with pytest.raises(ValueError):
            DeploymentConfig(
                name="test-app",
                version="1.0.0", 
                environment="production",
                image="test-app:1.0.0",
                replicas=0,  # Should be >= 1
            )


class TestBaseDeployment:
    """Test base deployment functionality."""
    
    def test_initial_status(self, mock_provider):
        """Test initial deployment status."""
        assert mock_provider.status == DeploymentStatus.PENDING
        assert mock_provider.logs == []
    
    def test_add_log(self, mock_provider):
        """Test log addition."""
        mock_provider.add_log("Test message")
        logs = mock_provider.logs
        
        assert len(logs) == 1
        assert "Test message" in logs[0]
        assert logs[0].startswith("[")  # Should have timestamp
    
    @pytest.mark.asyncio
    async def test_deploy_success(self, mock_provider):
        """Test successful deployment."""
        result = await mock_provider.deploy()
        
        assert result.status == DeploymentStatus.SUCCESS
        assert result.message == "Mock deployment successful"
        assert result.deployment_id == "mock-123"
    
    @pytest.mark.asyncio 
    async def test_rollback_success(self, mock_provider):
        """Test successful rollback."""
        result = await mock_provider.rollback("1.0.0")
        
        assert result.status == DeploymentStatus.SUCCESS
        assert "1.0.0" in result.message


class TestDeployment:
    """Test high-level deployment orchestrator."""
    
    @pytest.mark.asyncio
    async def test_execute_success(self, deployment):
        """Test successful deployment execution."""
        result = await deployment.execute()
        
        assert result.status == DeploymentStatus.SUCCESS
        assert "Mock deployment successful" in result.message
    
    @pytest.mark.asyncio
    async def test_execute_with_logging(self, deployment):
        """Test deployment execution includes logging."""
        await deployment.execute()
        
        logs = deployment.provider.logs
        assert any("Starting deployment" in log for log in logs)
        assert any("completed successfully" in log for log in logs)
    
    @pytest.mark.asyncio
    async def test_execute_error_handling(self, deployment):
        """Test deployment error handling."""
        # Mock the provider to raise an exception
        deployment.provider.deploy = AsyncMock(
            side_effect=Exception("Network error")
        )
        
        result = await deployment.execute()
        
        assert result.status == DeploymentStatus.FAILED
        assert "Network error" in result.message
    
    @pytest.mark.asyncio
    async def test_rollback_success(self, deployment):
        """Test successful rollback."""
        result = await deployment.rollback("1.0.0")
        
        assert result.status == DeploymentStatus.SUCCESS
        assert "1.0.0" in result.message


class TestIntegration:
    """Integration tests."""
    
    @pytest.mark.asyncio
    async def test_full_deployment_cycle(self, deployment_config):
        """Test complete deployment and rollback cycle."""
        provider = MockDeployment(deployment_config)
        deployment = Deployment(provider)
        
        # Deploy
        deploy_result = await deployment.execute()
        assert deploy_result.status == DeploymentStatus.SUCCESS
        
        # Check status
        status = await provider.get_status()
        assert status == DeploymentStatus.SUCCESS
        
        # Rollback
        rollback_result = await deployment.rollback("0.9.0")
        assert rollback_result.status == DeploymentStatus.SUCCESS
        assert "0.9.0" in rollback_result.message
        
        # Verify logs were created
        logs = provider.logs
        assert len(logs) >= 2  # At least deploy and rollback logs
```

## 配置文件模板

### GitHub Actions 工作流

```yaml
# .github/workflows/ci.yml
name: CI/CD Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]
  release:
    types: [ published ]

env:
  PYTHON_VERSION: "3.11"

jobs:
  test:
    name: Test Suite
    runs-on: ubuntu-latest
    strategy:
      matrix:
        python-version: ["3.9", "3.10", "3.11", "3.12"]
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
    
    - name: Install uv
      uses: astral-sh/setup-uv@v3
      with:
        enable-cache: true
    
    - name: Set up Python ${{ matrix.python-version }}
      run: uv python install ${{ matrix.python-version }}
    
    - name: Install dependencies
      run: uv sync --all-extras --dev
    
    - name: Run linting
      run: |
        uv run ruff check .
        uv run ruff format . --check
    
    - name: Run type checking
      run: uv run mypy src
    
    - name: Run tests
      run: uv run pytest --cov --cov-report=xml
    
    - name: Upload coverage
      uses: codecov/codecov-action@v3
      if: matrix.python-version == '3.11'
      with:
        file: ./coverage.xml

  security:
    name: Security Scan
    runs-on: ubuntu-latest
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
    
    - name: Run Bandit security scan
      run: |
        pip install bandit[toml]
        bandit -r src -f json -o bandit-report.json || true
    
    - name: Upload security scan results
      uses: github/codeql-action/upload-sarif@v3
      if: always()
      with:
        sarif_file: bandit-report.json

  build:
    name: Build Package
    needs: [test, security]
    runs-on: ubuntu-latest
    if: github.event_name == 'release'
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4
    
    - name: Install uv
      uses: astral-sh/setup-uv@v3
    
    - name: Set up Python
      run: uv python install ${{ env.PYTHON_VERSION }}
    
    - name: Install build dependencies
      run: uv sync --group build
    
    - name: Build package
      run: uv build
    
    - name: Upload artifacts
      uses: actions/upload-artifact@v3
      with:
        name: dist
        path: dist/

  deploy:
    name: Deploy to PyPI
    needs: build
    runs-on: ubuntu-latest
    if: github.event_name == 'release'
    environment: pypi
    
    permissions:
      id-token: write
    
    steps:
    - name: Download artifacts
      uses: actions/download-artifact@v3
      with:
        name: dist
        path: dist/
    
    - name: Publish to PyPI
      uses: pypa/gh-action-pypi-publish@release/v1
```

### Pre-commit 配置

```yaml
# .pre-commit-config.yaml
default_language_version:
  python: python3.11

repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.4.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-merge-conflict
      - id: check-case-conflict
      - id: check-json
      - id: check-yaml
      - id: check-toml
      - id: check-added-large-files
      - id: check-docstring-first
      - id: debug-statements

  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.1.8
    hooks:
      - id: ruff
        args: [--fix, --exit-non-zero-on-fix]
      - id: ruff-format

  - repo: https://github.com/pre-commit/mirrors-mypy
    rev: v1.5.1
    hooks:
      - id: mypy
        additional_dependencies: [types-pyyaml, types-requests]
        args: [--strict, --ignore-missing-imports]

  - repo: https://github.com/PyCQA/bandit
    rev: 1.7.5
    hooks:
      - id: bandit
        args: [-c, pyproject.toml]

  - repo: https://github.com/python-poetry/poetry
    rev: 1.6.1
    hooks:
      - id: poetry-check
        files: pyproject.toml

  - repo: https://github.com/pre-commit/pygrep-hooks
    rev: v1.10.0
    hooks:
      - id: python-use-type-annotations
      - id: python-check-blanket-noqa
      - id: python-check-mock-methods

ci:
  autofix_commit_msg: |
    [pre-commit.ci] auto fixes from pre-commit hooks

    for more information, see https://pre-commit.ci
  autofix_prs: true
  autoupdate_branch: ''
  autoupdate_commit_msg: '[pre-commit.ci] pre-commit autoupdate'
  autoupdate_schedule: weekly
  skip: []
  submodules: false
```

## 开发工作流

### Makefile 自动化

```makefile
# Makefile
.PHONY: help install dev test lint format check build clean docs

# 默认目标
help:
	@echo "Available commands:"
	@echo "  install    Install production dependencies"
	@echo "  dev        Setup development environment"
	@echo "  test       Run test suite"
	@echo "  lint       Run linting checks"
	@echo "  format     Format code"
	@echo "  check      Run all quality checks"
	@echo "  build      Build package"
	@echo "  clean      Clean up build artifacts"
	@echo "  docs       Build documentation"

# 生产环境安装
install:
	uv sync --no-dev

# 开发环境设置
dev:
	uv sync --all-extras --dev
	uv run pre-commit install

# 运行测试
test:
	uv run pytest

# 测试覆盖率
test-cov:
	uv run pytest --cov --cov-report=html --cov-report=term

# 代码检查
lint:
	uv run ruff check .
	uv run mypy src

# 代码格式化
format:
	uv run ruff format .
	uv run ruff check . --fix

# 完整质量检查
check: format lint test

# 构建包
build:
	uv build

# 清理
clean:
	rm -rf build/
	rm -rf dist/
	rm -rf *.egg-info/
	rm -rf .coverage
	rm -rf htmlcov/
	rm -rf .pytest_cache/
	rm -rf .mypy_cache/
	rm -rf .ruff_cache/
	find . -type d -name __pycache__ -delete
	find . -type f -name "*.pyc" -delete

# 构建文档
docs:
	uv run mkdocs build

# 本地文档服务
docs-serve:
	uv run mkdocs serve

# 发布到 PyPI (测试)
publish-test:
	uv build
	uv run twine upload --repository testpypi dist/*

# 发布到 PyPI (生产)
publish:
	uv build
	uv run twine upload dist/*

# 安全检查
security:
	uv run bandit -r src

# 更新依赖
update:
	uv update
	uv run pre-commit autoupdate

# 初始化新项目
init-project:
	@echo "Initializing new CI tool project..."
	@read -p "Project name: " name; \
	uv init $$name --app; \
	cd $$name; \
	uv add click typer rich httpx pydantic python-dotenv; \
	uv add pytest pytest-cov ruff mypy pre-commit --dev
```

### 开发脚本 (`scripts/setup.sh`)

```bash
#!/bin/bash
set -e

echo "🚀 Setting up CI Deploy Tool development environment"

# 检查系统要求
echo "📋 Checking system requirements..."
if ! command -v uv &> /dev/null; then
    echo "❌ uv is not installed. Installing..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.cargo/bin:$PATH"
fi

echo "✅ uv version: $(uv --version)"

# 安装依赖
echo "📦 Installing dependencies..."
uv sync --all-extras --dev

# 设置 pre-commit
echo "🔧 Setting up pre-commit hooks..."
uv run pre-commit install

# 运行初始检查
echo "🧪 Running initial checks..."
uv run ruff check .
uv run ruff format . --check
uv run mypy src
uv run pytest --quiet

# 创建必要的目录
mkdir -p logs
mkdir -p data
mkdir -p config

echo "✅ Development environment setup complete!"
echo ""
echo "📝 Next steps:"
echo "  1. Activate virtual environment: source .venv/bin/activate"
echo "  2. Start coding: code ."
echo "  3. Run tests: make test"
echo "  4. Check code quality: make check"
```

## 代码质量标准

### 代码质量检查清单

```mermaid
flowchart TD
    A[代码提交] --> B{Pre-commit 检查}
    B -->|失败| C[修复问题]
    C --> B
    B -->|通过| D[推送到远程]
    
    D --> E[CI 流水线]
    E --> F[代码风格检查]
    E --> G[类型检查]
    E --> H[安全扫描]
    E --> I[单元测试]
    E --> J[集成测试]
    
    F --> K{所有检查通过?}
    G --> K
    H --> K
    I --> K
    J --> K
    
    K -->|否| L[构建失败]
    K -->|是| M[构建成功]
    
    M --> N{是否为发布?}
    N -->|否| O[完成]
    N -->|是| P[构建包]
    P --> Q[发布到 PyPI]
```

### 质量门禁标准

```python
# 质量门禁配置
QUALITY_GATES = {
    "test_coverage": 80,      # 测试覆盖率 >= 80%
    "max_complexity": 10,     # 圈复杂度 <= 10
    "max_line_length": 88,    # 行长度 <= 88
    "type_coverage": 90,      # 类型注解覆盖率 >= 90%
    "security_issues": 0,     # 安全问题 = 0
    "code_duplication": 5,    # 代码重复率 <= 5%
}
```

## 文档规范

### README.md 模板

```markdown
# CI Deploy Tool 🚀

[![CI](https://github.com/username/ci-deploy-tool/workflows/CI/badge.svg)](https://github.com/username/ci-deploy-tool/actions)
[![Coverage](https://codecov.io/gh/username/ci-deploy-tool/branch/main/graph/badge.svg)](https://codecov.io/gh/username/ci-deploy-tool)
[![PyPI version](https://badge.fury.io/py/ci-deploy-tool.svg)](https://badge.fury.io/py/ci-deploy-tool)
[![Python versions](https://img.shields.io/pypi/pyversions/ci-deploy-tool.svg)](https://pypi.org/project/ci-deploy-tool/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Modern CI/CD deployment automation tool built with Python.

## ✨ Features

- 🚀 **Fast**: Built with modern async Python
- 🔧 **Flexible**: Support multiple deployment targets
- 📊 **Observable**: Rich logging and monitoring
- 🛡️ **Secure**: Built-in security best practices
- 🎯 **Simple**: Easy to use CLI interface

## 🚀 Quick Start

### Installation

```bash
pip install ci-deploy-tool

# Or with specific providers
pip install ci-deploy-tool[aws,kubernetes]
```

### Basic Usage

```bash
# Deploy application
ci-deploy deploy --config deploy.yml

# Check status
ci-deploy status --deployment my-app

# Rollback
ci-deploy rollback --deployment my-app --version 1.0.0
```

## 📖 Documentation

- [Installation Guide](docs/installation.md)
- [Configuration Reference](docs/configuration.md)
- [API Documentation](docs/api.md)
- [Examples](docs/examples.md)

## 🛠️ Development

### Setup

```bash
# Clone repository
git clone https://github.com/username/ci-deploy-tool.git
cd ci-deploy-tool

# Setup development environment
make dev

# Run tests
make test
```

### Code Quality

This project uses modern Python tooling:

- **uv**: Fast package management
- **Ruff**: Lightning-fast linting and formatting
- **MyPy**: Static type checking  
- **Pytest**: Testing framework

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details.

## 📞 Support

- 📚 [Documentation](https://ci-deploy-tool.readthedocs.io/)
- 🐛 [Bug Reports](https://github.com/username/ci-deploy-tool/issues)
- 💬 [Discussions](https://github.com/username/ci-deploy-tool/discussions)
```

## 发布流程

### 版本管理策略

```mermaid
gitGraph
    commit id: "Initial"
    branch develop
    checkout develop
    commit id: "Feature A"
    commit id: "Feature B"
    checkout main
    merge develop
    commit id: "Release 1.0.0" tag: "v1.0.0"
    
    checkout develop
    commit id: "Feature C"
    commit id: "Hotfix"
    checkout main
    merge develop
    commit id: "Release 1.1.0" tag: "v1.1.0"
```

### 自动化发布脚本

```bash
#!/bin/bash
# scripts/release.sh

set -e

VERSION=$1
if [ -z "$VERSION" ]; then
    echo "Usage: $0 <version>"
    echo "Example: $0 1.2.0"
    exit 1
fi

echo "🚀 Preparing release $VERSION"

# 更新版本号
echo "📝 Updating version in pyproject.toml..."
sed -i.bak "s/version = .*/version = \"$VERSION\"/" pyproject.toml
rm pyproject.toml.bak

# 更新 CHANGELOG
echo "📝 Please update CHANGELOG.md with release notes"
read -p "Press Enter to continue..."

# 提交版本更新
git add pyproject.toml CHANGELOG.md
git commit -m "chore: bump version to $VERSION"

# 创建标签
git tag -a "v$VERSION" -m "Release version $VERSION"

# 推送到远程
git push origin main --tags

echo "✅ Release $VERSION prepared!"
echo "📦 GitHub Actions will automatically build and publish to PyPI"
```

这套完整的项目模板为 CI 工具开发提供了标准化的结构和工作流程。下一章我们将专门讨论 CI/CD 工具开发的专业知识。

👉 [下一章：CI/CD 工具开发专题](./06-ci-tools-development.md)