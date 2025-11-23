# 🔧 PyYAML 调试配置指南

本指南详细介绍如何配置PyYAML的调试环境，包括VS Code设置、调试技巧和故障排除方法。

## 🛠️ 开发环境配置

### VS Code 配置

#### 必备扩展插件

```json
{
  "recommendations": [
    "ms-python.python",
    "ms-python.debugpy",
    "redhat.vscode-yaml",
    "bierner.markdown-mermaid",
    "ms-python.pylint",
    "ms-python.flake8"
  ]
}
```

#### VS Code 设置

```json
{
  // settings.json
  "python.defaultInterpreterPath": "./venv/bin/python",
  "python.linting.enabled": true,
  "python.linting.pylintEnabled": true,
  "yaml.schemas": {
    "file:///path/to/schema.json": "*.yaml"
  },
  "yaml.validate": true,
  "yaml.completion": true,
  "files.associations": {
    "*.yml": "yaml",
    "*.yaml": "yaml"
  }
}
```

### 调试配置文件

#### .vscode/launch.json

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "PyYAML调试",
      "type": "python",
      "request": "launch",
      "program": "${workspaceFolder}/debug_yaml.py",
      "console": "integratedTerminal",
      "justMyCode": false,
      "args": [],
      "env": {
        "PYTHONPATH": "${workspaceFolder}"
      }
    },
    {
      "name": "YAML文件解析调试",
      "type": "python",
      "request": "launch",
      "program": "${workspaceFolder}/parse_yaml.py",
      "args": ["${workspaceFolder}/test.yaml"],
      "console": "integratedTerminal",
      "justMyCode": false
    },
    {
      "name": "PyYAML性能分析",
      "type": "python",
      "request": "launch",
      "program": "${workspaceFolder}/profile_yaml.py",
      "console": "integratedTerminal",
      "justMyCode": false,
      "env": {
        "PROFILE_OUTPUT": "${workspaceFolder}/profile_results"
      }
    }
  ]
}
```

## 🔍 调试技巧详解

### 源码断点调试

```python
import yaml
import pdb

def debug_yaml_parsing():
    """逐步调试YAML解析过程"""
    yaml_content = """
    database:
      host: localhost
      port: 5432
      users:
        - name: admin
          role: admin
        - name: user
          role: readonly
    """
    
    # 设置断点，观察解析过程
    pdb.set_trace()
    
    # 步骤1: 扫描阶段
    from yaml import Scanner
    scanner = Scanner(yaml_content)
    
    tokens = []
    while scanner.check_token():
        token = scanner.get_token()
        tokens.append(token)
        print(f"Token: {type(token).__name__} - {token}")
    
    # 步骤2: 解析阶段
    from yaml import Parser
    parser = Parser(yaml_content)
    
    events = []
    while parser.check_event():
        event = parser.get_event()
        events.append(event)
        print(f"Event: {type(event).__name__} - {event}")
    
    # 步骤3: 组合阶段
    from yaml import Composer
    composer = Composer(yaml_content)
    node = composer.get_single_node()
    print(f"Node: {node}")
    
    # 步骤4: 构造阶段
    from yaml import Constructor
    constructor = Constructor()
    result = constructor.construct_document(node)
    print(f"Result: {result}")
    
    return result

if __name__ == "__main__":
    debug_yaml_parsing()
