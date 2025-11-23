# ⚠️ PyYAML 错误处理机制

本文档详细分析PyYAML的异常体系和错误处理策略，帮助开发者更好地诊断和处理YAML相关问题。

## 📊 异常体系概览

```mermaid
classDiagram
    class YAMLError {
        <<abstract>>
        +problem: str
        +problem_mark: Mark
        +note: str
        +warn: classmethod
    }
    
    class MarkedYAMLError {
        +problem_mark: Mark
        +context_mark: Mark
        +context: str
        +get_snippet() str
        +get_context_snippet() str
    }
    
    class ReaderError {
        +name: str
        +character: int
        +position: int
        +encoding: str
        +reason: str
    }
    
    class ScannerError {
        +problem: str
        +problem_mark: Mark
        +context: str
        +context_mark: Mark
    }
    
    class ParserError {
        +problem: str
        +problem_mark: Mark
        +context: str
        +context_mark: Mark
    }
    
    class ComposerError {
        +problem: str
        +problem_mark: Mark
        +context: str
        +context_mark: Mark
    }
    
    class ConstructorError {
        +problem: str
        +problem_mark: Mark
        +context: str
        +context_mark: Mark
    }
    
    class RepresenterError {
        +problem: str
    }
    
    class SerializerError {
        +problem: str
    }
    
    class EmitterError {
        +problem: str
    }
    
    Exception <|-- YAMLError
    YAMLError <|-- MarkedYAMLError
    YAMLError <|-- RepresenterError
    YAMLError <|-- SerializerError
    YAMLError <|-- EmitterError
    
    MarkedYAMLError <|-- ReaderError
    MarkedYAMLError <|-- ScannerError
    MarkedYAMLError <|-- ParserError
    MarkedYAMLError <|-- ComposerError
    MarkedYAMLError <|-- ConstructorError
    
    note for YAMLError "所有YAML相关异常的基类"
    note for MarkedYAMLError "包含位置信息的异常基类"
```

## 🔍 错误发生阶段映射

```mermaid
flowchart TD
    A[YAML字符串] --> B[🔍 Scanner]
    B --> C[📝 Parser] 
    C --> D[🔄 Composer]
    D --> E[🏗️ Constructor]
    E --> F[Python对象]
    
    G[Python对象] --> H[🎨 Representer]
    H --> I[📤 Serializer]
    I --> J[📄 Emitter]
    J --> K[YAML字符串]
    
    subgraph "⚠️ 解析阶段错误"
        B -.-> L[ReaderError]
        B -.-> M[ScannerError]
        C -.-> N[ParserError]
        D -.-> O[ComposerError]
        E -.-> P[ConstructorError]
    end
    
    subgraph "📤 序列化阶段错误"
        H -.-> Q[RepresenterError]
        I -.-> R[SerializerError]
        J -.-> S[EmitterError]
    end
    
    style L fill:#ffebee
    style M fill:#ffebee
    style N fill:#ffebee
    style O fill:#ffebee
    style P fill:#ffebee
    style Q fill:#fff3e0
    style R fill:#fff3e0
    style S fill:#fff3e0
```

## 🔍 具体错误类型分析

### 1. ReaderError - 字符编码错误

```mermaid
flowchart TD
    A[字节流输入] --> B{编码检测}
    
    B -->|UTF-8| C[正常解码]
    B -->|UTF-16| D[BOM检测]
    B -->|其他编码| E[编码转换]
    B -->|无效字符| F[ReaderError]
    
    C --> G[字符流输出]
    D --> G
    E --> G
    
    F --> H[错误详情]
    H --> I[字符位置]
    H --> J[编码信息]
    H --> K[建议解决方案]
    
    style F fill:#ffebee
    style H fill:#fff3e0
```

**常见ReaderError场景：**
```python
# 示例：编码错误
try:
    with open('file.yaml', 'r', encoding='ascii') as f:
        yaml.safe_load(f)  # 文件包含非ASCII字符
except yaml.ReaderError as e:
    print(f"编码错误: {e}")
    print(f"位置: 第{e.position}个字符")
    print(f"字符: {e.character}")
```

