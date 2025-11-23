# 07 - 数组操作 (Arrays)

## 📚 学习目标

- 掌握 Bash 索引数组的创建和操作
- 学会关联数组（字典）的使用
- 理解数组遍历的各种方法
- 掌握数组增删改查操作
- 替代外部命令进行数据处理

## 🎯 核心概念

Bash 支持两种数组类型：
- **索引数组**：使用数字索引（从 0 开始）
- **关联数组**：使用字符串键（类似字典/Map）

### 数组语法速览

```bash
# 索引数组
array=(value1 value2 value3)
echo "${array[0]}"        # 访问元素
echo "${array[@]}"        # 所有元素
echo "${#array[@]}"       # 数组长度

# 关联数组（需要 Bash 4.0+）
declare -A dict
dict[key]="value"
echo "${dict[key]}"       # 访问元素
echo "${!dict[@]}"        # 所有键
```

## 📖 详细教程

### 1️⃣ 索引数组基础

#### 1.1 创建数组

```bash
#!/bin/bash

# 方法1: 直接赋值
fruits=(apple banana cherry)

# 方法2: 逐个赋值
colors[0]="red"
colors[1]="green"
colors[2]="blue"

# 方法3: 从命令输出
files=($(ls))

# 方法4: 读取文件到数组
mapfile -t lines < file.txt

# 方法5: 空数组
empty=()

# 方法6: 指定索引
sparse[0]="first"
sparse[5]="sixth"  # 索引 1-4 不存在
```

#### 1.2 访问数组元素

```bash
#!/bin/bash

fruits=(apple banana cherry date)

# 访问单个元素
echo "${fruits[0]}"      # apple
echo "${fruits[2]}"      # cherry

# 访问最后一个元素
echo "${fruits[-1]}"     # date
echo "${fruits[@]: -1}"  # date

# 访问所有元素
echo "${fruits[@]}"      # apple banana cherry date
echo "${fruits[*]}"      # apple banana cherry date

# 获取数组长度
echo "${#fruits[@]}"     # 4

# 获取元素长度
echo "${#fruits[0]}"     # 5 (apple 的长度)

# 获取索引列表
echo "${!fruits[@]}"     # 0 1 2 3
```

#### 1.3 数组切片

```bash
#!/bin/bash

numbers=(0 1 2 3 4 5 6 7 8 9)

# 从索引 2 开始，取 3 个元素
echo "${numbers[@]:2:3}"    # 2 3 4

# 从索引 5 开始到结尾
echo "${numbers[@]:5}"      # 5 6 7 8 9

# 最后 3 个元素
echo "${numbers[@]: -3}"    # 7 8 9

# 字符串切片（作用于每个元素）
words=(hello world bash)
echo "${words[@]:0:2}"      # hello world
echo "${words[@]::2}"       # hello world
```

### 2️⃣ 数组修改

#### 2.1 添加元素

```bash
#!/bin/bash

fruits=(apple banana)

# 方法1: 追加到末尾
fruits+=(cherry)
echo "${fruits[@]}"         # apple banana cherry

# 方法2: 使用索引
fruits[3]="date"
echo "${fruits[@]}"         # apple banana cherry date

# 方法3: 合并数组
more_fruits=(elderberry fig)
fruits+=("${more_fruits[@]}")
echo "${fruits[@]}"         # apple banana cherry date elderberry fig

# 方法4: 头部插入
fruits=(grape "${fruits[@]}")
echo "${fruits[@]}"         # grape apple banana cherry date elderberry fig
```

#### 2.2 删除元素

```bash
#!/bin/bash

fruits=(apple banana cherry date elderberry)

# 删除指定索引的元素
unset 'fruits[2]'
echo "${fruits[@]}"         # apple banana date elderberry
echo "${!fruits[@]}"        # 0 1 3 4 (索引 2 被删除)

# 删除整个数组
unset fruits

# 删除匹配模式的元素
animals=(cat dog bird cat fish)
animals=("${animals[@]/cat/}")  # 删除所有 cat
# 结果: dog bird fish (会有空元素)

# 正确删除方法
new_animals=()
for animal in "${animals[@]}"; do
    [[ "$animal" != "cat" ]] && new_animals+=("$animal")
done
animals=("${new_animals[@]}")
```

#### 2.3 修改元素

```bash
#!/bin/bash

fruits=(apple banana cherry)

# 直接修改
fruits[1]="blueberry"
echo "${fruits[@]}"         # apple blueberry cherry

# 批量替换（参数展开）
echo "${fruits[@]/apple/apricot}"  # apricot blueberry cherry

# 转大写
echo "${fruits[@]^^}"       # APPLE BLUEBERRY CHERRY

# 转小写
FRUITS=(APPLE BANANA CHERRY)
echo "${FRUITS[@],,}"       # apple banana cherry
```

