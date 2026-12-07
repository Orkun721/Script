Creator = {}

local placing = false
local lastSelected = nil

---------------------------------------------------------------------
-- Yerleştirme modu
---------------------------------------------------------------------

local KEYS = {
    confirm = 38,      -- E
    cancel = 177,      -- Backspace
    cancelAlt = 25,    -- Sağ tık
    rotLeft = 241,     -- Tekerlek yukarı
    rotRight = 242,    -- Tekerlek aşağı
    sizeXUp = 175,     -- Sağ ok
    sizeXDown = 174,   -- Sol ok
    sizeYUp = 172,     -- Yukarı ok
    sizeYDown = 173,   -- Aşağı ok
    sizeZUp = 10,      -- Page Up
    sizeZDown = 11,    -- Page Down
    raise = 44,        -- Q
    lower = 20,        -- Z
    fast = 21,         -- Shift
}

local DISABLED = { 14, 15, 16, 17, 24, 25, 44, 20, 37, 99, 100, 115, 116, 140, 141, 142, 257, 261, 262, 263, 10, 11, 172, 173, 174, 175 }

local function rotate(x, y, heading)
    local rad = math.rad(heading)
    local c, s = math.cos(rad), math.sin(rad)
    return x * c - y * s, x * s + y * c
end

local function drawBox(center, size, heading, r, g, b)
    local hx, hy, hz = size.x / 2, size.y / 2, size.z / 2
    local corners = {}
    local signs = { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }
    for i, sgn in ipairs(signs) do
        local ox, oy = rotate(sgn[1] * hx, sgn[2] * hy, heading)
        corners[i] = vec3(center.x + ox, center.y + oy, center.z - hz)
        corners[i + 4] = vec3(center.x + ox, center.y + oy, center.z + hz)
    end
    for i = 1, 4 do
        local n = i % 4 + 1
        DrawLine(corners[i].x, corners[i].y, corners[i].z, corners[n].x, corners[n].y, corners[n].z, r, g, b, 255)
        DrawLine(corners[i + 4].x, corners[i + 4].y, corners[i + 4].z, corners[n + 4].x, corners[n + 4].y, corners[n + 4].z, r, g, b, 255)
        DrawLine(corners[i].x, corners[i].y, corners[i].z, corners[i + 4].x, corners[i + 4].y, corners[i + 4].z, r, g, b, 255)
    end
    -- Ön yüz yönü
    local fx, fy = rotate(0, hy + 0.25, heading)
    DrawLine(center.x, center.y, center.z, center.x + fx, center.y + fy, center.z, 255, 255, 255, 200)
end

