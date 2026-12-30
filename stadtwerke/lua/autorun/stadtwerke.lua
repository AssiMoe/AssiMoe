Stadtwerke = Stadtwerke or {}

if SERVER then
    AddCSLuaFile("stadtwerke/config.lua")
    AddCSLuaFile("stadtwerke/sh_main.lua")
    AddCSLuaFile("stadtwerke/cl_html.lua")
    AddCSLuaFile("stadtwerke/cl_main.lua")
end

include("stadtwerke/config.lua")
include("stadtwerke/sh_main.lua")

if SERVER then
    include("stadtwerke/sv_main.lua")
else
    include("stadtwerke/cl_html.lua")
    include("stadtwerke/cl_main.lua")
end
