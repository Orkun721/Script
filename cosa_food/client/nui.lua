NUI = {}

local isOpen = false
local initialized = false
local onCloseHandler = nil

local function init()
    if initialized then return end
    initialized = true
    SendNUIMessage({
        action = 'init',
        data = {
            locale = lib.getLocales(),
            theme = Config.Theme,
            branding = Config.Branding,
            imagePath = Config.ImagePath,
            currency = '$',
        },
    })
end

---@param screen string 'cook' | 'package' | 'register' | 'bill' | 'boss' | 'creator'
---@param data table
---@param onClose? fun()
function NUI.Open(screen, data, onClose)
    init()
    isOpen = true
    onCloseHandler = onClose
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', screen = screen, data = data })
end

--- Açık ekrana veri güncellemesi gönder
function NUI.Update(screen, data)
    SendNUIMessage({ action = 'update', screen = screen, data = data })
end

function NUI.Close()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    local handler = onCloseHandler
    onCloseHandler = nil
    if handler then handler() end
end

function NUI.IsOpen()
    return isOpen
end

RegisterNUICallback('close', function(_, cb)
    NUI.Close()
    cb(true)
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and isOpen then
        SetNuiFocus(false, false)
    end
end)
