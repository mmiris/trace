# 代码质量工具 Ruff

> 极速的现代 Python Linter 和代码格式化工具

## 目录
- [Ruff 简介](#ruff-简介)
- [安装与配置](#安装与配置)
- [Linting 功能](#linting-功能)
- [代码格式化](#代码格式化)
- [VS Code 集成](#vs-code-集成)
- [配置选项](#配置选项)
- [CI/CD 集成](#cicd-集成)
- [迁移指南](#迁移指南)

## Ruff 简介

### 什么是 Ruff

Ruff 是用 Rust 编写的极速 Python Linter 和格式化工具，旨在替代多个传统工具：

```
传统工具链:
flake8 + black + isort + pyupgrade + autoflake + ...
⬇️
现代解决方案:
ruff ✨ (一个工具搞定所有)
```

### 性能对比

```
检查大型代码库 (~50,000 行 Python 代码):

flake8:     ~30 秒
pylint:     ~45 秒 
ruff:       ~0.2 秒  🚀 快 150 倍!

格式化代码:
black:      ~8 秒
ruff format: ~0.1 秒 🚀 快 80 倍!
```

### 核心优势

```mermaid
mindmap
  root)Ruff 优势(
    性能
      Rust实现
      并行处理
      增量检查
      智能缓存
    功能完整
      800+ 规则
      自动修复
      代码格式化
      导入排序
    易用性
      零配置启动
      VS Code集成
      清晰错误信息
      兼容现有配置
    可定制
      规则选择
      配置灵活
      插件系统
      团队标准
```

## 安装与配置

### 安装方式

```bash
# 使用 uv (推荐)
uv add ruff --dev

# 使用 pip
pip install ruff

# 使用 pipx (全局安装)
pipx install ruff

# 使用 Homebrew (Mac)
brew install ruff
```

### 验证安装

```bash
ruff --version
# ruff 0.1.8

ruff check --help
# 查看可用选项
```

## Linting 功能

### 基本用法

```bash
# 检查当前目录
ruff check .

# 检查特定文件
ruff check src/main.py

# 检查并自动修复
ruff check . --fix

# 显示详细信息
ruff check . --verbose

# 仅显示错误统计
ruff check . --statistics
```

### 规则分类

Ruff 包含 800+ 规则，分为不同类别：

| 类别 | 代码 | 说明 | 示例规则 |
|------|------|------|----------|
| **pycodestyle** | E, W | PEP 8 风格检查 | E501 (行太长) |
| **Pyflakes** | F | 逻辑错误检查 | F841 (未使用变量) |
| **isort** | I | 导入排序 | I001 (导入顺序) |
| **pydocstyle** | D | 文档字符串 | D100 (缺少文档) |
| **pyupgrade** | UP | Python 版本升级 | UP006 (使用新语法) |
| **flake8-bugbear** | B | 常见 bug 模式 | B006 (可变默认参数) |
| **flake8-simplify** | SIM | 代码简化 | SIM102 (使用三元操作符) |
| **flake8-comprehensions** | C4 | 列表推导式优化 | C416 (不必要的推导式) |

### 实际检查示例

```python
# problematic_code.py
import os, sys  # I001: 应该分行导入
import requests
import json  # I001: 导入顺序错误

def get_data(url=None, timeout=[]):  # B006: 可变默认参数
    """Get data from API"""  # D100: 缺少详细文档
    
    unused_var = "hello"  # F841: 未使用变量
    
    if url == None:  # E711: 应使用 is None
        return None
        
    response = requests.get(url, timeout=timeout)
    
    # 不必要的列表推导式
    data = [x for x in response.json()]  # C416
    
    return data

# 过长的行 (超过 88 字符)
very_long_variable_name = "这是一个非常长的字符串，超过了推荐的行长度限制，应该被格式化" # E501
```

运行检查：
```bash
ruff check problematic_code.py
```

输出：
```
problematic_code.py:1:10: E401 Multiple imports on one line
problematic_code.py:1:1: I001 Import block is un-sorted or un-formatted
problematic_code.py:5:25: B006 Do not use mutable data structures for argument defaults
problematic_code.py:6:5: D100 Missing docstring in public function
problematic_code.py:8:17: F841 Local variable `unused_var` is assigned to but never used
problematic_code.py:10:12: E711 Comparison to `None` should be `cond is None`
problematic_code.py:15:12: C416 Unnecessary `list` comprehension (rewrite as `list(response.json())`)
problematic_code.py:19:89: E501 Line too long (108 > 88 characters)
```

### 自动修复

```python
# 修复后的代码 (运行 ruff check --fix)
import json
import os
import sys

import requests


def get_data(url=None, timeout=None):
    """
    Get data from API.
    
    Args:
        url: The API endpoint URL
        timeout: Request timeout in seconds
        
    Returns:
        JSON data from the API response
    """
    if timeout is None:
        timeout = []
    
    if url is None:
        return None
        
    response = requests.get(url, timeout=timeout)
    
    # 简化的代码
    data = list(response.json())
    
    return data


# 格式化后的长行
very_long_variable_name = (
    "这是一个非常长的字符串，超过了推荐的行长度限制，应该被格式化"
)
```

## 代码格式化

### 基本格式化

```bash
# 格式化代码 (类似 black)
ruff format .

# 检查格式但不修改
ruff format . --check

# 格式化特定文件
ruff format src/main.py

# 显示格式化差异
ruff format . --diff
```

### 格式化示例

```python
# 格式化前
def complex_function(param1,param2,param3="default",param4=None):
    if param1=="test" and param2>10 and param4 is not None:
        result=[x*2 for x in range(param2) if x%2==0]
        return {"data":result,"status":"success"}
    else:return None

# 格式化后
def complex_function(param1, param2, param3="default", param4=None):
    if param1 == "test" and param2 > 10 and param4 is not None:
        result = [x * 2 for x in range(param2) if x % 2 == 0]
        return {"data": result, "status": "success"}
    else:
        return None
```

## VS Code 集成

### 扩展安装

```bash
# 安装 Ruff VS Code 扩展
code --install-extension charliermarsh.ruff
```

### VS Code 配置

在 `.vscode/settings.json` 中配置：

```json
{
    // 启用 Ruff 作为默认 linter
    "python.linting.enabled": true,
    "python.linting.ruffEnabled": true,
    
    // 禁用其他 linter (避免冲突)
    "python.linting.flake8Enabled": false,
    "python.linting.pylintEnabled": false,
    
    // Ruff 作为格式化工具
    "[python]": {
        "editor.defaultFormatter": "charliermarsh.ruff",
        "editor.formatOnSave": true,
        "editor.codeActionsOnSave": {
            "source.fixAll.ruff": "explicit",
            "source.organizeImports.ruff": "explicit"
        }
    },
    
    // Ruff 特定设置
    "ruff.lint.enable": true,
    "ruff.lint.run": "onType",  // 实时检查
    "ruff.format.args": ["--line-length=88"],
    "ruff.lint.args": ["--select=E,W,F,I,N,UP,B"]
}
```

### 工作区任务配置

在 `.vscode/tasks.json` 中添加：

```json
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "ruff-check",
            "type": "shell",
            "command": "uv",
            "args": ["run", "ruff", "check", "."],
            "group": "build",
            "presentation": {
                "echo": true,
                "reveal": "always",
                "focus": false,
                "panel": "shared"
            },
            "problemMatcher": {
                "owner": "python",
                "fileLocation": ["relative", "${workspaceFolder}"],
                "pattern": {
                    "regexp": "^(.+):(\\d+):(\\d+): (\\w+) (.+)$",
                    "file": 1,
                    "line": 2,
                    "column": 3,
                    "severity": 4,
                    "message": 5
                }
            }
        },
        {
            "label": "ruff-format",
            "type": "shell", 
            "command": "uv",
            "args": ["run", "ruff", "format", "."],
            "group": "build"
        }
    ]
}
```

## 配置选项

### pyproject.toml 配置

```toml
[tool.ruff]
# 基础设置
line-length = 88
target-version = "py39"
indent-width = 4

# 包含和排除文件
include = ["*.py", "*.pyi", "**/pyproject.toml"]
exclude = [
    ".bzr",
    ".direnv", 
    ".eggs",
    ".git",
    ".git-rewrite",
    ".hg",
    ".mypy_cache",
    ".nox",
    ".pants.d",
    ".pytype",
    ".ruff_cache",
    ".svn",
    ".tox",
    ".venv",
    "__pypackages__",
    "_build",
    "buck-out",
    "build",
    "dist",
    "node_modules",
    "venv",
    "migrations",  # Django migrations
]

# 修复设置
fix = true
show-fixes = true

[tool.ruff.lint]
# 启用的规则
select = [
    "E",   # pycodestyle errors
    "W",   # pycodestyle warnings
    "F",   # Pyflakes
    "I",   # isort
    "N",   # pep8-naming
    "UP",  # pyupgrade
    "B",   # flake8-bugbear
    "C4",  # flake8-comprehensions
    "SIM", # flake8-simplify
    "TCH", # flake8-type-checking
    "RUF", # Ruff-specific rules
]

# 忽略的规则
ignore = [
    "E501",   # 行长度 (由 formatter 处理)
    "B008",   # function-call-in-default-argument
    "N812",   # lowercase-imported-as-non-lowercase
    "RUF012", # mutable-class-default
]

# 每个文件的规则忽略
[tool.ruff.lint.per-file-ignores]
"__init__.py" = ["F401", "F403"]  # 允许未使用的导入
"tests/**/*.py" = ["S101", "D"]   # 测试文件允许 assert 和缺少文档
"migrations/**/*.py" = ["E501"]   # 迁移文件忽略行长度

# 规则特定配置
[tool.ruff.lint.isort]
known-first-party = ["my_ci_tool"]
known-third-party = ["requests", "click", "typer"]
section-order = ["future", "standard-library", "third-party", "first-party", "local-folder"]

[tool.ruff.lint.mccabe]
max-complexity = 10

[tool.ruff.lint.pydocstyle]
convention = "google"  # 或 "numpy", "pep257"

[tool.ruff.lint.pyupgrade]
keep-runtime-typing = true

# 格式化配置
[tool.ruff.format]
quote-style = "double"
indent-style = "space"
skip-magic-trailing-comma = false
line-ending = "auto"
```

### 命令行配置

```bash
# 选择特定规则
ruff check . --select E,W,F,I

# 忽略特定规则
ruff check . --ignore E501,W503

# 设置行长度
ruff check . --line-length 100

# 仅显示错误
ruff check . --quiet

# 输出格式
ruff check . --format json
ruff check . --format github  # GitHub Actions
```

## CI/CD 集成

### GitHub Actions

```yaml
name: Code Quality

on: [push, pull_request]

jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v4
    
    - name: Install uv
      uses: astral-sh/setup-uv@v3
    
    - name: Set up Python
      run: uv python install 3.11
    
    - name: Install dependencies
      run: uv sync --dev
    
    - name: Run Ruff linting
      run: uv run ruff check . --output-format=github
    
    - name: Run Ruff formatting
      run: uv run ruff format . --check
```

### Pre-commit Hook

创建 `.pre-commit-config.yaml`:

```yaml
repos:
  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.1.8
    hooks:
      # Linter
      - id: ruff
        args: [--fix, --exit-non-zero-on-fix]
      # Formatter  
      - id: ruff-format
```

安装和使用：
```bash
uv add pre-commit --dev
uv run pre-commit install
uv run pre-commit run --all-files
```

### Makefile 集成

```makefile
# Makefile
.PHONY: lint format check test

# 代码检查
lint:
	uv run ruff check .

# 代码格式化
format:
	uv run ruff format .
	uv run ruff check . --fix

# 检查格式和规则
check:
	uv run ruff format . --check
	uv run ruff check .

# 完整的质量检查
quality: format lint test

test:
	uv run pytest

# CI 检查 (不修改文件)
ci-check:
	uv run ruff check . --no-fix
	uv run ruff format . --check
```

## 迁移指南

### 从 Black + isort + flake8

#### 1. 卸载旧工具

```bash
uv remove black isort flake8 flake8-bugbear
```

#### 2. 安装 Ruff

```bash
uv add ruff --dev
```

#### 3. 配置迁移

```toml
# 旧配置 (pyproject.toml)
[tool.black]
line-length = 88
target-version = ['py39']

[tool.isort]
profile = "black"
line_length = 88

[tool.flake8]  # 实际上 flake8 不支持 pyproject.toml
max-line-length = 88
extend-ignore = ["E203", "W503"]

# ⬇️ 迁移到 Ruff

[tool.ruff]
line-length = 88
target-version = "py39"

[tool.ruff.lint]
select = ["E", "W", "F", "I", "B"]
ignore = ["E203", "W503"]

[tool.ruff.lint.isort]
profile = "black"
```

#### 4. VS Code 配置更新

```json
{
    // 删除旧配置
    // "python.formatting.provider": "black",
    // "python.linting.flake8Enabled": true,
    
    // 新配置
    "[python]": {
        "editor.defaultFormatter": "charliermarsh.ruff"
    }
}
```

### 从 Pylint

```bash
# 替换 Pylint
uv remove pylint
uv add ruff --dev

# 迁移配置
# pylint 的许多检查可以用 Ruff 的规则组合实现
```

配置映射：

| Pylint 功能 | Ruff 等效 |
|-------------|-----------|
| 代码风格检查 | E, W 规则组 |
| 逻辑错误检查 | F 规则组 |
| 代码复杂度 | C901 (McCabe) |
| 命名约定 | N 规则组 |
| 文档检查 | D 规则组 |

## 高级用法

### 1. 自定义规则插件

```python
# my_custom_rules.py
from ruff import Rule

class NoTodoComments(Rule):
    """禁止 TODO 注释"""
    code = "TODO001"
    message = "TODO comments are not allowed"
    
    def check(self, node):
        # 检查逻辑
        pass
```

### 2. 批量代码修复

```bash
# 逐步启用更严格的规则
ruff check . --select E --fix    # 先修复基础格式问题
ruff check . --select W --fix    # 然后修复警告
ruff check . --select F --fix    # 最后修复逻辑错误

# 升级 Python 语法
ruff check . --select UP --fix   # 自动升级到新语法
```

### 3. 性能优化

```bash
# 并行检查 (默认启用)
export RUFF_CACHE_DIR=/tmp/ruff-cache

# 仅检查变更文件
git diff --name-only | xargs ruff check

# 增量检查
ruff check . --diff
```

## 常见问题和解决方案

### 1. 规则冲突处理

```toml
# 解决 E501 与 formatter 冲突
[tool.ruff.lint]
ignore = ["E501"]  # formatter 会处理行长度

# 解决 Black 兼容性问题
[tool.ruff.lint]
ignore = ["E203", "W503"]
```

### 2. 大型代码库迁移

```bash
# 分阶段迁移
ruff check . --select E --fix --unsafe-fixes  # 阶段1：基础修复
ruff check . --select W --fix                 # 阶段2：警告修复  
ruff check . --select F --fix                 # 阶段3：逻辑修复
```

### 3. 团队标准统一

```toml
# 严格的团队配置
[tool.ruff]
line-length = 88
target-version = "py39"

[tool.ruff.lint]
select = ["ALL"]  # 启用所有规则
ignore = [
    "ANN",    # 类型注解 (逐步引入)
    "D",      # 文档字符串 (逐步引入) 
    "COM812", # 尾随逗号
    "ISC001", # 字符串连接
]
```

## 下一步

代码质量工具配置完成！现在让我们学习如何创建标准化的项目模板：

👉 [下一章：项目模板与最佳实践](./05-project-templates.md)