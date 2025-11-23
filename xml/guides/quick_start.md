# 🚀 ElementTree 快速入门指南

欢迎使用ElementTree！这份指南将帮助您在最短时间内掌握ElementTree的核心功能。

## 🏁 5分钟快速上手

### 1. 导入模块
```python
import xml.etree.ElementTree as ET
from xml.etree.ElementTree import Element, SubElement, tostring
```

### 2. 创建第一个XML文档
```python
# 创建根元素
root = Element("catalog")

# 添加子元素
book = SubElement(root, "book")
book.set("id", "1")

# 添加文本内容
title = SubElement(book, "title")
title.text = "Python编程"

author = SubElement(book, "author")
author.text = "张三"

# 输出XML
print(tostring(root, encoding='unicode'))
```

### 3. 解析XML文档
```python
xml_string = """
<catalog>
    <book id="1">
        <title>Python编程</title>
        <author>张三</author>
    </book>
</catalog>
"""

# 从字符串解析
root = ET.fromstring(xml_string)

# 查找元素
book = root.find('book')
print(f"书名: {book.find('title').text}")
print(f"作者: {book.find('author').text}")
```

## 📆 完整学习路径

```mermaid
flowchart TD
    A[🚀 快速入门] --> B[📄 解析XML]
    B --> C[🔍 查找元素]
    C --> D[✏️ 修改内容]
    D --> E[🌳 树操作]
    E --> F[📤 输出XML]
    F --> G[🔧 高级特性]
    
    subgraph "📚 学习资源"
        H[API文档]
        I[示例代码]
        J[最佳实践]
    end
    
    B --> H
    C --> I
    D --> J
    
    style A fill:#e8f5e8
    style G fill:#e3f2fd
```

## 📄 基本解析操作

### 从文件解析
```python
# 解析XML文件
tree = ET.parse('books.xml')
root = tree.getroot()

print(f"根元素: {root.tag}")
print(f"子元素数量: {len(root)}")
```

### 从字符串解析
```python
xml_data = '<person><name>李四</name><age>25</age></person>'
root = ET.fromstring(xml_data)

name = root.find('name').text
age = int(root.find('age').text)
print(f"{name}, {age}岁")
```

### 处理编码问题
```python
# 指定编码解析文件
with open('chinese.xml', 'r', encoding='utf-8') as f:
    tree = ET.parse(f)
    root = tree.getroot()
```

## 🔍 元素查找与遍历

### 基本查找方法
```python
# 查找第一个匹配元素
first_book = root.find('book')

# 查找所有匹配元素
all_books = root.findall('book')

# 使用XPath查找
expensive_books = root.findall(".//book[@price>50]")
```

### 遍历所有子元素
```python
for child in root:
    print(f"元素: {child.tag}, 属性: {child.attrib}")
    if child.text and child.text.strip():
        print(f"内容: {child.text.strip()}")
```

### 递归遍历所有元素
```python
def traverse_all(element, level=0):
    indent = "  " * level
    print(f"{indent}{element.tag}: {element.text or ''}")
    
    for child in element:
        traverse_all(child, level + 1)

traverse_all(root)
```

## ✏️ 元素操作与修改

### 创建新元素
```python
# 方法1: 使用Element构造函数
new_book = Element("book")
new_book.set("id", "2")
new_book.text = "这是内容"

# 方法2: 使用SubElement
title = SubElement(new_book, "title")
title.text = "Python高级编程"

author = SubElement(new_book, "author")
author.text = "王五"
```

### 修改元素内容
```python
# 修改文本内容
book.find('title').text = "新的书名"

# 修改属性
book.set('category', 'programming')
book.set('price', '59.99')

# 删除属性
del book.attrib['old_attribute']
```

### 添加和删除元素
```python
# 添加子元素
root.append(new_book)

# 插入元素到指定位置
root.insert(0, new_book)  # 插入到第一个位置

# 删除元素
root.remove(book)

# 清空所有子元素
root.clear()
```

## 📤 XML输出与格式化

### 基本输出
```python
# 输出为字符串
xml_string = ET.tostring(root, encoding='unicode')
print(xml_string)

# 输出到文件
tree = ET.ElementTree(root)
tree.write('output.xml', encoding='utf-8', xml_declaration=True)
```

