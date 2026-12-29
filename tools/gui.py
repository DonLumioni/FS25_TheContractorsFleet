"""Writes gui/FleetPaintDialog.xml: a menu in the manner of the ADS inspection screen (own layout, own icons)."""
import sys
B = '<anchors value="0 0 0 0"/><pivot value="0 0"/>'
W, H = 960, 856                     # the frame; its inside is 66 lower because of the button bar
TEXT, MUTED, ACCENT = "0.8513 0.8513 0.8513 1", "0.40 0.40 0.40 1", "0.4878 0.7893 0.0564 1"
NONE = "".join('<image%sColor value="0 0 0 0"/>' % s for s in ("", "Focused", "Highlighted", "Pressed", "Selected", "Disabled"))
HOT = "".join('<color%s value="$preset_fs25_colorMainHighlight"/>' % s for s in ("Focused", "Highlighted", "Pressed", "Selected"))
P = []
def profile(name, inside, extends="baseReference"): P.append('<Profile name="%s" extends="%s">%s%s</Profile>' % (name, extends, B, inside))
def text(name, size, colour, align="left", bold=False, upper=False, more=""):
    states = "".join('<text%sColor value="%s"/>' % (s, colour) for s in ("", "Focused", "Highlighted", "Selected"))
    profile(name, '<textSize value="%dpx"/>%s<textAlignment value="%s"/><textVerticalAlignment value="middle"/>%s%s%s' % (size, states, align, '<textBold value="true"/>' if bold else "", '<textUpperCase value="true"/>' if upper else "", more))
def corner(name, colour, size, more=""): profile(name, '<color value="%s"/><cornerSize value="%s"/>%s' % (colour, size, more))
P.append('<Profile name="fleetDialog" extends="fs25_dialogBg"><size value="%dpx %dpx"/></Profile>' % (W, H))
text("fleetName", 22, TEXT, bold=True, more='<textLayoutMode value="resize"/>')
text("fleetSection", 16, TEXT, bold=True, upper=True)
text("fleetLabel", 11, MUTED, bold=True, upper=True)
text("fleetValue", 12, TEXT)
text("fleetCell", 14, TEXT)
text("fleetStatus", 14, ACCENT)
text("fleetPillText", 12, TEXT, "center")
text("fleetBadgeText", 10, "1 1 1 1", "center", True)
text("fleetNote", 11, MUTED, "right")
AMBER = "1 0.52 0.02 1"
text("fleetNoticeHead", 18, AMBER, bold=True, upper=True)
text("fleetNoticeText", 14, TEXT, "right", more='<textMaxNumLines value="2"/>')
corner("fleetNoticeEdge", AMBER, 0.3)
corner("fleetNotice", "0.03 0.017 0.004 1", 0.28)
corner("fleetPanelEdge", "0.02217 0.02315 0.02029 1", 0.2)
corner("fleetPanel", "0.01521 0.01521 0.01444 1", 0.18)
corner("fleetPicture", "0.004 0.004 0.004 1", 0.12)
corner("fleetRow", "0.025 0.025 0.025 0.98", 0.2)
corner("fleetPill", "0.015 0.015 0.015 0.98", 0.4)
corner("fleetBadge", "0.10 0.24 0.07 1", 0.4)
corner("fleetSwatch", "1 1 1 1", 0.16)
corner("fleetEdge", "0.075 0.075 0.07 1", 0.18, HOT)
corner("fleetAction", "0.075 0.075 0.07 1", 0.16, HOT)
profile("fleetLine", '<imageSliceId value="gui.colorPreset"/><imageColor value="0.086 0.086 0.094 1"/>')
profile("fleetIcon", '<size value="28px 28px"/><imageSize value="64 64"/><imageSliceId value="noSlice"/><imageUVs value="0 0 1 1"/><imageColor value="1 1 1 1"/>')
profile("fleetMachine", '<imageSliceId value="noSlice"/><imageColor value="1 1 1 1"/>')
L4 = "".join('<text%sColor value="$preset_fs25_colorMainLight"/>' % s for s in ("", "Focused", "Highlighted", "Selected"))
profile("fleetButton", '<focusOnHighlight value="true"/><updateChildrenState value="true"/>' + NONE)
text("fleetButtonText", 10, "0.8513 0.8513 0.8513 1", "center", True, True)
profile("fleetOption", '<defaultProfileText value="fleetOptionText"/>', "fs25_multiTextOption")
profile("fleetOptionText", '<position value="40px 0px"/><size value="800px 36px"/><textSize value="16px"/><textBold value="true"/>%s<textAlignment value="center"/><textVerticalAlignment value="middle"/>' % L4)

UP = 56                             # room for the notice below the panels
o = []
def el(tag, prof, x, y, w, h, more="", kids=None, ind=0):
    head = '%s<%s profile="%s" position="%gpx %gpx" size="%gpx %gpx"%s' % ("    " * ind, tag, prof, x, y + (0 if ind else UP), w, h, (" " + more) if more else "")
    if kids: o.append(head + ">"); kids(); o.append("    " * ind + "</%s>" % tag)
    else: o.append(head + "/>")
def panel(y, h, icon=None, title=None, titleId=None):
    el("RoundCorner", "fleetPanelEdge", 20, y, 920, h); el("RoundCorner", "fleetPanel", 22, y + 2, 916, h - 4)
    if icon:
        el("Bitmap", "fleetIcon", 36, y + h - 38, 28, 28, 'id="%sIcon"' % icon)
        el("Text", "fleetSection", 74, y + h - 38, 560, 28, 'text="%s"' % title if title else 'id="%s"' % titleId)
        el("Bitmap", "fleetLine", 36, y + h - 46, 888, 2)
