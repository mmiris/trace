# 05 - 字符串分割 (String Splitting)

## 📚 学习目标

- 掌握使用 IFS 分割字符串
- 学会使用 `read` 命令读取字段
- 理解 `readarray`/`mapfile` 的用法
- 掌握字符串分割为数组的技巧
- 替代 `cut`、`awk` 等外部命令

## 🎯 核心概念

**IFS (Internal Field Separator)** 是 Bash 中的内部字段分隔符，用于控制字符串分割行为。

### IFS 默认值

```bash
# 默认 IFS 包含：空格、制表符、换行符
IFS=$' \t\n'
```

## 📖 详细教程

### 1️⃣ 使用 IFS 和 read 分割

#### 1.1 基本用法

```bash
#!/bin/bash

# 分割 CSV 字符串
csv="apple,banana,cherry"

IFS=',' read -ra fruits <<< "$csv"

for fruit in "${fruits[@]}"; do
    echo "$fruit"
done

# 输出:
# apple
# banana
# cherry
```

#### 1.2 分割多个字段

```bash
#!/bin/bash

data="John:30:Developer"

IFS=':' read -r name age job <<< "$data"

echo "姓名: $name"
echo "年龄: $age"
echo "职业: $job"

# 输出:
# 姓名: John
# 年龄: 30
# 职业: Developer
```

#### 1.3 处理多余字段

```bash
#!/bin/bash

# 如果字段数量超过变量数量，剩余的会赋给最后一个变量
data="field1:field2:field3:field4:field5"

IFS=':' read -r f1 f2 rest <<< "$data"

echo "字段1: $f1"
echo "字段2: $f2"
echo "剩余: $rest"

# 输出:
# 字段1: field1
# 字段2: field2
# 剩余: field3:field4:field5
```

### 2️⃣ 分割为数组

#### 2.1 基本分割

```bash
#!/bin/bash

# 分割路径
path="/usr/local/bin:/usr/bin:/bin"

IFS=':' read -ra paths <<< "$path"

echo "路径数量: ${#paths[@]}"

for p in "${paths[@]}"; do
    echo "  $p"
done

# 输出:
# 路径数量: 3
#   /usr/local/bin
#   /usr/bin
#   /bin
```

#### 2.2 保留 IFS

```bash
#!/bin/bash

text="one,two,three"

# 方法1: 临时修改 IFS
old_ifs="$IFS"
IFS=','
read -ra words <<< "$text"
IFS="$old_ifs"

# 方法2: 在子 shell 中修改（推荐）
IFS=',' read -ra words <<< "$text"

for word in "${words[@]}"; do
    echo "$word"
done
```

#### 2.3 多字符分隔符

```bash
#!/bin/bash

# IFS 只能是单字符分隔符
# 对于多字符分隔符，使用参数展开

text="one::two::three"

# 先替换分隔符
IFS=':' read -ra parts <<< "${text//::/,}"

# 或者循环处理
parts=()
temp="$text"
while [[ "$temp" == *::* ]]; do
    parts+=("${temp%%::*}")
    temp="${temp#*::}"
done
parts+=("$temp")

for part in "${parts[@]}"; do
    echo "$part"
done
```

### 3️⃣ 按行分割

#### 3.1 读取多行文本

```bash
#!/bin/bash

multiline="line1
line2
line3"

# 方法1: 使用 readarray
readarray -t lines <<< "$multiline"

# 方法2: 使用 mapfile（别名）
mapfile -t lines <<< "$multiline"

# 遍历
for i in "${!lines[@]}"; do
    echo "行 $((i+1)): ${lines[i]}"
done
```

#### 3.2 读取文件

```bash
#!/bin/bash

# 方法1: readarray 读取文件
readarray -t lines < file.txt

# 方法2: while 循环读取
lines=()
while IFS= read -r line; do
    lines+=("$line")
done < file.txt

# 方法3: 使用 mapfile（更高效）
mapfile -t lines < file.txt

# 打印行数
echo "文件共 ${#lines[@]} 行"
```

#### 3.3 过滤空行

```bash
#!/bin/bash

text="line1

line2

line3"

# 过滤空行
lines=()
while IFS= read -r line; do
    [[ -n "$line" ]] && lines+=("$line")
done <<< "$text"

echo "非空行数: ${#lines[@]}"
```

### 4️⃣ 高级技巧

#### 4.1 按固定长度分割

```bash
#!/bin/bash

# 分割固定长度的字符串
data="ABCDEFGHIJ"
chunk_size=3

chunks=()
for ((i=0; i<${#data}; i+=chunk_size)); do
    chunks+=("${data:i:chunk_size}")
done

for chunk in "${chunks[@]}"; do
    echo "$chunk"
done

# 输出:
# ABC
# DEF
# GHI
# J
```

#### 4.2 CSV 解析（带引号）

