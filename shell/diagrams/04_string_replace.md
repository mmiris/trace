# 04 - 字符串替换 (String Replacement)

## 📚 学习目标

- 掌握 Bash 参数展开的替换功能
- 学会使用 `${var//pattern/replacement}` 语法
- 理解前缀/后缀删除操作
- 掌握大小写转换技巧
- 替代 `sed`、`tr` 等外部命令

## 🎯 核心概念

Bash 的参数展开提供了强大的字符串替换功能，**无需调用外部命令**，性能更优！

### 基本语法对比

| 操作 | Bash 语法 | 外部命令 | 性能对比 |
|------|----------|----------|----------|
| 首次替换 | `${var/pattern/string}` | `sed 's/p/s/'` | **快 10-50x** |
| 全部替换 | `${var//pattern/string}` | `sed 's/p/s/g'` | **快 10-50x** |
| 删除前缀 | `${var#pattern}` | `sed 's/^p//'` | **快 20-100x** |
| 删除后缀 | `${var%pattern}` | `sed 's/p$//'` | **快 20-100x** |
| 大写转换 | `${var^^}` | `tr '[:lower:]' '[:upper:]'` | **快 30-100x** |
| 小写转换 | `${var,,}` | `tr '[:upper:]' '[:lower:]'` | **快 30-100x** |

## 📖 详细教程

### 1️⃣ 基本替换

#### 1.1 替换首次匹配

```bash
#!/bin/bash

text="hello world, hello bash"

# 替换第一个 hello
result="${text/hello/hi}"
echo "$result"
# 输出: hi world, hello bash

# 替换第一个空格为下划线
text2="foo bar baz"
result2="${text2/ /_}"
echo "$result2"
# 输出: foo_bar baz
```

#### 1.2 替换所有匹配

```bash
#!/bin/bash

text="hello world, hello bash"

# 替换所有 hello
result="${text//hello/hi}"
echo "$result"
# 输出: hi world, hi bash

# 替换所有空格
text2="foo bar baz"
result2="${text2// /_}"
echo "$result2"
# 输出: foo_bar_baz

# 删除所有空格
result3="${text2// /}"
echo "$result3"
# 输出: foobarbaz
```

#### 1.3 替换为空（删除）

```bash
#!/bin/bash

text="hello-world-test"

# 删除所有连字符
result="${text//-/}"
echo "$result"
# 输出: helloworldtest

# 删除所有数字
text2="abc123def456"
result2="${text2//[0-9]/}"
echo "$result2"
# 输出: abcdef

# 删除所有非字母字符
text3="hello123world456!"
result3="${text3//[^a-zA-Z]/}"
echo "$result3"
# 输出: helloworld
```

### 2️⃣ 前缀/后缀操作

#### 2.1 删除前缀

```bash
#!/bin/bash

# 删除最短匹配的前缀（贪婪）
path="/usr/local/bin/bash"
echo "${path#/}"           # usr/local/bin/bash
echo "${path#*/}"          # usr/local/bin/bash

# 删除最长匹配的前缀（非贪婪）
echo "${path##*/}"         # bash
echo "${path##/*/}"        # bin/bash

# 实际应用：提取文件名
filepath="/home/user/documents/file.txt"
filename="${filepath##*/}"
echo "$filename"           # file.txt

# 提取目录路径
dirpath="${filepath%/*}"
echo "$dirpath"            # /home/user/documents
```

#### 2.2 删除后缀

```bash
#!/bin/bash

filename="document.tar.gz"

# 删除最短匹配的后缀
echo "${filename%.*}"      # document.tar

# 删除最长匹配的后缀
echo "${filename%%.*}"     # document

# 实际应用：获取文件扩展名
extension="${filename##*.}"
echo "$extension"          # gz

# 获取不带扩展名的文件名
basename="${filename%%.*}"
echo "$basename"           # document

# 处理 URL
url="https://github.com/user/repo.git"
repo_url="${url%.git}"     # https://github.com/user/repo
repo_name="${url##*/}"     # repo.git
repo_name="${repo_name%.git}"  # repo
echo "$repo_name"          # repo
```

