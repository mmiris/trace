# VS Code Python 开发环境配置

> 打造现代化的 Python 开发环境

## 目录
- [快速配置](#quick-setup)
- [基础环境准备](#基础环境准备)
- [VS Code 安装与配置](#vs-code-安装与配置)
- [必备扩展安装](#必备扩展安装)
- [工作区配置](#工作区配置)
- [调试配置](#调试配置)
- [高级配置](#高级配置)

## Quick Setup

⚡ **5 分钟快速配置** - 适合急于开始的开发者

```bash
# 1. 安装 uv (包管理器)
curl -LsSf https://astral.sh/uv/install.sh | sh

# 2. 创建项目
uv init my-ci-tool
cd my-ci-tool

# 3. 安装开发依赖
uv add ruff pytest mypy --dev

# 4. 激活环境
source .venv/bin/activate  # Linux/Mac
# .venv\Scripts\activate   # Windows
```

在 VS Code 中安装这些扩展：
- Python (Microsoft)
- Ruff (Charliermarsh) 
- Python Debugger (Microsoft)

配置完成！跳转到[项目模板](./05-project-templates.md)开始开发。

---

## 基础环境准备

### 1. Python 版本管理

现代 Python 开发推荐使用多版本管理：

```bash
# 使用 uv 管理 Python 版本 (推荐)
uv python install 3.11 3.12

# 或使用 pyenv (传统方式)
pyenv install 3.11.0
pyenv install 3.12.0
pyenv global 3.11.0
```

### 2. 系统要求检查

```bash
# 检查 Python 版本
python --version  # 应该 >= 3.8

# 检查 pip 版本
pip --version     # 应该是最新版

# 检查 git 配置
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

## VS Code 安装与配置

### 1. 下载安装 VS Code

访问 [VS Code 官网](https://code.visualstudio.com/) 下载适合你系统的版本。

### 2. 基础配置

打开 VS Code，按 `Ctrl/Cmd + Shift + P` 打开命令面板，输入 "Settings" 打开设置。

**推荐的基础设置：**

```json
{
    // 编辑器设置
    "editor.fontSize": 14,
    "editor.fontFamily": "'Fira Code', 'JetBrains Mono', Consolas, monospace",
    "editor.fontLigatures": true,
    "editor.tabSize": 4,
    "editor.insertSpaces": true,
    "editor.renderWhitespace": "boundary",
    "editor.rulers": [88, 120],
    
    // 文件设置
    "files.autoSave": "onFocusChange",
    "files.trimTrailingWhitespace": true,
    "files.insertFinalNewline": true,
    
    // 终端设置
    "terminal.integrated.fontSize": 13,
    "terminal.integrated.shell.osx": "/bin/zsh",
    
    // Python 特定设置
    "python.defaultInterpreterPath": "./venv/bin/python",
    "python.terminal.activateEnvironment": true
}
```

## 必备扩展安装

### Python 开发核心扩展

```bash
# 通过命令行安装 (推荐)
code --install-extension ms-python.python
code --install-extension charliermarsh.ruff
code --install-extension ms-python.debugpy
code --install-extension ms-python.mypy-type-checker
```

### 扩展功能说明

| 扩展名 | 功能 | 必需性 |
|--------|------|--------|
| **Python** | Python 语言支持、智能提示 | ✅ 必需 |
| **Ruff** | 现代化的 linter 和 formatter | ✅ 必需 |
| **Python Debugger** | 调试器支持 | ✅ 必需 |
| **Mypy** | 静态类型检查 | 🔶 推荐 |
| **Jupyter** | Notebook 支持 | 🔶 可选 |
| **GitLens** | Git 增强功能 | 🔶 推荐 |
| **Thunder Client** | API 测试 (CI 工具开发常用) | 🔶 推荐 |

### 生产力扩展

```bash
# 额外的生产力工具
code --install-extension eamodio.gitlens
code --install-extension rangav.vscode-thunder-client
code --install-extension ms-vscode.vscode-json
code --install-extension redhat.vscode-yaml
code --install-extension ms-vsliveshare.vsliveshare
```

## 工作区配置

### 1. 创建 .vscode 配置目录

```bash
mkdir .vscode
```

### 2. settings.json - 项目特定设置

创建 `.vscode/settings.json`：

```json
{
    // Python 解释器设置
    "python.defaultInterpreterPath": "./.venv/bin/python",
    "python.terminal.activateEnvironment": true,
    
    // Ruff 配置
    "[python]": {
        "editor.formatOnSave": true,
        "editor.codeActionsOnSave": {
            "source.fixAll.ruff": "explicit",
            "source.organizeImports.ruff": "explicit"
        },
        "editor.defaultFormatter": "charliermarsh.ruff"
    },
    
    // 文件关联
    "files.associations": {
        "*.yml": "yaml",
        "*.yaml": "yaml",
        "Dockerfile*": "dockerfile",
        "*.jenkinsfile": "groovy"
    },
    
    // 搜索排除
    "search.exclude": {
        "**/.venv": true,
        "**/__pycache__": true,
        "**/*.pyc": true,
        "**/node_modules": true,
        "**/.git": true
    },
    
    // 文件监控排除
    "files.watcherExclude": {
        "**/.venv/**": true,
        "**/__pycache__/**": true
    }
}
```

### 3. tasks.json - 任务自动化

创建 `.vscode/tasks.json`：

```json
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "setup-env",
            "type": "shell",
            "command": "uv",
            "args": ["sync"],
            "group": "build",
            "presentation": {
                "echo": true,
                "reveal": "always",
                "focus": false,
                "panel": "shared"
            },
            "problemMatcher": []
        },
        {
            "label": "run-tests",
            "type": "shell",
            "command": "uv",
            "args": ["run", "pytest"],
            "group": "test",
            "presentation": {
                "echo": true,
                "reveal": "always",
                "focus": false,
                "panel": "shared"
            },
            "problemMatcher": []
        },
        {
            "label": "lint-code",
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
            "problemMatcher": []
        },
        {
            "label": "format-code",
            "type": "shell",
            "command": "uv",
            "args": ["run", "ruff", "format", "."],
            "group": "build",
            "presentation": {
                "echo": true,
                "reveal": "always", 
                "focus": false,
                "panel": "shared"
            },
            "problemMatcher": []
        }
    ]
}
```

## 调试配置

### launch.json - 调试配置

创建 `.vscode/launch.json`：

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Python: Current File",
            "type": "debugpy",
            "request": "launch",
            "program": "${file}",
            "console": "integratedTerminal",
            "cwd": "${workspaceFolder}",
            "env": {},
            "justMyCode": true
        },
        {
            "name": "Python: Module",
            "type": "debugpy",
            "request": "launch",
            "module": "${input:moduleName}",
            "console": "integratedTerminal",
            "cwd": "${workspaceFolder}",
            "justMyCode": true
        },
        {
            "name": "Python: Django",
            "type": "debugpy",
            "request": "launch",
            "program": "${workspaceFolder}/manage.py",
            "args": ["runserver"],
            "django": true,
            "console": "integratedTerminal",
            "justMyCode": true
        },
        {
            "name": "Python: Flask",
            "type": "debugpy",
            "request": "launch",
            "program": "${workspaceFolder}/app.py",
            "env": {
                "FLASK_DEBUG": "1",
                "FLASK_ENV": "development"
            },
            "console": "integratedTerminal",
            "justMyCode": true
        },
        {
            "name": "Python: Pytest",
            "type": "debugpy",
            "request": "launch",
            "module": "pytest",
            "args": ["${workspaceFolder}/tests", "-v"],
            "console": "integratedTerminal",
            "justMyCode": false
        }
    ],
    "inputs": [
        {
            "id": "moduleName",
            "description": "Module name to run",
            "default": "main",
            "type": "promptString"
        }
    ]
}
```

## 高级配置

### 1. 多根工作区

对于管理多个 Python 项目：

```json
// workspace.code-workspace
{
    "folders": [
        {
            "name": "CI Tools",
            "path": "./ci-tools"
        },
        {
            "name": "API Server", 
            "path": "./api-server"
        },
        {
            "name": "Frontend",
            "path": "./frontend"
        }
    ],
    "settings": {
        "python.defaultInterpreterPath": "./ci-tools/.venv/bin/python"
    }
}
```

### 2. 代码片段配置

创建 `.vscode/python.code-snippets`：

```json
{
    "CLI Application Template": {
        "prefix": "cli-app",
        "body": [
            "import click",
            "",
            "",
            "@click.command()",
            "@click.option('--verbose', '-v', is_flag=True, help='Verbose output')",
            "def main(verbose: bool):",
            "    \"\"\"$1\"\"\"",
            "    if verbose:",
            "        click.echo('Starting application...')",
            "    $2",
            "",
            "",
            "if __name__ == '__main__':",
            "    main()"
        ],
        "description": "Create a CLI application template"
    },
    "Test Function": {
        "prefix": "test-func",
        "body": [
            "def test_${1:function_name}():",
            "    \"\"\"Test ${1:function_name}.\"\"\"",
            "    # Arrange",
            "    ${2:expected = 'expected_value'}",
            "    ",
            "    # Act", 
            "    ${3:result = function_under_test()}",
            "    ",
            "    # Assert",
            "    assert ${3:result} == ${2:expected}"
        ],
        "description": "Create a test function template"
    }
}
```

### 3. 快捷键配置

创建 `.vscode/keybindings.json`：

```json
[
    {
        "key": "ctrl+shift+t",
        "command": "workbench.action.tasks.runTask",
        "args": "run-tests"
    },
    {
        "key": "ctrl+shift+l",
        "command": "workbench.action.tasks.runTask", 
        "args": "lint-code"
    },
    {
        "key": "ctrl+shift+f",
        "command": "workbench.action.tasks.runTask",
        "args": "format-code"
    }
]
```

## 环境验证

### 验证配置是否正确

创建一个测试文件 `test_setup.py`：

```python
"""验证开发环境配置是否正确。"""

import sys
from pathlib import Path


def test_python_version():
    """测试 Python 版本是否符合要求。"""
    assert sys.version_info >= (3, 8), f"Python 版本太低: {sys.version}"
    print(f"✅ Python 版本: {sys.version}")


def test_virtual_env():
    """测试是否在虚拟环境中。"""
    venv_path = Path(sys.executable).parent.parent.name
    assert venv_path in ['.venv', 'venv'], "未激活虚拟环境"
    print(f"✅ 虚拟环境: {sys.executable}")


def test_imports():
    """测试重要包是否可以导入。"""
    try:
        import ruff  # noqa: F401
        print("✅ Ruff 可用")
    except ImportError:
        print("❌ Ruff 未安装")

    try:
        import pytest  # noqa: F401
        print("✅ Pytest 可用")
    except ImportError:
        print("❌ Pytest 未安装")


if __name__ == "__main__":
    test_python_version()
    test_virtual_env()
    test_imports()
    print("\n🎉 环境配置验证完成!")
```

运行验证：
```bash
uv run python test_setup.py
```

## 工作流程图

```mermaid
flowchart TD
    A[开始新项目] --> B[uv init project-name]
    B --> C[cd project-name]
    C --> D[uv add dependencies]
    D --> E[uv add dev-dependencies --dev]
    E --> F[在 VS Code 中打开]
    F --> G[选择正确的 Python 解释器]
    G --> H[配置 .vscode/ 目录]
    H --> I[开始编码]
    
    I --> J{代码完成?}
    J -->|否| K[编写代码]
    K --> L[Ruff 自动格式化]
    L --> M[运行测试]
    M --> N[修复问题]
    N --> I
    
    J -->|是| O[最终测试]
    O --> P[提交代码]
    P --> Q[CI/CD 构建]
```

## 常见问题解决

### 1. VS Code 找不到 Python 解释器

```bash
# 解决方案：手动指定解释器路径
# 按 Ctrl+Shift+P，输入 "Python: Select Interpreter"
# 选择 .venv/bin/python (Linux/Mac) 或 .venv\Scripts\python.exe (Windows)
```

### 2. Ruff 格式化不生效

检查 `.vscode/settings.json` 中的配置：
```json
{
    "[python]": {
        "editor.defaultFormatter": "charliermarsh.ruff",
        "editor.formatOnSave": true
    }
}
```

### 3. 调试器无法启动

确保安装了 Python Debugger 扩展：
```bash
code --install-extension ms-python.debugpy
```

## 下一步

环境配置完成！现在让我们深入了解现代包管理工具：

👉 [下一章：现代包管理工具 uv](./03-uv-package-manager.md)