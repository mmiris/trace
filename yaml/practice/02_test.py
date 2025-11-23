from yaml import Dumper
import yaml
import os


class LiteralStr(str): 
    pass


class LiteralStrDumper(Dumper):
    def increase_indent(self, flow=False, indentless=False):
        return super(LiteralStrDumper, self).increase_indent(flow, False)
    
    @staticmethod
    def representer_literal_str(dumper:Dumper, data:LiteralStr):
        if not data.endswith('\n'):
            data += "\n"
        return dumper.represent_scalar("tag:yaml.org,2002:str", data, style="|")

LiteralStrDumper.add_representer(LiteralStr, LiteralStrDumper.representer_literal_str)


class CodeCheckConf:
    def __init__(self):
        self.template = dict(
            pre = ["pip install pyyaml"],
            codecheck = dict(),
            post = dict()
        )
    
    def init_template(self, compile_command, path):
        self.template["codecheck"] = self._init_code_check(compile_command, path)
        self.template["post"] = self._init_post(path)

    def _init_code_check(self, compile_command, path):
        return dict(
            secsolar = True,
            run = LiteralStr("sh {}\ncd {}\n".format(compile_command, path))
        )

    def _init_post(self, path):
        return [
                dict(archive = path, notify = True),
                dict(rm = True, path = path)
            ]


base_dir = os.path.join(os.path.dirname(__file__), "conf")
filename = os.path.join(base_dir, "02_test.yaml")

compile_command = "build.sh"
path = "/target/artifacts"

code_check_conf = CodeCheckConf()
code_check_conf.init_template(compile_command, path)

with open(filename, "w", encoding="utf-8") as f:
    yaml.dump(code_check_conf.template, f, Dumper=LiteralStrDumper,  default_flow_style=False, sort_keys=False)


print("generate {}".format(filename))