### 3️⃣ 位置替换

#### 3.1 替换开头

```bash
#!/bin/bash

text="hello world"

# 仅当开头匹配时才替换
result="${text/#hello/hi}"
echo "$result"             # hi world

# 如果开头不匹配，则不替换
result2="${text/#world/test}"
echo "$result2"            # hello world

# 实际应用：添加前缀
url="github.com/user/repo"
full_url="${url/#/https://}"
echo "$full_url"           # https://github.com/user/repo
```

#### 3.2 替换结尾

```bash
#!/bin/bash

text="hello world"

# 仅当结尾匹配时才替换
result="${text/%world/bash}"
echo "$result"             # hello bash

# 如果结尾不匹配，则不替换
result2="${text/%hello/test}"
echo "$result2"            # hello world

# 实际应用：修改文件扩展名
filename="document.txt"
new_file="${filename/%.txt/.md}"
echo "$new_file"           # document.md
```

### 4️⃣ 大小写转换

#### 4.1 全部转换

```bash
#!/bin/bash

text="Hello World"

# 全部转大写
upper="${text^^}"
echo "$upper"              # HELLO WORLD

# 全部转小写
lower="${text,,}"
echo "$lower"              # hello world

# 实际应用：规范化输入
read -p "输入 yes/no: " answer
answer="${answer,,}"  # 转小写
if [[ "$answer" == "yes" ]]; then
    echo "你选择了 yes"
fi
```

#### 4.2 首字母转换

```bash
#!/bin/bash

text="hello world"

# 首字母大写
capitalized="${text^}"
echo "$capitalized"        # Hello world

# 首字母小写
text2="HELLO WORLD"
lowered="${text2,}"
echo "$lowered"            # hELLO WORLD

# 每个单词首字母大写（Title Case）
title="hello world bash"
title_case="${title//[ ]/ }"  # 先替换空格为空格（触发处理）
# 更好的方法：
IFS=' ' read -ra words <<< "$title"
result=""
for word in "${words[@]}"; do
    result+="${word^} "
done
result="${result% }"       # 删除尾部空格
echo "$result"             # Hello World Bash
```

#### 4.3 指定字符转换

```bash
#!/bin/bash

text="hello world"

# 转换指定字符为大写
result="${text^^[hw]}"
echo "$result"             # Hello World

# 转换指定字符为小写
text2="HELLO WORLD"
result2="${text2,,[HW]}"
echo "$result2"            # hELLO wORLD
```

## 🎨 实战案例

### 案例1: URL 处理脚本

```bash
#!/bin/bash

url="https://www.example.com:8080/path/to/page.html?query=value#section"

# 提取协议
protocol="${url%%://*}"
echo "协议: $protocol"

# 删除协议
no_protocol="${url#*://}"

# 提取域名和端口
domain_port="${no_protocol%%/*}"
echo "域名:端口: $domain_port"

# 提取域名
domain="${domain_port%%:*}"
echo "域名: $domain"

# 提取端口（如果有）
if [[ "$domain_port" == *:* ]]; then
    port="${domain_port##*:}"
    echo "端口: $port"
fi

# 提取路径
path="${no_protocol#*/}"
path="${path%%\?*}"
path="${path%%#*}"
echo "路径: /$path"

# 提取查询参数
if [[ "$url" == *\?* ]]; then
    query="${url#*\?}"
    query="${query%%#*}"
    echo "查询: $query"
fi

# 提取锚点
if [[ "$url" == *#* ]]; then
    anchor="${url##*#}"
    echo "锚点: $anchor"
fi
```

### 案例2: 日志清理脚本

