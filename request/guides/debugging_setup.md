# 🛠️ 调试设置指南

## 🎯 VS Code调试环境搭建

### 步骤1：安装必要的插件

```mermaid
graph LR
    A[📥 插件安装] --> B[🐍 Python Extension<br/>ms-python.python]
    A --> C[🎨 Mermaid Preview<br/>bierner.markdown-mermaid]
    A --> D[🔍 Python Debugger<br/>ms-python.debugpy]
    
    B --> E[✅ Python语言支持]
    C --> F[✅ 流程图预览]
    D --> G[✅ 断点调试]
    
    E --> H[🎯 完整调试环境]
    F --> H
    G --> H
    
    style A fill:#e3f2fd
    style H fill:#c8e6c9
```

### 步骤2：配置Python环境

1. **📦 创建虚拟环境**
   ```bash
   # 创建虚拟环境
   python -m venv .venv
   
   # 激活虚拟环境 (macOS/Linux)
   source .venv/bin/activate
   
   # 激活虚拟环境 (Windows)
   .venv\Scripts\activate
   ```

2. **🔧 安装依赖包**
   ```bash
   pip install requests
   pip install urllib3
   ```

3. **🎯 VS Code选择解释器**
   - 按 `Cmd+Shift+P` (macOS) 或 `Ctrl+Shift+P` (Windows/Linux)
   - 输入 "Python: Select Interpreter"
   - 选择虚拟环境中的Python解释器

---

## ⚙️ 调试配置文件

### `.vscode/launch.json` 配置

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "🐍 Python: Debug Requests",
            "type": "python",
            "request": "launch",
            "program": "${workspaceFolder}/debug_requests.py",
            "console": "integratedTerminal",
            "cwd": "${workspaceFolder}",
            "env": {
                "PYTHONPATH": "${workspaceFolder}",
                "DEBUG_MODE": "true"
            },
            "args": [],
            "justMyCode": false,
            "stopOnEntry": false,
            "showReturnValue": true,
            "subProcess": true
        },
        {
            "name": "🔍 Debug Current File",
            "type": "python",
            "request": "launch",
            "program": "${file}",
            "console": "integratedTerminal",
            "justMyCode": false
        },
        {
            "name": "🌐 Debug with Arguments",
            "type": "python",
            "request": "launch",
            "program": "${workspaceFolder}/debug_requests.py",
            "console": "integratedTerminal",
            "args": [
                "--url", "https://httpbin.org/get",
                "--timeout", "10"
            ],
            "justMyCode": false
        }
    ]
}
```

### `.vscode/settings.json` 配置

```json
{
    "python.defaultInterpreterPath": "./.venv/bin/python",
    "python.terminal.activateEnvironment": true,
    "python.linting.enabled": true,
    "python.linting.pycodestyleEnabled": true,
    "python.formatting.provider": "black",
    "markdown-mermaid.lightModeTheme": "default",
    "markdown-mermaid.darkModeTheme": "dark",
    "files.associations": {
        "*.md": "markdown"
    },
    "editor.formatOnSave": true,
    "python.analysis.autoImportCompletions": true,
    "python.analysis.typeCheckingMode": "basic"
}
```

---

## 🔍 断点调试策略

### 关键断点位置图

```mermaid
graph TD
    A[🎯 用户代码入口] --> B[📋 api.py:request()]
    B --> C[🏭 Session:request()]
    C --> D[📝 Session:prepare_request()]
    D --> E[🔧 PreparedRequest各prepare方法]
    E --> F[🚚 HTTPAdapter:send()]
    F --> G[🌊 urllib3:urlopen()]
    G --> H[📨 响应构建]
    
    A -.->|断点1| I[🎯 观察用户参数]
    B -.->|断点2| J[📋 观察默认参数合并]
    C -.->|断点3| K[🏭 观察Session状态]
    D -.->|断点4| L[📝 观察Request构建]
    E -.->|断点5| M[🔧 观察请求预处理]
    F -.->|断点6| N[🚚 观察适配器选择]
    G -.->|断点7| O[🌊 观察底层网络调用]
    H -.->|断点8| P[📨 观察响应包装]
    
    style A fill:#ffcdd2
    style D fill:#fff3e0
    style F fill:#e1bee7
    style H fill:#c8e6c9
```

### 调试脚本模板

```python
"""
🔍 Requests库调试脚本模板
用于深入理解HTTP请求的执行流程
"""

import requests
import json
from urllib.parse import urlparse


def debug_simple_get():
    """🎯 调试简单GET请求"""
    
    print("🚀 开始调试简单GET请求...")
    
    # 🔴 断点1：观察用户参数
    url = "https://httpbin.org/get"
    params = {"key": "value", "debug": "true"}
    headers = {"User-Agent": "DebugClient/1.0"}
    timeout = 10
    
    print(f"📋 请求参数:")
    print(f"   URL: {url}")
    print(f"   Params: {params}")
    print(f"   Headers: {headers}")
    print(f"   Timeout: {timeout}")
    
    # 🔴 断点2：这里将进入requests.get()
    response = requests.get(
        url=url,
        params=params,
        headers=headers,
        timeout=timeout
    )
    
    # 🔴 断点3：观察响应对象
    print(f"\n📨 响应信息:")
    print(f"   状态码: {response.status_code}")
    print(f"   响应头: {dict(response.headers)}")
    print(f"   响应体长度: {len(response.content)}")
    
    return response


