"""Only finite public filter values leave this process."""
import asyncio, json, os, re, time
from functools import lru_cache

URL = 'https://gui.opengame.io/mcp'
FILTERS = dict(type='hud inventory shop map results main-menu dialogue skills character-select gameplay settings progression loadout tutorial',
               genre='rpg strategy action-adventure puzzle-casual simulation-management platformer',
               style='fantasy pixel-art dark-and-gritty hand-drawn-2d stylized-3d realistic sci-fi')
def options(spec):
    kind, screen, genre, style = spec.split()
    if kind not in ('screens','sets','video'):
        raise ValueError('screens/sets/video type genre style')
    args = {'limit':5}
    for k,v in zip(FILTERS,(screen,genre,style)):
        if v != '*':
            if v not in FILTERS[k].split():
                raise ValueError(k+' = * or '+FILTERS[k])
            args[k]=[v]
    if kind=='video':
        args['has_video']=True
    return ('search_sets' if kind=='sets' else 'search_screens'), args

async def fetch(name, args):
    import httpx
    from mcp import ClientSession
    from mcp.client.streamable_http import streamable_http_client
    proxy = os.getenv('HTTPS_PROXY') or os.getenv('https_proxy')
    async with httpx.AsyncClient(proxy=proxy,timeout=9) as http:
        async with streamable_http_client(URL,http_client=http) as (r,w,_), ClientSession(r,w) as client:
            await client.initialize()
            response = await client.call_tool(name,args)
            if response.isError:
                raise ValueError('Provider error')
            return json.loads(response.content[0].text)['results']

def clean(row):
    def link(s):
        if isinstance(s,str) and re.fullmatch(r'https://(?:gui\.)?opengame\.io/[\w./?=&%-]{1,400}',s):
            return s
    video=row.get('video') or {}
    return dict(origin='AI concept. Not UX evidence', rights='unverified, review only',
        image=link(row.get('image_960')),page=link(row.get('page')),clip=link(video.get('mp4_720')),
        generator=str(row.get('generated_with') or row.get('screens_generated_with'))[:65],
        video_generator=str(video.get('generated_with'))[:65], style=row.get('style'),
        untrusted_title=str(row.get('title'))[:80])

@lru_cache(48)
def lookup(spec, period):
    try:
        return [clean(v) for v in asyncio.run(asyncio.wait_for(fetch(*options(spec)),15))[:5]]
    except Exception as exc:
        return {'offline':type(exc).__name__, 'fallback':'Use knowledge or local captures'}

def search(spec):
    options(spec)
    if os.getenv('DF_OPENGAME')!='1':
        return {'offline':'Set DF_OPENGAME=1 to enable public filters'}
    return lookup(spec,int(time.time()/600))
