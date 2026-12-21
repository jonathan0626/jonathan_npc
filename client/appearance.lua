local pieces = { hair = 2, arms = 3, pants = 4, shoes = 6, accs = 8, jbib = 11 }
local colorTypes = { [1] = 1, [2] = 1, [4] = 2, [5] = 2, [8] = 2, [10] = 1 }
local male = GetHashKey('mp_m_freemode_01') & 0xffffffff
local female = GetHashKey('mp_f_freemode_01') & 0xffffffff

local function component(ped, slot, drawable, texture, palette)
    if not drawable then return end
    if IsPedComponentVariationValid(ped, slot, drawable, texture or 0) then
        SetPedComponentVariation(ped, slot, drawable, texture or 0, palette or 0)
    end
end

function ApplyNPCAppearance(ped, model, look)
    local face, skin = look.face or {}, look.skin or {}
    local unsigned = model & 0xffffffff
    if (look.skin or look.face) and (unsigned == male or unsigned == female or look.skin) then
        SetPedHeadBlendData(ped, face.shapefirst or 0, face.shapesecond or 0, 0,
            skin.skinfirst or 0, skin.skinsecond or 0, 0, face.mixpercentage or 0.0,
            skin.mixpercentage or 0.0, 0.0, false)
    end
    for key, slot in pairs(pieces) do
        local c = look[key]
        if c then component(ped, slot, c.drawableId, c.textureId, c.paletteId) end
    end
    for _, c in ipairs(look.components or {}) do component(ped, c[1], c[2], c[3]) end
    local hair = look.haircolor
    if hair then SetPedHairColor(ped, hair.first or 0, hair.second or hair.first or 0) end
    if look.eyeColor then SetPedEyeColor(ped, look.eyeColor) end
    for _, feature in ipairs(look.features or {}) do
        SetPedFaceFeature(ped, feature[1], feature[2])
    end
    for _, overlay in ipairs(look.overlays or {}) do
        local id, style, opacity, color, secondary = table.unpack(overlay, 1, 5)
        SetPedHeadOverlay(ped, id, style, opacity)
        if colorTypes[id] and color then
            SetPedHeadOverlayColor(ped, id, colorTypes[id], color, secondary or color)
        end
    end
end
