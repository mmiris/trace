# 📚 Pure Bash Bible 源码学习指南

> 基于 [pure-bash-bible](https://github.com/dylanaraps/pure-bash-bible) 项目的深度学习文档  
> ⭐ GitHub Stars: 36k+ | 适合小白入门 Bash 编程

## 🎯 项目介绍

**pure-bash-bible** 是一个纯 Bash 实现的代码片段集合，展示了如何用 Bash 内建功能完成常见任务，**无需依赖外部命令**（如 `awk`、`sed`、`grep` 等）。

### 为什么选择这个项目？

✅ **适合小白**: 从基础到进阶，循序渐进  
✅ **纯 Bash**: 不依赖外部工具，学习 Bash 核心能力  
✅ **实用性强**: 每个示例都解决实际问题  
✅ **代码简洁**: 易读易懂，注释详细  
✅ **性能优化**: 展示高效的 Bash 编程技巧

## 📖 学习路径（4个阶段）

```mermaid
graph LR
    A[阶段1<br/>基础语法] --> B[阶段2<br/>字符串处理]
    B --> C[阶段3<br/>数组与循环]
    C --> D[阶段4<br/>高级技巧]
    
    style A fill:#e1f5dd
    style B fill:#fff4dd
    style C fill:#ffe1dd
    style D fill:#f0e1ff
```

### 🌱 阶段1：基础语法入门（1-2天）
**目标**: 掌握 Bash 核心语法和变量操作

- 📄 [01_变量与参数展开](./diagrams/01_variables.md) - 变量定义、参数展开、默认值
- 📄 [02_字符串基础](./diagrams/02_strings_basic.md) - 长度、切片、拼接
- 📄 [03_条件判断](./diagrams/03_conditionals.md) - if/case、测试表达式
- 🎯 [快速上手](./guides/quick_start.md) - 30分钟入门教程

### 🔥 阶段2：字符串处理精通（2-3天）
**目标**: 掌握 Bash 强大的字符串处理能力

- 📄 [04_字符串替换](./diagrams/04_string_replace.md) - 替换、删除、大小写转换
- 📄 [05_字符串分割](./diagrams/05_string_split.md) - 分割字符串为数组
- 📄 [06_正则匹配](./diagrams/06_regex.md) - 模式匹配与提取
- 💡 [实战案例](./examples/01_string_practice.sh) - 日志解析、URL 提取

### 🚀 阶段3：数组与循环（2天）
**目标**: 熟练使用数组和循环控制

- 📄 [07_数组操作](./diagrams/07_arrays.md) - 数组增删改查
- 📄 [08_循环控制](./diagrams/08_loops.md) - for/while/until
- 📄 [09_函数编程](./diagrams/09_functions.md) - 函数定义与调用
- 💡 [实战案例](./examples/02_array_practice.sh) - 数据处理、批量操作

### ⚡ 阶段4：高级技巧（2-3天）
**目标**: 掌握进阶技巧和性能优化

- 📄 [10_文件操作](./diagrams/10_file_ops.md) - 纯 Bash 文件处理
- 📄 [11_算术运算](./diagrams/11_arithmetic.md) - 数学计算技巧
- 📄 [12_性能优化](./diagrams/12_performance.md) - 避免子进程、提升速度
- 💡 [实战案例](./examples/03_advanced_practice.sh) - 系统监控脚本

## 🗂️ 文档结构

```
docs/shell/
├── README.md                 # 本文件（学习指南）
├── diagrams/                 # 详细教程（带图表）
│   ├── 01_variables.md      # 变量与参数展开
│   ├── 02_strings_basic.md  # 字符串基础
│   ├── 03_conditionals.md   # 条件判断
│   ├── 04_string_replace.md # 字符串替换
│   ├── 05_string_split.md   # 字符串分割
│   ├── 06_regex.md          # 正则匹配
│   ├── 07_arrays.md         # 数组操作
│   ├── 08_loops.md          # 循环控制
│   ├── 09_functions.md      # 函数编程
│   ├── 10_file_ops.md       # 文件操作
│   ├── 11_arithmetic.md     # 算术运算
│   └── 12_performance.md    # 性能优化
├── guides/                   # 实用指南
│   ├── quick_start.md       # 快速上手（30分钟）
│   ├── source_reading.md    # 源码阅读方法
│   ├── debugging.md         # 调试技巧
│   └── best_practices.md    # 最佳实践
└── examples/                 # 实战案例
    ├── 01_string_practice.sh    # 字符串处理实战
    ├── 02_array_practice.sh     # 数组操作实战
    ├── 03_advanced_practice.sh  # 高级技巧实战
    └── 04_real_world.sh         # 真实项目案例
```

## 🎓 学习建议

### 💡 学习方法

1. **边学边练**: 每学一个知识点，立即在终端测试
2. **对比学习**: 对比外部命令和纯 Bash 实现的区别
3. **记录笔记**: 记录常用技巧和踩坑经验
4. **实战应用**: 用 Bash 改写你日常的脚本

### ⚙️ 环境准备

```bash
# 检查 Bash 版本（建议 4.0+）
bash --version

# 克隆 pure-bash-bible 源码
git clone https://github.com/dylanaraps/pure-bash-bible.git ~/bash-bible
cd ~/bash-bible

# 使用 VS Code 打开（推荐）
code .
```

### 🔧 推荐工具

- **shellcheck**: 静态分析工具，检查脚本错误
- **bash-language-server**: VS Code 插件，提供智能提示
- **explainshell.com**: 在线解释 Shell 命令

安装命令：
```bash
# macOS
brew install shellcheck

# VS Code 插件
code --install-extension mads-hartmann.bash-ide-vscode
code --install-extension timonwong.shellcheck
```

## 📊 核心概念预览

### 参数展开（Parameter Expansion）

这是 Bash 最强大的特性之一，可以替代大部分外部命令：

```bash
string="Hello, World!"

# 获取长度
echo ${#string}          # 13

# 切片
echo ${string:0:5}       # Hello

# 替换
echo ${string/World/Bash}  # Hello, Bash!

# 删除前缀
echo ${string#Hello, }   # World!

# 大小写转换
echo ${string^^}         # HELLO, WORLD!
```

### 数组操作

```bash
# 定义数组
fruits=("apple" "banana" "cherry")

# 访问元素
echo ${fruits[0]}        # apple

# 数组长度
echo ${#fruits[@]}       # 3

# 遍历数组
for fruit in "${fruits[@]}"; do
  echo "$fruit"
done

# 切片
echo ${fruits[@]:1:2}    # banana cherry
```

### 性能对比

```bash
# ❌ 慢：使用外部命令
length=$(echo -n "$string" | wc -c)

# ✅ 快：使用参数展开
length=${#string}

# ❌ 慢：使用 sed 替换
result=$(echo "$string" | sed 's/old/new/g')

# ✅ 快：使用参数展开
result=${string//old/new}
```

**性能提升**: 纯 Bash 实现比外部命令快 **10-100倍**！

## 🎯 学习检查清单

完成本指南后，你应该能够：

- [ ] 熟练使用参数展开进行字符串操作
- [ ] 不依赖 `awk`/`sed` 完成文本处理
- [ ] 高效操作数组和关联数组
- [ ] 编写无外部依赖的 Bash 脚本
- [ ] 理解 Bash 性能优化技巧
- [ ] 独立分析和改进现有 Shell 脚本

## 🚀 快速开始

### 方式1: 跟随教程（推荐新手）

从 [快速上手指南](./guides/quick_start.md) 开始，30分钟入门核心概念。

### 方式2: 按阶段学习（推荐进阶）

按照上面的 4 个阶段，系统学习每个主题。

### 方式3: 源码阅读（推荐高级）

阅读 [源码阅读指南](./guides/source_reading.md)，直接分析 pure-bash-bible 源码。

## 📚 参考资源

- 🔗 [pure-bash-bible 官方仓库](https://github.com/dylanaraps/pure-bash-bible)
- 🔗 [Bash 官方文档](https://www.gnu.org/software/bash/manual/)
- 🔗 [Advanced Bash-Scripting Guide](https://tldp.org/LDP/abs/html/)
- 🔗 [ShellCheck Wiki](https://github.com/koalaman/shellcheck/wiki)

## 🤝 贡献指南

发现文档错误或想要补充内容？

1. Fork 本项目
2. 创建你的分支: `git checkout -b feature/improvement`
3. 提交修改: `git commit -m 'Add some improvement'`
4. 推送到分支: `git push origin feature/improvement`
5. 提交 Pull Request

---

**开始学习**: 👉 [快速上手](./guides/quick_start.md)

**Have fun with Bash! 🎉**
