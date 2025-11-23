# 📦 PyYAML 核心模块详解

本文档深入分析PyYAML的核心模块结构，展示各模块的职责分工和协作关系。

## 📊 模块总览

```mermaid
flowchart TD
    subgraph "🎯 核心接口模块"
        A1[yaml.__init__] --> A2[公共API]
        A3[loader.py] --> A4[加载器集合]
        A5[dumper.py] --> A6[转储器集合]
    end
    
    subgraph "🔍 底层处理模块"
        B1[scanner.py] --> B2[词法分析]
        B3[parser.py] --> B4[语法分析]
        B5[composer.py] --> B6[文档组合]
    end
    
    subgraph "🎭 转换模块"
        C1[constructor.py] --> C2[节点→对象]
        C3[representer.py] --> C4[对象→节点]
        C5[resolver.py] --> C6[标签解析]
    end
    
    subgraph "📤 输出模块"
        D1[emitter.py] --> D2[YAML输出]
        D3[serializer.py] --> D4[序列化控制]
    end
    
    subgraph "🔧 支撑模块"
        E1[nodes.py] --> E2[节点定义]
        E3[events.py] --> E4[事件定义]
        E5[tokens.py] --> E6[令牌定义]
        E7[error.py] --> E8[异常定义]
    end
    
    A1 --> B1
    A3 --> C1
    A5 --> C3
    
    B1 --> B3
    B3 --> B5
    B5 --> C1
    
    C3 --> D3
    D3 --> D1
    
    style A1 fill:#e1f5fe
    style B1 fill:#fce4ec
    style C1 fill:#e8f5e8
    style D1 fill:#fff3e0
    style E1 fill:#f3e5f5
```

## 🎯 核心接口模块

### 1. 📋 yaml.__init__.py - 统一入口

```mermaid
classDiagram
    class YAMLModule {
        +load(stream, Loader) any
        +load_all(stream, Loader) Iterator
        +safe_load(stream) any
        +safe_load_all(stream) Iterator
        +full_load(stream) any
        +unsafe_load(stream) any
        +dump(data, stream, Dumper) str
        +dump_all(documents, stream, Dumper) str
        +safe_dump(data, stream) str
        +safe_dump_all(documents, stream) str
        +add_constructor(tag, constructor)
        +add_representer(data_type, representer)
    }
    
    class VersionInfo {
        +version: str
        +version_info: tuple
        +yaml_version: str
    }
    
    class DefaultLoaders {
        +Loader: type
        +SafeLoader: type
        +FullLoader: type
        +UnsafeLoader: type
    }
    
    class DefaultDumpers {
        +Dumper: type
        +SafeDumper: type
    }
    
    YAMLModule --> VersionInfo
    YAMLModule --> DefaultLoaders
    YAMLModule --> DefaultDumpers
```

**关键功能说明：**
```python
# 主要API接口
def load(stream, Loader=None):
    """加载单个YAML文档"""
    if Loader is None:
        warnings.warn(UnsafeLoaderWarning)
        Loader = FullLoader
    
    loader = Loader(stream)
    try:
        return loader.get_single_data()
    finally:
        loader.dispose()

def dump(data, stream=None, **kwds):
    """转储数据为YAML格式"""
    return dump_all([data], stream, **kwds)
```

### 2. 🏗️ loader.py - 加载器定义

```mermaid
classDiagram
    class BaseLoader {
        +yaml_constructors: dict
        +yaml_multi_constructors: dict
        +compose_document() Node
        +construct_document(node) any
        +construct_object(node, deep) any
    }
    
    class SafeLoader {
        +yaml_constructors: dict
        +construct_yaml_null(node)
        +construct_yaml_bool(node)
        +construct_yaml_int(node)
        +construct_yaml_float(node)
        +construct_yaml_str(node)
        +construct_yaml_seq(node)
        +construct_yaml_map(node)
    }
    
    class FullLoader {
        +construct_python_name(node)
        +construct_python_module(node)
        +construct_python_object(node)
        +construct_python_object_apply(node)
        +construct_python_object_new(node)
    }
    
    class UnsafeLoader {
        +construct_python_name(node)
        +construct_python_module(node)
        +construct_python_object(node)
        +construct_python_object_apply(node)
        +construct_python_object_new(node)
        +construct_python_tuple(node)
    }
    
    BaseLoader <|-- SafeLoader
    SafeLoader <|-- FullLoader
    FullLoader <|-- UnsafeLoader
    
    note for SafeLoader "仅支持基本YAML类型，安全性最高"
    note for FullLoader "支持Python对象但有限制，推荐使用"
    note for UnsafeLoader "支持任意Python对象，谨慎使用"
```

## 🔍 底层处理模块