### 3️⃣ 数组遍历

#### 3.1 遍历元素

```bash
#!/bin/bash

fruits=(apple banana cherry)

# 方法1: for...in 循环
for fruit in "${fruits[@]}"; do
    echo "$fruit"
done

# 方法2: C 风格循环
for ((i=0; i<${#fruits[@]}; i++)); do
    echo "$i: ${fruits[i]}"
done

# 方法3: while 循环（带索引）
i=0
while [[ $i -lt ${#fruits[@]} ]]; do
    echo "$i: ${fruits[i]}"
    ((i++))
done
```

#### 3.2 遍历索引

```bash
#!/bin/bash

fruits=(apple banana cherry)

# 遍历索引
for index in "${!fruits[@]}"; do
    echo "Index $index: ${fruits[index]}"
done

# 稀疏数组
sparse[0]="first"
sparse[5]="sixth"
sparse[10]="eleventh"

for index in "${!sparse[@]}"; do
    echo "Index $index: ${sparse[index]}"
done
# 输出: 0 5 10
```

### 4️⃣ 关联数组

#### 4.1 创建和使用

```bash
#!/bin/bash

# 声明关联数组（必须）
declare -A person

# 赋值
person[name]="Alice"
person[age]=30
person[city]="Beijing"

# 访问
echo "${person[name]}"      # Alice
echo "${person[age]}"       # 30

# 获取所有键
echo "${!person[@]}"        # name age city

# 获取所有值
echo "${person[@]}"         # Alice 30 Beijing

# 数组长度
echo "${#person[@]}"        # 3

# 检查键是否存在
if [[ -v person[name] ]]; then
    echo "name 键存在"
fi
```

#### 4.2 遍历关联数组

```bash
#!/bin/bash

declare -A config
config[host]="localhost"
config[port]=8080
config[debug]="true"

# 遍历键值对
for key in "${!config[@]}"; do
    echo "$key = ${config[$key]}"
done

# 按字母顺序遍历
for key in $(echo "${!config[@]}" | tr ' ' '\n' | sort); do
    echo "$key = ${config[$key]}"
done
```

## 🎨 实战案例

### 案例1: 去重数组

```bash
#!/bin/bash

# 数组去重
unique_array() {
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

# 测试
array=(apple banana apple cherry banana date)
unique=($(unique_array "${array[@]}"))
echo "${unique[@]}"  # apple banana cherry date
```

### 案例2: 数组排序

```bash
#!/bin/bash

# 数组排序（字符串）
sort_array() {
    local sorted=($(printf '%s\n' "$@" | sort))
    echo "${sorted[@]}"
}

# 数字排序
sort_numbers() {
    local sorted=($(printf '%s\n' "$@" | sort -n))
    echo "${sorted[@]}"
}

# 测试
words=(zebra apple mango banana)
sorted=($(sort_array "${words[@]}"))
echo "${sorted[@]}"  # apple banana mango zebra

numbers=(10 5 20 3 15)
sorted=($(sort_numbers "${numbers[@]}"))
echo "${sorted[@]}"  # 3 5 10 15 20
```

### 案例3: 数组统计

```bash
#!/bin/bash

# 统计数组中元素出现次数
count_elements() {
    declare -A counts
    
    for item in "$@"; do
        ((counts[$item]++))
    done
    
    for item in "${!counts[@]}"; do
        echo "$item: ${counts[$item]}"
    done
}

# 测试
fruits=(apple banana apple cherry banana apple)
count_elements "${fruits[@]}"
# 输出:
# apple: 3
# banana: 2
# cherry: 1
```

### 案例4: 数组过滤

```bash
#!/bin/bash

# 过滤数组元素
filter_array() {
    local pattern="$1"
    shift
    local result=()
    
    for item in "$@"; do
        if [[ "$item" =~ $pattern ]]; then
            result+=("$item")
        fi
    done
    
    echo "${result[@]}"
}

# 测试
files=(test.txt readme.md image.png data.txt script.sh)
txt_files=($(filter_array '\.txt$' "${files[@]}"))
echo "${txt_files[@]}"  # test.txt data.txt
```

### 案例5: 数组转JSON

