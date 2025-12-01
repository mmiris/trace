# 现代包管理工具 uv

> 极速、现代化的 Python 包管理器和项目管理工具

## 目录
- [为什么选择 uv](#为什么选择-uv)
- [安装与配置](#安装与配置)
- [基础使用](#基础使用)
- [项目管理](#项目管理)
- [依赖管理](#依赖管理)
- [Python 版本管理](#python-版本管理)
- [CI/CD 集成](#cicd-集成)
- [高级功能](#高级功能)

## 为什么选择 uv

### 性能对比

uv 由 Rust 编写，性能远超传统工具：

```
安装 FastAPI 及其依赖 (26 个包):
pip:     ~45 秒
poetry:  ~35 秒
uv:      ~2 秒    🚀 快 20 倍!

解析复杂依赖关系:
pip:     经常失败
poetry:  ~120 秒
uv:      ~8 秒     🚀 快 15 倍!
```

### 核心优势

```mermaid
mindmap
  root)uv 核心优势(
    性能
      Rust实现
      并行安装
      智能缓存
      极速解析
    兼容性
      pip兼容接口
      pyproject.toml
      requirements.txt
      多平台支持
    功能全面
      包管理
      项目管理
      版本管理
      环境隔离
    开发体验
      零配置启动
      清晰的错误信息
      丰富的CLI
      自动环境检测
```

## Installation

### 官方推荐方式

```bash
# Linux/Mac - 官方安装脚本
curl -LsSf https://astral.sh/uv/install.sh | sh

# Windows - PowerShell
powershell -c "irm https://astral.sh/uv/install.ps1 | iex"

# 使用 Homebrew (Mac)
brew install uv

# 使用 pip (任意平台)
pip install uv

# 使用 pipx (推荐给 Python 开发者)
pipx install uv
```

### 验证安装

```bash
uv --version
# uv 0.4.18 (Rust 1.75.0)

# 检查可用命令
uv --help
```

## 基础使用

### 项目初始化

```bash
# 创建新项目
uv init my-ci-tool
cd my-ci-tool

# 项目结构
tree .
# .
# ├── README.md
# ├── pyproject.toml
# └── src/
#     └── my_ci_tool/
#         └── __init__.py
```

生成的 `pyproject.toml`:
```toml
[project]
name = "my-ci-tool"
version = "0.1.0"
description = "A CI/CD automation tool"
readme = "README.md"
requires-python = ">=3.8"
dependencies = []

[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"
```

### 虚拟环境管理

```bash
# 创建虚拟环境
uv venv

# 指定 Python 版本
uv venv --python 3.11

# 激活环境 (自动检测操作系统)
source .venv/bin/activate     # Linux/Mac
# .venv\Scripts\activate      # Windows

# 检查环境状态
uv venv --show-path
# /path/to/project/.venv
```

### 包安装和管理

```bash
# 安装单个包
uv add requests

# 安装特定版本
uv add "requests==2.31.0"

# 安装开发依赖
uv add pytest ruff mypy --dev

# 安装可选依赖组
uv add "fastapi[all]"

# 从 requirements.txt 安装
uv add -r requirements.txt

# 移除包
uv remove requests

# 更新包
uv update requests

# 更新所有包
uv update
```

## 项目管理

### 完整的项目生命周期

```bash
# 1. 创建项目
uv init ci-deploy-tool --app
cd ci-deploy-tool

# 2. 添加依赖
uv add click typer rich
uv add pytest pytest-cov ruff mypy --dev

# 3. 同步环境
uv sync

# 4. 运行脚本
uv run python -m ci_deploy_tool

# 5. 运行测试
uv run pytest

# 6. 构建分发包
uv build
```

### pyproject.toml 配置示例

```toml
[project]
name = "ci-deploy-tool"
version = "0.2.0"
description = "Enterprise CI/CD deployment automation tool"
authors = [
    {name = "Your Name", email = "your.email@example.com"}
]
readme = "README.md"
license = "MIT"
requires-python = ">=3.9"
keywords = ["ci", "cd", "deployment", "automation"]
classifiers = [
    "Development Status :: 4 - Beta",
    "Intended Audience :: Developers",
    "License :: OSI Approved :: MIT License",
    "Programming Language :: Python :: 3.9",
    "Programming Language :: Python :: 3.10",
    "Programming Language :: Python :: 3.11",
    "Programming Language :: Python :: 3.12",
]

# 生产依赖
dependencies = [
    "click>=8.0.0",
    "typer>=0.9.0", 
    "rich>=13.0.0",
    "httpx>=0.24.0",
    "pydantic>=2.0.0",
    "python-dotenv>=1.0.0",
]

# 可选依赖组
[project.optional-dependencies]
aws = ["boto3>=1.26.0", "awscli>=1.27.0"]
azure = ["azure-cli>=2.45.0"]
gcp = ["google-cloud-sdk"]

# 开发依赖
[dependency-groups]
dev = [
    "pytest>=7.0.0",
    "pytest-cov>=4.0.0",
    "pytest-mock>=3.10.0",
    "ruff>=0.1.0",
    "mypy>=1.5.0",
    "pre-commit>=3.0.0",
]
docs = [
    "mkdocs>=1.5.0",
    "mkdocs-material>=9.0.0",
]

# 脚本入口点
[project.scripts]
ci-deploy = "ci_deploy_tool:main"
deploy = "ci_deploy_tool.cli:deploy_command"

# URLs
[project.urls]
Homepage = "https://github.com/username/ci-deploy-tool"
Repository = "https://github.com/username/ci-deploy-tool.git" 
Documentation = "https://ci-deploy-tool.readthedocs.io/"
Changelog = "https://github.com/username/ci-deploy-tool/blob/main/CHANGELOG.md"

# 构建系统
[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

# 工具配置
[tool.ruff]
line-length = 88
target-version = "py39"

[tool.ruff.lint]
select = ["E", "F", "I", "N", "W", "UP"]
ignore = ["E501"]

[tool.mypy]
python_version = "3.9"
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true

[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = "--cov=ci_deploy_tool --cov-report=term-missing"

[tool.coverage.run]
source = ["ci_deploy_tool"]

[tool.coverage.report]
exclude_lines = [
    "pragma: no cover",
    "def __repr__",
    "raise AssertionError",
    "raise NotImplementedError",
]
```

## 依赖管理

### 锁定文件

uv 会自动生成 `uv.lock` 文件，确保环境的可重现性：

```toml
# uv.lock (简化版本)
[[package]]
name = "click"
version = "8.1.7"
source = { registry = "https://pypi.org/simple" }
dependencies = [
    { name = "colorama", marker = "platform_system == 'Windows'" },
]

[[package]]
name = "colorama"
version = "0.4.6"
source = { registry = "https://pypi.org/simple" }
```

### 依赖解析策略

```bash
# 最小版本解析 (默认)
uv add "requests>=2.25.0"

# 最新版本解析
uv add requests --upgrade

# 预发布版本
uv add "django>=4.2.0" --prerelease=allow

# 仅解析，不安装
uv resolve

# 查看依赖树
uv tree
```

### 环境同步

```bash
# 完全同步 (安装所有依赖)
uv sync

# 仅同步生产依赖
uv sync --no-dev

# 同步特定组
uv sync --group docs

# 强制重新同步
uv sync --refresh
```

## Python 版本管理

### 安装 Python 版本

```bash
# 列出可用版本
uv python list

# 安装特定版本
uv python install 3.11
uv python install 3.12

# 安装最新版本
uv python install

# 查看已安装版本
uv python list --only-installed
```

### 项目 Python 版本

```bash
# 为项目设置 Python 版本
uv python pin 3.11

# 查看项目 Python 版本
uv python show

# 使用特定版本创建环境
uv venv --python 3.11
```

## CI/CD 集成

### GitHub Actions 配置

```yaml
# .github/workflows/test.yml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        python-version: ["3.9", "3.10", "3.11", "3.12"]
    
    steps:
    - uses: actions/checkout@v4
    
    - name: Install uv
      uses: astral-sh/setup-uv@v3
      with:
        version: "latest"
    
    - name: Set up Python
      run: uv python install ${{ matrix.python-version }}
    
    - name: Install dependencies
      run: uv sync --all-extras --dev
    
    - name: Run tests
      run: uv run pytest
    
    - name: Run linting
      run: uv run ruff check .
    
    - name: Run type checking
      run: uv run mypy .
```

### Docker 集成

```dockerfile
# Dockerfile
FROM python:3.11-slim

WORKDIR /app

# 安装 uv
COPY --from=ghcr.io/astral-sh/uv:latest /uv /bin/uv

# 复制依赖文件
COPY pyproject.toml uv.lock ./

# 安装依赖
RUN uv sync --frozen --no-cache

# 复制应用代码
COPY . .

# 运行应用
CMD ["uv", "run", "python", "-m", "ci_deploy_tool"]
```

### 多环境配置

```bash
# 开发环境
uv sync --group dev

# 测试环境
uv sync --no-dev --group test

# 生产环境
uv sync --no-dev --no-cache
```

## 高级功能

### 工作空间 (Workspace)

对于多包项目：

```toml
# 根目录 pyproject.toml
[tool.uv.workspace]
members = ["packages/*"]

[tool.uv]
dev-dependencies = [
    "pytest>=7.0.0",
    "ruff>=0.1.0",
]
```

目录结构：
```
project/
├── pyproject.toml
└── packages/
    ├── core/
    │   └── pyproject.toml
    ├── cli/
    │   └── pyproject.toml
    └── api/
        └── pyproject.toml
```

### 脚本运行

```bash
# 运行 Python 脚本
uv run python script.py

# 运行模块
uv run -m pytest

# 运行可执行文件
uv run mypy .

# 在不激活环境的情况下运行
uv run --no-project python --version
```

### 缓存管理

```bash
# 查看缓存大小
uv cache dir
uv cache info

# 清理缓存
uv cache clean

# 清理特定包缓存
uv cache clean requests
```

### 配置文件

创建 `~/.config/uv/uv.toml` 或项目根目录下的 `uv.toml`:

```toml
[pip]
# 默认索引 URL
index-url = "https://pypi.org/simple"
extra-index-url = ["https://pypi.company.com/simple"]

# 信任的主机
trusted-host = ["pypi.company.com"]

# 超时设置
timeout = 60

[tool.uv]
# 默认 Python 版本
python = "3.11"

# 虚拟环境位置
venv = ".venv"

# 开发依赖
dev-dependencies = [
    "pytest",
    "ruff",
    "mypy",
]
```

## 迁移指南

### 从 pip + requirements.txt

```bash
# 1. 创建新项目结构
uv init --app my-project

# 2. 从 requirements.txt 迁移
uv add -r requirements.txt
uv add -r requirements-dev.txt --dev

# 3. 生成新的配置
# pyproject.toml 和 uv.lock 已自动生成
```

### 从 Poetry

```bash
# 1. 读取 pyproject.toml (uv 会自动处理)
uv sync

# 2. 可选：清理 poetry 特定配置
# 移除 [tool.poetry] 部分，保留 [project] 部分
```

### 从 Pipenv

```bash
# 1. 从 Pipfile 迁移
uv init

# 2. 手动添加依赖 (参考 Pipfile)
uv add requests click
uv add pytest --dev

# 3. 删除旧文件
rm Pipfile Pipfile.lock
```

## 最佳实践

### 1. 项目结构

```
my-ci-tool/
├── pyproject.toml          # 项目配置
├── uv.lock                 # 锁定文件 (提交到 Git)
├── README.md
├── src/
│   └── my_ci_tool/
│       ├── __init__.py
│       ├── cli.py
│       └── core.py
├── tests/
│   ├── __init__.py
│   ├── test_cli.py
│   └── test_core.py
├── docs/
└── scripts/
    ├── setup.sh
    └── deploy.sh
```

### 2. 开发工作流

```bash
# 日常开发循环
uv run ruff check .              # 检查代码质量
uv run ruff format .             # 格式化代码
uv run mypy .                    # 类型检查
uv run pytest                   # 运行测试
uv run pytest --cov             # 测试覆盖率
```

### 3. 脚本自动化

创建 `scripts/dev.sh`:
```bash
#!/bin/bash
set -e

echo "🔧 Setting up development environment..."
uv sync --all-extras --dev

echo "🧹 Linting and formatting..."
uv run ruff check . --fix
uv run ruff format .

echo "🔍 Type checking..."
uv run mypy .

echo "🧪 Running tests..."
uv run pytest --cov

echo "✅ Development setup complete!"
```

## 性能优化技巧

### 1. 并行安装

```bash
# uv 默认并行安装，但可以调整
export UV_CONCURRENT_INSTALLS=10
```

### 2. 缓存策略

```bash
# 预热缓存
uv cache warm

# 使用本地缓存
uv sync --no-network  # 仅使用缓存，不联网
```

### 3. CI 优化

```yaml
# 在 CI 中缓存 uv
- name: Cache uv
  uses: actions/cache@v3
  with:
    path: ~/.cache/uv
    key: uv-${{ runner.os }}-${{ hashFiles('uv.lock') }}
```

## 下一步

现在你已经掌握了 uv 的强大功能，让我们继续学习代码质量工具：

👉 [下一章：代码质量工具 Ruff](./04-ruff-linter-formatter.md)