# 09 - 函数编程 (Functions)

## 📚 学习目标

- 掌握 Bash 函数的定义和调用
- 理解函数参数和返回值
- 学会使用局部变量和全局变量
- 掌握函数递归
- 编写可复用的函数库

## 🎯 核心概念

函数是封装代码的基本单元，提高代码复用性和可维护性。

### 函数语法

```bash
# 方法1: function 关键字
function my_function {
    echo "Hello"
}

# 方法2: 括号语法（推荐）
my_function() {
    echo "Hello"
}

# 调用函数
my_function
```

## 📖 详细教程

### 1️⃣ 函数基础

#### 1.1 定义和调用

```bash
#!/bin/bash

# 简单函数
greet() {
    echo "Hello, World!"
}

# 调用函数
greet

# 带参数的函数
greet_user() {
    echo "Hello, $1!"
}

greet_user "Alice"  # Hello, Alice!
greet_user "Bob"    # Hello, Bob!
```

#### 1.2 参数处理

```bash
#!/bin/bash

# $1, $2, ... 访问位置参数
# $@ 所有参数（作为独立字符串）
# $* 所有参数（作为单个字符串）
# $# 参数数量

show_params() {
    echo "参数数量: $#"
    echo "第一个参数: $1"
    echo "第二个参数: $2"
    echo "所有参数: $@"
    
    # 遍历所有参数
    local i=1
    for arg in "$@"; do
        echo "参数 $i: $arg"
        ((i++))
    done
}

show_params apple banana cherry
```

#### 1.3 返回值

```bash
#!/bin/bash

# 使用 return 返回状态码 (0-255)
is_even() {
    local num=$1
    if (( num % 2 == 0 )); then
        return 0  # 成功
    else
        return 1  # 失败
    fi
}

is_even 4 && echo "4 是偶数"
is_even 5 || echo "5 是奇数"

# 使用 echo 返回字符串
add() {
    local sum=$(( $1 + $2 ))
    echo "$sum"
}

result=$(add 3 5)
echo "3 + 5 = $result"
```

### 2️⃣ 变量作用域

#### 2.1 局部变量和全局变量

```bash
#!/bin/bash

# 全局变量
global_var="我是全局变量"

my_function() {
    # 局部变量（使用 local）
    local local_var="我是局部变量"
    
    echo "函数内: $global_var"
    echo "函数内: $local_var"
    
    # 修改全局变量
    global_var="已被修改"
}

my_function
echo "函数外: $global_var"
# echo "函数外: $local_var"  # 错误：未定义
```

#### 2.2 数组作为参数

```bash
#!/bin/bash

# 传递数组
print_array() {
    local arr=("$@")
    echo "数组长度: ${#arr[@]}"
    for item in "${arr[@]}"; do
        echo "  - $item"
    done
}

fruits=(apple banana cherry)
print_array "${fruits[@]}"

# 返回数组（通过全局变量）
create_array() {
    result_array=(one two three)
}

create_array
echo "${result_array[@]}"
```

### 3️⃣ 高级技巧

#### 3.1 递归函数

```bash
#!/bin/bash

# 计算阶乘
factorial() {
    local n=$1
    if (( n <= 1 )); then
        echo 1
    else
        local prev=$(factorial $((n - 1)))
        echo $(( n * prev ))
    done
}

result=$(factorial 5)
echo "5! = $result"  # 120

# 斐波那契数列
fibonacci() {
    local n=$1
    if (( n <= 1 )); then
        echo $n
    else
        local a=$(fibonacci $((n - 1)))
        local b=$(fibonacci $((n - 2)))
        echo $(( a + b ))
    fi
}

echo "Fib(10) = $(fibonacci 10)"
```

#### 3.2 函数重载（模拟）

```bash
#!/bin/bash

# Bash 不支持真正的重载，但可以通过参数检查模拟

process() {
    case $# in
        1)
            echo "处理单个参数: $1"
            ;;
        2)
            echo "处理两个参数: $1 和 $2"
            ;;
        *)
            echo "处理多个参数: $@"
            ;;
    esac
}

process "one"
process "one" "two"
process "one" "two" "three"
```

#### 3.3 函数作为参数

```bash
#!/bin/bash

# 定义回调函数
callback_success() {
    echo "✓ 操作成功"
}

callback_failure() {
    echo "✗ 操作失败"
}

# 接受函数名作为参数
execute_with_callback() {
    local operation=$1
    local callback=$2
    
    if $operation; then
        $callback
    fi
}

# 使用
execute_with_callback "true" callback_success
execute_with_callback "false" callback_failure
```

## 🎨 实战案例

### 案例1: 输入验证库

