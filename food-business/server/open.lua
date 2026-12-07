--[[
    Açık (escrow dışı) hook dosyası.
    Kendi sistemlerine (log, vergi, başarım vb.) bağlanmak için kullan.
    Fonksiyonlardan false dönersen işlem iptal edilir (sadece "Can..." hook'larında).
]]
Hooks = {}

--- Pişirme başlamadan önce çağrılır. false dönersen pişirme engellenir.
---@param src number
---@param business table
---@param recipeId string
function Hooks.CanCook(src, business, recipeId)
    return true
end

--- Bir ürün pişirildikten sonra
function Hooks.OnCooked(src, business, recipeId, item, count, success) end

--- Satış tamamlandığında
---@param data { business: table, employee: number, customer: number, total: number, items: table, method: string }
function Hooks.OnSale(data) end

--- Maaş ödendiğinde
function Hooks.OnSalaryPaid(src, business, amount) end

--- Patron panelinde herhangi bir işlem yapıldığında
function Hooks.OnBossAction(src, business, action, payload) end

--- Bir yemek ısırıldığında
function Hooks.OnConsume(src, item, bitesLeft) end