### 2. ScannerError - 词法分析错误

```mermaid
stateDiagram-v2
    [*] --> SCANNING
    
    SCANNING --> TAB_ERROR: 发现Tab字符
    SCANNING --> INDENT_ERROR: 缩进错误
    SCANNING --> QUOTE_ERROR: 引号不匹配
    SCANNING --> ESCAPE_ERROR: 转义字符错误
    SCANNING --> TOKEN_ERROR: 无效Token
    
    TAB_ERROR --> ERROR_DETAILS
    INDENT_ERROR --> ERROR_DETAILS
    QUOTE_ERROR --> ERROR_DETAILS
    ESCAPE_ERROR --> ERROR_DETAILS
    TOKEN_ERROR --> ERROR_DETAILS
    
    ERROR_DETAILS --> CONTEXT_INFO
    CONTEXT_INFO --> SUGGESTION
    
    SCANNING --> SUCCESS: 扫描成功
    SUCCESS --> [*]
    SUGGESTION --> [*]
```

**ScannerError示例：**
```yaml
# 错误的YAML - 混合Tab和空格
key1: value1
\tkey2: value2  # Tab字符导致ScannerError

# 错误的YAML - 引号不匹配  
key: "unclosed string

# 错误的YAML - 无效转义
key: "invalid \z escape"
```

### 3. ParserError - 语法分析错误

```mermaid
sequenceDiagram
    participant T as Token流
    participant P as Parser
    participant R as 语法规则
    participant E as 错误处理
    
    T->>P: 输入Token
    P->>R: 匹配语法规则
    
    alt 语法匹配成功
        R->>P: 返回解析结果
        P->>P: 继续解析
    else 语法不匹配
        R->>E: 触发ParserError
        E->>E: 收集错误上下文
        E->>E: 生成错误信息
        E->>P: 抛出异常
    end
```

**ParserError常见场景：**
```yaml
# 序列语法错误
- item1
- item2
  - nested  # 缩进不正确

# 映射语法错误
key1: value1
key2  # 缺少冒号

# 流式语法错误
[item1, item2, ]  # 多余的逗号
```

### 4. ConstructorError - 构造错误

```mermaid
flowchart TD
    A[Node节点] --> B[Constructor]
    
    subgraph "🎯 构造过程"
        B --> C{标签类型}
        
        C -->|已知标签| D[查找构造器]
        C -->|未知标签| E[ConstructorError]
        
        D --> F{构造器存在}
        F -->|存在| G[执行构造]
        F -->|不存在| E
        
        G --> H{构造成功}
        H -->|成功| I[返回对象]
        H -->|失败| J[ConstructorError]
    end
    
    E --> K[错误处理]
    J --> K
    
    K --> L[错误上下文]
    K --> M[节点信息]
    K --> N[构造建议]
    
    style E fill:#ffebee
    style J fill:#ffebee
    style K fill:#fff3e0
```

## 🛠️ 错误处理最佳实践

### 1. 分层错误处理策略

```mermaid
flowchart TD
    A[YAML操作] --> B{捕获异常类型}
    
    B -->|ReaderError| C[编码问题处理]
    B -->|ScannerError| D[词法问题处理]
    B -->|ParserError| E[语法问题处理]
    B -->|ConstructorError| F[构造问题处理]
    B -->|其他YAMLError| G[通用错误处理]
    
    C --> H[编码转换/检测]
    D --> I[格式修正建议]
    E --> J[语法修复建议]
    F --> K[类型转换处理]
    G --> L[记录日志]
    
    H --> M[重试机制]
    I --> M
    J --> M
    K --> M
    L --> M
    
    M --> N[错误恢复]
    M --> O[优雅降级]
    
    style B fill:#e1f5fe
    style M fill:#e8f5e8
```

### 2. 实用错误处理代码模板

