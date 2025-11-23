# 10 - 文件操作 (File Operations)

## 📚 学习目标

- 掌握纯 Bash 文件读写操作
- 学会文件测试和属性获取
- 理解文件描述符的使用
- 替代 `cat`、`head`、`tail` 等外部命令

## 🎯 核心概念

Bash 内建功能可以完成大部分文件操作，无需依赖外部命令。

## 📖 详细教程

### 1️⃣ 文件读取

#### 1.1 逐行读取

```bash
#!/bin/bash

# 方法1: while + read
while IFS= read -r line; do
    echo "$line"
done < file.txt

# 方法2: mapfile/readarray（Bash 4+）
mapfile -t lines < file.txt
for line in "${lines[@]}"; do
    echo "$line"
done

# 方法3: 读取到变量
content=$(<file.txt)
echo "$content"
```

#### 1.2 读取前 N 行

```bash
#!/bin/bash

# 读取前 10 行（不使用 head）
count=0
while IFS= read -r line && (( count < 10 )); do
    echo "$line"
    ((count++))
done < file.txt
```

#### 1.3 读取最后 N 行

```bash
#!/bin/bash

# 读取最后 5 行（使用数组）
mapfile -t lines < file.txt
start=$(( ${#lines[@]} - 5 ))
start=$(( start < 0 ? 0 : start ))

for ((i=start; i<${#lines[@]}; i++)); do
    echo "${lines[i]}"
done
```

### 2️⃣ 文件写入

#### 2.1 基本写入

```bash
#!/bin/bash

# 覆盖写入
echo "内容" > file.txt

# 追加写入
echo "更多内容" >> file.txt

# 写入多行
cat > file.txt << 'EOF'
第一行
第二行
第三行
EOF

# 使用 printf
printf '%s\n' "Line 1" "Line 2" "Line 3" > file.txt
```

#### 2.2 安全写入

```bash
#!/bin/bash

# 原子性写入（先写临时文件）
write_safe() {
    local file=$1
    local content=$2
    local temp="${file}.tmp.$$"
    
    echo "$content" > "$temp" && mv "$temp" "$file"
}

write_safe "config.txt" "新配置内容"
```

### 3️⃣ 文件测试

```bash
#!/bin/bash

file="test.txt"

# 存在性测试
[[ -e "$file" ]] && echo "存在"
[[ -f "$file" ]] && echo "是普通文件"
[[ -d "$file" ]] && echo "是目录"
[[ -L "$file" ]] && echo "是符号链接"
[[ -s "$file" ]] && echo "非空文件"

# 权限测试
[[ -r "$file" ]] && echo "可读"
[[ -w "$file" ]] && echo "可写"
[[ -x "$file" ]] && echo "可执行"

# 比较测试
[[ "$file1" -nt "$file2" ]] && echo "file1 更新"
[[ "$file1" -ot "$file2" ]] && echo "file1 更旧"
```

### 4️⃣ 文件信息

```bash
#!/bin/bash

# 获取文件大小
size=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file")
echo "大小: $size 字节"

# 获取修改时间
mtime=$(stat -f%m "$file" 2>/dev/null || stat -c%Y "$file")
echo "修改时间戳: $mtime"

# 获取文件行数
lines=$(wc -l < "$file")
echo "行数: $lines"

# 获取文件字数
words=$(wc -w < "$file")
echo "字数: $words"
```

### 5️⃣ 文件描述符

```bash
#!/bin/bash

# 打开文件用于读取
exec 3< input.txt
while IFS= read -r line <&3; do
    echo "$line"
done
exec 3<&-  # 关闭文件描述符

# 打开文件用于写入
exec 4> output.txt
echo "内容" >&4
exec 4>&-  # 关闭

# 同时读写
exec 5<> file.txt
read -r first_line <&5
echo "新行" >&5
exec 5<&-
```

## 🎨 实战案例

### 案例1: 日志轮转

```bash
#!/bin/bash

rotate_log() {
    local log_file=$1
    local max_size=$((10 * 1024 * 1024))  # 10MB
    local max_backups=5
    
    [[ ! -f "$log_file" ]] && return
    
    local size=$(stat -c%s "$log_file" 2>/dev/null || stat -f%z "$log_file")
    
    if (( size > max_size )); then
        # 删除最旧的备份
        [[ -f "${log_file}.${max_backups}" ]] && rm "${log_file}.${max_backups}"
        
        # 轮转备份
        for ((i=max_backups-1; i>=1; i--)); do
            [[ -f "${log_file}.$i" ]] && mv "${log_file}.$i" "${log_file}.$((i+1))"
        done
        
        # 轮转当前日志
        mv "$log_file" "${log_file}.1"
        touch "$log_file"
    fi
}

rotate_log "/var/log/app.log"
```

### 案例2: CSV 处理

```bash
#!/bin/bash

# 读取 CSV 并处理
process_csv() {
    local file=$1
    local line_num=0
    
    while IFS=',' read -ra fields; do
        ((line_num++))
        
        # 跳过表头
        [[ $line_num -eq 1 ]] && continue
        
        # 处理每一行
        echo "处理第 $line_num 行: ${fields[0]}"
    done < "$file"
}
```

### 案例3: 配置文件合并

```bash
#!/bin/bash

merge_configs() {
    local default_config=$1
    local user_config=$2
    local output=$3
    
    declare -A config
    
    # 读取默认配置
    while IFS='=' read -r key value; do
        [[ -z "$key" || "$key" =~ ^# ]] && continue
        config["$key"]="$value"
    done < "$default_config"
    
    # 覆盖用户配置
    if [[ -f "$user_config" ]]; then
        while IFS='=' read -r key value; do
            [[ -z "$key" || "$key" =~ ^# ]] && continue
            config["$key"]="$value"
        done < "$user_config"
    fi
    
    # 写入输出
    for key in "${!config[@]}"; do
        echo "$key=${config[$key]}"
    done | sort > "$output"
}
```

## 📊 文件操作对比

| 操作 | 纯 Bash | 外部命令 | 性能 |
|------|---------|----------|------|
| 读取整个文件 | `$(<file)` | `cat file` | 快 3-5x |
| 逐行读取 | `while read` | `cat \| while` | 快 2-3x |
| 获取行数 | 循环计数 | `wc -l` | 慢 |
| 文件测试 | `[[ -f ]]` | `test -f` | 快 10x+ |

## ✅ 最佳实践

1. **使用 `$(<file)` 读取小文件**
2. **大文件用 while read 逐行处理**
3. **使用 mapfile 读取数组**
4. **重定向前检查文件存在**
5. **使用临时文件保证原子性**

## 📝 下一步

继续学习: [11 - 算术运算](./11_arithmetic.md)

---

[← 返回目录](../README.md) | [上一篇: 函数编程](./09_functions.md) | [下一篇: 算术运算 →](./11_arithmetic.md)
