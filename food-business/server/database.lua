DB = {}

local function decode(value, default)
    if not value or value == '' then return default end
    local ok, result = pcall(json.decode, value)
    if ok and result ~= nil then return result end
    return default
end

function DB.EnsureTables()
    if not ServerConfig.AutoCreateTables then return end
    local sql = LoadResourceFile(GetCurrentResourceName(), 'sql/install.sql')
    if not sql then return end
    sql = sql:gsub('%-%-[^\n]*', '')
    for statement in sql:gmatch('[^;]+') do
        if statement:find('%S') then
            MySQL.query.await(statement)
        end
    end
end

---@return table<number, table>
function DB.LoadAll()
    local businesses = {}

    for _, row in ipairs(MySQL.query.await('SELECT * FROM food_businesses') or {}) do
        businesses[row.id] = {
            id = row.id,
            name = row.name,
            label = row.label,
            job = row.job,
            preset = row.preset,
            menu = decode(row.menu, {}),
            blip = decode(row.blip, {}),
            settings = decode(row.settings, {}),
            balance = tonumber(row.balance) or 0,
            stations = {},
            prices = {},
            upgrades = {},
        }
    end

    for _, row in ipairs(MySQL.query.await('SELECT * FROM food_stations') or {}) do
        local b = businesses[row.business_id]
        if b then
            b.stations[row.id] = {
                id = row.id,
                businessId = row.business_id,
                type = row.type,
                coords = decode(row.coords, { x = 0, y = 0, z = 0 }),
                heading = row.heading + 0.0,
                size = decode(row.size, { x = 1, y = 1, z = 1 }),
                data = decode(row.data, {}),
            }
        end
    end

    for _, row in ipairs(MySQL.query.await('SELECT * FROM food_prices') or {}) do
        local b = businesses[row.business_id]
        if b then b.prices[row.item] = row.price end
    end

    for _, row in ipairs(MySQL.query.await('SELECT * FROM food_upgrades') or {}) do
        local b = businesses[row.business_id]
        if b then b.upgrades[row.upgrade] = row.level end
    end

    return businesses
end

function DB.CreateBusiness(data)
    return MySQL.insert.await(
        'INSERT INTO food_businesses (name, label, job, preset, menu, blip, settings) VALUES (?, ?, ?, ?, ?, ?, ?)',
        { data.name, data.label, data.job, data.preset, json.encode(data.menu), json.encode(data.blip), json.encode(data.settings) }
    )
end

function DB.UpdateBusiness(id, data)
    return MySQL.update.await(
        'UPDATE food_businesses SET name = ?, label = ?, job = ?, preset = ?, menu = ?, blip = ? WHERE id = ?',
        { data.name, data.label, data.job, data.preset, json.encode(data.menu), json.encode(data.blip), id }
    )
end

function DB.DeleteBusiness(id)
    return MySQL.update.await('DELETE FROM food_businesses WHERE id = ?', { id })
end

function DB.SetSettings(id, settings)
    return MySQL.update.await('UPDATE food_businesses SET settings = ? WHERE id = ?', { json.encode(settings), id })
end

function DB.SetBalance(id, balance)
    return MySQL.update.await('UPDATE food_businesses SET balance = ? WHERE id = ?', { balance, id })
end

function DB.AddStation(businessId, stationType, coords, heading, size, data)
    return MySQL.insert.await(
        'INSERT INTO food_stations (business_id, type, coords, heading, size, data) VALUES (?, ?, ?, ?, ?, ?)',
        { businessId, stationType, json.encode(coords), heading, json.encode(size), json.encode(data or {}) }
    )
end

function DB.UpdateStation(id, coords, heading, size)
    return MySQL.update.await(
        'UPDATE food_stations SET coords = ?, heading = ?, size = ? WHERE id = ?',
        { json.encode(coords), heading, json.encode(size), id }
    )
end

function DB.DeleteStation(id)
    return MySQL.update.await('DELETE FROM food_stations WHERE id = ?', { id })
end

function DB.SetPrice(businessId, item, price)
    return MySQL.prepare.await(
        'INSERT INTO food_prices (business_id, item, price) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE price = VALUES(price)',
        { businessId, item, price }
    )
end

function DB.SetUpgrade(businessId, upgrade, level)
    return MySQL.prepare.await(
        'INSERT INTO food_upgrades (business_id, upgrade, level) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE level = VALUES(level)',
        { businessId, upgrade, level }
    )
end

function DB.AddTransaction(businessId, txType, amount, actor, note)
    MySQL.insert(
        'INSERT INTO food_transactions (business_id, type, amount, actor, note) VALUES (?, ?, ?, ?, ?)',
        { businessId, txType, amount, actor, note }
    )
end

function DB.GetTransactions(businessId, limit)
    return MySQL.query.await(
        'SELECT type, amount, actor, note, UNIX_TIMESTAMP(created_at) AS time FROM food_transactions WHERE business_id = ? ORDER BY id DESC LIMIT ?',
        { businessId, limit or 50 }
    ) or {}
end

function DB.GetStats(businessId)
    local row = MySQL.single.await([[
        SELECT
            COALESCE(SUM(CASE WHEN type = 'sale' AND created_at >= CURDATE() THEN amount END), 0) AS today,
            COALESCE(SUM(CASE WHEN type = 'sale' AND created_at >= NOW() - INTERVAL 7 DAY THEN amount END), 0) AS week,
            COALESCE(SUM(CASE WHEN type = 'sale' THEN 1 END), 0) AS sales,
            COALESCE(-SUM(CASE WHEN type IN ('salary', 'supply', 'upgrade', 'commission') AND created_at >= NOW() - INTERVAL 7 DAY THEN amount END), 0) AS expenses
        FROM food_transactions WHERE business_id = ?
    ]], { businessId }) or {}
    return {
        today = tonumber(row.today) or 0,
        week = tonumber(row.week) or 0,
        sales = tonumber(row.sales) or 0,
        expenses = tonumber(row.expenses) or 0,
    }
end

--- Son 7 günün günlük satış toplamları (grafik için)
function DB.GetDailySales(businessId)
    return MySQL.query.await([[
        SELECT DATE_FORMAT(created_at, '%Y-%m-%d') AS day, SUM(amount) AS total
        FROM food_transactions
        WHERE business_id = ? AND type = 'sale' AND created_at >= CURDATE() - INTERVAL 6 DAY
        GROUP BY day ORDER BY day
    ]], { businessId }) or {}
end
