# 06 - 正则匹配 (Regular Expressions)

## 📚 学习目标

- 掌握 Bash 中的正则表达式匹配 `=~`
- 理解 `BASH_REMATCH` 数组的使用
- 学会提取匹配的分组
- 掌握常用的正则模式
- 替代 `grep`、`sed` 的匹配功能

## 🎯 核心概念

Bash 的 `[[ ]]` 支持使用 `=~` 操作符进行正则表达式匹配（ERE - Extended Regular Expression）。

### 基本语法

```bash
if [[ "$string" =~ pattern ]]; then
    echo "匹配成功"
    # 使用 BASH_REMATCH 数组获取捕获组
fi
```

### BASH_REMATCH 数组

| 索引 | 说明 |
|------|------|
| `${BASH_REMATCH[0]}` | 完整匹配 |
| `${BASH_REMATCH[1]}` | 第一个捕获组 |
| `${BASH_REMATCH[2]}` | 第二个捕获组 |
| `${BASH_REMATCH[n]}` | 第 n 个捕获组 |

## 📖 详细教程

### 1️⃣ 基本匹配

#### 1.1 简单模式匹配

```bash
#!/bin/bash

text="Hello World 123"

# 检查是否包含数字
if [[ "$text" =~ [0-9] ]]; then
    echo "✓ 包含数字"
fi

# 检查是否包含字母
if [[ "$text" =~ [a-zA-Z] ]]; then
    echo "✓ 包含字母"
fi

# 检查是否只包含字母和空格
if [[ "$text" =~ ^[a-zA-Z\ ]+$ ]]; then
    echo "只包含字母和空格"
else
    echo "✗ 包含其他字符"
fi
```

#### 1.2 精确匹配

```bash
#!/bin/bash

# 匹配邮箱
email="user@example.com"

if [[ "$email" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
    echo "✓ 有效的邮箱地址"
fi

# 匹配 IP 地址
ip="192.168.1.1"

if [[ "$ip" =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
    echo "✓ IP 地址格式正确"
fi

# 匹配 URL
url="https://github.com/user/repo"

if [[ "$url" =~ ^https?://[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}(/.*)?$ ]]; then
    echo "✓ 有效的 URL"
fi
```

### 2️⃣ 捕获组

#### 2.1 提取单个分组

```bash
#!/bin/bash

# 提取邮箱的用户名和域名
email="john.doe@example.com"

if [[ "$email" =~ ^([^@]+)@([^@]+)$ ]]; then
    username="${BASH_REMATCH[1]}"
    domain="${BASH_REMATCH[2]}"
    
    echo "用户名: $username"
    echo "域名: $domain"
fi

# 输出:
# 用户名: john.doe
# 域名: example.com
```

#### 2.2 提取多个分组

```bash
#!/bin/bash

# 解析日期
date_string="2023-12-25"

if [[ "$date_string" =~ ^([0-9]{4})-([0-9]{2})-([0-9]{2})$ ]]; then
    year="${BASH_REMATCH[1]}"
    month="${BASH_REMATCH[2]}"
    day="${BASH_REMATCH[3]}"
    
    echo "年: $year"
    echo "月: $month"
    echo "日: $day"
fi
```

#### 2.3 嵌套捕获组

```bash
#!/bin/bash

# 解析 URL
url="https://github.com:443/user/repo"

pattern='^(https?)://([^:]+):([0-9]+)/(.+)$'

if [[ "$url" =~ $pattern ]]; then
    protocol="${BASH_REMATCH[1]}"
    host="${BASH_REMATCH[2]}"
    port="${BASH_REMATCH[3]}"
    path="${BASH_REMATCH[4]}"
    
    echo "协议: $protocol"
    echo "主机: $host"
    echo "端口: $port"
    echo "路径: $path"
fi
```

### 3️⃣ 常用正则模式

#### 3.1 验证常见格式

