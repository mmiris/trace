# 11 - 算术运算 (Arithmetic)

## 📚 学习目标

- 掌握 Bash 算术运算的各种方法
- 理解整数运算和浮点运算
- 学会位运算和逻辑运算
- 替代 `expr`、`bc` 等外部命令

## 🎯 核心概念

Bash 支持多种算术运算方式：
- `$(( ))` - 算术展开（推荐）
- `(( ))` - 算术求值
- `let` - 算术赋值
- `expr` - 外部命令（避免使用）

## 📖 详细教程

### 1️⃣ 基本运算

#### 1.1 算术展开 `$(( ))`

```bash
#!/bin/bash

# 基本运算
sum=$((3 + 5))          # 8
diff=$((10 - 3))        # 7
product=$((4 * 5))      # 20
quotient=$((20 / 3))    # 6 (整数除法)
remainder=$((20 % 3))   # 2 (取模)

echo "3 + 5 = $sum"
echo "10 - 3 = $diff"
echo "4 × 5 = $product"
echo "20 ÷ 3 = $quotient"
echo "20 % 3 = $remainder"

# 幂运算
power=$((2 ** 8))       # 256
echo "2^8 = $power"

# 变量运算
a=10
b=20
result=$((a + b))
echo "$a + $b = $result"
```

#### 1.2 算术求值 `(( ))`

```bash
#!/bin/bash

# 自增自减
i=0
((i++))           # 后自增
echo $i           # 1

((++i))           # 前自增
echo $i           # 2

((i--))           # 后自减
echo $i           # 1

((--i))           # 前自减
echo $i           # 0

# 复合赋值
x=10
((x += 5))        # x = x + 5
((x -= 3))        # x = x - 3
((x *= 2))        # x = x * 2
((x /= 4))        # x = x / 4
((x %= 3))        # x = x % 3

# 条件判断
if ((x > 5)); then
    echo "x > 5"
fi
```

### 2️⃣ 高级运算

#### 2.1 位运算

```bash
#!/bin/bash

a=12  # 1100
b=10  # 1010

# 位与
and=$((a & b))    # 8 (1000)

# 位或
or=$((a | b))     # 14 (1110)

# 位异或
xor=$((a ^ b))    # 6 (0110)

# 位非
not=$((~a))       # -13

# 左移
left=$((a << 2))  # 48 (110000)

# 右移
right=$((a >> 2)) # 3 (11)

echo "AND: $and"
echo "OR: $or"
echo "XOR: $xor"
echo "NOT: $not"
echo "LEFT: $left"
echo "RIGHT: $right"
```

#### 2.2 逻辑运算

```bash
#!/bin/bash

a=1
b=0

# 逻辑与
result=$((a && b))  # 0

# 逻辑或
result=$((a || b))  # 1

# 逻辑非
result=$((!a))      # 0

# 三元运算符
x=10
result=$((x > 5 ? 100 : 200))  # 100

age=25
status=$((age >= 18 ? 1 : 0))
```

### 3️⃣ 浮点运算

#### 3.1 使用 bc

```bash
#!/bin/bash

# 基本浮点运算
result=$(bc <<< "scale=2; 10 / 3")
echo $result  # 3.33

# 复杂计算
result=$(bc <<< "scale=4; sqrt(2)")
echo $result  # 1.4142

# 多行计算
result=$(bc << EOF
scale=2
a = 10.5
b = 3.2
a + b
EOF
)
echo $result

# 数学函数
pi=$(bc -l <<< "scale=10; 4*a(1)")  # π
echo $pi
```

#### 3.2 使用 awk

```bash
#!/bin/bash

# 简单计算
result=$(awk "BEGIN {print 10/3}")
echo $result  # 3.33333

# 格式化输出
result=$(awk "BEGIN {printf \"%.2f\", 10/3}")
echo $result  # 3.33
```

### 4️⃣ 进制转换

```bash
#!/bin/bash

# 十进制转其他进制
num=255

# 转二进制
binary=$(bc <<< "obase=2; $num")
echo "二进制: $binary"

# 转八进制
octal=$(bc <<< "obase=8; $num")
echo "八进制: $octal"

# 转十六进制
hex=$(bc <<< "obase=16; $num")
echo "十六进制: $hex"

# 其他进制转十进制
binary="11111111"
decimal=$((2#$binary))
echo "二进制 $binary = 十进制 $decimal"

hex="FF"
decimal=$((16#$hex))
echo "十六进制 $hex = 十进制 $decimal"
```

## 🎨 实战案例

### 案例1: 计算器

```bash
#!/bin/bash

calculator() {
    local a=$1
    local op=$2
    local b=$3
    
    case "$op" in
        "+") echo $((a + b)) ;;
        "-") echo $((a - b)) ;;
        "*"|"x") echo $((a * b)) ;;
        "/") 
            if (( b == 0 )); then
                echo "错误: 除数不能为0"
                return 1
            fi
            echo $((a / b))
            ;;
        "%") echo $((a % b)) ;;
        "**"|"^") echo $((a ** b)) ;;
        *)
            echo "错误: 未知运算符 $op"
            return 1
            ;;
    esac
}

# 使用
calculator 10 + 5   # 15
calculator 20 / 4   # 5
calculator 2 ** 8   # 256
```

### 案例2: 单位转换

