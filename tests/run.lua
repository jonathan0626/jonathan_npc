-- From the resource root, run: lua tests/run.lua
-- Ordinary Lua 5.4 only. No game assets, database or network connections.
local total = 0
local function check(condition, message)
    assert(condition, message)
    total = total + 1
end

local function sandbox()
    local events = {}
    local function on(name, fn) events[name] = fn end
    local env = setmetatable({
        RegisterNetEvent = on, AddEventHandler = on, Config = {},
        print = function() end,
        GetConvar = function(_, value) return value end,
        vector4 = function(x, y, z, w) return { x = x, y = y, z = z, w = w } end
    }, { __index = _G })
    return env, events, function(path) return assert(loadfile(path, 't', env))() end
end

local client, server = dofile('tests/client.lua'), dofile('tests/server.lua')
local env, _, load = sandbox()
load('config.lua')
load('server/identifiers.lua')
check(not next(env.Config.NPCIdentifiers), 'the bundled example must not require a database')
check(#env.Config.NPCs == 2, 'expected both original static placements')
local guide, dog = env.Config.NPCs[1], env.Config.NPCs[2]
local a, b = guide.coords, dog.coords
local separation = math.sqrt((a.x - b.x)^2 + (a.y - b.y)^2 + (a.z - b.z)^2)
check(guide.model == 'a_m_m_business_01' and dog.model == 'a_c_husky', 'stock models for both demo placements')
check(separation > 1 and separation < env.Config.AnimDistance, 'nearby examples have separate places in animation range')
env.GetConvar = function(key) if key == 'jonathan_npc_greeter' then return 'sample' end end
load('server/identifiers.lua')
check(env.Config.NPCIdentifiers[1].identifier == 'sample', 'server-only greeter setting')
client(sandbox, check)
dofile('tests/stream.lua')(sandbox, check)
server(sandbox, check)
print(('%d checks passed'):format(total))
