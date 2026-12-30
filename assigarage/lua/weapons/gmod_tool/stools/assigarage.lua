TOOL.Category = "AssiGarage"
TOOL.Name = "#tool.assigarage.name"
TOOL.ClientConVar = { mode = "garage", model = "models/Humans/Group01/male_02.mdl", category = "" }

if CLIENT then
    language.Add("tool.assigarage.name", "AssiGarage")
    language.Add("tool.assigarage.desc", "Händler, Garagen und Parkplätze setzen (nur Superadmin)")
    language.Add("tool.assigarage.0", "Links: setzen. Rechts: nächstes Objekt löschen. R: Verwaltung öffnen.")
end

local function admin(tool)
    return tool:GetOwner():IsSuperAdmin()
end

function TOOL:LeftClick(trace)
    if not admin(self) then return false end
    if CLIENT then return true end
    local mode, yaw = self:GetClientInfo("mode"), self:GetOwner():EyeAngles().y
    if mode == "spot" then
        AssiGarage.AddPoint("spots", trace.HitPos, yaw)
    elseif mode == "garage" or mode == "dealer" then
        local model = self:GetClientInfo("model")
        AssiGarage.AddPoint("npcs", trace.HitPos, yaw + 180, {
            kind = mode, model = util.IsValidModel(model) and model or nil,
            cat = mode == "dealer" and string.sub(self:GetClientInfo("category"), 1, 40) or ""
        })
    else
        return false
    end
    return true
end

function TOOL:RightClick(trace)
    if not admin(self) then return false end
    if CLIENT then return true end
    return AssiGarage.RemovePoint(trace.HitPos)
end

function TOOL:Reload()
    if not admin(self) then return false end
    if SERVER then AssiGarage.Open(self:GetOwner()) end
    return false
end

if SERVER then
    local function send(ply)
        if ply:IsSuperAdmin() then AssiGarage.Send(ply, "points", AssiGarage.Map) end
    end

    function TOOL:Think()
        if (self.NextSend or 0) > CurTime() or not admin(self) then return end
        self.NextSend = CurTime() + 1
        send(self:GetOwner())
    end
end

function TOOL.BuildCPanel(panel)
    local box = panel:ComboBox("Setzen", "assigarage_mode")
    box:AddChoice("Garage", "garage")
    box:AddChoice("Händler", "dealer")
    box:AddChoice("Parkplatz (Blickrichtung = Fahrtrichtung)", "spot")
    panel:TextEntry("NPC-Modell", "assigarage_model")
    panel:TextEntry("Händler nur für Kategorie", "assigarage_category")
    panel:Button("Verwaltung öffnen", "assigarage")
end