```bash
#!/bin/bash

# 验证邮箱
validate_email() {
    local email=$1
    if [[ "$email" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
        return 0
    fi
    return 1
}

# 验证手机号
validate_phone() {
    local phone=$1
    [[ "$phone" =~ ^1[3-9][0-9]{9}$ ]]
}

# 验证 URL
validate_url() {
    local url=$1
    [[ "$url" =~ ^https?://[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}(/.*)?$ ]]
}

# 测试
validate_email "user@example.com" && echo "✓ 邮箱有效"
validate_phone "13812345678" && echo "✓ 手机号有效"
validate_url "https://github.com" && echo "✓ URL 有效"
```

### 案例2: 日志记录器

```bash
#!/bin/bash

# 日志级别
LOG_LEVEL_DEBUG=0
LOG_LEVEL_INFO=1
LOG_LEVEL_WARN=2
LOG_LEVEL_ERROR=3

# 当前日志级别
CURRENT_LOG_LEVEL=$LOG_LEVEL_INFO

# 日志函数
log() {
    local level=$1
    shift
    local message="$@"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    if (( level >= CURRENT_LOG_LEVEL )); then
        case $level in
            $LOG_LEVEL_DEBUG)
                echo "[$timestamp] [DEBUG] $message"
                ;;
            $LOG_LEVEL_INFO)
                echo "[$timestamp] [INFO] $message"
                ;;
            $LOG_LEVEL_WARN)
                echo "[$timestamp] [WARN] $message" >&2
                ;;
            $LOG_LEVEL_ERROR)
                echo "[$timestamp] [ERROR] $message" >&2
                ;;
        esac
    fi
}

# 便捷函数
debug() { log $LOG_LEVEL_DEBUG "$@"; }
info() { log $LOG_LEVEL_INFO "$@"; }
warn() { log $LOG_LEVEL_WARN "$@"; }
error() { log $LOG_LEVEL_ERROR "$@"; }

# 使用
info "应用启动"
warn "配置文件未找到，使用默认配置"
error "数据库连接失败"
debug "调试信息"  # 不会显示（因为当前级别是 INFO）
```

### 案例3: 文件操作工具

```bash
#!/bin/bash

# 确保目录存在
ensure_dir() {
    local dir=$1
    if [[ ! -d "$dir" ]]; then
        mkdir -p "$dir" || {
            echo "错误：无法创建目录 $dir"
            return 1
        }
    fi
}

# 安全删除文件
safe_remove() {
    local file=$1
    if [[ -e "$file" ]]; then
        rm -rf "$file" && echo "已删除: $file" || {
            echo "错误：无法删除 $file"
            return 1
        }
    fi
}

# 备份文件
backup_file() {
    local file=$1
    local timestamp=$(date +%Y%m%d_%H%M%S)
    local backup="${file}.${timestamp}.bak"
    
    if [[ -f "$file" ]]; then
        cp "$file" "$backup" && echo "已备份: $backup" || {
            echo "错误：备份失败"
            return 1
        }
    fi
}

# 获取文件大小（人类可读）
human_readable_size() {
    local size=$1
    local units=("B" "KB" "MB" "GB" "TB")
    local unit=0
    
    while (( size > 1024 && unit < 4 )); do
        size=$(( size / 1024 ))
        ((unit++))
    done
    
    echo "${size}${units[unit]}"
}

# 使用
ensure_dir "output"
backup_file "important.txt"
```

### 案例4: 数据处理工具

```bash
#!/bin/bash

# 数组去重
array_unique() {
    declare -A seen
    local result=()
    
    for item in "$@"; do
        if [[ ! -v seen[$item] ]]; then
            seen[$item]=1
            result+=("$item")
        fi
    done
    
    echo "${result[@]}"
}

# 数组交集
array_intersect() {
    local -n arr1=$1
    local -n arr2=$2
    local result=()
    
    for item in "${arr1[@]}"; do
        for other in "${arr2[@]}"; do
            if [[ "$item" == "$other" ]]; then
                result+=("$item")
                break
            fi
        done
    done
    
    echo "${result[@]}"
}

# 数组差集
array_diff() {
    local -n arr1=$1
    local -n arr2=$2
    local result=()
    
    for item in "${arr1[@]}"; do
        local found=false
        for other in "${arr2[@]}"; do
            if [[ "$item" == "$other" ]]; then
                found=true
                break
            fi
        done
        $found || result+=("$item")
    done
    
    echo "${result[@]}"
}

# 测试
a=(1 2 3 4 5)
b=(3 4 5 6 7)

echo "唯一: $(array_unique 1 2 2 3 3 3)"
echo "交集: $(array_intersect a b)"
echo "差集: $(array_diff a b)"
```

### 案例5: 配置管理器

