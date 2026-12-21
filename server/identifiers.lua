-- Keep the real identifier in the server's private configuration. A plain
-- "set" is server-side. Never use "setr" or "sets" for identifiers.
local greeter = GetConvar('jonathan_npc_greeter', '')
if greeter ~= '' then
    Config.NPCIdentifiers = Config.NPCIdentifiers or {}
    table.insert(Config.NPCIdentifiers, {
        identifier = greeter,
        coords = vector4(-1040.178, -2734.136, 20.169, 162.255),
        animation = { dict = 'gestures@m@standing@casual', name = 'gesture_hello' },
        text = 'Welcome to the city'
    })
end
