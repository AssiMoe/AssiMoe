AssiGarage = AssiGarage or {}

local root = "assigarage/"

if SERVER then
    resource.AddSingleFile("resource/fonts/Barlow-Medium.ttf")
    resource.AddSingleFile("resource/fonts/BarlowCondensed-SemiBold.ttf")
end

local function add(name, realm)
    local path = root .. name
    if SERVER and realm ~= "sv" then AddCSLuaFile(path) end
    if realm == "sh" or (realm == "sv" and SERVER) or (realm == "cl" and CLIENT) then include(path) end
end

add("sh_core.lua", "sh")
add("lang/de.lua", "sh")
add("lang/en.lua", "sh")
add("sv_store.lua", "sv")
add("sv_vehicles.lua", "sv")
add("sv_net.lua", "sv")
add("cl_font.lua", "cl")
add("cl_font_display.lua", "cl")
add("cl_html.lua", "cl")
add("cl_world.lua", "cl")
add("cl_ui.lua", "cl")
