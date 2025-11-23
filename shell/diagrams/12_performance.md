# 12 - 性能优化 (Performance Optimization)

## 📚 学习目标

- 理解 Bash 性能瓶颈
- 掌握避免外部命令的技巧
- 学会减少子进程创建
- 优化循环和字符串操作
- 编写高性能 Bash 脚本

## 🎯 核心原则

**性能优化的黄金法则**:
1. **避免外部命令** - 使用 Bash 内建功能
2. **减少子进程** - 避免管道和命令替换
3. **优化循环** - 减少迭代次数
4. **批量处理** - 一次处理多个项目

## 📖 详细教程

### 1️⃣ 避免外部命令

#### 1.1 字符串操作

```bash
#!/bin/bash

text="Hello World"

# ❌ 慢：使用外部命令
length=$(echo -n "$text" | wc -c)      # ~0.01s
upper=$(echo "$text" | tr '[:lower:]' '[:upper:]')  # ~0.01s

# ✅ 快：使用参数展开
length=${#text}                        # ~0.0001s
upper=${text^^}                        # ~0.0001s

# 性能提升: 100倍+
```

#### 1.2 数字比较

```bash
#!/bin/bash

a=10
b=20

# ❌ 慢：使用 expr
result=$(expr $a \< $b)

# ✅ 快：使用算术运算
((a < b)) && result=1 || result=0
```

#### 1.3 文件读取

```bash
#!/bin/bash

# ❌ 慢：使用 cat
content=$(cat file.txt)

# ✅ 快：使用重定向
content=$(<file.txt)

# 性能提升: 3-5倍
```

### 2️⃣ 减少子进程

#### 2.1 避免管道中的 while

```bash
#!/bin/bash

# ❌ 慢：管道创建子shell
count=0
ls | while read file; do
    ((count++))
done
echo $count  # 仍然是 0！

# ✅ 快：使用进程替换
count=0
while read file; do
    ((count++))
done < <(ls)
echo $count  # 正确的值
```

#### 2.2 批量操作

```bash
#!/bin/bash

# ❌ 慢：循环中调用命令
for file in *.txt; do
    grep "pattern" "$file"
done

# ✅ 快：一次性处理
grep "pattern" *.txt
```

### 3️⃣ 优化循环

#### 3.1 减少迭代

```bash
#!/bin/bash

# ❌ 慢：逐个处理
result=""
for char in {a..z}; do
    result+="$char"
done

# ✅ 快：批量生成
result=$(printf '%s' {a..z})
```

#### 3.2 C 风格循环

```bash
#!/bin/bash

# ❌ 较慢：for...in 循环
for i in $(seq 1 1000); do
    : # 操作
done

# ✅ 快：C 风格循环
for ((i=1; i<=1000; i++)); do
    : # 操作
done
```

### 4️⃣ 字符串优化

#### 4.1 字符串拼接

```bash
#!/bin/bash

# ❌ 慢：循环中拼接字符串
result=""
for i in {1..1000}; do
    result="$result$i"
done

# ✅ 快：使用数组
array=()
for i in {1..1000}; do
    array+=("$i")
done
result="${array[*]}"

# ✅ 更快：使用 printf
result=$(printf '%s' {1..1000})
```

#### 4.2 字符串替换

```bash
#!/bin/bash

text="hello world hello bash"

# ❌ 慢：使用 sed
result=$(echo "$text" | sed 's/hello/hi/g')

# ✅ 快：使用参数展开
result="${text//hello/hi}"

# 性能提升: 10-50倍
```

### 5️⃣ 数组优化

```bash
#!/bin/bash

# ❌ 慢：循环添加元素
array=()
for i in {1..1000}; do
    array=("${array[@]}" "$i")  # 每次重建数组
done

# ✅ 快：使用 +=
array=()
for i in {1..1000}; do
    array+=("$i")  # 追加元素
done

# ✅ 更快：直接初始化
array=({1..1000})
```

## 🎨 实战案例

### 案例1: 快速去重

```bash
#!/bin/bash

# ❌ 慢：使用外部命令
unique_slow() {
    echo "$@" | tr ' ' '\n' | sort -u | tr '\n' ' '
}

# ✅ 快：使用关联数组
unique_fast() {
    declare -A seen
    local result=()
    
    for item in "$@"; do
        [[ -v seen[$item] ]] || {
            seen[$item]=1
            result+=("$item")
        }
    done
    
    echo "${result[@]}"
}

# 测试
array=(1 2 3 2 1 4 3 5)
time unique_slow "${array[@]}"  # ~0.05s
time unique_fast "${array[@]}"  # ~0.001s
```

### 案例2: 快速查找

```bash
#!/bin/bash

# ❌ 慢：循环查找
find_slow() {
    local needle=$1
    shift
    
    for item in "$@"; do
        [[ "$item" == "$needle" ]] && return 0
    done
    return 1
}

# ✅ 快：使用关联数组
declare -A lookup

build_lookup() {
    for item in "$@"; do
        lookup[$item]=1
    done
}

find_fast() {
    [[ -v lookup[$1] ]]
}

# 测试
array=({1..10000})
build_lookup "${array[@]}"

time find_slow 9999 "${array[@]}"  # ~0.1s
time find_fast 9999                # ~0.0001s
```

### 案例3: 大文件处理

