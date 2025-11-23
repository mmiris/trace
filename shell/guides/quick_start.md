# 快速上手指南

> 30分钟入门 Bash 核心概念

## 🎯 学习目标

通过本指南，你将在 30 分钟内掌握：
- ✅ 变量定义和使用
- ✅ 字符串基本操作
- ✅ 条件判断
- ✅ 循环控制
- ✅ 函数编写

## 🚀 第一步：环境准备（2分钟）

### 检查 Bash 版本

```bash
bash --version
# 推荐版本: 4.0 或更高
```

### 创建练习目录

```bash
mkdir ~/bash-practice
cd ~/bash-practice
```

### 创建第一个脚本

```bash
cat > hello.sh << 'EOF'
#!/bin/bash
echo "Hello, Bash!"
EOF

chmod +x hello.sh
./hello.sh
```

## 📝 第二步：变量操作（5分钟）

### 定义和使用变量

创建 `variables.sh`:

```bash
#!/bin/bash

# 定义变量（注意：等号两边不能有空格）
name="Alice"
age=25
city="New York"

# 使用变量
echo "Name: $name"
echo "Age: $age"
echo "City: $city"

# 字符串拼接
greeting="Hello, ${name}!"
echo "$greeting"

# 获取字符串长度
length=${#name}
echo "Name length: $length"

# 默认值
country=${COUNTRY:-"USA"}
echo "Country: $country"
```

运行测试：

```bash
bash variables.sh
```

**预期输出**：
```
Name: Alice
Age: 25
City: New York
Hello, Alice!
Name length: 5
Country: USA
```

### 💡 关键点

- ✅ 定义变量：`name="value"` （等号两边无空格）
- ✅ 使用变量：`$name` 或 `${name}`
- ✅ 获取长度：`${#name}`
- ✅ 默认值：`${var:-default}`

## ✂️ 第三步：字符串操作（5分钟）

创建 `strings.sh`:

```bash
#!/bin/bash

text="Hello, Bash World!"

# 1. 获取长度
echo "Length: ${#text}"

# 2. 字符串切片
echo "First 5 chars: ${text:0:5}"        # Hello
echo "From position 7: ${text:7}"        # Bash World!
echo "Last 6 chars: ${text: -6}"         # World!

# 3. 字符串替换
echo "Replace Bash with Shell: ${text/Bash/Shell}"

# 4. 大小写转换
echo "Uppercase: ${text^^}"
echo "Lowercase: ${text,,}"

# 5. 删除前缀/后缀
filename="document.pdf"
echo "Remove extension: ${filename%.pdf}"     # document
echo "Get extension: ${filename##*.}"         # pdf

# 6. 路径处理
path="/home/user/documents/file.txt"
echo "Directory: ${path%/*}"      # /home/user/documents
echo "Filename: ${path##*/}"      # file.txt
```

运行测试：

```bash
bash strings.sh
```

### 💡 关键点

| 操作 | 语法 | 示例 |
|------|------|------|
| 长度 | `${#var}` | `${#text}` → 19 |
| 切片 | `${var:start:len}` | `${text:0:5}` → Hello |
| 替换 | `${var/old/new}` | `${text/Bash/Shell}` |
| 大写 | `${var^^}` | `${text^^}` |
| 小写 | `${var,,}` | `${text,,}` |
| 删除后缀 | `${var%pattern}` | `${file%.txt}` |
| 删除前缀 | `${var#pattern}` | `${path##*/}` |

## 🔀 第四步：条件判断（5分钟）

创建 `conditionals.sh`:

```bash
#!/bin/bash

# 1. 数字比较
age=18

if [[ $age -ge 18 ]]; then
  echo "Adult"
else
  echo "Minor"
fi

# 2. 字符串比较
name="Alice"

if [[ "$name" == "Alice" ]]; then
  echo "Hello, Alice!"
fi

# 3. 文件检查
filename="test.txt"

if [[ -f "$filename" ]]; then
  echo "File exists"
else
  echo "File does not exist"
  touch "$filename"
  echo "File created"
fi

# 4. 多条件判断
score=85

if [[ $score -ge 90 ]]; then
  grade="A"
elif [[ $score -ge 80 ]]; then
  grade="B"
elif [[ $score -ge 70 ]]; then
  grade="C"
else
  grade="F"
fi

echo "Score: $score, Grade: $grade"

# 5. case 语句
fruit="apple"

case "$fruit" in
  apple)
    echo "Red or green"
    ;;
  banana)
    echo "Yellow"
    ;;
  orange)
    echo "Orange"
    ;;
  *)
    echo "Unknown fruit"
    ;;
esac
```

运行测试：

```bash
bash conditionals.sh
```

### 💡 常用测试运算符

**数字比较**:
- `-eq`: 等于
- `-ne`: 不等于
- `-gt`: 大于
- `-ge`: 大于等于
- `-lt`: 小于
- `-le`: 小于等于

**字符串比较**:
- `==`: 相等
- `!=`: 不相等
- `-z`: 字符串为空
- `-n`: 字符串非空

**文件测试**:
- `-f`: 文件存在且为普通文件
- `-d`: 目录存在
- `-e`: 文件或目录存在
- `-r`: 可读
- `-w`: 可写
- `-x`: 可执行

## 🔁 第五步：循环控制（5分钟）

创建 `loops.sh`:

```bash
#!/bin/bash

echo "=== 1. For 循环（范围） ==="
for i in {1..5}; do
  echo "Number: $i"
done

echo -e "\n=== 2. For 循环（数组） ==="
fruits=("apple" "banana" "cherry")
for fruit in "${fruits[@]}"; do
  echo "Fruit: $fruit"
done

echo -e "\n=== 3. While 循环 ==="
count=1
while [[ $count -le 5 ]]; do
  echo "Count: $count"
  ((count++))
done

echo -e "\n=== 4. Until 循环 ==="
num=1
until [[ $num -gt 5 ]]; do
  echo "Num: $num"
  ((num++))
done

echo -e "\n=== 5. 遍历文件 ==="
for file in *.sh; do
  echo "Script: $file"
done

echo -e "\n=== 6. C 风格循环 ==="
for ((i=1; i<=5; i++)); do
  echo "i = $i"
done
```

运行测试：

```bash
bash loops.sh
```

### 💡 循环类型对比

| 循环类型 | 用途 | 示例 |
|---------|------|------|
| `for ... in` | 遍历列表 | `for i in 1 2 3` |
| `for {1..5}` | 范围循环 | `for i in {1..10}` |
| `while` | 条件为真时循环 | `while [[ $i -lt 10 ]]` |
| `until` | 条件为假时循环 | `until [[ $i -gt 10 ]]` |
| `for ((;;))` | C 风格循环 | `for ((i=0;i<10;i++))` |

## 🎯 第六步：函数编程（5分钟）

创建 `functions.sh`:

```bash
#!/bin/bash

# 1. 基本函数
greet() {
  echo "Hello, World!"
}

greet

# 2. 带参数的函数
greet_user() {
  local name=$1
  echo "Hello, $name!"
}

greet_user "Alice"

# 3. 返回值（使用 return）
is_even() {
  local num=$1
  if [[ $((num % 2)) -eq 0 ]]; then
    return 0  # 真（成功）
  else
    return 1  # 假（失败）
  fi
}

if is_even 4; then
  echo "4 is even"
fi

# 4. 返回字符串（使用 echo）
get_full_name() {
  local first=$1
  local last=$2
  echo "${first} ${last}"
}

full_name=$(get_full_name "John" "Doe")
echo "Full name: $full_name"

# 5. 实用函数：文件备份
backup_file() {
  local file=$1
  
  if [[ ! -f "$file" ]]; then
    echo "Error: File '$file' not found" >&2
    return 1
  fi
  
  local backup="${file}.bak"
  cp "$file" "$backup"
  echo "Backup created: $backup"
}

# 测试
echo "test content" > test.txt
backup_file "test.txt"
```

运行测试：

```bash
bash functions.sh
```

### 💡 函数关键点

- ✅ 定义函数：`function_name() { ... }`
- ✅ 调用函数：`function_name arg1 arg2`
- ✅ 访问参数：`$1, $2, ..., $@`
- ✅ 局部变量：`local var="value"`
- ✅ 返回状态码：`return 0/1`
- ✅ 返回字符串：`echo "result"`

## 🎓 第七步：综合练习（3分钟）

创建一个实用的系统信息脚本 `sysinfo.sh`:

```bash
#!/bin/bash

# 系统信息收集脚本

# 获取操作系统信息
get_os_info() {
  if [[ -f /etc/os-release ]]; then
    source /etc/os-release
    echo "$NAME $VERSION"
  else
    uname -s
  fi
}

# 获取磁盘使用率
get_disk_usage() {
  df -h / | awk 'NR==2 {print $5}'
}

# 获取内存使用率
get_memory_usage() {
  if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    vm_stat | grep "Pages active" | awk '{print $3}' | sed 's/\.//'
  else
    # Linux
    free | grep Mem | awk '{printf "%.1f%%", $3/$2 * 100.0}'
  fi
}

# 主函数
main() {
  echo "==== System Information ===="
  echo "OS: $(get_os_info)"
  echo "Hostname: $(hostname)"
  echo "User: $USER"
  echo "Home: $HOME"
  echo "Shell: $SHELL"
  echo "Disk Usage: $(get_disk_usage)"
  echo "Date: $(date '+%Y-%m-%d %H:%M:%S')"
  echo "============================"
}

main
```

运行测试：

```bash
bash sysinfo.sh
```

## 📊 学习总结

### ✅ 你已经学会

1. **变量操作**: 定义、使用、默认值
2. **字符串处理**: 长度、切片、替换、大小写
3. **条件判断**: if/elif/else、case、测试运算符
4. **循环控制**: for、while、until
5. **函数编程**: 定义、参数、返回值

### 🎯 下一步建议

1. **深入学习参数展开**: [01_变量与参数展开](../diagrams/01_variables.md)
2. **掌握字符串高级操作**: [04_字符串替换](../diagrams/04_string_replace.md)
3. **学习数组操作**: [07_数组操作](../diagrams/07_arrays.md)
4. **阅读源码**: [源码阅读指南](./source_reading.md)

### 📚 推荐资源

- 🔗 [pure-bash-bible](https://github.com/dylanaraps/pure-bash-bible) - 纯 Bash 实现的代码片段
- 🔗 [Bash 官方手册](https://www.gnu.org/software/bash/manual/)
- 🔗 [ShellCheck](https://www.shellcheck.net/) - 在线脚本检查工具

## 💡 实用技巧

### 调试脚本

```bash
# 显示执行的命令
bash -x script.sh

# 在脚本中启用调试
set -x  # 开启
set +x  # 关闭
```

### 错误处理

```bash
# 遇到错误立即退出
set -e

# 使用未定义变量时报错
set -u

# 管道命令失败时退出
set -o pipefail

# 组合使用
set -euo pipefail
```

### 脚本模板

```bash
#!/bin/bash

# 脚本描述
# 作者: Your Name
# 日期: 2025-01-19

set -euo pipefail

# 全局变量
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"

# 主函数
main() {
  echo "Script started"
  # 你的代码
  echo "Script finished"
}

# 执行主函数
main "$@"
```

---

**恭喜！** 你已经完成了 Bash 快速入门。继续深入学习，成为 Bash 高手！🚀
