# 📤 PyYAML 序列化流程图

本文档详细展示PyYAML从Python对象到YAML字符串的序列化流程，包括表示器、序列化器和发射器的协作机制。

## 📊 序列化流程总览

```mermaid
flowchart TD
    A[Python对象] --> B[🎨 Representer表示]
    B --> C[Node树]
    C --> D[📝 Serializer序列化]
    D --> E[Event流]
    E --> F[📤 Emitter发射]
    F --> G[YAML字符串]
    
    subgraph "🎨 表示阶段"
        H[类型识别] --> I[表示器选择]
        I --> J[Node创建]
        J --> K[引用处理]
    end
    
    subgraph "📝 序列化阶段"
        L[树遍历] --> M[Event生成]
        M --> N[Anchor分配]
        N --> O[别名处理]
    end
    
    subgraph "📤 发射阶段"
        P[Event处理] --> Q[格式选择]
        Q --> R[缩进控制]
        R --> S[字符串输出]
    end
    
    B --> H
    D --> L
    F --> P
    
    style A fill:#e1f5fe
    style G fill:#e8f5e8
    style B fill:#fff3e0
    style D fill:#f3e5f5
    style F fill:#fff8e1
```

## 🎨 第一阶段：对象表示 (Representer)

### 表示器类型系统

```mermaid
classDiagram
    class BaseRepresenter {
        +yaml_representers: dict
        +yaml_multi_representers: dict
        +represent_data(data) Node
        +represent_scalar(tag, value, style) ScalarNode
        +represent_sequence(tag, sequence, flow_style) SequenceNode
        +represent_mapping(tag, mapping, flow_style) MappingNode
    }
    
    class SafeRepresenter {
        +represent_none(data)
        +represent_bool(data)
        +represent_int(data)
        +represent_float(data)
        +represent_str(data)
        +represent_list(data)
        +represent_dict(data)
        +represent_set(data)
        +represent_date(data)
        +represent_datetime(data)
    }
    
    class Representer {
        +represent_complex(data)
        +represent_tuple(data)
        +represent_name(data)
        +represent_module(data)
        +represent_object(data)
    }
    
    BaseRepresenter <|-- SafeRepresenter
    SafeRepresenter <|-- Representer
    
    note for SafeRepresenter "安全表示器，只处理基本类型"
    note for Representer "完整表示器，支持Python对象"
```

### 类型映射和选择流程

```mermaid
flowchart TD
    A[Python对象输入] --> B{类型检查}
    
    B -->|基础类型| C[直接映射]
    B -->|容器类型| D[递归处理]
    B -->|自定义类型| E[自定义表示器]
    
    subgraph "🎯 基础类型处理"
        C --> F[None → null]
        C --> G[bool → true/false]
        C --> H[int → 整数]
        C --> I[float → 浮点数]
        C --> J[str → 字符串]
    end
    
    subgraph "📦 容器类型处理"
        D --> K[list → sequence]
        D --> L[dict → mapping]
        D --> M[set → set]
        D --> N[tuple → sequence]
    end
    
    subgraph "🔧 自定义类型处理"
        E --> O[查找注册的表示器]
        O --> P[调用自定义表示函数]
        P --> Q[生成自定义Node]
    end
    
    F --> R[ScalarNode]
    G --> R
    H --> R
    I --> R
    J --> R
    
    K --> S[SequenceNode]
    M --> S
    N --> S
    
    L --> T[MappingNode]
    
    Q --> U[CustomNode]
    
    R --> V[Node树构建]
    S --> V
    T --> V
    U --> V
    
    style A fill:#e1f5fe
    style V fill:#e8f5e8
```

## 📝 第二阶段：序列化控制 (Serializer)

### 序列化器状态管理

```mermaid
stateDiagram-v2
    [*] --> OPENED
    
    OPENED --> FIRST_DOCUMENT: 开始序列化
    
    FIRST_DOCUMENT --> DOCUMENT_ROOT: 首个文档
    DOCUMENT_ROOT --> DOCUMENT_NODE: 节点处理
    
    state DOCUMENT_NODE {
        [*] --> NODE_ANALYSIS
        
        NODE_ANALYSIS --> ANCHOR_CHECK: 检查是否需要anchor
        ANCHOR_CHECK --> ALIAS_EMIT: 已存在anchor
        ANCHOR_CHECK --> NODE_EMIT: 新节点
        
        ALIAS_EMIT --> [*]
        
        NODE_EMIT --> SCALAR_EMIT: ScalarNode
        NODE_EMIT --> SEQUENCE_EMIT: SequenceNode  
        NODE_EMIT --> MAPPING_EMIT: MappingNode
        
        SCALAR_EMIT --> [*]
        
        SEQUENCE_EMIT --> SEQUENCE_ITEMS
        SEQUENCE_ITEMS --> NODE_ANALYSIS: 递归处理项
        SEQUENCE_ITEMS --> SEQUENCE_END
        SEQUENCE_END --> [*]
        
        MAPPING_EMIT --> MAPPING_PAIRS
        MAPPING_PAIRS --> NODE_ANALYSIS: 递归处理键值
        MAPPING_PAIRS --> MAPPING_END
        MAPPING_END --> [*]
    }
    
    DOCUMENT_NODE --> DOCUMENT_END: 文档完成
    DOCUMENT_END --> NEXT_DOCUMENT: 多文档
    DOCUMENT_END --> CLOSED: 单文档
    
    NEXT_DOCUMENT --> DOCUMENT_ROOT: 处理下一个
    
    CLOSED --> [*]
```

### Anchor和Alias处理机制