def button(x, y, w, h, bid, label, click, surface="fleetAction"):
    def kids():
        el("RoundCorner", surface, 0, 0, w, h, 'id="%sSurface"' % bid, ind=1); el("Text", "fleetButtonText", 0, 0, w, h, 'id="%sText" text="%s"' % (bid, label), ind=1)
    el("Button", "fleetButton", x, y, w, h, 'id="%s" onClick="%s"' % (bid, click), kids)
# the machine
panel(574, 150)
el("RoundCorner", "fleetPicture", 30, 584, 220, 130); el("Bitmap", "fleetMachine", 75, 584, 130, 130, 'id="machineImage"')
el("Text", "fleetName", 274, 684, 480, 28, 'id="vehicleText"')
el("RoundCorner", "fleetBadge", 774, 689, 150, 18, 'id="paintBadge"'); el("Text", "fleetBadgeText", 774, 689, 150, 18, 'id="paintBadgeText"')
for i, label in enumerate(("Brand", "Paintwork found", "Preview")):
    y = 652 - i * 32; el("Bitmap", "fleetLine", 274, y - 3, 650, 1)
    el("Text", "fleetLabel", 274, y, 180, 24, 'text="%s"' % label); el("Text", "fleetValue", 460, y, 464, 24, 'id="infoText%d"' % (i + 1))
# the livery
panel(464, 100, "livery", "Fleet livery"); el("Text", "fleetNote", 640, 526, 284, 28, 'text="Changes are saved as you make them"')
el("MultiTextOption", "fleetOption", 40, 474, 880, 36, 'id="liveryOption" onClick="onClickLivery" focusInit="onOpen"')
# its three colours
panel(278, 176, "colours", "Colours")
for i, label in enumerate(("Bodywork", "Second colour", "Wheels"), 1):
    y = 363 - (i - 1) * 40; el("RoundCorner", "fleetRow", 36, y, 888, 36)
    el("RoundCorner", "fleetSwatch", 46, y + 6, 40, 24, 'id="partSwatch%d"' % i); el("Text", "fleetCell", 102, y, 180, 36, 'text="%s"' % label)
    el("Text", "fleetStatus", 292, y, 180, 36, 'id="partText%d"' % i)
    el("RoundCorner", "fleetPill", 484, y + 9, 100, 18); el("Text", "fleetPillText", 484, y + 7, 100, 22, 'id="partCode%d"' % i)
    button(640, y + 4, 150, 28, "leaveButton%d" % i, "Leave as it is", "onClickLeave"); button(800, y + 4, 114, 28, "partButton%d" % i, "Change", "onClickPart")
# the palette
panel(20, 248, "palette", titleId="paletteText")
for i in range(32):
    def kids(i=i): el("RoundCorner", "fleetEdge", 0, 0, 104, 42, ind=1); el("RoundCorner", "fleetSwatch", 3, 3, 98, 36, 'id="tileSwatch%d"' % (i + 1), ind=1)
    el("Button", "fleetButton", 36 + (i % 8) * 112, 168 - (i // 8) * 46, 104, 42, 'id="tile%d" onClick="onClickTile"' % (i + 1), kids)
# the notice
UP = 0
el("RoundCorner", "fleetNoticeEdge", 20, 16, 920, 50); el("RoundCorner", "fleetNotice", 22, 18, 916, 46)
el("Text", "fleetNoticeHead", 40, 18, 300, 46, 'text="Out of use for 4 hours"'); el("Text", "fleetNoticeText", 340, 18, 584, 46, 'id="noticeText"')
body = "\n".join("            " + l for l in o)
open(sys.argv[1], "w").write('''<?xml version="1.0" encoding="utf-8" standalone="no" ?>
<GUI onOpen="onOpen" onClose="onClose">
    <GuiElement profile="newLayer"/>
    <Bitmap profile="dialogFullscreenBg" id="dialogBg" visible="false"/>
    <GuiElement profile="fleetDialog" id="dialogElement" with="anchorMiddleCenter" position="460px -46px">
        <ThreePartBitmap profile="fs25_dialogBgMiddle"/>
        <ThreePartBitmap profile="fs25_dialogBgTop"/>
        <ThreePartBitmap profile="fs25_dialogBgBottom"/>
        <GuiElement profile="fs25_dialogContentContainer">
            <GuiElement profile="fs25_menuHeaderPanel" absoluteSizeOffset="0px 0px">
                <Bitmap profile="fs25_menuHeaderIconBg">
                    <Bitmap profile="fs25_menuHeaderIcon" imageSliceId="gui.icon_vehicleDealer_machines"/>
                </Bitmap>
                <Text profile="fs25_menuHeaderTitle" text="Spray booth"/>
            </GuiElement>
%s
        </GuiElement>
        <BoxLayout profile="fs25_dialogButtonBox">
            <Button profile="buttonOK" text="Spray it (4 hours)" onClick="onClickOk" id="sprayButton"/>
            <Button profile="buttonExtra1" text="Rename livery" onClick="onClickRename"/>
            <Button profile="buttonActivate" text="Its own colours" onClick="onClickOwn" id="ownButton"/>
            <Button profile="buttonBack" text="$l10n_button_close" onClick="onClickBack"/>
        </BoxLayout>
    </GuiElement>
    <GuiProfiles>
        %s
    </GuiProfiles>
</GUI>
''' % (body, "\n        ".join(P)))
