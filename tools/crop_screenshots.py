
from PIL import Image
import glob, numpy as np
for f in sorted(glob.glob('/workspace/site-lumina-shots/*.png')):
    im=Image.open(f).convert('RGB'); a=np.array(im)
    bg=a[5,2]
    blank=(np.abs(a.astype(int)-bg.astype(int)).sum(axis=2)<12).all(axis=1)
    # longest blank run
    best=(0,0);s=None
    for i,b in enumerate(list(blank)+[False]):
        if b and s is None: s=i
        if not b and s is not None:
            if i-s>best[1]-best[0]: best=(s,i)
            s=None
    if best[1]-best[0]>200:
        top=im.crop((0,0,im.size[0],best[0]+60)); bot=im.crop((0,best[1]-20,im.size[0],im.size[1]))
        out=Image.new('RGB',(im.size[0],top.size[1]+bot.size[1]),tuple(int(x) for x in bg)); out.paste(top,(0,0)); out.paste(bot,(0,top.size[1])); out.save(f); print(f,out.size)
    else: print(f,'nocrop',im.size)