def debug_session_usage():
    """🏭 调试Session使用"""
    
    print("\n🏭 开始调试Session使用...")
    
    # 🔴 断点4：创建Session
    session = requests.Session()
    
    # 🔴 断点5：观察Session默认状态
    print(f"📊 Session状态:")
    print(f"   Headers: {dict(session.headers)}")
    print(f"   Cookies: {dict(session.cookies)}")
    print(f"   Adapters: {list(session.adapters.keys())}")
    
    # 🔴 断点6：修改Session配置
    session.headers.update({"X-Custom-Header": "DebugValue"})
    session.timeout = 30
    
    # 🔴 断点7：执行请求
    response = session.get("https://httpbin.org/headers")
    
    # 🔴 断点8：观察请求头传递
    request_headers = response.json().get("headers", {})
    print(f"\n📤 实际发送的请求头:")
    for key, value in request_headers.items():
        print(f"   {key}: {value}")
    
    session.close()
    return response


def debug_post_request():
    """📤 调试POST请求"""
    
    print("\n📤 开始调试POST请求...")
    
    # 🔴 断点9：准备POST数据
    post_data = {
        "name": "调试用户",
        "action": "test_post",
        "timestamp": "2024-01-01T10:00:00"
    }
    
    # 🔴 断点10：观察数据序列化
    json_data = json.dumps(post_data, ensure_ascii=False)
    print(f"📦 POST数据:")
    print(f"   原始数据: {post_data}")
    print(f"   JSON字符串: {json_data}")
    
    # 🔴 断点11：执行POST请求
    response = requests.post(
        "https://httpbin.org/post",
        json=post_data,  # 这会自动设置Content-Type
        headers={"X-Debug": "POST-Request"}
    )
    
    # 🔴 断点12：分析POST响应
    response_data = response.json()
    print(f"\n📨 POST响应分析:")
    print(f"   Content-Type: {response_data.get('headers', {}).get('Content-Type')}")
    print(f"   接收到的数据: {response_data.get('json')}")
    
    return response


def debug_error_handling():
    """🚨 调试错误处理"""
    
    print("\n🚨 开始调试错误处理...")
    
    error_urls = [
        ("连接错误", "https://不存在的域名.com"),
        ("超时错误", "https://httpbin.org/delay/10"),  # 将timeout设为5秒
        ("HTTP错误", "https://httpbin.org/status/404"),
        ("重定向过多", "https://httpbin.org/redirect/10")  # 设置max_redirects=5
    ]
    
    for error_type, url in error_urls:
        print(f"\n🎯 测试{error_type}:")
        print(f"   URL: {url}")
        
        try:
            # 🔴 断点13：观察不同类型的异常
            if "delay" in url:
                response = requests.get(url, timeout=5)  # 短超时
            elif "redirect" in url:
                response = requests.get(url, allow_redirects=True, timeout=10)
            else:
                response = requests.get(url, timeout=10)
            
            # 🔴 断点14：检查HTTP状态码
            if response.status_code >= 400:
                print(f"   ⚠️ HTTP错误: {response.status_code}")
                response.raise_for_status()  # 这里会抛出HTTPError
            
            print(f"   ✅ 请求成功: {response.status_code}")
            
        except requests.exceptions.ConnectionError as e:
            # 🔴 断点15：连接错误处理
            print(f"   ❌ 连接错误: {e}")
            
        except requests.exceptions.Timeout as e:
            # 🔴 断点16：超时错误处理
            print(f"   ⏰ 超时错误: {e}")
            
        except requests.exceptions.HTTPError as e:
            # 🔴 断点17：HTTP状态错误处理
            print(f"   🚨 HTTP错误: {e}")
            
        except requests.exceptions.RequestException as e:
            # 🔴 断点18：其他请求异常
            print(f"   🚨 请求异常: {e}")


def main():
    """🎯 主调试函数"""
    
    print("🔍 Requests库深度调试开始!")
    print("=" * 50)
    
    try:
        # 🎯 执行各种调试场景
        debug_simple_get()
        debug_session_usage()
        debug_post_request()
        debug_error_handling()
        
    except Exception as e:
        print(f"\n💥 调试过程中发生异常: {e}")
        import traceback
        traceback.print_exc()
    
    print("\n" + "=" * 50)
    print("🎉 调试会话结束!")


if __name__ == "__main__":
    # 🔴 在这里设置断点，开始整个调试流程
    main()
