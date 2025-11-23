# 03 - 条件判断 (Conditionals)

## 📚 学习目标

- 掌握 Bash 中的 `if/elif/else` 语句
- 理解 `case` 语句的使用场景
- 熟练使用测试表达式 `[[ ]]` 和 `[ ]`
- 掌握各种条件判断操作符
- 学会复合条件判断

## 🎯 核心概念

### 1. if 语句基础

```bash
# 基本语法
if [[ condition ]]; then
    # 条件为真时执行
    commands
fi

# if-else 语句
if [[ condition ]]; then
    commands1
else
    commands2
fi

# if-elif-else 语句
if [[ condition1 ]]; then
    commands1
elif [[ condition2 ]]; then
    commands2
else
    commands3
fi
```

### 2. 测试表达式对比

| 特性 | `[[ ]]` | `[ ]` | `test` |
|------|---------|-------|--------|
| **类型** | Bash 关键字 | POSIX 命令 | POSIX 命令 |
| **字符串比较** | 支持模式匹配 | 不支持 | 不支持 |
| **逻辑操作** | `&&` `||` | `-a` `-o` | `-a` `-o` |
| **变量引用** | 无需引号 | 需要引号 | 需要引号 |
| **推荐度** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐ |

**推荐**: 在 Bash 中始终使用 `[[ ]]`，它更强大、更安全！

## 📖 详细教程

### 1️⃣ 字符串判断

#### 1.1 字符串比较

```bash
#!/bin/bash

string1="hello"
string2="world"
empty=""

# 字符串相等
if [[ "$string1" == "hello" ]]; then
    echo "✓ 字符串相等"
fi

# 字符串不等
if [[ "$string1" != "$string2" ]]; then
    echo "✓ 字符串不等"
fi

# 字符串为空
if [[ -z "$empty" ]]; then
    echo "✓ 字符串为空"
fi

# 字符串不为空
if [[ -n "$string1" ]]; then
    echo "✓ 字符串不为空"
fi
```

#### 1.2 模式匹配（只有 `[[ ]]` 支持）

```bash
#!/bin/bash

filename="test.txt"
url="https://github.com/user/repo"

# 通配符匹配
if [[ "$filename" == *.txt ]]; then
    echo "✓ 这是一个 txt 文件"
fi

# 正则表达式匹配
if [[ "$url" =~ ^https:// ]]; then
    echo "✓ 这是一个 HTTPS URL"
fi

# 提取正则匹配的分组
if [[ "$url" =~ github\.com/([^/]+)/([^/]+) ]]; then
    user="${BASH_REMATCH[1]}"
    repo="${BASH_REMATCH[2]}"
    echo "用户: $user, 仓库: $repo"
fi
```

### 2️⃣ 数字判断

```bash
#!/bin/bash

num1=10
num2=20

# 数字比较（算术上下文）
if (( num1 < num2 )); then
    echo "✓ 10 < 20"
fi

if (( num1 <= 10 )); then
    echo "✓ 10 <= 10"
fi

if (( num1 == 10 )); then
    echo "✓ 10 == 10"
fi

if (( num1 != num2 )); then
    echo "✓ 10 != 20"
fi

# 使用 [[ ]] 进行数字比较（字符串方式）
if [[ "$num1" -lt "$num2" ]]; then
    echo "✓ 10 -lt 20"
fi

if [[ "$num1" -le 10 ]]; then
    echo "✓ 10 -le 10"
fi

if [[ "$num1" -eq 10 ]]; then
    echo "✓ 10 -eq 10"
fi

if [[ "$num1" -ne "$num2" ]]; then
    echo "✓ 10 -ne 20"
fi

if [[ "$num1" -gt 5 ]]; then
    echo "✓ 10 -gt 5"
fi

if [[ "$num2" -ge 20 ]]; then
    echo "✓ 20 -ge 20"
fi
```

**推荐**: 对于纯数字比较，使用 `(( ))` 更简洁直观！

### 3️⃣ 文件判断

