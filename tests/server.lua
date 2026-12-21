return function(sandbox, check)
    local env, events, load = sandbox()
    local now, replies, queries, timers = 0, {}, {}, {}
    local shared = { unknown = 'private', model = 'mp_m_freemode_01',
        components = {{ component_id = 2, drawable = 4, texture = 1 }, { component_id = 20 }},
        faceFeatures = { noseWidth = 0.25, bad = 0.6 },
        headOverlays = { beard = { style = 1, opacity = 0.8, color = 3 } },
        headBlend = { shapeMix = 0.6, skinMix = 0.2 } }
    env.Config.NPCIdentifiers = {
        { identifier = 'demo-key', coords = env.vector4(1, 2, 3, 4) },
        { identifier = 'demo-key', coords = env.vector4(5, 6, 7, 8) }
    }
    function env.GetGameTimer() return now end
    function env.GetResourceState() return 'started' end
    function env.SetTimeout(_, fn) timers[#timers + 1] = fn end
    function env.TriggerClientEvent(...) replies[#replies + 1] = {...} end
    env.exports = { oxmysql = {} }
    function env.exports.oxmysql:scalar(sql, params, callback)
        check(sql:find('identifier = ?', 1, true) and params[1] == 'demo-key', 'server binds configured identifier')
        queries[#queries + 1] = callback
    end
    env.json = { decode = function(raw)
        if raw ~= 'valid' then error('malformed appearance') end
        return shared
    end }
    load('server/appearance.lua')
    load('server/main.lua')

    env.source = 1
    events['jonathan_npc:catalog']()
    local placements = replies[1][3]
    check(#placements == 2 and not placements[1].identifier, 'catalog omits private identifiers')
    local request = events.getNPCSkin
    request('unknown')
    request({identifier = 'demo-key'})
    request(0)
    request(3)
    check(#queries == 0, 'only configured numeric slots are accepted')
    request(1)
    request(1)
    request(2)
    env.source = 2
    request(2)
    events.playerDropped()
    check(#queries == 1, 'one in-flight lookup per distinct identifier')
    queries[1]('valid')
    check(#replies == 3 and replies[2][2] == 1 and replies[3][2] == 1, 'no duplicate or disconnected recipients')
    local skin = replies[2][3]
    check(not skin.unknown and skin.model == shared.model, 'only renderer fields are shared')
    check(#skin.components == 1 and skin.components[1][1] == 2, 'components validated')
    check(#skin.features == 1 and skin.features[1][1] == 0, 'feature names become native indices')
    check(skin.overlays[1][1] == 1 and skin.overlays[1][4] == 3, 'overlay fields preserved')
    check(skin.face.mixpercentage == 0.6 and skin.skin.mixpercentage == 0.2, 'mix axes preserved')
    timers[1]()
    request(1)
    check(#queries == 1 and #replies == 4 and replies[4][3], 'successful appearance cached')
    for _ = 1, 25 do request(1) end
    check(#replies == 19, 'per-player rate limit')
    now = 300001
    request(1)
    queries[2]('broken')
    check(replies[#replies][3] == false, 'bad JSON is unavailable, not an exception')
    request(1)
    check(#queries == 2, 'failed lookups are cached briefly')
    now = now + 30001
    request(2)
    timers[3]()
    local sent = #replies
    queries[3]('valid')
    check(#replies == sent and not replies[sent][3], 'late query result discarded after timeout')
    now = now + 30001
    env.GetResourceState = function() return 'missing' end
    request(2)
    check(#queries == 3 and #replies == sent + 1 and not replies[sent+1][3], 'missing database fails gracefully')
end
