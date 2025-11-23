# 🎭 Requests 设计模式深度解析

## 核心设计模式概览

```mermaid
mindmap
  root((🎭 Requests<br/>设计模式))
    🏗️ 创建型模式
      🏭 工厂模式
        Session工厂
        Request构建
      🔨 建造者模式
        PreparedRequest
        Response构建
    🔧 结构型模式  
      🎭 外观模式
        简化API
        隐藏复杂性
      🔌 适配器模式
        协议适配
        接口统一
    ⚡ 行为型模式
      📋 策略模式
        认证策略
        重试策略
      🎯 模板方法
        请求流程
        响应处理
```

---

## 1. 🏭 工厂模式 (Factory Pattern)

### Session 工厂实现

```mermaid
classDiagram
    class SessionFactory {
        <<abstract>>
        +create_session()* Session
    }
    
    class SimpleSessionFactory {
        +create_session() Session
    }
    
    class ConfiguredSessionFactory {
        -config: dict
        +create_session() Session
        +set_config(config)
    }
    
    class Session {
        +request(method, url)
        +get(url)
        +post(url, data)
    }
    
    SessionFactory <|-- SimpleSessionFactory
    SessionFactory <|-- ConfiguredSessionFactory
    SimpleSessionFactory --> Session : creates
    ConfiguredSessionFactory --> Session : creates
    
    note for SessionFactory "🏭 抽象工厂<br/>定义创建接口"
    note for Session "📦 产品对象<br/>具体的会话实例"
```

### 实际代码实现

```python
# 🏭 工厂方法在 api.py 中的体现
def request(method, url, **kwargs):
    """会话工厂：每次创建新的临时会话"""
    with sessions.Session() as session:  # 🏭 工厂方法
        return session.request(method=method, url=url, **kwargs)

# 🔧 用户也可以手动创建工厂
def create_authenticated_session(token):
    """创建带认证的会话工厂"""
    session = Session()
    session.headers.update({'Authorization': f'Bearer {token}'})
    return session

# 🎯 使用示例
session = create_authenticated_session('my-token')  # 工厂创建
response = session.get('https://api.example.com/data')
```

**🏪 工厂比喻**：就像汽车工厂，你告诉工厂"我要一台SUV"，工厂负责组装所有零件，最终交付完整的汽车给你。

---

## 2. 🔨 建造者模式 (Builder Pattern)

### Request 构建过程

```mermaid
sequenceDiagram
    participant Client as 👤 客户端
    participant Builder as 🔨 RequestBuilder
    participant Product as 📦 PreparedRequest
    
    Client->>Builder: Request(method, url)
    note over Builder: 🏗️ 开始构建过程
    
    Builder->>Builder: prepare_method()
    note over Builder: 🛠️ 设置HTTP方法
    
    Builder->>Builder: prepare_url()
    note over Builder: 🔧 处理URL和参数
    
    Builder->>Builder: prepare_headers()
    note over Builder: 📋 设置请求头
    
    Builder->>Builder: prepare_body()
    note over Builder: 📝 处理请求体
    
    Builder->>Builder: prepare_auth()
    note over Builder: 🔐 添加认证信息
    
    Builder->>Product: 构建完成
    Product-->>Client: PreparedRequest
    
    note over Product: ✅ 完整可用的请求对象
```

### 建造过程详解

```python
class PreparedRequest:
    """🔨 建造者模式的产品类"""
    
    def prepare(self):
        """🏗️ 总体建造流程 - 模板方法"""
        self.prepare_method(self.method)
        self.prepare_url(self.url, self.params)
        self.prepare_headers(self.headers)
        self.prepare_cookies(self.cookies)
        self.prepare_body(self.data, self.files, self.json)
        self.prepare_auth(self.auth, self.url)
        
    def prepare_method(self, method):
        """🛠️ 构建HTTP方法"""
        self.method = method
        if self.method is not None:
            self.method = to_native_string(self.method.upper())
    
    def prepare_url(self, url, params):
        """🔧 构建完整URL"""
        # 复杂的URL构建逻辑...
        self.url = self._build_final_url(url, params)
    
    # ... 其他准备方法
```

**🏗️ 建筑比喻**：建造房子不是一蹴而就的，需要按顺序：打地基→立框架→安装水电→装修→验收。Request对象也是这样一步步"建造"出来的。

---

## 3. 🎭 外观模式 (Facade Pattern)

### API 简化层设计

```mermaid
graph TB
    subgraph "🎭 外观层 - 简单接口"
        A[requests.get]
        B[requests.post]  
        C[requests.put]
        D[requests.delete]
    end
    
    subgraph "🔧 复杂子系统"
        E[Session管理]
        F[Request构建]
        G[连接池]
        H[适配器选择]
        I[错误处理]
        J[重定向处理]
        K[Cookie管理]
        L[认证处理]
    end
    
    A --> E
    A --> F  
    A --> G
    A --> H
    
    B --> E
    B --> F
    B --> G
    B --> H
    
    style A fill:#81c784,stroke:#2e7d32,stroke-width:2px
    style B fill:#81c784,stroke:#2e7d32,stroke-width:2px
    style E fill:#ffcc02,stroke:#ff8f00,stroke-width:1px
    style F fill:#ffcc02,stroke:#ff8f00,stroke-width:1px
```

