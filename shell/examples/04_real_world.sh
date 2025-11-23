#!/usr/bin/env bash
#
# 真实项目案例 - 系统监控和日志分析工具
# 综合运用 Bash 各种技巧
#

set -euo pipefail

# ========================================
# 全局配置
# ========================================
readonly SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly VERSION="1.0.0"

# 默认配置
LOG_DIR="/tmp/monitor_logs"
REPORT_FILE="${LOG_DIR}/report.txt"
CHECK_INTERVAL=5
MAX_CPU=80
MAX_MEM=80
MAX_DISK=90

# 颜色输出
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly NC='\033[0m'  # No Color

# ========================================
# 日志函数
# ========================================
log_info() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] ${GREEN}[INFO]${NC} $*"
}

log_warn() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] ${YELLOW}[WARN]${NC} $*" >&2
}

log_error() {
    echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] ${RED}[ERROR]${NC} $*" >&2
}

# ========================================
# 系统信息采集
# ========================================

# 获取 CPU 使用率
get_cpu_usage() {
    local usage
    if command -v top &> /dev/null; then
        usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1 2>/dev/null || echo "0")
    else
        usage="0"
    fi
    echo "${usage:-0}"
}

# 获取内存使用率
get_memory_usage() {
    local usage
    if command -v free &> /dev/null; then
        usage=$(free | grep Mem | awk '{printf "%.0f", $3/$2 * 100}' 2>/dev/null || echo "0")
    else
        usage="0"
    fi
    echo "${usage:-0}"
}

# 获取磁盘使用率
get_disk_usage() {
    local path=${1:-/}
    local usage
    usage=$(df -h "$path" 2>/dev/null | tail -1 | awk '{print $5}' | sed 's/%//' || echo "0")
    echo "${usage:-0}"
}

# 获取系统负载
get_load_average() {
    if [[ -f /proc/loadavg ]]; then
        cat /proc/loadavg | awk '{print $1, $2, $3}'
    else
        uptime | awk -F'load average:' '{print $2}' | sed 's/^[[:space:]]*//'
    fi
}

# 获取运行时间
get_uptime() {
    if command -v uptime &> /dev/null; then
        uptime -p 2>/dev/null || uptime | awk -F'up ' '{print $2}' | awk -F',' '{print $1}'
    else
        echo "Unknown"
    fi
}

# ========================================
# 进程监控
# ========================================

# 获取 TOP 进程
get_top_processes() {
    local count=${1:-5}
    
    echo "CPU 占用最高的进程:"
    ps aux --sort=-%cpu | head -n $((count + 1)) | tail -n "$count" | awk '{printf "  %-10s %-6s %5s%%  %s\n", $1, $2, $3, $11}'
    
    echo ""
    echo "内存占用最高的进程:"
    ps aux --sort=-%mem | head -n $((count + 1)) | tail -n "$count" | awk '{printf "  %-10s %-6s %5s%%  %s\n", $1, $2, $4, $11}'
}

# ========================================
# 日志分析
# ========================================

# 分析日志文件
analyze_logs() {
    local log_file=$1
    
    [[ ! -f "$log_file" ]] && {
        log_error "日志文件不存在: $log_file"
        return 1
    }
    
    declare -A log_levels
    local total_lines=0
    
    # 统计不同级别的日志
    while IFS= read -r line; do
        ((total_lines++))
        
        if [[ "$line" =~ \[ERROR\] ]]; then
            ((log_levels[ERROR]++))
        elif [[ "$line" =~ \[WARN\] ]]; then
            ((log_levels[WARN]++))
        elif [[ "$line" =~ \[INFO\] ]]; then
            ((log_levels[INFO]++))
        fi
    done < "$log_file"
    
    # 输出统计
    echo "日志分析 - $log_file"
    echo "总行数: $total_lines"
    echo "统计:"
    for level in "${!log_levels[@]}"; do
        local count=${log_levels[$level]}
        local percentage=$(awk "BEGIN {printf \"%.1f\", ($count/$total_lines)*100}")
        echo "  $level: $count ($percentage%)"
    done
}

# ========================================
# 报告生成
# ========================================

generate_report() {
    local output_file=$1
    
    {
        echo "========================================"
        echo "    系统监控报告"
        echo "    生成时间: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "========================================"
        echo ""
        
        # 系统信息
        echo "## 系统信息"
        echo "主机名: $(hostname)"
        echo "运行时间: $(get_uptime)"
        echo "系统负载: $(get_load_average)"
        echo ""
        
        # 资源使用
        echo "## 资源使用"
        local cpu=$(get_cpu_usage)
        local mem=$(get_memory_usage)
        local disk=$(get_disk_usage /)
        
        printf "CPU:  %3d%% " "$cpu"
        if (( cpu > MAX_CPU )); then
            echo "[警告: 超过阈值 $MAX_CPU%]"
        else
            echo "[正常]"
        fi
        
        printf "内存: %3d%% " "$mem"
        if (( mem > MAX_MEM )); then
            echo "[警告: 超过阈值 $MAX_MEM%]"
        else
            echo "[正常]"
        fi
        
        printf "磁盘: %3d%% " "$disk"
        if (( disk > MAX_DISK )); then
            echo "[警告: 超过阈值 $MAX_DISK%]"
        else
            echo "[正常]"
        fi
        echo ""
        
        # TOP 进程
        echo "## TOP 进程"
        get_top_processes 5
        echo ""
        
        echo "========================================"
        echo "    报告结束"
        echo "========================================"
    } > "$output_file"
    
    log_info "报告已生成: $output_file"
}

