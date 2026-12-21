-- Normalize only the fields used by the renderer. Never forward a raw users row.
local function number(value, low, high, fallback)
    local n = tonumber(value)
    if n and n >= low and n <= high then return n end
    return fallback
end

local function index(value, high)
    local n = math.tointeger(value)
    if n and n >= 0 and n <= high then return n end
end

local function slots(names)
    local result = {}
    for i, name in ipairs(names) do result[name] = i - 1 end
    return result
end

local features = slots({
    'noseWidth', 'nosePeakHigh', 'nosePeakSize', 'noseBoneHigh', 'nosePeakLowering',
    'noseBoneTwist', 'eyeBrownHigh', 'eyeBrownForward', 'cheeksBoneHigh',
    'cheeksBoneWidth', 'cheeksWidth', 'eyesOpening', 'lipsThickness', 'jawBoneWidth',
    'jawBoneBackSize', 'chinBoneLowering', 'chinBoneLength', 'chinBoneSize',
    'chinHole', 'neckThickness'
})
local overlays = slots({
    'blemishes', 'beard', 'eyebrows', 'ageing', 'makeUp', 'blush', 'complexion',
    'sunDamage', 'lipstick', 'moleAndFreckles', 'chestHair', 'bodyBlemishes',
    'addBodyBlemishes'
})

local function fields(value)
    return type(value) == 'table' and value or {}
end

function DecodeNPCAppearance(raw)
    if type(raw) == 'string' then
        local ok, value = pcall(json.decode, raw)
        if not ok then return end
        raw = value
    end
    if type(raw) ~= 'table' then return end
    local model = raw.model
    if type(model) == 'string' then
        if #model == 0 or #model > 128 then return end
    elseif not math.tointeger(model) then
        return
    end

    local result = { model = model, components = {}, features = {}, overlays = {} }
    local blend = fields(raw.headBlend)
    if next(blend) then
        result.face = {
            shapefirst = index(blend.shapeFirst, 255), shapesecond = index(blend.shapeSecond, 255),
            mixpercentage = number(blend.shapeMix, 0, 1, 0)
        }
        result.skin = {
            skinfirst = index(blend.skinFirst, 255), skinsecond = index(blend.skinSecond, 255),
            mixpercentage = number(blend.skinMix, 0, 1, 0)
        }
    end
    local hair = fields(raw.hair)
    if index(hair.color, 63) then
        result.haircolor = { first = index(hair.color, 63), second = index(hair.highlight, 63) }
    end
    result.eyeColor = index(raw.eyeColor, 31)
    for _, entry in pairs(fields(raw.components)) do
        local c = fields(entry)
        local id, drawable = index(c.component_id, 11), index(c.drawable, 65535)
        if id and drawable then
            table.insert(result.components, { id, drawable, index(c.texture, 65535) or 0 })
        end
    end
    for key, value in pairs(fields(raw.faceFeatures)) do
        local id, v = features[key] or index(key, 19), number(value, -1, 1)
        if id and v then table.insert(result.features, { id, v }) end
    end
    for key, value in pairs(fields(raw.headOverlays)) do
        local id, overlay = overlays[key] or index(key, 12), fields(value)
        local style = index(overlay.style, 255)
        if id and style then
            table.insert(result.overlays, {
                id, style, number(overlay.opacity, 0, 1, 1),
                index(overlay.color, 63), index(overlay.secondColor, 63)
            })
        end
    end
    return result
end
