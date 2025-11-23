# 🚀 PyYAML 快速入门指南

本指南帮助初学者快速上手PyYAML，从安装配置到基础应用，让你在30分钟内掌握核心用法。

## 📦 安装和环境配置

### 基础安装

```bash
# 使用pip安装
pip install PyYAML

# 安装C扩展版本（推荐，性能更好）
pip install PyYAML --global-option="--with-libyaml"

# 使用conda安装
conda install pyyaml

# 验证安装
python -c "import yaml; print(yaml.__version__)"
```

### 开发环境配置

```python
# 检查是否安装了C扩展
import yaml
try:
    from yaml import CLoader as Loader, CDumper as Dumper
    print("✅ C扩展可用")
except ImportError:
    from yaml import Loader, Dumper
    print("⚠️ 使用纯Python实现")
```

## 🎯 5分钟快速体验

### 最简单的例子

```python
import yaml

# 1. 从字符串加载YAML
yaml_string = """
name: "张三"
age: 30
skills:
  - Python
  - YAML
"""

data = yaml.safe_load(yaml_string)
print(data)
# 输出: {'name': '张三', 'age': 30, 'skills': ['Python', 'YAML']}

# 2. 将Python对象转为YAML
person = {
    'name': '李四',
    'age': 25,
    'married': True
}

yaml_output = yaml.safe_dump(person, allow_unicode=True)
print(yaml_output)
# 输出:
# age: 25
# married: true
# name: 李四
```

## 📊 核心API速览

### 加载数据 (Loading)

```python
import yaml

# 🔒 安全加载（推荐）- 只支持基本YAML类型
data = yaml.safe_load(yaml_string)

# 📄 从文件加载
with open('config.yaml', 'r', encoding='utf-8') as f:
    config = yaml.safe_load(f)

# 📚 加载多文档
yaml_docs = """
---
doc: 1
---
doc: 2
"""

for doc in yaml.safe_load_all(yaml_docs):
    print(doc)
```

### 保存数据 (Dumping)

```python
# 💾 保存为YAML字符串
yaml_str = yaml.safe_dump(data, allow_unicode=True)

# 📁 保存到文件
with open('output.yaml', 'w', encoding='utf-8') as f:
    yaml.safe_dump(data, f, allow_unicode=True)

# 🎨 自定义格式
yaml_str = yaml.safe_dump(
    data,
    default_flow_style=False,  # 使用块样式
    indent=4,                  # 缩进4个空格
    allow_unicode=True,        # 允许unicode字符
    sort_keys=False           # 保持键的原始顺序
)
```

## 🏷️ 数据类型处理

### YAML ↔ Python 类型映射

```python
# 标量类型
yaml_examples = {
    # 字符串
    'string': 'Hello World',
    'quoted_string': "Hello World",
    'multiline': """
        这是一个
        多行字符串
    """,
    
    # 数字
    'integer': 42,
    'float': 3.14,
    'scientific': 1.23e+4,
    
    # 布尔值
    'bool_true': True,
    'bool_false': False,
    
    # 空值
    'null_value': None,
    
    # 日期时间（需要使用FullLoader）
    'date': '2023-12-25',
    'datetime': '2023-12-25T10:30:00'
}

# 集合类型
collections = {
    # 列表
    'list': [1, 2, 3],
    'nested_list': [[1, 2], [3, 4]],
    
    # 字典
    'dict': {'key': 'value'},
    'nested_dict': {
        'level1': {
            'level2': 'value'
        }
    },
    
    # 混合结构
    'mixed': {
        'users': [
            {'name': 'Alice', 'age': 30},
            {'name': 'Bob', 'age': 25}
        ]
    }
}
```

## ⚠️ 安全注意事项

### 安全加载 vs 不安全加载

```python
# ✅ 安全的做法
data = yaml.safe_load(untrusted_yaml)

# ❌ 危险的做法（可能执行任意代码）
# data = yaml.load(untrusted_yaml)  # 不要这样做！

# 🔍 如果需要Python对象支持，使用FullLoader
data = yaml.load(trusted_yaml, Loader=yaml.FullLoader)

# 📋 查看支持的标签
print("SafeLoader支持的标签:")
for tag in yaml.SafeLoader.yaml_constructors:
    print(f"  {tag}")
```

## 🔧 常见配置文件模式

### 应用配置文件

```yaml
# config.yaml
app:
  name: "我的应用"
  version: "1.0.0"
  debug: false

database:
  host: "localhost"
  port: 5432
  name: "myapp"
  credentials: &db_creds
    username: "admin"
    password: "secret"

services:
  web:
    port: 8080
    workers: 4
  
  api:
    port: 8081
    database: *db_creds  # 引用共享配置
```

