-- To the server: somebody wants a machine in the booth sprayed; no colours means its own colours back.
-- From the server: a job has started or is done, with the machine's colours as they are now.
FleetPaintEvent = {}
local FleetPaintEvent_mt = Class(FleetPaintEvent, Event)
InitEventClass(FleetPaintEvent, "FleetPaintEvent")

function FleetPaintEvent.emptyNew()
    return Event.new(FleetPaintEvent_mt)
end

function FleetPaintEvent.new(vehicle, colours)
    local self = FleetPaintEvent.emptyNew()
    self.vehicle, self.colours = vehicle, colours
    return self
end

function FleetPaintEvent:writeStream(streamId, connection)
    NetworkUtil.writeNodeObject(streamId, self.vehicle)
    if connection:getIsServer() then
        VehicleFleetPaint.writeColours(streamId, self.colours)
    else
        local job = self.vehicle.fleetJob
        VehicleFleetPaint.writeColours(streamId, self.vehicle.fleetPaint)
        if streamWriteBool(streamId, job ~= nil) then
            streamWriteFloat32(streamId, self.vehicle:getFleetJobHours())
            VehicleFleetPaint.writeColours(streamId, job.colours)
        end
    end
end

function FleetPaintEvent:readStream(streamId, connection)
    self.vehicle = NetworkUtil.readNodeObject(streamId)
    self.colours = VehicleFleetPaint.readColours(streamId)
    if connection:getIsServer() and streamReadBool(streamId) then
        self.hours = streamReadFloat32(streamId)
        self.jobColours = VehicleFleetPaint.readColours(streamId)
    end
    self:run(connection)
end

function FleetPaintEvent:run(connection)
    local vehicle = self.vehicle
    if vehicle == nil or vehicle.setFleetPaint == nil then
        return
    end
    if connection:getIsServer() then
        vehicle:setFleetPaint(self.colours)
        vehicle:setFleetJob(self.hours, self.jobColours)
        FleetPaintEvent.tell(vehicle)
        return
    end
    local player = g_currentMission.playerSystem:getPlayerByConnection(connection)
    if player ~= nil then
        FleetPaintEvent.start(vehicle, self.colours, player.farmId)
    end
end

-- A message to the players of the machine's farm.
function FleetPaintEvent.tell(vehicle)
    if g_localPlayer == nil or vehicle:getOwnerFarmId() ~= g_currentMission:getFarmId() then
        return
    end
    if vehicle.fleetJob ~= nil then
        g_currentMission:addIngameNotification(FSBaseMission.INGAME_NOTIFICATION_INFO, string.format("%s is in the spray booth and out of use for %s", vehicle:getFullName(), VehicleFleetPaint.formatHours(vehicle:getFleetJobHours())))
    else
        g_currentMission:addIngameNotification(FSBaseMission.INGAME_NOTIFICATION_OK, string.format("%s has been sprayed and is ready to collect", vehicle:getFullName()))
    end
end

-- Only on the server.
function FleetPaintEvent.start(vehicle, colours, farmId)
    local booth = FleetBooth.getBoothOf(vehicle, farmId)
    if booth == nil or FleetBooth.getProblem(vehicle) ~= nil or FleetBooth.getJobIn(booth, farmId) ~= nil then
        return
    end
    vehicle:setFleetJob(VehicleFleetPaint.HOURS, colours)
    g_server:broadcastEvent(FleetPaintEvent.new(vehicle), false, nil, vehicle)
    FleetPaintEvent.tell(vehicle)
end

-- Only on the server, when the hours are up.
function FleetPaintEvent.finish(vehicle)
    vehicle:setFleetPaint(vehicle.fleetJob.colours)
    vehicle:setFleetJob(nil)
    if vehicle.fleetPaint ~= nil then
        FleetPaint.report(vehicle, vehicle.fleetPaintSlots)
    end
    g_server:broadcastEvent(FleetPaintEvent.new(vehicle), false, nil, vehicle)
    FleetPaintEvent.tell(vehicle)
end

function FleetPaintEvent.request(vehicle, colours)
    if g_server ~= nil then
        FleetPaintEvent.start(vehicle, colours, g_currentMission:getFarmId())
    else
        g_client:getServerConnection():sendEvent(FleetPaintEvent.new(vehicle, colours))
    end
end