```bash
#!/bin/bash

# 验证函数
validate() {
    local type="$1"
    local value="$2"
    
    case "$type" in
        email)
            [[ "$value" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]
            ;;
        phone)
            # 中国手机号
            [[ "$value" =~ ^1[3-9][0-9]{9}$ ]]
            ;;
        url)
            [[ "$value" =~ ^https?://[a-zA-Z0-9.-]+(\.[a-zA-Z]{2,})?(/.*)?$ ]]
            ;;
        ipv4)
            [[ "$value" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]
            ;;
        date)
            # YYYY-MM-DD
            [[ "$value" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]
            ;;
        time)
            # HH:MM:SS
            [[ "$value" =~ ^[0-9]{2}:[0-9]{2}:[0-9]{2}$ ]]
            ;;
        *)
            return 1
            ;;
    esac
}

# 测试
validate email "user@example.com" && echo "✓ 邮箱有效"
validate phone "13812345678" && echo "✓ 手机号有效"
validate url "https://github.com" && echo "✓ URL 有效"
validate ipv4 "192.168.1.1" && echo "✓ IP 有效"
validate date "2023-12-25" && echo "✓ 日期有效"
validate time "14:30:00" && echo "✓ 时间有效"
```

#### 3.2 密码强度验证

```bash
#!/bin/bash

check_password_strength() {
    local password="$1"
    local score=0
    local feedback=()
    
    # 检查长度
    if [[ ${#password} -ge 8 ]]; then
        ((score++))
    else
        feedback+=("密码长度应至少 8 位")
    fi
    
    # 检查小写字母
    if [[ "$password" =~ [a-z] ]]; then
        ((score++))
    else
        feedback+=("应包含小写字母")
    fi
    
    # 检查大写字母
    if [[ "$password" =~ [A-Z] ]]; then
        ((score++))
    else
        feedback+=("应包含大写字母")
    fi
    
    # 检查数字
    if [[ "$password" =~ [0-9] ]]; then
        ((score++))
    else
        feedback+=("应包含数字")
    fi
    
    # 检查特殊字符
    if [[ "$password" =~ [^a-zA-Z0-9] ]]; then
        ((score++))
    else
        feedback+=("应包含特殊字符")
    fi
    
    # 检查常见弱密码
    local weak_passwords=("password" "123456" "qwerty" "admin")
    local lower_pass="${password,,}"
    
    for weak in "${weak_passwords[@]}"; do
        if [[ "$lower_pass" == *"$weak"* ]]; then
            feedback+=("包含常见弱密码")
            ((score--))
            break
        fi
    done
    
    # 输出结果
    echo "密码强度得分: $score/5"
    
    if (( score <= 2 )); then
        echo "强度: 弱 ❌"
    elif (( score <= 3 )); then
        echo "强度: 中等 ⚠️"
    else
        echo "强度: 强 ✓"
    fi
    
    if (( ${#feedback[@]} > 0 )); then
        echo "改进建议:"
        printf '  - %s\n' "${feedback[@]}"
    fi
}

# 测试
check_password_strength "abc123"
echo "---"
check_password_strength "Password123"
echo "---"
check_password_strength "MyP@ssw0rd!"
```

### 4️⃣ 文本提取

#### 4.1 提取链接

```bash
#!/bin/bash

text='Visit https://github.com and http://example.com for more info'

# 提取所有 URL
while [[ "$text" =~ (https?://[a-zA-Z0-9./?=_-]+) ]]; do
    url="${BASH_REMATCH[1]}"
    echo "找到 URL: $url"
    
    # 从文本中删除已匹配的 URL，继续查找
    text="${text/${BASH_REMATCH[0]}/}"
done
```

#### 4.2 提取邮箱地址

```bash
#!/bin/bash

text='Contact us at support@example.com or sales@example.com'

# 提取所有邮箱
urls=()
temp="$text"

while [[ "$temp" =~ ([a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}) ]]; do
    email="${BASH_REMATCH[1]}"
    urls+=("$email")
    temp="${temp/${BASH_REMATCH[0]}/}"
done

echo "找到 ${#urls[@]} 个邮箱地址:"
printf '  - %s\n' "${urls[@]}"
```