```bash
#!/bin/bash

file="test.txt"
dir="mydir"

# 文件存在性判断
if [[ -e "$file" ]]; then
    echo "✓ 文件或目录存在"
fi

# 是否为普通文件
if [[ -f "$file" ]]; then
    echo "✓ 是普通文件"
fi

# 是否为目录
if [[ -d "$dir" ]]; then
    echo "✓ 是目录"
fi

# 是否为符号链接
if [[ -L "$file" ]]; then
    echo "✓ 是符号链接"
fi

# 文件权限判断
if [[ -r "$file" ]]; then
    echo "✓ 文件可读"
fi

if [[ -w "$file" ]]; then
    echo "✓ 文件可写"
fi

if [[ -x "$file" ]]; then
    echo "✓ 文件可执行"
fi

# 文件大小判断
if [[ -s "$file" ]]; then
    echo "✓ 文件不为空"
fi

# 文件比较
file1="file1.txt"
file2="file2.txt"

if [[ "$file1" -nt "$file2" ]]; then
    echo "✓ file1 比 file2 新"
fi

if [[ "$file1" -ot "$file2" ]]; then
    echo "✓ file1 比 file2 旧"
fi
```

### 4️⃣ 逻辑操作

```bash
#!/bin/bash

age=25
name="Alice"

# 逻辑与 (AND)
if [[ "$age" -ge 18 && "$name" == "Alice" ]]; then
    echo "✓ 年龄 >= 18 且名字是 Alice"
fi

# 逻辑或 (OR)
if [[ "$age" -lt 18 || "$name" == "Bob" ]]; then
    echo "条件满足"
else
    echo "条件不满足"
fi

# 逻辑非 (NOT)
if [[ ! "$name" == "Bob" ]]; then
    echo "✓ 名字不是 Bob"
fi

# 复杂逻辑组合
if [[ ( "$age" -ge 18 && "$age" -le 65 ) && "$name" != "" ]]; then
    echo "✓ 工作年龄段且有名字"
fi
```

### 5️⃣ case 语句

```bash
#!/bin/bash

# 基本 case 语句
fruit="apple"

case "$fruit" in
    apple)
        echo "这是苹果"
        ;;
    banana)
        echo "这是香蕉"
        ;;
    orange|lemon)
        echo "这是柑橘类水果"
        ;;
    *)
        echo "未知水果"
        ;;
esac

# 使用模式匹配
filename="test.tar.gz"

case "$filename" in
    *.txt)
        echo "文本文件"
        ;;
    *.tar.gz|*.tgz)
        echo "压缩包"
        ;;
    *.sh)
        echo "Shell 脚本"
        ;;
    *)
        echo "其他类型"
        ;;
esac

# 处理命令行参数
action="$1"

case "$action" in
    start)
        echo "启动服务..."
        ;;
    stop)
        echo "停止服务..."
        ;;
    restart)
        echo "重启服务..."
        ;;
    status)
        echo "查看状态..."
        ;;
    *)
        echo "用法: $0 {start|stop|restart|status}"
        exit 1
        ;;
esac
```

## 🎨 实战案例

### 案例1: 参数验证脚本

```bash
#!/bin/bash

# 检查参数数量
if [[ $# -eq 0 ]]; then
    echo "错误: 需要至少一个参数"
    echo "用法: $0 <文件名>"
    exit 1
fi

filename="$1"

# 验证文件存在
if [[ ! -e "$filename" ]]; then
    echo "错误: 文件 '$filename' 不存在"
    exit 1
fi

# 验证是否为普通文件
if [[ ! -f "$filename" ]]; then
    echo "错误: '$filename' 不是普通文件"
    exit 1
fi

# 验证文件可读
if [[ ! -r "$filename" ]]; then
    echo "错误: 文件 '$filename' 不可读"
    exit 1
fi

echo "✓ 文件验证通过: $filename"
```

### 案例2: 系统检测脚本

```bash
#!/bin/bash

# 检测操作系统
os_type=$(uname -s)

case "$os_type" in
    Linux)
        echo "检测到 Linux 系统"
        
        # 检测发行版
        if [[ -f /etc/os-release ]]; then
            . /etc/os-release
            echo "发行版: $NAME"
        fi
        ;;
    Darwin)
        echo "检测到 macOS 系统"
        echo "版本: $(sw_vers -productVersion)"
        ;;
    MINGW*|MSYS*|CYGWIN*)
        echo "检测到 Windows 系统（Git Bash/MSYS）"
        ;;
    *)
        echo "未知操作系统: $os_type"
        ;;
esac

# 检测 Bash 版本
bash_version="${BASH_VERSION%%.*}"

if (( bash_version >= 4 )); then
    echo "✓ Bash 版本 >= 4.0"
else
    echo "⚠️  Bash 版本过旧，建议升级到 4.0+"
fi
```

