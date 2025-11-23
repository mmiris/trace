# Bash 调试技巧

## 📚 调试工具

### 1. 内建调试选项

```bash
#!/bin/bash

# -x: 显示命令执行
set -x
echo "Debug mode"
set +x

# -e: 遇到错误立即退出
set -e

# -u: 使用未定义变量时报错
set -u

# -o pipefail: 管道中任一命令失败则失败
set -o pipefail

# 组合使用（推荐）
set -euo pipefail
```

### 2. 自定义调试信息

```bash
#!/bin/bash

# DEBUG 标志
DEBUG=true

debug() {
    [[ "$DEBUG" == "true" ]] && echo "[DEBUG] $*" >&2
}

debug "变量值: $var"
debug "开始处理..."
```

### 3. 日志函数

```bash
#!/bin/bash

log() {
    local level=$1
    shift
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $*" >&2
}

log INFO "应用启动"
log ERROR "连接失败"
log DEBUG "变量值: $var"
```

## 🔍 调试技巧

### 技巧1：打印变量

```bash
# 方法1：echo
echo "变量值: $var"

# 方法2：printf（更安全）
printf "变量值: %s\n" "$var"

# 方法3：declare -p（显示类型）
declare -p var

# 方法4：set 查看所有变量
set | grep MY_VAR
```

### 技巧2：检查点

```bash
#!/bin/bash

checkpoint() {
    echo ">>> 检查点 $1 <<<" >&2
    read -p "按回车继续..."
}

echo "开始处理"
checkpoint "步骤1完成"
echo "继续处理"
checkpoint "步骤2完成"
```

### 技巧3：追踪函数调用

```bash
#!/bin/bash

# 在每个函数开始处添加
trace() {
    echo ">>> 进入函数: ${FUNCNAME[1]}" >&2
}

my_function() {
    trace
    # 函数逻辑
}
```

### 技巧4：错误处理

```bash
#!/bin/bash

# 错误捕获
trap 'echo "错误发生在第 $LINENO 行"' ERR

# 退出时清理
trap 'echo "脚本退出，清理资源..."' EXIT

# 信号处理
trap 'echo "收到 SIGINT，退出..."; exit 1' INT
```

## 🛠️ 常用调试模式

### 模式1：详细模式

```bash
#!/bin/bash

# 开启详细输出
set -x

# 或使用 PS4 自定义输出格式
PS4='+ ${BASH_SOURCE}:${LINENO}:${FUNCNAME[0]:+${FUNCNAME[0]}(): }'
set -x

# 你的代码
```

### 模式2：DRY RUN

```bash
#!/bin/bash

DRY_RUN=false

run_command() {
    if [[ "$DRY_RUN" == "true" ]]; then
        echo "[DRY RUN] $*"
    else
        "$@"
    fi
}

# 使用
run_command rm -rf /tmp/test
run_command mkdir -p /tmp/new
```

### 模式3：断言

```bash
#!/bin/bash

assert() {
    local condition=$1
    local message=${2:-"Assertion failed"}
    
    if ! eval "$condition"; then
        echo "错误: $message" >&2
        echo "  条件: $condition" >&2
        echo "  位置: ${BASH_SOURCE[1]}:${BASH_LINENO[0]}" >&2
        exit 1
    fi
}

# 使用
file="test.txt"
assert "[[ -f $file ]]" "文件不存在: $file"
assert "(( ${#array[@]} > 0 ))" "数组为空"
```

## 🎯 调试脚本模板

```bash
#!/bin/bash

# ========================================
# 脚本调试模板
# ========================================

# 严格模式
set -euo pipefail

# 调试开关
DEBUG=${DEBUG:-false}
VERBOSE=${VERBOSE:-false}

# 日志函数
log_debug() { [[ "$DEBUG" == "true" ]] && echo "[DEBUG] $*" >&2; }
log_info() { [[ "$VERBOSE" == "true" ]] && echo "[INFO] $*" >&2; }
log_error() { echo "[ERROR] $*" >&2; }

# 错误处理
error_exit() {
    log_error "$1"
    exit "${2:-1}"
}

# 使用示例
main() {
    log_info "脚本开始执行"
    
    # 检查参数
    [[ $# -eq 0 ]] && error_exit "缺少参数"
    
    log_debug "参数: $*"
    
    # 你的逻辑
    
    log_info "脚本执行完成"
}

main "$@"
```

## 🐛 常见问题排查

### 问题1：变量未定义

```bash
# 调试方法
set -u  # 使用未定义变量时报错

# 检查变量
declare -p MY_VAR 2>/dev/null || echo "变量未定义"

# 使用默认值
value=${MY_VAR:-default}
```

### 问题2：命令执行失败

```bash
# 调试方法
set -e  # 命令失败时退出

# 检查返回值
if ! command; then
    echo "命令失败，返回值: $?"
fi

# 忽略特定命令的错误
command || true
```

### 问题3：管道问题

```bash
# 调试方法
set -o pipefail

# 检查管道中的每个命令
command1 | tee /tmp/debug1.txt | command2 | tee /tmp/debug2.txt
```

## 🔧 ShellCheck

```bash
# 安装
brew install shellcheck

# 检查脚本
shellcheck script.sh

# 忽略特定警告
# shellcheck disable=SC2034
unused_var="value"

# 批量检查
find . -name "*.sh" -exec shellcheck {} \;
```

## 📝 调试检查清单

- [ ] 开启 `set -euo pipefail`
- [ ] 使用 ShellCheck 检查
- [ ] 添加必要的日志输出
- [ ] 测试错误处理路径
- [ ] 验证所有外部命令存在
- [ ] 检查文件和目录权限
- [ ] 测试边界条件

---

[← 返回目录](../README.md)
