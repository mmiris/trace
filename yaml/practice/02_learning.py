import yaml
import os
from dataclasses import dataclass, field
from typing import List, Dict, Any, Optional
from pprint import pprint

class LiteralStr(str):
    """表示 YAML 字面量块标量的字符串类"""
    pass

def literal_str_representer(dumper, data):
    """YAML representer for literal strings"""
    # 确保使用 | 而不是 |- 格式
    # 在字符串末尾添加换行符，这样YAML会使用 | 而不是 |-
    if not data.endswith('\n'):
        data = data + '\n'
    return dumper.represent_scalar('tag:yaml.org,2002:str', data, style='|')

# 注册自定义representer
yaml.add_representer(LiteralStr, literal_str_representer)

class MyDumper(yaml.SafeDumper):
    def increase_indent(self, flow=False, indentless=False):
        return super(MyDumper, self).increase_indent(flow, False)

# 注册LiteralStr的representer到自定义Dumper
MyDumper.add_representer(LiteralStr, literal_str_representer)



@dataclass
class EnvConfig:
    """环境变量配置"""
    node_version: str = "18"
    python_version: str = "3.10"
    
    def to_dict(self) -> Dict[str, str]:
        return {
            "NODE_VERSION": self.node_version,
            "PYTHON_VERSION": self.python_version
        }



@dataclass 
class TriggerConfig:
    """触发条件配置"""
    push_branches: List[str] = field(default_factory=lambda: ["main", "develop"])
    pr_branches: List[str] = field(default_factory=lambda: ["main"])
    
    def to_dict(self) -> Dict[str, Dict[str, List[str]]]:
        return {
            "push": {"branches": self.push_branches},
            "pull_request": {"branches": self.pr_branches}
        }



@dataclass
class StepConfig:
    """步骤配置"""
    name: str
    uses: Optional[str] = None
    run: Optional[str] = None
    with_params: Optional[Dict[str, Any]] = None
    if_condition: Optional[str] = None
    
    def to_dict(self) -> Dict[str, Any]:
        step = {"name": self.name}
        if self.uses:
            step["uses"] = self.uses
        if self.run:
            step["run"] = LiteralStr(self.run) if '\n' in self.run else self.run
        if self.with_params:
            step["with"] = self.with_params
        if self.if_condition:
            step["if"] = self.if_condition
        return step



@dataclass
class JobConfig:
    """作业配置"""
    name: str
    runs_on: str = "ubuntu-latest"
    needs: Optional[str] = None
    strategy: Optional[Dict[str, Any]] = None
    steps: List[StepConfig] = field(default_factory=list)
    
    def to_dict(self) -> Dict[str, Any]:
        job = {
            "name": self.name,
            "runs-on": self.runs_on
        }
        if self.needs:
            job["needs"] = self.needs
        if self.strategy:
            job["strategy"] = self.strategy
        if self.steps:
            job["steps"] = [step.to_dict() for step in self.steps]
        return job
    


