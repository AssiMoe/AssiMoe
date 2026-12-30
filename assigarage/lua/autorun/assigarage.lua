AssiGarage = AssiGarage or {}

local files = { "sh_core", "sv_main", "sv_net", "cl_font", "cl_html", "cl_ui" }

if SERVER then resource.AddSingleFile("resource/fonts/Barlow-Medium.ttf") end

for _, name in ipairs(files) do
    local path = "assigarage/" .. name .. ".lua"
    local realm = string.sub(name, 1, 2)
    if SERVER and realm ~= "sv" then AddCSLuaFile(path) end
    if realm == "sh" or (realm == "sv" and SERVER) or (realm == "cl" and CLIENT) then include(path) end
end
