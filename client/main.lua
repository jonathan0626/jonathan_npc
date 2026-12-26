local roster, bySlot, labels = {}, {}, {}
local function distance(value, default)
    return math.max(0, tonumber(value) or default)
end

local animRange = distance(Config.AnimDistance, 10)
local textRange = distance(Config.TextDistance, 8)
local spawnRange = math.max(distance(Config.SpawnDistance, 70), animRange, textRange)
local exitRange = math.max(distance(Config.DespawnDistance, 90), spawnRange)
local spawnSq, exitSq = spawnRange * spawnRange, exitRange * exitRange
local animSq, textSq = animRange * animRange, textRange * textRange
local timeout = math.max(250, tonumber(Config.LoadTimeoutMs) or 8000)

local function elapsed(now, previous)
    return (now - previous) & 0xffffffff
end

local function hash(model)
    -- The streaming pool must count every spelling of a model under one key.
    if type(model) == 'string' and not model:match('^%s*[+-]?%d+%s*$') then
        if not model:find('%S') then return end
        model = GetHashKey(model)
    end
    local value = math.tointeger(model)
    if not value or value < -0x80000000 or value > 0xffffffff then return end
    if value > 0x7fffffff then return value - 0x100000000 end
    return value
end

local function add(entry, slot)
    if type(entry) ~= 'table' then return end
    local pos = entry.coords
    if type(pos) ~= 'table' and type(pos) ~= 'vector4' and type(pos) ~= 'vector3' then return end
    if type(pos.x) ~= 'number' or type(pos.y) ~= 'number' or type(pos.z) ~= 'number' then return end
    local npc = { pos = pos, slot = slot, animation = entry.animation }
    if type(entry.text) == 'string' and entry.text ~= '' then npc.text = entry.text end
    if slot then
        bySlot[slot] = npc
    else
        npc.look, npc.model = entry, hash(entry.model)
        if not npc.model then return end
    end
    roster[#roster + 1] = npc
end

for _, entry in pairs(Config.NPCs or {}) do add(entry) end

RegisterNetEvent('jonathan_npc:placements', function(entries)
    if source ~= 65535 then return end
    for slot, entry in ipairs(entries) do
        if not bySlot[slot] then add(entry, slot) end
    end
end)

RegisterNetEvent('setNPCSkin', function(look, slot)
    local npc = bySlot[slot]
    if source ~= 65535 or not npc or not npc.requested then return end
    npc.requested = nil
    local model = look and hash(look.model)
    if model then
        npc.model, npc.look, npc.received = model, look, GetGameTimer()
    else
        npc.failed = GetGameTimer()
    end
end)

-- One active asset per NPC. Shared loads are released by the last consumer.
local models = { refs = {}, request = RequestModel, loaded = HasModelLoaded, release = SetModelAsNoLongerNeeded }
local dicts = { refs = {}, request = RequestAnimDict, loaded = HasAnimDictLoaded, release = RemoveAnimDict }

local function release(npc)
    local pool, key = npc.pool, npc.asset
    if not pool then return end
    local count = pool.refs[key] - 1
    if count == 0 then
        pool.release(key)
        pool.refs[key] = nil
    else
        pool.refs[key] = count
    end
    npc.pool, npc.asset, npc.started = nil, nil, nil
end

local function ready(npc, pool, key, now)
    if not npc.pool then
        local count = pool.refs[key] or 0
        if count == 0 then pool.request(key) end
        pool.refs[key] = count + 1
        npc.pool, npc.asset, npc.started = pool, key, now
    end
    if pool.loaded(key) then return true end
    if elapsed(now, npc.started) >= timeout then
        release(npc)
        npc.failed = now
        print(('[jonathan_npc] Timed out loading %s'):format(key))
    end
    return false
end

-- Entity handles can be recycled while the proximity worker sleeps.
local function ownsPed(npc)
    local ped = npc.ped
    return ped and DoesEntityExist(ped) and not NetworkGetEntityIsNetworked(ped)
        and (GetEntityModel(ped) & 0xffffffff) == (npc.model & 0xffffffff)
end

local function remove(npc)
    release(npc)
    if ownsPed(npc) then DeletePed(npc.ped) end
    npc.ped, npc.playing, npc.wave = nil, nil, nil
end

local lastLookup
local function spawn(npc, now)
    if npc.slot and not npc.pool and (not npc.look or elapsed(now, npc.received) >= 300000) then
        if npc.requested and elapsed(now, npc.requested) < 15000 then return end
        if lastLookup and elapsed(now, lastLookup) < 100 then return end
        lastLookup, npc.requested = now, now
        TriggerServerEvent('getNPCSkin', npc.slot)
        return
    end

    local model, pos = npc.model, npc.pos
    if not npc.pool and not (IsModelInCdimage(model) and IsModelAPed(model)) then
        if not npc.warned then
            print(('[jonathan_npc] Missing ped model %s. Check resource order.'):format(npc.look.model))
            npc.warned = true
        end
        npc.failed = now
        return
    end
    if not ready(npc, models, model, now) then return end
    local ped = CreatePed(4, model, pos.x, pos.y, pos.z - 1.0, pos.w or 0.0, false, true)
    release(npc)
    if not ped or ped == 0 or not DoesEntityExist(ped) then
        npc.failed = now
        return
    end
    npc.ped = ped
    SetEntityAsMissionEntity(ped, true, true)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityCollision(ped, false, false)
    ApplyNPCAppearance(ped, model, npc.look)
end

local function animate(npc, nearby, now)
    local anim, ped = npc.animation, npc.ped
    if not nearby then
        if npc.playing then ClearPedTasks(ped) end
        npc.playing = nil
        release(npc)
        return
    end
    if npc.wave and elapsed(now, npc.wave) >= 1000 then npc.playing = nil end
    if npc.playing or not anim or npc.failed then return end
    if type(anim) == 'string' then
        if anim ~= '' then
            TaskStartScenarioInPlace(ped, anim, 0, true)
            npc.playing = true
        end
        return
    end
    if type(anim) ~= 'table' or type(anim.dict) ~= 'string' or type(anim.name) ~= 'string' then return end
    local wave = anim.dict == 'gestures@m@standing@casual' and anim.name == 'gesture_hello'
    if wave and npc.wave and elapsed(now, npc.wave) < 11000 then return end
    if not npc.pool and not DoesAnimDictExist(anim.dict) then
        npc.failed = now
        return
    end
    if not ready(npc, dicts, anim.dict, now) then return end
    TaskPlayAnim(ped, anim.dict, anim.name, 8.0, -8.0, wave and 1000 or -1, wave and 0 or 1, 0.0, false, false, false)
    npc.playing = true
    if wave then npc.wave = now end
end

local function update(npc, d2, now)
    if d2 > exitSq then
        if npc.ped or npc.pool then remove(npc) end
        return
    end
    if npc.ped and not ownsPed(npc) then
        npc.ped = nil
        remove(npc)
    end
    if npc.failed and elapsed(now, npc.failed) >= 30000 then npc.failed = nil end
    if not npc.ped and d2 <= spawnSq and not npc.failed then spawn(npc, now) end
    if not npc.ped then
        if d2 > spawnSq then release(npc) end
        return
    end
    animate(npc, d2 < animSq, now)
    if npc.text and d2 < textSq then labels[#labels + 1] = npc end
end

-- Keep native calls off the frame path except when drawing visible labels.
CreateThread(function()
    TriggerServerEvent('jonathan_npc:catalog')
    while true do
        local delay = 750
        local now = GetGameTimer()
        local player = GetEntityCoords(PlayerPedId())
        for i = #labels, 1, -1 do labels[i] = nil end
        for _, npc in ipairs(roster) do
            local p = npc.pos
            local x, y, z = p.x - player.x, p.y - player.y, p.z - player.z
            local d2 = x*x + y*y + z*z
            update(npc, d2, now)
            if d2 <= exitSq then delay = 200 end
        end
        Wait(delay)
    end
end)

function DrawText3D(x, y, z, text)
    local visible, sx, sy = World3dToScreen2d(x, y, z)
    if not visible then return end
    SetTextScale(0.4, 0.4)
    SetTextFont(0)
    SetTextProportional(true)
    SetTextColour(255, 255, 255, 215)
    SetTextCentre(true)
    SetTextEntry('STRING')
    AddTextComponentString(text)
    DrawText(sx, sy)
end

CreateThread(function()
    while true do
        for _, npc in ipairs(labels) do
            local p = npc.pos
            DrawText3D(p.x, p.y, p.z + 1.0, npc.text)
        end
        Wait(#labels > 0 and 0 or 200)
    end
end)

local function cleanup(name)
    if name ~= GetCurrentResourceName() then return end
    for _, npc in ipairs(roster) do remove(npc) end
end

AddEventHandler('onResourceStop', cleanup)
AddEventHandler('onClientResourceStop', cleanup)