@dataclass
class CodeCheckConf:
    """CI配置生成器"""
    name: str = "code_check_conf"
    env: EnvConfig = field(default_factory=EnvConfig)
    trigger: TriggerConfig = field(default_factory=TriggerConfig)
    
    def __post_init__(self):
        # 创建作业对象
        self.test_job = self._create_test_job()
        self.build_job = self._create_build_job()
    
    def _get_install_commands(self, language: str = "both") -> str:
        """根据语言获取安装命令"""
        commands = []
        if language in ["node", "both"]:
            commands.append("npm ci")
        if language in ["python", "both"]:
            commands.append("pip install -r requirements.txt")
        return "\n".join(commands)
    
    def _get_build_commands(self, project_type: str = "fullstack") -> str:
        """根据项目类型获取构建命令"""
        commands = []
        if project_type in ["frontend", "fullstack"]:
            commands.append("npm run build")
        if project_type in ["backend", "fullstack"]:
            commands.append("docker build -t myapp:${{ github.sha }} .")
        return "\n".join(commands)
    
    def _create_test_job(self) -> JobConfig:
        """创建测试作业"""
        steps = [
            StepConfig(name="Checkout code", uses="actions/checkout@v4"),
            StepConfig(
                name="Setup Python", 
                uses="actions/setup-python@v4",
                with_params={"python-version": f"${{{{ env.PYTHON_VERSION }}}}"}
            ),
            StepConfig(
                name="Install dependencies",
                run=self._get_install_commands("both")
            ),
            StepConfig(
                name="Upload test results",
                uses="actions/upload-artifact@v4", 
                with_params={"name": "test-results", "path": "junit.xml"},
                if_condition="always()"
            )
        ]
        
        return JobConfig(
            name="Run Tests",
            strategy={"matrix": {"os": ["ubuntu-latest", "windows-latest"]}},
            steps=steps
        )
    
    def _create_build_job(self) -> JobConfig:
        """创建构建作业"""
        steps = [
            StepConfig(name="Checkout code", uses="actions/checkout@v4"),
            StepConfig(
                name="Build application",
                run=self._get_build_commands("fullstack")
            ),
            StepConfig(
                name="Upload build artifacts",
                uses="actions/upload-artifact@v4",
                with_params={"name": "dist", "path": "dist/"}
            )
        ]
        
        return JobConfig(
            name="Build Artifacts",
            needs="test",
            steps=steps
        )
    
    def to_dict(self) -> Dict[str, Any]:
        """转换为普通字典格式"""
        return {
            "name": self.name,
            "on": self.trigger.to_dict(),
            "env": self.env.to_dict(),
            "jobs": {
                "test": self.test_job.to_dict(),
                "build": self.build_job.to_dict()
            }
        }
    
    def save_to_yaml(self, filepath: str):
        """保存为YAML文件"""
        os.makedirs(os.path.dirname(filepath), exist_ok=True)
        with open(filepath, "w") as f:
            # 生成YAML内容
            yaml_content = yaml.dump(
                self.to_dict(), 
                Dumper=MyDumper,
                default_flow_style=False, 
                allow_unicode=True,
                indent=2,
                width=1000,
                sort_keys=False
            )
            # 只做最小必要的修正：移除 'on' 的引号
            yaml_content = yaml_content.replace("'on':", "on:")
            f.write(yaml_content)
    

# 使用示例
base_dir = os.path.join(os.path.dirname(__file__), "conf")
filename = os.path.join(base_dir, "02_yaml.yaml")

# 创建配置实例
config = CodeCheckConf()

# 可以通过点号访问和修改配置
print("当前Python版本:", config.env.python_version)
print("测试作业名称:", config.test_job.name)

# 修改配置
config.env.node_version = "20"
config.name = "Advanced CI Pipeline"

# 保存到文件
config.save_to_yaml(filename)

print(f"配置已保存到: {filename}")

# 展示点号访问的便利性
print("\n=== 通过点号访问配置 ===")
print(f"Pipeline名称: {config.name}")
print(f"Node版本: {config.env.node_version}")
print(f"Python版本: {config.env.python_version}")
print(f"Push分支: {config.trigger.push_branches}")
print(f"构建作业需要: {config.build_job.needs}")

print("\n=== 不同语言项目的示例 ===")

# 只有Python的项目
print("1. Python项目 (无Node.js):")
python_config = CodeCheckConf("Python-Only Project")
python_config.env.node_version = "0"  # 表示不使用
python_steps = python_config.test_job.steps
# 修改安装步骤，只安装Python依赖
for step in python_steps:
    if step.name == "Install dependencies":
        step.run = python_config._get_install_commands("python")
print(f"   安装命令: {python_steps[2].run}")

# 只有Node.js的项目  
print("\n2. Node.js项目 (无Python):")
node_config = CodeCheckConf("Node-Only Project")
node_config.env.python_version = "0"  # 表示不使用
node_steps = node_config.test_job.steps
# 移除Python设置步骤
node_steps = [step for step in node_steps if "Python" not in step.name]
node_config.test_job.steps = node_steps
for step in node_config.test_job.steps:
    if step.name == "Install dependencies":
        step.run = node_config._get_install_commands("node")
print(f"   安装命令: {node_config.test_job.steps[1].run}")

# 展示构建命令的灵活性
print("\n3. 不同项目类型的构建命令:")
print(f"   前端项目: {config._get_build_commands('frontend')}")
print(f"   后端项目: {config._get_build_commands('backend')}")  
print(f"   全栈项目: {config._get_build_commands('fullstack')}")

# 展示生成的字典结构
print("\n=== 生成的配置字典 ===")
pprint(config.to_dict())