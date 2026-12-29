-- Finds out what on a machine is paint, and colours it.
-- A model is made of shapes, and each shape has one or more materials ("slots") with a name and a colour.
-- What we know for sure comes from the machine's own file: the slots its shop colours change. For the rest we go by
-- the material: rubber, glass, bare metal and so on stay, big coloured parts are taken for bodywork.
FleetPaint = {}
FleetPaint.BIG = 0.6 -- m, radius of the smallest part that counts as bodywork when only its colour says so

-- in slot names
FleetPaint.NOT_PAINT = { "tire", "tyre", "rubber", "glass", "window", "light", "lamp", "led", "reflector", "decal", "sticker",
    "logo", "label", "plate", "hose", "cable", "chrome", "mirror", "belt", "fabric", "seat", "leather", "tarp", "wood", "display", "screen",
    "beacon", "strobe", "interior", "chain", "rope", "net", "pto", "warning" }
-- in the file names of the surface detail
FleetPaint.NOT_PAINT_DETAIL = { "rubber", "leather", "fabric", "cloth", "wood", "glass", "galvanized", "chrome", "steel", "aluminium", "aluminum", "castiron", "rust", "carpet" }
FleetPaint.RIMS = { rim_outer_mat = true, rim_inner_mat = true }

-- Whole words only, so that "led" is not found in "bundled_mat" or "net" in "cabinet_mat"; a word may end in a number.
local function hasWord(name, words)
    local spaced = name:gsub("(%l)(%u)", "%1_%2"):lower()
    for part in spaced:gmatch("%a+") do
        for _, word in ipairs(words) do
            if part == word or part == word .. "s" then
                return true
            end
        end
    end
    return false
end

local function hasText(text, words)
    text = text:lower()
    for _, word in ipairs(words) do
        if text:find(word, 1, true) then
            return true
        end
    end
    return false
end

local function getIsSame(a, b)
    return math.abs(a[1] - b[1]) < 0.004 and math.abs(a[2] - b[2]) < 0.004 and math.abs(a[3] - b[3]) < 0.004
end

-- Neither black, grey nor white.
local function getIsColourful(c)
    local high, low = math.max(c[1], c[2], c[3]), math.min(c[1], c[2], c[3])
    return high > 0.02 and (high - low) / high > 0.35
end

-- Every coloured slot of the machine, with the colour it has now.
function FleetPaint.getSlots(vehicle)
    local slots = {}
    local function walk(node)
        if getHasClassId(node, ClassIds.SHAPE) then
            for i = 0, getNumOfMaterials(node) - 1 do
                if getHasShaderParameter(node, "colorScale", i) then
                    local r, g, b = getShaderParameter(node, "colorScale", i)
                    local _, _, _, radius = getShapeWorldBoundingSphere(node)
                    local detail = getMaterialCustomMapFilename(getMaterial(node, i), "detailDiffuse")
                    table.insert(slots, { node = node, index = i, name = getMaterialSlotName(node, i) or "", colour = { r, g, b }, radius = radius or 0, detail = detail or "" })
                end
            end
        end
        for i = 0, getNumOfChildren(node) - 1 do
            walk(getChildAt(node, i))
        end
    end
    for _, component in ipairs(vehicle.components) do
        walk(component.node)
    end
    return slots
end

-- Slot names whose colour the shop can change: name = main, second or wheels.
function FleetPaint.getKnownParts(vehicle)
    local known = {}
    local xmlFile = vehicle.xmlFile
    if xmlFile == nil or vehicle.configurations == nil then
        return known
    end
    local function getPart(configName)
        if configName == "baseColor" then
            return "main"
        elseif configName == "rimColor" then
            return "wheels"
        elseif string.startsWith(configName, "designColor") then
            return vehicle.configurations.baseColor ~= nil and "second" or "main"
        end
        return nil
    end
    local storeItem = g_storeManager:getItemByXMLFilename(vehicle.configFileName)
    for configName, configId in pairs(vehicle.configurations) do
        local part = getPart(configName)
        local desc = g_vehicleConfigurationManager:getConfigurationDescByName(configName)
        if part ~= nil and desc ~= nil then
            xmlFile:iterate(desc.configurationsKey .. ".material", function(_, key)
                local name = xmlFile:getValue(key .. "#materialSlotName")
                if name ~= nil and xmlFile:getValue(key .. "#materialTemplateName") == nil and not xmlFile:getValue(key .. "#useContrastColor", false) then
                    if part == "main" or known[name] == nil then
                        known[name] = part
                    end
                end
            end)
        end
        local items = storeItem ~= nil and storeItem.configurations ~= nil and storeItem.configurations[configName] or nil
        local item = items ~= nil and items[configId] or nil
        if item ~= nil and item.configKey ~= nil and item.configKey ~= "" then
            xmlFile:iterate(item.configKey .. ".material", function(_, key)
                local name = xmlFile:getValue(key .. "#materialSlotName")
                if name ~= nil and known[name] == nil then
                    if xmlFile:getValue(key .. "#useBaseColor", false) then
                        known[name] = "main"
                    elseif xmlFile:getValue(key .. "#useDesignColorIndex") ~= nil then
                        known[name] = vehicle.configurations.baseColor ~= nil and "second" or "main"
                    elseif xmlFile:getValue(key .. "#useRimColor", false) then
                        known[name] = "wheels"
                    end
                end
            end)
        end
    end
    return known