```bash
#!/bin/bash

# 索引数组转 JSON
array_to_json() {
    local json="["
    local first=true
    
    for item in "$@"; do
        if [[ "$first" == "true" ]]; then
            first=false
        else
            json+=","
        fi
        json+="\"$item\""
    done
    
    json+="]"
    echo "$json"
}

# 关联数组转 JSON
declare_assoc_to_json() {
    local -n arr=$1
    local json="{"
    local first=true
    
    for key in "${!arr[@]}"; do
        if [[ "$first" == "true" ]]; then
            first=false
        else
            json+=","
        fi
        json+="\"$key\":\"${arr[$key]}\""
    done
    
    json+="}"
    echo "$json"
}

# 测试
fruits=(apple banana cherry)
echo $(array_to_json "${fruits[@]}")
# 输出: ["apple","banana","cherry"]

declare -A person
person[name]="Alice"
person[age]=30
echo $(declare_assoc_to_json person)
# 输出: {"name":"Alice","age":"30"}
```

### 案例6: 命令行参数解析

```bash
#!/bin/bash

# 解析命令行参数
declare -A options
declare -a arguments

while [[ $# -gt 0 ]]; do
    case "$1" in
        --*=*)
            key="${1#--}"
            key="${key%%=*}"
            value="${1#--*=}"
            options[$key]="$value"
            shift
            ;;
        --*)
            key="${1#--}"
            options[$key]="true"
            shift
            ;;
        *)
            arguments+=("$1")
            shift
            ;;
    esac
done

echo "选项:"
for key in "${!options[@]}"; do
    echo "  --$key = ${options[$key]}"
done

echo "参数:"
for arg in "${arguments[@]}"; do
    echo "  $arg"
done

# 使用示例:
# ./script.sh --host=localhost --port=8080 --debug file1.txt file2.txt
```

## 📊 数组操作速查表

### 基本操作

| 操作 | 语法 |
|------|------|
| 创建 | `arr=(a b c)` |
| 访问元素 | `${arr[0]}` |
| 所有元素 | `${arr[@]}` |
| 数组长度 | `${#arr[@]}` |
| 所有索引 | `${!arr[@]}` |
| 切片 | `${arr[@]:start:length}` |
| 追加 | `arr+=(new)` |
| 删除 | `unset 'arr[i]'` |

### 关联数组

| 操作 | 语法 |
|------|------|
| 声明 | `declare -A dict` |
| 赋值 | `dict[key]=value` |
| 访问 | `${dict[key]}` |
| 所有键 | `${!dict[@]}` |
| 所有值 | `${dict[@]}` |
| 检查键 | `[[ -v dict[key] ]]` |

## ✅ 最佳实践

1. **始终引用数组**: 使用 `"${array[@]}"` 而非 `${array[@]}`
2. **使用 mapfile 读取文件**: 比循环更高效
3. **检查数组是否为空**: `(( ${#arr[@]} == 0 ))`
4. **关联数组需要声明**: 必须使用 `declare -A`
5. **避免在循环中修改数组**: 可能导致意外行为
6. **使用 `[@]` 而非 `[*]`**: 正确处理空格

```bash
# ❌ 错误：会导致空格分割问题
for item in ${array[@]}; do
    echo "$item"
done

# ✅ 正确
for item in "${array[@]}"; do
    echo "$item"
done
```

## 🎓 练习题

### 练习1: 数组反转

反转数组元素顺序。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

reverse_array() {
    local arr=("$@")
    local reversed=()
    
    for ((i=${#arr[@]}-1; i>=0; i--)); do
        reversed+=("${arr[i]}")
    done
    
    echo "${reversed[@]}"
}

arr=(1 2 3 4 5)
reversed=($(reverse_array "${arr[@]}"))
echo "${reversed[@]}"  # 5 4 3 2 1
```
</details>

### 练习2: 查找元素

检查元素是否在数组中。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

in_array() {
    local needle="$1"
    shift
    
    for item in "$@"; do
        [[ "$item" == "$needle" ]] && return 0
    done
    
    return 1
}

fruits=(apple banana cherry)
in_array "banana" "${fruits[@]}" && echo "找到了"
in_array "grape" "${fruits[@]}" || echo "未找到"
```
</details>

### 练习3: 数组求和

计算数字数组的总和和平均值。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

numbers=(10 20 30 40 50)

sum=0
for num in "${numbers[@]}"; do
    ((sum += num))
done

average=$((sum / ${#numbers[@]}))

echo "总和: $sum"
echo "平均值: $average"
```
</details>

## 🔗 相关资源

- [Bash 数组官方文档](https://www.gnu.org/software/bash/manual/html_node/Arrays.html)
- [Pure Bash Bible: Arrays](https://github.com/dylanaraps/pure-bash-bible#arrays)

## 📝 下一步

继续学习: [08 - 循环控制](./08_loops.md)

---

[← 返回目录](../README.md) | [上一篇: 正则匹配](./06_regex.md) | [下一篇: 循环控制 →](./08_loops.md)
