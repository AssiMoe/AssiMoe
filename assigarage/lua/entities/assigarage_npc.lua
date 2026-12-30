AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "AssiGarage NPC"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Kind")
    self:NetworkVar("String", 1, "Category")
end

if SERVER then
    function ENT:Initialize()
        self:SetModel(self.AG_Model or "models/Humans/Group01/male_02.mdl")
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(Vector(-16, -16, 0), Vector(16, 16, 72))
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
        local sequence = self:LookupSequence("idle_all_01")
        if sequence <= 0 then sequence = self:LookupSequence("idle_subtle") end
        self:ResetSequence(math.max(sequence, 0))
    end

    function ENT:Use(ply)
        if IsValid(ply) and ply:IsPlayer() then AssiGarage.Open(ply, self) end
    end

    function ENT:Think()
        self:NextThink(CurTime())
        return true
    end
else
    function ENT:Draw()
        self:DrawModel()
        if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 250000 then return end
        local label = AssiGarage.L(self:GetKind() == "dealer" and "dealer" or "garage")
        if self:GetCategory() ~= "" then label = label .. " · " .. self:GetCategory() end
        cam.Start3D2D(self:GetPos() + Vector(0, 0, 82), Angle(0, EyeAngles().y - 90, 90), 0.1)
        draw.RoundedBox(0, -220, -34, 440, 68, Color(24, 24, 24, 240))
        surface.SetDrawColor(218, 41, 28)
        surface.DrawRect(-220, 30, 440, 4)
        draw.SimpleText(string.upper(label), "DermaLarge", 0, -2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end
