AddCSLuaFile()

SWEP.PrintName = "CornHub"
SWEP.Category = "CornHub"
SWEP.Author = "AssiMoe"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/props_junk/garbage_takeoutcarton001a.mdl"
SWEP.UseHands = false
SWEP.Slot = 5
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType("slam")
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)

    local owner = self:GetOwner()
    if SERVER and IsValid(owner) and owner:IsPlayer() then
        CornHub.SendOpen(owner)
    end
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

if CLIENT then
    local offset = Vector(4, -2, 0)
    local rotation = Angle(180, 0, 0)

    function SWEP:ShouldDrawViewModel()
        return false
    end

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()
        local bone = IsValid(owner) and owner:LookupBone("ValveBiped.Bip01_R_Hand")
        local matrix = bone and owner:GetBoneMatrix(bone)

        if not matrix then
            self:DrawModel()
            return
        end

        if not IsValid(self.Carton) then
            self.Carton = ClientsideModel(self.WorldModel)
            if not IsValid(self.Carton) then return end
            self.Carton:SetNoDraw(true)
        end

        local pos, ang = LocalToWorld(offset, rotation, matrix:GetTranslation(), matrix:GetAngles())
        self.Carton:SetPos(pos)
        self.Carton:SetAngles(ang)
        self.Carton:SetupBones()
        self.Carton:DrawModel()
    end

    function SWEP:OnRemove()
        if IsValid(self.Carton) then self.Carton:Remove() end
    end
end
