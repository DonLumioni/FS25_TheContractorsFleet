-- The prompt in the spray booth of our workshops (The Contractors Yard). Without the Yard mod there is no booth and
-- nothing happens. The booth is there once the farm has bought it in Advanced Damage System, or always without that.
FleetBooth = {}
FleetBooth.LOOK = 500       -- ms between two looks round
FleetBooth.REACH = 2.5      -- m, how far from the booth the player gets the prompt
FleetBooth.IN_BOOTH = 1.5   -- m of a machine that must be in the booth, or half of a short one
FleetBooth.TEXT = "Spray booth: %s"

local modName = g_currentModName

local FleetBoothActivatable = {}
local FleetBoothActivatable_mt = Class(FleetBoothActivatable)

-- Pallets, big bags and the like are vehicles for the game too: only what can wear out has paint.
TypeManager.validateTypes = Utils.prependedFunction(TypeManager.validateTypes, function(typeManager)
    if typeManager.typeName ~= "vehicle" then
        return
    end
    local specName = modName .. ".fleetPaint"
    for typeName, typeEntry in pairs(typeManager.types) do
        local specs = typeEntry.specializationsByName
        if specs.wearable ~= nil and specs.pallet == nil and specs[specName] == nil then
            typeManager:addSpecialization(typeName, specName)
        end
    end
end)

-- The farm's booths that are installed.
function FleetBooth.getBooths(farmId)
    local booths = {}
    for _, placeable in ipairs(g_currentMission.placeableSystem.placeables) do
        local data = placeable.yardUpgrades
        if data ~= nil and data.upgrades ~= nil and placeable:getOwnerFarmId() == farmId then
            for _, upgrade in ipairs(data.upgrades) do
                if upgrade.id == "paintBooth" and upgrade.shown == 2 and upgrade.middle ~= nil and upgrade.size ~= nil then
                    table.insert(booths, { root = placeable.rootNode, middle = upgrade.middle, size = upgrade.size })
                end
            end
        end
    end
    return booths
end

function FleetBooth.getIsInside(booth, x, y, z, margin)
    x, y, z = worldToLocal(booth.root, x, y, z)
    local m, s = booth.middle, booth.size
    return math.abs(x - m[1]) <= s[1] / 2 + margin and math.abs(z - m[3]) <= s[3] / 2 + margin and math.abs(y - m[2]) <= s[2] / 2 + 1
end

-- How many metres of the machine's length are in the booth, and whether that is enough.
function FleetBooth.getLengthInside(booth, vehicle)
    local size = vehicle.size
    if vehicle.rootNode == nil or size == nil or size.length == nil then
        return 0, false
    end
    local count = math.max(math.ceil(size.length / 0.25), 1)
    local inside = 0
    for i = 1, count do
        local along = (size.lengthOffset or 0) + ((i - 0.5) / count - 0.5) * size.length
        local x, y, z = localToWorld(vehicle.rootNode, size.widthOffset or 0, 0, along)
        if FleetBooth.getIsInside(booth, x, y, z, 0) then
            inside = inside + size.length / count
        end
    end
    return inside, inside >= math.min(FleetBooth.IN_BOOTH, size.length / 2) - 0.001
end

local function getCanBeSprayed(vehicle, farmId)
    return vehicle.setFleetPaint ~= nil and vehicle:getOwnerFarmId() == farmId and vehicle.finishedLoading and not vehicle.isDeleted
end

-- The farm's booth a machine stands in.
function FleetBooth.getBoothOf(vehicle, farmId)
    if getCanBeSprayed(vehicle, farmId) then
        for _, booth in ipairs(FleetBooth.getBooths(farmId)) do
            local _, isIn = FleetBooth.getLengthInside(booth, vehicle)
            if isIn then
                return booth
            end
        end
    end
    return nil
end

-- The machine being sprayed in a booth.
function FleetBooth.getJobIn(booth, farmId)
    for _, vehicle in ipairs(g_currentMission.vehicleSystem.vehicles) do
        if vehicle.fleetJob ~= nil and getCanBeSprayed(vehicle, farmId) then
            local _, isIn = FleetBooth.getLengthInside(booth, vehicle)
            if isIn then
                return vehicle
            end
        end
    end
    return nil
end

-- What has to be done before a machine can be left in the booth, nil when nothing.
function FleetBooth.getProblem(vehicle)
    if vehicle.getAttacherVehicle ~= nil and vehicle:getAttacherVehicle() ~= nil then
        return "Unhitch it first"
    elseif vehicle.getIsControlled ~= nil and vehicle:getIsControlled() then
        return "Somebody is sitting in it"
    elseif vehicle.getIsAIActive ~= nil and vehicle:getIsAIActive() then
        return "A helper is working with it"
    end
    return nil
