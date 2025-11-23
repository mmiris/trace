#!/usr/bin/env bash
# 案例1：版本文件扫描与统计 - 方法一

# 设置扫描目录，默认当前目录
SCAN_DIR="${1:-.}"
# 设置输出结果文件
OUTPUT_FILE="${2:-scan_result.txt}"

echo "开始扫描目录: $SCAN_DIR"

# 检测操作系统类型
OS_TYPE=$(uname)

# 使用find查找版本文件并统计
find "$SCAN_DIR" -type f \( -name "*.jar" -o -name "*.war" -o -name "*.tar.gz" \) | \
awk -v os="$OS_TYPE" '
BEGIN {
    jar_count = 0
    war_count = 0
    targz_count = 0
    total_count = 0
    jar_size = 0
    war_size = 0
    targz_size = 0
}
{
    filepath = $0
    total_count++
    
    # 根据操作系统选择 stat 命令
    if (os == "Darwin") {
        # macOS
        cmd = "stat -f%z \"" filepath "\" 2>/dev/null"
    } else {
        # Linux
        cmd = "stat -c%s \"" filepath "\" 2>/dev/null"
    }
    
    # 获取文件大小
    cmd | getline size
    close(cmd)
    size = size + 0
    
    # 根据文件扩展名统计
    if (filepath ~ /\.jar$/) {
        jar_count++
        jar_size += size
    } else if (filepath ~ /\.war$/) {
        war_count++
        war_size += size
    } else if (filepath ~ /\.tar\.gz$/) {
        targz_count++
        targz_size += size
    }
}
END {
    total_size = jar_size + war_size + targz_size
    print "扫描完成！结果如下："
    print "======================================"
    printf "JAR文件数量: %d个, 总大小: %.2f MB\n", jar_count, jar_size/1024/1024
    printf "WAR文件数量: %d个, 总大小: %.2f MB\n", war_count, war_size/1024/1024
    printf "TAR.GZ文件数量: %d个, 总大小: %.2f MB\n", targz_count, targz_size/1024/1024
    print "======================================"
    printf "总计: %d个文件, 总大小: %.2f MB\n", total_count, total_size/1024/1024
}' > "$OUTPUT_FILE"

# 显示结果
cat "$OUTPUT_FILE"



# 生成测试数据的命令（可选）
# mkdir -p test_data
# dd if=/dev/zero of=1027_test_data/sample1.jar bs=1M count=5
# dd if=/dev/zero of=1027_test_data/sample2.war bs=1M count=10
# dd if=/dev/zero of=1027_test_data/sample3.tar.gz bs=1M count=15
