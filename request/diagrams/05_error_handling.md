# ⚠️ 错误处理与异常体系

## 🏗️ Requests异常类继承结构

```mermaid
classDiagram
    class Exception {
        <<Python Built-in>>
        +message: str
        +__str__(): str
    }
    
    class RequestException {
        <<Base Exception>>
        +request: Request
        +response: Response
        +__init__(message, request, response)
    }
    
    class HTTPError {
        <<HTTP状态错误>>
        +response: Response
        +status_code: int
        +reason: str
    }
    
    class ConnectionError {
        <<连接相关错误>>
        +connection_error: Exception
        +pool_error: Exception
    }
    
    class Timeout {
        <<超时相关错误>>
        +timeout_value: float
        +elapsed_time: float
    }
    
    class URLRequired {
        <<URL必需错误>>
        +missing_scheme: bool
    }
    
    class TooManyRedirects {
        <<重定向过多>>
        +redirect_count: int
        +max_redirects: int
    }
    
    class MissingSchema {
        <<缺少URL协议>>
        +url: str
        +valid_schemas: list
    }
    
    class InvalidSchema {
        <<无效协议>>
        +schema: str
        +valid_schemas: list
    }
    
    class InvalidURL {
        <<无效URL格式>>
        +url: str
        +parse_error: Exception
    }
    
    class InvalidHeader {
        <<无效请求头>>
        +header_name: str
        +header_value: str
    }
    
    class ChunkedEncodingError {
        <<分块编码错误>>
        +chunk_error: Exception
    }
    
    class ContentDecodingError {
        <<内容解码错误>>
        +encoding: str
        +decode_error: Exception
    }
    
    class StreamConsumedError {
        <<流已消费错误>>
        +stream_position: int
    }
    
    class RetryError {
        <<重试失败错误>> 
        +retry_count: int
        +last_error: Exception
    }
    
    class ConnectTimeout {
        <<连接超时>>
        +connect_timeout: float
    }
    
    class ReadTimeout {
        <<读取超时>>
        +read_timeout: float
    }
    
    Exception <|-- RequestException
    RequestException <|-- HTTPError
    RequestException <|-- ConnectionError
    RequestException <|-- Timeout
    RequestException <|-- URLRequired
    RequestException <|-- TooManyRedirects
    RequestException <|-- MissingSchema
    RequestException <|-- InvalidSchema
    RequestException <|-- InvalidURL
    RequestException <|-- InvalidHeader
    RequestException <|-- ChunkedEncodingError
    RequestException <|-- ContentDecodingError
    RequestException <|-- StreamConsumedError
    RequestException <|-- RetryError
    Timeout <|-- ConnectTimeout
    Timeout <|-- ReadTimeout
    
    style RequestException fill:#fff3e0
    style HTTPError fill:#ffcdd2
    style ConnectionError fill:#f8bbd9
    style Timeout fill:#c8e6c9
```

---

## 🚨 异常触发场景与处理流程

### 网络异常处理流程

```mermaid
sequenceDiagram
    participant 👤 as 用户代码
    participant 🛡️ as 异常处理层
    participant 🚚 as HTTPAdapter
    participant 🌐 as urllib3
    participant 🖥️ as 网络/服务器
    
    👤->>🚚: 发送请求
    
    🚚->>🌐: urlopen()
    
    🌐->>🖥️: 网络连接
    
    alt 🔌 连接失败
        🖥️-->>🌐: 连接超时/拒绝
        🌐-->>🚚: urllib3.NewConnectionError
        🚚->>🛡️: 转换异常类型
        🛡️-->>👤: ConnectionError
        note over 👤: ❌ requests.exceptions.ConnectionError
    
    else 📡 连接成功但读取超时
        🖥️-->>🌐: 数据传输中断
        🌐-->>🚚: urllib3.ReadTimeoutError
        🚚->>🛡️: 转换异常类型
        🛡️-->>👤: ReadTimeout
        note over 👤: ⏰ requests.exceptions.ReadTimeout
        
    else 🔄 重定向过多
        🖥️-->>🌐: 302/301响应
        🌐-->>🚚: 跟随重定向
        🚚->>🚚: redirect_count++
        alt redirect_count > max_redirects
            🚚->>🛡️: 触发重定向限制
            🛡️-->>👤: TooManyRedirects
            note over 👤: 🔄 requests.exceptions.TooManyRedirects
        end
        
    else ✅ 正常响应
        🖥️-->>🌐: HTTP 200 OK
        🌐-->>🚚: 正常响应数据
        🚚-->>👤: Response对象
    end
```

