#!/bin/bash
# Screenshots helper: full-page shots cropped to content height.
cd /workspace/site-lumina && npm run build >/tmp/lumina-build.log 2>&1 || { tail -20 /tmp/lumina-build.log; exit 1; }
pkill -f 'astro preview' ; sleep 1
(nohup npm run preview -- --port 4399 --host 127.0.0.1 >/tmp/lumina-preview.log 2>&1 &)
rm -rf /tmp/lumina-dark && cp -r dist /tmp/lumina-dark && for f in $(find /tmp/lumina-dark -name '*.html'); do sed -i "s/localStorage.getItem('theme')/'dark'/g" $f; done
(cd /tmp/lumina-dark && nohup python3 -m http.server 4398 --bind 127.0.0.1 >/dev/null 2>&1 &)
sleep 3
S=/workspace/site-lumina-shots
shot(){ google-chrome --headless=new --no-sandbox --disable-gpu --hide-scrollbars --virtual-time-budget=8000 --window-size=$4 --screenshot=$S/$1.png http://127.0.0.1:$3$2 >/dev/null 2>&1; }
shot home-desktop / 4399 1280,3000
shot publications-desktop /publications/ 4399 1280,5000
shot teaching-desktop /teaching/ 4399 1280,3000
shot projects-desktop /projects/ 4399 1280,3000
shot news-desktop /news/ 4399 1280,2000
shot cv-desktop /cv/ 4399 1280,4000
shot home-mobile / 4399 390,4500
shot home-dark / 4398 1280,3000
python3 - <<'E'
from PIL import Image, ImageChops
import glob
for f in glob.glob('/workspace/site-lumina-shots/*.png'):
    im=Image.open(f).convert('RGB')
    # body bg = pixel at far bottom; crop below last row differing from it, then pad
    bg=Image.new('RGB',im.size,im.getpixel((2,im.size[1]-2)))
    bb=ImageChops.difference(im,bg).getbbox()
    h=min(im.size[1],(bb[3]+40) if bb else im.size[1])
    im.crop((0,0,im.size[0],h)).save(f); print(f,im.size,h)
E
python3 /workspace/site-lumina/tools/crop_screenshots.py