```python
def safe_yaml_load(file_path, encoding='utf-8'):
    """安全的YAML加载函数，包含完整错误处理"""
    try:
        with open(file_path, 'r', encoding=encoding) as f:
            return yaml.safe_load(f)
            
    except yaml.ReaderError as e:
        print(f"编码错误: {e}")
        # 尝试不同编码
        for enc in ['utf-8', 'utf-16', 'latin1']:
            try:
                with open(file_path, 'r', encoding=enc) as f:
                    return yaml.safe_load(f)
            except:
                continue
        raise
        
    except yaml.ScannerError as e:
        print(f"词法错误: {e}")
        print(f"问题位置: 第{e.problem_mark.line + 1}行, 第{e.problem_mark.column + 1}列")
        if e.context_mark:
            print(f"上下文: 第{e.context_mark.line + 1}行")
        raise
        
    except yaml.ParserError as e:
        print(f"语法错误: {e}")
        print(f"问题位置: 第{e.problem_mark.line + 1}行, 第{e.problem_mark.column + 1}列")
        print("建议检查YAML语法是否正确")
        raise
        
    except yaml.ConstructorError as e:
        print(f"构造错误: {e}")
        print(f"问题位置: 第{e.problem_mark.line + 1}行, 第{e.problem_mark.column + 1}列")
        print("建议使用safe_load()而非load()")
        raise
        
    except yaml.YAMLError as e:
        print(f"YAML处理错误: {e}")
        raise
        
    except Exception as e:
        print(f"其他错误: {e}")
        raise
```

### 3. 错误诊断工具

```python
def diagnose_yaml_error(yaml_content):
    """YAML错误诊断工具"""
    try:
        yaml.safe_load(yaml_content)
        return "YAML格式正确"
        
    except yaml.YAMLError as e:
        diagnosis = {
            'error_type': type(e).__name__,
            'message': str(e),
            'suggestions': []
        }
        
        if hasattr(e, 'problem_mark') and e.problem_mark:
            diagnosis['line'] = e.problem_mark.line + 1
            diagnosis['column'] = e.problem_mark.column + 1
            diagnosis['snippet'] = e.problem_mark.get_snippet()
            
        # 根据错误类型提供建议
        if isinstance(e, yaml.ScannerError):
            if 'tab' in str(e).lower():
                diagnosis['suggestions'].append('将Tab字符替换为空格')
            if 'indent' in str(e).lower():
                diagnosis['suggestions'].append('检查缩进是否一致')
                
        elif isinstance(e, yaml.ParserError):
            diagnosis['suggestions'].append('检查YAML语法是否正确')
            diagnosis['suggestions'].append('确认冒号、短横线等符号使用正确')
            
        elif isinstance(e, yaml.ConstructorError):
            diagnosis['suggestions'].append('使用safe_load()替代load()')
            diagnosis['suggestions'].append('检查自定义标签是否正确')
            
        return diagnosis
```

## 🔧 预防性错误处理

### 1. YAML验证器

```mermaid
flowchart TD
    A[YAML输入] --> B[预验证]
    
    subgraph "🔍 预验证检查"
        B --> C[编码检查]
        B --> D[基础语法检查]
        B --> E[结构完整性检查]
        B --> F[安全性检查]
    end
    
    C --> G{通过检查}
    D --> G
    E --> G
    F --> G
    
    G -->|通过| H[安全加载]
    G -->|失败| I[错误报告]
    
    H --> J[成功结果]
    I --> K[修复建议]
    
    style G fill:#e1f5fe
    style J fill:#e8f5e8
    style I fill:#ffebee
```

### 2. 配置文件模板验证

```python
class YAMLValidator:
    def __init__(self, schema):
        self.schema = schema
    
    def validate(self, yaml_content):
        """验证YAML内容是否符合预期模式"""
        try:
            data = yaml.safe_load(yaml_content)
        except yaml.YAMLError as e:
            return False, f"YAML格式错误: {e}"
            
        return self._validate_schema(data, self.schema)
    
    def _validate_schema(self, data, schema):
        """递归验证数据结构"""
        # 实现具体的模式验证逻辑
        pass
```

---

💡 **小贴士**: 良好的错误处理策略包括：
- 详细的错误信息收集
- 用户友好的错误提示
- 自动修复建议
- 优雅的降级机制
- 完整的日志记录