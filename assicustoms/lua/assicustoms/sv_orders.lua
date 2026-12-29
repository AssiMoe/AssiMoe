local AC = AssiCustoms

AC.Orders = AC.Orders or {}
AC.Catalogs = AC.Catalogs or {}

local CUSTOMER_DISTANCE = 600
local TUNER_DISTANCE = 120

local function sum(order, state)
    local total = 0
    for _, item in ipairs(order.items) do
        if item.state == state then total = total + item.price end
    end
    return total
end

local function findItem(order, key)
    for i, item in ipairs(order.items) do
        if item.key == key then return item, i end
    end
end

local function newItem(option, value, state)
    return { key = option.key, name = option.name, value = value, price = AC.PriceOf(option, value), state = state }
end

function AC.OrderOf(field, value)
    for _, order in pairs(AC.Orders) do
        if order[field] == value then return order end
    end
end

function AC.CatalogBlock(customer, ent)
    if not IsValid(customer) or not AC.Base(ent) or AC.Owner(ent) ~= customer then return "err_vehicle" end
    if not AC.ZoneAt(ent:GetPos()) then return "err_zone" end
    if customer:InVehicle() then return "err_exit" end
    if not AC.Near(customer, ent, CUSTOMER_DISTANCE) then return "err_customer_far" end
    if AC.OrderOf("customer", customer) or AC.OrderOf("ent", ent) then return "err_active" end
end

function AC.OpenCatalog(tuner, ent)
    if not AC.IsTuner(tuner) then return AC.Notify(tuner, "err_job", 1) end
    if not AC.Base(ent) then return AC.Notify(tuner, "err_vehicle", 1) end

    local customer = AC.Owner(ent)
    local zone = AC.ZoneAt(tuner:GetPos())
    if not zone or zone ~= AC.ZoneAt(ent:GetPos()) then return AC.Notify(tuner, "err_zone", 1) end

    local why = AC.CatalogBlock(customer, ent)
    if why then return AC.Notify(tuner, why, 1) end

    AC.Catalogs[customer] = { ent = ent, tuner = tuner:Nick() }
    AC.SendCatalog(customer)
    if customer ~= tuner then AC.Notify(tuner, "msg_catalog_sent", 0, customer:Nick()) end
end