### 复杂性隐藏示例

```python
# 🎭 外观模式：用户看到的简单接口
def get(url, params=None, **kwargs):
    """简单的GET请求 - 隐藏所有复杂性"""
    kwargs.setdefault('allow_redirects', True)
    return request('get', url, params=params, **kwargs)

# 🔧 实际背后的复杂操作
def request(method, url, **kwargs):
    with sessions.Session() as session:
        return session.request(method=method, url=url, **kwargs)
        
class Session:
    def request(self, method, url, **kwargs):
        # 1. 🏗️ 构建请求对象
        req = Request(method, url, ...)
        
        # 2. 🔧 预处理请求
        prep = self.prepare_request(req)
        
        # 3. 🌐 环境设置合并
        settings = self.merge_environment_settings(...)
        
        # 4. 🚀 实际发送
        resp = self.send(prep, **kwargs)
        
        return resp
```

**🏪 便利店比喻**：你去便利店买水，只需要说"给我一瓶水"，店员会帮你找货架、确认价格、处理支付、找零。你不需要知道进货渠道、库存管理、收银系统的复杂操作。

---

## 4. 🔌 适配器模式 (Adapter Pattern)

### 协议适配器设计

```mermaid
classDiagram
    class Session {
        +adapters: dict
        +mount(prefix, adapter)
        +get_adapter(url) BaseAdapter
        +send(request) Response
    }
    
    class BaseAdapter {
        <<abstract>>
        +send(request, **kwargs)* Response
        +close()
    }
    
    class HTTPAdapter {
        +poolmanager: PoolManager
        +send(request, **kwargs) Response
        +get_connection(url) Connection
    }
    
    class HTTPSAdapter {
        +cert_verify: bool
        +ssl_context: SSLContext
        +send(request, **kwargs) Response
    }
    
    class TestAdapter {
        +responses: list
        +send(request, **kwargs) Response
    }
    
    Session --> BaseAdapter : uses
    BaseAdapter <|-- HTTPAdapter
    BaseAdapter <|-- HTTPSAdapter  
    BaseAdapter <|-- TestAdapter
    
    note for Session "🎯 客户端<br/>不关心具体协议"
    note for BaseAdapter "🔌 统一接口<br/>定义发送协议"
    note for HTTPAdapter "🌐 HTTP实现<br/>处理标准请求"
    note for TestAdapter "🧪 测试实现<br/>模拟响应"
```

### 适配器使用示例

```python
# 🔌 适配器注册和使用
session = Session()

# 默认适配器配置
session.mount('https://', HTTPAdapter(pool_connections=10))
session.mount('http://', HTTPAdapter(pool_connections=10))

# 🧪 自定义测试适配器
class MockAdapter(BaseAdapter):
    def __init__(self, response_data):
        self.response_data = response_data
    
    def send(self, request, **kwargs):
        """模拟响应，不发送真实请求"""
        response = Response()
        response.status_code = 200
        response._content = self.response_data
        return response

# 🎯 使用自定义适配器
mock_adapter = MockAdapter(b'{"mock": "data"}')
session.mount('https://api.test.com', mock_adapter)

# 📡 发送请求时自动选择对应适配器
response = session.get('https://api.test.com/data')  # 使用MockAdapter
response = session.get('https://github.com')         # 使用HTTPAdapter
```

**🚗 交通工具比喻**：你要去不同地方，需要不同交通工具：市内用地铁、长途用高铁、出国用飞机。Session就像智能导航，自动为你选择最合适的"交通适配器"。

---

## 5. 📋 策略模式 (Strategy Pattern)

### 认证策略实现

```mermaid
classDiagram
    class AuthStrategy {
        <<interface>>
        +apply_auth(request)* Request
    }
    
    class HTTPBasicAuth {
        -username: str
        -password: str
        +apply_auth(request) Request
    }
    
    class HTTPDigestAuth {
        -username: str  
        -password: str
        +apply_auth(request) Request
    }
    
    class BearerTokenAuth {
        -token: str
        +apply_auth(request) Request
    }
    
    class APIKeyAuth {
        -api_key: str
        -header_name: str
        +apply_auth(request) Request
    }
    
    class Request {
        +auth: AuthStrategy
        +prepare_auth()
    }
    
    AuthStrategy <|.. HTTPBasicAuth
    AuthStrategy <|.. HTTPDigestAuth
    AuthStrategy <|.. BearerTokenAuth
    AuthStrategy <|.. APIKeyAuth
    Request --> AuthStrategy : uses
    
    note for AuthStrategy "🎯 认证策略接口<br/>统一认证行为"
    note for Request "📝 请求对象<br/>使用策略进行认证"
```

### 策略使用示例

