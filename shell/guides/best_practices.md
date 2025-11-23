# Bash 最佳实践

## 📚 编码规范

### 1. 文件头部

```bash
#!/usr/bin/env bash
#
# 脚本名称: backup.sh
# 描述: 自动备份重要文件
# 作者: Your Name
# 创建日期: 2023-12-01
# 最后修改: 2023-12-15
# 版本: 1.0.0
#
# 用法: ./backup.sh [选项] <源目录> <目标目录>
#   -v, --verbose    详细输出
#   -h, --help       显示帮助信息
#
# 示例:
#   ./backup.sh /home/user /backup
#   ./backup.sh -v /data /mnt/backup
#

# 严格模式
set -euo pipefail

# 脚本目录
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"
```

### 2. 变量命名

```bash
#!/bin/bash

# 常量：大写 + 下划线
readonly MAX_RETRIES=3
readonly DEFAULT_TIMEOUT=30

# 全局变量：大写 + 下划线
GLOBAL_COUNTER=0
USER_INPUT=""

# 局部变量：小写 + 下划线
local_var="value"
file_path="/tmp/file.txt"

# 环境变量：大写
export PATH="/usr/local/bin:$PATH"
export MY_APP_DEBUG=true

# 只读变量
readonly CONFIG_FILE="config.ini"
```

### 3. 函数规范

```bash
#!/bin/bash

# 函数命名：小写 + 下划线
# 添加描述注释
# 使用 local 声明局部变量

#######################################
# 计算两个数的和
# 参数:
#   $1 - 第一个数
#   $2 - 第二个数
# 返回:
#   0 - 成功
#   1 - 参数错误
# 输出:
#   两数之和
#######################################
add_numbers() {
    local num1=$1
    local num2=$2
    
    # 参数验证
    if [[ ! "$num1" =~ ^[0-9]+$ ]] || [[ ! "$num2" =~ ^[0-9]+$ ]]; then
        echo "错误: 参数必须是数字" >&2
        return 1
    fi
    
    echo $((num1 + num2))
}
```

### 4. 错误处理

```bash
#!/bin/bash

# 使用 || 处理错误
command || {
    echo "错误: 命令执行失败" >&2
    exit 1
}

# 检查返回值
if ! command; then
    handle_error
fi

# 错误处理函数
error_exit() {
    echo "错误: $1" >&2
    exit "${2:-1}"
}

# trap 捕获错误
trap 'echo "错误发生在第 $LINENO 行" >&2' ERR

# 清理资源
cleanup() {
    rm -f /tmp/tempfile.$$
}
trap cleanup EXIT
```

## ✅ 安全实践

### 1. 引用变量

```bash
#!/bin/bash

# ✅ 好：使用双引号
echo "值: $var"
[[ "$str" == "test" ]]
for file in "$@"; do
    echo "$file"
done

# ❌ 差：不使用引号（可能导致单词分割）
echo 值: $var
[[ $str == "test" ]]
```

### 2. 路径处理

```bash
#!/bin/bash

# ✅ 好：使用绝对路径
cd "$(dirname "${BASH_SOURCE[0]}")" || exit

# ✅ 好：检查文件存在
if [[ -f "$file" ]]; then
    cat "$file"
fi

# ✅ 好：使用 mktemp
temp_file=$(mktemp)
trap 'rm -f "$temp_file"' EXIT

# ❌ 差：假设当前目录
cd subdir  # 可能失败
```

### 3. 输入验证

```bash
#!/bin/bash

# 验证参数数量
if [[ $# -ne 2 ]]; then
    echo "用法: $0 <file> <dest>" >&2
    exit 1
fi

# 验证文件存在
file=$1
if [[ ! -f "$file" ]]; then
    echo "错误: 文件不存在: $file" >&2
    exit 1
fi

# 验证格式
email=$2
if [[ ! "$email" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
    echo "错误: 无效的邮箱地址" >&2
    exit 1
fi
```

### 4. 权限检查

```bash
#!/bin/bash

# 检查脚本是否以 root 运行
if [[ $EUID -ne 0 ]]; then
    echo "错误: 此脚本需要 root 权限" >&2
    exit 1
fi

# 检查文件权限
if [[ ! -r "$file" ]]; then
    echo "错误: 无法读取文件: $file" >&2
    exit 1
fi

if [[ ! -w "$dir" ]]; then
    echo "错误: 目录不可写: $dir" >&2
    exit 1
fi
```

