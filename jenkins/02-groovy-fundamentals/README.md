# 第二阶段：Groovy 基础

> 从 Python 视角快速掌握 Groovy 语法

## 本阶段目标

- 从 Python 类比快速理解 Groovy 语法
- 掌握 Groovy 的基本数据类型和操作
- 理解闭包 (Closure) 的概念和用法
- 能够在 Jenkins Pipeline 中灵活使用 Groovy

## 学习时长

预计 1-2 周（每天 1-2 小时）

## 课程列表

1. **[Groovy 快速入门](./01-groovy-quickstart.md)**  
   Python vs Groovy 语法对比，基本概念
   
2. **[Groovy 集合操作](./02-collections.md)**  
   List、Map 的使用和常用方法
   
3. **[Groovy 函数和闭包](./03-functions-closures.md)**  
   函数定义、闭包概念、在 Pipeline 中的应用
   
4. **[Groovy 实战练习](./04-groovy-exercises.md)**  
   实际问题和解决方案

## 为什么要学 Groovy？

### Jenkins 脚本式 Pipeline = Groovy 代码

```groovy
// 这是完整的 Groovy 代码，不只是配置！
node {
    def myVar = "Hello"          // Groovy 变量
    def myList = [1, 2, 3]       // Groovy List
    
    myList.each { item ->        // Groovy 闭包
        echo "${myVar} ${item}"  // Groovy 字符串插值
    }
}
```

## Python vs Groovy 快速对照表

| 功能 | Python | Groovy |
|------|--------|--------|
| 变量定义 | `x = 10` | `def x = 10` 或 `x = 10` |
| 字符串 | `f"Hello {name}"` | `"Hello ${name}"` |
| 列表 | `[1, 2, 3]` | `[1, 2, 3]` |
| 字典 | `{'key': 'value'}` | `[key: 'value']` |
| 函数 | `def func(x):` | `def func(x) {` |
| Lambda | `lambda x: x*2` | `{ x -> x*2 }` |
| 循环 | `for item in list:` | `list.each { item ->` |
| 条件 | `if x == 1:` | `if (x == 1) {` |

## 学习路径

```
Python 基础知识
      ↓
理解 Groovy 基本语法
      ↓
掌握集合操作
      ↓
理解闭包概念 ← 关键！
      ↓
在 Jenkins 中实践
      ↓
完成练习
      ↓
进入第三阶段 →
```

## 核心概念

### 1. 动态类型

```groovy
// Groovy 是动态类型，类似 Python
def x = 10        // 整数
x = "hello"       // 可以改变类型
x = [1, 2, 3]     // 也可以是列表
```

### 2. 可选的分号和括号

```groovy
// 分号可选（推荐不用）
def x = 10
def y = 20

// 方法调用括号可选（简单情况）
println "Hello"        // 等同于 println("Hello")
echo "Building..."     // Jenkins 中常见

// 复杂情况需要括号
myFunc(arg1, arg2)
```

### 3. 字符串

```groovy
// 单引号：普通字符串
def str1 = 'Hello'

// 双引号：支持插值
def name = "Jenkins"
def str2 = "Hello ${name}"     // "Hello Jenkins"

// 三引号：多行字符串
def str3 = '''
    Line 1
    Line 2
    Line 3
'''
```

### 4. 闭包 (Closure) ⭐ 重要！

```groovy
// 闭包类似 Python 的 lambda，但更强大
// Python: lambda x: x * 2
// Groovy:
def closure = { x -> x * 2 }
println closure(5)  // 输出 10

// Jenkins 中到处都是闭包
node {              // node 接受一个闭包
    stage('Build') {    // stage 接受一个闭包
        echo 'Building...'
    }
}
```

## 实践：在 Jenkins 中运行 Groovy

### 方法 1：Pipeline Script

创建 Pipeline Job，直接写 Groovy 代码：

```groovy
node {
    stage('Groovy Basics') {
        // 变量
        def name = "Jenkins"
        def version = 2.4
        echo "Name: ${name}, Version: ${version}"
        
        // 列表
        def list = [1, 2, 3, 4, 5]
        echo "List: ${list}"
        echo "First item: ${list[0]}"
        echo "Size: ${list.size()}"
        
        // 遍历
        list.each { item ->
            echo "Item: ${item}"
        }
        
        // 字典
        def map = [name: 'Jenkins', type: 'CI/CD']
        echo "Map: ${map}"
        echo "Name: ${map.name}"
        
        // 函数
        def multiply(a, b) {
            return a * b
        }
        echo "3 * 4 = ${multiply(3, 4)}"
    }
}
```

