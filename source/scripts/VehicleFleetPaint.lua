-- Every machine that can wear out can be sprayed: this keeps its fleet colours and the spray job it is in, saves both
-- and tells other players. During a job the machine is out of use.
VehicleFleetPaint = {}
VehicleFleetPaint.SAVE_KEY = "FS25_TheContractorsFleet.fleetPaint"
VehicleFleetPaint.PARTS = { "main", "second", "wheels" }
VehicleFleetPaint.HOURS = 4 -- of the game's time
VehicleFleetPaint.LOCKED = { "isAttachAllowed", "getIsEnterable", "getIsInUse", "getCanBeReset", "getCanBeSold", "getCanBePickedUp", "getCanStartAIVehicle" }

function VehicleFleetPaint.prerequisitesPresent(specializations)
    return true
end

function VehicleFleetPaint.initSpecialization()
    local schema, key = Vehicle.xmlSchemaSavegame, "vehicles.vehicle(?)." .. VehicleFleetPaint.SAVE_KEY
    for _, part in ipairs(VehicleFleetPaint.PARTS) do
        schema:register(XMLValueType.VECTOR_3, key .. "#" .. part, "Fleet colour of the machine")
        schema:register(XMLValueType.VECTOR_3, key .. ".job#" .. part, "Fleet colour it is being sprayed in")
    end
    schema:register(XMLValueType.FLOAT, key .. ".job#hours", "Hours of the spray job that are left")
end

function VehicleFleetPaint.registerFunctions(vehicleType)
    for _, name in ipairs({ "setFleetPaint", "showFleetPaint", "setFleetJob", "getFleetJobHours" }) do
        SpecializationUtil.registerFunction(vehicleType, name, VehicleFleetPaint[name])
    end
end

function VehicleFleetPaint.registerOverwrittenFunctions(vehicleType)
    for _, name in ipairs(VehicleFleetPaint.LOCKED) do
        if vehicleType.functions[name] ~= nil then -- not every machine has a seat or a drawbar
            SpecializationUtil.registerOverwrittenFunction(vehicleType, name, VehicleFleetPaint[name])
        end
    end
end

function VehicleFleetPaint.registerEventListeners(vehicleType)
    for _, name in ipairs({ "onLoadEnd", "onReadStream", "onWriteStream" }) do
        SpecializationUtil.registerEventListener(vehicleType, name, VehicleFleetPaint)
    end
end

-- Only how it looks, on this computer. colours: any of main, second and wheels; what is missing, or nil for all of it,
-- gets the colour the machine came with. Returns how many places of paint there are.
function VehicleFleetPaint:showFleetPaint(colours)
    if self.fleetPaintSlots == nil then
        if colours == nil then
            return 0
        end
        -- once only, before the first coat, so that the machine's own colours are known
        self.fleetPaintSlots = FleetPaint.choose(FleetPaint.getSlots(self), FleetPaint.getKnownParts(self))
    end
    local count = 0
    for _, slot in ipairs(self.fleetPaintSlots) do
        if slot.part ~= nil then
            count = count + 1
            FleetPaint.setColour(slot, colours ~= nil and colours[slot.part] or slot.colour)
        end
    end
    return count
end

-- For good: saved with the machine.
function VehicleFleetPaint:setFleetPaint(colours)
    if colours ~= nil and next(colours) == nil then
        colours = nil
    end
    self.fleetPaint = colours
    return self:showFleetPaint(colours)
end

-- hours: how much is left of the job, nil when there is none. No colours: it gets its own colours back.
function VehicleFleetPaint:setFleetJob(hours, colours)
    self.fleetJob = hours ~= nil and { hours = hours, colours = colours or {} } or nil
end

local function getNow()
    local environment = g_currentMission.environment
    return environment.currentMonotonicDay * 24 + environment.dayTime / 3600000
end

-- Hours left of the spray job, nil when there is none. The clock is only sure once the game has started, so that is
-- when the end is fixed.
function VehicleFleetPaint:getFleetJobHours()
    local job = self.fleetJob
    if job == nil then
        return nil
    end
    if job.finish == nil then
        if not g_currentMission.isMissionStarted then
            return job.hours
        end
        job.finish = getNow() + job.hours
    end
    return math.max(job.finish - getNow(), 0)
end

function VehicleFleetPaint.formatHours(hours)
    local minutes = math.ceil(hours * 60 - 0.01)
    if minutes < 60 then
        return string.format("%d min", minutes)
    end
    return minutes % 60 == 0 and string.format("%d h", minutes / 60) or string.format("%d h %d min", math.floor(minutes / 60), minutes % 60)