```bash
#!/bin/bash

# 读取日志文件
log_file="app.log"

while IFS= read -r line; do
    # 删除时间戳
    clean_line="${line#*] }"
    
    # 删除日志级别标签
    clean_line="${clean_line#ERROR: }"
    clean_line="${clean_line#WARN: }"
    clean_line="${clean_line#INFO: }"
    
    # 删除路径中的敏感信息
    clean_line="${clean_line//\/home\/*/\/home\/user}"
    
    # 删除 IP 地址（简单版）
    clean_line="${clean_line//[0-9]*.[0-9]*.[0-9]*.[0-9]*/xxx.xxx.xxx.xxx}"
    
    echo "$clean_line"
done < "$log_file"
```

### 案例3: 配置文件处理

```bash
#!/bin/bash

config="server.port=8080
database.url=jdbc:mysql://localhost:3306/mydb
app.name=MyApplication
debug.enabled=true"

# 解析配置
while IFS='=' read -r key value; do
    # 跳过空行和注释
    [[ -z "$key" || "$key" =~ ^# ]] && continue
    
    # 转换键名格式：dot.notation -> DOT_NOTATION
    env_key="${key^^}"           # 转大写
    env_key="${env_key//./_}"    # 点替换为下划线
    
    echo "export $env_key='$value'"
done <<< "$config"

# 输出:
# export SERVER_PORT='8080'
# export DATABASE_URL='jdbc:mysql://localhost:3306/mydb'
# export APP_NAME='MyApplication'
# export DEBUG_ENABLED='true'
```

### 案例4: 文件名批量处理

```bash
#!/bin/bash

# 模拟文件列表
files=(
    "My Document (1).txt"
    "Photo 2023-01-01.jpg"
    "Video_Final_FINAL_v2.mp4"
)

for file in "${files[@]}"; do
    new_file="$file"
    
    # 删除空格
    new_file="${new_file// /_}"
    
    # 删除括号和内容
    new_file="${new_file//\(*\)/}"
    
    # 删除连续下划线
    while [[ "$new_file" == *__* ]]; do
        new_file="${new_file//__/_}"
    done
    
    # 转小写
    new_file="${new_file,,}"
    
    # 删除开头/结尾的下划线
    new_file="${new_file#_}"
    new_file="${new_file%_}"
    
    echo "$file -> $new_file"
done

# 输出:
# My Document (1).txt -> my_document.txt
# Photo 2023-01-01.jpg -> photo_2023-01-01.jpg
# Video_Final_FINAL_v2.mp4 -> video_final_final_v2.mp4
```

### 案例5: 敏感信息脱敏

```bash
#!/bin/bash

# 脱敏函数
mask_sensitive() {
    local text="$1"
    
    # 脱敏邮箱：user@example.com -> u***@example.com
    if [[ "$text" =~ @ ]]; then
        local user="${text%%@*}"
        local domain="${text##*@}"
        local masked_user="${user:0:1}***"
        echo "${masked_user}@${domain}"
        return
    fi
    
    # 脱敏手机号：13812345678 -> 138****5678
    if [[ "$text" =~ ^[0-9]{11}$ ]]; then
        echo "${text:0:3}****${text: -4}"
        return
    fi
    
    # 脱敏身份证：123456789012345678 -> 123456********5678
    if [[ "$text" =~ ^[0-9]{18}$ ]]; then
        echo "${text:0:6}********${text: -4}"
        return
    fi
    
    # 其他：显示前后各2个字符
    local len="${#text}"
    if (( len > 6 )); then
        echo "${text:0:2}***${text: -2}"
    else
        echo "***"
    fi
}

# 测试
mask_sensitive "user@example.com"     # u***@example.com
mask_sensitive "13812345678"          # 138****5678
mask_sensitive "123456789012345678"   # 123456********5678
mask_sensitive "password123"          # pa***23
```

## 🎯 性能对比

```bash
#!/bin/bash

text="hello world hello bash hello linux"
iterations=10000

# 测试 Bash 参数展开
time {
    for ((i=0; i<iterations; i++)); do
        result="${text//hello/hi}"
    done
}

# 测试 sed（外部命令）
time {
    for ((i=0; i<iterations; i++)); do
        result=$(echo "$text" | sed 's/hello/hi/g')
    done
}

# 结果（示例）:
# Bash: 0.05s
# sed:  5.20s
# 性能提升: 100x+
```