```

### 自定义调试器

```python
class YAMLDebugger:
    """PyYAML专用调试器"""
    
    def __init__(self, verbose=True):
        self.verbose = verbose
        self.events = []
        self.tokens = []
        
    def debug_load(self, yaml_content):
        """调试加载过程"""
        print("🔍 开始调试YAML加载过程...")
        
        try:
            # 1. 词法分析调试
            self._debug_scanning(yaml_content)
            
            # 2. 语法分析调试
            self._debug_parsing(yaml_content)
            
            # 3. 文档组合调试
            self._debug_composing(yaml_content)
            
            # 4. 对象构造调试
            result = self._debug_constructing(yaml_content)
            
            print("✅ 调试完成!")
            return result
            
        except Exception as e:
            print(f"❌ 调试过程中发现错误: {e}")
            self._analyze_error(e, yaml_content)
            raise
    
    def _debug_scanning(self, yaml_content):
        """调试扫描阶段"""
        print("\n📊 扫描阶段:")
        
        from yaml import Scanner
        scanner = Scanner(yaml_content)
        
        token_count = 0
        while scanner.check_token():
            token = scanner.get_token()
            self.tokens.append(token)
            token_count += 1
            
            if self.verbose:
                print(f"  Token {token_count}: {type(token).__name__}")
                if hasattr(token, 'value'):
                    print(f"    Value: {token.value}")
                if hasattr(token, 'start_mark'):
                    mark = token.start_mark
                    print(f"    Position: Line {mark.line + 1}, Column {mark.column + 1}")
        
        print(f"  总计扫描到 {token_count} 个tokens")
    
    def _debug_parsing(self, yaml_content):
        """调试解析阶段"""
        print("\n🔄 解析阶段:")
        
        from yaml import Parser
        parser = Parser(yaml_content)
        
        event_count = 0
        while parser.check_event():
            event = parser.get_event()
            self.events.append(event)
            event_count += 1
            
            if self.verbose:
                print(f"  Event {event_count}: {type(event).__name__}")
                if hasattr(event, 'anchor'):
                    print(f"    Anchor: {event.anchor}")
                if hasattr(event, 'tag'):
                    print(f"    Tag: {event.tag}")
        
        print(f"  总计解析到 {event_count} 个events")
    
    def _debug_composing(self, yaml_content):
        """调试组合阶段"""
        print("\n🏗️ 组合阶段:")
        
        from yaml import Composer
        composer = Composer(yaml_content)
        
        try:
            node = composer.get_single_node()
            print(f"  根节点类型: {type(node).__name__}")
            print(f"  节点标签: {node.tag}")
            
            self._print_node_structure(node, indent=1)
            
        except Exception as e:
            print(f"  组合阶段错误: {e}")
    
    def _debug_constructing(self, yaml_content):
        """调试构造阶段"""
        print("\n🔨 构造阶段:")
        
        result = yaml.safe_load(yaml_content)
        print(f"  构造结果类型: {type(result).__name__}")
        
        if isinstance(result, dict):
            print(f"  字典键数量: {len(result)}")
            for key in result.keys():
                print(f"    键: {key}")
        elif isinstance(result, list):
            print(f"  列表长度: {len(result)}")
        
        return result
    
    def _print_node_structure(self, node, indent=0):
        """打印节点结构"""
        prefix = "  " * indent
        
        if hasattr(node, 'value'):
            if isinstance(node.value, list):
                print(f"{prefix}序列节点 (长度: {len(node.value)})")
                for item in node.value:
                    self._print_node_structure(item, indent + 1)
            elif isinstance(node.value, list) and all(isinstance(x, tuple) for x in node.value):
                print(f"{prefix}映射节点 (键值对数: {len(node.value)})")
                for key_node, value_node in node.value:
                    print(f"{prefix}  键:")
                    self._print_node_structure(key_node, indent + 2)
                    print(f"{prefix}  值:")
                    self._print_node_structure(value_node, indent + 2)
            else:
                print(f"{prefix}标量节点: {node.value}")
    
    def _analyze_error(self, error, yaml_content):
        """分析错误"""
        print(f"\n🚨 错误分析:")
        print(f"  错误类型: {type(error).__name__}")
        print(f"  错误信息: {error}")
        
        if hasattr(error, 'problem_mark'):
            mark = error.problem_mark
            print(f"  错误位置: 第{mark.line + 1}行, 第{mark.column + 1}列")
            
            # 显示错误上下文
            lines = yaml_content.split('\n')
            start_line = max(0, mark.line - 2)
            end_line = min(len(lines), mark.line + 3)
            
            print("  错误上下文:")
            for i in range(start_line, end_line):
                marker = " -> " if i == mark.line else "    "
                print(f"{marker}{i+1:3}: {lines[i]}")
                if i == mark.line:
                    print(f"      {' ' * mark.column}^")

# 使用示例
debugger = YAMLDebugger(verbose=True)
result = debugger.debug_load("""
database:
  host: localhost
  port: 5432
""")
```

## 🧪 测试配置

### 单元测试设置

```python
import unittest
import yaml
import tempfile
import os