end

function VehicleFleetPaint.getJobText(vehicle)
    return string.format("Out of use, being sprayed: %s left", VehicleFleetPaint.formatHours(vehicle:getFleetJobHours()))
end

-- During a job: no hitching up, getting in, selling, moving by the menu or carrying off, no helper.
function VehicleFleetPaint:isAttachAllowed(superFunc, farmId, attacherVehicle)
    if self.fleetJob ~= nil then
        return false, VehicleFleetPaint.getJobText(self)
    end
    return superFunc(self, farmId, attacherVehicle)
end

function VehicleFleetPaint:getIsInUse(superFunc, connection)
    return self.fleetJob ~= nil or superFunc(self, connection)
end

for _, name in ipairs({ "getIsEnterable", "getCanBeReset", "getCanBeSold", "getCanBePickedUp", "getCanStartAIVehicle" }) do
    VehicleFleetPaint[name] = function(self, superFunc, ...)
        if self.fleetJob ~= nil then
            return false
        end
        return superFunc(self, ...)
    end
end

local function loadColours(xmlFile, key)
    local colours = {}
    for _, part in ipairs(VehicleFleetPaint.PARTS) do
        colours[part] = xmlFile:getValue(key .. "#" .. part, nil, true)
    end
    return colours
end

local function saveColours(xmlFile, key, colours)
    for _, part in ipairs(VehicleFleetPaint.PARTS) do
        local c = colours[part]
        if c ~= nil then
            xmlFile:setValue(key .. "#" .. part, c[1], c[2], c[3])
        end
    end
end

-- After the game has given the machine its shop colours.
function VehicleFleetPaint:onLoadEnd(savegame)
    if savegame == nil then
        return
    end
    local key = savegame.key .. "." .. VehicleFleetPaint.SAVE_KEY
    local colours = loadColours(savegame.xmlFile, key)
    if next(colours) ~= nil then
        self:setFleetPaint(colours)
    end
    local hours = savegame.xmlFile:getValue(key .. ".job#hours")
    if hours ~= nil then
        self:setFleetJob(math.clamp(hours, 0, VehicleFleetPaint.HOURS), loadColours(savegame.xmlFile, key .. ".job"))
    end
end

function VehicleFleetPaint:saveToXMLFile(xmlFile, key, usedModNames)
    if self.fleetPaint ~= nil then
        saveColours(xmlFile, key, self.fleetPaint)
    end
    if self.fleetJob ~= nil then
        xmlFile:setValue(key .. ".job#hours", self:getFleetJobHours())
        saveColours(xmlFile, key .. ".job", self.fleetJob.colours)
    end
end

function VehicleFleetPaint.writeColours(streamId, colours)
    if streamWriteBool(streamId, colours ~= nil) then
        for _, part in ipairs(VehicleFleetPaint.PARTS) do
            if streamWriteBool(streamId, colours[part] ~= nil) then
                for i = 1, 3 do
                    streamWriteFloat32(streamId, colours[part][i])
                end
            end
        end
    end
end

function VehicleFleetPaint.readColours(streamId)
    if not streamReadBool(streamId) then
        return nil
    end
    local colours = {}
    for _, part in ipairs(VehicleFleetPaint.PARTS) do
        if streamReadBool(streamId) then
            colours[part] = {}
            for i = 1, 3 do
                colours[part][i] = math.clamp(streamReadFloat32(streamId), 0, 1)
            end
        end
    end
    return colours
end

function VehicleFleetPaint:onWriteStream(streamId, connection)
    VehicleFleetPaint.writeColours(streamId, self.fleetPaint)
    if streamWriteBool(streamId, self.fleetJob ~= nil) then
        streamWriteFloat32(streamId, self:getFleetJobHours())
        VehicleFleetPaint.writeColours(streamId, self.fleetJob.colours)
    end
end

function VehicleFleetPaint:onReadStream(streamId, connection)
    local colours = VehicleFleetPaint.readColours(streamId)
    if colours ~= nil or self.fleetPaint ~= nil then
        self:setFleetPaint(colours)
    end
    if streamReadBool(streamId) then
        local hours = streamReadFloat32(streamId)
        self:setFleetJob(hours, VehicleFleetPaint.readColours(streamId))
    else
        self:setFleetJob(nil)
    end
end