### HTTP状态码错误处理

```mermaid
flowchart TD
    A[📨 接收HTTP响应] --> B{状态码检查}
    
    B -->|"1xx 信息性"| C[📋 继续处理<br/>通常透明传递]
    B -->|"2xx 成功"| D[✅ 正常返回<br/>Response对象]
    B -->|"3xx 重定向"| E[📍 检查重定向设置]
    B -->|"4xx 客户端错误"| F[❌ 客户端问题]
    B -->|"5xx 服务器错误"| G[💥 服务器问题]
    
    E --> H{allow_redirects?}
    H -->|"True"| I[🔄 自动跟随重定向]
    H -->|"False"| J[📍 返回重定向响应]
    
    I --> K{重定向次数}
    K -->|"< max_redirects"| L[📍 更新URL继续请求]
    K -->|">= max_redirects"| M[🚫 TooManyRedirects]
    
    F --> N{raise_for_status调用?}
    G --> N
    
    N -->|"是"| O[🔥 HTTPError异常]
    N -->|"否"| P[⚠️ 返回错误响应对象]
    
    J --> Q[📦 返回Response]
    L --> A
    D --> Q
    P --> Q
    
    O --> R[💀 程序异常终止]
    M --> R
    
    style D fill:#c8e6c9
    style Q fill:#c8e6c9
    style O fill:#ffcdd2
    style R fill:#ffcdd2
    style M fill:#ffcdd2
```

---

## 🛠️ 异常处理最佳实践

### 1. 📊 分层异常处理策略

```python
import requests
from requests.exceptions import (
    RequestException, HTTPError, ConnectionError, 
    Timeout, TooManyRedirects
)

def robust_http_request(url, **kwargs):
    """🛡️ 健壮的HTTP请求包装器"""
    
    try:
        # 🎯 执行请求
        response = requests.get(url, **kwargs)
        
        # 🔍 检查HTTP状态
        response.raise_for_status()
        
        return response
        
    except ConnectionError as e:
        # 🔌 网络连接问题
        print(f"❌ 网络连接失败: {e}")
        print("💡 建议: 检查网络连接或服务器地址")
        return None
        
    except Timeout as e:
        # ⏰ 超时问题
        print(f"⏰ 请求超时: {e}")
        print("💡 建议: 增加timeout参数或检查网络速度")
        return None
        
    except HTTPError as e:
        # 🚨 HTTP状态错误
        status_code = e.response.status_code
        if 400 <= status_code < 500:
            print(f"❌ 客户端错误 {status_code}: {e}")
            print("💡 建议: 检查请求参数、认证信息或权限")
        elif 500 <= status_code < 600:
            print(f"💥 服务器错误 {status_code}: {e}")
            print("💡 建议: 稍后重试或联系服务提供商")
        return None
        
    except TooManyRedirects as e:
        # 🔄 重定向过多
        print(f"🔄 重定向次数过多: {e}")
        print("💡 建议: 检查URL或调整max_redirects参数")
        return None
        
    except RequestException as e:
        # 🚨 其他请求相关异常
        print(f"🚨 请求异常: {e}")
        print("💡 建议: 检查请求格式和参数")
        return None

# 🌰 使用示例
result = robust_http_request(
    'https://httpbin.org/delay/2',
    timeout=5,
    headers={'User-Agent': 'RobustClient/1.0'}
)

if result:
    print("✅ 请求成功!")
    print(f"状态码: {result.status_code}")
else:
    print("❌ 请求失败，请检查错误信息")
```

### 2. 🔄 重试机制实现

