# 🏗️ PyYAML 整体架构图

本文档通过Mermaid流程图详细展示PyYAML模块的整体架构设计，帮助理解YAML处理的核心机制。

## 📊 整体架构概览

```mermaid
flowchart TD
    subgraph "🎯 应用接口层"
        A1[yaml.load] --> A2[yaml.dump]
        A3[yaml.safe_load] --> A4[yaml.safe_dump]
        A5[yaml.load_all] --> A6[yaml.dump_all]
    end
    
    subgraph "🎭 表示层"
        B1[Representer] --> B2[Constructor]
        B3[SafeRepresenter] --> B4[SafeConstructor]
        B5[BaseRepresenter] --> B6[BaseConstructor]
    end
    
    subgraph "🔄 组合层"
        C1[Composer] --> C2[Node组合]
        C3[Document处理] --> C4[Anchor解析]
    end
    
    subgraph "📝 解析层"
        D1[Parser] --> D2[Event生成]
        D3[语法分析] --> D4[结构识别]
    end
    
    subgraph "🔍 扫描层"
        E1[Scanner] --> E2[Token识别]
        E3[字符处理] --> E4[位置跟踪]
    end
    
    subgraph "📤 输出层"
        F1[Emitter] --> F2[格式化输出]
        F3[缩进控制] --> F4[样式选择]
    end
    
    A1 --> B2
    A2 --> B1
    A3 --> B4
    A4 --> B3
    
    B2 --> C1
    B1 --> F1
    
    C1 --> D1
    F1 --> F2
    
    D1 --> E1
    
    style A1 fill:#e1f5fe
    style A3 fill:#e8f5e8
    style B2 fill:#fff3e0
    style C1 fill:#f3e5f5
    style D1 fill:#fff8e1
    style E1 fill:#fce4ec
```

## 🎯 核心组件说明

### 1. 🎯 应用接口层 (Application Layer)
```mermaid
classDiagram
    class ApplicationAPI {
        +load(stream, Loader)
        +dump(data, stream, Dumper)
        +safe_load(stream)
        +safe_dump(data, stream)
        +load_all(stream, Loader)
        +dump_all(documents, stream, Dumper)
    }
    
    class LoaderTypes {
        +Loader: 完整功能加载器
        +SafeLoader: 安全加载器
        +BaseLoader: 基础加载器
        +FullLoader: 完整加载器(新)
    }
    
    class DumperTypes {
        +Dumper: 完整功能转储器
        +SafeDumper: 安全转储器
        +BaseDumper: 基础转储器
    }
    
    ApplicationAPI --> LoaderTypes
    ApplicationAPI --> DumperTypes
```

**关键特性：**
- 提供统一的API接口
- 支持不同安全级别的加载器
- 处理单文档和多文档YAML

### 2. 🎭 表示层 (Representation Layer)
```mermaid
flowchart LR
    subgraph "📥 Constructor (构造器)"
        C1[BaseConstructor] --> C2[SafeConstructor]
        C2 --> C3[Constructor]
        C4[FullConstructor] --> C3
    end
    
    subgraph "📤 Representer (表示器)"
        R1[BaseRepresenter] --> R2[SafeRepresenter]
        R2 --> R3[Representer]
    end
    
    subgraph "🎨 类型映射"
        T1[标量类型] --> T2[序列类型]
        T2 --> T3[映射类型]
        T3 --> T4[自定义类型]
    end
    
    C1 --> T1
    R1 --> T1
    
    style C3 fill:#e8f5e8
    style R3 fill:#fff3e0
```

**关键机制：**
- **Constructor**: 将YAML节点转换为Python对象
- **Representer**: 将Python对象转换为YAML节点
- **类型注册**: 支持自定义类型的双向转换