function AC.CreateOrder(customer, picks, expected)
    local catalog = AC.Catalogs[customer]
    if not catalog then return end

    local ent = catalog.ent
    local why = AC.CatalogBlock(customer, ent)
    if why then return AC.Notify(customer, why, 1) end

    if not istable(picks) or #picks < 1 or #picks > 64 then return end

    local options = AC.Options(ent)
    local order = { id = AC.NextOrder, customer = customer, customerName = customer:Nick(), sid = customer:SteamID64(), ent = ent, name = AC.Base(ent).Name(ent), items = {} }

    for _, pick in ipairs(picks) do
        local option = istable(pick) and AC.FindOption(options, pick.k)
        if not option or not AC.ValidValue(option, pick.v) or findItem(order, option.key) then
            AC.Notify(customer, "err_option", 1)
            return AC.SendCatalog(customer)
        end
        order.items[#order.items + 1] = newItem(option, pick.v, "paid")
    end

    local total = sum(order, "paid")
    if total ~= expected then
        AC.Notify(customer, "err_price", 1)
        return AC.SendCatalog(customer)
    end
    if not AC.CanPay(customer, total) then return AC.Notify(customer, "err_money", 1) end
    if total > 0 and not AC.SetEscrow(order.id, order.sid, total) then return AC.Notify(customer, "err_database", 1) end

    AC.Pay(customer, -total)
    AC.NextOrder = AC.NextOrder + 1
    AC.Orders[order.id] = order
    AC.Catalogs[customer] = nil

    AC.Send(customer, "close", {})
    AC.Notify(customer, "msg_ordered", 0, order.id, { m = total })
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= customer and AC.IsTuner(ply) then AC.Notify(ply, "msg_new_order", 0, order.id, order.name) end
    end
    AC.Webhook("hook_new", 1862100, order, total)
    AC.PushAll()
end

local function stopInstall(order)
    if not order.busy then return end
    order.busy = nil
    timer.Remove("AssiCustoms_Install_" .. order.id)
    AC.Send({ order.tuner, order.customer }, "progress", {})
end

function AC.CloseOrder(order, title, color)
    stopInstall(order)
    AC.Orders[order.id] = nil

    local refund, earned = sum(order, "paid"), sum(order, "done")
    local customer, tuner = order.customer, order.tuner

    if refund > 0 and IsValid(customer) and AC.WalletReady(customer) and AC.SetEscrow(order.id, order.sid, 0) then
        AC.Pay(customer, refund)
        AC.Notify(customer, "msg_refund", 0, { m = refund })
    end

    if IsValid(tuner) and tuner ~= customer then
        local commission = AC.Free() and 0 or math.floor(earned * AC.Config.commission / 100)
        if commission > 0 then
            AC.Pay(tuner, commission)
            AC.Notify(tuner, "msg_commission", 0, order.id, { m = commission })
        end
    end

    if IsValid(customer) then AC.Notify(customer, title, 0, order.id) end
    if IsValid(tuner) and tuner ~= customer then AC.Notify(tuner, title, 0, order.id) end

    AC.Webhook(title, color, order, title == "msg_finished" and earned or refund)
    AC.PushAll()
end

function AC.CancelOrder(order)
    AC.CloseOrder(order, "msg_cancelled", 14821144)
end

function AC.AcceptOrder(tuner, order)
    if not AC.IsTuner(tuner) then return AC.Notify(tuner, "err_job", 1) end
    if order.tuner or AC.OrderOf("tuner", tuner) then return AC.Notify(tuner, "err_taken", 1) end

    order.tuner = tuner
    order.tunerName = tuner:Nick()
    if order.customer ~= tuner then AC.Notify(order.customer, "msg_accepted", 0, order.tunerName, order.id) end
    AC.PushAll()
end

function AC.ReleaseOrder(order)
    stopInstall(order)
    order.tuner = nil
    order.tunerName = nil
    for i = #order.items, 1, -1 do
        if order.items[i].state == "ask" then table.remove(order.items, i) end
    end
    AC.Notify(order.customer, "msg_released", 1, order.id)
    AC.PushAll()
end

local function installBlock(order)
    local tuner, ent = order.tuner, order.ent
    if not IsValid(tuner) or not tuner:Alive() or not AC.IsTuner(tuner) then return "err_job" end
    if tuner:InVehicle() then return "err_exit" end
    if not AC.ZoneAt(ent:GetPos()) then return "err_zone" end
    if not AC.Near(tuner, ent, TUNER_DISTANCE) then return "err_far" end
    if ent:GetVelocity():LengthSqr() > 400 then return "err_moving" end
end

local function finishInstall(order, item)
    stopInstall(order)

    local before = order.ent.AssiCfg and order.ent.AssiCfg[item.key]
    if not ProtectedCall(AC.Apply, order.ent, { [item.key] = item.value }) then
        if order.ent.AssiCfg then order.ent.AssiCfg[item.key] = before end
        AC.Notify(order.customer, "err_install", 1)
        if order.tuner ~= order.customer then AC.Notify(order.tuner, "err_install", 1) end
        return AC.PushAll()
    end

    item.state = "done"
    if not AC.SaveTuning(order.sid, AC.VehicleId(order.ent, order.customer), item.key, item.value) then
        AC.Notify(order.customer, "err_database", 1)
    end
    AC.SetEscrow(order.id, order.sid, sum(order, "paid"))
    AC.PushAll()
    hook.Run("AssiCustoms_PartInstalled", order.ent, order.customer, order.tuner, item.key, item.value)
end

function AC.StartInstall(tuner, order, key)
    local item = findItem(order, key)
    if order.tuner ~= tuner or order.busy or not item or item.state ~= "paid" then return end
    if AC.Owner(order.ent) ~= order.customer then return AC.CancelOrder(order) end

    local why = installBlock(order)
    if why then return AC.Notify(tuner, why, 1) end

    local duration = AC.Config.seconds
    local ends, nextAnim = CurTime() + duration, 0
    order.busy = key
    AC.Send({ tuner, order.customer }, "progress", { key = key, name = item.name, seconds = duration })

    timer.Create("AssiCustoms_Install_" .. order.id, 0.25, 0, function()
        local reason = installBlock(order)
        if reason then
            stopInstall(order)
            if IsValid(tuner) then AC.Notify(tuner, reason, 1) end
            return AC.PushAll()
        end
        if CurTime() >= ends then return finishInstall(order, item) end
        if CurTime() >= nextAnim then
            nextAnim = CurTime() + 1.2
            AC.PlayInstall(tuner, order.ent)
        end
    end)
    AC.PushAll()
end

function AC.ProposePart(tuner, order, key, value)
    if order.tuner ~= tuner or findItem(order, key) or #order.items >= 64 then return end
    if AC.Owner(order.ent) ~= order.customer then return AC.CancelOrder(order) end
    if not AC.Near(tuner, order.ent, CUSTOMER_DISTANCE) then return AC.Notify(tuner, "err_far", 1) end

    local option = AC.FindOption(AC.Options(order.ent), key)
    if not option or not AC.ValidValue(option, value) then return AC.Notify(tuner, "err_option", 1) end

    order.items[#order.items + 1] = newItem(option, value, "ask")
    AC.Notify(order.customer, "msg_proposal", 0, order.tunerName)
    AC.Push(order.customer, "order")
    AC.PushAll()
end

function AC.AnswerPart(customer, order, key, accepted)
    local item, index = findItem(order, key)
    if order.customer ~= customer or not item or item.state ~= "ask" then return end

    if accepted then
        if not AC.CanPay(customer, item.price) then return AC.Notify(customer, "err_money", 1) end
        if item.price > 0 and not AC.SetEscrow(order.id, order.sid, sum(order, "paid") + item.price) then
            return AC.Notify(customer, "err_database", 1)
        end
        AC.Pay(customer, -item.price)
        item.state = "paid"
    else
        table.remove(order.items, index)
    end
    AC.Notify(order.tuner, accepted and "msg_part_yes" or "msg_part_no", accepted and 0 or 1, order.id)
    AC.PushAll()
end

function AC.FinishOrder(tuner, order)
    if order.tuner ~= tuner then return end
    for _, item in ipairs(order.items) do
        if item.state ~= "done" then return AC.Notify(tuner, "err_open_parts", 1) end
    end
    AC.CloseOrder(order, "msg_finished", 1024822)
end

hook.Add("PlayerDisconnected", "AssiCustoms_Orders", function(ply)
    AC.Catalogs[ply] = nil
    local order = AC.OrderOf("customer", ply)
    if order then AC.CancelOrder(order) end
    order = AC.OrderOf("tuner", ply)
    if order then AC.ReleaseOrder(order) end
end)

hook.Add("EntityRemoved", "AssiCustoms_Orders", function(ent)
    for customer, catalog in pairs(AC.Catalogs) do
        if catalog.ent == ent then
            AC.Catalogs[customer] = nil
            AC.Send(customer, "close", {})
        end
    end
    local order = AC.OrderOf("ent", ent)
    if order then AC.CancelOrder(order) end
end)

hook.Add("ShutDown", "AssiCustoms_Orders", function()
    AC.Orders = {}
end)
