# Pathlib 完全教程（一）：基础概念与创建路径

## 目录

- [为什么使用 pathlib](#为什么使用-pathlib)
- [pathlib vs os.path 对比](#pathlib-vs-ospath-对比)
- [Path 对象创建](#path-对象创建)
- [路径类型](#路径类型)
- [基本属性](#基本属性)

---

## 为什么使用 pathlib

pathlib 是 Python 3.4+ 引入的面向对象的文件系统路径库，相比 os.path 有以下优势：

1. **面向对象**：路径是对象，可以链式调用
2. **跨平台**：自动处理不同操作系统的路径分隔符
3. **直观易读**：使用 `/` 运算符拼接路径
4. **功能丰富**：集成了路径操作、文件操作、目录遍历等
5. **类型安全**：返回 Path 对象而不是字符串

```python
from pathlib import Path

# pathlib 方式（推荐）
path = Path.home() / "documents" / "file.txt"
if path.exists():
    content = path.read_text()

# os.path 方式（传统）
import os
path = os.path.join(os.path.expanduser("~"), "documents", "file.txt")
if os.path.exists(path):
    with open(path, 'r') as f:
        content = f.read()
```

---

## pathlib vs os.path 对比

| 功能 | os.path | pathlib |
|------|---------|---------|
| 拼接路径 | `os.path.join(a, b)` | `Path(a) / b` |
| 获取文件名 | `os.path.basename(path)` | `path.name` |
| 获取目录 | `os.path.dirname(path)` | `path.parent` |
| 获取扩展名 | `os.path.splitext(path)[1]` | `path.suffix` |
| 判断存在 | `os.path.exists(path)` | `path.exists()` |
| 判断是文件 | `os.path.isfile(path)` | `path.is_file()` |
| 判断是目录 | `os.path.isdir(path)` | `path.is_dir()` |
| 绝对路径 | `os.path.abspath(path)` | `path.resolve()` |
| 列出目录 | `os.listdir(path)` | `path.iterdir()` |
| 读取文件 | `open(path).read()` | `path.read_text()` |
| 写入文件 | `open(path, 'w').write()` | `path.write_text()` |

---

## Path 对象创建

### 1. 基本创建方式

```python
from pathlib import Path

# 方式1：直接创建
path = Path("/home/user/documents/file.txt")

# 方式2：使用字符串
path = Path("/home/user") / "documents" / "file.txt"

# 方式3：使用多个参数
path = Path("/home", "user", "documents", "file.txt")

# 方式4：从当前路径创建
path = Path("relative/path/file.txt")

# 方式5：使用点号（当前目录）
path = Path(".")

# 方式6：使用双点号（父目录）
path = Path("..")
```

**说明**：
- Path 构造函数接受字符串或多个路径组件
- 使用 `/` 运算符拼接路径（最推荐）
- 自动处理路径分隔符（Windows: `\`, Unix: `/`）

### 2. 特殊路径创建

```python
from pathlib import Path

# 当前工作目录
current_dir = Path.cwd()
print(f"当前工作目录: {current_dir}")

# 用户主目录
home_dir = Path.home()
print(f"用户主目录: {home_dir}")

# 示例输出：
# macOS/Linux: /Users/username 或 /home/username
# Windows: C:\Users\username
```

**方法说明**：

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `Path.cwd()` | Path 对象 | 返回当前工作目录（Current Working Directory） |
| `Path.home()` | Path 对象 | 返回当前用户的主目录 |

### 3. 平台特定路径

```python
from pathlib import Path, PurePosixPath, PureWindowsPath

# 自动识别当前平台
path = Path("/home/user/file.txt")  # Unix 风格
print(type(path))  # PosixPath (Unix) 或 WindowsPath (Windows)

# 强制使用 Unix 风格（纯路径，不访问文件系统）
posix_path = PurePosixPath("/home/user/file.txt")
print(posix_path)  # /home/user/file.txt

# 强制使用 Windows 风格（纯路径）
win_path = PureWindowsPath("C:\\Users\\user\\file.txt")
print(win_path)  # C:\Users\user\file.txt
```

**类说明**：

| 类 | 说明 | 用途 |
|----|------|------|
| `Path` | 具体路径类，自动识别平台 | 日常使用，访问文件系统 |
| `PosixPath` | Unix/Linux/macOS 具体路径 | Unix 系统专用 |
| `WindowsPath` | Windows 具体路径 | Windows 系统专用 |
| `PurePath` | 纯路径基类（不访问文件系统） | 路径计算，跨平台处理 |
| `PurePosixPath` | Unix 风格纯路径 | 处理 Unix 路径字符串 |
| `PureWindowsPath` | Windows 风格纯路径 | 处理 Windows 路径字符串 |

**Pure vs 具体路径**：
- **Pure（纯路径）**：只做路径字符串操作，不访问文件系统，可跨平台
- **具体路径**：可以访问文件系统，执行 I/O 操作

---

## 路径类型

### 1. 绝对路径 vs 相对路径

```python
from pathlib import Path

# 绝对路径
abs_path = Path("/home/user/documents/file.txt")
print(abs_path.is_absolute())  # True

# 相对路径
rel_path = Path("documents/file.txt")
print(rel_path.is_absolute())  # False

# 转换为绝对路径
abs_from_rel = rel_path.resolve()
print(abs_from_rel)  # /current/working/dir/documents/file.txt
```

**方法说明**：

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `path.is_absolute()` | bool | 判断是否为绝对路径 |
| `path.resolve()` | Path | 转换为绝对路径，解析符号链接 |
| `path.absolute()` | Path | 转换为绝对路径，不解析符号链接 |

**区别**：
```python
# resolve() 会解析符号链接和 .. 
path = Path("../data")
print(path.resolve())  # /home/user/data （完整解析）

# absolute() 只是添加当前目录前缀
print(path.absolute())  # /home/user/project/../data （保留 ..）
```

### 2. 路径拼接

```python
from pathlib import Path

# 方式1：使用 / 运算符（推荐）
base = Path("/home/user")
file_path = base / "documents" / "file.txt"
print(file_path)  # /home/user/documents/file.txt

# 方式2：使用 joinpath() 方法
file_path = base.joinpath("documents", "file.txt")
print(file_path)  # /home/user/documents/file.txt

# 方式3：多级拼接
path = Path("/") / "home" / "user" / "documents" / "file.txt"

# 拼接时自动处理重复的分隔符
path = Path("/home/user/") / "documents" / "file.txt"
print(path)  # /home/user/documents/file.txt （自动清理）

# 如果拼接的是绝对路径，会替换而不是追加
base = Path("/home/user")
path = base / "/etc/config"
print(path)  # /etc/config （被替换了）
```

**注意事项**：
- `/` 运算符可以用于 Path 对象和字符串
- 拼接绝对路径会替换掉之前的路径
- 自动处理路径分隔符

---

## 基本属性

### 1. 路径组成部分

```python
from pathlib import Path

path = Path("/home/user/documents/report.tar.gz")

# 完整路径
print(f"完整路径: {path}")  
# /home/user/documents/report.tar.gz

# 文件名（包含扩展名）
print(f"文件名: {path.name}")  
# report.tar.gz

# 文件名（不含扩展名）
print(f"主文件名: {path.stem}")  
# report.tar

# 扩展名
print(f"扩展名: {path.suffix}")  
# .gz

# 所有扩展名
print(f"所有扩展名: {path.suffixes}")  
# ['.tar', '.gz']

# 父目录
print(f"父目录: {path.parent}")  
# /home/user/documents

# 所有父目录
print(f"所有父目录: {list(path.parents)}")  
# [PosixPath('/home/user/documents'), 
#  PosixPath('/home/user'), 
#  PosixPath('/home'), 
#  PosixPath('/')]
```

**属性说明**：

| 属性 | 类型 | 说明 | 示例 |
|------|------|------|------|
| `path.name` | str | 文件名（包含扩展名） | `file.txt` |
| `path.stem` | str | 文件名主干（不含扩展名） | `file` |
| `path.suffix` | str | 最后一个扩展名 | `.txt` |
| `path.suffixes` | list[str] | 所有扩展名列表 | `['.tar', '.gz']` |
| `path.parent` | Path | 直接父目录 | `/home/user` |
| `path.parents` | 序列 | 所有父目录（由近到远） | `[/home/user, /home, /]` |
| `path.anchor` | str | 路径锚点（根目录或驱动器） | `/` 或 `C:\` |
| `path.parts` | tuple | 路径各部分组成的元组 | `('/', 'home', 'user', 'file.txt')` |

### 2. 属性详细示例

```python
from pathlib import Path

# 示例1：处理多重扩展名
path = Path("archive.tar.gz")
print(path.stem)       # archive.tar
print(path.suffix)     # .gz
print(path.suffixes)   # ['.tar', '.gz']

# 获取真正的文件名（去掉所有扩展名）
true_name = path.name
for suffix in path.suffixes:
    true_name = true_name.replace(suffix, '', 1)
print(true_name)  # archive

# 示例2：路径分解
path = Path("/home/user/documents/file.txt")
print(path.parts)  # ('/', 'home', 'user', 'documents', 'file.txt')

# 遍历路径部分
for part in path.parts:
    print(part)
# /
# home
# user
# documents
# file.txt

# 示例3：访问特定层级的父目录
path = Path("/home/user/documents/reports/2024/file.txt")
print(path.parent)           # /home/user/documents/reports/2024
print(path.parent.parent)    # /home/user/documents/reports
print(path.parents[0])       # /home/user/documents/reports/2024
print(path.parents[1])       # /home/user/documents/reports
print(path.parents[2])       # /home/user/documents

# 示例4：Windows 路径的锚点
if Path.cwd().anchor:  # 检查是否有锚点
    win_path = Path("C:/Users/user/file.txt")
    print(win_path.anchor)  # C:\ (Windows)
    
unix_path = Path("/home/user/file.txt")
print(unix_path.anchor)  # / (Unix/Linux/macOS)
```

### 3. 路径比较

```python
from pathlib import Path

# 路径相等性比较
path1 = Path("/home/user/file.txt")
path2 = Path("/home/user/file.txt")
path3 = Path("/home/user/../user/file.txt")

print(path1 == path2)  # True
print(path1 == path3)  # False（字符串不同）

# 解析后比较
print(path1.resolve() == path3.resolve())  # True（解析后相同）

# 路径排序
paths = [
    Path("/home/user/z.txt"),
    Path("/home/user/a.txt"),
    Path("/home/user/m.txt"),
]
sorted_paths = sorted(paths)
for p in sorted_paths:
    print(p)
# /home/user/a.txt
# /home/user/m.txt
# /home/user/z.txt

# 检查路径是否在某个目录下
project_dir = Path("/home/user/project")
file_path = Path("/home/user/project/src/main.py")

# 方法1：使用字符串比较
is_inside = str(file_path).startswith(str(project_dir))
print(is_inside)  # True

# 方法2：使用 resolve 比较
is_inside = project_dir in file_path.parents
print(is_inside)  # True

# 方法3：使用 is_relative_to (Python 3.9+)
try:
    is_inside = file_path.is_relative_to(project_dir)
    print(is_inside)  # True
except AttributeError:
    print("需要 Python 3.9+")
```

---

## 实用技巧

### 1. 获取脚本所在目录

```python
from pathlib import Path

# 方式1：使用 __file__（推荐）
script_dir = Path(__file__).parent
print(f"脚本目录: {script_dir}")

# 方式2：使用 resolve() 获取绝对路径
script_dir = Path(__file__).parent.resolve()
print(f"脚本绝对路径: {script_dir}")

# 获取项目根目录（假设脚本在 src/ 目录下）
project_root = Path(__file__).parent.parent
print(f"项目根目录: {project_root}")
```

### 2. 构建配置文件路径

```python
from pathlib import Path

# 获取脚本所在目录
BASE_DIR = Path(__file__).parent.resolve()

# 构建各种路径
CONFIG_DIR = BASE_DIR / "config"
DATA_DIR = BASE_DIR / "data"
LOG_DIR = BASE_DIR / "logs"

# 配置文件路径
config_file = CONFIG_DIR / "settings.json"
db_file = DATA_DIR / "database.sqlite"
log_file = LOG_DIR / "app.log"

print(f"配置文件: {config_file}")
print(f"数据库: {db_file}")
print(f"日志文件: {log_file}")
```

### 3. 跨平台路径处理

```python
from pathlib import Path

# 自动适配当前平台
def get_data_dir():
    """获取数据目录，跨平台兼容"""
    if Path.home().drive:  # Windows
        return Path.home() / "AppData" / "Local" / "MyApp"
    else:  # Unix/Linux/macOS
        return Path.home() / ".myapp"

data_dir = get_data_dir()
print(f"数据目录: {data_dir}")

# 使用纯路径处理字符串（不访问文件系统）
from pathlib import PurePosixPath, PureWindowsPath

# 在任何平台处理 Windows 路径字符串
win_path = PureWindowsPath("C:/Users/user/file.txt")
print(win_path.name)  # file.txt

# 在任何平台处理 Unix 路径字符串
unix_path = PurePosixPath("/home/user/file.txt")
print(unix_path.name)  # file.txt
```

---

## 小结

本节介绍了：
- ✅ pathlib 的优势和基本概念
- ✅ Path 对象的创建方法
- ✅ 绝对路径和相对路径
- ✅ 路径拼接技巧
- ✅ 路径的基本属性（name, stem, suffix, parent 等）
- ✅ 跨平台路径处理

**下一节预告**：路径判断与检查、文件和目录的创建删除操作。
