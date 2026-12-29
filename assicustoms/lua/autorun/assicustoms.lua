AssiCustoms = AssiCustoms or {}

local root = "assicustoms/"

if SERVER then resource.AddSingleFile("resource/fonts/Barlow-Medium.ttf") end

local function add(path, realm)
    if SERVER and realm ~= "sv" then AddCSLuaFile(path) end
    if realm == "sh" or (realm == "sv" and SERVER) or (realm == "cl" and CLIENT) then include(path) end
end

local function addDir(dir, realm)
    local files = file.Find(root .. dir .. "/*.lua", "LUA")
    for _, name in ipairs(files or {}) do
        add(root .. dir .. "/" .. name, realm)
    end
end

add(root .. "sh_core.lua", "sh")
addDir("lang", "sh")
addDir("bases", "sh")
add(root .. "sv_store.lua", "sv")
add(root .. "sv_tuning.lua", "sv")
add(root .. "sv_orders.lua", "sv")
add(root .. "sv_net.lua", "sv")
addDir("garages", "sv")
addDir("extras", "sv")
add(root .. "cl_font.lua", "cl")
add(root .. "cl_html.lua", "cl")
add(root .. "cl_world.lua", "cl")
add(root .. "cl_ui.lua", "cl")
