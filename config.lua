Config = {}

-- The distance at which NPCs will perform their animations
Config.AnimDistance = 10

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

    -- Add-On NPC example
    { 
        model = "Philips_Graves_Shadow",  --Download Link : https://www.gta5-mods.com/player/phillip-graves-cod-mwii-2022-add-on-ped
        coords = vector4(1313.044677734375, 8044.58984375, 10.96996974945068, 90), 
        face = { shapefirst = 10, shapesecond = 0, mixpercentage = 0.5 },
        hair = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        arms = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        pants = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        shoes = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        accs = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        jbib = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        animation = { dict = "amb@world_human_aa_coffee@idle_a", name = "idle_a" },
        text = "I wonder how long these supplies will last..." 
    },

    -- Animal NPC example
    { 
        model = "a_c_husky",  
        coords = vector4(-436.92837524414, 1172.9959716797, 326.07827758789, 241.31422424316), 
        face = { shapefirst = 10, shapesecond = 0, mixpercentage = 0.5 },
        hair = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        arms = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        pants = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        shoes = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        accs = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        jbib = { drawableId = 0, textureId = 0, paletteId = 1 }, 
        animation = "WORLD_DOG_SITTING_RETRIEVER",
        -- Simple format with predefined scenario animation:
        -- animation = "WORLD_DOG_SITTING_RETRIEVER"
        -- Here, the animation is specified directly as a string, representing a predefined scenario.
        text = "" 
    },
}

Config.NPCIdentifiers = {
    -- Example NPC identifier
    -- This configuration allows users to fetch the appearance of specific players based on their identifier.
    { 
        identifier = "char:3e898a7b7f252cd79efb711107d605b4dfd59b8b",
        coords = vector4(-1040.1776123047, -2734.1357421875, 20.169269561768, 162.25454711914),
        animation = { dict = "gestures@m@standing@casual", name = "gesture_hello" },    
        text = "Welcome to the city"
    },
}