end

-- Gives every slot its part: main, second, wheels, or nil to leave it as it is.
function FleetPaint.choose(slots, known)
    local mainColours, colours = {}, {}
    for _, slot in ipairs(slots) do
        slot.part, slot.why = known[slot.name], "shop colour"
        if slot.part == nil then
            slot.why = nil
            if FleetPaint.RIMS[slot.name] then
                -- grey, bare metal and chrome rims get the colour too, that is what wheels in fleet colours are
                slot.part, slot.why = "wheels", "rim"
            elseif hasWord(slot.name, FleetPaint.NOT_PAINT) then
                slot.why = "not paint by its name"
            elseif hasText(slot.detail, FleetPaint.NOT_PAINT_DETAIL) then
                slot.why = "not paint by its surface"
            elseif not getIsColourful(slot.colour) then
                slot.why = "black, grey, white or no colour of its own"
            else
                slot.isOpen = true
            end
        elseif slot.part == "main" then
            table.insert(mainColours, slot.colour)
        end
    end
    -- the coloured parts nobody told us about, biggest first
    for _, slot in ipairs(slots) do
        if slot.isOpen then
            local group
            for _, other in ipairs(colours) do
                if getIsSame(other.colour, slot.colour) then
                    group = other
                end
            end
            if group == nil then
                group = { colour = slot.colour, radius = 0, slots = {} }
                table.insert(colours, group)
            end
            group.radius = math.max(group.radius, slot.radius)
            table.insert(group.slots, slot)
        end
    end
    local order = {}
    for i, group in ipairs(colours) do
        order[group] = i
    end
    table.sort(colours, function(a, b)
        if a.radius ~= b.radius then
            return a.radius > b.radius
        end
        return order[a] < order[b]
    end)
    local hasMain = #mainColours > 0
    for _, group in ipairs(colours) do
        local part, why
        for _, colour in ipairs(mainColours) do
            if getIsSame(colour, group.colour) then
                part, why = "main", "same colour as the bodywork"
            end
        end
        if part == nil then
            if group.radius < FleetPaint.BIG then
                why = "small coloured part"
            elseif not hasMain then
                part, why, hasMain = "main", "biggest coloured part", true
            else
                part, why = "second", "another big coloured part"
            end
        end
        for _, slot in ipairs(group.slots) do
            slot.part, slot.why = part, why
        end
    end
    return slots
end

function FleetPaint.setColour(slot, colour)
    if entityExists(slot.node) then
        setShaderParameter(slot.node, "colorScale", colour[1], colour[2], colour[3], nil, false, slot.index)
    end
end

-- One line per slot name in log.txt, so that a machine that comes out wrong can be put right.
function FleetPaint.report(vehicle, slots)
    local lines, order = {}, {}
    for _, slot in ipairs(slots) do
        local text = string.format("%s: %s (%s), was %.3f %.3f %.3f, surface %s", slot.name, slot.part or "left as it is", slot.why or "-", slot.colour[1], slot.colour[2], slot.colour[3], slot.detail:match("[^/\\]*$"))
        if lines[text] == nil then
            lines[text] = { count = 0, radius = 0 }
            table.insert(order, text)
        end
        lines[text].count = lines[text].count + 1
        lines[text].radius = math.max(lines[text].radius, slot.radius)
    end
    Logging.info("The Contractors Fleet: %s (%s)", vehicle:getFullName(), tostring(vehicle.configFileName))
    for _, text in ipairs(order) do
        Logging.info("  %s, %d x, up to %.1f m", text, lines[text].count, lines[text].radius)
    end
end