class TestYAMLOperations(unittest.TestCase):
    """PyYAML操作单元测试"""
    
    def setUp(self):
        """测试前准备"""
        self.test_data = {
            'string': 'hello world',
            'number': 42,
            'boolean': True,
            'list': [1, 2, 3],
            'dict': {'nested': 'value'}
        }
        
        self.yaml_content = yaml.safe_dump(self.test_data)
        
        # 创建临时文件
        self.temp_file = tempfile.NamedTemporaryFile(
            mode='w', suffix='.yaml', delete=False
        )
        self.temp_file.write(self.yaml_content)
        self.temp_file.close()
    
    def tearDown(self):
        """测试后清理"""
        os.unlink(self.temp_file.name)
    
    def test_safe_load(self):
        """测试安全加载"""
        result = yaml.safe_load(self.yaml_content)
        self.assertEqual(result, self.test_data)
    
    def test_file_load(self):
        """测试文件加载"""
        with open(self.temp_file.name, 'r') as f:
            result = yaml.safe_load(f)
        self.assertEqual(result, self.test_data)
    
    def test_dump_load_consistency(self):
        """测试转储和加载的一致性"""
        dumped = yaml.safe_dump(self.test_data)
        loaded = yaml.safe_load(dumped)
        self.assertEqual(loaded, self.test_data)
    
    def test_error_handling(self):
        """测试错误处理"""
        invalid_yaml = "key: value\n  invalid_indent: value"
        
        with self.assertRaises(yaml.scanner.ScannerError):
            yaml.safe_load(invalid_yaml)
    
    def test_unicode_support(self):
        """测试Unicode支持"""
        unicode_data = {'中文': '测试', 'english': 'test'}
        dumped = yaml.safe_dump(unicode_data, allow_unicode=True)
        loaded = yaml.safe_load(dumped)
        self.assertEqual(loaded, unicode_data)

if __name__ == '__main__':
    unittest.main()
```

### 性能测试

```python
import time
import psutil
import yaml
from contextlib import contextmanager

@contextmanager
def performance_timer():
    """性能计时器"""
    start_time = time.time()
    start_memory = psutil.Process().memory_info().rss
    
    yield
    
    end_time = time.time()
    end_memory = psutil.Process().memory_info().rss
    
    print(f"执行时间: {end_time - start_time:.4f}秒")
    print(f"内存变化: {(end_memory - start_memory) / 1024 / 1024:.2f}MB")

def benchmark_yaml_operations():
    """YAML操作基准测试"""
    
    # 生成测试数据
    large_data = {
        f'key_{i}': {
            'value': f'value_{i}',
            'list': list(range(100)),
            'nested': {f'nested_key_{j}': f'nested_value_{j}' for j in range(10)}
        }
        for i in range(1000)
    }
    
    print("🚀 开始性能测试...")
    
    # 测试序列化性能
    print("\n📤 序列化测试:")
    with performance_timer():
        yaml_string = yaml.safe_dump(large_data)
    
    print(f"YAML字符串长度: {len(yaml_string):,} 字符")
    
    # 测试反序列化性能
    print("\n📥 反序列化测试:")
    with performance_timer():
        loaded_data = yaml.safe_load(yaml_string)
    
    print(f"加载的数据项数: {len(loaded_data):,}")
    
    # 测试C扩展性能对比
    try:
        from yaml import CLoader, CDumper
        print("\n⚡ C扩展性能测试:")
        
        with performance_timer():
            yaml_string_c = yaml.dump(large_data, Dumper=CDumper)
        
        with performance_timer():
            loaded_data_c = yaml.load(yaml_string_c, Loader=CLoader)
        
    except ImportError:
        print("\n⚠️ C扩展不可用，跳过性能对比")

if __name__ == "__main__":
    benchmark_yaml_operations()
```

## 🔍 故障排除指南

### 常见问题诊断

```python
def diagnose_yaml_issues(yaml_content):
    """YAML问题诊断工具"""
    
    issues = []
    
    # 1. 编码问题检查
    try:
        yaml_content.encode('utf-8')
    except UnicodeEncodeError:
        issues.append("编码问题：内容包含无法编码的字符")
    
    # 2. 基本语法检查
    try:
        yaml.safe_load(yaml_content)
    except yaml.scanner.ScannerError as e:
        issues.append(f"扫描错误：{e}")
    except yaml.parser.ParserError as e:
        issues.append(f"解析错误：{e}")
    except yaml.constructor.ConstructorError as e:
        issues.append(f"构造错误：{e}")
    
    # 3. 缩进一致性检查
    lines = yaml_content.split('\n')
    for i, line in enumerate(lines, 1):
        if '\t' in line:
            issues.append(f"第{i}行包含Tab字符，应使用空格")
    
    # 4. 引用问题检查
    open_quotes = yaml_content.count('"') - yaml_content.count('\\"')
    if open_quotes % 2 != 0:
        issues.append("引号不匹配")
    
    return issues