```bash
#!/bin/bash

# 配置存储
declare -A CONFIG

# 加载配置文件
config_load() {
    local file=$1
    
    [[ ! -f "$file" ]] && return 1
    
    while IFS='=' read -r key value; do
        [[ -z "$key" || "$key" =~ ^# ]] && continue
        
        value="${value#\"}"
        value="${value%\"}"
        CONFIG["$key"]="$value"
    done < "$file"
}

# 获取配置值
config_get() {
    local key=$1
    local default=$2
    
    if [[ -v CONFIG[$key] ]]; then
        echo "${CONFIG[$key]}"
    else
        echo "$default"
    fi
}

# 设置配置值
config_set() {
    local key=$1
    local value=$2
    CONFIG["$key"]="$value"
}

# 保存配置文件
config_save() {
    local file=$1
    
    for key in "${!CONFIG[@]}"; do
        echo "$key=${CONFIG[$key]}"
    done > "$file"
}

# 使用示例
config_load "app.conf"
host=$(config_get "DB_HOST" "localhost")
port=$(config_get "DB_PORT" "3306")
echo "数据库: $host:$port"
```

### 案例6: 测试框架

```bash
#!/bin/bash

# 测试统计
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# 断言函数
assert_equals() {
    local expected=$1
    local actual=$2
    local message=${3:-""}
    
    ((TESTS_RUN++))
    
    if [[ "$expected" == "$actual" ]]; then
        ((TESTS_PASSED++))
        echo "✓ PASS: $message"
        return 0
    else
        ((TESTS_FAILED++))
        echo "✗ FAIL: $message"
        echo "  预期: $expected"
        echo "  实际: $actual"
        return 1
    fi
}

assert_true() {
    local condition=$1
    local message=${2:-""}
    
    ((TESTS_RUN++))
    
    if $condition; then
        ((TESTS_PASSED++))
        echo "✓ PASS: $message"
        return 0
    else
        ((TESTS_FAILED++))
        echo "✗ FAIL: $message"
        return 1
    fi
}

# 测试报告
test_report() {
    echo "===================="
    echo "测试报告"
    echo "===================="
    echo "总计: $TESTS_RUN"
    echo "通过: $TESTS_PASSED"
    echo "失败: $TESTS_FAILED"
    
    if (( TESTS_FAILED == 0 )); then
        echo "✓ 所有测试通过"
        return 0
    else
        echo "✗ 有测试失败"
        return 1
    fi
}

# 使用示例
add() { echo $(( $1 + $2 )); }

assert_equals "5" "$(add 2 3)" "2 + 3 应该等于 5"
assert_equals "10" "$(add 4 6)" "4 + 6 应该等于 10"
assert_true "[[ -f README.md ]]" "README.md 应该存在"

test_report
```

## 📊 函数最佳实践

### ✅ 好的实践

```bash
# 1. 使用有意义的函数名
calculate_total() { }

# 2. 使用局部变量
my_function() {
    local var="value"
}

# 3. 参数验证
process_file() {
    local file=$1
    [[ -z "$file" ]] && { echo "错误：缺少文件参数"; return 1; }
    [[ ! -f "$file" ]] && { echo "错误：文件不存在"; return 1; }
}

# 4. 返回值清晰
is_valid() {
    # ... 逻辑 ...
    return 0  # 成功
}

# 5. 添加注释
# 计算两个数的和
# 参数: $1 - 第一个数, $2 - 第二个数
# 返回: 和
add() {
    echo $(( $1 + $2 ))
}
```

### ❌ 避免的做法

```bash
# 1. 避免全局变量污染
f() {
    x=10  # 应该使用 local x=10
}

# 2. 避免过长的函数
# 超过 50 行应考虑拆分

# 3. 避免无返回值检查
some_function
# 应该: some_function || handle_error

# 4. 避免隐式依赖
f1() { x=10; }
f2() { echo $x; }  # 依赖 f1 设置的 x
```

## 🎓 练习题

### 练习1: 温度转换

编写函数将摄氏度转换为华氏度。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

celsius_to_fahrenheit() {
    local celsius=$1
    local fahrenheit=$(bc <<< "scale=2; $celsius * 9 / 5 + 32")
    echo "$fahrenheit"
}

result=$(celsius_to_fahrenheit 25)
echo "25°C = ${result}°F"
```
</details>

### 练习2: 最大公约数

计算两个数的最大公约数（GCD）。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

gcd() {
    local a=$1
    local b=$2
    
    if (( b == 0 )); then
        echo $a
    else
        gcd $b $(( a % b ))
    fi
}

result=$(gcd 48 18)
echo "GCD(48, 18) = $result"
```
</details>

### 练习3: 回文检测

检测字符串是否为回文。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

is_palindrome() {
    local str=$1
    local reversed=$(echo "$str" | rev)
    
    [[ "$str" == "$reversed" ]]
}

is_palindrome "radar" && echo "radar 是回文"
is_palindrome "hello" || echo "hello 不是回文"
```
</details>

## 🔗 相关资源

- [Bash 函数官方文档](https://www.gnu.org/software/bash/manual/html_node/Shell-Functions.html)
- [Pure Bash Bible: Functions](https://github.com/dylanaraps/pure-bash-bible#functions)

## 📝 下一步

继续学习: [10 - 文件操作](./10_file_ops.md)

---

[← 返回目录](../README.md) | [上一篇: 循环控制](./08_loops.md) | [下一篇: 文件操作 →](./10_file_ops.md)
