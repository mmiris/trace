#!/usr/bin/env bash
#
# 字符串处理实战练习
# 练习使用纯 Bash 进行各种字符串操作
#

set -euo pipefail

echo "=========================================="
echo "  字符串处理实战练习"
echo "=========================================="
echo

# ==========================================
# 练习1: URL 解析
# ==========================================
echo "练习1: URL 解析"
echo "----------------------------------------"

parse_url() {
    local url=$1
    
    # 提取协议
    local protocol="${url%%://*}"
    echo "协议: $protocol"
    
    # 删除协议部分
    local no_protocol="${url#*://}"
    
    # 提取域名和端口
    local domain_port="${no_protocol%%/*}"
    
    # 提取域名
    local domain="${domain_port%%:*}"
    echo "域名: $domain"
    
    # 提取端口（如果有）
    if [[ "$domain_port" == *:* ]]; then
        local port="${domain_port##*:}"
        echo "端口: $port"
    else
        echo "端口: (默认)"
    fi
    
    # 提取路径
    if [[ "$no_protocol" == */* ]]; then
        local path="/${no_protocol#*/}"
        path="${path%%\?*}"
        path="${path%%#*}"
        echo "路径: $path"
    else
        echo "路径: /"
    fi
    
    # 提取查询参数
    if [[ "$url" == *\?* ]]; then
        local query="${url#*\?}"
        query="${query%%#*}"
        echo "查询: $query"
    fi
}

parse_url "https://example.com:8080/path/to/page?q=test#section"
echo

# ==========================================
# 练习2: 日志解析
# ==========================================
echo "练习2: 日志解析"
echo "----------------------------------------"

parse_log_line() {
    local line=$1
    
    # 示例日志: [2023-12-01 10:30:00] [ERROR] [Database] Connection timeout
    local pattern='^\[([^\]]+)\] \[([^\]]+)\] \[([^\]]+)\] (.+)$'
    
    if [[ "$line" =~ $pattern ]]; then
        echo "时间: ${BASH_REMATCH[1]}"
        echo "级别: ${BASH_REMATCH[2]}"
        echo "组件: ${BASH_REMATCH[3]}"
        echo "消息: ${BASH_REMATCH[4]}"
        return 0
    fi
    
    echo "无法解析的日志行"
    return 1
}

parse_log_line "[2023-12-01 10:30:00] [ERROR] [Database] Connection timeout"
echo

# ==========================================
# 练习3: 文件路径处理
# ==========================================
echo "练习3: 文件路径处理"
echo "----------------------------------------"

process_filepath() {
    local filepath=$1
    
    # 提取文件名
    local filename="${filepath##*/}"
    echo "文件名: $filename"
    
    # 提取目录
    local dirname="${filepath%/*}"
    echo "目录: $dirname"
    
    # 提取扩展名
    local extension="${filename##*.}"
    echo "扩展名: $extension"
    
    # 提取不带扩展名的文件名
    local basename="${filename%.*}"
    echo "基础名: $basename"
}

process_filepath "/home/user/documents/report.pdf"
echo

# ==========================================
# 练习4: 字符串清理
# ==========================================
echo "练习4: 字符串清理"
echo "----------------------------------------"

clean_string() {
    local text=$1
    
    # 删除前后空格
    text="${text#"${text%%[![:space:]]*}"}"
    text="${text%"${text##*[![:space:]]}"}"
    
    # 压缩多个空格为一个
    while [[ "$text" == *"  "* ]]; do
        text="${text//  / }"
    done
    
    # 删除特殊字符
    text="${text//[^a-zA-Z0-9 ]/_}"
    
    echo "清理后: $text"
}

clean_string "  Hello   World!!!  "
echo

# ==========================================
# 练习5: 版本号比较
# ==========================================
echo "练习5: 版本号比较"
echo "----------------------------------------"

version_compare() {
    local v1=$1
    local v2=$2
    
    # 删除 v 前缀
    v1="${v1#v}"
    v2="${v2#v}"
    
    # 分割版本号
    IFS='.' read -ra ver1 <<< "$v1"
    IFS='.' read -ra ver2 <<< "$v2"
    
    # 比较每个部分
    for i in 0 1 2; do
        local n1=${ver1[i]:-0}
        local n2=${ver2[i]:-0}
        
        if (( n1 > n2 )); then
            echo "$1 > $2"
            return 0
        elif (( n1 < n2 )); then
            echo "$1 < $2"
            return 0
        fi
    done
    
    echo "$1 == $2"
}

version_compare "v1.2.3" "v1.2.4"
version_compare "v2.0.0" "v1.9.9"
echo

# ==========================================
# 练习6: CSV 字段提取
# ==========================================
echo "练习6: CSV 字段提取"
echo "----------------------------------------"

parse_csv() {
    local csv_data='Name,Age,City
Alice,25,Beijing
Bob,30,Shanghai
Charlie,35,Guangzhou'
    
    local line_num=0
    while IFS=',' read -ra fields; do
        ((line_num++))
        
        # 跳过表头
        [[ $line_num -eq 1 ]] && continue
        
        echo "姓名: ${fields[0]}, 年龄: ${fields[1]}, 城市: ${fields[2]}"
    done <<< "$csv_data"
}

parse_csv
echo

# ==========================================
# 练习7: 邮箱地址脱敏
# ==========================================
echo "练习7: 邮箱地址脱敏"
echo "----------------------------------------"

mask_email() {
    local email=$1
    
    if [[ "$email" =~ ^([^@]+)@(.+)$ ]]; then
        local user="${BASH_REMATCH[1]}"
        local domain="${BASH_REMATCH[2]}"
        
        # 只显示第一个字符
        local masked_user="${user:0:1}***"
        
        echo "${masked_user}@${domain}"
    else
        echo "无效的邮箱地址"
    fi
}

mask_email "john.doe@example.com"
mask_email "alice@company.org"
echo

# ==========================================
# 练习8: 文件名规范化
# ==========================================
echo "练习8: 文件名规范化"
echo "----------------------------------------"

normalize_filename() {
    local filename=$1
    
    # 转小写
    filename="${filename,,}"
    
    # 空格替换为下划线
    filename="${filename// /_}"
    
    # 删除特殊字符
    filename="${filename//[^a-z0-9._-]/}"
    
    # 删除连续下划线
    while [[ "$filename" == *__* ]]; do
        filename="${filename//__/_}"
    done
    
    # 删除开头和结尾的下划线
    filename="${filename#_}"
    filename="${filename%_}"
    
    echo "$filename"
}

normalize_filename "My Document (Final Version).txt"
normalize_filename "Photo 2023-12-01 @Home.jpg"
echo

echo "=========================================="
echo "  所有练习完成!"
echo "=========================================="