## 📊 替换操作速查表

### 基本替换

| 语法 | 说明 | 示例 |
|------|------|------|
| `${var/pattern/string}` | 替换首次匹配 | `${text/old/new}` |
| `${var//pattern/string}` | 替换所有匹配 | `${text//old/new}` |
| `${var/#pattern/string}` | 替换开头 | `${text/#prefix/new}` |
| `${var/%pattern/string}` | 替换结尾 | `${text/%suffix/new}` |

### 前缀/后缀删除

| 语法 | 说明 | 示例 |
|------|------|------|
| `${var#pattern}` | 删除最短前缀 | `${path#*/}` |
| `${var##pattern}` | 删除最长前缀 | `${path##*/}` |
| `${var%pattern}` | 删除最短后缀 | `${file%.*}` |
| `${var%%pattern}` | 删除最长后缀 | `${file%%.*}` |

### 大小写转换

| 语法 | 说明 | 示例 |
|------|------|------|
| `${var^^}` | 全部大写 | `${text^^}` |
| `${var,,}` | 全部小写 | `${text,,}` |
| `${var^}` | 首字母大写 | `${text^}` |
| `${var,}` | 首字母小写 | `${text,}` |
| `${var^^[chars]}` | 指定字符大写 | `${text^^[aeiou]}` |
| `${var,,[chars]}` | 指定字符小写 | `${text,,[AEIOU]}` |

## ✅ 最佳实践

1. **优先使用参数展开**：避免不必要的 `sed`/`awk` 调用
2. **模式匹配规则**：
   - `*` 匹配任意字符
   - `?` 匹配单个字符
   - `[abc]` 匹配字符集
   - `[!abc]` 匹配非字符集
3. **贪婪匹配**：
   - `#` 和 `%` 是最短匹配（贪婪）
   - `##` 和 `%%` 是最长匹配（非贪婪）
4. **性能优化**：避免在循环中调用外部命令

## 🎓 练习题

### 练习1: 路径处理

从路径 `/home/user/documents/project/src/main.cpp` 中提取：
- 文件名
- 目录路径
- 文件扩展名
- 不带扩展名的文件名

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

path="/home/user/documents/project/src/main.cpp"

# 文件名
filename="${path##*/}"
echo "文件名: $filename"

# 目录路径
dirpath="${path%/*}"
echo "目录: $dirpath"

# 文件扩展名
extension="${filename##*.}"
echo "扩展名: $extension"

# 不带扩展名的文件名
basename="${filename%.*}"
echo "基础名: $basename"
```
</details>

### 练习2: 字符串清理

清理字符串 `"  Hello   World  "` 的前后空格和多余空格。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

text="  Hello   World  "

# 删除前导空格
text="${text#"${text%%[![:space:]]*}"}"

# 删除尾随空格
text="${text%"${text##*[![:space:]]}"}"

# 压缩多个空格为一个
while [[ "$text" == *"  "* ]]; do
    text="${text//  / }"
done

echo "结果: '$text'"
```
</details>

### 练习3: 版本号处理

将版本号 `"v1.2.3"` 转换为 `"1_2_3"`。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

version="v1.2.3"

# 删除 v 前缀
version="${version#v}"

# 点替换为下划线
version="${version//./_}"

echo "结果: $version"
```
</details>

## 🔗 相关资源

- [Bash 参数展开官方文档](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html)
- [Pure Bash Bible: Strings](https://github.com/dylanaraps/pure-bash-bible#strings)

## 📝 下一步

继续学习: [05 - 字符串分割](./05_string_split.md)

---

[← 返回目录](../README.md) | [上一篇: 条件判断](./03_conditionals.md) | [下一篇: 字符串分割 →](./05_string_split.md)
