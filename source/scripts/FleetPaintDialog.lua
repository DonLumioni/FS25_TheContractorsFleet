-- The spray booth's menu: choose or change a livery and see it on the machine at once. That is only a preview: "Spray it"
-- starts the job, and the machine gets its new colours when that is done.
FleetPaintDialog = {}
local FleetPaintDialog_mt = Class(FleetPaintDialog, MessageDialog)
local modDirectory = g_currentModDirectory

local BUTTON, BUTTON_CHOSEN = { 0.075, 0.075, 0.07, 1 }, { 0.20, 0.36, 0.03, 1 }
local BADGE_OWN, BADGE_FLEET = { 0.09, 0.18, 0.36, 1 }, { 0.10, 0.24, 0.07, 1 }
local PART_NAMES = { main = "bodywork", second = "second colour", wheels = "wheels" }
local NO_COLOUR = { 0.03, 0.03, 0.03 }

function FleetPaintDialog.new(target, customMt)
    local self = MessageDialog.new(target, customMt or FleetPaintDialog_mt)
    self.part = 1
    return self
end

-- Not every game keeps the file's ids as fields of the dialog before it opens, so the menu is made when first needed.
function FleetPaintDialog.show(vehicle)
    if FleetPaintDialog.dialog == nil then
        local dialog = FleetPaintDialog.new()
        g_gui:loadGui(modDirectory .. "gui/FleetPaintDialog.xml", "FleetPaintDialog", dialog)
        FleetPaintDialog.dialog = dialog
    end
    FleetPaintDialog.dialog.vehicle = vehicle
    FleetScheme.load() -- the file may have been edited by hand
    g_gui:showDialog("FleetPaintDialog")
end

local function setColour(element, colour)
    element.color = { colour[1], colour[2], colour[3], 1 }
end

function FleetPaintDialog:onOpen()
    FleetPaintDialog:superClass().onOpen(self)
    self.part = 1
    for i, colour in ipairs(FleetScheme.PALETTE) do
        setColour(self["tileSwatch" .. i], FleetScheme.parse(colour[1]))
    end
    for _, name in ipairs({ "livery", "colours", "palette" }) do
        self[name .. "Icon"]:setImageFilename(modDirectory .. "images/" .. name .. ".dds")
    end
    self:updateMachine()
    self:updateNames()
    self:refresh()
end

function FleetPaintDialog:onClose()
    local vehicle = self.vehicle
    if vehicle ~= nil and not vehicle.isDeleted then
        vehicle:showFleetPaint(vehicle.fleetPaint)
    end
    self.vehicle = nil
    FleetPaintDialog:superClass().onClose(self)
end

function FleetPaintDialog:updateMachine()
    local vehicle = self.vehicle
    if vehicle == nil or vehicle.isDeleted then
        return
    end
    local image = vehicle:getImageFilename()
    self.machineImage:setImageFilename(image ~= nil and image ~= "" and image or "dataS/menu/blank.png")
    self.vehicleText:setText(vehicle:getFullName())
    self.paintBadgeText:setText(vehicle.fleetPaint ~= nil and "Fleet colours" or "Its own colours")
    setColour(self.paintBadge, vehicle.fleetPaint ~= nil and BADGE_FLEET or BADGE_OWN)
    local brand = g_brandManager:getBrandByIndex(vehicle:getBrand())
    self.infoText1:setText(brand ~= nil and brand.title or "-")
end

function FleetPaintDialog:getLivery()
    return FleetScheme.liveries[FleetScheme.liveries.selected]
end

function FleetPaintDialog:updateNames()
    local names = {}
    for i, livery in ipairs(FleetScheme.liveries) do
        names[i] = livery.name
    end
    self.liveryOption:setTexts(names)
    self.liveryOption:setState(FleetScheme.liveries.selected)
end

-- When the machine would be ready, on the game's clock.
function FleetPaintDialog.getNotice()
    local hours = g_currentMission.environment.dayTime / 3600000 + VehicleFleetPaint.HOURS
    local minutes = math.floor(hours * 60 + 0.5)
    local clock = string.format("%02d:%02d", math.floor(minutes / 60) % 24, minutes % 60)
    return string.format("It can't be moved or used, and the booth is busy. Ready at %s%s.", clock, minutes >= 1440 and " tomorrow" or "")