### 1. 🔎 scanner.py - 词法扫描器

```mermaid
stateDiagram-v2
    [*] --> STREAM_START
    
    STREAM_START --> BLOCK_SEQUENCE_START: 检测到序列
    STREAM_START --> BLOCK_MAPPING_START: 检测到映射
    STREAM_START --> SCALAR: 检测到标量
    
    BLOCK_SEQUENCE_START --> BLOCK_ENTRY: "-"符号
    BLOCK_ENTRY --> SCALAR: 值
    BLOCK_ENTRY --> BLOCK_SEQUENCE_START: 嵌套序列
    BLOCK_ENTRY --> BLOCK_MAPPING_START: 嵌套映射
    
    BLOCK_MAPPING_START --> KEY: key标记
    KEY --> SCALAR: 键名
    SCALAR --> VALUE: ":"符号
    VALUE --> SCALAR: 值
    VALUE --> BLOCK_SEQUENCE_START: 序列值
    VALUE --> BLOCK_MAPPING_START: 映射值
    
    SCALAR --> STREAM_END: 文档结束
    BLOCK_SEQUENCE_START --> STREAM_END: 序列结束
    BLOCK_MAPPING_START --> STREAM_END: 映射结束
    
    STREAM_END --> [*]
```

**核心令牌类型：**
```python
class Scanner:
    def scan_token(self):
        """扫描下一个令牌"""
        self.fetch_more_tokens()
        if self.tokens:
            return self.tokens.pop(0)
    
    def check_token(self, *choices):
        """检查当前令牌类型"""
        while self.need_more_tokens():
            self.fetch_more_tokens()
        if self.tokens:
            if not choices:
                return True
            for choice in choices:
                if isinstance(self.tokens[0], choice):
                    return True
        return False
```

### 2. 📝 parser.py - 语法解析器

```mermaid
sequenceDiagram
    participant S as Scanner
    participant P as Parser
    participant E as EventQueue
    
    loop 解析循环
        P->>S: get_token()
        S->>P: return Token
        
        alt StreamStartToken
            P->>E: StreamStartEvent
        else DocumentStartToken
            P->>E: DocumentStartEvent
        else ScalarToken
            P->>E: ScalarEvent
        else SequenceStartToken
            P->>E: SequenceStartEvent
            loop 解析序列项
                P->>S: get_token()
                S->>P: return Token
                P->>E: ItemEvent
            end
            P->>E: SequenceEndEvent
        else MappingStartToken
            P->>E: MappingStartEvent
            loop 解析键值对
                P->>S: get_token()
                S->>P: return Token
                P->>E: KeyEvent
                P->>E: ValueEvent
            end
            P->>E: MappingEndEvent
        end
    end
```

### 3. 🔄 composer.py - 文档组合器

```mermaid
flowchart TD
    A[Event流] --> B[Composer]
    
    subgraph "节点组合过程"
        B --> C{事件类型}
        
        C -->|StreamStart| D[初始化文档]
        C -->|DocumentStart| E[开始文档组合]
        C -->|Scalar| F[创建标量节点]
        C -->|SequenceStart| G[创建序列节点]
        C -->|MappingStart| H[创建映射节点]
        C -->|Alias| I[处理别名引用]
        
        F --> J[添加到父节点]
        G --> K[递归处理子节点]
        H --> L[递归处理键值对]
        I --> M[解析锚点引用]
        
        K --> J
        L --> J
        M --> J
        
        J --> N[完成节点]
    end
    
    N --> O[返回文档树]
    
    style B fill:#e1f5fe
    style F fill:#e8f5e8
    style G fill:#fff3e0
    style H fill:#f3e5f5
```

## 🎭 转换模块

### 1. 🏗️ constructor.py - 构造器

```mermaid
classDiagram
    class BaseConstructor {
        +yaml_constructors: dict
        +yaml_multi_constructors: dict
        +constructed_objects: dict
        +recursive_objects: dict
        +construct_object(node, deep=False) any
        +construct_scalar(node) any
        +construct_sequence(node, deep=False) list
        +construct_mapping(node, deep=False) dict
    }
    
    class Constructor {
        +construct_python_str(node)
        +construct_python_unicode(node)
        +construct_python_bytes(node)
        +construct_python_long(node)
        +construct_python_complex(node)
        +construct_python_tuple(node)
        +construct_python_set(node)
        +construct_python_name(node)
        +construct_python_module(node)
        +construct_python_object(node)
    }
    
    class SafeConstructor {
        +construct_yaml_null(node)
        +construct_yaml_bool(node)
        +construct_yaml_int(node)
        +construct_yaml_float(node)
        +construct_yaml_binary(node)
        +construct_yaml_timestamp(node)
        +construct_yaml_omap(node)
        +construct_yaml_pairs(node)
        +construct_yaml_set(node)
    }
    
    BaseConstructor <|-- SafeConstructor
    SafeConstructor <|-- Constructor
    
    note for BaseConstructor "提供构造框架和基础功能"
    note for SafeConstructor "安全的YAML类型构造器"
    note for Constructor "完整的Python对象构造器"
```