```mermaid
sequenceDiagram
    participant O as Python对象
    participant S as Serializer
    participant A as AnchorGenerator
    participant E as EventEmitter
    
    O->>S: 序列化请求
    S->>S: 检查对象引用计数
    
    alt 首次遇到对象
        S->>A: 是否需要anchor?
        A->>S: 生成anchor名称
        S->>S: 记录对象->anchor映射
        S->>E: emit(NodeEvent with anchor)
        
    else 重复遇到对象
        S->>S: 查找已分配的anchor
        S->>E: emit(AliasEvent)
        Note over S,E: 避免重复序列化相同对象
        
    else 简单对象(无引用)
        S->>E: emit(NodeEvent without anchor)
    end
    
    E->>E: 生成Event流
```

## 📤 第三阶段：YAML发射 (Emitter)

### 发射器输出格式控制

```mermaid
flowchart TD
    A[Event流输入] --> B[Emitter]
    
    subgraph "🎨 样式选择"
        B --> C{输出样式}
        
        C -->|块样式| D[Block Style]
        C -->|流样式| E[Flow Style]
        C -->|自动选择| F[Auto Style]
    end
    
    subgraph "📏 块样式格式化"
        D --> G[缩进计算]
        G --> H[换行控制]
        H --> I[列对齐]
        I --> J[块输出]
    end
    
    subgraph "🌊 流样式格式化"
        E --> K[紧凑格式]
        K --> L[分隔符插入]
        L --> M[单行输出]
    end
    
    subgraph "🤖 自动样式选择"
        F --> N[内容分析]
        N --> O[复杂度评估]
        O --> P[最优样式选择]
        P --> D
        P --> E
    end
    
    J --> Q[YAML字符串]
    M --> Q
    
    style B fill:#e1f5fe
    style Q fill:#e8f5e8
```

### 缩进和格式控制

```mermaid
flowchart LR
    subgraph "📐 缩进控制"
        A1[indent: 缩进空格数] --> A2[default: 2]
        A3[width: 行宽限制] --> A4[default: 80]
        A5[allow_unicode: Unicode字符] --> A6[default: True]
    end
    
    subgraph "🎨 样式控制"
        B1[default_style: 默认样式] --> B2[None|'|'|'>']
        B3[default_flow_style: 流样式] --> B4[None|True|False]
        B5[canonical: 规范格式] --> B6[default: False]
    end
    
    subgraph "📝 标量样式"
        C1[plain: 普通样式] --> C2[key: value]
        C3[single: 单引号] --> C4['value']
        C5[double: 双引号] --> C6["value"]
        C7[literal: 字面样式] --> C8[|\n  multiline]
        C9[folded: 折叠样式] --> C10[>\n  folded line]
    end
    
    A1 --> D[格式化输出]
    A3 --> D
    A5 --> D
    B1 --> D
    B3 --> D
    B5 --> D
    C1 --> D
    C3 --> D
    C5 --> D
    C7 --> D
    C9 --> D
    
    style D fill:#e8f5e8
```

## 🔄 完整序列化示例

### 示例Python对象

```python
# 复杂的Python数据结构
config = {
    'database': {
        'host': 'localhost',
        'port': 5432,
        'credentials': ['user', 'password']
    },
    'servers': [
        {'name': 'web-1', 'config': None},  # 将引用database配置
        {'name': 'worker-1', 'config': None}
    ],
    'settings': {
        'debug': True,
        'timeout': 30.5,
        'features': {'auth', 'logging', 'monitoring'}
    }
}

# 设置共享引用
db_config = config['database']
config['servers'][0]['config'] = db_config
config['servers'][1]['config'] = db_config
```

### 分阶段处理跟踪

```mermaid
sequenceDiagram
    participant P as Python对象
    participant R as Representer
    participant S as Serializer
    participant E as Emitter
    participant Y as YAML输出
    
    P->>R: config对象
    
    Note over R: 表示阶段
    R->>R: represent_dict(config)
    R->>R: represent_dict(database)
    R->>R: represent_str('localhost')
    R->>R: represent_int(5432)
    R->>R: represent_list(credentials)
    R->>R: detect shared reference
    R->>S: Node树 (带anchor标记)
    
    Note over S: 序列化阶段
    S->>S: DocumentStartEvent
    S->>S: MappingStartEvent
    S->>S: ScalarEvent(key="database")
    S->>S: MappingStartEvent(anchor="id001")
    S->>S: serialize nested structure...
    S->>S: AliasEvent(anchor="id001") # 引用
    S->>E: Event流
    
    Note over E: 发射阶段
    E->>E: 选择块样式
    E->>E: 计算缩进
    E->>E: 格式化anchor: &id001
    E->>E: 格式化alias: *id001
    E->>Y: YAML字符串
    
    Y->>Y: 完整格式化的YAML
```

## 💡 序列化优化技巧

### 1. 性能优化策略

```mermaid
mindmap
  root((序列化优化))
    内存优化
      对象池复用
      惰性序列化
      引用计数优化
    速度优化
      类型缓存
      表示器预编译
      批量处理
    输出优化
      流式输出
      缓冲区管理
      压缩选项
```

### 2. 自定义表示器实现

```python
class CustomRepresenter(SafeRepresenter):
    def represent_custom_class(self, data):
        """自定义类的表示器"""
        return self.represent_mapping(
            '!custom',
            {
                'type': data.__class__.__name__,
                'data': data.__dict__
            }
        )
    
    def represent_decimal(self, data):
        """Decimal类型的表示器"""
        return self.represent_scalar(
            '!decimal',
            str(data)
        )

# 注册自定义表示器
CustomRepresenter.add_representer(
    MyCustomClass, 
    CustomRepresenter.represent_custom_class
)
```

---

💡 **小贴士**: PyYAML的序列化过程是解析的逆向操作，理解这个过程有助于：
- 控制输出格式
- 优化序列化性能  
- 实现自定义类型支持
- 处理复杂的对象引用关系