end

function FleetPaintDialog:refresh()
    local vehicle, livery = self.vehicle, self:getLivery()
    if vehicle == nil or vehicle.isDeleted or vehicle.fleetJob ~= nil then
        self:close()
        return
    end
    for i, part in ipairs(FleetScheme.PARTS) do
        local isOwn = livery[part] == FleetScheme.OWN
        setColour(self["partSwatch" .. i], FleetScheme.parse(livery[part]) or NO_COLOUR)
        self["partText" .. i]:setText(FleetScheme.getColourName(livery[part]))
        self["partCode" .. i]:setText(isOwn and "-" or livery[part])
        self["partButton" .. i .. "Text"]:setText(i == self.part and "Choosing" or "Change")
        setColour(self["partButton" .. i .. "Surface"], i == self.part and BUTTON_CHOSEN or BUTTON)
        setColour(self["leaveButton" .. i .. "Surface"], isOwn and BUTTON_CHOSEN or BUTTON)
    end
    self.paletteText:setText("Palette: " .. PART_NAMES[FleetScheme.PARTS[self.part]])
    local count = vehicle:showFleetPaint(FleetScheme.getColours(livery))
    local found, names = {}, {}
    for _, slot in ipairs(vehicle.fleetPaintSlots or {}) do
        if slot.part ~= nil then
            found[slot.part] = true
        end
    end
    for _, part in ipairs(FleetScheme.PARTS) do
        if found[part] then
            table.insert(names, PART_NAMES[part])
        end
    end
    self.infoText2:setText(count > 0 and table.concat(names, ", ") or "None found on this machine")
    self.infoText3:setText(count > 0 and livery.name or "-")
    local problem = FleetBooth.getProblem(vehicle)
    self.noticeText:setText(problem == nil and FleetPaintDialog.getNotice() or problem .. ", then it can be sprayed")
    self.sprayButton:setDisabled(count == 0 or problem ~= nil)
    if count == 0 and not vehicle.isFleetPaintReported then
        vehicle.isFleetPaintReported = true
        FleetPaint.report(vehicle, vehicle.fleetPaintSlots) -- so that log.txt says why
    end
    self.ownButton:setDisabled(vehicle.fleetPaint == nil or problem ~= nil)
end

function FleetPaintDialog:setPartColour(text)
    self:getLivery()[FleetScheme.PARTS[self.part]] = text
    FleetScheme.save()
    self:refresh()
end

function FleetPaintDialog:onClickLivery(state)
    FleetScheme.liveries.selected = state
    FleetScheme.save()
    self:refresh()
end

function FleetPaintDialog:onClickPart(element)
    for i = 1, #FleetScheme.PARTS do
        if element == self["partButton" .. i] then
            self.part = i
        end
    end
    self:refresh()
end

function FleetPaintDialog:onClickTile(element)
    for i, colour in ipairs(FleetScheme.PALETTE) do
        if element == self["tile" .. i] then
            self:setPartColour(colour[1])
            return
        end
    end
end

function FleetPaintDialog:onClickLeave(element)
    for i = 1, #FleetScheme.PARTS do
        if element == self["leaveButton" .. i] then
            self.part = i
            self:setPartColour(FleetScheme.OWN)
            return
        end
    end
end

function FleetPaintDialog:onClickRename()
    TextInputDialog.show(function(target, text, isOk)
        text = isOk and text ~= nil and text:gsub("^%s+", ""):gsub("%s+$", "") or ""
        if text ~= "" then
            target:getLivery().name = text
            FleetScheme.save()
            target:updateNames()
            target:refresh()
        end
    end, self, self:getLivery().name, "Name of this livery", "Name of this livery", FleetScheme.NAME_LENGTH, "Rename")
    return false
end

function FleetPaintDialog:finish(colours)
    local vehicle = self.vehicle
    self:close() -- ends the preview
    if vehicle ~= nil and not vehicle.isDeleted then
        FleetPaintEvent.request(vehicle, colours)
    end
    return false
end

function FleetPaintDialog:onClickOk()
    return self:finish(FleetScheme.getColours(self:getLivery()))
end

function FleetPaintDialog:onClickOwn()
    return self:finish(nil)
end

function FleetPaintDialog:onClickBack()
    self:close()
    return false
end
