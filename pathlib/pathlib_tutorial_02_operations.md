# Pathlib 完全教程（二）：路径判断与文件操作

## 目录

- [路径判断方法](#路径判断方法)
- [文件和目录创建](#文件和目录创建)
- [文件和目录删除](#文件和目录删除)
- [文件读写操作](#文件读写操作)
- [路径修改方法](#路径修改方法)

---

## 路径判断方法

### 1. 存在性判断

```python
from pathlib import Path

path = Path("example.txt")

# 判断路径是否存在（文件或目录都可以）
if path.exists():
    print(f"{path} 存在")
else:
    print(f"{path} 不存在")

# 判断是否为文件
if path.is_file():
    print(f"{path} 是文件")

# 判断是否为目录
if path.is_dir():
    print(f"{path} 是目录")

# 判断是否为符号链接
if path.is_symlink():
    print(f"{path} 是符号链接")

# 判断是否为挂载点（Unix）
if path.is_mount():
    print(f"{path} 是挂载点")

# 判断是否为套接字
if path.is_socket():
    print(f"{path} 是套接字")

# 判断是否为 FIFO（命名管道）
if path.is_fifo():
    print(f"{path} 是 FIFO")

# 判断是否为块设备
if path.is_block_device():
    print(f"{path} 是块设备")

# 判断是否为字符设备
if path.is_char_device():
    print(f"{path} 是字符设备")
```

**方法总览**：

| 方法 | 返回值 | 说明 |
|------|--------|------|
| `path.exists()` | bool | 路径是否存在 |
| `path.is_file()` | bool | 是否为文件 |
| `path.is_dir()` | bool | 是否为目录 |
| `path.is_symlink()` | bool | 是否为符号链接 |
| `path.is_mount()` | bool | 是否为挂载点（Unix） |
| `path.is_socket()` | bool | 是否为套接字 |
| `path.is_fifo()` | bool | 是否为 FIFO（命名管道） |
| `path.is_block_device()` | bool | 是否为块设备 |
| `path.is_char_device()` | bool | 是否为字符设备 |
| `path.is_absolute()` | bool | 是否为绝对路径 |
| `path.is_relative_to(other)` | bool | 是否相对于 other（Python 3.9+） |
| `path.is_reserved()` | bool | 是否为保留路径（Windows） |

### 2. 实用判断示例

```python
from pathlib import Path

def check_path(path):
    """全面检查路径信息"""
    p = Path(path)
    
    print(f"路径: {p}")
    print(f"  存在: {p.exists()}")
    
    if p.exists():
        print(f"  是文件: {p.is_file()}")
        print(f"  是目录: {p.is_dir()}")
        print(f"  是符号链接: {p.is_symlink()}")
        print(f"  绝对路径: {p.is_absolute()}")
        
        if p.is_symlink():
            print(f"  链接目标: {p.readlink()}")

# 使用示例
check_path("example.txt")
check_path("/usr/bin")
check_path(".")
```

### 3. 文件属性获取

```python
from pathlib import Path
import time

path = Path("example.txt")

if path.exists():
    # 获取文件统计信息
    stat = path.stat()
    
    print(f"文件大小: {stat.st_size} 字节")
    print(f"文件大小: {stat.st_size / 1024:.2f} KB")
    print(f"文件大小: {stat.st_size / 1024 / 1024:.2f} MB")
    
    # 时间信息
    print(f"创建时间: {time.ctime(stat.st_ctime)}")
    print(f"修改时间: {time.ctime(stat.st_mtime)}")
    print(f"访问时间: {time.ctime(stat.st_atime)}")
    
    # 权限信息（Unix）
    print(f"文件模式: {oct(stat.st_mode)}")
    print(f"文件权限: {oct(stat.st_mode)[-3:]}")
    
    # 所有者信息（Unix）
    print(f"用户 ID: {stat.st_uid}")
    print(f"组 ID: {stat.st_gid}")
```

**stat() 常用属性**：

| 属性 | 说明 |
|------|------|
| `st_size` | 文件大小（字节） |
| `st_mtime` | 最后修改时间（时间戳） |
| `st_atime` | 最后访问时间（时间戳） |
| `st_ctime` | 创建时间（Windows）/元数据修改时间（Unix） |
| `st_mode` | 文件模式（权限） |
| `st_uid` | 用户 ID（Unix） |
| `st_gid` | 组 ID（Unix） |
| `st_ino` | inode 号（Unix） |
| `st_dev` | 设备 ID |

### 4. 文件大小格式化

```python
from pathlib import Path

def format_size(size_bytes):
    """格式化文件大小"""
    for unit in ['B', 'KB', 'MB', 'GB', 'TB']:
        if size_bytes < 1024.0:
            return f"{size_bytes:.2f} {unit}"
        size_bytes /= 1024.0
    return f"{size_bytes:.2f} PB"

path = Path("large_file.dat")
if path.exists():
    size = path.stat().st_size
    print(f"文件大小: {format_size(size)}")
```

---

## 文件和目录创建

### 1. 创建目录

```python
from pathlib import Path

# 创建单层目录
dir_path = Path("new_folder")
dir_path.mkdir()  # 如果父目录不存在会报错

# 创建多层目录（推荐）
deep_dir = Path("parent/child/grandchild")
deep_dir.mkdir(parents=True)  # 自动创建所有父目录

# 如果目录已存在，忽略错误
dir_path.mkdir(exist_ok=True)

# 组合使用（最常用）
Path("data/processed/2024").mkdir(parents=True, exist_ok=True)

# 创建带权限的目录（Unix）
Path("secure_folder").mkdir(mode=0o700)  # 仅所有者可读写执行
```

**mkdir() 参数**：

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `mode` | int | 0o777 | 目录权限（Unix） |
| `parents` | bool | False | 是否创建父目录 |
| `exist_ok` | bool | False | 目录存在时是否报错 |

**最佳实践**：
```python
# 推荐：安全创建目录
def ensure_dir(path):
    """确保目录存在"""
    Path(path).mkdir(parents=True, exist_ok=True)

ensure_dir("logs/2024/01")
```

### 2. 创建文件

```python
from pathlib import Path

# 方式1：创建空文件
file_path = Path("empty.txt")
file_path.touch()  # 如果文件存在，更新修改时间

# 方式2：创建并写入内容
file_path = Path("content.txt")
file_path.write_text("Hello, World!")

# 方式3：使用 open（更灵活）
file_path = Path("data.txt")
with file_path.open('w') as f:
    f.write("Line 1\n")
    f.write("Line 2\n")

# touch() 的高级用法
file_path = Path("timestamp.txt")
file_path.touch(exist_ok=True)  # 不报错

# 设置文件为只读后创建（Unix）
file_path.touch(mode=0o444)
```

**touch() 参数**：

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `mode` | int | 0o666 | 文件权限（Unix） |
| `exist_ok` | bool | True | 文件存在时是否报错 |

### 3. 创建符号链接

```python
from pathlib import Path

# 创建符号链接
source = Path("original.txt")
link = Path("link_to_original.txt")

# 确保源文件存在
source.touch()

# 创建链接
link.symlink_to(source)

# 检查
print(f"是符号链接: {link.is_symlink()}")
print(f"链接目标: {link.readlink()}")

# 创建目录的符号链接
source_dir = Path("original_dir")
source_dir.mkdir(exist_ok=True)

link_dir = Path("link_to_dir")
link_dir.symlink_to(source_dir)

# 硬链接（Unix）
try:
    hardlink = Path("hardlink.txt")
    hardlink.hardlink_to(source)
except OSError as e:
    print(f"创建硬链接失败: {e}")
```

---

## 文件和目录删除

### 1. 删除文件

```python
from pathlib import Path

file_path = Path("to_delete.txt")

# 删除文件
if file_path.exists():
    file_path.unlink()
    print(f"已删除: {file_path}")

# 删除时忽略不存在的文件（Python 3.8+）
file_path.unlink(missing_ok=True)

# 安全删除函数
def safe_remove(path):
    """安全删除文件"""
    try:
        Path(path).unlink(missing_ok=True)
        print(f"已删除: {path}")
        return True
    except Exception as e:
        print(f"删除失败: {e}")
        return False

safe_remove("old_file.txt")
```

### 2. 删除目录

```python
from pathlib import Path
import shutil

# 删除空目录
empty_dir = Path("empty_folder")
if empty_dir.exists() and empty_dir.is_dir():
    empty_dir.rmdir()  # 只能删除空目录

# 删除非空目录（使用 shutil）
non_empty_dir = Path("folder_with_files")
if non_empty_dir.exists():
    shutil.rmtree(non_empty_dir)
    print(f"已删除目录及其内容: {non_empty_dir}")

# 安全删除目录树
def remove_tree(path):
    """安全删除目录树"""
    path = Path(path)
    if not path.exists():
        return
    
    if path.is_file():
        path.unlink()
    elif path.is_dir():
        shutil.rmtree(path)
    print(f"已删除: {path}")

remove_tree("old_project")
```

### 3. 清空目录内容

```python
from pathlib import Path

def clear_directory(dir_path):
    """清空目录但保留目录本身"""
    dir_path = Path(dir_path)
    
    if not dir_path.is_dir():
        return
    
    for item in dir_path.iterdir():
        if item.is_file():
            item.unlink()
        elif item.is_dir():
            import shutil
            shutil.rmtree(item)
    
    print(f"已清空目录: {dir_path}")

clear_directory("temp")
```

---

## 文件读写操作

### 1. 读取文件

```python
from pathlib import Path

file_path = Path("example.txt")

# 方式1：读取全部文本
content = file_path.read_text(encoding='utf-8')
print(content)

# 方式2：读取二进制数据
binary_data = file_path.read_bytes()
print(f"文件大小: {len(binary_data)} 字节")

# 方式3：逐行读取（推荐处理大文件）
with file_path.open('r', encoding='utf-8') as f:
    for line in f:
        print(line.strip())

# 方式4：读取所有行到列表
with file_path.open('r', encoding='utf-8') as f:
    lines = f.readlines()

# 方式5：使用 read_text 并分割
lines = file_path.read_text(encoding='utf-8').splitlines()
```

**读取方法对比**：

| 方法 | 适用场景 | 优点 | 缺点 |
|------|----------|------|------|
| `read_text()` | 小文件 | 简洁 | 一次性加载到内存 |
| `read_bytes()` | 二进制文件 | 处理非文本数据 | 内存占用大 |
| `open()` | 大文件、逐行处理 | 内存友好 | 需要手动关闭 |
| 上下文管理器 | 推荐 | 自动关闭文件 | 稍显冗长 |

### 2. 写入文件

```python
from pathlib import Path

file_path = Path("output.txt")

# 方式1：写入文本（覆盖）
file_path.write_text("Hello, World!\n", encoding='utf-8')

# 方式2：写入二进制
data = bytes([0x48, 0x65, 0x6C, 0x6C, 0x6F])  # "Hello"
file_path.write_bytes(data)

# 方式3：追加内容
with file_path.open('a', encoding='utf-8') as f:
    f.write("New line\n")

# 方式4：写入多行
lines = ["Line 1", "Line 2", "Line 3"]
file_path.write_text('\n'.join(lines), encoding='utf-8')

# 方式5：使用 open 精确控制
with file_path.open('w', encoding='utf-8') as f:
    f.write("First line\n")
    f.write("Second line\n")
    f.writelines(["Third line\n", "Fourth line\n"])
```

**写入模式**：

| 模式 | 说明 |
|------|------|
| `'w'` | 写入（覆盖） |
| `'a'` | 追加 |
| `'x'` | 独占创建（文件存在则失败） |
| `'b'` | 二进制模式（如 'wb', 'rb'） |
| `'t'` | 文本模式（默认） |
| `'+'` | 读写模式（如 'r+', 'w+'） |

### 3. 实用文件操作示例

```python
from pathlib import Path
import json

# JSON 文件读写
def save_json(data, file_path):
    """保存数据到 JSON 文件"""
    Path(file_path).write_text(
        json.dumps(data, indent=2, ensure_ascii=False),
        encoding='utf-8'
    )

def load_json(file_path):
    """从 JSON 文件加载数据"""
    return json.loads(
        Path(file_path).read_text(encoding='utf-8')
    )

# 使用示例
data = {"name": "Alice", "age": 30, "city": "北京"}
save_json(data, "config.json")
loaded = load_json("config.json")
print(loaded)

# 逐行处理大文件
def process_large_file(file_path):
    """逐行处理大文件"""
    path = Path(file_path)
    line_count = 0
    
    with path.open('r', encoding='utf-8') as f:
        for line in f:
            line_count += 1
            # 处理每一行
            if line.strip():  # 跳过空行
                print(f"Line {line_count}: {line[:50]}...")  # 只显示前50字符
    
    print(f"总行数: {line_count}")

# 文件复制
def copy_file(source, dest):
    """复制文件"""
    source_path = Path(source)
    dest_path = Path(dest)
    
    # 方式1：使用 read_bytes/write_bytes
    dest_path.write_bytes(source_path.read_bytes())
    
    # 方式2：使用 shutil（更高效）
    import shutil
    shutil.copy2(source_path, dest_path)  # 保留元数据
```

---

## 路径修改方法

### 1. 重命名和移动

```python
from pathlib import Path

# 重命名文件
old_path = Path("old_name.txt")
new_path = Path("new_name.txt")

old_path.rename(new_path)

# 移动文件到其他目录
source = Path("file.txt")
dest = Path("archive/file.txt")

# 确保目标目录存在
dest.parent.mkdir(parents=True, exist_ok=True)
source.rename(dest)

# 使用 replace（如果目标存在会覆盖）
source.replace(dest)

# 安全移动函数
def move_file(source, dest):
    """安全移动文件"""
    source = Path(source)
    dest = Path(dest)
    
    if not source.exists():
        print(f"源文件不存在: {source}")
        return False
    
    dest.parent.mkdir(parents=True, exist_ok=True)
    source.rename(dest)
    print(f"已移动: {source} -> {dest}")
    return True

move_file("data.csv", "backup/2024/data.csv")
```

**rename() vs replace()**：

| 方法 | 目标存在时 | 跨文件系统 |
|------|-----------|-----------|
| `rename()` | 抛出异常 | 可能失败 |
| `replace()` | 覆盖 | 可能失败 |

### 2. 修改扩展名

```python
from pathlib import Path

# 方式1：使用 with_suffix()
path = Path("document.txt")
new_path = path.with_suffix(".md")
print(new_path)  # document.md

# 方式2：添加扩展名
path = Path("archive.tar")
new_path = path.with_suffix(".tar.gz")
print(new_path)  # archive.tar.gz（注意：只替换最后一个后缀）

# 正确处理多重扩展名
path = Path("file.tar.gz")
# 移除所有扩展名
base = Path(path.stem).stem  # file
new_path = path.parent / f"{base}.zip"
print(new_path)  # file.zip

# 批量修改扩展名
def change_extensions(directory, old_ext, new_ext):
    """批量修改文件扩展名"""
    for file_path in Path(directory).glob(f"*{old_ext}"):
        new_path = file_path.with_suffix(new_ext)
        file_path.rename(new_path)
        print(f"{file_path.name} -> {new_path.name}")

change_extensions("images", ".jpeg", ".jpg")
```

### 3. 修改文件名

```python
from pathlib import Path

# 方式1：使用 with_name()
path = Path("/home/user/old_name.txt")
new_path = path.with_name("new_name.txt")
print(new_path)  # /home/user/new_name.txt

# 方式2：保持扩展名，只改名称
path = Path("report_2023.pdf")
new_path = path.with_stem("report_2024")
print(new_path)  # report_2024.pdf

# with_stem() Python 3.9+
# 对于旧版本Python，使用：
def with_stem(path, new_stem):
    """替换文件名主干（兼容旧版本）"""
    path = Path(path)
    return path.with_name(new_stem + path.suffix)

new_path = with_stem("document.txt", "letter")
print(new_path)  # letter.txt
```

### 4. 修改父目录

```python
from pathlib import Path

# 使用 with_name() 改变同级目录下的文件
path = Path("/data/2023/report.pdf")
new_path = path.with_name("summary.pdf")
print(new_path)  # /data/2023/summary.pdf

# 改变父目录
path = Path("/data/2023/report.pdf")
new_parent = Path("/data/2024")
new_path = new_parent / path.name
print(new_path)  # /data/2024/report.pdf

# 替换路径中的某个部分
def replace_part(path, old_part, new_part):
    """替换路径中的某个组成部分"""
    parts = list(Path(path).parts)
    if old_part in parts:
        idx = parts.index(old_part)
        parts[idx] = new_part
        return Path(*parts)
    return Path(path)

path = Path("/home/user/projects/old_project/src/main.py")
new_path = replace_part(path, "old_project", "new_project")
print(new_path)  # /home/user/projects/new_project/src/main.py
```

---

## 小结

本节介绍了：
- ✅ 路径判断方法（exists, is_file, is_dir 等）
- ✅ 文件属性获取（stat, 大小，时间等）
- ✅ 目录和文件的创建（mkdir, touch）
- ✅ 文件和目录的删除（unlink, rmdir, rmtree）
- ✅ 文件读写操作（read_text, write_text, open）
- ✅ 路径修改方法（rename, with_suffix, with_name）

**下一节预告**：目录遍历、文件查找、glob 模式匹配。
