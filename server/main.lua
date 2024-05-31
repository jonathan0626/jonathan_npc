RegisterServerEvent('getNPCSkin')
AddEventHandler('getNPCSkin', function(identifier, npc)
    local src = source
    exports.oxmysql:fetch('SELECT skin FROM users WHERE identifier = ?', {identifier}, function(result)
        if result[1] then
            local skin = json.decode(result[1].skin)
            TriggerClientEvent('setNPCSkin', src, skin, npc)
        end
    end)
end)