### 方法 2：Script Console

在 Jenkins 中：**Manage Jenkins → Script Console**

可以直接运行 Groovy 代码（用于调试和管理）：

```groovy
// 获取所有 Job
Jenkins.instance.getAllItems(Job.class).each {
    println it.fullName
}

// 获取环境变量
println System.getenv()

// 获取 Jenkins 版本
println Jenkins.instance.version
```

## 快速上手检查清单

- [ ] 理解 Groovy 的基本语法
- [ ] 会使用变量和字符串
- [ ] 会操作 List 和 Map
- [ ] 理解闭包的概念
- [ ] 能在 Pipeline 中使用 Groovy
- [ ] 完成本阶段练习题

## 阶段练习

### 练习 1：基本语法

在 Jenkins Pipeline 中运行：

```groovy
node {
    stage('Practice 1') {
        // TODO: 定义一个变量存储你的名字
        // TODO: 打印 "Hello, [你的名字]"
        // TODO: 定义一个列表包含 5 个数字
        // TODO: 打印列表的长度
    }
}
```

<details>
<summary>查看答案</summary>

```groovy
node {
    stage('Practice 1') {
        def myName = "Zhang San"
        echo "Hello, ${myName}"
        
        def numbers = [1, 2, 3, 4, 5]
        echo "List length: ${numbers.size()}"
    }
}
```
</details>

### 练习 2：循环和条件

```groovy
node {
    stage('Practice 2') {
        def numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
        
        // TODO: 遍历列表，只打印偶数
    }
}
```

<details>
<summary>查看答案</summary>

```groovy
node {
    stage('Practice 2') {
        def numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
        
        numbers.each { num ->
            if (num % 2 == 0) {
                echo "Even number: ${num}"
            }
        }
    }
}
```
</details>

### 练习 3：函数和闭包

```groovy
node {
    stage('Practice 3') {
        // TODO: 定义一个函数，接受两个参数，返回它们的和
        // TODO: 使用该函数计算 10 + 20
        // TODO: 定义一个闭包，将输入乘以 2
        // TODO: 使用该闭包处理列表 [1, 2, 3, 4, 5]
    }
}
```

<details>
<summary>查看答案</summary>

```groovy
node {
    stage('Practice 3') {
        def add(a, b) {
            return a + b
        }
        
        def result = add(10, 20)
        echo "10 + 20 = ${result}"
        
        def double = { x -> x * 2 }
        
        def numbers = [1, 2, 3, 4, 5]
        def doubled = numbers.collect(double)
        echo "Original: ${numbers}"
        echo "Doubled: ${doubled}"
    }
}
```
</details>

## 常见问题

### Q1: Groovy 和 Java 的关系？
A: Groovy 运行在 JVM 上，可以调用 Java 库，但语法更简洁，是动态类型的。

### Q2: def 关键字必须用吗？
A: 在 Pipeline 中推荐使用 `def`，它定义局部变量。不用 `def` 会创建全局变量（可能导致问题）。

### Q3: 闭包到底是什么？
A: 闭包是一个代码块，可以作为参数传递。类似 Python 的函数，但更灵活。

### Q4: 如何调试 Groovy 代码？
A: 使用 `echo` 打印变量，或者在 Script Console 中测试代码片段。

## 学习资源

- **Groovy 官方文档**: https://groovy-lang.org/documentation.html
- **Jenkins Pipeline 语法**: https://www.jenkins.io/doc/book/pipeline/syntax/
- **在线 Groovy 解释器**: https://groovyconsole.appspot.com/

## 下一步

掌握 Groovy 基础后，你将能够：
- ✅ 阅读和理解复杂的 Jenkinsfile
- ✅ 编写自定义的 Pipeline 逻辑
- ✅ 调试 Pipeline 问题

**继续学习**：[第三阶段：脚本式 Pipeline 核心 →](../03-scripted-pipeline/README.md)