end

-- The one being sprayed, else the machine with most of its length in the booth: the trailer, not the tractor sticking
-- out in front.
function FleetBooth.getVehicleIn(booth, farmId)
    local best, bestLength = FleetBooth.getJobIn(booth, farmId), 0
    if best ~= nil then
        return best
    end
    for _, vehicle in ipairs(g_currentMission.vehicleSystem.vehicles) do
        if getCanBeSprayed(vehicle, farmId) then
            local length, isIn = FleetBooth.getLengthInside(booth, vehicle)
            if isIn and length > bestLength then
                best, bestLength = vehicle, length
            end
        end
    end
    return best
end

function FleetBoothActivatable.new()
    local self = setmetatable({}, FleetBoothActivatable_mt)
    self.activateText = ""
    return self
end

function FleetBoothActivatable:getIsActivatable()
    local vehicle = FleetBooth.vehicle
    if vehicle == nil or vehicle.isDeleted or g_localPlayer == nil or g_localPlayer:getIsInVehicle() then
        return false
    end
    if vehicle.fleetJob ~= nil then
        self.activateText = string.format("Spraying %s: %s left", vehicle:getFullName(), VehicleFleetPaint.formatHours(vehicle:getFleetJobHours()))
    else
        self.activateText = string.format(FleetBooth.TEXT, vehicle:getFullName())
    end
    return true
end

function FleetBoothActivatable:getDistance(x, y, z)
    local booth = FleetBooth.booth
    if booth == nil then
        return math.huge
    end
    local bx, by, bz = localToWorld(booth.root, booth.middle[1], booth.middle[2], booth.middle[3])
    return MathUtil.vector3Length(x - bx, y - by, z - bz)
end

function FleetBoothActivatable:run()
    local vehicle = FleetBooth.vehicle
    if vehicle ~= nil and vehicle.fleetJob ~= nil then
        g_currentMission:showBlinkingWarning(VehicleFleetPaint.getJobText(vehicle), 3000)
    elseif vehicle ~= nil then
        FleetPaintDialog.show(vehicle)
    end
end

function FleetBooth.setVehicle(vehicle, booth)
    local system = g_currentMission.activatableObjectsSystem
    local isNew = (vehicle ~= nil) ~= (FleetBooth.vehicle ~= nil)
    FleetBooth.vehicle, FleetBooth.booth = vehicle, booth
    if isNew then
        FleetBooth.activatable = FleetBooth.activatable or FleetBoothActivatable.new()
        if vehicle ~= nil then
            system:addActivatable(FleetBooth.activatable)
        else
            system:removeActivatable(FleetBooth.activatable)
        end
    end
end

function FleetBooth:loadMap()
    FleetBooth.vehicle, FleetBooth.booth, FleetBooth.timer = nil, nil, 0
    FleetPaintDialog.dialog = nil -- the game drops the menus of mods between two saves
end

function FleetBooth:deleteMap()
    if FleetBooth.vehicle ~= nil and g_currentMission ~= nil then
        FleetBooth.setVehicle(nil, nil)
    end
end

function FleetBooth:update(dt)
    FleetBooth.timer = (FleetBooth.timer or 0) - dt
    if FleetBooth.timer > 0 or not g_currentMission.isMissionStarted then
        return
    end
    FleetBooth.timer = FleetBooth.LOOK
    if g_server ~= nil then
        for _, vehicle in ipairs(g_currentMission.vehicleSystem.vehicles) do
            if vehicle.fleetJob ~= nil and vehicle:getFleetJobHours() <= 0 then
                FleetPaintEvent.finish(vehicle)
            end
        end
    end
    if g_localPlayer == nil or g_localPlayer.rootNode == nil then
        return -- a server without a player of its own
    end
    local vehicle, boothOf
    if not g_localPlayer:getIsInVehicle() then
        local farmId = g_currentMission:getFarmId()
        local x, y, z = getWorldTranslation(g_localPlayer.rootNode)
        for _, booth in ipairs(FleetBooth.getBooths(farmId)) do
            if vehicle == nil and FleetBooth.getIsInside(booth, x, y, z, FleetBooth.REACH) then
                vehicle, boothOf = FleetBooth.getVehicleIn(booth, farmId), booth
            end
        end
    end
    FleetBooth.setVehicle(vehicle, vehicle ~= nil and boothOf or nil)
end

addModEventListener(FleetBooth)