```python
# 配置加载器
class ConfigLoader:
    def __init__(self, config_path):
        self.config_path = config_path
        self._config = None
    
    def load(self):
        with open(self.config_path, 'r', encoding='utf-8') as f:
            self._config = yaml.safe_load(f)
        return self._config
    
    def get(self, key_path, default=None):
        """获取嵌套配置值，如 'database.host'"""
        keys = key_path.split('.')
        value = self._config
        
        for key in keys:
            if isinstance(value, dict) and key in value:
                value = value[key]
            else:
                return default
        
        return value

# 使用示例
config = ConfigLoader('config.yaml')
config.load()

db_host = config.get('database.host')
app_name = config.get('app.name')
```

## 🛠️ 实用工具函数

### YAML文件操作工具

```python
def safe_yaml_load(file_path, encoding='utf-8'):
    """安全加载YAML文件"""
    try:
        with open(file_path, 'r', encoding=encoding) as f:
            return yaml.safe_load(f)
    except FileNotFoundError:
        print(f"文件不存在: {file_path}")
        return None
    except yaml.YAMLError as e:
        print(f"YAML格式错误: {e}")
        return None

def safe_yaml_dump(data, file_path, encoding='utf-8'):
    """安全保存YAML文件"""
    try:
        with open(file_path, 'w', encoding=encoding) as f:
            yaml.safe_dump(data, f, allow_unicode=True, default_flow_style=False)
        return True
    except Exception as e:
        print(f"保存失败: {e}")
        return False

def yaml_to_json(yaml_file, json_file):
    """YAML转JSON"""
    import json
    
    data = safe_yaml_load(yaml_file)
    if data is not None:
        with open(json_file, 'w', encoding='utf-8') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        print(f"转换完成: {yaml_file} -> {json_file}")
```

## 🚨 常见错误和解决方案

### 错误类型速查

```python
# 1. 缩进错误
try:
    yaml.safe_load("""
    key1: value1
      key2: value2  # 缩进错误
    """)
except yaml.scanner.ScannerError as e:
    print(f"缩进错误: {e}")

# 2. 引号问题
try:
    yaml.safe_load('key: "unclosed string')
except yaml.scanner.ScannerError as e:
    print(f"引号错误: {e}")

# 3. 类型错误
try:
    yaml.safe_load('key: !unknown_tag value')
except yaml.constructor.ConstructorError as e:
    print(f"构造错误: {e}")
```

### 调试技巧

```python
def debug_yaml_structure(data, indent=0):
    """调试YAML数据结构"""
    prefix = "  " * indent
    
    if isinstance(data, dict):
        for key, value in data.items():
            print(f"{prefix}{key}: ({type(value).__name__})")
            if isinstance(value, (dict, list)):
                debug_yaml_structure(value, indent + 1)
    elif isinstance(data, list):
        for i, item in enumerate(data):
            print(f"{prefix}[{i}]: ({type(item).__name__})")
            if isinstance(item, (dict, list)):
                debug_yaml_structure(item, indent + 1)

# 使用示例
data = yaml.safe_load(complex_yaml)
debug_yaml_structure(data)
```

## 📝 最佳实践清单

### ✅ 推荐做法

```python
# 1. 始终使用safe_load处理外部数据
data = yaml.safe_load(external_yaml)

# 2. 指定编码格式
with open('config.yaml', 'r', encoding='utf-8') as f:
    config = yaml.safe_load(f)

# 3. 使用异常处理
try:
    data = yaml.safe_load(yaml_string)
except yaml.YAMLError as e:
    print(f"YAML错误: {e}")

# 4. 设置合理的默认值
config_value = config.get('setting', default_value)
```

### ❌ 避免的错误

```python
# 1. 不要使用不安全的load
# yaml.load(untrusted_data)  # 危险！

# 2. 不要忽略异常
# data = yaml.safe_load(yaml_string)  # 可能失败

# 3. 不要混用Tab和空格
# 确保使用一致的缩进

# 4. 不要在YAML中存储敏感信息
# password: "secret123"  # 应该使用环境变量
```

## 🎯 下一步学习

完成快速入门后，建议按以下顺序深入学习：

1. **📊 架构理解** - 学习PyYAML的内部结构
2. **🎭 设计模式** - 了解应用的设计模式
3. **🔄 解析流程** - 深入理解解析机制
4. **⚠️ 错误处理** - 掌握错误诊断和处理
5. **🚀 性能优化** - 学习性能调优技巧

---

💡 **快速开始建议**：
- 从简单的配置文件开始实践
- 逐步增加数据结构的复杂度
- 多练习错误处理和调试
- 关注安全性最佳实践

🎉 **恭喜！** 你已经掌握了PyYAML的基础用法，可以开始构建自己的YAML处理应用了！