#### 4.3 提取版本号

```bash
#!/bin/bash

# 从字符串中提取版本号
extract_version() {
    local text="$1"
    
    if [[ "$text" =~ v?([0-9]+)\.([0-9]+)\.([0-9]+) ]]; then
        local major="${BASH_REMATCH[1]}"
        local minor="${BASH_REMATCH[2]}"
        local patch="${BASH_REMATCH[3]}"
        
        echo "版本: $major.$minor.$patch"
        echo "主版本: $major"
        echo "次版本: $minor"
        echo "补丁版本: $patch"
        return 0
    fi
    
    return 1
}

# 测试
extract_version "v1.2.3"
echo "---"
extract_version "version 2.5.10"
echo "---"
extract_version "app-3.0.0-beta"
```

## 🎨 实战案例

### 案例1: 日志解析器

```bash
#!/bin/bash

# 解析应用日志
# 格式: [2023-12-25 14:30:00] [ERROR] [UserService] User not found: 12345

parse_log_line() {
    local line="$1"
    
    # 正则模式
    local pattern='^\[([0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2})\] \[([A-Z]+)\] \[([^\]]+)\] (.+)$'
    
    if [[ "$line" =~ $pattern ]]; then
        local timestamp="${BASH_REMATCH[1]}"
        local level="${BASH_REMATCH[2]}"
        local component="${BASH_REMATCH[3]}"
        local message="${BASH_REMATCH[4]}"
        
        echo "时间: $timestamp"
        echo "级别: $level"
        echo "组件: $component"
        echo "消息: $message"
        return 0
    fi
    
    echo "无法解析的日志行"
    return 1
}

# 测试
parse_log_line "[2023-12-25 14:30:00] [ERROR] [UserService] User not found: 12345"
```

### 案例2: Git 提交信息验证

```bash
#!/bin/bash

# 验证 Git 提交信息格式
# 格式: type(scope): subject
# 例如: feat(auth): add login functionality

validate_commit_message() {
    local message="$1"
    
    # 允许的类型
    local types="feat|fix|docs|style|refactor|test|chore|perf"
    
    # 正则模式
    local pattern="^($types)(\([a-z0-9-]+\))?: .{1,50}$"
    
    if [[ "$message" =~ $pattern ]]; then
        local type="${BASH_REMATCH[1]}"
        local scope="${BASH_REMATCH[2]}"
        scope="${scope#(}"
        scope="${scope%)}"
        
        echo "✓ 提交信息格式正确"
        echo "  类型: $type"
        [[ -n "$scope" ]] && echo "  范围: $scope"
        return 0
    fi
    
    echo "❌ 提交信息格式错误"
    echo "正确格式: type(scope): subject"
    echo "类型: $types"
    return 1
}

# 测试
validate_commit_message "feat(auth): add login functionality"
echo "---"
validate_commit_message "fix: resolve memory leak"
echo "---"
validate_commit_message "invalid message"
```

### 案例3: Markdown 链接提取

```bash
#!/bin/bash

# 提取 Markdown 文件中的所有链接
# 格式: [text](url) 或 ![alt](url)

extract_markdown_links() {
    local content="$1"
    local links=()
    
    # 匹配 [text](url) 格式
    while [[ "$content" =~ \[([^\]]+)\]\(([^)]+)\) ]]; do
        local text="${BASH_REMATCH[1]}"
        local url="${BASH_REMATCH[2]}"
        
        links+=("$text|$url")
        content="${content/${BASH_REMATCH[0]}/}"
    done
    
    if (( ${#links[@]} == 0 )); then
        echo "未找到链接"
        return 1
    fi
    
    echo "找到 ${#links[@]} 个链接:"
    for link in "${links[@]}"; do
        IFS='|' read -r text url <<< "$link"
        echo "  [$text] -> $url"
    done
}

# 测试
markdown='
Check out [GitHub](https://github.com) and
read the [documentation](https://docs.github.com).
Also see this ![image](https://example.com/image.png).
'

extract_markdown_links "$markdown"
```

