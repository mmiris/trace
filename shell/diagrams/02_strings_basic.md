# 02 - 字符串基础操作

> 掌握 Bash 字符串的长度、切片、拼接等核心操作

## 📚 目录

- [字符串长度](#字符串长度)
- [字符串切片](#字符串切片)
- [字符串拼接](#字符串拼接)
- [字符串比较](#字符串比较)
- [实战案例](#实战案例)

## 字符串长度

### 基本语法

```bash
# 获取字符串长度
string="Hello, World!"
length=${#string}
echo "$length"  # 13
```

### 对比外部命令

```bash
string="Hello, Bash!"

# ❌ 使用外部命令（慢）
length=$(echo -n "$string" | wc -c)

# ✅ 使用参数展开（快10倍以上）
length=${#string}

# 性能测试
time for i in {1..1000}; do
  length=$(echo -n "$string" | wc -c)
done
# 大约 2-3 秒

time for i in {1..1000}; do
  length=${#string}
done
# 大约 0.1 秒
```

### 实战函数

```bash
# 验证字符串长度
validate_length() {
  local string=$1
  local min_len=${2:-1}
  local max_len=${3:-100}
  local len=${#string}
  
  if [[ $len -lt $min_len ]]; then
    echo "Error: String too short (min: $min_len)" >&2
    return 1
  elif [[ $len -gt $max_len ]]; then
    echo "Error: String too long (max: $max_len)" >&2
    return 1
  fi
  
  echo "Valid length: $len"
  return 0
}

# 测试
validate_length "test" 3 10  # Valid length: 4
validate_length "ab" 3 10    # Error: String too short
```

## 字符串切片

### 基本语法

```bash
string="Hello, World!"

# 语法: ${string:offset:length}

# 从位置 0 开始，取 5 个字符
echo "${string:0:5}"   # Hello

# 从位置 7 开始，取到结尾
echo "${string:7}"     # World!

# 从倒数第 6 个字符开始
echo "${string: -6}"   # World!（注意冒号后的空格）

# 从倒数第 6 个字符开始，取 5 个
echo "${string: -6:5}" # World
```

### 切片语法详解

```mermaid
graph TD
    A["字符串: Hello, World!"] --> B["正向索引"]
    A --> C["反向索引"]
    
    B --> B1["${string:0:5} = Hello"]
    B --> B2["${string:7:5} = World"]
    
    C --> C1["${string: -6} = World!"]
    C --> C2["${string: -6:5} = World"]
    
    style A fill:#e1f5dd
    style B fill:#fff4dd
    style C fill:#ffe1dd
```

### 切片技巧

```bash
filename="document.pdf"

# 提取扩展名
extension="${filename##*.}"   # pdf

# 提取文件名（不含扩展名）
basename="${filename%.*}"     # document

# 提取路径
path="/home/user/document.pdf"
dir="${path%/*}"              # /home/user
file="${path##*/}"            # document.pdf

# 组合使用
name="${file%.*}"             # document
ext="${file##*.}"             # pdf
```

### 实战函数：提取子串

```bash
# 获取文件扩展名
get_extension() {
  local filename=$1
  local ext="${filename##*.}"
  
  # 如果没有扩展名，返回空
  [[ "$filename" == "$ext" ]] && ext=""
  
  echo "$ext"
}

# 获取文件名（不含路径和扩展名）
get_basename() {
  local fullpath=$1
  local filename="${fullpath##*/}"   # 去除路径
  local basename="${filename%.*}"    # 去除扩展名
  echo "$basename"
}

# 测试
get_extension "document.pdf"              # pdf
get_extension "/path/to/file.tar.gz"      # gz
get_basename "/home/user/report.docx"     # report
```

## 字符串拼接

### 方法1: 直接拼接（推荐）

```bash
first="Hello"
second="World"

# 方法1: 简单拼接
result="$first $second"
echo "$result"  # Hello World

# 方法2: 使用花括号
result="${first}, ${second}!"
echo "$result"  # Hello, World!
```

### 方法2: += 运算符

```bash
# 初始化
message="Hello"

# 追加
message+=", "
message+="World"
message+="!"

echo "$message"  # Hello, World!
```

### 方法3: 拼接数组元素

```bash
# 定义数组
words=("Hello" "beautiful" "World")

# 使用 * 拼接（空格分隔）
sentence="${words[*]}"
echo "$sentence"  # Hello beautiful World

# 使用 @ 拼接（保持独立元素）
sentence="${words[@]}"
echo "$sentence"  # Hello beautiful World

# 自定义分隔符
IFS=", "
sentence="${words[*]}"
echo "$sentence"  # Hello, beautiful, World
IFS=$' \t\n'  # 恢复默认 IFS
```

### 实战：构建 SQL 语句

```bash
# 构建 SQL 查询
build_query() {
  local table=$1
  shift
  local columns=("$@")
  
  # 拼接列名
  local cols
  IFS=", "
  cols="${columns[*]}"
  IFS=$' \t\n'
  
  # 构建查询
  local query="SELECT ${cols} FROM ${table}"
  echo "$query"
}

# 测试
build_query "users" "id" "name" "email"
# 输出: SELECT id, name, email FROM users
```

## 字符串比较

### 基本比较运算符

| 运算符 | 含义 | 示例 |
|--------|------|------|
| `=` 或 `==` | 相等 | `[[ "$a" == "$b" ]]` |
| `!=` | 不相等 | `[[ "$a" != "$b" ]]` |
| `<` | 字典序小于 | `[[ "$a" < "$b" ]]` |
| `>` | 字典序大于 | `[[ "$a" > "$b" ]]` |
| `-z` | 字符串为空 | `[[ -z "$a" ]]` |
| `-n` | 字符串非空 | `[[ -n "$a" ]]` |

### 比较示例

```bash
str1="apple"
str2="banana"
str3=""

# 相等性检查
[[ "$str1" == "apple" ]] && echo "Match"

# 字典序比较
[[ "$str1" < "$str2" ]] && echo "apple < banana"  # 输出

# 空字符串检查
[[ -z "$str3" ]] && echo "str3 is empty"  # 输出
[[ -n "$str1" ]] && echo "str1 is not empty"  # 输出
```

### 模式匹配

```bash
filename="document.pdf"

# 使用通配符匹配
[[ "$filename" == *.pdf ]] && echo "PDF file"

# 使用正则表达式（需要 [[ ]]）
email="user@example.com"
[[ "$email" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]] \
  && echo "Valid email"

# 前缀检查
url="https://example.com"
[[ "$url" == https://* ]] && echo "HTTPS URL"

# 后缀检查
[[ "$filename" == *.tar.gz ]] && echo "Compressed tar archive"
```

### 实战：文件类型检测

```bash
# 检测文件类型
detect_file_type() {
  local filename=$1
  
  case "$filename" in
    *.jpg|*.jpeg|*.png|*.gif)
      echo "Image file"
      ;;
    *.mp4|*.avi|*.mkv)
      echo "Video file"
      ;;
    *.pdf|*.doc|*.docx)
      echo "Document file"
      ;;
    *.sh)
      echo "Shell script"
      ;;
    *)
      echo "Unknown file type"
      ;;
  esac
}

# 测试
detect_file_type "photo.jpg"     # Image file
detect_file_type "video.mp4"     # Video file
detect_file_type "script.sh"     # Shell script
```

## 实战案例

### 案例1: URL 解析器

```bash
#!/bin/bash

parse_url() {
  local url=$1
  
  # 提取协议
  local protocol="${url%%://*}"
  local rest="${url#*://}"
  
  # 提取域名和路径
  local domain="${rest%%/*}"
  local path="/${rest#*/}"
  [[ "$path" == "/$rest" ]] && path="/"
  
  # 输出结果
  echo "URL: $url"
  echo "  Protocol: $protocol"
  echo "  Domain: $domain"
  echo "  Path: $path"
}

# 测试
parse_url "https://www.example.com/path/to/page"
# 输出:
# URL: https://www.example.com/path/to/page
#   Protocol: https
#   Domain: www.example.com
#   Path: /path/to/page
```

### 案例2: 路径规范化

```bash
#!/bin/bash

# 规范化文件路径
normalize_path() {
  local path=$1
  
  # 去除末尾的斜杠
  path="${path%/}"
  
  # 如果路径为空，返回当前目录
  [[ -z "$path" ]] && path="."
  
  # 展开 ~ 为家目录
  [[ "$path" == ~* ]] && path="${HOME}${path#\~}"
  
  echo "$path"
}

# 测试
normalize_path "/home/user/"        # /home/user
normalize_path "~/documents/"       # /home/username/documents
normalize_path ""                   # .
```

### 案例3: 版本号比较

```bash
#!/bin/bash

# 比较版本号（简化版）
version_compare() {
  local ver1=$1
  local ver2=$2
  
  # 分割版本号
  IFS='.' read -ra v1_parts <<< "$ver1"
  IFS='.' read -ra v2_parts <<< "$ver2"
  
  # 逐段比较
  for i in {0..2}; do
    local p1=${v1_parts[i]:-0}
    local p2=${v2_parts[i]:-0}
    
    if [[ $p1 -gt $p2 ]]; then
      echo "$ver1 > $ver2"
      return 0
    elif [[ $p1 -lt $p2 ]]; then
      echo "$ver1 < $ver2"
      return 0
    fi
  done
  
  echo "$ver1 == $ver2"
}

# 测试
version_compare "1.2.3" "1.2.4"  # 1.2.3 < 1.2.4
version_compare "2.0.0" "1.9.9"  # 2.0.0 > 1.9.9
version_compare "1.0.0" "1.0"    # 1.0.0 == 1.0
```

## 💡 最佳实践

1. **使用参数展开而不是外部命令**: `${#string}` 比 `echo -n "$string" | wc -c` 快得多
2. **切片时注意负数索引的空格**: `${string: -5}` 不是 `${string:-5}`
3. **字符串比较使用 `[[ ]]`**: 支持模式匹配和正则
4. **拼接大量字符串使用 `+=`**: 比重复赋值更高效
5. **处理文件路径使用 `##` 和 `%%`**: 方便提取路径和扩展名

## 🎯 练习题

1. 实现函数：从 URL 中提取查询参数
2. 编写函数：验证文件名是否合法（不含特殊字符）
3. 创建函数：将驼峰命名转换为下划线命名

## 📚 下一步

- 继续学习 [03_条件判断](./03_conditionals.md)
- 深入学习 [04_字符串替换](./04_string_replace.md)
