local config = Stadtwerke.Config
local REACH = 90
local MARGIN = 20
local SIMFPHYS = "gmod_sent_vehicle_fphysics_base"

Stadtwerke.Items = {}
for _, item in ipairs(config.Items) do
    Stadtwerke.Items[item.id] = item
end

Stadtwerke.Convertible = { prop_physics = true, prop_physics_multiplayer = true, prop_dynamic = true, prop_dynamic_override = true }

-- jobs: Job-Command = true, cars: Modell = Name. Ohne Fahrzeuge zählt jedes Fahrzeug eines Stadtwerkers
Stadtwerke.Lists = { jobs = { [config.Job.command] = true }, cars = {} }

Stadtwerke.Settings = {}
local settings = {}
local function setting(id, name, target, field, min, max)
    settings[id] = { id = id, name = name, target = target, field = field, min = min, max = max, default = target[field] }
    table.insert(Stadtwerke.Settings, settings[id])
end

setting("interval", "Störung alle (Sekunden)", config, "BreakInterval", 10, 3600)
setting("broken", "Störungen gleichzeitig", config, "MaxBroken", 1, 50)
setting("claim", "Reserviert für (Sekunden)", config, "ClaimTime", 30, 3600)
setting("job.salary", "Job: Gehalt", config.Job, "salary", 0, 100000)
setting("job.max", "Job: Plätze (0 = offen)", config.Job, "max", 0, 128)
for id, kind in SortedPairs(config.Types) do
    setting(id .. ".pay", kind.name .. ": Lohn", kind, "pay", 0, 100000)
    setting(id .. ".time", kind.name .. ": Sekunden", kind, "time", 1, 120)
end
for _, item in ipairs(config.Items) do
    setting(item.id .. ".stock", item.name .. ": Stück", item, "stock", item.carry and 0 or 1, 50)
end

function Stadtwerke.Apply(values)
    local applied = {}
    for id, value in pairs(values) do
        local entry = settings[id]
        value = tonumber(value)
        if entry and value and value == math.floor(value) and value >= entry.min and value <= entry.max then
            entry.target[entry.field] = value
            applied[#applied + 1] = entry
        end
    end
    return applied
end

hook.Add("loadCustomDarkRPItems", "Stadtwerke", function()
    TEAM_STADTWERKE = DarkRP.createJob(config.Job.name, config.Job)
    if config.Vehicle then
        config.Vehicle.customCheck = Stadtwerke.IsWorker
        config.Vehicle.CustomCheckFailMsg = "Den Dienstwagen gibt es nur für die Stadtwerke."
        DarkRP.createVehicle(config.Vehicle)
    end
end)

function Stadtwerke.IsWorker(ply)
    if not RPExtraTeams or not IsValid(ply) or not ply:IsPlayer() then return false end
    local job = RPExtraTeams[ply:Team()]
    return job ~= nil and Stadtwerke.Lists.jobs[job.command] == true
end

local function owner(car)
    local ply = car:getDoorOwner()
    if IsValid(ply) or not car.CPPIGetOwner then return ply end
    ply = car:CPPIGetOwner()
    return isentity(ply) and ply or nil
end

function Stadtwerke.Vehicle(ent)
    if not IsValid(ent) then return end
    while IsValid(ent:GetParent()) do
        ent = ent:GetParent()
    end
    local class = ent:GetClass()
    if class == "prop_vehicle_prisoner_pod" then return end
    if ent:IsVehicle() or ent.IsGlideVehicle or ent.LVS or class == SIMFPHYS then return ent end
end

function Stadtwerke.Trunk(ply, ent)
    if not Stadtwerke.IsWorker(ply) or ply:InVehicle() then return end
    ent = Stadtwerke.Vehicle(ent)
    if not ent or not Stadtwerke.IsWorker(owner(ent)) then return end
    local cars = Stadtwerke.Lists.cars
    if next(cars) and not cars[string.lower(ent:GetModel())] then return end

    local simfphys = ent:GetClass() == SIMFPHYS
    local alongX = ent.IsGlideVehicle or ent.LVS
    local pos, mins, maxs = ent:WorldToLocal(ply:GetPos()), ent:OBBMins(), ent:OBBMaxs()
    if simfphys then alongX = maxs.x - mins.x > maxs.y - mins.y end
    local axis, side = alongX and "x" or "y", alongX and "y" or "x"
    if pos[side] < mins[side] - MARGIN or pos[side] > maxs[side] + MARGIN then return end

    local back = mins[axis] - pos[axis]
    -- simfphys-Modelle zeigen je nach Fahrzeug in beide Richtungen, dort zählen beide Enden
    if simfphys then back = math.max(back, pos[axis] - maxs[axis]) end
    if back > -MARGIN and back < REACH then return ent end
end

-- Längste Achse des Modells liegt im Griff, das obere Ende zeigt aus der Faust. So passt auch jedes ausgetauschte Modell
function Stadtwerke.Grip(size)
    if size.x >= size.y and size.x >= size.z then return size.x, Angle(90, 0, 0) end
    if size.y >= size.z then return size.y, Angle(180, 0, 90) end
    return size.z, Angle(180, 0, 0)
end

function Stadtwerke.Place(ent, pos, yaw)
    local mins, maxs = ent:GetModelBounds()
    ent:SetAngles(Angle(0, maxs.x - mins.x > maxs.y - mins.y and yaw + 90 or yaw, 0))
    ent:SetPos(pos - Vector(0, 0, mins.z))
end
