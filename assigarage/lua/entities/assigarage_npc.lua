AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "AssiGarage"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.DoNotDuplicate = true

function ENT:CanProperty()
    return false
end

if SERVER then
    function ENT:Initialize()
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-16, -16, 0), Vector(16, 16, 72))
        self:SetMoveType(MOVETYPE_NONE)
        self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        self:SetUseType(SIMPLE_USE)
        local idle = self:SelectWeightedSequence(ACT_IDLE)
        if idle < 0 then idle = self:LookupSequence("idle_all_01") end
        if idle >= 0 then self:ResetSequence(idle) end
    end

    function ENT:Think()
        self:NextThink(CurTime())
        return true
    end

    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then AssiGarage.OpenPlace(ply, self.PlaceId) end
    end
else
    function ENT:Draw()
        self:DrawModel()
        AssiGarage.DrawSign(self)
    end
end
