# 🎭 PyYAML 设计模式图解

本文档详细分析PyYAML中应用的各种设计模式，通过图表展示其实现原理和应用场景。

## 📊 设计模式概览

```mermaid
mindmap
  root((PyYAML设计模式))
    创建型模式
      工厂方法模式
      建造者模式
      单例模式
    结构型模式
      适配器模式
      装饰器模式
      组合模式
      外观模式
    行为型模式
      策略模式
      观察者模式
      访问者模式
      状态模式
      模板方法模式
```

## 🏭 创建型模式

### 1. 🏗️ 工厂方法模式 (Factory Method)

```mermaid
classDiagram
    class LoaderFactory {
        +create_loader(loader_type: str) Loader
        +get_safe_loader() SafeLoader
        +get_full_loader() FullLoader
    }
    
    class Loader {
        <<abstract>>
        +load(stream)
        +construct_document(node)
    }
    
    class SafeLoader {
        +load(stream)
        +construct_document(node)
        +safe_constructors: dict
    }
    
    class FullLoader {
        +load(stream)
        +construct_document(node)
        +constructors: dict
    }
    
    class BaseLoader {
        +load(stream)
        +construct_document(node)
        +base_constructors: dict
    }
    
    LoaderFactory --> Loader
    Loader <|-- SafeLoader
    Loader <|-- FullLoader
    Loader <|-- BaseLoader
    
    note for LoaderFactory "根据安全需求创建不同的加载器"
    note for SafeLoader "只支持基本YAML类型，安全性高"
    note for FullLoader "支持Python对象，功能完整"
```

**应用场景：**
```python
# PyYAML中的工厂方法使用
def load(stream, Loader=None):
    """工厂方法，根据需求创建合适的加载器"""
    if Loader is None:
        Loader = FullLoader
    
    loader = Loader(stream)
    try:
        return loader.get_single_data()
    finally:
        loader.dispose()
```

### 2. 🔨 建造者模式 (Builder)

```mermaid
sequenceDiagram
    participant Client
    participant YAMLBuilder
    participant NodeBuilder
    participant ScalarNode
    participant SequenceNode
    participant MappingNode
    
    Client->>YAMLBuilder: 开始构建
    YAMLBuilder->>NodeBuilder: create()
    
    loop 处理每个元素
        alt 标量
            NodeBuilder->>ScalarNode: build_scalar()
        else 序列
            NodeBuilder->>SequenceNode: build_sequence()
        else 映射
            NodeBuilder->>MappingNode: build_mapping()
        end
    end
    
    NodeBuilder->>YAMLBuilder: return node
    YAMLBuilder->>Client: return document
```

**实现示例：**
```python
class NodeBuilder:
    """节点建造者，逐步构建复杂的YAML节点树"""
    
    def __init__(self):
        self.anchors = {}
        self.recursive_objects = {}
    
    def build_scalar(self, tag, value, style=None):
        return ScalarNode(tag, value, style=style)
    
    def build_sequence(self, tag, value, flow_style=None):
        node = SequenceNode(tag, [], flow_style=flow_style)
        self._build_sequence_value(node, value)
        return node
    
    def build_mapping(self, tag, value, flow_style=None):
        node = MappingNode(tag, [], flow_style=flow_style)
        self._build_mapping_value(node, value)
        return node
```

## 🏗️ 结构型模式

### 1. 🔌 适配器模式 (Adapter)

```mermaid
classDiagram
    class PythonObject {
        +data: any
        +methods: list
    }
    
    class YAMLNode {
        +tag: str
        +value: any
        +start_mark: Mark
        +end_mark: Mark
    }
    
    class ConstructorAdapter {
        +construct_yaml_object(node: YAMLNode) PythonObject
        +construct_scalar(node: ScalarNode) any
        +construct_sequence(node: SequenceNode) list
        +construct_mapping(node: MappingNode) dict
    }
    
    class RepresenterAdapter {
        +represent_data(data: PythonObject) YAMLNode
        +represent_scalar(tag: str, value: str) ScalarNode
        +represent_sequence(tag: str, value: list) SequenceNode
        +represent_mapping(tag: str, value: dict) MappingNode
    }
    
    PythonObject --> ConstructorAdapter
    ConstructorAdapter --> YAMLNode
    
    PythonObject --> RepresenterAdapter
    RepresenterAdapter --> YAMLNode
    
    note for ConstructorAdapter "将YAML节点适配为Python对象"
    note for RepresenterAdapter "将Python对象适配为YAML节点"
```

### 2. 🎨 装饰器模式 (Decorator)