def fix_common_issues(yaml_content):
    """修复常见YAML问题"""
    
    # 1. 替换Tab为空格
    yaml_content = yaml_content.replace('\t', '  ')
    
    # 2. 确保文件以换行符结尾
    if not yaml_content.endswith('\n'):
        yaml_content += '\n'
    
    # 3. 移除行尾空格
    lines = yaml_content.split('\n')
    lines = [line.rstrip() for line in lines]
    yaml_content = '\n'.join(lines)
    
    return yaml_content
```

### 调试日志配置

```python
import logging
import yaml

# 配置详细日志
logging.basicConfig(
    level=logging.DEBUG,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('yaml_debug.log'),
        logging.StreamHandler()
    ]
)

logger = logging.getLogger('yaml_debug')

class DebugYAMLLoader(yaml.SafeLoader):
    """带调试功能的YAML加载器"""
    
    def construct_object(self, node, deep=False):
        logger.debug(f"构造对象: {type(node).__name__}, 标签: {node.tag}")
        return super().construct_object(node, deep)

def debug_load(yaml_content):
    """带调试的YAML加载"""
    logger.info("开始加载YAML内容")
    
    try:
        result = yaml.load(yaml_content, Loader=DebugYAMLLoader)
        logger.info(f"成功加载YAML，结果类型: {type(result).__name__}")
        return result
    except Exception as e:
        logger.error(f"YAML加载失败: {e}")
        raise
```

## 🛠️ 开发工作流

### Git Hooks 配置

```bash
#!/bin/sh
# .git/hooks/pre-commit
# YAML文件验证预提交钩子

echo "验证YAML文件..."

yaml_files=$(git diff --cached --name-only --diff-filter=ACM | grep -E '\.(yaml|yml)$')

if [ -z "$yaml_files" ]; then
    echo "没有YAML文件需要验证"
    exit 0
fi

errors=0

for file in $yaml_files; do
    echo "检查文件: $file"
    
    # 使用yamllint检查
    if command -v yamllint >/dev/null 2>&1; then
        yamllint "$file"
        if [ $? -ne 0 ]; then
            errors=$((errors + 1))
        fi
    fi
    
    # 使用Python验证YAML语法
    python3 -c "
import yaml
import sys
try:
    with open('$file', 'r') as f:
        yaml.safe_load(f)
    print('✅ $file 语法正确')
except Exception as e:
    print('❌ $file 语法错误:', e)
    sys.exit(1)
"
    if [ $? -ne 0 ]; then
        errors=$((errors + 1))
    fi
done

if [ $errors -gt 0 ]; then
    echo "❌ 发现 $errors 个YAML文件有问题，请修复后再提交"
    exit 1
fi

echo "✅ 所有YAML文件验证通过"
exit 0
```

### Makefile 配置

```makefile
# Makefile
.PHONY: test debug profile clean install

# 安装依赖
install:
	pip install -r requirements.txt
	pip install -r requirements-dev.txt

# 运行测试
test:
	python -m pytest tests/ -v
	yamllint **/*.yaml

# 调试模式运行
debug:
	python -u debug_yaml.py

# 性能分析
profile:
	python -m cProfile -o profile.stats profile_yaml.py
	python -c "import pstats; pstats.Stats('profile.stats').sort_stats('cumulative').print_stats(20)"

# 代码质量检查
lint:
	flake8 --max-line-length=88 .
	black --check .
	isort --check-only .

# 格式化代码
format:
	black .
	isort .

# 清理临时文件
clean:
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -delete
	rm -f *.log profile.stats
```

---

💡 **调试技巧总结**：
- 使用断点逐步观察解析过程
- 配置详细的错误日志
- 建立完整的测试用例覆盖
- 利用性能分析工具找出瓶颈
- 设置自动化验证流程