```bash
#!/bin/bash

# 字节转人类可读
bytes_to_human() {
    local bytes=$1
    local units=("B" "KB" "MB" "GB" "TB")
    local unit=0
    
    while (( bytes > 1024 && unit < 4 )); do
        ((bytes /= 1024))
        ((unit++))
    done
    
    echo "${bytes}${units[unit]}"
}

# 温度转换
celsius_to_fahrenheit() {
    local c=$1
    local f=$(bc <<< "scale=2; $c * 9 / 5 + 32")
    echo "${f}°F"
}

fahrenheit_to_celsius() {
    local f=$1
    local c=$(bc <<< "scale=2; ($f - 32) * 5 / 9")
    echo "${c}°C"
}

# 测试
bytes_to_human 1536           # 1KB
celsius_to_fahrenheit 25      # 77.00°F
fahrenheit_to_celsius 77      # 25.00°C
```

### 案例3: 统计计算

```bash
#!/bin/bash

# 计算平均值
average() {
    local sum=0
    local count=$#
    
    for num in "$@"; do
        ((sum += num))
    done
    
    echo $((sum / count))
}

# 计算中位数
median() {
    local sorted=($(printf '%s\n' "$@" | sort -n))
    local count=${#sorted[@]}
    local mid=$((count / 2))
    
    if (( count % 2 == 0 )); then
        echo $(( (sorted[mid-1] + sorted[mid]) / 2 ))
    else
        echo ${sorted[mid]}
    fi
}

# 测试
numbers=(10 20 30 40 50)
echo "平均值: $(average "${numbers[@]}")"  # 30
echo "中位数: $(median "${numbers[@]}")"   # 30
```

### 案例4: 素数判断

```bash
#!/bin/bash

is_prime() {
    local num=$1
    
    ((num < 2)) && return 1
    ((num == 2)) && return 0
    ((num % 2 == 0)) && return 1
    
    local i=3
    while ((i * i <= num)); do
        ((num % i == 0)) && return 1
        ((i += 2))
    done
    
    return 0
}

# 找出范围内的素数
find_primes() {
    local start=$1
    local end=$2
    
    for ((i=start; i<=end; i++)); do
        is_prime $i && echo $i
    done
}

# 测试
find_primes 1 20
# 输出: 2 3 5 7 11 13 17 19
```

### 案例5: 时间计算

```bash
#!/bin/bash

# 秒转时分秒
seconds_to_hms() {
    local total=$1
    local hours=$((total / 3600))
    local minutes=$(((total % 3600) / 60))
    local seconds=$((total % 60))
    
    printf "%02d:%02d:%02d\n" $hours $minutes $seconds
}

# 时分秒转秒
hms_to_seconds() {
    local h=$1
    local m=$2
    local s=$3
    
    echo $((h * 3600 + m * 60 + s))
}

# 计算时间差
time_diff() {
    local start=$1  # 格式: HH:MM:SS
    local end=$2
    
    IFS=':' read -r h1 m1 s1 <<< "$start"
    IFS=':' read -r h2 m2 s2 <<< "$end"
    
    local start_sec=$(hms_to_seconds $h1 $m1 $s1)
    local end_sec=$(hms_to_seconds $h2 $m2 $s2)
    local diff=$((end_sec - start_sec))
    
    seconds_to_hms $diff
}

# 测试
seconds_to_hms 3665       # 01:01:05
time_diff "10:30:00" "14:45:30"  # 04:15:30
```

## 📊 运算方法对比

| 方法 | 用途 | 性能 | 推荐度 |
|------|------|------|--------|
| `$(( ))` | 整数运算 | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| `(( ))` | 条件判断 | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| `let` | 变量赋值 | ⭐⭐⭐⭐ | ⭐⭐⭐ |
| `bc` | 浮点运算 | ⭐⭐⭐ | ⭐⭐⭐⭐ |
| `expr` | 避免使用 | ⭐ | ⭐ |

## ✅ 最佳实践

1. **使用 `$(( ))` 进行整数运算**
2. **使用 `(( ))` 进行条件判断**
3. **浮点运算用 bc 或 awk**
4. **注意整数除法的截断**
5. **避免使用 expr**
6. **大数计算考虑精度问题**

```bash
# ✅ 推荐
result=$((a + b))

# ❌ 避免
result=$(expr $a + $b)
```

## 🎓 练习题

### 练习1: 计算圆的面积

给定半径，计算圆的面积。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

circle_area() {
    local radius=$1
    local area=$(bc -l <<< "scale=2; 3.14159 * $radius * $radius")
    echo "$area"
}

circle_area 5  # 78.53
```
</details>

### 练习2: 斐波那契数列

计算第 n 个斐波那契数。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

fibonacci() {
    local n=$1
    
    ((n <= 1)) && { echo $n; return; }
    
    local a=0 b=1 c
    for ((i=2; i<=n; i++)); do
        ((c = a + b))
        ((a = b))
        ((b = c))
    done
    
    echo $c
}

fibonacci 10  # 55
```
</details>

## 🔗 相关资源

- [Bash 算术官方文档](https://www.gnu.org/software/bash/manual/html_node/Shell-Arithmetic.html)
- [bc 手册](https://www.gnu.org/software/bc/manual/html_mono/bc.html)

## 📝 下一步

继续学习: [12 - 性能优化](./12_performance.md)

---

[← 返回目录](../README.md) | [上一篇: 文件操作](./10_file_ops.md) | [下一篇: 性能优化 →](./12_performance.md)