```mermaid
classDiagram
    class BaseConstructor {
        +construct_document(node)
        +construct_object(node)
    }
    
    class SafetyDecorator {
        -constructor: BaseConstructor
        +construct_document(node)
        +check_security(node) bool
    }
    
    class ValidationDecorator {
        -constructor: BaseConstructor
        +construct_document(node)
        +validate_structure(node) bool
    }
    
    class CachingDecorator {
        -constructor: BaseConstructor
        -cache: dict
        +construct_document(node)
        +get_from_cache(key) any
    }
    
    BaseConstructor <|-- SafetyDecorator
    BaseConstructor <|-- ValidationDecorator
    BaseConstructor <|-- CachingDecorator
    
    SafetyDecorator o-- BaseConstructor
    ValidationDecorator o-- BaseConstructor
    CachingDecorator o-- BaseConstructor
```

### 3. 🌳 组合模式 (Composite)

```mermaid
classDiagram
    class Node {
        <<abstract>>
        +tag: str
        +start_mark: Mark
        +end_mark: Mark
        +accept(visitor)
    }
    
    class ScalarNode {
        +value: str
        +style: str
        +accept(visitor)
    }
    
    class CollectionNode {
        <<abstract>>
        +flow_style: bool
        +accept(visitor)
    }
    
    class SequenceNode {
        +value: list[Node]
        +accept(visitor)
        +add_child(node: Node)
    }
    
    class MappingNode {
        +value: list[tuple[Node, Node]]
        +accept(visitor)
        +add_pair(key: Node, value: Node)
    }
    
    Node <|-- ScalarNode
    Node <|-- CollectionNode
    CollectionNode <|-- SequenceNode
    CollectionNode <|-- MappingNode
    
    SequenceNode o-- Node
    MappingNode o-- Node
    
    note for Node "组合模式的抽象组件"
    note for ScalarNode "叶子节点，不包含子节点"
    note for SequenceNode "容器节点，包含有序子节点"
    note for MappingNode "容器节点，包含键值对"
```

## 🎭 行为型模式

### 1. 🎯 策略模式 (Strategy)

```mermaid
classDiagram
    class LoadingStrategy {
        <<interface>>
        +load(stream) any
        +can_handle(content_type: str) bool
    }
    
    class SafeLoadingStrategy {
        +load(stream) any
        +can_handle(content_type: str) bool
        +allowed_types: set
    }
    
    class FullLoadingStrategy {
        +load(stream) any
        +can_handle(content_type: str) bool
        +python_objects_enabled: bool
    }
    
    class UnsafeLoadingStrategy {
        +load(stream) any
        +can_handle(content_type: str) bool
        +arbitrary_code_execution: bool
    }
    
    class YAMLLoader {
        -strategy: LoadingStrategy
        +set_strategy(strategy: LoadingStrategy)
        +load(stream) any
    }
    
    LoadingStrategy <|.. SafeLoadingStrategy
    LoadingStrategy <|.. FullLoadingStrategy
    LoadingStrategy <|.. UnsafeLoadingStrategy
    
    YAMLLoader o-- LoadingStrategy
```

**策略选择逻辑：**
```python
class LoaderContext:
    def __init__(self):
        self.strategies = {
            'safe': SafeLoadingStrategy(),
            'full': FullLoadingStrategy(),
            'unsafe': UnsafeLoadingStrategy()
        }
    
    def load(self, stream, safety_level='safe'):
        strategy = self.strategies[safety_level]
        return strategy.load(stream)
```

### 2. 👁️ 观察者模式 (Observer)

```mermaid
sequenceDiagram
    participant Parser as YAML Parser
    participant Handler1 as Error Handler
    participant Handler2 as Progress Handler
    participant Handler3 as Validation Handler
    
    Note over Parser: 开始解析YAML
    
    Parser->>Handler1: notify(ParseStartEvent)
    Parser->>Handler2: notify(ParseStartEvent)
    Parser->>Handler3: notify(ParseStartEvent)
    
    loop 解析过程中
        alt 发现错误
            Parser->>Handler1: notify(ErrorEvent)
            Handler1->>Parser: handle_error()
        end
        
        alt 解析进度更新
            Parser->>Handler2: notify(ProgressEvent)
            Handler2->>Handler2: update_progress_bar()
        end
        
        alt 需要验证
            Parser->>Handler3: notify(ValidationEvent)
            Handler3->>Parser: validate_node()
        end
    end
    
    Parser->>Handler1: notify(ParseCompleteEvent)
    Parser->>Handler2: notify(ParseCompleteEvent)
    Parser->>Handler3: notify(ParseCompleteEvent)
```

