-- The liveries: six paint schemes with a name and three colours each. They belong to the player, not to one save, and
-- are kept in a small file. A colour is written as on any colour chart (#1F4D2B), "own" leaves a part as it is.
FleetScheme = {}
FleetScheme.PARTS = { "main", "second", "wheels" }
FleetScheme.OWN = "own"
FleetScheme.NAME_LENGTH = 30
FleetScheme.PALETTE = {
    { "#F4F2EA", "White" }, { "#EFE6CF", "Cream" }, { "#B9BEC2", "Light grey" }, { "#6E7478", "Grey" },
    { "#2E3236", "Dark grey" }, { "#0E0F10", "Black" }, { "#8A8F94", "Silver" }, { "#4A3B2E", "Brown" },
    { "#1F4D2B", "Dark green" }, { "#2F7D32", "Green" }, { "#6FAE2E", "Lime green" }, { "#5B6B3A", "Olive" },
    { "#00695C", "Teal" }, { "#0F2A4A", "Navy" }, { "#1D4E9E", "Blue" }, { "#4B9CD3", "Light blue" },
    { "#7A1420", "Maroon" }, { "#B71C1C", "Red" }, { "#D9381E", "Bright red" }, { "#E8590C", "Orange" },
    { "#F08C00", "Amber" }, { "#F2B705", "Golden yellow" }, { "#F5D90A", "Yellow" }, { "#C8A86B", "Sand" },
    { "#4A235A", "Purple" }, { "#7D3C98", "Violet" }, { "#C2185B", "Pink" }, { "#8C4A2F", "Rust" },
    { "#A66E4E", "Copper" }, { "#9C8B2F", "Mustard" }, { "#33506B", "Slate blue" }, { "#3C5A50", "Sage" },
}
FleetScheme.DEFAULT = {
    { name = "Livery 1", main = "#1F4D2B", second = "#EFE6CF", wheels = "#EFE6CF" },
    { name = "Livery 2", main = "#0F2A4A", second = "#B9BEC2", wheels = "#B9BEC2" },
    { name = "Livery 3", main = "#7A1420", second = "#EFE6CF", wheels = "#EFE6CF" },
    { name = "Livery 4", main = "#2E3236", second = "#E8590C", wheels = "#E8590C" },
    { name = "Livery 5", main = "#F2B705", second = "#2E3236", wheels = "#2E3236" },
    { name = "Livery 6", main = "#F4F2EA", second = "#B71C1C", wheels = "#B71C1C" },
}

local function toLinear(value)
    value = value / 255
    return value <= 0.04045 and value / 12.92 or ((value + 0.055) / 1.055) ^ 2.4
end

-- To what the game's paint wants. Nil when it is not a colour.
function FleetScheme.parse(text)
    local r, g, b = string.match(text or "", "^%s*#?(%x%x)(%x%x)(%x%x)%s*$")
    if r == nil then
        return nil
    end
    return { toLinear(tonumber(r, 16)), toLinear(tonumber(g, 16)), toLinear(tonumber(b, 16)) }
end

function FleetScheme.getColourName(text)
    if text == FleetScheme.OWN then
        return "As it is"
    end
    for _, colour in ipairs(FleetScheme.PALETTE) do
        if colour[1] == text then
            return colour[2]
        end
    end
    return text
end

-- The three colours of a livery for a machine; a part that stays as it is has none.
function FleetScheme.getColours(livery)
    local colours = {}
    for _, part in ipairs(FleetScheme.PARTS) do
        colours[part] = FleetScheme.parse(livery[part])
    end
    return colours
end

local function getFilename()
    local folder = getUserProfileAppPath() .. "modSettings/"
    createFolder(folder)
    folder = folder .. "FS25_TheContractorsFleet/"
    createFolder(folder)
    return folder .. "liveries.xml"
end

function FleetScheme.load()
    local liveries = {}
    for i, default in ipairs(FleetScheme.DEFAULT) do
        liveries[i] = { name = default.name, main = default.main, second = default.second, wheels = default.wheels }
    end
    liveries.selected = 1
    local filename = getFilename()
    local xmlFile = fileExists(filename) and loadXMLFile("fleetLiveries", filename) or nil
    if xmlFile ~= nil and xmlFile ~= 0 then
        liveries.selected = math.clamp(getXMLInt(xmlFile, "liveries#selected") or 1, 1, #liveries)
        for i, livery in ipairs(liveries) do
            local key = string.format("liveries.livery(%d)#", i - 1)
            local name = getXMLString(xmlFile, key .. "name")
            if name ~= nil and name ~= "" then
                livery.name = name
            end
            for _, part in ipairs(FleetScheme.PARTS) do
                local text = getXMLString(xmlFile, key .. part)
                if text == FleetScheme.OWN or FleetScheme.parse(text) ~= nil then
                    livery[part] = text
                elseif text ~= nil then
                    Logging.warning("The Contractors Fleet: '%s' is not a colour (%s of '%s' in liveries.xml), it should look like #1F4D2B", text, part, livery.name)
                end
            end
        end
        delete(xmlFile)
    end
    FleetScheme.liveries = liveries
    return liveries
end

function FleetScheme.save()
    local xmlFile = createXMLFile("fleetLiveries", getFilename(), "liveries")
    if xmlFile == nil or xmlFile == 0 then
        return
    end
    setXMLInt(xmlFile, "liveries#selected", FleetScheme.liveries.selected)
    for i, livery in ipairs(FleetScheme.liveries) do
        local key = string.format("liveries.livery(%d)#", i - 1)
        setXMLString(xmlFile, key .. "name", livery.name)
        for _, part in ipairs(FleetScheme.PARTS) do
            setXMLString(xmlFile, key .. part, livery[part])
        end
    end
    saveXMLFile(xmlFile)
    delete(xmlFile)
end