### 案例3: 配置检查脚本

```bash
#!/bin/bash

config_file="config.ini"
errors=0

# 检查配置文件
if [[ ! -f "$config_file" ]]; then
    echo "❌ 配置文件不存在: $config_file"
    ((errors++))
fi

# 检查必需的环境变量
required_vars=("DB_HOST" "DB_USER" "DB_PASS")

for var in "${required_vars[@]}"; do
    if [[ -z "${!var}" ]]; then
        echo "❌ 环境变量未设置: $var"
        ((errors++))
    fi
done

# 检查依赖命令
required_commands=("git" "docker" "npm")

for cmd in "${required_commands[@]}"; do
    if ! command -v "$cmd" &> /dev/null; then
        echo "❌ 命令不存在: $cmd"
        ((errors++))
    fi
done

# 总结
if (( errors == 0 )); then
    echo "✓ 所有检查通过"
    exit 0
else
    echo "❌ 发现 $errors 个错误"
    exit 1
fi
```

### 案例4: 智能备份脚本

```bash
#!/bin/bash

source_dir="$1"
backup_dir="$2"
max_age_days=7

# 参数检查
if [[ $# -ne 2 ]]; then
    echo "用法: $0 <源目录> <备份目录>"
    exit 1
fi

# 目录存在性检查
if [[ ! -d "$source_dir" ]]; then
    echo "错误: 源目录不存在: $source_dir"
    exit 1
fi

# 创建备份目录（如果不存在）
if [[ ! -d "$backup_dir" ]]; then
    mkdir -p "$backup_dir" || {
        echo "错误: 无法创建备份目录"
        exit 1
    }
fi

# 生成备份文件名
timestamp=$(date +%Y%m%d_%H%M%S)
backup_file="$backup_dir/backup_${timestamp}.tar.gz"

# 执行备份
echo "开始备份: $source_dir -> $backup_file"
tar -czf "$backup_file" -C "$(dirname "$source_dir")" "$(basename "$source_dir")"

if [[ $? -eq 0 ]]; then
    echo "✓ 备份成功"
else
    echo "❌ 备份失败"
    exit 1
fi

# 清理旧备份
echo "清理超过 $max_age_days 天的旧备份..."
find "$backup_dir" -name "backup_*.tar.gz" -type f -mtime +$max_age_days -delete

echo "✓ 备份任务完成"
```

## 🎯 常用技巧

### 1. 短路求值

```bash
# 命令成功时执行
[[ -f file.txt ]] && echo "文件存在"

# 命令失败时执行
[[ -f file.txt ]] || echo "文件不存在"

# 组合使用
[[ -f file.txt ]] && echo "存在" || echo "不存在"

# 实际应用
command -v git &> /dev/null || {
    echo "Git 未安装"
    exit 1
}
```

### 2. 三元表达式模拟

```bash
# 使用短路求值模拟三元表达式
result=$( [[ $age -ge 18 ]] && echo "成年" || echo "未成年" )

# 使用 if 语句
if [[ $age -ge 18 ]]; then
    result="成年"
else
    result="未成年"
fi
```

### 3. 多条件判断优化

```bash
# ❌ 不好：重复代码
if [[ "$1" == "start" ]]; then
    action="start"
elif [[ "$1" == "stop" ]]; then
    action="stop"
elif [[ "$1" == "restart" ]]; then
    action="restart"
fi

# ✅ 好：使用 case
case "$1" in
    start|stop|restart)
        action="$1"
        ;;
    *)
        echo "无效操作"
        exit 1
        ;;
esac
```

## 📊 常用测试操作符速查表

### 字符串操作符

| 操作符 | 说明 | 示例 |
|--------|------|------|
| `==` | 字符串相等 | `[[ "$a" == "$b" ]]` |
| `!=` | 字符串不等 | `[[ "$a" != "$b" ]]` |
| `<` | 字符串小于（字典序） | `[[ "$a" < "$b" ]]` |
| `>` | 字符串大于（字典序） | `[[ "$a" > "$b" ]]` |
| `-z` | 字符串为空 | `[[ -z "$str" ]]` |
| `-n` | 字符串不为空 | `[[ -n "$str" ]]` |
| `=~` | 正则匹配 | `[[ "$str" =~ ^[0-9]+$ ]]` |

### 数字操作符

