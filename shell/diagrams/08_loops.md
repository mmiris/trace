# 08 - 循环控制 (Loops)

## 📚 学习目标

- 掌握 `for`、`while`、`until` 循环
- 理解 `break` 和 `continue` 的使用
- 学会 C 风格循环
- 掌握循环嵌套和控制技巧
- 高效处理数据和文件

## 🎯 核心概念

Bash 提供多种循环结构：
- **for 循环**: 遍历列表或范围
- **while 循环**: 条件为真时执行
- **until 循环**: 条件为假时执行
- **select 循环**: 创建菜单选择

## 📖 详细教程

### 1️⃣ for 循环

#### 1.1 遍历列表

```bash
#!/bin/bash

# 遍历字符串列表
for fruit in apple banana cherry; do
    echo "水果: $fruit"
done

# 遍历数组
fruits=(apple banana cherry)
for fruit in "${fruits[@]}"; do
    echo "水果: $fruit"
done

# 遍历命令输出
for file in $(ls *.txt); do
    echo "文件: $file"
done

# 遍历通配符匹配
for file in *.sh; do
    [[ -f "$file" ]] && echo "脚本: $file"
done
```

#### 1.2 C 风格 for 循环

```bash
#!/bin/bash

# 基本 C 风格循环
for ((i=0; i<5; i++)); do
    echo "数字: $i"
done

# 逆序循环
for ((i=10; i>=0; i--)); do
    echo "$i"
done

# 步长循环
for ((i=0; i<=20; i+=5)); do
    echo "$i"
done

# 多变量循环
for ((i=0, j=10; i<5; i++, j--)); do
    echo "i=$i, j=$j"
done
```

#### 1.3 范围循环

```bash
#!/bin/bash

# Brace expansion（花括号展开）
for i in {1..5}; do
    echo "数字: $i"
done

# 指定步长
for i in {0..20..5}; do
    echo "$i"
done

# 字母范围
for letter in {a..z}; do
    echo "$letter"
done

# 带前缀的数字
for num in {01..10}; do
    echo "文件$num.txt"
done
```

### 2️⃣ while 循环

#### 2.1 基本 while

```bash
#!/bin/bash

# 计数器循环
count=0
while [[ $count -lt 5 ]]; do
    echo "计数: $count"
    ((count++))
done

# 读取文件
while IFS= read -r line; do
    echo "行: $line"
done < file.txt

# 无限循环
while true; do
    echo "按 Ctrl+C 退出"
    sleep 1
done

# 算术条件
i=0
while (( i < 5 )); do
    echo "i = $i"
    ((i++))
done
```

#### 2.2 读取输入

```bash
#!/bin/bash

# 读取用户输入
while read -p "输入名字 (quit 退出): " name; do
    [[ "$name" == "quit" ]] && break
    echo "你好, $name!"
done

# 读取文件字段
while IFS=',' read -r name age city; do
    echo "姓名: $name, 年龄: $age, 城市: $city"
done < data.csv

# 读取命令输出
ls -1 | while read -r filename; do
    echo "处理: $filename"
done
```

### 3️⃣ until 循环

```bash
#!/bin/bash

# until 循环（条件为假时执行）
count=0
until [[ $count -ge 5 ]]; do
    echo "计数: $count"
    ((count++))
done

# 等待文件出现
until [[ -f "ready.txt" ]]; do
    echo "等待文件..."
    sleep 1
done

# 等待服务启动
until curl -s http://localhost:8080 > /dev/null; do
    echo "等待服务启动..."
    sleep 2
done
```

### 4️⃣ 循环控制

#### 4.1 break 和 continue

