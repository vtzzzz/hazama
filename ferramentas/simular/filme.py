"""Filme com as habilidades em movimento. Uso: python3 filme.py saida.mp4 Nome=Título ..."""
import sys,os,subprocess
from multiprocessing import Pool
AQ=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,AQ)
from simular import *;from cenas import CENAS
FPS,W,H=20,768,432;FT=ImageFont=None
from PIL import ImageFont
FT=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',20)
def cena(a):
    n,titulo,pasta=a;c=CENAS[n];fim=min(max(c['t'])+.25,c.get('fim',4));ts=[round((i+1)/FPS,3) for i in range(int(fim*FPS))]
    for k,f in enumerate(rodar(c['lua'],ts,c.get('m',('Leao',)))):
        cam=c.get('cam',((9,8,15),(0,3,-12)));im=Image.fromarray(quadro(f,*cam,W=W,H=H,fov=c.get('fov',62)));d=ImageDraw.Draw(im);d.text((18,H-40),titulo,font=FT,fill=(255,255,255),stroke_width=2,stroke_fill=(0,0,0));im.save(f'{pasta}/{n}_{k:04d}.jpg',quality=93)
    return n,len(ts)
if __name__=='__main__':
    import tempfile;p=tempfile.mkdtemp();it=[x.split('=') for x in sys.argv[2:]]
    with Pool(2) as q: r=q.map(cena,[(n,t,p) for n,t in it],chunksize=1)
    with open(p+'/l.txt','w') as f:
        for n,k in r:
            for i in range(k): f.write(f"file '{p}/{n}_{i:04d}.jpg'\nduration {1/FPS}\n")
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','concat','-safe','0','-i',p+'/l.txt','-vf',f'fps={FPS},format=yuv420p','-c:v','libx264','-crf','21','-movflags','+faststart',sys.argv[1]],check=True);print(sum(k for _,k in r)/FPS,'s')
