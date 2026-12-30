TOOL.Category = "AssiGarage"
TOOL.Name = "#tool.assigarage.name"
TOOL.ClientConVar = { mode = "slot", name = "Garage" }

if CLIENT then
    local german = GetConVar("gmod_language"):GetString() == "de"
    language.Add("tool.assigarage.name", "AssiGarage")
    language.Add("tool.assigarage.desc", german and "Figuren und Ausparkplätze setzen (nur Superadmin)" or "Place characters and parking spaces (superadmin only)")
    language.Add("tool.assigarage.0", german and "Links: setzen. Rechts: Ausparkplatz löschen. R: Menü öffnen." or "Left: place. Right: remove parking space. R: open menu.")
end

function TOOL:LeftClick(trace)
    local ply = self:GetOwner()
    if not ply:IsSuperAdmin() then return false end
    if CLIENT then return true end
    if self:GetClientInfo("mode") == "place" then
        return AssiGarage.ToolPlace(ply, trace.HitPos, self:GetClientInfo("name"))
    end
    return AssiGarage.ToolSlot(ply, trace.HitPos)
end

function TOOL:RightClick(trace)
    local ply = self:GetOwner()
    if not ply:IsSuperAdmin() then return false end
    if CLIENT then return true end
    return AssiGarage.ToolRemove(ply, trace.HitPos)
end

function TOOL:Reload()
    if SERVER and self:GetOwner():IsSuperAdmin() then AssiGarage.OpenPlace(self:GetOwner()) end
    return false
end

if SERVER then
    function TOOL:Think()
        if (self.NextShow or 0) > CurTime() then return end
        self.NextShow = CurTime() + 1
        AssiGarage.ToolShow(self:GetOwner())
    end
end

function TOOL.BuildCPanel(panel)
    local german = GetConVar("gmod_language"):GetString() == "de"
    local box = panel:ComboBox(german and "Setzen" or "Place", "assigarage_mode")
    box:AddChoice(german and "Ausparkplatz (Blickrichtung = Fahrtrichtung)" or "Parking space (view = driving direction)", "slot")
    box:AddChoice(german and "Figur" or "Character", "place")
    panel:TextEntry(german and "Name der Figur" or "Character name", "assigarage_name")
end