```python
import time
import random
from functools import wraps

def retry_on_failure(max_retries=3, backoff_factor=1, 
                    retry_on_status=None, retry_on_exceptions=None):
    """🔄 装饰器：自动重试失败的请求"""
    
    if retry_on_status is None:
        retry_on_status = [500, 502, 503, 504]
    
    if retry_on_exceptions is None:
        retry_on_exceptions = (ConnectionError, Timeout)
    
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            last_exception = None
            
            for attempt in range(max_retries + 1):
                try:
                    # 🎯 执行请求
                    response = func(*args, **kwargs)
                    
                    # ✅ 成功情况
                    if hasattr(response, 'status_code'):
                        if response.status_code not in retry_on_status:
                            return response
                        else:
                            print(f"⚠️ 状态码 {response.status_code}，第{attempt+1}次重试")
                    else:
                        return response
                        
                except retry_on_exceptions as e:
                    last_exception = e
                    if attempt < max_retries:
                        # 🕐 指数退避延迟
                        delay = backoff_factor * (2 ** attempt) + random.uniform(0, 1)
                        print(f"⏰ 第{attempt+1}次重试失败，{delay:.1f}秒后重试...")
                        time.sleep(delay)
                    else:
                        print(f"❌ 重试{max_retries}次仍然失败")
                        
                except Exception as e:
                    # 🚨 不可重试的异常
                    print(f"🚨 不可重试的异常: {e}")
                    raise
            
            # 🔥 所有重试都失败了
            if last_exception:
                raise last_exception
                
        return wrapper
    return decorator

# 🎯 使用重试装饰器
@retry_on_failure(max_retries=3, backoff_factor=0.5)
def fetch_data(url):
    """📡 获取数据的可重试函数"""
    response = requests.get(url, timeout=5)
    response.raise_for_status()  # 4xx/5xx时抛出HTTPError
    return response

# 🌰 测试示例
try:
    data = fetch_data('https://httpbin.org/status/500')  # 模拟服务器错误
    print("✅ 数据获取成功")
except Exception as e:
    print(f"❌ 最终失败: {e}")
```

### 3. 📊 异常信息收集与日志记录

```python
import logging
from datetime import datetime
from requests.exceptions import RequestException

# 🔧 配置日志记录器
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('requests_errors.log'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger(__name__)

class RequestTracker:
    """📊 请求追踪器：记录请求统计和异常"""
    
    def __init__(self):
        self.stats = {
            'total_requests': 0,
            'successful_requests': 0,
            'failed_requests': 0,
            'errors_by_type': {},
            'response_times': []
        }
    
    def track_request(self, func):
        """🎯 追踪请求的装饰器"""
        def wrapper(*args, **kwargs):
            start_time = datetime.now()
            self.stats['total_requests'] += 1
            
            try:
                # 📡 执行请求
                response = func(*args, **kwargs)
                
                # ⏱️ 记录响应时间
                duration = (datetime.now() - start_time).total_seconds()
                self.stats['response_times'].append(duration)
                
                # ✅ 成功计数
                self.stats['successful_requests'] += 1
                
                logger.info(f"✅ 请求成功 - URL: {kwargs.get('url', args[0] if args else 'Unknown')} - 耗时: {duration:.3f}s")
                
                return response
                
            except RequestException as e:
                # ❌ 异常处理
                self.stats['failed_requests'] += 1
                
                # 📊 异常类型统计
                exception_type = type(e).__name__
                self.stats['errors_by_type'][exception_type] = \
                    self.stats['errors_by_type'].get(exception_type, 0) + 1
                
                # 📝 详细错误日志
                logger.error(f"❌ 请求失败 - {exception_type}: {e}")
                logger.error(f"   URL: {kwargs.get('url', args[0] if args else 'Unknown')}")
                if hasattr(e, 'response') and e.response is not None:
                    logger.error(f"   状态码: {e.response.status_code}")
                    logger.error(f"   响应头: {dict(e.response.headers)}")
                
                raise  # 重新抛出异常
                
        return wrapper
    
    def get_stats(self):
        """📊 获取统计报告"""
        if self.stats['response_times']:
            avg_response_time = sum(self.stats['response_times']) / len(self.stats['response_times'])
        else:
            avg_response_time = 0
            
        return {
            **self.stats,
            'success_rate': self.stats['successful_requests'] / max(self.stats['total_requests'], 1) * 100,
            'average_response_time': avg_response_time
        }

# 🎯 使用请求追踪器
tracker = RequestTracker()

@tracker.track_request
def make_request(url, **kwargs):
    """📡 被追踪的请求函数"""
    return requests.get(url, **kwargs)

# 🌰 使用示例
urls = [
    'https://httpbin.org/get',
    'https://httpbin.org/status/404',  # 会产生HTTPError
    'https://非法URL.com',              # 会产生ConnectionError
    'https://httpbin.org/delay/10'      # 可能超时
]

for url in urls:
    try:
        response = make_request(url, timeout=5)
        print(f"✅ {url} - 状态码: {response.status_code}")
    except Exception as e:
        print(f"❌ {url} - 错误: {type(e).__name__}")

# 📊 查看统计报告
stats = tracker.get_stats()
print("\n📊 请求统计报告:")
print(f"总请求数: {stats['total_requests']}")
print(f"成功率: {stats['success_rate']:.1f}%") 
print(f"平均响应时间: {stats['average_response_time']:.3f}s")
print(f"错误类型分布: {stats['errors_by_type']}")
```

