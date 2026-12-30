AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Stadtwerke Absperrung"
ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Item")
end

if SERVER then
    function ENT:Initialize()
        self:SetModel(Stadtwerke.Items[self:GetItem()].model)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
    end

    function ENT:Use(ply)
        if not Stadtwerke.IsWorker(ply) then return end
        self:EmitSound("physics/metal/metal_box_impact_soft1.wav")
        self:Remove()
    end

    return
end

local glow = Material("sprites/light_glow02_add")
local orange = Color(255, 140, 0)

function ENT:Draw()
    self:DrawModel()
end

function ENT:DrawTranslucent()
    local item = Stadtwerke.Items[self:GetItem()]
    if not item or not item.light or CurTime() % 1 > 0.5 then return end

    local pos = self:LocalToWorld(Vector(0, 0, self:OBBMaxs().z))
    render.SetMaterial(glow)
    render.DrawSprite(pos, 48, 48, orange)

    local light = DynamicLight(self:EntIndex())
    if light then
        light.pos = pos
        light.r, light.g, light.b = orange.r, orange.g, orange.b
        light.brightness = 2
        light.Size = 200
        light.Decay = 1000
        light.DieTime = CurTime() + 0.2
    end
end
