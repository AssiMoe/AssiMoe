local config = Stadtwerke.Config
local REACH = 90
local MARGIN = 20

Stadtwerke.Items = {}
for _, item in ipairs(config.Items) do
    Stadtwerke.Items[item.id] = item
end

hook.Add("loadCustomDarkRPItems", "Stadtwerke", function()
    TEAM_STADTWERKE = DarkRP.createJob(config.Job.name, config.Job)
    if config.Vehicle then
        config.Vehicle.allowed = { TEAM_STADTWERKE }
        DarkRP.createVehicle(config.Vehicle)
    end
end)

function Stadtwerke.IsWorker(ply)
    return IsValid(ply) and ply:IsPlayer() and TEAM_STADTWERKE ~= nil and ply:Team() == TEAM_STADTWERKE
end

local function owner(car)
    local ply = car:getDoorOwner()
    if IsValid(ply) or not car.CPPIGetOwner then return ply end
    ply = car:CPPIGetOwner()
    return isentity(ply) and ply or nil
end

function Stadtwerke.Trunk(ply, ent)
    if not Stadtwerke.IsWorker(ply) or ply:InVehicle() or not IsValid(ent) then return end
    while IsValid(ent:GetParent()) do
        ent = ent:GetParent()
    end

    local class = ent:GetClass()
    local simfphys = class == "gmod_sent_vehicle_fphysics_base"
    local alongX = ent.IsGlideVehicle or ent.LVS
    if class == "prop_vehicle_prisoner_pod" or not (ent:IsVehicle() or alongX or simfphys) then return end
    if not Stadtwerke.IsWorker(owner(ent)) then return end

    local pos, mins, maxs = ent:WorldToLocal(ply:GetPos()), ent:OBBMins(), ent:OBBMaxs()
    if simfphys then alongX = maxs.x - mins.x > maxs.y - mins.y end
    local axis, side = alongX and "x" or "y", alongX and "y" or "x"
    if pos[side] < mins[side] - MARGIN or pos[side] > maxs[side] + MARGIN then return end

    local back = mins[axis] - pos[axis]
    -- simfphys-Modelle zeigen je nach Fahrzeug in beide Richtungen, dort zählen beide Enden
    if simfphys then back = math.max(back, pos[axis] - maxs[axis]) end
    if back > -MARGIN and back < REACH then return ent end
end

function Stadtwerke.Place(ent, pos, yaw)
    local mins, maxs = ent:GetModelBounds()
    ent:SetAngles(Angle(0, maxs.x - mins.x > maxs.y - mins.y and yaw + 90 or yaw, 0))
    ent:SetPos(pos - Vector(0, 0, mins.z))
end
