# 01 - 变量与参数展开

> 掌握 Bash 变量的定义、使用和参数展开技巧

## 📚 目录

- [变量定义](#变量定义)
- [参数展开基础](#参数展开基础)
- [默认值处理](#默认值处理)
- [变量间接引用](#变量间接引用)
- [实战案例](#实战案例)

## 变量定义

### 基本语法

```bash
# ✅ 正确写法
name="John"
age=25
path="/usr/local/bin"

# ❌ 错误写法（等号两边不能有空格）
name = "John"    # 错误！
age= 25          # 错误！
```

### 变量命名规范

```bash
# 推荐使用下划线分隔
user_name="Alice"
file_path="/tmp/data.txt"
max_count=100

# 避免使用连字符（会被识别为减号）
user-name="Bob"  # ❌ 错误！

# 常量使用大写
readonly MAX_RETRY=3
readonly API_URL="https://api.example.com"
```

### 变量作用域

```bash
# 全局变量
global_var="I am global"

function test_scope() {
  # 局部变量（仅在函数内有效）
  local local_var="I am local"
  echo "$local_var"    # 可以访问
  echo "$global_var"   # 可以访问
}

test_scope
echo "$local_var"      # 空（函数外无法访问）
```

## 参数展开基础

### 获取变量值

```bash
name="World"

# 基本用法
echo $name           # World
echo "$name"         # World（推荐加双引号）

# 花括号用法（避免歧义）
echo "${name}!"      # World!
echo "$name!"        # World!（这里也可以，但不推荐）

# 需要花括号的情况
prefix="file"
echo "${prefix}_001.txt"   # file_001.txt
echo "$prefix_001.txt"     # 空（会被识别为变量 prefix_001）
```

### 参数展开语法总览

```mermaid
graph TD
    A[参数展开] --> B[基础展开]
    A --> C[长度获取]
    A --> D[默认值处理]
    A --> E[子串操作]
    A --> F[模式匹配]
    
    B --> B1["${var}"]
    C --> C1["${#var}"]
    D --> D1["${var:-default}"]
    D --> D2["${var:=default}"]
    E --> E1["${var:offset:length}"]
    F --> F1["${var#pattern}"]
    F --> F2["${var%pattern}"]
```

## 默认值处理

### 语法对比

| 语法 | 含义 | var未定义 | var为空 | var有值 |
|------|------|-----------|---------|---------|
| `${var:-default}` | 使用默认值 | default | default | 原值 |
| `${var-default}` | 使用默认值 | default | 空 | 原值 |
| `${var:=default}` | 赋值并使用 | default并赋值 | default并赋值 | 原值 |
| `${var=default}` | 赋值并使用 | default并赋值 | 空 | 原值 |
| `${var:?error}` | 检查是否存在 | 报错退出 | 报错退出 | 原值 |
| `${var?error}` | 检查是否存在 | 报错退出 | 空 | 原值 |
| `${var:+alternate}` | 替代值 | 空 | 空 | alternate |
| `${var+alternate}` | 替代值 | 空 | alternate | alternate |

### 实例演示

```bash
# 1. 使用默认值（:-）
username=${USER:-"unknown"}
echo "$username"  # 如果 USER 未定义，输出 unknown

# 2. 赋值默认值（:=）
config_file=${CONFIG_FILE:="/etc/app.conf"}
echo "$config_file"        # /etc/app.conf
echo "$CONFIG_FILE"        # /etc/app.conf（变量已被赋值）

# 3. 检查必需变量（:?）
api_key=${API_KEY:?"Error: API_KEY is required"}
# 如果 API_KEY 未定义或为空，脚本会退出并显示错误

# 4. 条件替代（:+）
debug_mode=${DEBUG:+"--verbose"}
# 如果 DEBUG 有值，debug_mode 为 "--verbose"
# 如果 DEBUG 未定义或为空，debug_mode 为空
```

### 实战场景

```bash
#!/bin/bash

# 配置文件读取
load_config() {
  # 优先级：环境变量 > 配置文件 > 默认值
  local db_host=${DB_HOST:-$(grep "^host=" config.ini | cut -d= -f2)}
  db_host=${db_host:-"localhost"}
  
  local db_port=${DB_PORT:-$(grep "^port=" config.ini | cut -d= -f2)}
  db_port=${db_port:-5432}
  
  echo "Database: $db_host:$db_port"
}

# 参数验证
validate_input() {
  local input=$1
  local validated=${input:?"Error: Input cannot be empty"}
  echo "Validated: $validated"
}

# 测试
load_config
validate_input "test_data"
```

## 变量间接引用

### 基本用法

```bash
# 间接引用（通过变量名获取变量值）
fruit="apple"
apple="red"

# 方法1: 使用 ${!var}
color_var="apple"
echo "${!color_var}"  # red

# 方法2: 使用 eval（不推荐，有安全风险）
eval "color=\$$color_var"
echo "$color"  # red
```

### 实战案例：配置映射

```bash
#!/bin/bash

# 定义环境配置
dev_url="https://dev.api.com"
staging_url="https://staging.api.com"
prod_url="https://api.com"

# 根据环境获取 URL
get_api_url() {
  local env=$1
  local var_name="${env}_url"
  
  # 间接引用
  echo "${!var_name}"
}

# 使用
env="prod"
url=$(get_api_url "$env")
echo "API URL: $url"  # https://api.com
```

## 变量长度

```bash
string="Hello, World!"

# 获取字符串长度
length=${#string}
echo "$length"  # 13

# 获取数组长度
fruits=("apple" "banana" "cherry")
count=${#fruits[@]}
echo "$count"  # 3
```

## 实战案例

### 案例1: 日志函数

```bash
#!/bin/bash

# 日志级别常量
readonly LOG_LEVEL_DEBUG=0
readonly LOG_LEVEL_INFO=1
readonly LOG_LEVEL_WARN=2
readonly LOG_LEVEL_ERROR=3

# 当前日志级别（从环境变量读取，默认为 INFO）
CURRENT_LOG_LEVEL=${LOG_LEVEL:-$LOG_LEVEL_INFO}

log() {
  local level=$1
  shift
  local message="$*"
  local timestamp=$(date "+%Y-%m-%d %H:%M:%S")
  
  # 只输出大于等于当前级别的日志
  if [[ $level -ge $CURRENT_LOG_LEVEL ]]; then
    local level_name
    case $level in
      $LOG_LEVEL_DEBUG) level_name="DEBUG" ;;
      $LOG_LEVEL_INFO)  level_name="INFO" ;;
      $LOG_LEVEL_WARN)  level_name="WARN" ;;
      $LOG_LEVEL_ERROR) level_name="ERROR" ;;
    esac
    
    echo "[$timestamp] [$level_name] $message"
  fi
}

# 便捷函数
debug() { log $LOG_LEVEL_DEBUG "$@"; }
info()  { log $LOG_LEVEL_INFO "$@"; }
warn()  { log $LOG_LEVEL_WARN "$@"; }
error() { log $LOG_LEVEL_ERROR "$@"; }

# 测试
debug "This is a debug message"
info "Application started"
warn "Low memory warning"
error "Failed to connect to database"
```

### 案例2: 环境配置管理

```bash
#!/bin/bash

# 加载环境配置
load_env() {
  local env=${1:-"development"}
  local env_file=".env.${env}"
  
  # 检查配置文件
  if [[ ! -f "$env_file" ]]; then
    echo "Error: Environment file '$env_file' not found" >&2
    return 1
  fi
  
  # 读取配置
  while IFS='=' read -r key value; do
    # 跳过注释和空行
    [[ "$key" =~ ^#.*$ ]] && continue
    [[ -z "$key" ]] && continue
    
    # 去除首尾空格
    key="${key// /}"
    value="${value// /}"
    
    # 导出环境变量
    export "$key=$value"
    echo "Loaded: $key=$value"
  done < "$env_file"
}

# 使用
load_env "production"
echo "Database: ${DB_HOST:-localhost}:${DB_PORT:-5432}"
```

### 案例3: 参数解析

```bash
#!/bin/bash

# 脚本参数解析
parse_args() {
  # 默认值
  local verbose=${VERBOSE:-false}
  local output_file=${OUTPUT_FILE:-"output.txt"}
  local max_retries=${MAX_RETRIES:-3}
  
  # 解析参数
  while [[ $# -gt 0 ]]; do
    case $1 in
      -v|--verbose)
        verbose=true
        shift
        ;;
      -o|--output)
        output_file="$2"
        shift 2
        ;;
      -r|--retries)
        max_retries="$2"
        shift 2
        ;;
      *)
        echo "Unknown option: $1"
        return 1
        ;;
    esac
  done
  
  # 输出配置
  echo "Configuration:"
  echo "  Verbose: $verbose"
  echo "  Output: $output_file"
  echo "  Max Retries: $max_retries"
}

# 测试
parse_args --verbose --output result.txt --retries 5
```

## 💡 最佳实践

1. **始终使用双引号**: `"$var"` 而不是 `$var`
2. **使用花括号**: `${var}` 避免歧义
3. **检查变量是否存在**: 使用 `${var:?error message}`
4. **常量使用 readonly**: `readonly MAX_SIZE=1000`
5. **局部变量使用 local**: 在函数中使用 `local var="value"`

## 🎯 练习题

1. 编写函数，获取环境变量，如果不存在则使用默认值
2. 实现一个配置加载器，支持多级默认值
3. 创建日志函数，支持不同级别的日志输出

## 📚 下一步

- 继续学习 [02_字符串基础](./02_strings_basic.md)
- 查看 [快速上手指南](../guides/quick_start.md)
