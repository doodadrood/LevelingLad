local LL = _G.LL or {}
_G.LL = LL
_G.LevelingLad = LL

LL.SupplyEngine = {}

local EPSILON = 1e-9

-- ============================================================================
-- 1. Item Pricing & Order-Book Helpers
-- ============================================================================

local function GetOrderBookForItem(itemId, customOrderBooks)
    if type(customOrderBooks) == "table" and customOrderBooks[itemId] ~= nil then
        local custom = customOrderBooks[itemId]
        if type(custom) == "table" and custom.listings then
            return custom.listings, (custom.unavailable == true), true
        elseif type(custom) == "table" then
            return custom, (#custom == 0), true
        end
    end

    local ob = LevelingLad_DB and LevelingLad_DB.orderBookCache and LevelingLad_DB.orderBookCache[itemId]
    if type(ob) == "table" then
        local now = (_G.time and _G.time()) or 0
        if (now - (ob.timestamp or 0)) <= 600 then
            return ob.listings or {}, (ob.unavailable == true), true
        end
    end

    return nil, false, false
end

-- Resolves total cost for `qty` units of `itemId`.
-- Returns: { totalCost, avgUnitPrice, minUnitPrice, maxUnitPrice, source, vendorHint, verified } or nil
local function ResolveItemBundleCost(itemId, qty, options)
    if not itemId or itemId <= 0 then return nil end
    qty = math.max(1, math.floor(tonumber(qty) or 1))
    options = options or {}

    local useVendor = options.includeVendorArbitrage
    if useVendor == nil then
        useVendor = (not LevelingLad_DB or not LevelingLad_DB.settings or LevelingLad_DB.settings.includeVendorArbitrage ~= false)
    end

    if useVendor and LL.VendorDatabase and LL.VendorDatabase.GetVendorBuyPrice then
        local vPrice, vMeta = LL.VendorDatabase.GetVendorBuyPrice(itemId)
        if vPrice and vPrice > 0 then
            return {
                totalCost = vPrice * qty,
                avgUnitPrice = vPrice,
                minUnitPrice = vPrice,
                maxUnitPrice = vPrice,
                source = "Vendor",
                vendorHint = (vMeta and vMeta.vendor) or "Trade Vendor",
                verified = true,
            }
        end
    end

    local customOB = options.customOrderBooks
    local listings, unavailable, isOrderBook = GetOrderBookForItem(itemId, customOB)
    if isOrderBook then
        if unavailable or not listings or #listings == 0 then
            return nil
        end
        local walked = LL.LevelingEngine.WalkOrderBook(listings, qty)
        if walked.filledQty < qty or walked.totalCost <= 0 then
            return nil
        end
        return {
            totalCost = walked.totalCost,
            avgUnitPrice = walked.avgUnitPrice,
            minUnitPrice = walked.minUnitPrice,
            maxUnitPrice = walked.maxUnitPrice,
            source = "AH",
            verified = true,
        }
    end

    local unitPrice = LL.LevelingEngine and LL.LevelingEngine.ResolveAHUnitPrice
        and LL.LevelingEngine.ResolveAHUnitPrice(itemId, customOB)
    if not unitPrice or unitPrice <= 0 then
        return nil
    end

    return {
        totalCost = unitPrice * qty,
        avgUnitPrice = unitPrice,
        minUnitPrice = unitPrice,
        maxUnitPrice = unitPrice,
        source = "AH",
        verified = false,
    }
end

local function BuildShoppingRow(itemId, fallbackName, quantity, costInfo, quality)
    local meta = LL.VendorDatabase and LL.VendorDatabase.GetItemMetadata
        and LL.VendorDatabase.GetItemMetadata(itemId, nil, true)
    local name = (meta and meta.name) or fallbackName or ("Item #" .. tostring(itemId))
    local q = quality or (meta and meta.quality) or 1
    local link = (LL.Formatter and LL.Formatter.BuildItemLink and LL.Formatter.BuildItemLink(itemId, name, q, meta and meta.link))
        or ("[" .. name .. "]")
    local icon = (LL.Formatter and LL.Formatter.GetItemIcon and LL.Formatter.GetItemIcon(itemId))
        or (meta and meta.texture)
        or "Interface\\Icons\\INV_Misc_QuestionMark"

    return {
        itemId = itemId,
        name = name,
        link = link,
        icon = icon,
        totalQuantity = quantity,
        totalCost = costInfo.totalCost,
        avgUnitPrice = costInfo.avgUnitPrice,
        minUnitPrice = costInfo.minUnitPrice,
        maxUnitPrice = costInfo.maxUnitPrice,
        source = costInfo.source or "AH",
        vendorHint = costInfo.vendorHint,
        verified = costInfo.verified == true,
    }
end

-- ============================================================================
-- 2. Item Name Index & Known Recipe Lookup (for Dynamic Writ Discovery & Craft Cost)
-- ============================================================================

local function BuildItemNameIndex()
    local byNameLower = {}
    local writItems = {}

    local function register(itemId, name, itemLevel)
        if type(itemId) ~= "number" or itemId <= 0 or type(name) ~= "string" or name == "" then
            return
        end
        local lower = name:lower()
        if not byNameLower[lower] then
            byNameLower[lower] = { itemId = itemId, name = name, itemLevel = itemLevel }
        end
        local target = name:match("^Craftsman's Writ:%s*(.+)$")
        if target and target ~= "" then
            writItems[itemId] = {
                writItemId = itemId,
                writName = name,
                targetItemName = target,
                itemLevel = itemLevel,
            }
        end
    end

    if LevelingLad_DB and type(LevelingLad_DB.itemCache) == "table" then
        for id, info in pairs(LevelingLad_DB.itemCache) do
            if type(info) == "table" and type(info.name) == "string" then
                register(tonumber(id), info.name, info.itemLevel)
            end
        end
    end

    if _G.PCF_DB and type(_G.PCF_DB.history) == "table" then
        for id, entry in pairs(_G.PCF_DB.history) do
            local numId = tonumber(id)
            if numId and numId > 0 and type(entry) == "table" then
                local name = entry.name
                local ilvl = entry.itemLevel
                if not name and _G.GetItemInfo then
                    local ok, n, _, _, lv = pcall(_G.GetItemInfo, numId)
                    if ok and type(n) == "string" then
                        name = n
                        ilvl = lv
                    end
                end
                if name then
                    register(numId, name, ilvl)
                end
            end
        end
    end

    return byNameLower, writItems
end

local function FindKnownRecipeForOutput(outputItemId)
    if not outputItemId or outputItemId <= 0 then return nil end
    if not LevelingLad_DB or type(LevelingLad_DB.charRecipes) ~= "table" then return nil end
    local charKey = LL.GetCharacterKey and LL.GetCharacterKey()
    local bucket = charKey and LevelingLad_DB.charRecipes[charKey]
    if type(bucket) ~= "table" then return nil end

    for _, recipe in pairs(bucket) do
        if type(recipe) == "table" and recipe.outputItemId == outputItemId and type(recipe.reagents) == "table" and #recipe.reagents > 0 then
            return recipe
        end
    end
    return nil
end

local function EvaluateCraftCostForItem(targetItemId, neededQty, recipeOverride, options)
    local recipe = recipeOverride or FindKnownRecipeForOutput(targetItemId)
    if type(recipe) ~= "table" or type(recipe.reagents) ~= "table" or #recipe.reagents == 0 then
        return nil
    end

    local perCraftMade = math.max(1, math.floor(tonumber(recipe.minMade) or 1))
    local craftsNeeded = math.ceil(neededQty / perCraftMade)
    local totalCost = 0
    local rows = {}
    local allVerified = true

    for _, r in ipairs(recipe.reagents) do
        local rQty = math.max(1, math.floor(tonumber(r.quantity) or 1)) * craftsNeeded
        local cInfo = ResolveItemBundleCost(r.itemId, rQty, options)
        if not cInfo then
            return nil
        end
        totalCost = totalCost + cInfo.totalCost
        if not cInfo.verified then
            allVerified = false
        end
        table.insert(rows, BuildShoppingRow(r.itemId, r.name, rQty, cInfo, 1))
    end

    return {
        totalCost = totalCost,
        craftsNeeded = craftsNeeded,
        shoppingRows = rows,
        verified = allVerified,
        recipeName = recipe.name,
    }
end

-- ============================================================================
-- 3. Waylaid Crate Evaluation (Currency: Merchant's Favor per Cost)
-- ============================================================================

function LL.SupplyEngine.EvaluateWaylaidCrate(crate, options)
    if type(crate) ~= "table" or not crate.itemId or not crate.favorReward or crate.favorReward <= 0 then
        return nil
    end
    options = options or {}

    if type(options.maxPlayerLevel) == "number" and (crate.reqLevel or 1) > options.maxPlayerLevel then
        return nil
    end

    local crateCostInfo = ResolveItemBundleCost(crate.itemId, 1, options)
    if not crateCostInfo then
        return nil
    end

    local evaluatedFills = {}
    for _, fill in ipairs(crate.fillOptions or {}) do
        local fillQty = math.max(1, math.floor(tonumber(fill.quantity) or 1))
        local fillCostInfo = ResolveItemBundleCost(fill.itemId, fillQty, options)
        if fillCostInfo then
            table.insert(evaluatedFills, {
                itemId = fill.itemId,
                name = fill.name,
                quantity = fillQty,
                unitPrice = fillCostInfo.avgUnitPrice,
                minUnitPrice = fillCostInfo.minUnitPrice,
                maxUnitPrice = fillCostInfo.maxUnitPrice,
                totalCost = fillCostInfo.totalCost,
                source = fillCostInfo.source,
                vendorHint = fillCostInfo.vendorHint,
                verified = fillCostInfo.verified,
                costInfo = fillCostInfo,
            })
        end
    end

    if #evaluatedFills == 0 then
        return nil
    end

    table.sort(evaluatedFills, function(a, b)
        if a.totalCost ~= b.totalCost then
            return a.totalCost < b.totalCost
        end
        return (a.itemId or 0) < (b.itemId or 0)
    end)

    local bestFill = evaluatedFills[1]
    local totalCost = crateCostInfo.totalCost + bestFill.totalCost
    if totalCost <= 0 then
        return nil
    end

    local budgetCap = tonumber(options.budgetCopper) or 0
    if budgetCap > 0 and totalCost > budgetCap then
        return nil
    end

    local favorReward = crate.favorReward
    local costPerFavor = totalCost / favorReward
    local costPerFavorRounded = math.floor(costPerFavor + 0.5)
    local favorPerGold = (favorReward * 10000) / totalCost
    local silverPayout = crate.silverPayout or 0
    local netCostAfterSilver = math.max(0, totalCost - silverPayout)

    local crateRow = BuildShoppingRow(crate.itemId, crate.name, 1, crateCostInfo, crate.quality or 1)
    local fillRow = BuildShoppingRow(bestFill.itemId, bestFill.name, bestFill.quantity, bestFill.costInfo, 1)
    local shoppingList = { crateRow, fillRow }

    local factionInfo = LL.SupplyDatabase.GetPlayerFactionInfo(options.faction)

    return {
        isSupplyPlay = true,
        supplyKind = "CRATE",
        faction = factionInfo,
        itemId = crate.itemId,
        crateName = crate.name,
        outputLink = crateRow.link,
        recipeName = crate.name,
        tier = crate.tier,
        category = crate.category,
        quality = crate.quality or 1,
        reqLevel = crate.reqLevel or 10,
        favorReward = favorReward,
        silverPayout = silverPayout,
        crateCost = crateCostInfo.totalCost,
        fillCost = bestFill.totalCost,
        totalCost = totalCost,
        grossMatCost = totalCost,
        netCost = totalCost,
        netCostAfterSilver = netCostAfterSilver,
        costPerFavor = costPerFavor,
        costPerFavorRounded = costPerFavorRounded,
        favorPerGold = favorPerGold,
        bestFill = bestFill,
        allFillOptions = evaluatedFills,
        verified = (crateCostInfo.verified == true and bestFill.verified == true),
        shoppingList = shoppingList,
    }
end

function LL.SupplyEngine.FindTopWaylaidCrates(options)
    options = options or {}
    local topCount = math.max(1, math.floor(tonumber(options.topCount) or 2))
    local crates = options.crates or (LL.SupplyDatabase and LL.SupplyDatabase.GetWaylaidCrates()) or {}

    local results = {}
    for _, crate in ipairs(crates) do
        local evaluated = LL.SupplyEngine.EvaluateWaylaidCrate(crate, options)
        if evaluated then
            table.insert(results, evaluated)
        end
    end

    table.sort(results, function(a, b)
        if math.abs(a.costPerFavor - b.costPerFavor) > EPSILON then
            return a.costPerFavor < b.costPerFavor
        end
        if a.favorReward ~= b.favorReward then
            return a.favorReward > b.favorReward
        end
        if a.totalCost ~= b.totalCost then
            return a.totalCost < b.totalCost
        end
        return (a.itemId or 0) < (b.itemId or 0)
    end)

    local top = {}
    for i = 1, math.min(topCount, #results) do
        results[i].rank = i
        table.insert(top, results[i])
    end
    return top, #results
end

-- ============================================================================
-- 4. Craftsman's Writ Evaluation (Reputation per Cost)
-- ============================================================================

function LL.SupplyEngine.EvaluateCraftsmanWrit(writ, options)
    if type(writ) ~= "table" or not writ.writItemId or not writ.repReward or writ.repReward <= 0 then
        return nil
    end
    options = options or {}

    if type(options.maxPlayerLevel) == "number" and (writ.reqLevel or 1) > options.maxPlayerLevel then
        return nil
    end

    local writCostInfo = ResolveItemBundleCost(writ.writItemId, 1, options)
    if not writCostInfo then
        return nil
    end

    local qty = math.max(1, math.floor(tonumber(writ.quantity) or 1))
    local ahItemCostInfo = writ.targetItemId and ResolveItemBundleCost(writ.targetItemId, qty, options) or nil
    local craftCostInfo = nil
    if options.allowCrafting ~= false then
        craftCostInfo = EvaluateCraftCostForItem(writ.targetItemId, qty, writ.recipe, options)
    end

    local acquireMethod = nil
    local itemCost = nil
    local itemShoppingRows = nil
    local itemVerified = false

    if ahItemCostInfo and craftCostInfo then
        if craftCostInfo.totalCost < ahItemCostInfo.totalCost then
            acquireMethod = "CRAFT"
            itemCost = craftCostInfo.totalCost
            itemShoppingRows = craftCostInfo.shoppingRows
            itemVerified = craftCostInfo.verified
        else
            acquireMethod = "BUY"
            itemCost = ahItemCostInfo.totalCost
            itemShoppingRows = { BuildShoppingRow(writ.targetItemId, writ.targetItemName, qty, ahItemCostInfo, 2) }
            itemVerified = ahItemCostInfo.verified
        end
    elseif ahItemCostInfo then
        acquireMethod = "BUY"
        itemCost = ahItemCostInfo.totalCost
        itemShoppingRows = { BuildShoppingRow(writ.targetItemId, writ.targetItemName, qty, ahItemCostInfo, 2) }
        itemVerified = ahItemCostInfo.verified
    elseif craftCostInfo then
        acquireMethod = "CRAFT"
        itemCost = craftCostInfo.totalCost
        itemShoppingRows = craftCostInfo.shoppingRows
        itemVerified = craftCostInfo.verified
    else
        return nil
    end

    local totalCost = writCostInfo.totalCost + itemCost
    if totalCost <= 0 then
        return nil
    end

    local budgetCap = tonumber(options.budgetCopper) or 0
    if budgetCap > 0 and totalCost > budgetCap then
        return nil
    end

    local repReward = writ.repReward
    local costPerRep = totalCost / repReward
    local costPerRepRounded = math.floor(costPerRep + 0.5)
    local repPerGold = (repReward * 10000) / totalCost

    local writRow = BuildShoppingRow(writ.writItemId, writ.writName, 1, writCostInfo, 3)
    local shoppingList = { writRow }
    for _, row in ipairs(itemShoppingRows) do
        table.insert(shoppingList, row)
    end

    local factionInfo = LL.SupplyDatabase.GetPlayerFactionInfo(options.faction)

    return {
        isSupplyPlay = true,
        supplyKind = "WRIT",
        faction = factionInfo,
        writItemId = writ.writItemId,
        itemId = writ.writItemId,
        writName = writ.writName,
        outputLink = writRow.link,
        recipeName = writ.writName,
        targetItemId = writ.targetItemId,
        targetItemName = writ.targetItemName,
        quantity = qty,
        profession = writ.profession,
        tier = writ.tier,
        reqLevel = writ.reqLevel or 10,
        repReward = repReward,
        writCost = writCostInfo.totalCost,
        itemCost = itemCost,
        ahItemCost = ahItemCostInfo and ahItemCostInfo.totalCost or nil,
        craftItemCost = craftCostInfo and craftCostInfo.totalCost or nil,
        acquireMethod = acquireMethod,
        totalCost = totalCost,
        grossMatCost = totalCost,
        netCost = totalCost,
        costPerRep = costPerRep,
        costPerRepRounded = costPerRepRounded,
        repPerGold = repPerGold,
        verified = (writCostInfo.verified == true and itemVerified == true),
        shoppingList = shoppingList,
    }
end

-- Merges curated writs with any dynamically discovered "Craftsman's Writ: <Item>"
-- found in the active AH scan / itemCache so all 150+ WoW: Forever writs work automatically.
function LL.SupplyEngine.CollectCandidateWrits(options)
    options = options or {}
    if type(options.writs) == "table" then
        return options.writs
    end

    local byNameLower, scannedWrits = BuildItemNameIndex()
    local candidates = {}
    local seenWritId = {}

    local curated = (LL.SupplyDatabase and LL.SupplyDatabase.GetCraftsmanWrits()) or {}
    for _, w in ipairs(curated) do
        local resolvedWritId = w.writItemId
        if not resolvedWritId and type(w.writName) == "string" then
            local match = byNameLower[w.writName:lower()]
            if match then
                resolvedWritId = match.itemId
            end
        end
        if resolvedWritId and not seenWritId[resolvedWritId] then
            seenWritId[resolvedWritId] = true
            local copy = {}
            for k, v in pairs(w) do copy[k] = v end
            copy.writItemId = resolvedWritId
            table.insert(candidates, copy)
        end
    end

    -- Add any extra live-scanned "Craftsman's Writ: <Item>" not already in curated list
    for writId, discovered in pairs(scannedWrits) do
        if not seenWritId[writId] then
            local curatedByTarget = LL.SupplyDatabase.GetCraftsmanWritByTargetName(discovered.targetItemName)
            local targetMatch = byNameLower[discovered.targetItemName:lower()]
            local targetItemId = (curatedByTarget and curatedByTarget.targetItemId) or (targetMatch and targetMatch.itemId)
            if targetItemId then
                local tier, repReward, reqLevel
                if curatedByTarget then
                    tier = curatedByTarget.tier
                    repReward = curatedByTarget.repReward
                    reqLevel = curatedByTarget.reqLevel
                else
                    local targetIlvl = targetMatch and targetMatch.itemLevel or discovered.itemLevel
                    tier, repReward, reqLevel = LL.SupplyDatabase.InferWritTierAndRep(targetIlvl, writId)
                end
                seenWritId[writId] = true
                table.insert(candidates, {
                    writItemId = writId,
                    writName = discovered.writName,
                    tier = tier,
                    repReward = repReward,
                    reqLevel = reqLevel,
                    targetItemId = targetItemId,
                    targetItemName = discovered.targetItemName,
                    quantity = (curatedByTarget and curatedByTarget.quantity) or 1,
                    profession = curatedByTarget and curatedByTarget.profession or nil,
                    discovered = true,
                })
            end
        end
    end

    return candidates
end

function LL.SupplyEngine.FindTopCraftsmanWrits(options)
    options = options or {}
    local topCount = math.max(1, math.floor(tonumber(options.topCount) or 2))
    local candidates = LL.SupplyEngine.CollectCandidateWrits(options)

    local results = {}
    for _, writ in ipairs(candidates) do
        local evaluated = LL.SupplyEngine.EvaluateCraftsmanWrit(writ, options)
        if evaluated then
            table.insert(results, evaluated)
        end
    end

    table.sort(results, function(a, b)
        if math.abs(a.costPerRep - b.costPerRep) > EPSILON then
            return a.costPerRep < b.costPerRep
        end
        if a.repReward ~= b.repReward then
            return a.repReward > b.repReward
        end
        if a.totalCost ~= b.totalCost then
            return a.totalCost < b.totalCost
        end
        return (a.writItemId or 0) < (b.writItemId or 0)
    end)

    local top = {}
    for i = 1, math.min(topCount, #results) do
        results[i].rank = i
        table.insert(top, results[i])
    end
    return top, #results
end

-- ============================================================================
-- 5. Unified Supply Faction Optimizer Entry Point
-- ============================================================================

function LL.SupplyEngine.FindTopSupplyPlays(options)
    options = options or {}
    local crateOpts = {}
    local writOpts = {}
    for k, v in pairs(options) do
        crateOpts[k] = v
        writOpts[k] = v
    end
    crateOpts.topCount = options.crateTopCount or options.topCount or 2
    writOpts.topCount = options.writTopCount or options.topCount or 2

    if options.enforceBudget and (not options.budgetCopper or options.budgetCopper <= 0) and LL.GetEffectiveBudget then
        local eff = LL.GetEffectiveBudget()
        if eff and eff > 0 then
            crateOpts.budgetCopper = eff
            writOpts.budgetCopper = eff
        end
    end

    local topCrates, evaluatedCrates = LL.SupplyEngine.FindTopWaylaidCrates(crateOpts)
    local topWrits, evaluatedWrits = LL.SupplyEngine.FindTopCraftsmanWrits(writOpts)
    local factionInfo = LL.SupplyDatabase.GetPlayerFactionInfo(options.faction)

    local result = {
        faction = factionInfo,
        crates = topCrates,
        writs = topWrits,
        evaluatedCrateCount = evaluatedCrates,
        evaluatedWritCount = evaluatedWrits,
        timestamp = (_G.time and _G.time()) or 0,
    }

    if LevelingLad_DB then
        LevelingLad_DB.lastSupplyPlays = result
    end

    return result
end

function LL.SupplyEngine.FormatCrateSummary(rank, play)
    if type(play) ~= "table" then return "" end
    local fmt = LL.Formatter.FormatMoney
    return string.format(
        "#%d %s (+%d Favor) | Fill: %dx %s | %s/Favor (%.1f Favor/g) | Total: %s",
        rank or play.rank or 1,
        play.crateName or "Waylaid Crate",
        play.favorReward or 0,
        (play.bestFill and play.bestFill.quantity) or 0,
        (play.bestFill and play.bestFill.name) or "?",
        fmt(play.costPerFavorRounded or play.costPerFavor, true),
        play.favorPerGold or 0,
        fmt(play.totalCost, true)
    )
end

function LL.SupplyEngine.FormatWritSummary(rank, play)
    if type(play) ~= "table" then return "" end
    local fmt = LL.Formatter.FormatMoney
    local methodTag = (play.acquireMethod == "CRAFT") and "Craft" or "Buy"
    return string.format(
        "#%d %s (+%d Rep) | %s %dx %s | %s/Rep (%.1f Rep/g) | Total: %s",
        rank or play.rank or 1,
        play.writName or "Craftsman's Writ",
        play.repReward or 0,
        methodTag,
        play.quantity or 1,
        play.targetItemName or "Item",
        fmt(play.costPerRepRounded or play.costPerRep, true),
        play.repPerGold or 0,
        fmt(play.totalCost, true)
    )
end
