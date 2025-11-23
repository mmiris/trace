import yaml
from pprint import pprint
import os

base_dir = os.path.join(os.path.dirname(__file__), "conf")
filename = os.path.join(base_dir, "01_yaml.yaml")

class CIPipelineConfig:
    """CI Pipeline 配置类，用于管理 GitHub Actions 配置"""
    
    def __init__(self):
        self.config = {
            'name': 'CI Build Pipeline',
            'on': {
                'push': {
                    'branches': ['main', 'develop']
                },
                'pull_request': {
                    'branches': ['main']
                }
            },
            'env': {
                'NODE_VERSION': '18',
                'PYTHON_VERSION': '3.10'
            },
            'jobs': {}
        }
        self._init_jobs()
    
    def _init_jobs(self):
        """初始化作业配置"""
        self.config['jobs'] = {
            'test': self._create_test_job(),
            'build': self._create_build_job(),
            'deploy': self._create_deploy_job()
        }
    
    def _create_test_job(self):
        """创建测试作业"""
        return {
            'name': 'Run Tests',
            'runs-on': 'ubuntu-latest',
            'strategy': {
                'matrix': {
                    'os': ['ubuntu-latest', 'windows-latest']
                }
            },
            'steps': [
                {
                    'name': 'Checkout code',
                    'uses': 'actions/checkout@v4'
                },
                {
                    'name': 'Setup Node.js',
                    'uses': 'actions/setup-node@v4',
                    'with': {
                        'node-version': '${{ env.NODE_VERSION }}',
                        'cache': 'npm'
                    }
                },
                {
                    'name': 'Setup Python',
                    'uses': 'actions/setup-python@v4',
                    'with': {
                        'python-version': '${{ env.PYTHON_VERSION }}'
                    }
                },
                {
                    'name': 'Install dependencies',
                    'run': 'npm ci\npip install -r requirements.txt'
                },
                {
                    'name': 'Run unit tests',
                    'run': 'npm test\npython -m pytest tests/ --junitxml=junit.xml'
                },
                {
                    'name': 'Upload test results',
                    'uses': 'actions/upload-artifact@v4',
                    'with': {
                        'name': 'test-results',
                        'path': 'junit.xml'
                    },
                    'if': 'always()'
                }
            ]
        }
    
    def _create_build_job(self):
        """创建构建作业"""
        return {
            'name': 'Build Artifacts',
            'runs-on': 'ubuntu-latest',
            'needs': 'test',
            'steps': [
                {
                    'name': 'Checkout code',
                    'uses': 'actions/checkout@v4'
                },
                {
                    'name': 'Build application',
                    'run': 'npm run build\ndocker build -t myapp:${{ github.sha }} .'
                },
                {
                    'name': 'Upload build artifacts',
                    'uses': 'actions/upload-artifact@v4',
                    'with': {
                        'name': 'dist',
                        'path': 'dist/'
                    }
                }
            ]
        }
    
    def _create_deploy_job(self):
        """创建部署作业"""
        return {
            'name': 'Deploy to Staging',
            'runs-on': 'ubuntu-latest',
            'needs': 'build',
            'if': "github.ref == 'refs/heads/main'",
            'environment': 'staging',
            'steps': [
                {
                    'name': 'Deploy to staging',
                    'run': 'echo "Deploying to staging environment..."\n# 这里添加实际的部署命令'
                }
            ]
        }
    
    def add_language_support(self, language, version=None, package_manager=None):
        """添加语言支持"""
        if language.lower() == 'java':
            # 添加 Java 支持
            java_step = {
                'name': 'Setup Java',
                'uses': 'actions/setup-java@v4',
                'with': {
                    'distribution': 'adopt',
                    'java-version': version or '11'
                }
            }
            # 在 Python 步骤后添加
            test_steps = self.config['jobs']['test']['steps']
            python_index = next(i for i, step in enumerate(test_steps) if 'Setup Python' in step.get('name', ''))
            test_steps.insert(python_index + 1, java_step)
            
            # 更新依赖安装命令
            for step in test_steps:
                if step.get('name') == 'Install dependencies':
                    current_run = step['run']
                    step['run'] = current_run + '\n./gradlew build --no-daemon' if package_manager == 'gradle' else current_run + '\nmvn compile'
        
        elif language.lower() == 'go':
            # 添加 Go 支持
            go_step = {
                'name': 'Setup Go',
                'uses': 'actions/setup-go@v4',
                'with': {
                    'go-version': version or '1.21'
                }
            }
            test_steps = self.config['jobs']['test']['steps']
            python_index = next(i for i, step in enumerate(test_steps) if 'Setup Python' in step.get('name', ''))
            test_steps.insert(python_index + 1, go_step)
            
            # 更新依赖安装命令
            for step in test_steps:
                if step.get('name') == 'Install dependencies':
                    current_run = step['run']
                    step['run'] = current_run + '\ngo mod download'
    
    def update_environment_variable(self, key, value):
        """更新环境变量"""
        self.config['env'][key] = value
    
    def add_custom_step(self, job_name, step, position=-1):
        """向指定作业添加自定义步骤"""
        if job_name in self.config['jobs']:
            if position == -1:
                self.config['jobs'][job_name]['steps'].append(step)
            else:
                self.config['jobs'][job_name]['steps'].insert(position, step)
    
    def save_to_yaml(self, filepath):
        """保存配置到 YAML 文件，确保多行字符串使用正确的格式"""
        
        class CustomYamlDumper(yaml.SafeDumper):
            """自定义 YAML 转储器，用于处理多行字符串"""
            
            def represent_str(self, data):
                if '\n' in data:
                    # 对于包含换行符的字符串，使用 literal style (|)
                    return self.represent_scalar('tag:yaml.org,2002:str', data, style='|')
                return self.represent_scalar('tag:yaml.org,2002:str', data)
        
        # 注册自定义字符串表示器
        CustomYamlDumper.add_representer(str, CustomYamlDumper.represent_str)
        
        with open(filepath, 'w', encoding='utf-8') as f:
            yaml.dump(
                self.config, 
                f, 
                Dumper=CustomYamlDumper,
                default_flow_style=False, 
                allow_unicode=True, 
                sort_keys=False, 
                indent=2,
                width=1000  # 防止长行被折叠
            )
    
    def get_config(self):
        """获取当前配置"""
        return self.config


if not os.path.exists(base_dir):
    os.makedirs(base_dir, exist_ok=True)

# 创建 CI 配置实例
ci_config = CIPipelineConfig()

# 演示：添加 Java 支持
ci_config.add_language_support('java', '17', 'gradle')

# 演示：更新环境变量
ci_config.update_environment_variable('DOCKER_REGISTRY', 'ghcr.io')

# 演示：添加自定义步骤
security_scan_step = {
    'name': 'Security Scan',
    'run': 'npm audit\npip-audit'
}
ci_config.add_custom_step('test', security_scan_step, -2)  # 在最后一步之前添加

# 保存配置到 YAML 文件
ci_config.save_to_yaml(filename)

print("CI 配置已生成并保存到:", filename)
print("\n当前配置预览:")
pprint(ci_config.get_config(), width=120)