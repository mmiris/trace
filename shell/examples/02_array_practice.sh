#!/usr/bin/env bash
#
# 数组操作实战练习
# 练习使用纯 Bash 进行各种数组操作
#

set -euo pipefail

echo "=========================================="
echo "  数组操作实战练习"
echo "=========================================="
echo

# ==========================================
# 练习1: 数组去重
# ==========================================
echo "练习1: 数组去重"
echo "----------------------------------------"

array_unique() {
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

original=(apple banana apple cherry banana date cherry)
echo "原数组: ${original[@]}"
unique=($(array_unique "${original[@]}"))
echo "去重后: ${unique[@]}"
echo

# ==========================================
# 练习2: 数组排序
# ==========================================
echo "练习2: 数组排序"
echo "----------------------------------------"

# 字符串排序
sort_strings() {
    local sorted=($(printf '%s\n' "$@" | sort))
    echo "${sorted[@]}"
}

# 数字排序
sort_numbers() {
    local sorted=($(printf '%s\n' "$@" | sort -n))
    echo "${sorted[@]}"
}

words=(zebra apple mango banana)
echo "原数组: ${words[@]}"
sorted=($(sort_strings "${words[@]}"))
echo "排序后: ${sorted[@]}"

numbers=(10 5 20 3 15 8)
echo "原数组: ${numbers[@]}"
sorted=($(sort_numbers "${numbers[@]}"))
echo "排序后: ${sorted[@]}"
echo

# ==========================================
# 练习3: 数组统计
# ==========================================
echo "练习3: 数组统计"
echo "----------------------------------------"

count_elements() {
    declare -A counts
    
    for item in "$@"; do
        ((counts[$item]++))
    done
    
    echo "元素统计:"
    for item in "${!counts[@]}"; do
        echo "  $item: ${counts[$item]}"
    done
}

fruits=(apple banana apple cherry banana apple)
count_elements "${fruits[@]}"
echo

# ==========================================
# 练习4: 数组操作 - 交集和差集
# ==========================================
echo "练习4: 数组交集和差集"
echo "----------------------------------------"

# 交集
array_intersect() {
    local -n arr1=$1
    local -n arr2=$2
    local result=()
    
    for item in "${arr1[@]}"; do
        for other in "${arr2[@]}"; do
            if [[ "$item" == "$other" ]]; then
                result+=("$item")
                break
            fi
        done
    done
    
    echo "${result[@]}"
}

# 差集
array_diff() {
    local -n arr1=$1
    local -n arr2=$2
    local result=()
    
    for item in "${arr1[@]}"; do
        local found=false
        for other in "${arr2[@]}"; do
            if [[ "$item" == "$other" ]]; then
                found=true
                break
            fi
        done
        $found || result+=("$item")
    done
    
    echo "${result[@]}"
}

a=(1 2 3 4 5)
b=(3 4 5 6 7)

echo "数组 A: ${a[@]}"
echo "数组 B: ${b[@]}"
echo "交集: $(array_intersect a b)"
echo "差集 (A-B): $(array_diff a b)"
echo

# ==========================================
# 练习5: 数组过滤
# ==========================================
echo "练习5: 数组过滤"
echo "----------------------------------------"

# 过滤偶数
filter_even() {
    local result=()
    
    for num in "$@"; do
        if (( num % 2 == 0 )); then
            result+=("$num")
        fi
    done
    
    echo "${result[@]}"
}

# 过滤奇数
filter_odd() {
    local result=()
    
    for num in "$@"; do
        if (( num % 2 != 0 )); then
            result+=("$num")
        fi
    done
    
    echo "${result[@]}"
}

numbers=(1 2 3 4 5 6 7 8 9 10)
echo "原数组: ${numbers[@]}"
echo "偶数: $(filter_even "${numbers[@]}")"
echo "奇数: $(filter_odd "${numbers[@]}")"
echo

# ==========================================
# 练习6: 数组映射
# ==========================================
echo "练习6: 数组映射 (转大写)"
echo "----------------------------------------"

map_upper() {
    local result=()
    
    for item in "$@"; do
        result+=("${item^^}")
    done
    
    echo "${result[@]}"
}

words=(hello world bash script)
echo "原数组: ${words[@]}"
upper=($(map_upper "${words[@]}"))
echo "大写: ${upper[@]}"
echo

# ==========================================
# 练习7: 数组折叠 (reduce)
# ==========================================
echo "练习7: 数组求和"
echo "----------------------------------------"

array_sum() {
    local sum=0
    
    for num in "$@"; do
        ((sum += num))
    done
    
    echo "$sum"
}

array_average() {
    local sum=$(array_sum "$@")
    local count=$#
    
    echo $((sum / count))
}

numbers=(10 20 30 40 50)
echo "数组: ${numbers[@]}"
echo "总和: $(array_sum "${numbers[@]}")"
echo "平均: $(array_average "${numbers[@]}")"
echo

# ==========================================
# 练习8: 数组查找
# ==========================================
echo "练习8: 数组查找"
echo "----------------------------------------"

# 查找元素索引
find_index() {
    local needle=$1
    shift
    local array=("$@")
    
    for i in "${!array[@]}"; do
        if [[ "${array[i]}" == "$needle" ]]; then
            echo "$i"
            return 0
        fi
    done
    
    echo "-1"
    return 1
}

# 检查元素是否存在
array_contains() {
    local needle=$1
    shift
    
    for item in "$@"; do
        [[ "$item" == "$needle" ]] && return 0
    done
    
    return 1
}

fruits=(apple banana cherry date)
echo "数组: ${fruits[@]}"
echo "banana 的索引: $(find_index "banana" "${fruits[@]}")"

if array_contains "cherry" "${fruits[@]}"; then
    echo "✓ 包含 cherry"
else
    echo "✗ 不包含 cherry"
fi
echo

# ==========================================
# 练习9: 数组反转
# ==========================================
echo "练习9: 数组反转"
echo "----------------------------------------"

reverse_array() {
    local arr=("$@")
    local reversed=()
    
    for ((i=${#arr[@]}-1; i>=0; i--)); do
        reversed+=("${arr[i]}")
    done
    
    echo "${reversed[@]}"
}

array=(1 2 3 4 5)
echo "原数组: ${array[@]}"
reversed=($(reverse_array "${array[@]}"))
echo "反转后: ${reversed[@]}"
echo

# ==========================================
# 练习10: 关联数组 - 配置管理
# ==========================================
echo "练习10: 关联数组配置管理"
echo "----------------------------------------"

declare -A config

config[db_host]="localhost"
config[db_port]=3306
config[db_name]="myapp"
config[app_debug]="true"

echo "配置项:"
for key in "${!config[@]}"; do
    echo "  $key = ${config[$key]}"
done
echo

# 按键排序显示
echo "排序后的配置:"
for key in $(echo "${!config[@]}" | tr ' ' '\n' | sort); do
    echo "  $key = ${config[$key]}"
done
echo

echo "=========================================="
echo "  所有练习完成!"
echo "=========================================="
