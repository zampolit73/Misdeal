"""Review signals, never acceptance. No uploads, OCR text or source paths returned."""
import base64, csv, io, os, re, shutil, subprocess, statistics
from pathlib import Path

def compare(studio,q):
    from PIL import Image, ImageFilter, ImageStat, ImageChops
    import visual
    args=q.split()
    if len(args) not in (2,4):
        raise ValueError('before.png after.png [actions_before actions_after]')
    folder=Path(os.getenv('DF_CAPTURES',Path.home()/'.dark-forge'/studio.p['id']/'captures')).resolve()
    pictures=[]
    def analyze(name):
        if not re.fullmatch('[A-Za-z0-9_-]{1,90}\\.png',name):
            raise ValueError('Use a local PNG basename')
        path=(folder/name).resolve()
        if path.parent!=folder or not path.is_file() or path.stat().st_size>16000000:
            raise ValueError('Invalid capture')
        with Image.open(path,formats=['PNG']) as src:
            if src.width*src.height>9000000 or min(src.size)<90 or src.convert('RGBA').getchannel('A').getextrema()[1]==0:
                raise ValueError('Invalid size or transparent frame')
            rgb=src.convert('RGB')
        pictures.append(rgb)
        gray=rgb.convert('L')
        contrast=ImageStat.Stat(gray).stddev[0]
        if contrast<1: raise ValueError('Blank capture')
        edges=gray.filter(ImageFilter.FIND_EDGES)
        grid=edges.resize((3,3),Image.Resampling.BOX)
        tiles=list(grid.getdata())
        text={}
        if shutil.which('tesseract'):
            try:
                result=subprocess.run(['tesseract',str(path),'stdout','--psm','11','tsv'],
                    capture_output=True,timeout=6,check=True)
                heights=[int(r['height']) for r in csv.DictReader(io.StringIO(result.stdout.decode()),delimiter='\t',quoting=csv.QUOTE_NONE)
                         if float(r['conf'])>=65 and len(r['text'].strip())>2]
                if heights: text=dict(words=len(heights),median_px=statistics.median(heights),smallest_px=min(heights))
            except (subprocess.SubprocessError,ValueError,KeyError): pass
        m=dict(grid=rgb.resize((16,9),Image.Resampling.BOX).tobytes().hex(),
               mean=ImageStat.Stat(rgb).mean,edges=ImageStat.Stat(edges).mean[0],contrast=round(contrast,2))
        if rgb.size==(1280,720):
            m=visual.measure(path)
        return m,dict(size=rgb.size,contrast=m['contrast'],edge_density=round(m['edges'],2),
                      strongest_detail_cell_1_to_9=tiles.index(max(tiles))+1,detail_grid=tiles,ocr=text or 'unknown')
    a,before=analyze(args[0])
    b,after=analyze(args[1])
    left,right=pictures
    if left.size!=right.size: raise ValueError('Match native dimensions')
    changes=visual.compare(b,a)
    actions=None
    if len(args)==4:
        counts=list(map(int,args[2:]))
        if not all(0<=n<=1000 for n in counts):raise ValueError('Invalid counts')
        actions=dict(observed_by_user=counts,delta=counts[1]-counts[0])
    preview=Image.new('RGB',(left.width*2,left.height))
    preview.paste(left)
    preview.paste(right,(left.width,0))
    preview.thumbnail((1440,810))
    buf=io.BytesIO()
    preview.save(buf,'JPEG',quality=84)
    hints=[]
    if after['edge_density']>before['edge_density']*1.1: hints.append('Check competing detail near primary choice')
    if after['contrast']<before['contrast']: hints.append('Compare label contrast at native scale')
    if actions and actions['delta']>0: hints.append('Check added clicks against actual decisions')
    return dict(preview='data:image/jpeg;base64,'+base64.b64encode(buf.getvalue()).decode(),
        before=before,after=after,delta=changes,changed_region=ImageChops.difference(left,right).getbbox(),
        actions=actions,review=hints+['Check small type, focal order and input in engine. No visual approval.'])