```bash
#!/bin/bash

# break: 跳出循环
for i in {1..10}; do
    [[ $i -eq 5 ]] && break
    echo "$i"
done
# 输出: 1 2 3 4

# continue: 跳过当前迭代
for i in {1..5}; do
    [[ $i -eq 3 ]] && continue
    echo "$i"
done
# 输出: 1 2 4 5

# 嵌套循环中的 break
for i in {1..3}; do
    for j in {1..3}; do
        [[ $j -eq 2 ]] && break
        echo "i=$i, j=$j"
    done
done

# break n: 跳出 n 层循环
for i in {1..3}; do
    for j in {1..3}; do
        [[ $j -eq 2 ]] && break 2  # 跳出两层循环
        echo "i=$i, j=$j"
    done
done
```

### 5️⃣ select 循环

```bash
#!/bin/bash

# 创建菜单
PS3="请选择操作: "
options=("启动" "停止" "重启" "退出")

select opt in "${options[@]}"; do
    case "$opt" in
        "启动")
            echo "启动服务..."
            ;;
        "停止")
            echo "停止服务..."
            ;;
        "重启")
            echo "重启服务..."
            ;;
        "退出")
            echo "再见!"
            break
            ;;
        *)
            echo "无效选项"
            ;;
    esac
done
```

## 🎨 实战案例

### 案例1: 文件批量重命名

```bash
#!/bin/bash

# 批量重命名文件
count=1
for file in *.jpg; do
    [[ ! -f "$file" ]] && continue
    
    new_name=$(printf "image_%03d.jpg" $count)
    mv "$file" "$new_name"
    echo "重命名: $file -> $new_name"
    
    ((count++))
done
```

### 案例2: 并发下载

```bash
#!/bin/bash

# 并发下载文件
urls=(
    "https://example.com/file1.zip"
    "https://example.com/file2.zip"
    "https://example.com/file3.zip"
)

max_jobs=3
current_jobs=0

for url in "${urls[@]}"; do
    # 等待直到有空闲槽位
    while (( current_jobs >= max_jobs )); do
        wait -n  # 等待任意一个后台任务完成
        ((current_jobs--))
    done
    
    # 启动后台下载
    {
        filename="${url##*/}"
        echo "开始下载: $filename"
        curl -sL "$url" -o "$filename"
        echo "完成下载: $filename"
    } &
    
    ((current_jobs++))
done

# 等待所有任务完成
wait
echo "所有下载完成"
```

### 案例3: 日志监控

```bash
#!/bin/bash

# 监控日志文件
log_file="/var/log/app.log"
error_count=0
max_errors=10

tail -f "$log_file" | while read -r line; do
    # 检测错误
    if [[ "$line" =~ ERROR ]]; then
        ((error_count++))
        echo "发现错误 ($error_count/$max_errors): $line"
        
        # 错误超过阈值
        if (( error_count >= max_errors )); then
            echo "错误数量超过阈值，发送告警..."
            # 发送告警逻辑
            break
        fi
    fi
    
    # 定期重置计数器
    if [[ "$line" =~ "Daily report" ]]; then
        error_count=0
    fi
done
```

### 案例4: 进度条

```bash
#!/bin/bash

# 简单进度条
show_progress() {
    local duration=$1
    local steps=50
    local delay=$(bc <<< "scale=2; $duration / $steps")
    
    for ((i=0; i<=steps; i++)); do
        local percent=$((i * 100 / steps))
        local filled=$((i * 50 / steps))
        local empty=$((50 - filled))
        
        printf "\r["
        printf "%${filled}s" | tr ' ' '='
        printf "%${empty}s" | tr ' ' ' '
        printf "] %3d%%" $percent
        
        sleep "$delay"
    done
    
    echo
}

echo "处理中..."
show_progress 5
echo "完成!"
```

### 案例5: 批量图片处理

