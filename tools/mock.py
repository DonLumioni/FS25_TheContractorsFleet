"""Draws the menu from its XML, beside a grey stand-in for the game view. Font: Nunito Sans, close to the game's."""
import re, xml.etree.ElementTree as E
from PIL import Image, ImageDraw, ImageFont
D="source/"; t=E.parse(D+"gui/FleetPaintDialog.xml").getroot(); P={}
for p in t.iter("Profile"): P[p.get("name")]={c.tag:c.get("value") for c in p}
pal=re.findall(r'\{ "(#\w+)", "([^"]+)" \}',open(D+"scripts/FleetScheme.lua").read())
def F(s,b=False):
    f=ImageFont.truetype("Nunito.ttf",s)
    try: f.set_variation_by_axes([700 if a["name"] in (b"Weight","Weight") and b else 400 if a["name"] in (b"Weight","Weight") else a["default"] for a in f.get_variation_axes()])
    except Exception as e: print(e)
    return f
S=2; W,H=960,856; im=Image.new("RGB",(W*S,(H+80)*S),(70,84,62)); d=ImageDraw.Draw(im); OY=80; TOP=OY+H-66
T={"vehicleText":"Krampe Bandit 750","paletteText":"Palette: bodywork","partText1":"Dark green","partText2":"Cream","partText3":"Cream","partCode1":"#1F4D2B","partCode2":"#EFE6CF","partCode3":"#EFE6CF","paintBadgeText":"Its own colours","infoText1":"Krampe","infoText2":"bodywork, second colour, wheels","infoText3":"Livery 1","noticeText":"It can't be moved or used, and the booth is busy. Ready at 14:30.","partButton1Text":"Choosing"}
C={"partSwatch1":"#1F4D2B","partSwatch2":"#EFE6CF","partSwatch3":"#EFE6CF","partButton1Surface":"0.20 0.36 0.03","paintBadge":"0.09 0.18 0.36"}
for i,(c,_) in enumerate(pal,1): C["tileSwatch%d"%i]=c
px=lambda v:[float(a.replace("px","")) for a in v.split()]
col=lambda v:v if v.startswith("#") else "#8fc31f" if "Highlight" in v else "#eeeeee" if "$" in v else "#%02x%02x%02x"%tuple(int(255*min(1,float(a))**.4545) for a in v.split()[:3])
def draw(e,ox,oy):
    p=P.get(e.get("profile"),{})
    if not e.get("position"): return
    x,y=px(e.get("position")); w,h=px(e.get("size")); x+=ox; y+=oy; b=[v*S for v in (x,TOP-y-h,x+w,TOP-y)]; i=e.get("id") or ""
    if e.tag=="RoundCorner": d.rounded_rectangle(b,float(p["cornerSize"])*18*S if h>60 else float(p["cornerSize"])*h*S*.5+S,fill=col(C.get(i) or p["color"]))
    if e.tag=="Bitmap":
        if i.endswith("Icon"): q=Image.open("ic_%s.png"%i[:-4]).resize((56,56)); im.paste(q,(int(b[0]),int(b[1])),q)
        elif i=="machineImage": d.text(((b[0]+b[2])/2,(b[1]+b[3])/2),"shop picture",fill="#777",font=F(12*S),anchor="mm")
        else: d.rectangle(b,fill=col(p["imageColor"]))
    if e.tag=="MultiTextOption": d.rounded_rectangle(b,8,fill="#2a2d2b"); d.text(((b[0]+b[2])/2,(b[1]+b[3])/2),"Livery 1",fill="white",font=F(16*S,True),anchor="mm"); [d.text((X,(b[1]+b[3])/2),c,fill="#8fc31f",font=F(20*S,True),anchor="mm") for X,c in ((b[0]+30,"<"),(b[2]-30,">"))]
    if e.tag=="Text":
        s=T.get(i) or e.get("text") or ""; s=s.upper() if "textUpperCase" in p else s; f=F(int(px(p["textSize"])[0])*S,"textBold" in p); al=p["textAlignment"]
        if f.getlength(s)>w*S: print("too wide:",s,f.getlength(s)/S,w)
        X={"left":b[0],"center":(b[0]+b[2])/2,"right":b[2]}[al]; d.text((X,(b[1]+b[3])/2),s,fill=col(p["textColor"]),font=f,anchor={"left":"lm","center":"mm","right":"rm"}[al])
    for c in e: draw(c,x,y)
d.rounded_rectangle((0,OY*S,W*S-1,(OY+H-46)*S),16,fill="#1c1d1b"); d.rectangle((0,(OY+H-46)*S,W*S,(OY+H)*S),fill="#060606")
d.rounded_rectangle((20*S,10*S,80*S,70*S),24,fill="#8fae1f"); d.text((100*S,40*S),"SPRAY BOOTH",fill="white",font=F(32*S),anchor="lm")
for g in t.iter("GuiElement"):
    if g.get("profile")=="fs25_dialogContentContainer":
        for c in g: draw(c,0,0)
x=W*S-20*S
for k,s in reversed((("ENTER","SPRAY IT (4 HOURS)"),("X","RENAME LIVERY"),("SPACE","ITS OWN COLOURS"),("ESC","CLOSE"))):
    f=F(14*S,True); x-=f.getlength(s); y=(OY+H-23)*S; d.text((x,y),s,fill="white",font=f,anchor="lm"); w=f.getlength(k)+20*S; x-=w+10*S; d.rounded_rectangle((x,y-13*S,x+w,y+13*S),8,fill="#1a2110"); d.text((x+w/2,y),k,fill="#8fc31f",font=f,anchor="mm"); x-=24*S
im.resize((W*3//2,(H+80)*3//2),Image.LANCZOS).save("menu.png")
