"""yaml_type_inspector.py
演示 PyYAML (yaml.safe_load) 将 YAML 各部分转换为哪些 Python 类型。
运行此脚本会解析内嵌的示例 YAML，并以路径: type -> value 的形式打印出来，方便记忆与对照。

用法:
    /path/to/python yaml_type_inspector.py

"""
import yaml
from pprint import pprint
from typing import Any

SAMPLE_YAML = """
# Scalars
string: hello
int: 42
float: 3.14
booleans:
  yes_val: yes
  no_val: no
  true_val: true
  false_val: false
null_val: null

# Block scalars
literal: |
  line1
  line2
folded: >
  line1
  line2

# Sequence and mapping
list_example:
  - a
  - 1
  - true
map_example:
  nested_key: nested_value
  10: int_key_unquoted

# Anchors and aliases
anchors:
  - &base
    name: base
    value: 1
  - <<: *base

# Merge key example
defaults: &defaults
  timeout: 30
  retries: 2
service:
  <<: *defaults
  timeout: 10

# Explicit tags
binary_example: !!binary |
  R0lGODdh
timestamp: 2021-09-15T15:53:00Z
nan_val: .nan
inf_val: .inf
neg_inf: -.inf

# Set (YAML set tag)
myset: !!set
  ? a
  ? b
"""


def walk(obj: Any, path: str = ''):
    """递归打印对象的路径、类型和简短的值表示"""
    tname = type(obj).__name__
    short = repr(obj)
    if isinstance(obj, str) and len(obj) > 80:
        short = repr(obj[:77] + '...')
    print(f"{path or '/'}: {tname} -> {short}")

    if isinstance(obj, dict):
        for k, v in obj.items():
            walk(v, f"{path}/{repr(k)}")
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            walk(v, f"{path}[{i}]")
    elif isinstance(obj, set):
        for v in obj:
            walk(v, f"{path}/set_item")


if __name__ == '__main__':
    data = yaml.safe_load(SAMPLE_YAML)
    print("Parsed YAML (top-level types):")
    pprint({k: type(v).__name__ for k, v in data.items()}, width=120)
    print("\nDetailed tree (path: type -> value):")
    walk(data)

    print("\nCheatsheet: common YAML -> Python mappings")
    cheats = {
        'mapping': 'dict',
        'sequence': 'list',
        'string': 'str',
        'integer': 'int',
        'float': 'float',
        'null': 'None',
        'boolean': 'bool',
        'literal block (|)': 'str (preserves newlines)',
        'folded block (>)': 'str (newlines folded to spaces)',
        'timestamp': 'datetime.datetime',
        'binary (!!binary)': 'bytes',
        'set (!!set)': 'set',
        'anchors/aliases': 'references to same Python object (same id)'
    }
    pprint(cheats, width=120)
    print('\nNotes:\n- unquoted keys/values may be interpreted as non-str types (e.g. 10 -> int).\n- YAML booleans accept many forms: yes/no, true/false, on/off.\n- safe_load uses SafeLoader which constructs timestamps as datetime objects and binary as bytes.')