```python
# 📋 不同的认证策略
from requests.auth import HTTPBasicAuth, HTTPDigestAuth

# 🔐 基础认证策略
basic_auth = HTTPBasicAuth('username', 'password')
response = requests.get('https://api.example.com', auth=basic_auth)

# 🛡️ 摘要认证策略  
digest_auth = HTTPDigestAuth('username', 'password')
response = requests.get('https://api.example.com', auth=digest_auth)

# 🎯 自定义认证策略
class APIKeyAuth:
    def __init__(self, api_key, header_name='X-API-Key'):
        self.api_key = api_key
        self.header_name = header_name
    
    def __call__(self, request):
        """策略执行方法"""
        request.headers[self.header_name] = self.api_key
        return request

# 使用自定义策略
api_auth = APIKeyAuth('my-secret-key')
response = requests.get('https://api.example.com', auth=api_auth)
```

**🔑 钥匙比喻**：进入不同的门需要不同的钥匙：家门用钥匙、办公室用门禁卡、保险箱用密码。认证策略就像不同的"钥匙"，每种API需要对应的认证方式。

---

## 6. 🎯 模板方法模式 (Template Method Pattern)

### 请求处理模板

```mermaid
sequenceDiagram
    participant Session as 👨‍💼 Session
    participant Template as 📋 请求模板
    participant Hooks as 🎣 钩子函数
    
    Session->>Template: request(method, url, **kwargs)
    
    Template->>Template: 1️⃣ validate_parameters()
    note over Template: 验证输入参数
    
    Template->>Template: 2️⃣ build_request()  
    note over Template: 构建请求对象
    
    Template->>Template: 3️⃣ prepare_request()
    note over Template: 预处理请求
    
    Template->>Hooks: 4️⃣ call_pre_hooks()
    note over Hooks: 执行请求前钩子
    
    Template->>Template: 5️⃣ send_request()
    note over Template: 发送实际请求
    
    Template->>Hooks: 6️⃣ call_post_hooks()  
    note over Hooks: 执行响应后钩子
    
    Template->>Template: 7️⃣ process_response()
    note over Template: 处理响应数据
    
    Template-->>Session: Response对象
```

### 模板方法实现

```python
class Session:
    def request(self, method, url, **kwargs):
        """🎯 请求处理的模板方法"""
        
        # 1️⃣ 参数验证（可重写）
        self._validate_parameters(method, url, kwargs)
        
        # 2️⃣ 构建请求（标准流程）
        req = Request(method=method.upper(), url=url, **kwargs)
        
        # 3️⃣ 预处理（可扩展）
        prep = self.prepare_request(req)
        
        # 4️⃣ 环境设置（标准流程）
        settings = self.merge_environment_settings(...)
        
        # 5️⃣ 发送请求（可重写）
        resp = self.send(prep, **kwargs)
        
        # 6️⃣ 后处理（可扩展）
        return self._process_response(resp)
    
    def _validate_parameters(self, method, url, kwargs):
        """🔍 参数验证 - 子类可重写"""
        if not url:
            raise ValueError("URL不能为空")
    
    def _process_response(self, response):
        """🔧 响应处理 - 子类可重写"""
        return response

# 🎨 自定义Session示例
class LoggingSession(Session):
    def _validate_parameters(self, method, url, kwargs):
        """📝 扩展：添加日志"""
        print(f"准备发送 {method} 请求到 {url}")
        super()._validate_parameters(method, url, kwargs)
    
    def _process_response(self, response):
        """📊 扩展：记录响应"""
        print(f"收到响应: {response.status_code}")
        return super()._process_response(response)
```

**🏭 流水线比喻**：汽车生产线有固定流程：冲压→焊接→涂装→总装→检验。每个步骤都是必需的，但具体实现可以不同（比如涂装颜色可选）。模板方法就是这条"生产线"。

---

## 🔄 设计模式协同工作

```mermaid
graph TB
    subgraph "🎭 模式协作图"
        A[外观模式<br/>简化接口] --> B[工厂模式<br/>创建Session]
        B --> C[建造者模式<br/>构建Request]
        C --> D[策略模式<br/>选择认证]
        D --> E[适配器模式<br/>协议处理]
        E --> F[模板方法<br/>统一流程]
    end
    
    style A fill:#e1f5fe
    style B fill:#f3e5f5
    style C fill:#fff3e0
    style D fill:#e8f5e8
    style E fill:#ffebee
    style F fill:#fce4ec
```

这些设计模式不是孤立存在的，而是相互配合，共同构成了Requests优雅而强大的架构。通过学习这些模式的应用，你不仅能理解Requests的设计精髓，还能在自己的项目中应用这些经典的设计思想！

## 💡 学习建议

1. **🔍 逐个模式深入**：每次专注理解一个模式
2. **🔬 结合代码调试**：在实际代码中寻找模式的踪迹  
3. **🎨 尝试自己实现**：模仿Requests的方式实现简化版本
4. **📚 对比其他项目**：看看其他开源项目如何应用这些模式