### 美化输出
```python
# 使用indent函数（Python 3.9+）
ET.indent(tree, space="  ", level=0)
tree.write('formatted.xml', encoding='utf-8', xml_declaration=True)

# 老版本Python的美化方法
import xml.dom.minidom

def prettify(elem):
    rough_string = ET.tostring(elem, 'unicode')
    reparsed = xml.dom.minidom.parseString(rough_string)
    return reparsed.toprettyxml(indent="  ")

print(prettify(root))
```

## 🔧 实用工具函数

### XML数据提取器
```python
def extract_text_safely(element, tag, default=""):
    """安全提取元素文本"""
    found = element.find(tag)
    return found.text if found is not None and found.text else default

def extract_attribute_safely(element, attr, default=""):
    """安全提取属性值"""
    return element.get(attr, default)

# 使用示例
book_title = extract_text_safely(book, 'title', '未知书名')
book_id = extract_attribute_safely(book, 'id', '0')
```

### XML数据转换器
```python
def xml_to_dict(element):
    """将XML元素转换为字典"""
    result = {}
    
    # 添加属性
    if element.attrib:
        result.update(element.attrib)
    
    # 添加文本内容
    if element.text and element.text.strip():
        result['text'] = element.text.strip()
    
    # 递归处理子元素
    for child in element:
        child_data = xml_to_dict(child)
        if child.tag in result:
            if not isinstance(result[child.tag], list):
                result[child.tag] = [result[child.tag]]
            result[child.tag].append(child_data)
        else:
            result[child.tag] = child_data
    
    return result

# 使用示例
data_dict = xml_to_dict(root)
print(data_dict)
```

## ⚠️ 常见错误与解决

### 1. 元素不存在错误
```python
# 错误写法
title = root.find('book').find('title').text  # 可能报AttributeError

# 正确写法
book = root.find('book')
if book is not None:
    title_elem = book.find('title')
    title = title_elem.text if title_elem is not None else "未知"
else:
    title = "无书籍"
```

### 2. 命名空间处理
```python
# 带命名空间的XML
xml_with_ns = """
<catalog xmlns:book="http://example.com/book">
    <book:item id="1">
        <book:title>Python指南</book:title>
    </book:item>
</catalog>
"""

root = ET.fromstring(xml_with_ns)
# 正确查找方式
namespaces = {'book': 'http://example.com/book'}
item = root.find('book:item', namespaces)
title = item.find('book:title', namespaces).text
```

### 3. 编码问题
```python
# 处理中文编码
try:
    tree = ET.parse('chinese.xml')
except ET.ParseError as e:
    # 尝试不同编码
    for encoding in ['utf-8', 'gbk', 'gb2312']:
        try:
            with open('chinese.xml', 'r', encoding=encoding) as f:
                tree = ET.parse(f)
                break
        except:
            continue
```

## 💡 最佳实践建议

### 1. 始终检查None值
```python
# 安全的元素访问
elem = root.find('target')
if elem is not None:
    value = elem.text or "默认值"
```

### 2. 使用上下文管理器
```python
# 处理文件时使用with语句
with open('data.xml', 'r', encoding='utf-8') as f:
    tree = ET.parse(f)
    # 处理逻辑...
```

### 3. 批量处理优化
```python
# 对于大文件，使用iterparse
for event, elem in ET.iterparse('large.xml'):
    if elem.tag == 'record':
        process_record(elem)
        elem.clear()  # 释放内存
```

## 📈 学习进度检查

- [ ] 掌握基本解析操作
- [ ] 熟练使用查找方法
- [ ] 能够修改XML内容
- [ ] 理解属性操作
- [ ] 掌握输出格式化
- [ ] 处理常见错误
- [ ] 了解性能优化

---

🎉 **恭喜！**您已经掌握了ElementTree的基础用法。您现在可以：

1. 📆 阅读[调试指南](debugging_setup.md)学习调试技巧
2. 📚 查看[学习资源](learning_resources.md)深入学习
3. 📊 浏览[架构图表](../diagrams/)理解内部原理