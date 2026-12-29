"""Runs the mod's scripts against small stand-ins for the game."""
import re, sys, os
from lupa import LuaRuntime
H = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../source/")
L = LuaRuntime(); L.globals().ids = L.table_from(re.findall(r'id="(\w+)"', open(H + "gui/FleetPaintDialog.xml").read()))
L.globals().clicks = L.table_from(sorted(set(re.findall(r'onClick="(\w+)"', open(H + "gui/FleetPaintDialog.xml").read()))))
L.execute(r'''
unpack = unpack or table.unpack; math.clamp = function(v,a,b) return math.max(a, math.min(b, v)) end; string.startsWith = function(s,p) return s:sub(1,#p) == p end
g_currentModName = "FS25_TheContractorsFleet"; g_currentModDirectory = "mod/"
function Class(t, base) t.superClass = function() return base end; if base then setmetatable(t, {__index = base}) end; return {__index = t} end
function InitEventClass() end; Event = {new = function(mt) return setmetatable({}, mt) end}
MessageDialog = {new = function(_, mt) return setmetatable({}, mt) end, onOpen = function() end, onClose = function() end, close = function(s) s.isOpen = false; s:onClose() end}
Utils = {prependedFunction = function(old, new) return function(...) new(...); return old(...) end end}
TypeManager = {validateTypes = function() end}; listeners = {}; addModEventListener = function(l) listeners[#listeners+1] = l end
log = {}; Logging = {info = function(f, ...) log[#log+1] = string.format(f, ...) end, warning = function(f, ...) warned = string.format(f, ...) end}
SpecializationUtil = {registerFunction = function(t, n, f) assert(f, n); t.f[n] = f end, registerOverwrittenFunction = function(t, n, f) assert(f and t.functions[n], n); t.o[n] = f end, registerEventListener = function(t, n, s) assert(s[n], n) ; t.e[n] = true end}
-- files
files = {}; function getUserProfileAppPath() return "/u/" end; function createFolder() end; function fileExists(f) return files[f] ~= nil end
local h = {}; function loadXMLFile(_, f) local c = {f = f, v = {}}; for k, v in pairs(files[f]) do c.v[k] = v end; h[#h+1] = c; return #h end; function createXMLFile(_, f) h[#h+1] = {f = f, v = {}}; return #h end; function saveXMLFile(i) files[h[i].f] = h[i].v end; function delete() end
function getXMLString(i, k) return h[i].v[k] end; function setXMLString(i, k, v) assert(type(v) == "string"); h[i].v[k] = v end; getXMLInt = getXMLString; setXMLInt = function(i,k,v) h[i].v[k] = v end
-- shapes
ClassIds = {SHAPE = 1}; N = {}; function shape(radius, ...) N[#N+1] = {m = {...}, r = radius, kids = {}}; return #N end; function group(...) N[#N+1] = {kids = {...}}; return #N end
function getHasClassId(n) return N[n].m ~= nil end; function getNumOfMaterials(n) return #N[n].m end; function getNumOfChildren(n) return #N[n].kids end; function getChildAt(n, i) return N[n].kids[i+1] end
function getHasShaderParameter(n, p, i) return N[n].m[i+1].c ~= nil end; function getShaderParameter(n, p, i) return unpack(N[n].m[i+1].c) end; function getMaterialSlotName(n, i) return N[n].m[i+1].n end; function getMaterial(n, i) return {N[n].m[i+1]} end
function getMaterialCustomMapFilename(m) return m[1].d end; function getShapeWorldBoundingSphere(n) return 0,0,0,N[n].r end; function entityExists() return true end
function setShaderParameter(n, p, r, g, b, w, shared, i) assert(p == "colorScale" and shared == false and w == nil); N[n].m[i+1].c = {r, g, b} end
function m(name, c, d) return {n = name, c = c, d = d} end
-- network
g_streams = {}; function streamWriteBool(s, v) assert(type(v) == "boolean"); s[#s+1] = v; return v end; streamWriteFloat32 = function(s, v) assert(type(v) == "number"); s[#s+1] = v end; function streamReadBool(s) return table.remove(s, 1) end; streamReadFloat32 = streamReadBool
NetworkUtil = {writeNodeObject = function(s, o) s[#s+1] = o end, readNodeObject = streamReadBool}
-- game
XMLValueType = {VECTOR_3 = 1, FLOAT = 2}; reg = {}; Vehicle = {xmlSchemaSavegame = {register = function(_, t, k) reg[k] = t end}}
MathUtil = {vector3Length = function(x,y,z) return math.sqrt(x*x+y*y+z*z) end}
function localToWorld(n, x, y, z) local p = pos[n]; local c, s = math.cos(p[4]), math.sin(p[4]); return p[1]+x*c+z*s, p[2]+y, p[3]-x*s+z*c end
function worldToLocal(n, x, y, z) local p = pos[n]; x, y, z = x-p[1], y-p[2], z-p[3]; local c, s = math.cos(-p[4]), math.sin(-p[4]); return x*c+z*s, y, -x*s+z*c end; function getWorldTranslation(n) return unpack(pos[n]) end
pos = {root = {100, 5, 40, .7}, me = {0,0,0,0}}
g_localPlayer = {rootNode = "me", getIsInVehicle = function() return inVehicle end}
act = {}; upgrade = {id = "paintBooth", middle = {2.95, 2.7, 1.7}, size = {5.6, 4.6, 10.6}, shown = 2}
FSBaseMission = {INGAME_NOTIFICATION_INFO = 1, INGAME_NOTIFICATION_OK = 2}; notes = {}
g_currentMission = {environment = {currentMonotonicDay = 5, dayTime = 10.5*3600000}, addIngameNotification = function(_, k, t) assert(k); notes[#notes+1] = t end, showBlinkingWarning = function(_, t) blink = t end, isMissionStarted = true, getFarmId = function() return 1 end, activatableObjectsSystem = {addActivatable = function(_, a) assert(not act[a]); act[a] = true end, removeActivatable = function(_, a) assert(act[a]); act[a] = nil end},
 placeableSystem = {placeables = {{getOwnerFarmId = function() return 1 end}, {rootNode = "root", yardUpgrades = {upgrades = {{id = "lift", shown = 2}, upgrade}}, getOwnerFarmId = function() return 1 end}}}, vehicleSystem = {vehicles = {}}, playerSystem = {getPlayerByConnection = function(_, c) return {farmId = c.farm} end}}
g_storeManager = {getItemByXMLFilename = function(_, f) return items end}; g_vehicleConfigurationManager = {getConfigurationDescByName = function(_, n) return {configurationsKey = "vehicle." .. n .. "Configurations"} end}
g_server = {broadcastEvent = function(_, e) sent = e end}
GuiOverlay = {STATE_FOCUSED = 1, STATE_HIGHLIGHTED = 2, STATE_SELECTED = 3, STATE_PRESSED = 4}
g_brandManager = {getBrandByIndex = function(_, i) return i and {title = "Krampe"} end}
local E = {setImageFilename = function(s, f) assert(type(f) == "string"); s.file = f end, setText = function(s, t) assert(type(t) == "string"); s.text = t end, setDisabled = function(s, d) s.disabled = d end, setTexts = function(s, t) s.texts = t end, setState = function(s, t) s.state = t end}
g_gui = {loadGui = function(_, f, n, d) for _, id in ipairs(ids) do d[id] = setmetatable({}, {__index = E}) end; for _, c in ipairs(clicks) do assert(d[c], c) end; dlg = d end, showDialog = function(_, n) assert(n == "FleetPaintDialog"); dlg.isOpen = true; dlg:onOpen() end}
TextInputDialog = {show = function(cb, t, def) cb(t, typed, typed ~= nil) end}
''')
md = open(H + "modDesc.xml").read()
for f in re.findall(r'filename="(scripts/\w+\.lua)"', md): L.execute(open(H + f).read())
L.execute(r'''
T = {f = {}, e = {}, o = {}, functions = {isAttachAllowed = 1, getIsEnterable = 1, getIsInUse = 1, getCanBeReset = 1}}; VehicleFleetPaint.initSpecialization(); VehicleFleetPaint.registerOverwrittenFunctions(T); assert(T.o.getCanBeSold == nil and reg['vehicles.vehicle(?).FS25_TheContractorsFleet.fleetPaint.job#hours']); VehicleFleetPaint.registerFunctions(T); VehicleFleetPaint.registerEventListeners(T)
assert(reg["vehicles.vehicle(?).FS25_TheContractorsFleet.fleetPaint#main"])
-- which vehicle types get it
local added = {}; local tm = {typeName = "vehicle", types = {trailer = {specializationsByName = {wearable = 1}}, pallet = {specializationsByName = {wearable = 1, pallet = 1}}, train = {specializationsByName = {}}}, addSpecialization = function(_, t, s) added[t] = s end}
TypeManager.validateTypes(tm); assert(added.trailer == "FS25_TheContractorsFleet.fleetPaint" and not added.pallet and not added.train); tm.typeName = "placeable"; added = {}; TypeManager.validateTypes(tm); assert(next(added) == nil)
function xml(t) return {getValue = function(_, k, d) local v = t[k]; if v == nil then return d end; return v end, iterate = function(_, k, f) local i = 0; while t[k .. "(" .. i .. ")#materialSlotName"] do f(i, k .. "(" .. i .. ")"); i = i + 1 end end} end
function vehicle(name, node, x, conf, along, size, off)
 local v = {rootNode = name, configFileName = name, components = {{node = node}}, xmlFile = xml(x or {}), configurations = conf or {}, size = size and {length = size, width = 2.5, lengthOffset = off or 0} or nil, finishedLoading = true, farm = 1, getOwnerFarmId = function(s) return s.farm end, getFullName = function() return name end, getImageFilename = function() return 'pic.dds' end, getBrand = function() return 3 end}
 for k, f in pairs(T.f) do v[k] = f end; local wx, wy, wz = localToWorld("root", 2.95, .1, along or 1.7); pos[name] = {wx, wy, wz, .7}; table.insert(g_currentMission.vehicleSystem.vehicles, v); return v end
function same(c, d) for i = 1, 3 do if math.abs(c[i]-d[i]) > 1e-6 then return false end end; return true end
function col(n, i) return N[n].m[i or 1].c end
RED, BLACK, WHITE, GREY = {.5,.01,.01}, {.01,.01,.01}, {1,1,1}, {.3,.3,.3}
G, C = FleetScheme.parse("#1F4D2B"), FleetScheme.parse("#EFE6CF"); assert(math.abs(G[2] - .0742) < .001)

function hours(h) local e = g_currentMission.environment; e.dayTime = e.dayTime + h*3600000; while e.dayTime >= 86400000 do e.dayTime = e.dayTime - 86400000; e.currentMonotonicDay = e.currentMonotonicDay + 1 end; listeners[1]:update(600) end
-- 1. a trailer of the game with shop colours: grey body is known from the file
body, chassis, rim, tyre, lamp, sign, small = shape(4, m("body_mat", GREY), m("glass_mat", {.1,.5,.9})), shape(4, m("chassis_mat", BLACK)), shape(.5, m("rim_outer_mat", GREY), m("rim_inner_mat", GREY)), shape(.7, m("tire_mat", {.3,.1,0})), shape(.1, m("backLight_mat", RED)), shape(2, m("contrast_mat", WHITE)), shape(.1, m("handle_mat", RED))
rubber, orphan = shape(3, m("part7_mat", RED, "data/shared/detailLibrary/nonMetallic/rubber/rubber_diffuse.png")), shape(3, {n = "x"})
b = "vehicle.baseColorConfigurations.material"; d = "vehicle.designColorConfigurations.material"
t = vehicle("Tipper", group(body, chassis, group(rim, tyre, lamp, sign, small, rubber, orphan)), {[b.."(0)#materialSlotName"] = "body_mat", [b.."(1)#materialSlotName"] = "contrast_mat", [b.."(1)#useContrastColor"] = true, [b.."(2)#materialSlotName"] = "fixed_mat", [b.."(2)#materialTemplateName"] = "X", [d.."(0)#materialSlotName"] = "chassis_mat"}, {baseColor = 2, designColor = 1}, 1.7, 9)
-- a tractor with its tail in the booth
tr = vehicle("Tractor", group(shape(2, m("a_mat", {0,.2,0}))), nil, nil, 8, 5)

-- 2. the prompt
local x, y, z = localToWorld("root", 2.95, .1, 8.5); pos.me = {x, y, z, 0}; B = listeners[1]; B:loadMap(); B:update(16)
assert(B.vehicle == t); a = next(act); assert(a:getIsActivatable() and a.activateText == "Spray booth: Tipper"); assert(a:getDistance(0,0,0) > 1)
upgrade.shown = 1; B:update(600); assert(B.vehicle == nil and next(act) == nil); upgrade.shown = 2; B:update(600); assert(next(act))
t.farm = 2; B:update(600); assert(B.vehicle == tr, "own machine only"); t.farm = 1; B:update(600); assert(B.vehicle == t)
inVehicle = true; B:update(600); assert(next(act) == nil); inVehicle = false; B:update(600)

-- 3. the menu: preview, close, spray
a:run(); D = dlg; assert(D.isOpen and D.vehicle == t and D.vehicleText.text == "Tipper" and D.liveryOption.state == 1 and #D.liveryOption.texts == 6)
assert(same(col(body), G) and same(col(chassis), C) and same(col(rim), C) and same(col(rim, 2), C)); assert(same(col(body, 2), {.1,.5,.9}) and same(col(tyre), {.3,.1,0}) and same(col(lamp), RED) and same(col(sign), WHITE) and same(col(small), RED) and same(col(rubber), RED))
assert(D.infoText1.text == "Krampe" and D.infoText2.text == "bodywork, second colour, wheels" and D.infoText3.text == "Livery 1" and D.partCode1.text == "#1F4D2B" and D.partButton1Text.text == "Choosing" and D.liveryIcon.file == "mod/images/livery.dds"); assert(D.ownButton.disabled and not D.sprayButton.disabled); D:onClickBack(); assert(same(col(body), GREY) and same(col(chassis), BLACK) and t.fleetPaint == nil and D.vehicle == nil)
a:run(); D:onClickPart(D.partButton2); D:onClickTile(D.tile18); assert(D.partText2.text == "Red" and D.partText1.text == "Dark green"); assert(same(col(chassis), FleetScheme.parse("#B71C1C")))
D:onClickPart(D.partButton3); D:onClickLeave(D.leaveButton3); assert(D.partText3.text == "As it is" and same(col(rim), GREY)); typed = "  Estate green "; D:onClickRename(); assert(D.liveryOption.texts[1] == "Estate green"); typed = nil; D:onClickRename(); assert(D:getLivery().name == "Estate green")
assert(D.noticeText.text:find("Ready at 14:30.", 1, true)); hitched = {}; t.getAttacherVehicle = function() return hitched end; D:refresh(); assert(D.sprayButton.disabled and D.noticeText.text:find("Unhitch")); FleetPaintEvent.start(t, {main = RED}, 1); assert(t.fleetJob == nil); hitched = nil; D:refresh(); assert(not D.sprayButton.disabled)
D:onClickOk(); assert(not D.isOpen and t.fleetPaint == nil and sent.vehicle == t and same(col(body), GREY) and notes[1] == "Tipper is in the spray booth and out of use for 4 h")
yes = function() return true end; ok, why = T.o.isAttachAllowed(t, yes); assert(ok == false and why == "Out of use, being sprayed: 4 h left"); assert(not T.o.getIsEnterable(t, yes) and T.o.getIsInUse(t, function() return false end) and not T.o.getCanBeReset(t, yes))
hours(1.35); assert(a:getIsActivatable() and a.activateText == "Spraying Tipper: 2 h 39 min left"); a:run(); assert(not D.isOpen and blink:find("2 h 39 min left"))
tr2 = vehicle("Second", shape(2, m("a_mat", RED)), nil, nil, 1.7, 9.5); B:update(600); assert(B.vehicle == t); FleetPaintEvent.start(tr2, {main = G}, 1); assert(tr2.fleetJob == nil, "booth busy"); table.remove(g_currentMission.vehicleSystem.vehicles)
saved = {}; VehicleFleetPaint.saveToXMLFile(t, {setValue = function(_, k, x, y, z) saved[k] = y and {x, y, z} or x end}, "v.FS25_TheContractorsFleet.fleetPaint"); lb = shape(4, m("body_mat", GREY)); l = vehicle("Loaded", lb, {[b.."(0)#materialSlotName"] = "body_mat"}, {baseColor = 1}, 100, 9)
g_currentMission.isMissionStarted = false; VehicleFleetPaint.onLoadEnd(l, {key = "v", xmlFile = xml(saved)}); assert(math.abs(l:getFleetJobHours() - 2.65) < .01); g_currentMission.environment.currentMonotonicDay = 9; assert(math.abs(l:getFleetJobHours() - 2.65) < .01); g_currentMission.environment.currentMonotonicDay = 5; g_currentMission.isMissionStarted = true; l:getFleetJobHours()
st = {}; VehicleFleetPaint.onWriteStream(t, st); jn = vehicle("Joins", shape(4, m("body_mat", GREY)), nil, nil, 100, 9); VehicleFleetPaint.onReadStream(jn, st); assert(#st == 0 and jn.fleetJob and same(jn.fleetJob.colours.main, G)); jn.fleetJob = nil
hours(2.6); assert(t.fleetJob and same(col(body), GREY)); hours(.1); assert(t.fleetJob == nil and l.fleetJob == nil and same(col(lb), G) and notes[#notes - 1] == "Tipper has been sprayed and is ready to collect"); assert(T.o.isAttachAllowed(t, yes) and T.o.getIsEnterable(t, yes))
assert(same(t.fleetPaint.main, G) and t.fleetPaint.wheels == nil and same(col(body), G) and #log > 5)
for _, l in ipairs(log) do print(l) end
-- 4. kept in the file; bad colours are refused
f = "/u/modSettings/FS25_TheContractorsFleet/liveries.xml"; assert(files[f]["liveries.livery(0)#wheels"] == "own" and files[f]["liveries.livery(0)#name"] == "Estate green"); files[f]["liveries.livery(1)#main"] = "blue"; FleetScheme.load(); assert(warned and FleetScheme.liveries[2].main == "#0F2A4A" and FleetScheme.liveries[1].second == "#B71C1C")
a:run(); D:onClickLivery(4); assert(same(col(body), FleetScheme.parse("#2E3236"))); D:onClickBack(); assert(same(col(body), G), "back to what was sprayed")
-- 5. save and load
saved = {}; VehicleFleetPaint.saveToXMLFile(t, {setValue = function(_, k, x, y, z) saved[k] = y and {x, y, z} or x end}, "v.FS25_TheContractorsFleet.fleetPaint")
nb = shape(4, m("body_mat", GREY)); t2 = vehicle("Tipper2", nb, {[b.."(0)#materialSlotName"] = "body_mat"}, {baseColor = 1}, 100, 9); VehicleFleetPaint.onLoadEnd(t2, {key = "v", xmlFile = xml(saved)}); assert(same(col(nb), G) and t2.fleetPaint.wheels == nil)
t3 = vehicle("New", shape(1, m("q", RED)), nil, nil, 100, 9); VehicleFleetPaint.onLoadEnd(t3, nil); VehicleFleetPaint.onLoadEnd(t3, {key = "v", xmlFile = xml({})}); assert(t3.fleetPaint == nil and t3.fleetPaintSlots == nil)
-- 6. multiplayer: joining, asking, being told
s = {}; VehicleFleetPaint.onWriteStream(t, s); jb = shape(4, m("body_mat", GREY)); j = vehicle("Joined", jb, {[b.."(0)#materialSlotName"] = "body_mat"}, {baseColor = 1}, 100, 9); VehicleFleetPaint.onReadStream(j, s); assert(#s == 0 and same(col(jb), G))
s = {}; VehicleFleetPaint.onWriteStream(t3, s); VehicleFleetPaint.onReadStream(t3, s); assert(#s == 0 and t3.fleetPaint == nil)
cl = {getIsServer = function() return true end}; sv = function(f) return {farm = f, getIsServer = function() return false end} end
function ask(farm, v, c) local s = {}; FleetPaintEvent.new(v, c):writeStream(s, cl); FleetPaintEvent.emptyNew():readStream(s, sv(farm)); assert(#s == 0) end
sent = nil; ask(2, t, {main = RED}); assert(sent == nil, "another farm"); ask(1, t2, {main = RED}); assert(sent == nil, "not in the booth"); ask(1, t, {main = RED}); assert(sent and t.fleetJob); s = {}; sent:writeStream(s, sv(1)); j2 = {}; hours(4.01); assert(same(col(body), RED) and not t.fleetJob)
FleetPaintEvent.emptyNew():readStream(s, cl); assert(#s == 0 and t.fleetJob and same(col(body), G), "a client hears of the job"); s = {}; t.fleetJob = nil; t:setFleetPaint({main = RED}); FleetPaintEvent.new(t):writeStream(s, sv(1)); FleetPaintEvent.emptyNew():readStream(s, cl); assert(#s == 0 and not t.fleetJob and same(col(body), RED))
hours(9); ask(1, t, nil); assert(same(col(body), RED)); hours(4.01); assert(t.fleetPaint == nil and same(col(body), GREY)); srv, g_server = g_server, nil; g_client = {getServerConnection = function() return {sendEvent = function(_, e) toServer = e end} end}
B.vehicle = t; a:run(); assert(D.isOpen); D:onClickOk(); assert(toServer.vehicle == t and same(col(body), GREY) and t.fleetJob == nil, "waits for the server"); g_server = srv
g_currentMission.environment.dayTime = 22*3600000; assert(FleetPaintDialog.getNotice():find("02:00 tomorrow", 1, true))
-- 7. a mod's machine whose file says nothing: by size and colour
mb, mc, mh, mw = shape(3, m("lambert1", RED), m("bundled_mat", RED)), shape(1.5, m("frame", {.4,.4,0})), shape(.2, m("grip", {.4,.4,0.2})), shape(2, m("deck_wood", RED)); o = vehicle("Mod", group(mh, mc, mb, mw), nil, nil, 100, 9); assert(o:setFleetPaint({main = G, second = C}) == 3); assert(same(col(mb), G) and same(col(mb, 2), G) and same(col(mc), C) and same(col(mh), {.4,.4,.2}) and same(col(mw), RED))
g = vehicle("Grey", shape(3, m("x", WHITE)), nil, nil, 100, 9); B.vehicle = g; a:run(); assert(D.sprayButton.disabled and D.infoText2.text:find("None found") and log[#log]:find("white")); D:onClickBack()
-- 8. nobody's Yard mod, and long and short machines
long = vehicle("Long", shape(1, m("q", RED)), nil, nil, 12, 14); booth = B.getBooths(1)[1]; _, isIn = B.getLengthInside(booth, long); assert(isIn, "14 m trailer, two metres in"); wt = vehicle("Weight", shape(1, m("q", RED)), nil, nil, 1, 1); _, isIn = B.getLengthInside(booth, wt); assert(isIn); g_currentMission.placeableSystem.placeables = {}; B:update(600); assert(B.vehicle == nil); B:deleteMap()
print("all good")
''')
