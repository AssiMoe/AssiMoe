AddCSLuaFile()

SWEP.PrintName = "Stadtwerke-Werkzeug"
SWEP.Instructions = "Linksklick: reparieren oder aufstellen. Rechtsklick: Aufträge."
SWEP.Slot = 1
SWEP.SlotPos = 5
SWEP.DrawAmmo = false
SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.ViewModelFOV = 55
SWEP.UseHands = true
SWEP.WorldModel = "models/props_c17/tools_wrench01a.mdl"
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local REACH = 130

function SWEP:SetupDataTables()
    self:NetworkVar("String", 0, "Item")
    self:NetworkVar("Int", 0, "Count")
    self:NetworkVar("Float", 0, "Done")
end

function SWEP:Initialize()
    self:UpdateHold()
end

function SWEP:UpdateHold()
    local item = Stadtwerke.Items[self:GetItem()]
    local hold = not item and "normal" or item.carry and "slam" or "melee"
    if hold == self.Hold then return end
    self.Hold = hold
    self:SetHoldType(hold)
end

function SWEP:Target()
    local owner = self:GetOwner()
    local trace = owner:GetEyeTrace()
    local ent = trace.Entity
    if not IsValid(ent) or ent:GetClass() ~= "stadtwerke_objekt" or not ent:GetBroken() then return end
    if trace.HitPos:DistToSqr(owner:GetShootPos()) < REACH * REACH then return ent end
end

function SWEP:Placement()
    local owner = self:GetOwner()
    local start = owner:GetShootPos()
    local trace = util.TraceLine({ start = start, endpos = start + owner:GetAimVector() * REACH, filter = owner })
    if trace.HitWorld and trace.HitNormal.z > 0.7 then return trace.HitPos, owner:EyeAngles().y end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.5)
    if CLIENT and IsFirstTimePredicted() then Stadtwerke.Open("orders") end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.5)
    local owner = self:GetOwner()
    if CLIENT or not Stadtwerke.IsWorker(owner) then return end

    local item = Stadtwerke.Items[self:GetItem()]
    if item and item.carry then
        if not self:PutDown(item) then DarkRP.notify(owner, 1, 3, "Hier ist kein Platz.") end
        return
    end

    local target = self:Target()
    if not target then return end
    local tool = Stadtwerke.Config.Types[target:GetKind()].tool
    if not target:FreeFor(owner) then
        DarkRP.notify(owner, 1, 4, "Den Auftrag hat schon " .. target:GetWorker():Nick() .. ".")
    elseif tool ~= self:GetItem() then
        DarkRP.notify(owner, 1, 4, "Dafür brauchst du: " .. Stadtwerke.Items[tool].name)
    else
        owner:SetAnimation(PLAYER_ATTACK1)
        self:SendWeaponAnim(ACT_VM_HITCENTER)
    end
end

if SERVER then
    function SWEP:PutDown(item)
        local owner = self:GetOwner()
        local pos, yaw = self:Placement()
        if not pos then return false end

        local ent = ents.Create("stadtwerke_absperrung")
        ent:SetItem(item.id)
        ent.Worker = owner
        ent:Spawn()
        Stadtwerke.Place(ent, pos, yaw)
        for _, other in ipairs(ents.FindInBox(ent:WorldSpaceAABB())) do
            if other:IsPlayer() or other:IsVehicle() then
                ent:Remove()
                return false
            end
        end

        self:SetCount(self:GetCount() - 1)
        if self:GetCount() < 1 then self:SetItem("") end
        return true
    end

    function SWEP:Stop()
        self.Repairing = nil
        if self:GetDone() ~= 0 then self:SetDone(0) end
    end

    function SWEP:Think()
        self:UpdateHold()
        local owner = self:GetOwner()
        local target = Stadtwerke.IsWorker(owner) and owner:KeyDown(IN_ATTACK) and self:Target()
        local kind = target and Stadtwerke.Config.Types[target:GetKind()]
        if not kind or kind.tool ~= self:GetItem() or not target:FreeFor(owner) then return self:Stop() end

        if target ~= self.Repairing then
            Stadtwerke.Claim(target, owner)
            self.Repairing = target
            self:SetDone(CurTime() + kind.time)
        elseif CurTime() >= self:GetDone() then
            self:Stop()
            Stadtwerke.Repair(target, owner)
        end
    end

    function SWEP:Holster()
        self:Stop()
        return true
    end

    return
end

function SWEP:Think()
    self:UpdateHold()
end

function SWEP:PreDrawViewModel(vm)
    local item = Stadtwerke.Items[self:GetItem()]
    if not item then return true end
    if item.carry then
        Stadtwerke.DrawCarriedView(item.id, self:GetCount())
        return true
    end
    -- Nur das Brecheisen verschwindet, die Hände bleiben sichtbar
    vm:SetMaterial("engine/occlusionproxy")
end

function SWEP:PostDrawViewModel(vm)
    vm:SetMaterial("")
    local item = Stadtwerke.Items[self:GetItem()]
    if item and not item.carry then Stadtwerke.DrawInHand(item.id, vm, 0) end
end

function SWEP:DrawWorldModel()
    local owner = self:GetOwner()
    if not IsValid(owner) then return self:DrawModel() end
    self:UpdateHold()
    local item = Stadtwerke.Items[self:GetItem()]
    if not item then return end
    if item.carry then
        Stadtwerke.DrawCarried(item.id, self:GetCount(), owner)
    else
        Stadtwerke.DrawInHand(item.id, owner, 90)
    end
end

function SWEP:DrawHUD()
    Stadtwerke.DrawTool(self)
end
