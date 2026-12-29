import sys, numpy as np
from PIL import Image, ImageDraw
W=1024; im=Image.new("RGB",(W,W),(24,30,36)); d=ImageDraw.Draw(im)
d.rectangle((0,800,W,W),fill=(17,21,25))
def trailer(im,body,ch,rim):
    d=ImageDraw.Draw(im); d.polygon([(110,330),(900,330),(860,640),(170,640)],fill=body)
    for x in range(200,850,95): d.line((x,345,x+(500-x)*.05,628),fill=tuple(int(c*.8) for c in body),width=10)
    d.rectangle((90,312,918,346),fill=tuple(min(255,int(c*1.15)) for c in body)); d.rectangle((60,640,870,676),fill=ch); d.rectangle((20,650,80,670),fill=ch)
    for x in (520,720):
        d.ellipse((x-92,640,x+92,824),fill=(16,16,17)); d.ellipse((x-54,678,x+54,786),fill=rim); d.ellipse((x-16,716,x+16,748),fill=(60,60,60))
a=im.copy(); trailer(a,(150,154,158),(95,98,101),(150,154,158)); b=im.copy(); trailer(b,(31,77,43),(239,230,207),(239,230,207))
x=np.arange(W)[None,:]; y=np.arange(W)[:,None]; n=np.random.default_rng(3).normal(0,1,(W,W)); m=np.clip((560+np.sin(y/60)*18-x)/90+.5+n*.16,0,1)[...,None]
im=Image.fromarray((np.array(a)*(1-m)+np.array(b)*m).astype("uint8")).convert("RGBA")
mist=np.zeros((W,W,4),"uint8"); mist[...,:3]=(239,230,207); dx=(x-560)/230.; dy=(y-420)/170.; mist[...,3]=(np.clip(1-dx**2-dy**2,0,1)*70).astype("uint8"); im.alpha_composite(Image.fromarray(mist))
im=im.convert("RGB").resize((512,512),Image.LANCZOS); im.save(sys.argv[1],pixel_format="DXT1"); im.save("icon.png")
