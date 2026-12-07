Logs = {}

local colors = {
    info = 3447003,
    success = 3066993,
    warning = 15105570,
    danger = 15158332,
}

---@param title string
---@param description string
---@param color? 'info'|'success'|'warning'|'danger'
function Logs.Send(title, description, color)
    if not ServerConfig.Webhook or ServerConfig.Webhook == '' then return end
    PerformHttpRequest(ServerConfig.Webhook, function() end, 'POST', json.encode({
        username = ServerConfig.WebhookName,
        embeds = { {
            title = title,
            description = description,
            color = colors[color or 'info'],
            footer = { text = os.date('%d.%m.%Y %H:%M:%S') },
        } },
    }), { ['Content-Type'] = 'application/json' })
end

function Logs.Player(src)
    return ('%s [%s] (%s)'):format(Bridge.GetName(src) or '?', src, Bridge.GetIdentifier(src) or '?')
end