**构造器注册机制：**
```python
class ConstructorMeta:
    """构造器注册装饰器"""
    
    @staticmethod
    def register(tag, constructor_class=None):
        def wrapper(constructor_func):
            if constructor_class is None:
                BaseConstructor.add_constructor(tag, constructor_func)
            else:
                constructor_class.add_constructor(tag, constructor_func)
            return constructor_func
        return wrapper

# 使用示例
@ConstructorMeta.register('!person')
def construct_person(loader, node):
    return Person(**loader.construct_mapping(node))
```

### 2. 🎨 representer.py - 表示器

```mermaid
flowchart LR
    subgraph "Python对象类型"
        A1[str] --> B1[represent_str]
        A2[int] --> B2[represent_int]
        A3[float] --> B3[represent_float]
        A4[list] --> B4[represent_list]
        A5[dict] --> B5[represent_dict]
        A6[tuple] --> B6[represent_tuple]
        A7[set] --> B7[represent_set]
        A8[datetime] --> B8[represent_datetime]
        A9[Custom Object] --> B9[represent_object]
    end
    
    subgraph "YAML节点类型"
        B1 --> C1[ScalarNode]
        B2 --> C1
        B3 --> C1
        B4 --> C2[SequenceNode]
        B5 --> C3[MappingNode]
        B6 --> C2
        B7 --> C2
        B8 --> C1
        B9 --> C3
    end
    
    C1 --> D[YAML输出]
    C2 --> D
    C3 --> D
    
    style A9 fill:#fff3e0
    style B9 fill:#e8f5e8
    style C3 fill:#f3e5f5
```

## 📤 输出模块

### 1. 📝 serializer.py - 序列化器

```mermaid
sequenceDiagram
    participant D as Data
    participant S as Serializer
    participant R as Representer
    participant E as Emitter
    
    D->>S: serialize()
    S->>S: open()
    
    loop 处理每个文档
        S->>R: represent_data(document)
        R->>R: 选择合适的representer
        R->>S: return Node
        
        S->>S: serialize_node(node)
        
        alt 首次遇到对象
            S->>S: 分配anchor (如果需要)
        else 重复对象
            S->>E: emit(AliasEvent)
        end
        
        S->>E: emit(appropriate_event)
    end
    
    S->>S: close()
```

### 2. 📤 emitter.py - 发射器

```mermaid
stateDiagram-v2
    [*] --> STREAM_START
    
    STREAM_START --> FIRST_DOCUMENT_START
    FIRST_DOCUMENT_START --> DOCUMENT_START
    
    DOCUMENT_START --> FIRST_FLOW_SEQUENCE_ITEM: 流式序列
    DOCUMENT_START --> FIRST_BLOCK_SEQUENCE_ITEM: 块式序列
    DOCUMENT_START --> FIRST_FLOW_MAPPING_KEY: 流式映射
    DOCUMENT_START --> FIRST_BLOCK_MAPPING_KEY: 块式映射
    DOCUMENT_START --> SIMPLE_KEY: 简单键
    
    state 序列处理 {
        FIRST_FLOW_SEQUENCE_ITEM --> FLOW_SEQUENCE_ITEM
        FLOW_SEQUENCE_ITEM --> FLOW_SEQUENCE_ITEM: 更多项目
        
        FIRST_BLOCK_SEQUENCE_ITEM --> BLOCK_SEQUENCE_ITEM
        BLOCK_SEQUENCE_ITEM --> BLOCK_SEQUENCE_ITEM: 更多项目
    }
    
    state 映射处理 {
        FIRST_FLOW_MAPPING_KEY --> FLOW_MAPPING_KEY
        FLOW_MAPPING_KEY --> FLOW_MAPPING_VALUE
        FLOW_MAPPING_VALUE --> FLOW_MAPPING_KEY: 更多键值对
        
        FIRST_BLOCK_MAPPING_KEY --> BLOCK_MAPPING_KEY
        BLOCK_MAPPING_KEY --> BLOCK_MAPPING_VALUE
        BLOCK_MAPPING_VALUE --> BLOCK_MAPPING_KEY: 更多键值对
    }
    
    FLOW_SEQUENCE_ITEM --> DOCUMENT_END: 序列结束
    BLOCK_SEQUENCE_ITEM --> DOCUMENT_END: 序列结束
    FLOW_MAPPING_VALUE --> DOCUMENT_END: 映射结束
    BLOCK_MAPPING_VALUE --> DOCUMENT_END: 映射结束
    SIMPLE_KEY --> DOCUMENT_END: 标量结束
    
    DOCUMENT_END --> DOCUMENT_START: 更多文档
    DOCUMENT_END --> STREAM_END: 流结束
    STREAM_END --> [*]
```

