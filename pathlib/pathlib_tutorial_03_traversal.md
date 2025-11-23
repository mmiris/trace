# Pathlib 完全教程（三）：目录遍历与文件查找

## 目录

- [目录遍历方法](#目录遍历方法)
- [Glob 模式匹配](#glob-模式匹配)
- [文件查找技巧](#文件查找技巧)
- [递归遍历](#递归遍历)
- [性能优化](#性能优化)

---

## 目录遍历方法

### 1. iterdir() - 列出目录内容

```python
from pathlib import Path

# 基本用法
directory = Path(".")

# 列出当前目录的所有项
for item in directory.iterdir():
    print(item)

# 区分文件和目录
for item in directory.iterdir():
    if item.is_file():
        print(f"文件: {item.name}")
    elif item.is_dir():
        print(f"目录: {item.name}/")

# 获取文件列表
files = [f for f in directory.iterdir() if f.is_file()]
print(f"找到 {len(files)} 个文件")

# 获取目录列表
dirs = [d for f in directory.iterdir() if d.is_dir()]
print(f"找到 {len(dirs)} 个目录")
```

**iterdir() 说明**：
- **返回值**：生成器，产生 Path 对象
- **特点**：只列出直接子项，不递归
- **性能**：内存友好，适合大目录
- **顺序**：不保证特定顺序

**与 os.listdir() 对比**：

| 功能 | os.listdir() | Path.iterdir() |
|------|--------------|----------------|
| 返回类型 | 字符串列表 | Path 对象生成器 |
| 包含 . 和 .. | 否 | 否 |
| 完整路径 | 否 | 是 |
| 内存占用 | 一次性加载 | 逐个生成 |

### 2. 遍历并处理文件

```python
from pathlib import Path

def list_files_detailed(directory):
    """详细列出目录内容"""
    dir_path = Path(directory)
    
    if not dir_path.is_dir():
        print(f"{directory} 不是目录")
        return
    
    print(f"\n目录: {dir_path.resolve()}")
    print("-" * 80)
    print(f"{'名称':<40} {'类型':<10} {'大小':<15}")
    print("-" * 80)
    
    for item in sorted(dir_path.iterdir()):
        if item.is_file():
            size = item.stat().st_size
            size_str = f"{size:,} bytes"
            item_type = "文件"
        elif item.is_dir():
            # 统计目录中的项数
            try:
                count = sum(1 for _ in item.iterdir())
                size_str = f"{count} items"
            except PermissionError:
                size_str = "拒绝访问"
            item_type = "目录"
        else:
            size_str = "-"
            item_type = "其他"
        
        print(f"{item.name:<40} {item_type:<10} {size_str:<15}")

# 使用示例
list_files_detailed(".")
```

### 3. 按条件过滤

```python
from pathlib import Path
import time

def filter_files_by_extension(directory, extension):
    """按扩展名过滤文件"""
    dir_path = Path(directory)
    return [f for f in dir_path.iterdir() 
            if f.is_file() and f.suffix == extension]

# 查找所有 .py 文件
py_files = filter_files_by_extension(".", ".py")
for f in py_files:
    print(f)

def filter_files_by_size(directory, min_size=0, max_size=float('inf')):
    """按大小过滤文件"""
    dir_path = Path(directory)
    result = []
    
    for f in dir_path.iterdir():
        if f.is_file():
            size = f.stat().st_size
            if min_size <= size <= max_size:
                result.append((f, size))
    
    return result

# 查找 1KB 到 1MB 之间的文件
files = filter_files_by_size(".", min_size=1024, max_size=1024*1024)
for path, size in sorted(files, key=lambda x: x[1], reverse=True):
    print(f"{path.name}: {size/1024:.2f} KB")

def filter_files_by_date(directory, days=7):
    """查找最近修改的文件"""
    dir_path = Path(directory)
    cutoff_time = time.time() - (days * 24 * 3600)
    
    result = []
    for f in dir_path.iterdir():
        if f.is_file():
            mtime = f.stat().st_mtime
            if mtime >= cutoff_time:
                result.append((f, mtime))
    
    # 按修改时间排序（最新的在前）
    result.sort(key=lambda x: x[1], reverse=True)
    return result

# 查找最近7天修改的文件
recent_files = filter_files_by_date(".", days=7)
for path, mtime in recent_files:
    print(f"{path.name}: {time.ctime(mtime)}")
```

---

## Glob 模式匹配

### 1. glob() 基础

```python
from pathlib import Path

directory = Path(".")

# 查找所有 .txt 文件
txt_files = list(directory.glob("*.txt"))
print(f"找到 {len(txt_files)} 个 .txt 文件")

# 查找所有 Python 文件
py_files = list(directory.glob("*.py"))
for f in py_files:
    print(f)

# 查找多种扩展名
patterns = ["*.py", "*.txt", "*.md"]
all_files = []
for pattern in patterns:
    all_files.extend(directory.glob(pattern))

print(f"总共找到 {len(all_files)} 个文件")
```

**glob 模式语法**：

| 模式 | 说明 | 示例 | 匹配 |
|------|------|------|------|
| `*` | 匹配任意字符（不含路径分隔符） | `*.txt` | `file.txt`, `data.txt` |
| `**` | 匹配任意层级目录 | `**/*.py` | 所有 .py 文件（递归） |
| `?` | 匹配单个字符 | `file?.txt` | `file1.txt`, `fileA.txt` |
| `[abc]` | 匹配括号内任意字符 | `file[123].txt` | `file1.txt`, `file2.txt` |
| `[!abc]` | 匹配不在括号内的字符 | `file[!0-9].txt` | `fileA.txt` |
| `[a-z]` | 匹配范围内字符 | `log[0-9].txt` | `log0.txt`, `log9.txt` |

### 2. glob() 高级用法

```python
from pathlib import Path

directory = Path(".")

# 递归查找所有 Python 文件
all_py_files = list(directory.glob("**/*.py"))
print(f"递归找到 {len(all_py_files)} 个 .py 文件")

# 查找特定命名模式的文件
log_files = list(directory.glob("log*.txt"))  # log开头的txt文件
test_files = list(directory.glob("test_*.py"))  # test_开头的py文件
backup_files = list(directory.glob("*.bak"))  # 备份文件

# 复杂模式
# 查找 data 目录下所有 csv 文件
csv_files = list(directory.glob("data/**/*.csv"))

# 查找所有隐藏文件（Unix）
hidden_files = list(directory.glob(".*"))

# 查找编号文件 (file1.txt, file2.txt, ...)
numbered_files = list(directory.glob("file[0-9].txt"))

# 组合多个条件
def find_files(directory, patterns):
    """使用多个 glob 模式查找文件"""
    dir_path = Path(directory)
    files = set()  # 使用集合避免重复
    
    for pattern in patterns:
        files.update(dir_path.glob(pattern))
    
    return sorted(files)

# 查找所有文档文件
doc_files = find_files(".", ["*.txt", "*.md", "*.pdf", "*.docx"])
for f in doc_files:
    print(f)
```

### 3. rglob() - 递归 glob

```python
from pathlib import Path

directory = Path(".")

# rglob 相当于 glob("**/pattern")
# 查找所有 Python 文件（递归）
py_files = list(directory.rglob("*.py"))

# 等价于
py_files = list(directory.glob("**/*.py"))

# 查找所有配置文件
config_files = list(directory.rglob("config.*"))
json_configs = list(directory.rglob("*.json"))

# 实用示例：查找项目中所有的测试文件
test_files = list(directory.rglob("test_*.py"))
print(f"找到 {len(test_files)} 个测试文件")

for f in test_files:
    print(f"  {f.relative_to(directory)}")
```

**glob() vs rglob()**：

| 方法 | 递归 | 等价写法 |
|------|------|----------|
| `glob("*.py")` | 否 | 当前目录的 .py 文件 |
| `glob("**/*.py")` | 是 | 所有子目录的 .py 文件 |
| `rglob("*.py")` | 是 | `glob("**/*.py")` |

### 4. match() - 路径匹配

```python
from pathlib import Path

# match() 用于检查路径是否匹配模式
path = Path("src/utils/helpers.py")

print(path.match("*.py"))  # True
print(path.match("**/*.py"))  # True
print(path.match("src/**/*.py"))  # True
print(path.match("utils/*.py"))  # True（匹配最后两个部分）
print(path.match("*.txt"))  # False

# 实用示例：过滤路径列表
all_paths = [
    Path("src/main.py"),
    Path("tests/test_main.py"),
    Path("docs/README.md"),
    Path("config/settings.json"),
]

# 过滤出所有 Python 文件
py_paths = [p for p in all_paths if p.match("*.py")]
print("Python 文件:")
for p in py_paths:
    print(f"  {p}")

# 过滤出测试文件
test_paths = [p for p in all_paths if p.match("test_*.py")]
print("\n测试文件:")
for p in test_paths:
    print(f"  {p}")

# 检查路径是否在特定目录下
def is_in_directory(path, directory_pattern):
    """检查路径是否匹配目录模式"""
    return Path(path).match(f"{directory_pattern}/**")

print(is_in_directory("src/utils/file.py", "src"))  # True
print(is_in_directory("docs/README.md", "src"))  # False
```

---

## 文件查找技巧

### 1. 按名称查找

```python
from pathlib import Path

def find_file_by_name(directory, filename):
    """在目录树中查找特定文件"""
    dir_path = Path(directory)
    
    # 方式1：使用 rglob（推荐）
    results = list(dir_path.rglob(filename))
    return results

# 查找 config.json
configs = find_file_by_name(".", "config.json")
for config in configs:
    print(config)

# 模糊查找
def find_files_by_pattern(directory, pattern):
    """按模式查找文件"""
    return list(Path(directory).rglob(pattern))

# 查找所有 README 文件
readmes = find_files_by_pattern(".", "README*")

# 查找所有 .gitignore
gitignores = find_files_by_pattern(".", ".gitignore")
```

### 2. 按内容查找

```python
from pathlib import Path

def find_files_containing(directory, text, extensions=None):
    """查找包含特定文本的文件"""
    dir_path = Path(directory)
    results = []
    
    # 确定要搜索的文件
    if extensions:
        files = []
        for ext in extensions:
            files.extend(dir_path.rglob(f"*{ext}"))
    else:
        files = [f for f in dir_path.rglob("*") if f.is_file()]
    
    # 搜索文本
    for file_path in files:
        try:
            content = file_path.read_text(encoding='utf-8')
            if text in content:
                # 找到匹配行
                lines = content.splitlines()
                matches = [
                    (i+1, line) for i, line in enumerate(lines) 
                    if text in line
                ]
                results.append((file_path, matches))
        except (UnicodeDecodeError, PermissionError):
            # 跳过无法读取的文件
            continue
    
    return results

# 查找包含 "TODO" 的 Python 文件
todos = find_files_containing(".", "TODO", extensions=[".py"])

print(f"找到 {len(todos)} 个包含 TODO 的文件:\n")
for file_path, matches in todos:
    print(f"{file_path}:")
    for line_num, line in matches[:3]:  # 只显示前3个匹配
        print(f"  {line_num}: {line.strip()}")
    if len(matches) > 3:
        print(f"  ... 还有 {len(matches)-3} 个匹配")
    print()
```

### 3. 按属性查找

```python
from pathlib import Path
import time

class FileFinder:
    """文件查找器类"""
    
    def __init__(self, directory):
        self.directory = Path(directory)
    
    def by_size(self, min_size=0, max_size=float('inf')):
        """按文件大小查找"""
        results = []
        for f in self.directory.rglob("*"):
            if f.is_file():
                size = f.stat().st_size
                if min_size <= size <= max_size:
                    results.append((f, size))
        return sorted(results, key=lambda x: x[1], reverse=True)
    
    def by_modified_time(self, days=None, newer_than=None, older_than=None):
        """按修改时间查找"""
        results = []
        now = time.time()
        
        for f in self.directory.rglob("*"):
            if f.is_file():
                mtime = f.stat().st_mtime
                
                if days is not None:
                    cutoff = now - (days * 24 * 3600)
                    if mtime >= cutoff:
                        results.append((f, mtime))
                elif newer_than is not None:
                    if mtime >= newer_than:
                        results.append((f, mtime))
                elif older_than is not None:
                    if mtime <= older_than:
                        results.append((f, mtime))
        
        return sorted(results, key=lambda x: x[1], reverse=True)
    
    def by_extension(self, extensions):
        """按扩展名查找"""
        if isinstance(extensions, str):
            extensions = [extensions]
        
        results = []
        for ext in extensions:
            if not ext.startswith('.'):
                ext = '.' + ext
            results.extend(self.directory.rglob(f"*{ext}"))
        
        return results
    
    def empty_files(self):
        """查找空文件"""
        return [f for f in self.directory.rglob("*") 
                if f.is_file() and f.stat().st_size == 0]
    
    def empty_dirs(self):
        """查找空目录"""
        empty = []
        for d in self.directory.rglob("*"):
            if d.is_dir():
                try:
                    if not any(d.iterdir()):
                        empty.append(d)
                except PermissionError:
                    continue
        return empty
    
    def duplicates_by_name(self):
        """查找重名文件"""
        names = {}
        for f in self.directory.rglob("*"):
            if f.is_file():
                name = f.name
                if name in names:
                    names[name].append(f)
                else:
                    names[name] = [f]
        
        # 返回有重复的文件
        return {name: paths for name, paths in names.items() 
                if len(paths) > 1}

# 使用示例
finder = FileFinder(".")

# 查找大文件（> 1MB）
large_files = finder.by_size(min_size=1024*1024)
print("大文件（> 1MB）:")
for path, size in large_files[:10]:  # 显示前10个
    print(f"  {path}: {size/(1024*1024):.2f} MB")

# 查找最近7天修改的文件
recent = finder.by_modified_time(days=7)
print(f"\n最近7天修改的文件（共 {len(recent)} 个）:")
for path, mtime in recent[:5]:
    print(f"  {path}: {time.ctime(mtime)}")

# 查找所有图片文件
images = finder.by_extension(['.jpg', '.png', '.gif', '.svg'])
print(f"\n图片文件（共 {len(images)} 个）")

# 查找空文件
empty = finder.empty_files()
print(f"\n空文件（共 {len(empty)} 个）")

# 查找空目录
empty_dirs = finder.empty_dirs()
print(f"\n空目录（共 {len(empty_dirs)} 个）")

# 查找重名文件
dups = finder.duplicates_by_name()
if dups:
    print("\n重名文件:")
    for name, paths in dups.items():
        print(f"  {name}:")
        for p in paths:
            print(f"    {p}")
```

---

## 递归遍历

### 1. walk() 风格遍历

```python
from pathlib import Path

def walk_directory(directory):
    """类似 os.walk 的目录遍历"""
    dir_path = Path(directory)
    
    # 递归遍历所有子目录
    for item in dir_path.rglob("*"):
        if item.is_dir():
            yield item

# 使用示例
for subdir in walk_directory("."):
    print(f"目录: {subdir}")
    # 列出该目录的直接子文件
    files = [f for f in subdir.iterdir() if f.is_file()]
    print(f"  文件数: {len(files)}")
```

### 2. 自定义递归遍历

```python
from pathlib import Path

def traverse_tree(directory, max_depth=None, current_depth=0):
    """递归遍历目录树（带深度控制）"""
    dir_path = Path(directory)
    
    if not dir_path.is_dir():
        return
    
    # 检查深度限制
    if max_depth is not None and current_depth >= max_depth:
        return
    
    # 遍历当前目录
    for item in sorted(dir_path.iterdir()):
        # 输出缩进
        indent = "  " * current_depth
        
        if item.is_file():
            size = item.stat().st_size
            print(f"{indent}📄 {item.name} ({size} bytes)")
        elif item.is_dir():
            print(f"{indent}📁 {item.name}/")
            # 递归遍历子目录
            traverse_tree(item, max_depth, current_depth + 1)

# 使用示例
print("目录树结构:")
traverse_tree(".", max_depth=3)
```

### 3. 目录树可视化

```python
from pathlib import Path

def tree(directory, prefix="", max_depth=None, current_depth=0):
    """美化的目录树显示"""
    dir_path = Path(directory)
    
    if not dir_path.is_dir():
        return
    
    if max_depth is not None and current_depth >= max_depth:
        return
    
    # 获取所有项并排序
    items = sorted(dir_path.iterdir(), 
                   key=lambda x: (not x.is_dir(), x.name))
    
    for i, item in enumerate(items):
        is_last = i == len(items) - 1
        current_prefix = "└── " if is_last else "├── "
        next_prefix = prefix + ("    " if is_last else "│   ")
        
        if item.is_file():
            size = item.stat().st_size
            size_str = f" ({format_size(size)})"
            print(f"{prefix}{current_prefix}{item.name}{size_str}")
        elif item.is_dir():
            item_count = sum(1 for _ in item.iterdir())
            print(f"{prefix}{current_prefix}{item.name}/ [{item_count} items]")
            tree(item, next_prefix, max_depth, current_depth + 1)

def format_size(size):
    """格式化文件大小"""
    for unit in ['B', 'KB', 'MB', 'GB']:
        if size < 1024:
            return f"{size:.1f}{unit}"
        size /= 1024
    return f"{size:.1f}TB"

# 使用示例
print("项目目录树:")
tree(".", max_depth=2)
```

---

## 性能优化

### 1. 避免重复 stat 调用

```python
from pathlib import Path

# ❌ 不好：多次调用 stat
def bad_example(directory):
    for f in Path(directory).iterdir():
        if f.is_file():  # stat 调用
            size = f.stat().st_size  # 又一次 stat 调用
            mtime = f.stat().st_mtime  # 又一次 stat 调用

# ✅ 好：只调用一次 stat
def good_example(directory):
    for f in Path(directory).iterdir():
        stat = f.stat()  # 只调用一次
        if f.is_file():
            size = stat.st_size
            mtime = stat.st_mtime
```

### 2. 使用生成器

```python
from pathlib import Path

# ❌ 不好：一次性加载所有文件
def bad_find_large_files(directory, min_size):
    return [f for f in Path(directory).rglob("*") 
            if f.is_file() and f.stat().st_size > min_size]

# ✅ 好：使用生成器
def good_find_large_files(directory, min_size):
    for f in Path(directory).rglob("*"):
        if f.is_file() and f.stat().st_size > min_size:
            yield f

# 使用
for large_file in good_find_large_files(".", 1024*1024):
    print(large_file)
    # 可以提前中断，不会遍历所有文件
    break
```

### 3. 并发处理

```python
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import hashlib

def calculate_hash(file_path):
    """计算文件哈希值"""
    try:
        return file_path, hashlib.md5(
            file_path.read_bytes()
        ).hexdigest()
    except Exception as e:
        return file_path, None

def find_duplicates_fast(directory):
    """快速查找重复文件（使用多线程）"""
    dir_path = Path(directory)
    files = [f for f in dir_path.rglob("*") if f.is_file()]
    
    # 使用线程池并发计算哈希
    hashes = {}
    with ThreadPoolExecutor(max_workers=4) as executor:
        for file_path, file_hash in executor.map(calculate_hash, files):
            if file_hash:
                if file_hash in hashes:
                    hashes[file_hash].append(file_path)
                else:
                    hashes[file_hash] = [file_path]
    
    # 返回有重复的文件
    return {h: paths for h, paths in hashes.items() if len(paths) > 1}

# 使用示例
duplicates = find_duplicates_fast(".")
if duplicates:
    print("重复文件:")
    for hash_val, paths in duplicates.items():
        print(f"\n哈希: {hash_val}")
        for p in paths:
            print(f"  {p}")
```

---

## 小结

本节介绍了：
- ✅ iterdir() 目录遍历
- ✅ glob() 和 rglob() 模式匹配
- ✅ match() 路径匹配
- ✅ 各种文件查找技巧
- ✅ 递归遍历和目录树可视化
- ✅ 性能优化建议

**下一节预告**：实战案例、最佳实践、常见问题解决。