```bash
#!/bin/bash

# ❌ 慢：读取整个文件
process_slow() {
    local content=$(<large_file.txt)
    local lines=()
    
    while IFS= read -r line; do
        lines+=("$line")
    done <<< "$content"
    
    echo "${#lines[@]}"
}

# ✅ 快：逐行处理
process_fast() {
    local count=0
    
    while IFS= read -r line; do
        ((count++))
    done < large_file.txt
    
    echo "$count"
}

# ✅ 更快：使用 wc
process_fastest() {
    wc -l < large_file.txt
}
```

### 案例4: 并行处理

```bash
#!/bin/bash

# ❌ 慢：串行处理
process_serial() {
    for file in *.jpg; do
        convert "$file" -resize 800x "${file%.jpg}_thumb.jpg"
    done
}

# ✅ 快：并行处理
process_parallel() {
    local max_jobs=4
    local jobs=0
    
    for file in *.jpg; do
        {
            convert "$file" -resize 800x "${file%.jpg}_thumb.jpg"
        } &
        
        ((jobs++))
        
        if ((jobs >= max_jobs)); then
            wait -n
            ((jobs--))
        fi
    done
    
    wait
}
```

### 案例5: 缓存优化

```bash
#!/bin/bash

# 带缓存的斐波那契
declare -A fib_cache

fibonacci_cached() {
    local n=$1
    
    # 检查缓存
    [[ -v fib_cache[$n] ]] && {
        echo "${fib_cache[$n]}"
        return
    }
    
    # 基本情况
    if ((n <= 1)); then
        fib_cache[$n]=$n
        echo "$n"
        return
    fi
    
    # 递归计算
    local a=$(fibonacci_cached $((n-1)))
    local b=$(fibonacci_cached $((n-2)))
    local result=$((a + b))
    
    fib_cache[$n]=$result
    echo "$result"
}

# 测试
time fibonacci_cached 30  # 快速
```

## 📊 性能对比表

### 字符串操作

| 操作 | 外部命令 | 纯 Bash | 提升 |
|------|----------|---------|------|
| 获取长度 | `echo \| wc -c` | `${#var}` | 100x |
| 替换 | `sed 's///'` | `${var//p/r}` | 50x |
| 大写 | `tr` | `${var^^}` | 100x |
| 切片 | `cut` | `${var:0:5}` | 80x |

### 常见操作

| 操作 | 慢 | 快 | 提升 |
|------|----|----|------|
| 读文件 | `cat` | `$(<file)` | 5x |
| 循环 | `seq` | `{1..n}` | 10x |
| 比较 | `expr` | `(( ))` | 50x |
| 查找 | 循环 | 关联数组 | 1000x |

## ✅ 性能优化清单

### 高优先级

- [ ] 用 `${#var}` 代替 `echo | wc`
- [ ] 用 `${var//old/new}` 代替 `sed`
- [ ] 用 `$(<file)` 代替 `cat`
- [ ] 用 `(( ))` 代替 `expr`
- [ ] 用 `{1..n}` 代替 `seq`

### 中优先级

- [ ] 用 C 风格循环代替 for...in
- [ ] 避免管道中的 while 循环
- [ ] 使用数组批量操作
- [ ] 使用关联数组快速查找
- [ ] 合理使用并行处理

### 低优先级

- [ ] 优化字符串拼接
- [ ] 使用缓存避免重复计算
- [ ] 减少函数调用深度
- [ ] 避免不必要的变量赋值

## 🎯 性能测试

```bash
#!/bin/bash

# 性能测试框架
benchmark() {
    local name=$1
    local iterations=$2
    shift 2
    
    echo "测试: $name"
    
    local start=$(date +%s%N)
    for ((i=0; i<iterations; i++)); do
        "$@" > /dev/null
    done
    local end=$(date +%s%N)
    
    local duration=$(( (end - start) / 1000000 ))
    echo "  耗时: ${duration}ms"
    echo "  每次: $((duration / iterations))ms"
}

# 使用示例
test_function() {
    local text="hello world"
    local result=${text^^}
}

benchmark "大写转换" 1000 test_function
```

## 💡 调试技巧

```bash
#!/bin/bash

# 启用性能分析
set -x  # 显示每个命令
PS4='+ $(date "+%s.%N")\011 '  # 添加时间戳

# 测量命令执行时间
time {
    # 你的代码
}

# 统计函数调用次数
call_count=0
my_function() {
    ((call_count++))
    # 函数逻辑
}
```

## ⚠️ 注意事项

1. **过早优化是万恶之源** - 先保证正确性
2. **测量再优化** - 找到真正的瓶颈
3. **可读性优先** - 除非性能真的很关键
4. **权衡取舍** - 性能 vs 可维护性

## 🎓 练习题

### 练习1: 优化字符串反转

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

# ❌ 慢
reverse_slow() {
    echo "$1" | rev
}

# ✅ 快
reverse_fast() {
    local str=$1
    local result=""
    for ((i=${#str}-1; i>=0; i--)); do
        result+="${str:i:1}"
    done
    echo "$result"
}
```
</details>

### 练习2: 优化数组求和

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

# ✅ 快速求和
sum_fast() {
    local sum=0
    for num in "$@"; do
        ((sum += num))
    done
    echo $sum
}

array=({1..1000})
sum_fast "${array[@]}"
```
</details>

## 🔗 相关资源

- [Bash Performance Tips](https://www.gnu.org/software/bash/manual/html_node/Bash-Features.html)
- [ShellCheck - 性能建议](https://github.com/koalaman/shellcheck)

---

[← 返回目录](../README.md) | [上一篇: 算术运算](./11_arithmetic.md)