```bash
#!/bin/bash

# 简单 CSV 解析
parse_csv_line() {
    local line="$1"
    local fields=()
    local field=""
    local in_quotes=false
    
    for ((i=0; i<${#line}; i++)); do
        char="${line:i:1}"
        
        if [[ "$char" == '"' ]]; then
            in_quotes=$( [[ "$in_quotes" == "false" ]] && echo "true" || echo "false" )
        elif [[ "$char" == ',' && "$in_quotes" == "false" ]]; then
            fields+=("$field")
            field=""
        else
            field+="$char"
        fi
    done
    
    fields+=("$field")
    
    printf '%s\n' "${fields[@]}"
}

# 测试
csv_line='"John Doe",30,"Software Engineer"'
parse_csv_line "$csv_line"

# 输出:
# "John Doe"
# 30
# "Software Engineer"
```

#### 4.3 分割并去除空白

```bash
#!/bin/bash

# 分割并自动去除空白
text="  one  ,  two  ,  three  "

IFS=',' read -ra parts <<< "$text"

# 去除每个元素的空白
clean_parts=()
for part in "${parts[@]}"; do
    # 去除前后空白
    part="${part#"${part%%[![:space:]]*}"}"
    part="${part%"${part##*[![:space:]]}"}"
    clean_parts+=("$part")
done

for part in "${clean_parts[@]}"; do
    echo "[$part]"
done

# 输出:
# [one]
# [two]
# [three]
```

## 🎨 实战案例

### 案例1: 日志解析

```bash
#!/bin/bash

# Apache 访问日志格式
# 127.0.0.1 - - [01/Jan/2023:12:00:00 +0000] "GET /index.html HTTP/1.1" 200 1024

log_line='127.0.0.1 - - [01/Jan/2023:12:00:00 +0000] "GET /index.html HTTP/1.1" 200 1024'

# 提取 IP 地址
ip="${log_line%% -*}"
echo "IP: $ip"

# 提取时间
temp="${log_line#*[}"
timestamp="${temp%%]*}"
echo "时间: $timestamp"

# 提取 HTTP 方法和路径
temp="${log_line#*\"}"
request="${temp%%\"*}"
IFS=' ' read -r method path protocol <<< "$request"
echo "方法: $method"
echo "路径: $path"
echo "协议: $protocol"

# 提取状态码和大小
temp="${log_line##*\" }"
IFS=' ' read -r status size <<< "$temp"
echo "状态: $status"
echo "大小: $size"
```

### 案例2: 环境变量解析

```bash
#!/bin/bash

# 解析 PATH 环境变量
echo "PATH 目录列表:"
IFS=':' read -ra path_dirs <<< "$PATH"

for i in "${!path_dirs[@]}"; do
    echo "$((i+1)). ${path_dirs[i]}"
done

# 检查命令所在目录
check_command() {
    local cmd="$1"
    
    IFS=':' read -ra dirs <<< "$PATH"
    
    for dir in "${dirs[@]}"; do
        if [[ -x "$dir/$cmd" ]]; then
            echo "$cmd 位于: $dir/$cmd"
            return 0
        fi
    done
    
    echo "$cmd 未找到"
    return 1
}

check_command "bash"
check_command "git"
```

### 案例3: 配置文件解析

```bash
#!/bin/bash

# 解析 .env 文件
parse_env_file() {
    local file="$1"
    
    [[ ! -f "$file" ]] && return 1
    
    while IFS='=' read -r key value; do
        # 跳过空行和注释
        [[ -z "$key" || "$key" =~ ^# ]] && continue
        
        # 去除引号
        value="${value#\"}"
        value="${value%\"}"
        value="${value#\'}"
        value="${value%\'}"
        
        # 导出变量
        export "$key=$value"
        echo "已设置: $key=$value"
    done < "$file"
}

# 创建测试文件
cat > .env << 'EOF'
# 数据库配置
DB_HOST=localhost
DB_PORT=3306
DB_NAME="myapp"

# 应用配置
APP_PORT=8080
APP_ENV='production'
EOF

parse_env_file ".env"
```

### 案例4: CSV 文件处理

```bash
#!/bin/bash

# 读取 CSV 文件并统计
csv_file="data.csv"

# 创建测试数据
cat > "$csv_file" << 'EOF'
Name,Age,City
Alice,25,Beijing
Bob,30,Shanghai
Charlie,35,Guangzhou
David,28,Shenzhen
EOF

# 跳过表头并处理数据
line_count=0
total_age=0

while IFS=',' read -r name age city; do
    # 跳过表头
    [[ "$name" == "Name" ]] && continue
    
    ((line_count++))
    ((total_age += age))
    
    echo "处理: $name (年龄: $age, 城市: $city)"
done < "$csv_file"

echo "---"
echo "总人数: $line_count"
echo "平均年龄: $((total_age / line_count))"
```

### 案例5: URL 参数解析

```bash
#!/bin/bash

# 解析 URL 查询参数
parse_query_string() {
    local query="$1"
    declare -gA params
    
    # 分割参数
    IFS='&' read -ra pairs <<< "$query"
    
    for pair in "${pairs[@]}"; do
        # 分割键值对
        IFS='=' read -r key value <<< "$pair"
        
        # URL 解码（简单版）
        value="${value//+/ }"
        value="${value//%20/ }"
        
        params["$key"]="$value"
    done
}

# 测试
url="https://example.com/search?q=bash+tutorial&page=1&sort=date"
query="${url#*\?}"

parse_query_string "$query"

echo "查询参数:"
for key in "${!params[@]}"; do
    echo "  $key = ${params[$key]}"
done
```