## 🔧 支撑模块详解

### 1. 🎯 nodes.py - 节点定义

```mermaid
classDiagram
    class Node {
        <<abstract>>
        +tag: str
        +start_mark: Mark
        +end_mark: Mark
        +flow_style: bool
        +merge_mapping(node) bool
    }
    
    class ScalarNode {
        +value: str
        +style: str
        +plain: bool
    }
    
    class CollectionNode {
        <<abstract>>
        +flow_style: bool
    }
    
    class SequenceNode {
        +value: list[Node]
        +flow_style: bool
    }
    
    class MappingNode {
        +value: list[tuple[Node, Node]]
        +flow_style: bool
        +merge: list[MappingNode]
    }
    
    Node <|-- ScalarNode
    Node <|-- CollectionNode
    CollectionNode <|-- SequenceNode
    CollectionNode <|-- MappingNode
    
    class Mark {
        +name: str
        +index: int
        +line: int
        +column: int
        +buffer: str
        +pointer: int
    }
    
    Node --> Mark
```

### 2. ⚡ events.py - 事件定义

```mermaid
classDiagram
    class Event {
        <<abstract>>
        +start_mark: Mark
        +end_mark: Mark
    }
    
    class NodeEvent {
        <<abstract>>
        +anchor: str
        +tag: str
    }
    
    class CollectionStartEvent {
        <<abstract>>
        +flow_style: bool
    }
    
    class StreamStartEvent {
        +encoding: str
    }
    
    class StreamEndEvent
    
    class DocumentStartEvent {
        +explicit: bool
        +version: tuple
        +tags: dict
    }
    
    class DocumentEndEvent {
        +explicit: bool
    }
    
    class ScalarEvent {
        +value: str
        +plain_implicit: bool
        +quoted_implicit: bool
        +style: str
    }
    
    class SequenceStartEvent {
        +implicit: bool
    }
    
    class SequenceEndEvent
    
    class MappingStartEvent {
        +implicit: bool
    }
    
    class MappingEndEvent
    
    class AliasEvent {
        +anchor: str
    }
    
    Event <|-- StreamStartEvent
    Event <|-- StreamEndEvent
    Event <|-- DocumentStartEvent
    Event <|-- DocumentEndEvent
    Event <|-- NodeEvent
    
    NodeEvent <|-- ScalarEvent
    NodeEvent <|-- CollectionStartEvent
    NodeEvent <|-- AliasEvent
    
    CollectionStartEvent <|-- SequenceStartEvent
    CollectionStartEvent <|-- MappingStartEvent
    
    Event <|-- SequenceEndEvent
    Event <|-- MappingEndEvent
```

## 🔄 模块协作流程

```mermaid
sequenceDiagram
    participant API as yaml.load()
    participant L as Loader
    participant S as Scanner
    participant P as Parser
    participant C as Composer
    participant Con as Constructor
    
    API->>L: 创建加载器实例
    L->>S: 初始化扫描器
    L->>P: 初始化解析器
    L->>C: 初始化组合器
    L->>Con: 初始化构造器
    
    loop 解析循环
        L->>S: scan_token()
        S->>L: return Token
        
        L->>P: parse_event(token)
        P->>L: return Event
        
        L->>C: compose_node(event)
        C->>L: return Node
        
        L->>Con: construct_object(node)
        Con->>L: return Python Object
    end
    
    L->>API: return result
```

## 💡 模块设计亮点

### 🎯 单一职责原则
- 每个模块专注于特定功能
- 清晰的接口边界
- 易于测试和维护

### 🔄 流水线架构
- 数据在模块间有序流动
- 每个阶段都有明确的输入输出
- 支持流式处理大文件

### 🎨 插件化设计
- 构造器和表示器可以动态注册
- 支持自定义类型扩展
- 灵活的配置机制

### 🛡️ 安全性保障
- 多层安全检查
- 不同安全级别的加载器
- 防止代码注入攻击

---

💡 **小贴士**: 理解PyYAML的模块结构有助于：
- 调试YAML处理问题
- 扩展自定义功能
- 优化性能瓶颈
- 学习软件架构设计

建议按照数据流向依次学习各模块，从Scanner开始，逐步深入到Constructor，这样能更好地理解整个处理流程。