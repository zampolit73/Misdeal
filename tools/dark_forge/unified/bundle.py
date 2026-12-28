"""Create a private desktop marketplace with absolute local stdio paths."""
import json, shutil, sys
from pathlib import Path

def build(dest):
    here=Path(__file__).resolve().parent
    dest.mkdir(parents=True,exist_ok=False)
    plugin=dest/'plugins/dark-forge-studio'
    shutil.copytree(here/'plugin',plugin)
    spec={'$schema':'https://agent-plugins.org/schemas/1.0.0/mcp.schema.json',
          'mcpServers':{'darkforge':{'type':'stdio','command':sys.executable,
                     'args':[str(here/'run.py'),'mcp']}}}
    market={'name':'dark-forge-local','interface':{'displayName':'DARK FORGE'},
            'plugins':[{'name':'dark-forge-studio','source':{'source':'local','path':'./plugins/dark-forge-studio'},
                        'policy':{'installation':'AVAILABLE','authentication':'ON_INSTALL'},'category':'Developer Tools'}]}
    entry=dest/'.agents/plugins/marketplace.json'
    entry.parent.mkdir(parents=True)
    for file,data in ((plugin/'mcp.json',spec),(entry,market)):
        file.write_text(json.dumps(data,indent=2),encoding='utf-8')
    print(entry)

if __name__=='__main__':
    build(Path(sys.argv[1]).resolve())