### 3. 🚶 访问者模式 (Visitor)

```mermaid
classDiagram
    class NodeVisitor {
        <<abstract>>
        +visit_scalar(node: ScalarNode)
        +visit_sequence(node: SequenceNode)
        +visit_mapping(node: MappingNode)
    }
    
    class ValidationVisitor {
        +visit_scalar(node: ScalarNode)
        +visit_sequence(node: SequenceNode)
        +visit_mapping(node: MappingNode)
        +errors: list
    }
    
    class SerializationVisitor {
        +visit_scalar(node: ScalarNode)
        +visit_sequence(node: SequenceNode)
        +visit_mapping(node: MappingNode)
        +output: str
    }
    
    class OptimizationVisitor {
        +visit_scalar(node: ScalarNode)
        +visit_sequence(node: SequenceNode)
        +visit_mapping(node: MappingNode)
        +optimized_tree: Node
    }
    
    NodeVisitor <|-- ValidationVisitor
    NodeVisitor <|-- SerializationVisitor
    NodeVisitor <|-- OptimizationVisitor
    
    class Node {
        +accept(visitor: NodeVisitor)
    }
    
    Node --> NodeVisitor
```

**访问者模式实现：**
```python
class ValidationVisitor:
    def __init__(self):
        self.errors = []
    
    def visit_scalar(self, node):
        if not self._validate_scalar_format(node.value):
            self.errors.append(f"Invalid scalar format: {node.value}")
    
    def visit_sequence(self, node):
        for item in node.value:
            item.accept(self)
    
    def visit_mapping(self, node):
        for key_node, value_node in node.value:
            key_node.accept(self)
            value_node.accept(self)
```

### 4. 📋 模板方法模式 (Template Method)

```mermaid
flowchart TD
    A[开始解析] --> B[preprocess]
    B --> C[scan_tokens]
    C --> D[parse_events]
    D --> E[compose_nodes]
    E --> F[construct_objects]
    F --> G[postprocess]
    G --> H[返回结果]
    
    subgraph "模板方法框架"
        I[BaseLoader.load] --> J["1. 预处理钩子"]
        J --> K["2. 扫描阶段"]
        K --> L["3. 解析阶段"]
        L --> M["4. 组合阶段"]
        M --> N["5. 构造阶段"]
        N --> O["6. 后处理钩子"]
    end
    
    subgraph "具体实现变化点"
        P[SafeLoader] --> Q[受限构造器]
        R[FullLoader] --> S[完整构造器]
        T[BaseLoader] --> U[基础构造器]
    end
    
    style I fill:#e1f5fe
    style P fill:#e8f5e8
    style R fill:#fff3e0
    style T fill:#f3e5f5
```

## 🔄 模式协作关系

```mermaid
graph TD
    A[工厂方法] --> B[创建加载器]
    B --> C[策略模式]
    C --> D[选择处理策略]
    D --> E[建造者模式]
    E --> F[构建节点树]
    F --> G[组合模式]
    G --> H[树形结构处理]
    H --> I[访问者模式]
    I --> J[遍历和操作]
    J --> K[装饰器模式]
    K --> L[增强功能]
    L --> M[适配器模式]
    M --> N[类型转换]
    
    style A fill:#e8f5e8
    style C fill:#fff3e0
    style E fill:#f3e5f5
    style G fill:#e1f5fe
    style I fill:#fff8e1
    style K fill:#fce4ec
    style M fill:#f1f8e9
```

## 💡 设计模式应用总结

### 🎯 核心优势

1. **灵活性**: 策略模式和工厂方法提供了灵活的配置选项
2. **扩展性**: 访问者模式和装饰器模式支持功能扩展
3. **安全性**: 多层装饰器确保安全的YAML处理
4. **性能**: 组合模式和模板方法优化了处理效率

### 🔧 实际应用建议

1. **选择合适的加载器**: 根据安全需求选择加载策略
2. **自定义访问者**: 实现特定的节点处理逻辑
3. **扩展构造器**: 添加自定义类型支持
4. **组合装饰器**: 叠加多种功能增强

### 📚 深入学习

研究这些设计模式的实现细节，有助于：
- 理解复杂软件的架构设计
- 掌握可扩展性设计原则
- 提升代码设计能力
- 学习最佳实践

---

💡 **小贴士**: PyYAML中的设计模式运用体现了"开闭原则"和"单一职责原则"，每个模式都有其特定的应用场景和解决的问题。理解这些模式有助于写出更优雅、可维护的代码。