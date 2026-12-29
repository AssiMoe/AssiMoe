local AC = AssiCustoms

hook.Add("InitPostEntity", "AssiCustoms_Onx", function()
    local meta = FindMetaTable("Player")
    local setActiveCar = meta.SetActiveCar
    if not OCarDealer or not setActiveCar then return end

    function meta:SetActiveCar(car, name)
        setActiveCar(self, car, name)
        if not name or not IsValid(car) then return end
        timer.Simple(0, function()
            AC.VehicleSpawned(self, car, "onx:" .. name)
        end)
    end
end)
