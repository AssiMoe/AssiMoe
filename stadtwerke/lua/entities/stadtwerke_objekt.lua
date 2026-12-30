AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Stadtwerke Objekt"
ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Kind")
    self:NetworkVar("Bool", 0, "Broken")
    self:NetworkVar("Entity", 0, "Worker")
    self:NetworkVar("Int", 0, "Number")
end

function ENT:FreeFor(ply)
    local worker = self:GetWorker()
    return not IsValid(worker) or worker == ply
end

if SERVER then
    function ENT:Initialize()
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
        else
            self:SetSolid(SOLID_BBOX)
        end
    end

    -- Marker und Auftragsliste brauchen die Objekte auf der ganzen Map
    function ENT:UpdateTransmitState()
        return TRANSMIT_ALWAYS
    end

    function ENT:Think()
        local worker = self:GetWorker()
        if worker ~= NULL and (not Stadtwerke.IsWorker(worker) or CurTime() > self.ClaimEnd) then
            self:SetWorker(NULL)
        end
        self:NextThink(CurTime() + 1)
        return true
    end

    return
end

local RANGE = 2000 * 2000
local effects = {}

function effects.spark(ent, pos)
    local data = EffectData()
    data:SetOrigin(pos)
    data:SetNormal(VectorRand())
    data:SetMagnitude(2)
    data:SetScale(1)
    data:SetRadius(4)
    util.Effect("Sparks", data)
    ent:EmitSound("ambient/energy/spark" .. math.random(6) .. ".wav", 65)
    return math.Rand(0.4, 2)
end

function effects.water(ent, pos)
    local emitter = ParticleEmitter(pos)
    for _ = 1, 5 do
        local drop = emitter:Add("effects/splash2", pos)
        if drop then
            drop:SetVelocity(VectorRand() * 50 + Vector(0, 0, 170))
            drop:SetGravity(Vector(0, 0, -450))
            drop:SetDieTime(1)
            drop:SetStartAlpha(170)
            drop:SetEndAlpha(0)
            drop:SetStartSize(3)
            drop:SetEndSize(8)
            drop:SetCollide(true)
        end
    end
    emitter:Finish()
    if (ent.NextDrip or 0) < CurTime() then
        ent.NextDrip = CurTime() + 0.8
        ent:EmitSound("ambient/water/drip" .. math.random(4) .. ".wav", 65)
    end
    return 0.08
end

function ENT:Think()
    if not self:GetBroken() or (self.NextEffect or 0) > CurTime() then return end
    local pos = self:WorldSpaceCenter()
    if pos:DistToSqr(EyePos()) > RANGE then return end
    self.NextEffect = CurTime() + effects[Stadtwerke.Config.Types[self:GetKind()].effect](self, pos)
end

function ENT:Draw()
    self:DrawModel()
end