### 3. 🔄 组合层 (Composition Layer)
```mermaid
sequenceDiagram
    participant P as Parser
    participant C as Composer
    participant N as Node
    participant A as AnchorResolver
    
    P->>C: 传递Events
    C->>N: 创建Node对象
    
    alt 发现Anchor
        C->>A: 注册Anchor
        A->>C: 返回Anchor引用
    end
    
    alt 发现Alias
        C->>A: 查找Anchor
        A->>C: 返回被引用Node
    end
    
    C->>C: 组合Document树
    C->>+N: 返回根Node
```

**核心功能：**
- 将解析事件组合成节点树
- 处理YAML的引用(&)和别名(*)机制
- 构建文档对象模型

### 4. 📝 解析层 (Parsing Layer)
```mermaid
stateDiagram-v2
    [*] --> StreamStart
    StreamStart --> DocumentStart
    DocumentStart --> BlockNode
    
    BlockNode --> ScalarNode
    BlockNode --> SequenceNode
    BlockNode --> MappingNode
    
    ScalarNode --> DocumentEnd
    SequenceNode --> SequenceNode
    SequenceNode --> DocumentEnd
    MappingNode --> MappingNode
    MappingNode --> DocumentEnd
    
    DocumentEnd --> DocumentStart
    DocumentEnd --> StreamEnd
    StreamEnd --> [*]
```

**解析事件类型：**
- `StreamStartEvent` / `StreamEndEvent`
- `DocumentStartEvent` / `DocumentEndEvent`
- `ScalarEvent` / `SequenceStartEvent` / `MappingStartEvent`
- `AliasEvent` / `AnchorEvent`

### 5. 🔍 扫描层 (Scanning Layer)
```mermaid
flowchart TD
    A[原始字符流] --> B[Scanner]
    
    subgraph "Token识别"
        B --> C[指令Token]
        B --> D[文档标记Token]
        B --> E[流Token]
        B --> F[块Token]
        B --> G[标量Token]
    end
    
    subgraph "特殊处理"
        H[缩进跟踪] --> I[位置记录]
        J[编码检测] --> K[错误定位]
    end
    
    C --> L[Token流]
    D --> L
    E --> L
    F --> L
    G --> L
    
    H --> B
    J --> B
    
    style B fill:#fce4ec
    style L fill:#e8f5e8
```

## 🔄 完整处理流程

```mermaid
flowchart TD
    A[YAML字符串] --> B[Scanner扫描]
    B --> C[Token流]
    C --> D[Parser解析]
    D --> E[Event流]
    E --> F[Composer组合]
    F --> G[Node树]
    G --> H[Constructor构造]
    H --> I[Python对象]
    
    J[Python对象] --> K[Representer表示]
    K --> L[Node树]
    L --> M[Emitter发射]
    M --> N[YAML字符串]
    
    subgraph "🔄 解析方向"
        A -.-> I
    end
    
    subgraph "📤 序列化方向"
        J -.-> N
    end
    
    style I fill:#e8f5e8
    style N fill:#fff3e0
```

## 🎨 设计亮点

### 1. 分层架构优势
- **职责分离**: 每层专注特定功能
- **可扩展性**: 易于添加新功能
- **可测试性**: 每层可独立测试

### 2. 流式处理支持
- **内存效率**: 处理大文件不会占用过多内存
- **实时处理**: 支持边读边处理

### 3. 安全性设计
- **多级安全**: 不同安全级别的加载器
- **类型控制**: 限制可构造的Python类型
- **代码注入防护**: 防止恶意YAML执行代码

### 4. 扩展机制
- **自定义类型**: 支持注册自定义构造器和表示器
- **钩子函数**: 提供多个扩展点
- **插件架构**: 支持第三方扩展

## 📚 深入学习建议

1. **从Scanner开始**: 理解字符到Token的转换
2. **跟踪Parser**: 观察Event的生成过程
3. **研究Composer**: 学习Node树的构建
4. **探索Constructor**: 理解类型转换机制
5. **实践扩展**: 尝试添加自定义类型支持

---

💡 **小贴士**: PyYAML的架构体现了编译器设计的经典分层思想，每一层都有清晰的输入输出接口，这种设计使得复杂的YAML处理变得模块化和可维护。