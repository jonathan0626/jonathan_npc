-- Static placements and saved appearances can reference the same 32-bit model
-- through a name, a signed decimal string or an unsigned integer.
local signed, unsigned = -1667301416, 2627665880
local function exercise(sandbox, check, nameHash)
    local env, events, load = sandbox()
    local left, right = env.vector4(0, 0, 0, 0), env.vector4(120, 0, 0, 0)
    env.Config.NPCs = {
        { model = 'mp_f_freemode_01', coords = left },
        { model = tostring(signed), coords = left },
    }
    local clock, player, loaded = 0, env.vector4(60, 0, 0, 0), false
    local requests, releases, spawns, workers = 0, 0, 0, {}
    local live = {}
    function env.GetHashKey(name)
        assert(name == 'mp_f_freemode_01')
        return nameHash
    end
    function env.CreateThread(f) workers[#workers + 1] = coroutine.wrap(f) end
    env.Wait = coroutine.yield
    function env.GetGameTimer() return clock end
    function env.GetCurrentResourceName() return 'jonathan_npc' end
    function env.PlayerPedId() return 99 end
    function env.GetEntityCoords() return player end
    function env.IsModelInCdimage(hash) return hash & 0xffffffff == unsigned end
    env.IsModelAPed = env.IsModelInCdimage
    function env.RequestModel() requests = requests + 1 end
    function env.HasModelLoaded() return loaded end
    function env.SetModelAsNoLongerNeeded() releases = releases + 1 end
    function env.CreatePed(_, hash, x)
        assert(hash & 0xffffffff == unsigned and x == right.x)
        spawns = spawns + 1
        live[spawns] = true
        return spawns
    end
    function env.DoesEntityExist(id) return live[id] end
    function env.NetworkGetEntityIsNetworked() return false end
    function env.GetEntityModel() return nameHash end
    function env.DeletePed(id) live[id] = nil end
    for _, name in ipairs({
        'TriggerServerEvent', 'SetEntityAsMissionEntity', 'SetEntityInvincible', 'FreezeEntityPosition',
        'SetBlockingOfNonTemporaryEvents', 'SetEntityCollision', 'ApplyNPCAppearance',
    }) do env[name] = function() end end

    load('client/main.lua')
    env.source = 65535
    events['jonathan_npc:placements']({ {coords = right} })
    local function step()
        clock = clock + 200
        workers[1]()
    end
    step()
    events.setNPCSkin({ model = unsigned }, 1)
    step()
    player = right
    step()
    check(releases == 0, 'leaving static placements must not release a pending saved model')
    check(requests == 1, 'signed, named and unsigned forms share one in-flight request')
    loaded = true
    step()
    check(spawns == 1 and releases == 1, 'the remaining placement spawns and releases the shared model once')
    player, loaded = env.vector4(60, 0, 0, 0), false
    step()
    check(requests == 2, 'the model can be requested again on reentry')
    events.onClientResourceStop('jonathan_npc')
    events.onResourceStop('jonathan_npc')
    check(releases == 2 and not next(live), 'shutdown releases each shared request once and cleans up the saved ped')
end

return function(sandbox, check)
    exercise(sandbox, check, signed)
    exercise(sandbox, check, unsigned)
end
