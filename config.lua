Config = {}

-- The distance at which NPCs will perform their animations
Config.AnimDistance = 10
Config.TextDistance = 8

-- Local NPCs stream in near the player. The wider exit radius avoids churn.
Config.SpawnDistance = 70
Config.DespawnDistance = 90
Config.LoadTimeoutMs = 8000

Config.NPCs = {
    -- Example NPC configuration
    --[[
    {
        model = "mp_m_freemode_01",  -- Male: mp_m_freemode_01, Female: mp_f_freemode_01, Add-on peds, animals...
        coords = vector4(-461.3892517089844, 1112.4698486328125, 331.4231567382813, -90), -- x, y, z, heading (h)
        face = { shapefirst = 10, shapesecond = 0, mixpercentage = 0.5 }, -- Face details: shapefirst = father's face, shapesecond = mother's face, mixpercentage = mix ratio
        skin = { skinfirst = 0, skinsecond = 0, mixpercentage = 0.5 }, -- Skin color details: skinfirst = father's skin, skinsecond = mother's skin, mixpercentage = mix ratio
        hair = { drawableId = 0, textureId = 0, paletteId = 1 }, -- Hair details
        haircolor = { first = 10, second = 7 }, -- Hair color
        arms = { drawableId = 0, textureId = 0, paletteId = 1 }, -- Arms
        pants = { drawableId = 0, textureId = 0, paletteId = 1 }, -- Pants
        shoes = { drawableId = 0, textureId = 0, paletteId = 1 }, -- Shoes
        accs = { drawableId = 0, textureId = 0, paletteId = 1 }, -- Accessories
        jbib = { drawableId = 0, textureId = 0, paletteId = 1 }, -- Jacket/Outerwear
        animation = { dict = "amb@world_human_aa_coffee@idle_a", name = "idle_a" }, -- Animation details: dict = animation dictionary, name = animation name
        text = "Test" -- Floating text
    },
    --]]

    -- Stock models at the observatory. Start your add-on resource first
    -- to use a custom model. Previous custom-map placement:
    -- coords = vector4(1313.044677734375, 8044.58984375, 10.96996974945068, 90),
    {
        model = "a_m_m_business_01",
        coords = vector4(-461.3892517089844, 1112.4698486328125, 331.4231567382813, -90),
        animation = { dict = "amb@world_human_aa_coffee@idle_a", name = "idle_a" },
        text = "Enjoy the view!"
    },

    -- Place the dog beside the pedestrian on the same level.
    -- Previous placement: vector4(-436.92837524414, 1172.9959716797, 326.07827758789, 241.31422424316)
    {
        model = "a_c_husky",
        coords = vector4(-461.3892517089844, 1110.4698486328125, 331.4231567382813, -90),
        animation = "WORLD_DOG_SITTING_RETRIEVER"
    },
}

-- Shared files are downloaded by every player. Keep identifiers in private
-- server settings (see server/identifiers.lua). Old entries still work.
Config.NPCIdentifiers = {}
