# Pathlib 完全教程（四）：实战案例与最佳实践

## 目录

- [实战案例](#实战案例)
- [os.path 迁移指南](#ospath-迁移指南)
- [最佳实践](#最佳实践)
- [常见问题](#常见问题)
- [性能对比](#性能对比)

---

## 实战案例

### 1. 项目文件管理器

```python
from pathlib import Path
import shutil
import time

class ProjectManager:
    """项目文件管理器"""
    
    def __init__(self, project_root):
        self.root = Path(project_root).resolve()
        self.src_dir = self.root / "src"
        self.tests_dir = self.root / "tests"
        self.docs_dir = self.root / "docs"
        self.data_dir = self.root / "data"
        self.logs_dir = self.root / "logs"
    
    def initialize(self):
        """初始化项目结构"""
        dirs = [
            self.src_dir,
            self.tests_dir,
            self.docs_dir,
            self.data_dir / "raw",
            self.data_dir / "processed",
            self.logs_dir,
        ]
        
        for directory in dirs:
            directory.mkdir(parents=True, exist_ok=True)
            print(f"创建目录: {directory.relative_to(self.root)}")
        
        # 创建基本文件
        files = {
            self.root / "README.md": "# Project Title\n\nDescription here.",
            self.root / ".gitignore": "*.pyc\n__pycache__/\n.env\nlogs/\n",
            self.src_dir / "__init__.py": "",
            self.tests_dir / "__init__.py": "",
        }
        
        for file_path, content in files.items():
            if not file_path.exists():
                file_path.write_text(content, encoding='utf-8')
                print(f"创建文件: {file_path.relative_to(self.root)}")
    
    def collect_python_files(self):
        """收集所有 Python 文件"""
        return list(self.root.rglob("*.py"))
    
    def count_lines(self):
        """统计代码行数"""
        total_lines = 0
        file_count = 0
        
        for py_file in self.collect_python_files():
            try:
                lines = py_file.read_text(encoding='utf-8').splitlines()
                line_count = len([l for l in lines if l.strip() and not l.strip().startswith('#')])
                total_lines += line_count
                file_count += 1
            except Exception as e:
                print(f"无法读取 {py_file}: {e}")
        
        return file_count, total_lines
    
    def backup(self, backup_dir=None):
        """备份项目"""
        if backup_dir is None:
            timestamp = time.strftime("%Y%m%d_%H%M%S")
            backup_dir = self.root.parent / f"{self.root.name}_backup_{timestamp}"
        
        backup_path = Path(backup_dir)
        
        # 复制整个项目
        shutil.copytree(
            self.root,
            backup_path,
            ignore=shutil.ignore_patterns('__pycache__', '*.pyc', '.git', 'logs')
        )
        
        print(f"项目已备份到: {backup_path}")
        return backup_path
    
    def clean_cache(self):
        """清理缓存文件"""
        patterns = ['__pycache__', '*.pyc', '*.pyo', '.pytest_cache']
        removed = []
        
        for pattern in patterns:
            for item in self.root.rglob(pattern):
                if item.is_file():
                    item.unlink()
                    removed.append(item)
                elif item.is_dir():
                    shutil.rmtree(item)
                    removed.append(item)
        
        print(f"清理了 {len(removed)} 个缓存文件/目录")
        return removed
    
    def generate_report(self):
        """生成项目报告"""
        report = []
        report.append(f"项目: {self.root.name}")
        report.append("=" * 60)
        report.append(f"位置: {self.root}")
        report.append("")
        
        # 文件统计
        file_count, line_count = self.count_lines()
        report.append(f"Python 文件数: {file_count}")
        report.append(f"代码行数: {line_count:,}")
        report.append("")
        
        # 目录大小
        total_size = sum(f.stat().st_size for f in self.root.rglob("*") if f.is_file())
        report.append(f"项目大小: {total_size / (1024*1024):.2f} MB")
        report.append("")
        
        # 最近修改的文件
        report.append("最近修改的文件（前5个）:")
        py_files = self.collect_python_files()
        recent_files = sorted(
            [(f, f.stat().st_mtime) for f in py_files],
            key=lambda x: x[1],
            reverse=True
        )[:5]
        
        for file_path, mtime in recent_files:
            rel_path = file_path.relative_to(self.root)
            report.append(f"  {rel_path}: {time.ctime(mtime)}")
        
        return "\n".join(report)

# 使用示例
if __name__ == "__main__":
    # 创建项目管理器
    pm = ProjectManager("my_project")
    
    # 初始化项目结构
    pm.initialize()
    
    # 生成报告
    print("\n" + pm.generate_report())
    
    # 清理缓存
    pm.clean_cache()
```

### 2. 批量文件处理器

```python
from pathlib import Path
import shutil
from datetime import datetime

class FileProcessor:
    """批量文件处理器"""
    
    @staticmethod
    def rename_with_timestamp(directory, pattern="*"):
        """为文件添加时间戳前缀"""
        dir_path = Path(directory)
        timestamp = datetime.now().strftime("%Y%m%d")
        
        renamed = []
        for file_path in dir_path.glob(pattern):
            if file_path.is_file():
                new_name = f"{timestamp}_{file_path.name}"
                new_path = file_path.parent / new_name
                
                # 避免覆盖
                counter = 1
                while new_path.exists():
                    new_name = f"{timestamp}_{counter}_{file_path.name}"
                    new_path = file_path.parent / new_name
                    counter += 1
                
                file_path.rename(new_path)
                renamed.append((file_path, new_path))
                print(f"{file_path.name} -> {new_path.name}")
        
        return renamed
    
    @staticmethod
    def organize_by_extension(source_dir, target_dir=None):
        """按扩展名组织文件"""
        source = Path(source_dir)
        target = Path(target_dir) if target_dir else source / "organized"
        
        target.mkdir(parents=True, exist_ok=True)
        
        moved = {}
        for file_path in source.glob("*"):
            if file_path.is_file():
                # 获取扩展名（去掉点号）
                ext = file_path.suffix[1:] if file_path.suffix else "no_extension"
                
                # 创建扩展名目录
                ext_dir = target / ext
                ext_dir.mkdir(exist_ok=True)
                
                # 移动文件
                new_path = ext_dir / file_path.name
                
                # 处理重名
                counter = 1
                while new_path.exists():
                    stem = file_path.stem
                    new_name = f"{stem}_{counter}{file_path.suffix}"
                    new_path = ext_dir / new_name
                    counter += 1
                
                shutil.move(str(file_path), str(new_path))
                
                if ext not in moved:
                    moved[ext] = []
                moved[ext].append(new_path)
                print(f"移动: {file_path.name} -> {ext}/{new_path.name}")
        
        return moved
    
    @staticmethod
    def organize_by_date(source_dir, target_dir=None):
        """按修改日期组织文件"""
        source = Path(source_dir)
        target = Path(target_dir) if target_dir else source / "by_date"
        
        target.mkdir(parents=True, exist_ok=True)
        
        moved = {}
        for file_path in source.glob("*"):
            if file_path.is_file():
                # 获取修改日期
                mtime = file_path.stat().st_mtime
                date_str = datetime.fromtimestamp(mtime).strftime("%Y-%m")
                
                # 创建日期目录
                date_dir = target / date_str
                date_dir.mkdir(exist_ok=True)
                
                # 移动文件
                new_path = date_dir / file_path.name
                
                counter = 1
                while new_path.exists():
                    stem = file_path.stem
                    new_name = f"{stem}_{counter}{file_path.suffix}"
                    new_path = date_dir / new_name
                    counter += 1
                
                shutil.move(str(file_path), str(new_path))
                
                if date_str not in moved:
                    moved[date_str] = []
                moved[date_str].append(new_path)
        
        return moved
    
    @staticmethod
    def batch_convert_encoding(directory, from_encoding='gbk', to_encoding='utf-8', pattern="*.txt"):
        """批量转换文件编码"""
        dir_path = Path(directory)
        converted = []
        
        for file_path in dir_path.rglob(pattern):
            try:
                # 读取原编码
                content = file_path.read_text(encoding=from_encoding)
                # 写入新编码
                file_path.write_text(content, encoding=to_encoding)
                converted.append(file_path)
                print(f"转换: {file_path}")
            except Exception as e:
                print(f"失败: {file_path}: {e}")
        
        return converted
    
    @staticmethod
    def find_and_replace(directory, find_text, replace_text, extensions=None):
        """查找并替换文件内容"""
        dir_path = Path(directory)
        modified = []
        
        # 确定要处理的文件
        if extensions:
            files = []
            for ext in extensions:
                files.extend(dir_path.rglob(f"*{ext}"))
        else:
            files = [f for f in dir_path.rglob("*") if f.is_file()]
        
        for file_path in files:
            try:
                content = file_path.read_text(encoding='utf-8')
                if find_text in content:
                    new_content = content.replace(find_text, replace_text)
                    file_path.write_text(new_content, encoding='utf-8')
                    modified.append(file_path)
                    print(f"修改: {file_path}")
            except Exception as e:
                print(f"跳过: {file_path}: {e}")
        
        return modified

# 使用示例
if __name__ == "__main__":
    processor = FileProcessor()
    
    # 为文件添加时间戳
    # processor.rename_with_timestamp("downloads", "*.pdf")
    
    # 按扩展名组织文件
    # processor.organize_by_extension("downloads")
    
    # 按日期组织文件
    # processor.organize_by_date("documents")
    
    # 批量转换编码
    # processor.batch_convert_encoding("legacy_files", from_encoding='gbk', to_encoding='utf-8')
    
    # 查找替换
    # processor.find_and_replace("src", "old_api", "new_api", extensions=[".py"])
    pass
```

### 3. 日志文件分析器

```python
from pathlib import Path
from datetime import datetime, timedelta
import re
from collections import Counter

class LogAnalyzer:
    """日志文件分析器"""
    
    def __init__(self, log_dir):
        self.log_dir = Path(log_dir)
    
    def get_log_files(self, days=None, pattern="*.log"):
        """获取日志文件"""
        files = list(self.log_dir.glob(pattern))
        
        if days:
            cutoff = datetime.now() - timedelta(days=days)
            cutoff_timestamp = cutoff.timestamp()
            files = [f for f in files 
                    if f.stat().st_mtime >= cutoff_timestamp]
        
        return sorted(files, key=lambda f: f.stat().st_mtime)
    
    def search_errors(self, pattern=r'ERROR|CRITICAL|FATAL'):
        """搜索错误日志"""
        errors = []
        
        for log_file in self.get_log_files():
            try:
                content = log_file.read_text(encoding='utf-8')
                lines = content.splitlines()
                
                for line_num, line in enumerate(lines, 1):
                    if re.search(pattern, line, re.IGNORECASE):
                        errors.append({
                            'file': log_file.name,
                            'line': line_num,
                            'content': line.strip()
                        })
            except Exception as e:
                print(f"无法读取 {log_file}: {e}")
        
        return errors
    
    def analyze_access_log(self, log_file):
        """分析访问日志（Apache/Nginx 格式）"""
        path = Path(log_file)
        if not path.exists():
            return None
        
        # 正则匹配 IP、时间、请求、状态码等
        pattern = r'(\d+\.\d+\.\d+\.\d+).*\[(.*?)\].*"(\w+)\s+(.*?)\s+.*?"\s+(\d+)'
        
        ips = []
        methods = []
        urls = []
        status_codes = []
        
        try:
            content = path.read_text(encoding='utf-8')
            for line in content.splitlines():
                match = re.search(pattern, line)
                if match:
                    ip, timestamp, method, url, status = match.groups()
                    ips.append(ip)
                    methods.append(method)
                    urls.append(url)
                    status_codes.append(status)
        except Exception as e:
            print(f"分析失败: {e}")
            return None
        
        return {
            'total_requests': len(ips),
            'unique_ips': len(set(ips)),
            'top_ips': Counter(ips).most_common(10),
            'methods': dict(Counter(methods)),
            'top_urls': Counter(urls).most_common(10),
            'status_codes': dict(Counter(status_codes)),
        }
    
    def rotate_logs(self, keep_days=30):
        """日志轮转（删除旧日志）"""
        cutoff = datetime.now() - timedelta(days=keep_days)
        cutoff_timestamp = cutoff.timestamp()
        
        deleted = []
        for log_file in self.get_log_files():
            if log_file.stat().st_mtime < cutoff_timestamp:
                log_file.unlink()
                deleted.append(log_file)
                print(f"删除旧日志: {log_file.name}")
        
        return deleted
    
    def compress_old_logs(self, days=7):
        """压缩旧日志"""
        import gzip
        
        cutoff = datetime.now() - timedelta(days=days)
        cutoff_timestamp = cutoff.timestamp()
        
        compressed = []
        for log_file in self.get_log_files():
            if log_file.stat().st_mtime < cutoff_timestamp and log_file.suffix == '.log':
                # 压缩文件
                gz_path = log_file.with_suffix('.log.gz')
                
                with log_file.open('rb') as f_in:
                    with gzip.open(gz_path, 'wb') as f_out:
                        f_out.writelines(f_in)
                
                # 删除原文件
                log_file.unlink()
                compressed.append(gz_path)
                print(f"压缩: {log_file.name} -> {gz_path.name}")
        
        return compressed

# 使用示例
if __name__ == "__main__":
    analyzer = LogAnalyzer("logs")
    
    # 搜索错误
    errors = analyzer.search_errors()
    print(f"找到 {len(errors)} 个错误")
    for err in errors[:5]:  # 显示前5个
        print(f"  {err['file']}:{err['line']}: {err['content'][:80]}")
    
    # 分析访问日志
    # result = analyzer.analyze_access_log("logs/access.log")
    # if result:
    #     print(f"总请求数: {result['total_requests']}")
    #     print(f"独立IP数: {result['unique_ips']}")
```

---

## os.path 迁移指南

### 对照表

| os.path 方法 | pathlib 等价 | 说明 |
|--------------|-------------|------|
| `os.path.join(a, b)` | `Path(a) / b` | 路径拼接 |
| `os.path.basename(p)` | `Path(p).name` | 获取文件名 |
| `os.path.dirname(p)` | `Path(p).parent` | 获取目录 |
| `os.path.splitext(p)` | `Path(p).stem`, `Path(p).suffix` | 分离扩展名 |
| `os.path.exists(p)` | `Path(p).exists()` | 判断存在 |
| `os.path.isfile(p)` | `Path(p).is_file()` | 是否为文件 |
| `os.path.isdir(p)` | `Path(p).is_dir()` | 是否为目录 |
| `os.path.abspath(p)` | `Path(p).resolve()` | 绝对路径 |
| `os.path.normpath(p)` | `Path(p)` | 规范化路径 |
| `os.path.expanduser('~')` | `Path.home()` | 主目录 |
| `os.getcwd()` | `Path.cwd()` | 当前目录 |
| `os.listdir(p)` | `Path(p).iterdir()` | 列出目录 |
| `os.mkdir(p)` | `Path(p).mkdir()` | 创建目录 |
| `os.makedirs(p)` | `Path(p).mkdir(parents=True)` | 递归创建 |
| `os.remove(p)` | `Path(p).unlink()` | 删除文件 |
| `os.rmdir(p)` | `Path(p).rmdir()` | 删除空目录 |
| `os.rename(old, new)` | `Path(old).rename(new)` | 重命名 |
| `os.stat(p)` | `Path(p).stat()` | 文件属性 |
| `os.walk(p)` | `Path(p).rglob('*')` | 递归遍历 |

### 迁移示例

**迁移前（os.path）**：
```python
import os

# 拼接路径
config_path = os.path.join(os.getcwd(), 'config', 'settings.json')

# 检查文件
if os.path.exists(config_path) and os.path.isfile(config_path):
    # 读取文件
    with open(config_path, 'r') as f:
        content = f.read()
    
    # 获取文件信息
    filename = os.path.basename(config_path)
    dirname = os.path.dirname(config_path)
    name, ext = os.path.splitext(filename)

# 遍历目录
for root, dirs, files in os.walk('.'):
    for file in files:
        if file.endswith('.py'):
            filepath = os.path.join(root, file)
            print(filepath)
```

**迁移后（pathlib）**：
```python
from pathlib import Path

# 拼接路径
config_path = Path.cwd() / 'config' / 'settings.json'

# 检查文件
if config_path.exists() and config_path.is_file():
    # 读取文件
    content = config_path.read_text()
    
    # 获取文件信息
    filename = config_path.name
    dirname = config_path.parent
    name = config_path.stem
    ext = config_path.suffix

# 遍历目录
for py_file in Path('.').rglob('*.py'):
    print(py_file)
```

---

## 最佳实践

### 1. 使用 Path 对象而不是字符串

```python
from pathlib import Path

# ✅ 好
def process_file(file_path: Path):
    """处理文件，接受 Path 对象"""
    if not isinstance(file_path, Path):
        file_path = Path(file_path)
    
    if file_path.exists():
        return file_path.read_text()

# ❌ 不好
def process_file_bad(file_path: str):
    """处理文件，接受字符串"""
    if os.path.exists(file_path):
        with open(file_path) as f:
            return f.read()
```

### 2. 使用 / 运算符拼接路径

```python
from pathlib import Path

# ✅ 好
base = Path("data")
file_path = base / "processed" / "output.csv"

# ❌ 不好
file_path = Path(str(base) + "/processed/output.csv")
```

### 3. 使用 parents=True 和 exist_ok=True

```python
from pathlib import Path

# ✅ 好
output_dir = Path("output/2024/reports")
output_dir.mkdir(parents=True, exist_ok=True)

# ❌ 不好
if not output_dir.exists():
    output_dir.mkdir()  # 父目录不存在会失败
```

### 4. 使用 read_text/write_text 处理小文件

```python
from pathlib import Path

# ✅ 好（小文件）
config = Path("config.json").read_text()

# ✅ 好（大文件）
with Path("large_file.txt").open() as f:
    for line in f:
        process(line)

# ❌ 不好（大文件）
content = Path("large_file.txt").read_text()  # 可能耗尽内存
```

### 5. 使用 rglob 替代 os.walk

```python
from pathlib import Path

# ✅ 好
for py_file in Path(".").rglob("*.py"):
    print(py_file)

# ❌ 不好（使用 os.walk）
import os
for root, dirs, files in os.walk("."):
    for file in files:
        if file.endswith(".py"):
            print(os.path.join(root, file))
```

### 6. 使用 with_suffix 修改扩展名

```python
from pathlib import Path

# ✅ 好
source = Path("document.md")
target = source.with_suffix(".html")

# ❌ 不好
target = Path(str(source).replace(".md", ".html"))
```

### 7. 处理符号链接

```python
from pathlib import Path

path = Path("link_or_file")

# 检查是否为符号链接
if path.is_symlink():
    # 获取链接目标
    target = path.readlink()
    print(f"链接指向: {target}")

# 解析符号链接
real_path = path.resolve()
```

---

## 常见问题

### Q1: 如何处理 Windows 路径中的反斜杠？

```python
from pathlib import Path

# pathlib 自动处理平台差异
# Windows
path = Path("C:/Users/user/file.txt")  # 可以使用正斜杠
# 或
path = Path(r"C:\Users\user\file.txt")  # 使用原始字符串

# Unix/Linux/macOS
path = Path("/home/user/file.txt")
```

### Q2: 如何判断路径是否在某个目录下？

```python
from pathlib import Path

project_dir = Path("/home/user/project")
file_path = Path("/home/user/project/src/main.py")

# 方法1：使用 is_relative_to (Python 3.9+)
if file_path.is_relative_to(project_dir):
    print("文件在项目目录下")

# 方法2：检查父目录
if project_dir in file_path.parents:
    print("文件在项目目录下")

# 方法3：字符串比较
if str(file_path).startswith(str(project_dir)):
    print("文件在项目目录下")
```

### Q3: 如何获取相对路径？

```python
from pathlib import Path

base = Path("/home/user/project")
full_path = Path("/home/user/project/src/utils/helpers.py")

# 获取相对路径
rel_path = full_path.relative_to(base)
print(rel_path)  # src/utils/helpers.py
```

### Q4: 如何处理 ~ (主目录)？

```python
from pathlib import Path

# ✅ 使用 Path.home()
home = Path.home()
config = home / ".config" / "app" / "settings.json"

# ✅ 使用 expanduser()
path = Path("~/.bashrc").expanduser()

# ❌ 不会自动展开
path = Path("~/.bashrc")  # 字面上的 ~ 目录
```

### Q5: 如何安全删除非空目录？

```python
from pathlib import Path
import shutil

directory = Path("temp_folder")

# 方法1：使用 shutil.rmtree
if directory.exists():
    shutil.rmtree(directory)

# 方法2：递归删除
def remove_tree(path):
    path = Path(path)
    if path.is_file():
        path.unlink()
    elif path.is_dir():
        for child in path.iterdir():
            remove_tree(child)
        path.rmdir()
```

### Q6: 如何处理文件名中的特殊字符？

```python
from pathlib import Path
import re

def sanitize_filename(filename):
    """清理文件名，移除非法字符"""
    # 移除/替换非法字符
    filename = re.sub(r'[<>:"/\\|?*]', '_', filename)
    # 移除开头和结尾的点和空格
    filename = filename.strip('. ')
    # 限制长度
    max_length = 255
    if len(filename) > max_length:
        name, ext = Path(filename).stem, Path(filename).suffix
        filename = name[:max_length-len(ext)] + ext
    return filename

# 使用
safe_name = sanitize_filename("file: with <illegal> chars?.txt")
print(safe_name)  # file_ with _illegal_ chars_.txt
```

---

## 性能对比

```python
import timeit
from pathlib import Path
import os

# 测试1：路径拼接
def test_join_pathlib():
    return Path("/home") / "user" / "file.txt"

def test_join_os():
    return os.path.join("/home", "user", "file.txt")

# 测试2：判断文件存在
def test_exists_pathlib():
    return Path(".").exists()

def test_exists_os():
    return os.path.exists(".")

# 测试3：列出目录
def test_list_pathlib():
    return list(Path(".").iterdir())

def test_list_os():
    return os.listdir(".")

# 运行测试
tests = [
    ("路径拼接 - pathlib", test_join_pathlib),
    ("路径拼接 - os.path", test_join_os),
    ("判断存在 - pathlib", test_exists_pathlib),
    ("判断存在 - os.path", test_exists_os),
    ("列出目录 - pathlib", test_list_pathlib),
    ("列出目录 - os.path", test_list_os),
]

print("性能测试结果（100000次迭代）:")
print("-" * 60)

for name, func in tests:
    time = timeit.timeit(func, number=100000)
    print(f"{name}: {time:.4f} 秒")
```

**性能总结**：
- pathlib 在路径拼接上略慢于 os.path（因为需要创建对象）
- pathlib 在复杂操作中更高效（减少了字符串操作）
- 对于大多数应用，性能差异可以忽略不计
- pathlib 的可读性和易用性远超 os.path

---

## 总结与建议

### 何时使用 pathlib

✅ **推荐使用场景**：
- 新项目或新代码
- 需要跨平台兼容的代码
- 复杂的路径操作
- 文件系统遍历和搜索
- 需要可读性强的代码

❌ **可以继续使用 os.path**：
- 维护旧代码时保持一致性
- 需要极致性能的底层代码
- 与只接受字符串的老库交互

### 最后的建议

1. **优先使用 pathlib**：现代 Python 项目应该使用 pathlib
2. **保持一致性**：在同一项目中不要混用 pathlib 和 os.path
3. **类型注解**：使用 `Path` 类型注解提高代码质量
4. **异常处理**：pathlib 操作可能抛出异常，注意捕获
5. **测试**：编写单元测试确保路径操作的正确性

```python
from pathlib import Path
from typing import Optional

def process_directory(
    directory: Path,
    pattern: str = "*.txt",
    recursive: bool = True
) -> list[Path]:
    """
    处理目录中的文件
    
    Args:
        directory: 目录路径
        pattern: 文件匹配模式
        recursive: 是否递归查找
    
    Returns:
        匹配的文件路径列表
    """
    if not isinstance(directory, Path):
        directory = Path(directory)
    
    if not directory.is_dir():
        raise ValueError(f"{directory} 不是有效的目录")
    
    if recursive:
        return list(directory.rglob(pattern))
    else:
        return list(directory.glob(pattern))
```

---

## 参考资源

- [Python 官方文档 - pathlib](https://docs.python.org/3/library/pathlib.html)
- [PEP 428 - pathlib 提案](https://www.python.org/dev/peps/pep-0428/)
- [Real Python - pathlib 教程](https://realpython.com/python-pathlib/)

**恭喜！** 你已经完成了 pathlib 完全教程的学习！🎉