### 案例4: 配置文件验证

```bash
#!/bin/bash

# 验证配置文件格式
# 格式: key=value 或 key="value" 或 key='value'

validate_config_line() {
    local line="$1"
    
    # 跳过空行和注释
    [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && return 0
    
    # 匹配 key=value 格式
    if [[ "$line" =~ ^[[:space:]]*([A-Z_][A-Z0-9_]*)=(.+)$ ]]; then
        local key="${BASH_REMATCH[1]}"
        local value="${BASH_REMATCH[2]}"
        
        # 去除引号
        value="${value#\"}"
        value="${value%\"}"
        value="${value#\'}"
        value="${value%\'}"
        
        echo "✓ $key = $value"
        return 0
    fi
    
    echo "❌ 格式错误: $line"
    return 1
}

# 测试配置
config='
# Database configuration
DB_HOST=localhost
DB_PORT=3306
DB_NAME="myapp"
APP_ENV=production

invalid line here
'

while IFS= read -r line; do
    validate_config_line "$line"
done <<< "$config"
```

### 案例5: HTML 标签清理

```bash
#!/bin/bash

# 从 HTML 中提取纯文本（简单版）

strip_html_tags() {
    local html="$1"
    local text="$html"
    
    # 删除所有 HTML 标签
    while [[ "$text" =~ \<[^>]+\> ]]; do
        text="${text/${BASH_REMATCH[0]}/}"
    done
    
    # 解码 HTML 实体（常见的）
    text="${text//&nbsp;/ }"
    text="${text//&lt;/<}"
    text="${text//&gt;/>}"
    text="${text//&amp;/&}"
    text="${text//&quot;/\"}"
    
    echo "$text"
}

# 测试
html='<p>Hello <strong>World</strong>!</p>
<div>This is a <a href="#">link</a>.</div>'

strip_html_tags "$html"
```

### 案例6: 信用卡号验证

```bash
#!/bin/bash

# 验证信用卡号格式并识别类型

validate_credit_card() {
    local card="$1"
    
    # 删除空格和连字符
    card="${card// /}"
    card="${card//-/}"
    
    # 检查是否只包含数字
    if [[ ! "$card" =~ ^[0-9]+$ ]]; then
        echo "❌ 包含非数字字符"
        return 1
    fi
    
    # 识别卡类型
    local card_type="未知"
    
    if [[ "$card" =~ ^4[0-9]{12}([0-9]{3})?$ ]]; then
        card_type="Visa"
    elif [[ "$card" =~ ^5[1-5][0-9]{14}$ ]]; then
        card_type="MasterCard"
    elif [[ "$card" =~ ^3[47][0-9]{13}$ ]]; then
        card_type="American Express"
    elif [[ "$card" =~ ^6(?:011|5[0-9]{2})[0-9]{12}$ ]]; then
        card_type="Discover"
    fi
    
    echo "卡类型: $card_type"
    echo "卡号长度: ${#card}"
    
    # 简单的 Luhn 算法验证可以在这里添加
    
    return 0
}

# 测试
validate_credit_card "4532 1488 0343 6467"
echo "---"
validate_credit_card "5425-2334-3010-9903"
```

## 🎯 正则速查表

### 字符类

| 模式 | 说明 |
|------|------|
| `.` | 任意单个字符（除换行符） |
| `[abc]` | 匹配 a、b 或 c |
| `[^abc]` | 不匹配 a、b、c |
| `[a-z]` | 匹配 a 到 z |
| `[A-Z]` | 匹配 A 到 Z |
| `[0-9]` | 匹配 0 到 9 |
| `[[:alpha:]]` | 字母字符 |
| `[[:digit:]]` | 数字字符 |
| `[[:alnum:]]` | 字母和数字 |
| `[[:space:]]` | 空白字符 |

### 量词

