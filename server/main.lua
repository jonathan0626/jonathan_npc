-- The client knows only placement slots. Resolve identifiers exclusively here.
local catalog, identifiers = {}, {}
for _, npc in pairs(Config.NPCIdentifiers or {}) do
    if type(npc) == 'table' and type(npc.identifier) == 'string' and npc.identifier ~= '' and npc.coords then
        local slot = #catalog + 1
        identifiers[slot] = npc.identifier
        catalog[slot] = { coords = npc.coords, animation = npc.animation, text = npc.text }
    end
end

local limits, cache, pending = {}, {}, {}
local function allow(src)
    local now, entry = GetGameTimer(), limits[src]
    if not entry or now - entry.start >= 1000 or now < entry.start then
        entry = { start = now, count = 0 }
        limits[src] = entry
    end
    entry.count = entry.count + 1
    return entry.count <= 16
end

RegisterNetEvent('jonathan_npc:catalog', function()
    if allow(source) then
        TriggerClientEvent('jonathan_npc:placements', source, catalog)
    end
end)

local function send(src, slot, appearance)
    TriggerClientEvent('setNPCSkin', src, appearance or false, slot)
end

local function lookup(identifier, listeners)
    local function finish(value)
        -- A late callback cannot replace a newer lookup or answer it twice.
        if pending[identifier] ~= listeners then return end
        pending[identifier] = nil
        local appearance = DecodeNPCAppearance(value)
        cache[identifier] = {
            appearance = appearance,
            start = GetGameTimer(),
            ttl = appearance and 300000 or 30000
        }
        for src, slots in pairs(listeners) do
            for slot in pairs(slots) do send(src, slot, appearance) end
        end
    end

    if GetResourceState('oxmysql') ~= 'started' then
        print('[jonathan_npc] Start oxmysql before enabling saved appearances.')
        finish(nil)
        return
    end

    SetTimeout(10000, function() finish(nil) end)
    local ok = pcall(function()
        exports.oxmysql:scalar('SELECT skin FROM users WHERE identifier = ? LIMIT 1',
            { identifier }, finish)
    end)
    if not ok then finish(nil) end
end

RegisterNetEvent('getNPCSkin', function(slot)
    local src = source
    if not allow(src) or type(slot) ~= 'number' or not identifiers[slot] then return end
    local key = identifiers[slot]
    local hit = cache[key]
    if hit then
        local age = GetGameTimer() - hit.start
        if age >= 0 and age < hit.ttl then
            send(src, slot, hit.appearance)
            return
        end
    end

    -- Multiple players and placements using the same look share a single query.
    local active = pending[key]
    local listeners = active or {}
    listeners[src] = listeners[src] or {}
    listeners[src][slot] = true
    if not active then
        pending[key] = listeners
        lookup(key, listeners)
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    limits[src] = nil
    for _, listeners in pairs(pending) do listeners[src] = nil end
end)
