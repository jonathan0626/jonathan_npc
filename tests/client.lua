return function(sandbox, check)
    local env, events, load = sandbox()
    local now, point, reads = 0, { x = 500, y = 0, z = 0 }, 0
    local pos = env.vector4(0, 0, 0, 42)
    local wave = { dict = 'gestures@m@standing@casual', name = 'gesture_hello' }
    env.Config = { LoadTimeoutMs = 500, NPCs = {
        { model = 'missing', coords = pos },
        { model = 'never', coords = pos },
        { model = 'dog', coords = pos, animation = 'sit', text = '' },
        { model = 'guard', coords = pos, animation = wave, text = 'Welcome' },
        { model = '-1667301416', coords = pos, animation = { dict = 'slow', name = 'idle' } }
    } }
    local threads, live, calls, hashes = {}, {}, {}, {}
    function env.CreateThread(f) threads[#threads + 1] = coroutine.create(f) end
    env.Wait = coroutine.yield
    function env.GetGameTimer() return now end
    function env.GetCurrentResourceName() return 'jonathan_npc' end
    function env.PlayerPedId() return 99 end
    function env.GetEntityCoords() reads = reads + 1 return point end
    function env.GetHashKey(name)
        if name == 'mp_f_freemode_01' then return -1667301416 end
        if not hashes[name] then
            hashes[name] = #hashes + 1
            hashes[hashes[name]] = name
        end
        return hashes[name]
    end
    function env.IsModelInCdimage(hash) return hash ~= hashes.missing end
    function env.HasModelLoaded(hash) return hash ~= hashes.never end
    function env.HasAnimDictLoaded(dict) return dict ~= 'slow' end
    function env.DoesEntityExist(ped) return live[ped] end
    local networked, replaced
    function env.NetworkGetEntityIsNetworked(ped) return ped == networked end
    function env.GetEntityModel(ped) return ped == replaced and 999 or (ped & 0xffffffff) end
    function env.CreatePed(_, hash)
        assert(not live[hash], 'duplicate ped')
        live[hash] = true
        return hash
    end
    function env.DeletePed(ped) live[ped] = nil end
    function env.World3dToScreen2d() return true, 0.5, 0.5 end
    for _, name in ipairs({
        'DoesAnimDictExist','SetEntityAsMissionEntity','SetEntityInvincible',
        'FreezeEntityPosition','SetBlockingOfNonTemporaryEvents','SetEntityCollision',
        'RequestModel','IsModelAPed','SetModelAsNoLongerNeeded','RequestAnimDict','RemoveAnimDict',
        'TaskStartScenarioInPlace','TaskPlayAnim','ClearPedTasks','TriggerServerEvent',
        'SetTextScale','SetTextFont','SetTextProportional','SetTextColour','SetTextCentre',
        'SetTextEntry','AddTextComponentString','DrawText','SetPedHeadBlendData'
    }) do
        calls[name] = {}
        env[name] = function(...) table.insert(calls[name], {...}) return true end
    end
    load('client/appearance.lua')
    load('client/main.lua')
    local function tick(ms, worker)
        now = now + ms
        local ok, delay = coroutine.resume(threads[worker or 1])
        assert(ok, delay)
        return delay
    end

    check(#threads == 2, 'constant worker count')
    check(tick(0) == 750 and #calls.RequestModel == 0, 'no distant models')
    check(tick(0, 2) > 0 and #calls.DrawText == 0, 'no frame loop for distant labels')
    env.source = 65535
    events['jonathan_npc:placements']({ {coords = pos} })
    events['jonathan_npc:placements']({ {coords = pos} })
    tick(750)
    check(#calls.TriggerServerEvent == 1, 'no distant appearance request')
    point.x = 0
    tick(750)
    check(reads == 3 and live[hashes.guard] and live[hashes.dog], 'one position read per pass, missing models never block')
    check(live[-1667301416] and not hashes['-1667301416'], 'negative decimal model hash is not rehashed')
    check(#calls.TriggerServerEvent == 2 and calls.TriggerServerEvent[2][2] == 1, 'only a slot goes to the server')
    local look = { model = '1885233650', face = {mixpercentage = 0.6}, skin = {mixpercentage = 0.2} }
    env.source = 5
    events.setNPCSkin(look, 1)
    tick(200)
    check(#calls.SetPedHeadBlendData == 0, 'local appearance events ignored')
    env.source = 65535
    events.setNPCSkin(look, 1)
    events.setNPCSkin(look, 1)
    tick(200)
    local blend = calls.SetPedHeadBlendData[1]
    check(live[1885233650] and not hashes['1885233650'], 'saved decimal string is passed to CreatePed as a number')
    check(#calls.SetPedHeadBlendData == 1 and blend[8] == 0.6 and blend[9] == 0.2, 'one saved ped, correct blends')
    check(tick(0, 2) == 0 and #calls.DrawText == 1 and reads == 5, 'only nonempty labels draw, no extra position read')
    check(#calls.TaskStartScenarioInPlace == 1 and #calls.TaskPlayAnim == 1, 'animations start on entry')
    tick(200)
    check(#calls.SetModelAsNoLongerNeeded == 5 and #calls.RemoveAnimDict == 1, 'both failed loads released')
    tick(10000)
    check(#calls.TaskPlayAnim == 1, 'greeting cooldown')
    tick(400)
    check(#calls.TaskPlayAnim == 2, 'greeting repeats after eleven seconds')
    point.x = 80
    tick(200)
    check(live[hashes.guard] and #calls.ClearPedTasks == 2, 'hysteresis keeps peds but clears tasks')
    networked, replaced = hashes.guard, hashes.dog
    point.x = 95
    tick(200)
    check(live[networked] and live[replaced], 'moving away does not delete networked or unrelated replacements')
    live[networked], live[replaced] = nil, nil
    networked, replaced = nil, nil
    check(next(live) == nil, 'distant peds removed')
    point.x = 0
    tick(200)
    check(live[hashes.guard] and #calls.TriggerServerEvent == 2, 'return reuses saved appearance')
    events.onClientResourceStop('other')
    check(live[hashes.guard], 'unrelated resource ignored')
    networked = hashes.dog
    events.onResourceStop('jonathan_npc')
    check(live[networked], 'resource stop leaves a reused handle untouched')
    live[networked] = nil
    check(next(live) == nil, 'stop removes all peds')
    events.onClientResourceStop('jonathan_npc')
    check(#calls.RemoveAnimDict == 3, 'each animation dictionary released exactly once')
    local count = #calls.SetPedHeadBlendData
    env.ApplyNPCAppearance(1, 2627665880, { face = { shapefirst = 11 } })
    check(#calls.SetPedHeadBlendData == count + 1, 'unsigned female hash matches signed freemode hash')
end