## 🎯 性能优化

### 1. 避免外部命令

```bash
#!/bin/bash

# ✅ 好：使用内建功能
length=${#string}
upper=${string^^}
result=${string//old/new}

# ❌ 差：使用外部命令
length=$(echo -n "$string" | wc -c)
upper=$(echo "$string" | tr '[:lower:]' '[:upper:]')
result=$(echo "$string" | sed 's/old/new/g')
```

### 2. 使用数组

```bash
#!/bin/bash

# ✅ 好：使用数组
files=(*.txt)
for file in "${files[@]}"; do
    process "$file"
done

# ❌ 差：循环调用 ls
for file in $(ls *.txt); do
    process "$file"
done
```

### 3. 减少子进程

```bash
#!/bin/bash

# ✅ 好：读取文件
content=$(<file.txt)

# ❌ 差：使用 cat
content=$(cat file.txt)

# ✅ 好：while 读取
while IFS= read -r line; do
    process "$line"
done < file.txt

# ❌ 差：管道中的 while
cat file.txt | while IFS= read -r line; do
    process "$line"
done
```

## 📝 代码组织

### 1. 脚本结构

```bash
#!/usr/bin/env bash
#
# 脚本描述
#

# ========================================
# 全局配置
# ========================================
set -euo pipefail

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly VERSION="1.0.0"

# ========================================
# 常量定义
# ========================================
readonly MAX_RETRIES=3
readonly TIMEOUT=30

# ========================================
# 全局变量
# ========================================
VERBOSE=false
DEBUG=false

# ========================================
# 辅助函数
# ========================================
log_info() {
    echo "[INFO] $*" >&2
}

log_error() {
    echo "[ERROR] $*" >&2
}

# ========================================
# 核心函数
# ========================================
process_file() {
    local file=$1
    # 处理逻辑
}

# ========================================
# 主函数
# ========================================
main() {
    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -v|--verbose)
                VERBOSE=true
                shift
                ;;
            -h|--help)
                show_usage
                exit 0
                ;;
            *)
                break
                ;;
        esac
    done
    
    # 主逻辑
}

# ========================================
# 脚本入口
# ========================================
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
```

### 2. 配置管理

```bash
#!/bin/bash

# 配置文件位置
readonly CONFIG_FILE="${HOME}/.myapp/config"
readonly DEFAULT_CONFIG="/etc/myapp/config"

# 加载配置
load_config() {
    local config_file=$1
    
    if [[ -f "$config_file" ]]; then
        # shellcheck source=/dev/null
        source "$config_file"
    fi
}

# 使用配置
load_config "$CONFIG_FILE"
load_config "$DEFAULT_CONFIG"
```

## 🔍 测试

### 1. 单元测试

```bash
#!/bin/bash

# 测试框架
test_count=0
test_passed=0
test_failed=0

assert_equals() {
    local expected=$1
    local actual=$2
    local message=${3:-""}
    
    ((test_count++))
    
    if [[ "$expected" == "$actual" ]]; then
        ((test_passed++))
        echo "✓ $message"
    else
        ((test_failed++))
        echo "✗ $message"
        echo "  预期: $expected"
        echo "  实际: $actual"
    fi
}

# 测试用例
test_add() {
    local result=$(add_numbers 2 3)
    assert_equals "5" "$result" "2 + 3 应该等于 5"
}

# 运行测试
test_add
echo "测试: $test_count, 通过: $test_passed, 失败: $test_failed"
```

## 📋 检查清单

### 提交前检查

- [ ] 使用 `shellcheck` 检查
- [ ] 测试所有功能
- [ ] 测试错误处理
- [ ] 检查文档注释
- [ ] 验证权限设置
- [ ] 测试不同输入情况

### 代码审查

- [ ] 变量都加引号
- [ ] 使用 `local` 声明局部变量
- [ ] 错误有适当处理
- [ ] 函数有描述注释
- [ ] 避免使用外部命令
- [ ] 路径都是绝对路径

## 🔗 参考资源

- [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
- [ShellCheck](https://www.shellcheck.net/)
- [Bash Hackers Wiki](https://wiki.bash-hackers.org/)

---

[← 返回目录](../README.md)
