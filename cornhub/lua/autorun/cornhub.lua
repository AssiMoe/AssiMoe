CornHub = CornHub or {}
CornHub.Lang = {}

local languages = file.Find("cornhub/lang/*.lua", "LUA")

if SERVER then
    AddCSLuaFile("cornhub/config.lua")
    AddCSLuaFile("cornhub/cl_main.lua")
    AddCSLuaFile("cornhub/ui/css.lua")
    AddCSLuaFile("cornhub/ui/js.lua")
    AddCSLuaFile("cornhub/ui/html.lua")

    for _, name in ipairs(languages) do
        AddCSLuaFile("cornhub/lang/" .. name)
    end

    include("cornhub/config.lua")
    include("cornhub/sv_main.lua")
else
    for _, name in ipairs(languages) do
        CornHub.Lang[string.StripExtension(name)] = include("cornhub/lang/" .. name)
    end

    include("cornhub/config.lua")
    include("cornhub/cl_main.lua")
end
