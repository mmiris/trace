# 🏗️ Requests 整体架构设计

## 总体架构层次图

```mermaid
graph TB
    subgraph "🏪 用户接口层 - Restaurant Front Door"
    A[requests.get/post/put<br/>简单易用的API] --> B[api.py<br/>统一入口点]
    end
    
    subgraph "👨‍💼 会话管理层 - Restaurant Manager"  
    B --> C[Session Object<br/>状态管理和复用]
    C --> D[sessions.py<br/>核心业务逻辑]
    end
    
    subgraph "📝 请求处理层 - Kitchen"
    D --> E[Request Object<br/>原始请求数据]
    D --> F[PreparedRequest<br/>预处理后的请求]
    F --> G[Response Object<br/>响应数据封装]
    end
    
    subgraph "🚚 传输适配器层 - Delivery Service"
    D --> H[HTTPAdapter<br/>协议适配器]
    H --> I[adapters.py<br/>传输策略]
    end
    
    subgraph "🌐 底层网络层 - Transportation"
    I --> J[urllib3 PoolManager<br/>连接池管理]
    J --> K[HTTP Connection Pool<br/>连接复用]
    K --> L[Socket Connection<br/>底层网络]
    end
    
    style A fill:#e1f5fe,stroke:#01579b,stroke-width:2px
    style C fill:#f3e5f5,stroke:#4a148c,stroke-width:2px
    style E fill:#fff3e0,stroke:#e65100,stroke-width:2px
    style H fill:#e8f5e8,stroke:#1b5e20,stroke-width:2px
    style J fill:#ffebee,stroke:#b71c1c,stroke-width:2px
```

## 🍽️ 餐厅服务比喻

想象Requests就像一家高级餐厅的完整服务体系：

### 🏪 前台接待 (api.py)
- **职责**：接待顾客，提供简单菜单选择
- **特点**：友好易懂，隐藏复杂性
- **实际功能**：`requests.get()`, `requests.post()` 等便捷API

```python
def get(url, **kwargs):
    """顾客：我要一个GET套餐"""
    return request('GET', url, **kwargs)
```

### 👨‍💼 餐厅经理 (Session)
- **职责**：协调整个服务流程，记住VIP客户偏好
- **特点**：状态管理，资源优化，个性化服务
- **实际功能**：连接复用，Cookie管理，认证保持

```python
session = Session()  # 专属服务员
session.headers.update({'User-Agent': 'My App'})  # 记住偏好
```

### 📝 厨房系统 (Request/Response)
- **职责**：处理订单，准备食物，包装外卖
- **特点**：标准化流程，质量控制
- **实际功能**：请求预处理，响应解析，数据转换

### 🚚 配送服务 (Adapter)
- **职责**：选择最佳配送方式
- **特点**：灵活适配，协议转换
- **实际功能**：HTTP/HTTPS处理，代理支持

### 🌐 物流网络 (urllib3)
- **职责**：实际的运输和配送
- **特点**：高效可靠，连接复用
- **实际功能**：TCP连接，SSL处理，连接池

## 📊 组件交互关系

```mermaid
sequenceDiagram
    participant 👤 as 用户
    participant 🏪 as API层
    participant 👨‍💼 as Session
    participant 📝 as Request/Response
    participant 🚚 as Adapter
    participant 🌐 as urllib3
    
    👤->>🏪: requests.get(url)
    note over 🏪: 简化接口，隐藏复杂性
    
    🏪->>👨‍💼: 创建/使用Session
    note over 👨‍💼: 管理状态，优化性能
    
    👨‍💼->>📝: 构建Request对象
    👨‍💼->>📝: 预处理请求
    note over 📝: 标准化数据格式
    
    👨‍💼->>🚚: 选择合适的适配器
    note over 🚚: 协议适配，策略选择
    
    🚚->>🌐: 实际网络请求
    note over 🌐: 底层网络传输
    
    🌐-->>🚚: HTTP响应
    🚚-->>👨‍💼: 适配器处理后的响应
    👨‍💼-->>📝: 构建Response对象
    📝-->>🏪: 标准化响应
    🏪-->>👤: 用户友好的结果
```