| 操作符 | 说明 | 示例 |
|--------|------|------|
| `-eq` | 等于 | `[[ $a -eq $b ]]` |
| `-ne` | 不等于 | `[[ $a -ne $b ]]` |
| `-lt` | 小于 | `[[ $a -lt $b ]]` |
| `-le` | 小于等于 | `[[ $a -le $b ]]` |
| `-gt` | 大于 | `[[ $a -gt $b ]]` |
| `-ge` | 大于等于 | `[[ $a -ge $b ]]` |

### 文件操作符

| 操作符 | 说明 | 示例 |
|--------|------|------|
| `-e` | 存在 | `[[ -e "$file" ]]` |
| `-f` | 是普通文件 | `[[ -f "$file" ]]` |
| `-d` | 是目录 | `[[ -d "$dir" ]]` |
| `-L` | 是符号链接 | `[[ -L "$link" ]]` |
| `-r` | 可读 | `[[ -r "$file" ]]` |
| `-w` | 可写 | `[[ -w "$file" ]]` |
| `-x` | 可执行 | `[[ -x "$file" ]]` |
| `-s` | 非空文件 | `[[ -s "$file" ]]` |
| `-nt` | 比...新 | `[[ "$f1" -nt "$f2" ]]` |
| `-ot` | 比...旧 | `[[ "$f1" -ot "$f2" ]]` |

## ✅ 最佳实践

1. **始终使用 `[[ ]]`**（而非 `[ ]`）在 Bash 中
2. **使用 `(( ))` 进行数字比较**，更简洁
3. **为变量加双引号**（虽然 `[[ ]]` 不强制要求）
4. **复杂逻辑用 case 代替多个 if**
5. **利用短路求值简化代码**

## 🎓 练习题

### 练习1: 数字范围判断

编写脚本判断一个数字是否在 1-100 范围内。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

number=$1

if [[ ! "$number" =~ ^[0-9]+$ ]]; then
    echo "错误: 不是有效数字"
    exit 1
fi

if (( number >= 1 && number <= 100 )); then
    echo "✓ 数字在范围内"
else
    echo "✗ 数字超出范围"
fi
```
</details>

### 练习2: 文件类型检测

编写脚本检测文件类型（文本/图片/视频/其他）。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

file="$1"

if [[ ! -e "$file" ]]; then
    echo "文件不存在"
    exit 1
fi

case "$file" in
    *.txt|*.md|*.log)
        echo "文本文件"
        ;;
    *.jpg|*.png|*.gif|*.bmp)
        echo "图片文件"
        ;;
    *.mp4|*.avi|*.mov|*.mkv)
        echo "视频文件"
        ;;
    *.mp3|*.wav|*.flac)
        echo "音频文件"
        ;;
    *)
        echo "其他类型"
        ;;
esac
```
</details>

### 练习3: 密码强度检测

编写脚本检测密码强度（长度、大小写、数字、特殊字符）。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

password="$1"
score=0

# 检查长度
if [[ ${#password} -ge 8 ]]; then
    ((score++))
fi

# 检查小写字母
if [[ "$password" =~ [a-z] ]]; then
    ((score++))
fi

# 检查大写字母
if [[ "$password" =~ [A-Z] ]]; then
    ((score++))
fi

# 检查数字
if [[ "$password" =~ [0-9] ]]; then
    ((score++))
fi

# 检查特殊字符
if [[ "$password" =~ [^a-zA-Z0-9] ]]; then
    ((score++))
fi

# 评估强度
if (( score <= 2 )); then
    echo "弱密码 (得分: $score/5)"
elif (( score <= 3 )); then
    echo "中等密码 (得分: $score/5)"
else
    echo "强密码 (得分: $score/5)"
fi
```
</details>

## 🔗 相关资源

- [Bash 条件表达式官方文档](https://www.gnu.org/software/bash/manual/html_node/Bash-Conditional-Expressions.html)
- [Test 命令详解](https://www.gnu.org/software/bash/manual/html_node/Bourne-Shell-Builtins.html#index-test)
- [ShellCheck: 条件判断检查规则](https://github.com/koalaman/shellcheck/wiki)

## 📝 下一步

继续学习: [04 - 字符串替换](./04_string_replace.md)

---

[← 返回目录](../README.md) | [上一篇: 字符串基础](./02_strings_basic.md) | [下一篇: 字符串替换 →](./04_string_replace.md)
