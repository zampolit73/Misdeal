"""Offline integration check against this checkout. No cloud session."""
import asyncio, sys, os
from pathlib import Path
from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

async def test():
    server=StdioServerParameters(command=sys.executable,args=[str(Path(__file__).with_name('run.py')),'mcp'],
        env={k:os.environ[k] for k in ('DF_KNOWLEDGE_ROOT',) if k in os.environ})
    async with stdio_client(server) as (r,w), ClientSession(r,w) as c:
        await c.initialize()
        names={t.name for t in (await c.list_tools()).tools}
        assert names=={'forge_read','forge_references','forge_open','forge_ci'}
        for action,query in [('dashboard',''),('handoff','TYPO-FIT'),('ux','clarity'),('route','UX')]:
            result=await c.call_tool('forge_read',dict(action=action,query=query))
            assert not result.isError, result.content
            assert 'data' in (result.structuredContent or {})
            print(action,'PASS')
        assert (await c.call_tool('forge_read',dict(action='claim'))).isError
        assert not (await c.call_tool('forge_open',{})).isError
        assert not (await c.call_tool('forge_references',{'filters':'sets * strategy *'})).isError
        assert 'DARK FORGE' in (await c.read_resource('ui://dark-forge/dashboard.html')).contents[0].text

if __name__=='__main__':
    asyncio.run(test())
