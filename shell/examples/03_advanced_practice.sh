#!/usr/bin/env bash
#
# 高级技巧实战练习
# 练习使用纯 Bash 的高级特性
#

set -euo pipefail

echo "=========================================="
echo "  高级技巧实战练习"
echo "=========================================="
echo

# ==========================================
# 练习1: 递归函数 - 目录树遍历
# ==========================================
echo "练习1: 递归遍历目录"
echo "----------------------------------------"

count_files_recursive() {
    local dir=$1
    local count=0
    
    for item in "$dir"/*; do
        if [[ -f "$item" ]]; then
            ((count++))
        elif [[ -d "$item" ]]; then
            local sub_count
            sub_count=$(count_files_recursive "$item")
            ((count += sub_count))
        fi
    done
    
    echo "$count"
}

echo "当前目录文件数: $(count_files_recursive ".")"
echo

# ==========================================
# 练习2: 缓存优化 - 斐波那契数列
# ==========================================
echo "练习2: 带缓存的斐波那契"
echo "----------------------------------------"

declare -A fib_cache

fibonacci_cached() {
    local n=$1
    
    # 检查缓存
    if [[ -v fib_cache[$n] ]]; then
        echo "${fib_cache[$n]}"
        return
    fi
    
    # 基本情况
    if ((n <= 1)); then
        fib_cache[$n]=$n
        echo "$n"
        return
    fi
    
    # 递归计算并缓存
    local a b result
    a=$(fibonacci_cached $((n-1)))
    b=$(fibonacci_cached $((n-2)))
    result=$((a + b))
    
    fib_cache[$n]=$result
    echo "$result"
}

echo "Fib(10) = $(fibonacci_cached 10)"
echo "Fib(20) = $(fibonacci_cached 20)"
echo "缓存大小: ${#fib_cache[@]}"
echo

# ==========================================
# 练习3: 并发处理
# ==========================================
echo "练习3: 并发任务处理"
echo "----------------------------------------"

parallel_process() {
    local max_jobs=$1
    shift
    local tasks=("$@")
    local jobs=0
    
    for task in "${tasks[@]}"; do
        {
            echo "处理: $task"
            sleep 0.1  # 模拟处理
            echo "完成: $task"
        } &
        
        ((jobs++))
        
        if ((jobs >= max_jobs)); then
            wait -n
            ((jobs--))
        fi
    done
    
    wait
}

tasks=(task1 task2 task3 task4 task5)
echo "并发处理任务 (最大并发数: 2):"
parallel_process 2 "${tasks[@]}"
echo

# ==========================================
# 练习4: 管道和重定向
# ==========================================
echo "练习4: 文件处理管道"
echo "----------------------------------------"

# 创建临时测试文件
cat > /tmp/test_data.txt << 'EOF'
apple
banana
apple
cherry
banana
date
EOF

# 统计并排序
process_file() {
    local file=$1
    declare -A counts
    
    while IFS= read -r line; do
        [[ -z "$line" ]] && continue
        ((counts[$line]++))
    done < "$file"
    
    echo "词频统计:"
    for word in "${!counts[@]}"; do
        echo "  $word: ${counts[$word]}"
    done | sort -t: -k2 -rn
}

process_file /tmp/test_data.txt
rm -f /tmp/test_data.txt
echo

# ==========================================
# 练习5: 错误处理和日志
# ==========================================
echo "练习5: 完整的错误处理"
echo "----------------------------------------"

# 日志函数
log_info() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [INFO] $*" >&2
}

log_error() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [ERROR] $*" >&2
}

# 带错误处理的函数
safe_operation() {
    local file=$1
    
    log_info "开始处理文件: $file"
    
    if [[ ! -f "$file" ]]; then
        log_error "文件不存在: $file"
        return 1
    fi
    
    if [[ ! -r "$file" ]]; then
        log_error "文件不可读: $file"
        return 1
    fi
    
    # 处理文件
    local lines
    lines=$(wc -l < "$file")
    log_info "文件包含 $lines 行"
    
    return 0
}

# 测试
if safe_operation "/etc/hosts"; then
    echo "✓ 操作成功"
else
    echo "✗ 操作失败"
fi
echo

# ==========================================
# 练习6: 性能测试
# ==========================================
echo "练习6: 性能基准测试"
echo "----------------------------------------"

benchmark() {
    local name=$1
    local iterations=$2
    shift 2
    local func=$1
    shift
    
    echo "测试: $name (迭代 $iterations 次)"
    
    local start
    start=$(date +%s%N)
    
    for ((i=0; i<iterations; i++)); do
        "$func" "$@" > /dev/null
    done
    
    local end
    end=$(date +%s%N)
    local duration=$(( (end - start) / 1000000 ))
    
    echo "  总耗时: ${duration}ms"
    echo "  平均: $((duration / iterations))ms"
}

test_string_ops() {
    local text="hello world"
    local result="${text^^}"
}

benchmark "字符串大写转换" 100 test_string_ops
echo

# ==========================================
# 练习7: 配置文件管理
# ==========================================
echo "练习7: 配置文件读写"
echo "----------------------------------------"

declare -A CONFIG

# 读取配置
load_config() {
    local file=$1
    
    [[ ! -f "$file" ]] && return 1
    
    while IFS='=' read -r key value; do
        [[ -z "$key" || "$key" =~ ^# ]] && continue
        
        # 去除引号
        value="${value#\"}"
        value="${value%\"}"
        value="${value#\'}"
        value="${value%\'}"
        
        CONFIG["$key"]="$value"
    done < "$file"
}

# 保存配置
save_config() {
    local file=$1
    
    for key in "${!CONFIG[@]}"; do
        echo "$key=\"${CONFIG[$key]}\""
    done | sort > "$file"
}

# 创建测试配置
cat > /tmp/test_config.ini << 'EOF'
DB_HOST=localhost
DB_PORT=3306
DB_NAME=myapp
EOF

load_config /tmp/test_config.ini

echo "加载的配置:"
for key in "${!CONFIG[@]}"; do
    echo "  $key = ${CONFIG[$key]}"
done

# 修改并保存
CONFIG["DB_PORT"]=5432
CONFIG["NEW_KEY"]="new_value"
save_config /tmp/test_config_new.ini

echo "保存的配置:"
cat /tmp/test_config_new.ini

rm -f /tmp/test_config.ini /tmp/test_config_new.ini
echo

# ==========================================
# 练习8: 信号处理
# ==========================================
echo "练习8: 信号处理和清理"
echo "----------------------------------------"

cleanup() {
    echo "清理资源..."
    rm -f /tmp/temp_file_$$
}

handle_sigint() {
    echo "收到 SIGINT，优雅退出..."
    cleanup
    exit 130
}

trap cleanup EXIT
trap handle_sigint INT

echo "创建临时文件: /tmp/temp_file_$$"
touch /tmp/temp_file_$$
echo "文件将在退出时自动清理"
echo

# ==========================================
# 练习9: 命令行参数解析
# ==========================================
echo "练习9: 参数解析示例"
echo "----------------------------------------"

parse_arguments() {
    declare -gA OPTIONS
    declare -ga ARGUMENTS
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --*=*)
                local key="${1#--}"
                key="${key%%=*}"
                local value="${1#*=}"
                OPTIONS[$key]="$value"
                shift
                ;;
            --*)
                local key="${1#--}"
                OPTIONS[$key]="true"
                shift
                ;;
            -*)
                echo "错误: 未知选项 $1" >&2
                return 1
                ;;
            *)
                ARGUMENTS+=("$1")
                shift
                ;;
        esac
    done
}

# 模拟参数
parse_arguments --verbose --host=localhost --port=8080 file1.txt file2.txt

echo "选项:"
for key in "${!OPTIONS[@]}"; do
    echo "  --$key = ${OPTIONS[$key]}"
done

echo "参数:"
for arg in "${ARGUMENTS[@]}"; do
    echo "  $arg"
done
echo

# ==========================================
# 练习10: 数据序列化
# ==========================================
echo "练习10: 数组转 JSON"
echo "----------------------------------------"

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

assoc_to_json() {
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
echo "数组: ${fruits[*]}"
echo "JSON: $(array_to_json "${fruits[@]}")"

declare -A person
person[name]="Alice"
person[age]=30
person[city]="Beijing"
echo "关联数组 JSON: $(assoc_to_json person)"
echo

echo "=========================================="
echo "  所有高级练习完成!"
echo "=========================================="