```

---

## 🎯 调试技巧与最佳实践

### 断点调试流程

```mermaid
flowchart TD
    A[🎯 设置断点] --> B[▶️ 启动调试]
    B --> C[⏸️ 程序暂停在断点]
    C --> D[🔍 检查变量状态]
    
    D --> E{需要深入?}
    E -->|是| F[⬇️ Step Into<br/>进入函数内部]
    E -->|否| G[⏭️ Step Over<br/>执行下一行]
    
    F --> H[🔍 观察函数内部执行]
    G --> I[📋 查看执行结果]
    H --> I
    
    I --> J{继续调试?}
    J -->|是| K[▶️ Continue<br/>到下一个断点]
    J -->|否| L[⏹️ 停止调试]
    
    K --> C
    
    style A fill:#e3f2fd
    style C fill:#fff3e0
    style L fill:#c8e6c9
```

### 🔍 调试窗口使用指南

1. **📊 变量窗口 (Variables)**
   - 查看当前作用域的所有变量
   - 展开复杂对象查看内部结构
   - 监控变量值的变化

2. **👁️ 监视窗口 (Watch)**
   - 添加自定义表达式监控
   - 实时计算复杂表达式的值
   - 跟踪关键状态变化

3. **📞 调用栈窗口 (Call Stack)**
   - 查看函数调用链
   - 理解代码执行路径
   - 快速跳转到调用位置

4. **💻 调试控制台 (Debug Console)**
   - 在断点处执行Python代码
   - 动态修改变量值
   - 测试表达式和函数调用

### 🎯 常用调试表达式

```python
# 在调试控制台中使用这些表达式

# 🔍 检查请求对象
request.__dict__  # 查看请求对象的所有属性
request.headers   # 查看请求头
request.body      # 查看请求体

# 🔍 检查响应对象  
response.__dict__      # 查看响应对象属性
response.request       # 查看关联的请求对象
response.raw          # 查看原始响应对象
response.history      # 查看重定向历史

# 🔍 检查Session状态
session.adapters      # 查看已安装的适配器
session.resolve_redirects.__name__  # 查看重定向处理函数

# 🔍 检查连接池状态
adapter.poolmanager.pools  # 查看连接池状态

# 🔍 检查urllib3状态
import urllib3
urllib3.disable_warnings()  # 禁用SSL警告（调试时使用）
```

---

## 📊 性能分析工具

### 使用 cProfile 分析性能

```python
import cProfile
import pstats
import requests

def profile_requests():
    """📊 性能分析包装器"""
    
    def make_requests():
        """🎯 待分析的函数"""
        urls = ['https://httpbin.org/get'] * 10
        
        # 测试单次请求
        for url in urls:
            requests.get(url)
    
    # 🔍 执行性能分析
    profiler = cProfile.Profile()
    profiler.enable()
    
    make_requests()
    
    profiler.disable()
    
    # 📊 输出分析结果
    stats = pstats.Stats(profiler)
    stats.sort_stats('cumulative')
    stats.print_stats(20)  # 显示前20个最耗时的函数

# profile_requests()
```

### 内存使用监控

```python
import tracemalloc
import requests

def memory_analysis():
    """💾 内存使用分析"""
    
    # 🔍 开始内存跟踪
    tracemalloc.start()
    
    # 📋 记录初始内存状态
    snapshot1 = tracemalloc.take_snapshot()
    
    # 🎯 执行待分析的代码
    session = requests.Session()
    for i in range(100):
        response = session.get('https://httpbin.org/get')
    session.close()
    
    # 📋 记录结束时的内存状态
    snapshot2 = tracemalloc.take_snapshot()
    
    # 📊 分析内存差异
    top_stats = snapshot2.compare_to(snapshot1, 'lineno')
    
    print("💾 内存增长最多的10个位置:")
    for stat in top_stats[:10]:
        print(stat)

# memory_analysis()
```

---

## 🎓 调试学习建议

### 学习路径

```mermaid
graph LR
    A[🚀 基础调试] --> B[🔍 断点设置]
    B --> C[📊 变量检查]
    C --> D[🎯 流程跟踪]
    D --> E[🚨 异常分析]
    E --> F[📈 性能分析]
    F --> G[🎓 高级技巧]
    
    style A fill:#ffcdd2
    style G fill:#c8e6c9
```

### 💡 调试提示

1. **🎯 从简单开始**
   - 先调试`requests.get()`这样的简单调用
   - 理解基本流程后再深入复杂场景

2. **🔍 重点关注转换点**
   - `api.py` → `Session`
   - `Session` → `HTTPAdapter`  
   - `HTTPAdapter` → `urllib3`

3. **📝 记录发现**
   - 记录每次调试的新发现
   - 整理常见问题和解决方案

4. **🔄 反复练习**
   - 多次调试同一个流程
   - 每次关注不同的方面

5. **🤝 结合文档**
   - 调试时对照官方文档
   - 理解设计意图和实现细节

通过系统的调试实践，你将深入理解Requests库的内部工作机制，这对提升Python编程能力和HTTP协议理解都非常有帮助！