```bash
#!/bin/bash

# 批量调整图片大小
resize_images() {
    local width=$1
    local input_dir=$2
    local output_dir=$3
    
    mkdir -p "$output_dir"
    
    local count=0
    local total=$(ls -1 "$input_dir"/*.{jpg,png} 2>/dev/null | wc -l)
    
    for image in "$input_dir"/*.{jpg,png}; do
        [[ ! -f "$image" ]] && continue
        
        ((count++))
        local filename="${image##*/}"
        local output="$output_dir/$filename"
        
        echo -ne "\r处理中: $count/$total"
        
        # 使用 ImageMagick 调整大小（如果可用）
        if command -v convert &> /dev/null; then
            convert "$image" -resize "${width}x" "$output"
        else
            cp "$image" "$output"
        fi
    done
    
    echo -e "\n完成!"
}

resize_images 800 "input" "output"
```

### 案例6: 系统资源监控

```bash
#!/bin/bash

# 监控系统资源
monitor_system() {
    local interval=2
    local count=0
    local max_count=30
    
    while (( count < max_count )); do
        clear
        echo "=== 系统监控 (${count}/${max_count}) ==="
        echo "时间: $(date)"
        echo
        
        # CPU 使用率
        cpu=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
        echo "CPU: ${cpu}%"
        
        # 内存使用率
        mem=$(free | grep Mem | awk '{printf "%.1f", $3/$2 * 100}')
        echo "内存: ${mem}%"
        
        # 磁盘使用率
        disk=$(df -h / | tail -1 | awk '{print $5}')
        echo "磁盘: $disk"
        
        # 负载
        load=$(uptime | awk -F'load average:' '{print $2}')
        echo "负载:$load"
        
        ((count++))
        sleep $interval
    done
}

monitor_system
```

## 📊 循环类型对比

| 循环类型 | 适用场景 | 性能 |
|---------|---------|------|
| `for item in list` | 遍历列表 | ⭐⭐⭐⭐⭐ |
| `for ((;;))` | 计数循环 | ⭐⭐⭐⭐⭐ |
| `while` | 条件循环 | ⭐⭐⭐⭐ |
| `until` | 等待条件 | ⭐⭐⭐⭐ |
| `select` | 菜单选择 | ⭐⭐⭐ |

## ✅ 最佳实践

1. **避免在循环中使用管道**: 会创建子shell
```bash
# ❌ 不好
ls | while read file; do
    ((count++))
done
echo $count  # 仍然是 0

# ✅ 好
while read file; do
    ((count++))
done < <(ls)
echo $count  # 正确的值
```

2. **使用 C 风格循环处理数字**
3. **使用 `read -r` 防止反斜杠转义**
4. **大数据处理使用 while 读取**
5. **嵌套循环注意性能**
6. **使用 break/continue 优化逻辑**

## 🎓 练习题

### 练习1: 九九乘法表

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

for ((i=1; i<=9; i++)); do
    for ((j=1; j<=i; j++)); do
        printf "%d*%d=%2d " $j $i $((i*j))
    done
    echo
done
```
</details>

### 练习2: 斐波那契数列

生成前 10 个斐波那契数。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

a=0
b=1
count=10

echo -n "$a $b "

for ((i=2; i<count; i++)); do
    c=$((a + b))
    echo -n "$c "
    a=$b
    b=$c
done
echo
```
</details>

### 练习3: 目录树遍历

递归遍历目录并统计文件数量。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

count_files() {
    local dir="$1"
    local count=0
    
    for item in "$dir"/*; do
        if [[ -f "$item" ]]; then
            ((count++))
        elif [[ -d "$item" ]]; then
            ((count += $(count_files "$item")))
        fi
    done
    
    echo $count
}

total=$(count_files ".")
echo "总文件数: $total"
```
</details>

## 🔗 相关资源

- [Bash 循环官方文档](https://www.gnu.org/software/bash/manual/html_node/Looping-Constructs.html)
- [Pure Bash Bible: Loops](https://github.com/dylanaraps/pure-bash-bible#loops)

## 📝 下一步

继续学习: [09 - 函数编程](./09_functions.md)

---

[← 返回目录](../README.md) | [上一篇: 数组操作](./07_arrays.md) | [下一篇: 函数编程 →](./09_functions.md)
