TOOL.Category = "Traffic"
TOOL.Name = "#tool.hl2_traffic.name"
TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" }
}

if CLIENT then
    language.Add("tool.hl2_traffic.name", "HL2 Traffic")
    language.Add("tool.hl2_traffic.desc", "Routen für KI-Verkehr anlegen")
    language.Add("tool.hl2_traffic.left", "Punkt setzen und verbinden, bestehenden Punkt auswählen oder anschließen, Auto für Traffic an- oder abwählen")
    language.Add("tool.hl2_traffic.right", "Aufnahme starten oder beenden: Strecke einfach abfahren")
    language.Add("tool.hl2_traffic.reload", "Punkt löschen")
end

function TOOL:LeftClick(trace)
    if CLIENT then return true end

    local ply = self:GetOwner()
    if not ply:IsAdmin() then return false end

    if IsValid(trace.Entity) and trace.Entity:IsVehicle() then
        concommand.Run(ply, "hl2_traffic_car", {}, "")
        return true
    end

    local last = ply:GetNWInt("hl2_traffic_last")
    local hadLast = HL2Traffic.Nodes[last] ~= nil

    if hadLast and HL2Traffic.Nearest(trace.HitPos, 60) == last then
        ply:SetNWInt("hl2_traffic_last", 0)
        return true
    end

    local id, created = HL2Traffic.Place(last, trace.HitPos, 60)
    if not id then
        ply:ChatPrint("[Traffic] Maximale Anzahl an Punkten erreicht.")
        return false
    end

    if created then HL2Traffic.Undo(ply, { id }, last) end
    ply:SetNWInt("hl2_traffic_last", (created or not hadLast) and id or 0)
    return true
end

function TOOL:RightClick()
    if CLIENT then return true end

    local ply = self:GetOwner()
    if not ply:IsAdmin() then return false end

    HL2Traffic.ToggleRecording(ply)
    return true
end

function TOOL:Reload(trace)
    if CLIENT then return true end
    if not self:GetOwner():IsAdmin() then return false end

    local id = HL2Traffic.Nearest(trace.HitPos, 100)
    if not id then return false end

    HL2Traffic.Remove({ id })
    return true
end

function TOOL.BuildCPanel(panel)
    panel:Help("Rechtsklick, einsteigen, Strecke abfahren. Zurück am Startpunkt schließt sich die Runde von selbst.")
    panel:Button("Admin-Panel öffnen", "hl2_traffic_menu")
    panel:Button("Traffic starten", "hl2_traffic_start")
    panel:Button("Traffic stoppen", "hl2_traffic_stop")
    panel:Help("Autos wählen: Reinsetzen oder ansehen, dann Button drücken. Nochmal drücken wählt es wieder ab.")
    panel:Button("Dieses Auto an-/abwählen", "hl2_traffic_car")
end