# ========================================
# 告警检查
# ========================================

check_alerts() {
    local alerts=()
    
    # 检查 CPU
    local cpu=$(get_cpu_usage)
    if (( cpu > MAX_CPU )); then
        alerts+=("CPU 使用率过高: ${cpu}% (阈值: ${MAX_CPU}%)")
    fi
    
    # 检查内存
    local mem=$(get_memory_usage)
    if (( mem > MAX_MEM )); then
        alerts+=("内存使用率过高: ${mem}% (阈值: ${MAX_MEM}%)")
    fi
    
    # 检查磁盘
    local disk=$(get_disk_usage /)
    if (( disk > MAX_DISK )); then
        alerts+=("磁盘使用率过高: ${disk}% (阈值: ${MAX_DISK}%)")
    fi
    
    # 输出告警
    if (( ${#alerts[@]} > 0 )); then
        log_warn "发现 ${#alerts[@]} 个告警:"
        for alert in "${alerts[@]}"; do
            log_warn "  - $alert"
        done
        return 1
    else
        log_info "所有检查通过"
        return 0
    fi
}

# ========================================
# 主程序
# ========================================

show_usage() {
    cat << EOF
用法: $SCRIPT_NAME [选项]

系统监控和日志分析工具 v$VERSION

选项:
  -i, --interval <秒>    监控间隔（默认: $CHECK_INTERVAL 秒）
  -r, --report <文件>    生成报告到指定文件
  -l, --log-file <文件>  分析指定日志文件
  -c, --check            执行一次检查并退出
  -m, --monitor          持续监控模式
  -h, --help             显示此帮助信息
  -v, --version          显示版本信息

示例:
  $SCRIPT_NAME -c                         # 执行一次检查
  $SCRIPT_NAME -m -i 10                   # 持续监控，间隔 10 秒
  $SCRIPT_NAME -r /tmp/report.txt         # 生成报告
  $SCRIPT_NAME -l /var/log/syslog         # 分析日志

EOF
}

main() {
    local mode=""
    local log_file=""
    
    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -i|--interval)
                CHECK_INTERVAL=$2
                shift 2
                ;;
            -r|--report)
                REPORT_FILE=$2
                mode="report"
                shift 2
                ;;
            -l|--log-file)
                log_file=$2
                mode="analyze"
                shift 2
                ;;
            -c|--check)
                mode="check"
                shift
                ;;
            -m|--monitor)
                mode="monitor"
                shift
                ;;
            -h|--help)
                show_usage
                exit 0
                ;;
            -v|--version)
                echo "$SCRIPT_NAME v$VERSION"
                exit 0
                ;;
            *)
                log_error "未知选项: $1"
                show_usage
                exit 1
                ;;
        esac
    done
    
    # 创建日志目录
    mkdir -p "$LOG_DIR"
    
    # 执行相应模式
    case "$mode" in
        check)
            log_info "执行系统检查..."
            check_alerts
            ;;
        monitor)
            log_info "开始监控（间隔: ${CHECK_INTERVAL}秒，按 Ctrl+C 停止）"
            while true; do
                clear
                echo "系统监控 - $(date '+%Y-%m-%d %H:%M:%S')"
                echo "========================================"
                echo "CPU:    $(get_cpu_usage)%"
                echo "内存:   $(get_memory_usage)%"
                echo "磁盘:   $(get_disk_usage /)%"
                echo "负载:   $(get_load_average)"
                echo "========================================"
                
                check_alerts || true
                
                sleep "$CHECK_INTERVAL"
            done
            ;;
        report)
            log_info "生成系统报告..."
            generate_report "$REPORT_FILE"
            cat "$REPORT_FILE"
            ;;
        analyze)
            log_info "分析日志文件..."
            analyze_logs "$log_file"
            ;;
        *)
            log_info "执行默认检查..."
            check_alerts
            ;;
    esac
}

# ========================================
# 清理和信号处理
# ========================================

cleanup() {
    log_info "清理资源..."
}

handle_sigint() {
    echo ""
    log_info "收到中断信号，退出..."
    cleanup
    exit 130
}

trap cleanup EXIT
trap handle_sigint INT

# ========================================
# 脚本入口
# ========================================

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
