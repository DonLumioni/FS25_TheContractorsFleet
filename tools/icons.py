"""The three green panel icons, drawn here: livery, colours, palette."""
import sys
from PIL import Image, ImageDraw
S=512
def base():
    im=Image.new("RGBA",(S,S),(0,0,0,0)); g=Image.new("RGBA",(S,S)); d=ImageDraw.Draw(g)
    for y in range(S): t=y/S; d.line((0,y,S,y),fill=(int(150-70*t),int(196-72*t),int(40-22*t),255))
    m=Image.new("L",(S,S),0); ImageDraw.Draw(m).rounded_rectangle((8,8,S-8,S-8),96,fill=255); im.paste(g,(0,0),m); return im,ImageDraw.Draw(im)
W=(255,255,255,255); G=(92,136,26,255)
def livery():
    im,d=base(); d.rounded_rectangle((90,150,360,320),20,fill=W); d.polygon([(375,200),(430,200),(462,262),(462,320),(375,320)],fill=W)
    d.line((90,250,360,205),fill=G,width=30)
    for x in (170,390): d.ellipse((x-44,290,x+44,378),fill=G); d.ellipse((x-32,302,x+32,366),fill=W)
    return im
def colours():
    im,d=base(); d.rounded_rectangle((90,110,370,210),22,fill=W); d.line((370,160,424,160,424,262,256,262,256,310),fill=W,width=24,joint="curve"); d.rounded_rectangle((226,300,286,420),14,fill=W); return im
def palette():
    im,d=base(); d.ellipse((84,106,428,406),fill=W); d.ellipse((290,290,380,372),fill=G)
    for x,y in ((160,230),(220,168),(304,168),(362,226)): d.ellipse((x-26,y-26,x+26,y+26),fill=G)
    return im
for n,f in (("livery",livery),("colours",colours),("palette",palette)):
    im=f().resize((64,64),Image.LANCZOS); im.save(sys.argv[1]+"/"+n+".dds",pixel_format="DXT5"); im.save("ic_"+n+".png")