## 🎯 架构设计原则

### 1. 分层架构 (Layered Architecture)
```mermaid
graph LR
    subgraph "分层职责"
    A[表示层<br/>用户接口] --> B[业务层<br/>会话管理]
    B --> C[服务层<br/>请求处理]  
    C --> D[传输层<br/>网络适配]
    D --> E[基础层<br/>网络IO]
    end
    
    style A fill:#e3f2fd
    style B fill:#f3e5f5
    style C fill:#fff8e1
    style D fill:#e8f5e8
    style E fill:#fce4ec
```

**优势**：
- ✅ 职责清晰，易于维护
- ✅ 层次间松耦合，便于测试
- ✅ 可以单独优化每一层

### 2. 插件化架构 (Plugin Architecture)
```mermaid
graph TB
    A[Session 核心] --> B[适配器接口]
    B --> C[HTTPAdapter<br/>处理HTTP/HTTPS]
    B --> D[自定义Adapter<br/>处理其他协议]
    B --> E[TestAdapter<br/>用于单元测试]
    
    style A fill:#ffccbc
    style B fill:#dcedc8
    style C fill:#c8e6c9
    style D fill:#b39ddb
    style E fill:#ffcdd2
```

**优势**：
- ✅ 易于扩展新协议
- ✅ 便于单元测试
- ✅ 支持自定义行为

### 3. 外观模式 (Facade Pattern)
```mermaid
graph LR
    subgraph "复杂子系统"
    A[Session管理]
    B[请求构建]
    C[适配器选择]
    D[连接池管理]
    E[错误处理]
    end
    
    F[简单API<br/>requests.get] --> A
    F --> B
    F --> C
    F --> D
    F --> E
    
    style F fill:#ffeb3b,stroke:#f57f17,stroke-width:3px
```

**优势**：
- ✅ 降低使用复杂度
- ✅ 隐藏实现细节
- ✅ 提供统一接口

## 📈 性能优化设计

### 连接池架构
```mermaid
graph TB
    subgraph "连接池管理"
    A[PoolManager<br/>总调度] --> B[连接池1<br/>github.com]
    A --> C[连接池2<br/>api.example.com]
    A --> D[连接池3<br/>httpbin.org]
    
    B --> E[连接1 空闲]
    B --> F[连接2 使用中]
    B --> G[连接3 空闲]
    end
    
    H[新请求] --> A
    A --> |复用| E
    E --> I[执行请求]
    I --> |归还| E
    
    style A fill:#e1f5fe
    style B fill:#f3e5f5
    style E fill:#e8f5e8
    style F fill:#ffcdd2
    style I fill:#fff3e0
```

**性能收益**：
- 🚀 连接复用，减少握手开销
- 🚀 并发请求支持
- 🚀 自动连接管理

## 🔧 扩展点设计

Requests提供了多个扩展点，支持自定义行为：

### 1. 自定义适配器
```python
class MyCustomAdapter(HTTPAdapter):
    def send(self, request, **kwargs):
        # 自定义发送逻辑
        return super().send(request, **kwargs)

session = Session()
session.mount('https://api.example.com', MyCustomAdapter())
```

### 2. 钩子函数
```python
def response_hook(response, *args, **kwargs):
    print(f"收到响应: {response.status_code}")

session.hooks['response'].append(response_hook)
```

### 3. 认证插件
```python
from requests.auth import AuthBase

class MyAuth(AuthBase):
    def __call__(self, request):
        # 自定义认证逻辑
        request.headers['Authorization'] = 'Bearer token'
        return request
```

这种架构设计使得Requests既简单易用又高度可扩展，是开源项目架构设计的典型范例！