---@param stationType string
---@param initial? { coords: table, heading: number, size: table }
---@return { coords: table, heading: number, size: table }?
function Creator.Place(stationType, initial)
    if placing then return nil end
    placing = true

    local stype = Config.StationTypes[stationType]
    local size = initial and Utils.ToVec3(initial.size) or stype.size
    local sx, sy, sz = size.x, size.y, size.z
    local heading = initial and initial.heading or GetEntityHeading(cache.ped)
    local zOffset = 0.0
    local result = nil

    lib.showTextUI(locale('placement_help', stype.label), { position = 'left-center' })

    while placing do
        Wait(0)
        for _, key in ipairs(DISABLED) do DisableControlAction(0, key, true) end

        local hit, _, endCoords = lib.raycast.cam(1 | 16, 4, 20.0)
        local step = IsDisabledControlPressed(0, KEYS.fast) and 3.0 or 1.0

        if IsDisabledControlJustPressed(0, KEYS.rotLeft) then heading = (heading + 5.0 * step) % 360 end
        if IsDisabledControlJustPressed(0, KEYS.rotRight) then heading = (heading - 5.0 * step) % 360 end
        if IsDisabledControlJustPressed(0, KEYS.sizeXUp) then sx = math.min(6.0, sx + 0.1 * step) end
        if IsDisabledControlJustPressed(0, KEYS.sizeXDown) then sx = math.max(0.3, sx - 0.1 * step) end
        if IsDisabledControlJustPressed(0, KEYS.sizeYUp) then sy = math.min(6.0, sy + 0.1 * step) end
        if IsDisabledControlJustPressed(0, KEYS.sizeYDown) then sy = math.max(0.3, sy - 0.1 * step) end
        if IsDisabledControlJustPressed(0, KEYS.sizeZUp) then sz = math.min(6.0, sz + 0.1 * step) end
        if IsDisabledControlJustPressed(0, KEYS.sizeZDown) then sz = math.max(0.3, sz - 0.1 * step) end
        if IsDisabledControlPressed(0, KEYS.raise) then zOffset = zOffset + 0.01 * step end
        if IsDisabledControlPressed(0, KEYS.lower) then zOffset = zOffset - 0.01 * step end

        if hit then
            local center = vec3(endCoords.x, endCoords.y, endCoords.z + sz / 2 + zOffset)
            drawBox(center, { x = sx, y = sy, z = sz }, heading, 255, 122, 47)

            if IsDisabledControlJustPressed(0, KEYS.confirm) then
                result = {
                    coords = { x = center.x, y = center.y, z = center.z },
                    heading = heading,
                    size = { x = sx, y = sy, z = sz },
                }
                placing = false
            end
        end

        if IsDisabledControlJustPressed(0, KEYS.cancel) or IsDisabledControlJustPressed(0, KEYS.cancelAlt) then
            placing = false
        end
    end

    lib.hideTextUI()
    return result
end

---------------------------------------------------------------------
-- Panel
---------------------------------------------------------------------

local function adminAction(action, payload)
    return lib.callback.await(EV('admin:action'), false, action, payload) or { ok = false }
end

function Creator.Open(selectedId)
    local res = adminAction('getData')
    if not res.ok then
        if res.error then Notify(res.error, 'error') end
        return
    end
    res.data.selectedId = selectedId or lastSelected
    NUI.Open('creator', res.data)
end

RegisterNetEvent(EV('client:openCreator'), function()
    Creator.Open()
end)

RegisterNUICallback('creator:action', function(body, cb)
    local res = adminAction(body.action, body.payload)
    if not res.ok and res.error then Notify(res.error, 'error') end
    cb(res)
end)

RegisterNUICallback('creator:select', function(body, cb)
    lastSelected = body.id
    cb(true)
end)

RegisterNUICallback('creator:myCoords', function(_, cb)
    local c = GetEntityCoords(cache.ped)
    cb({ x = c.x, y = c.y, z = c.z })
end)

RegisterNUICallback('creator:teleport', function(body, cb)
    cb(true)
    local c = body and body.coords
    if not c then return end
    NUI.Close()
    DoScreenFadeOut(300)
    Wait(300)
    SetEntityCoords(cache.ped, c.x + 0.0, c.y + 0.0, c.z + 0.0, false, false, false, false)
    Wait(300)
    DoScreenFadeIn(300)
end)

--- İstasyon ekle veya yeniden konumlandır
RegisterNUICallback('creator:place', function(body, cb)
    cb(true)
    local businessId, stationType, stationId = body.businessId, body.type, body.stationId
    lastSelected = businessId
    NUI.Close()

    local initial = nil
    if stationId then
        local b = ClientBusinesses[businessId]
        initial = b and GetStation(b, stationId)
    end

    local placed = Creator.Place(stationType, initial)
    if placed then
        local res
        if stationId then
            res = adminAction('updateStation', {
                businessId = businessId, stationId = stationId,
                coords = placed.coords, heading = placed.heading, size = placed.size,
            })
        else
            res = adminAction('addStation', {
                businessId = businessId, type = stationType,
                coords = placed.coords, heading = placed.heading, size = placed.size,
            })
        end
        if res.ok then
            Notify(locale('admin_station_saved'), 'success')
        elseif res.error then
            Notify(res.error, 'error')
        end
    end

    Creator.Open(businessId)
end)