| 模式 | 说明 |
|------|------|
| `*` | 0 次或多次 |
| `+` | 1 次或多次 |
| `?` | 0 次或 1 次 |
| `{n}` | 恰好 n 次 |
| `{n,}` | 至少 n 次 |
| `{n,m}` | n 到 m 次 |

### 锚点

| 模式 | 说明 |
|------|------|
| `^` | 行首 |
| `$` | 行尾 |
| `\b` | 单词边界 |
| `\B` | 非单词边界 |

### 分组

| 模式 | 说明 |
|------|------|
| `(pattern)` | 捕获组 |
| `(?:pattern)` | 非捕获组（Bash 不支持） |
| `\|` | 或操作 |

## ✅ 最佳实践

1. **使用变量存储正则模式**：提高可读性
2. **注意正则的贪婪性**：使用适当的量词
3. **使用 BASH_REMATCH 立即保存**：避免被覆盖
4. **复杂正则分步处理**：提高可维护性
5. **测试边界情况**：空字符串、特殊字符等
6. **不要在 `[[` 中引用正则变量**：会被当作字符串

```bash
# ❌ 错误：正则被引用
pattern="^[0-9]+$"
[[ "$text" =~ "$pattern" ]]  # 错误！

# ✅ 正确：不引用正则变量
pattern="^[0-9]+$"
[[ "$text" =~ $pattern ]]  # 正确
```

## 🎓 练习题

### 练习1: IPv4 地址验证

编写函数验证 IPv4 地址并检查每个段是否在 0-255 范围内。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

validate_ipv4() {
    local ip="$1"
    
    # 匹配格式
    if [[ ! "$ip" =~ ^([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})$ ]]; then
        echo "❌ 格式错误"
        return 1
    fi
    
    # 检查每个段
    for i in 1 2 3 4; do
        local octet="${BASH_REMATCH[$i]}"
        if (( octet > 255 )); then
            echo "❌ 第 $i 段超出范围: $octet"
            return 1
        fi
    done
    
    echo "✓ 有效的 IPv4 地址"
    return 0
}

validate_ipv4 "192.168.1.1"
validate_ipv4 "256.1.1.1"
```
</details>

### 练习2: URL 解析

从 URL 中提取协议、域名、端口、路径。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

parse_url() {
    local url="$1"
    
    local pattern='^(https?)://([^/:]+)(:([0-9]+))?(/.*)?$'
    
    if [[ "$url" =~ $pattern ]]; then
        echo "协议: ${BASH_REMATCH[1]}"
        echo "域名: ${BASH_REMATCH[2]}"
        echo "端口: ${BASH_REMATCH[4]:-默认}"
        echo "路径: ${BASH_REMATCH[5]:-/}"
    else
        echo "无效的 URL"
    fi
}

parse_url "https://github.com:443/user/repo"
```
</details>

### 练习3: 提取引用的字符串

从文本中提取所有双引号或单引号包围的字符串。

<details>
<summary>点击查看答案</summary>

```bash
#!/bin/bash

extract_quoted_strings() {
    local text="$1"
    local strings=()
    
    # 提取双引号字符串
    while [[ "$text" =~ \"([^\"]+)\" ]]; do
        strings+=("${BASH_REMATCH[1]}")
        text="${text/${BASH_REMATCH[0]}/}"
    done
    
    printf '%s\n' "${strings[@]}"
}

text='He said "Hello" and she replied "Hi there"'
extract_quoted_strings "$text"
```
</details>

## 🔗 相关资源

- [Bash 正则表达式官方文档](https://www.gnu.org/software/bash/manual/html_node/Conditional-Constructs.html)
- [正则表达式在线测试](https://regex101.com/)
- [Pure Bash Bible: Regex](https://github.com/dylanaraps/pure-bash-bible#regex)

## 📝 下一步

继续学习: [07 - 数组操作](./07_arrays.md)

---

[← 返回目录](../README.md) | [上一篇: 字符串分割](./05_string_split.md) | [下一篇: 数组操作 →](./07_arrays.md)