---

## 🔍 异常调试技巧

### 异常信息解读指南

```mermaid
mindmap
  root((🔍 异常调试))
    🔌 ConnectionError
      DNS解析失败
      目标服务器不可达
      网络中断
      防火墙阻止
    ⏰ Timeout
      ConnectTimeout
        TCP连接建立超时
        服务器响应慢
      ReadTimeout
        数据传输超时
        服务器处理时间长
    🚨 HTTPError
      4xx 客户端错误
        401 认证失败
        403 权限不足
        404 资源不存在
        422 参数验证失败
      5xx 服务器错误
        500 内部服务器错误
        502 网关错误
        503 服务不可用
        504 网关超时
    🔄 TooManyRedirects
      重定向循环
      重定向次数超限
      配置错误
    📝 其他异常
      InvalidURL
        URL格式错误
        缺少协议
      InvalidHeader
        请求头格式错误
        编码问题
```

### 🛠️ 调试工具函数

```python
def debug_request_error(func):
    """🔍 调试请求错误的装饰器"""
    def wrapper(*args, **kwargs):
        try:
            return func(*args, **kwargs)
        except RequestException as e:
            print(f"\n🚨 请求异常详细信息:")
            print(f"异常类型: {type(e).__name__}")
            print(f"异常消息: {e}")
            
            # 📋 请求信息
            if hasattr(e, 'request') and e.request:
                req = e.request
                print(f"\n📤 请求信息:")
                print(f"  方法: {req.method}")
                print(f"  URL: {req.url}")
                print(f"  请求头: {dict(req.headers)}")
                if req.body:
                    print(f"  请求体: {req.body[:200]}...")
            
            # 📋 响应信息
            if hasattr(e, 'response') and e.response:
                resp = e.response
                print(f"\n📥 响应信息:")
                print(f"  状态码: {resp.status_code}")
                print(f"  原因: {resp.reason}")
                print(f"  响应头: {dict(resp.headers)}")
                print(f"  响应体: {resp.text[:200]}...")
            
            # 🔍 调试建议
            print(f"\n💡 调试建议:")
            if isinstance(e, ConnectionError):
                print("  - 检查网络连接")
                print("  - 验证URL是否正确")
                print("  - 检查防火墙设置")
            elif isinstance(e, Timeout):
                print("  - 增加timeout参数")
                print("  - 检查网络速度")
                print("  - 考虑使用重试机制")
            elif isinstance(e, HTTPError):
                if e.response.status_code >= 500:
                    print("  - 服务器问题，稍后重试")
                    print("  - 联系API提供商")
                else:
                    print("  - 检查请求参数")
                    print("  - 验证认证信息")
            
            raise  # 重新抛出异常
    return wrapper

# 🌰 使用调试装饰器
@debug_request_error
def test_request(url):
    return requests.get(url, timeout=1)

# 测试各种错误情况
test_urls = [
    'https://httpbin.org/status/500',  # 服务器错误
    'https://不存在的域名.com',         # 连接错误
    'https://httpbin.org/delay/5'      # 超时错误
]

for url in test_urls:
    try:
        test_request(url)
    except:
        pass  # 异常已在装饰器中处理
```

通过系统地理解和处理这些异常，你可以构建更加健壮和用户友好的HTTP客户端应用。记住，良好的异常处理不仅能让程序更稳定，还能为用户提供有意义的错误信息和解决建议！

## 🎓 学习要点

1. **🏗️ 异常体系理解**：掌握各异常类的继承关系和触发条件
2. **🛡️ 分层处理策略**：针对不同异常类型采用相应的处理方案
3. **🔄 重试机制设计**：合理配置重试条件和退避策略
4. **📊 监控与日志**：建立完善的错误跟踪和统计机制
5. **🔍 调试技能**：学会快速定位和解决网络请求问题