### 案例6: 分割并验证 IP 地址

```bash
#!/bin/bash

validate_ip() {
    local ip="$1"
    
    # 分割 IP 地址
    IFS='.' read -ra octets <<< "$ip"
    
    # 检查是否有 4 个段
    if [[ ${#octets[@]} -ne 4 ]]; then
        echo "无效: 不是 4 段"
        return 1
    fi
    
    # 检查每个段
    for octet in "${octets[@]}"; do
        # 检查是否为数字
        if [[ ! "$octet" =~ ^[0-9]+$ ]]; then
            echo "无效: 包含非数字字符"
            return 1
        fi
        
        # 检查范围
        if (( octet < 0 || octet > 255 )); then
            echo "无效: 数字超出范围 (0-255)"
            return 1
        fi
    done
    
    echo "有效的 IP 地址"
    return 0
}

# 测试
validate_ip "192.168.1.1"      # 有效
validate_ip "256.1.1.1"        # 无效
validate_ip "192.168.1"        # 无效
validate_ip "192.168.1.a"      # 无效
```

## 🎯 常用模式

### 模式1: 安全分割（保留 IFS）

```bash
#!/bin/bash

safe_split() {
    local text="$1"
    local delimiter="$2"
    local -n result_array="$3"
    
    local old_ifs="$IFS"
    IFS="$delimiter"
    read -ra result_array <<< "$text"
    IFS="$old_ifs"
}

# 使用
my_array=()
safe_split "a,b,c" "," my_array
echo "${my_array[@]}"
```

### 模式2: 分割并处理

```bash
#!/bin/bash

# 分割并立即处理
process_fields() {
    local line="$1"
    
    IFS=',' read -ra fields <<< "$line"
    
    for field in "${fields[@]}"; do
        # 去除空白
        field="${field#"${field%%[![:space:]]*}"}"
        field="${field%"${field##*[![:space:]]}"}"
        
        # 处理非空字段
        [[ -n "$field" ]] && echo "处理: $field"
    done
}

process_fields "  one  ,  two  , , three  "
```

### 模式3: 分割并保留分隔符

```bash
#!/bin/bash

# 分割但保留分隔符位置
split_with_delimiter() {
    local text="$1"
    local delimiter="$2"
    
    local parts=()
    local current=""
    
    for ((i=0; i<${#text}; i++)); do
        char="${text:i:1}"
        if [[ "$char" == "$delimiter" ]]; then
            parts+=("$current")
            current=""
        else
            current+="$char"
        fi
    done
    
    parts+=("$current")
    
    printf '%s\n' "${parts[@]}"
}

split_with_delimiter "a:b:c:d" ":"
```

## 📊 分割方法对比

| 方法 | 性能 | 灵活性 | 适用场景 |
|------|------|--------|----------|
| `IFS + read` | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ | 简单分割 |
| `readarray` | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | 按行分割 |
| 参数展开 + 循环 | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | 复杂分割 |
| 外部命令 (`cut`/`awk`) | ⭐⭐ | ⭐⭐⭐⭐⭐ | 避免使用 |

## ✅ 最佳实践

1. **优先使用 `IFS + read`**：简单高效
2. **保存并恢复 IFS**：避免影响全局
3. **使用 `-r` 选项**：防止反斜杠转义
4. **使用 `-a` 选项**：直接存入数组
5. **处理空行**：根据需求决定是否保留
6. **多字符分隔符**：先用参数展开替换

## 🎓 练习题

### 练习1: 分割路径

将路径 `/usr/local/bin/bash` 分割为数组。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

path="/usr/local/bin/bash"

IFS='/' read -ra parts <<< "$path"

for part in "${parts[@]}"; do
    [[ -n "$part" ]] && echo "$part"
done
```
</details>

### 练习2: 解析版本号

解析版本号 `"v1.2.3"` 为主版本、次版本、补丁版本。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

version="v1.2.3"
version="${version#v}"  # 删除 v 前缀

IFS='.' read -r major minor patch <<< "$version"

echo "主版本: $major"
echo "次版本: $minor"
echo "补丁版本: $patch"
```
</details>

### 练习3: 分割多行文本

统计多行文本的总字数。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

text="Line one has five words
Line two has four words
Three words here"

total_words=0

while IFS= read -r line; do
    IFS=' ' read -ra words <<< "$line"
    ((total_words += ${#words[@]}))
done <<< "$text"

echo "总字数: $total_words"
```
</details>

## 🔗 相关资源

- [Bash IFS 官方文档](https://www.gnu.org/software/bash/manual/html_node/Word-Splitting.html)
- [Pure Bash Bible: Arrays](https://github.com/dylanaraps/pure-bash-bible#arrays)

## 📝 下一步

继续学习: [06 - 正则匹配](./06_regex.md)

---

[← 返回目录](../README.md) | [上一篇: 字符串替换](./04_string_replace.md) | [下一篇: 正则匹配 →](./06_regex.md)
