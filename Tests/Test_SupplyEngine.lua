return function(Assert, Mock)
    -- ========================================================================
    -- Supply Faction Efficiency Tests (Waylaid Crates & Craftsman's Writs)
    -- ========================================================================

    -- 1. Database integrity & faction metadata
    local allCrates = LL.SupplyDatabase.GetWaylaidCrates()
    Assert(#allCrates == 30, "SupplyDatabase contains all 30 verified WoW: Forever Waylaid Crates")

    local allHaveFills = true
    for _, c in ipairs(allCrates) do
        if not c.itemId or not c.favorReward or c.favorReward <= 0 or type(c.fillOptions) ~= "table" or #c.fillOptions == 0 then
            allHaveFills = false
            break
        end
    end
    Assert(allHaveFills, "Every Waylaid Crate has valid itemId, favorReward, and at least one fillOption")

    local allyFaction = LL.SupplyDatabase.GetPlayerFactionInfo("Alliance")
    local hordeFaction = LL.SupplyDatabase.GetPlayerFactionInfo("Horde")
    Assert(allyFaction.name == "Azeroth Commerce Authority" and allyFaction.npc == "Marcy Baker",
        "Alliance supply faction resolves to Azeroth Commerce Authority (Marcy Baker)")
    Assert(hordeFaction.name == "Durotar Supply & Logistics" and hordeFaction.npc == "Dokimi",
        "Horde supply faction resolves to Durotar Supply & Logistics (Dokimi)")

    -- Helper to reset AH prices cleanly for isolated supply tests
    local savedPcfPrices = _G.PCF_DB.prices
    local savedPcfHistory = _G.PCF_DB.history
    local savedOrderBook = LevelingLad_DB.orderBookCache
    local savedItemCache = LevelingLad_DB.itemCache
    local savedCharRecipes = LevelingLad_DB.charRecipes

    local function SetMockPrices(priceMap)
        _G.PCF_DB.prices = {}
        _G.PCF_DB.lastFullScan = Mock.currentTime
        LevelingLad_DB.orderBookCache = {}
        if LL.InvalidateAHStatusCache then LL.InvalidateAHStatusCache() end
        for itemId, copper in pairs(priceMap) do
            _G.PCF_DB.prices[itemId] = { minBuyout = copper, marketValue = copper, count = 50, lastSeen = Mock.currentTime }
        end
    end

    -- 2. Waylaid Crate best fill-material selection & Silver Bar / Journeyman Ingots scenario
    SetMockPrices({
        -- Waylaid Crate: Journeyman Ingots (248706, 20 Favor) = 50s; 10x Silver Bar @ 10s = 1g; 20x Iron Bar @ 15s = 3g
        -- Total with Silver Bar = 1g 50s (15000c) / 20 Favor = 750c / Favor (7s 50c / Favor)
        [248706] = 5000,
        [2842]   = 1000, -- Silver Bar
        [3575]   = 1500, -- Iron Bar

        -- Waylaid Crate: Apprentice Ore (248683, 5 Favor) = 20s; 20x Copper Ore @ 4s = 80s
        -- Total = 1g (10000c) / 5 Favor = 2000c / Favor (20s / Favor)
        [248683] = 2000,
        [2770]   = 400,  -- Copper Ore

        -- Waylaid Crate: Expert Textiles (248693, 15 Favor) = 1g; 20x Heavy Leather @ 10s = 2g; 40x Mageweave @ 15s = 6g
        -- Total with Heavy Leather = 3g (30000c) / 15 Favor = 2000c / Favor (20s / Favor)
        [248693] = 10000,
        [4234]   = 1000, -- Heavy Leather
        [4338]   = 1500, -- Mageweave Cloth

        -- Waylaid Crate: Artisan Ingots (248712, 40 Favor) = 2g; 2x Dark Iron Bar @ 1g = 2g; 10x Truesilver Bar @ 1g = 10g
        -- Total with Dark Iron Bar = 4g (40000c) / 40 Favor = 1000c / Favor (10s / Favor)
        [248712] = 20000,
        [11371]  = 10000, -- Dark Iron Bar
        [6037]   = 10000, -- Truesilver Bar
    })

    local topCrates, evalCrateCount = LL.SupplyEngine.FindTopWaylaidCrates()
    Assert(#topCrates == 2 and evalCrateCount == 4,
        "FindTopWaylaidCrates returns strictly Top 2 plays out of 4 priced crates")
    Assert(topCrates[1].itemId == 248706
        and topCrates[1].bestFill.itemId == 2842
        and topCrates[1].bestFill.quantity == 10
        and topCrates[1].totalCost == 15000
        and topCrates[1].costPerFavor == 750,
        "Cheap Silver Bars + cheap Journeyman Ingots crate ranks #1 (10x Silver Bar, 7s 50c/Favor)")
    Assert(#topCrates[1].allFillOptions == 2
        and topCrates[1].allFillOptions[1].itemId == 2842
        and topCrates[1].allFillOptions[2].itemId == 3575,
        "Waylaid Crate retains all priced fill options sorted cheapest-first (Silver Bar < Iron Bar)")
    Assert(topCrates[2].itemId == 248712
        and topCrates[2].bestFill.itemId == 11371
        and topCrates[2].bestFill.quantity == 2
        and topCrates[2].favorReward == 40
        and topCrates[2].costPerFavor == 1000,
        "Artisan Ingots (40 Favor, 2x Dark Iron Bar = 10s/Favor) ranks #2 above Apprentice/Expert")

    -- 3. Price shift: Silver Bars spike -> Journeyman Ingots falls behind Artisan Ingots & Expert Textiles
    _G.PCF_DB.prices[2842].minBuyout = 5000 -- 10x Silver Bar = 5g
    _G.PCF_DB.prices[3575].minBuyout = 2500 -- 20x Iron Bar = 5g
    local shiftedCrates = LL.SupplyEngine.FindTopWaylaidCrates()
    Assert(shiftedCrates[1].itemId == 248712 and shiftedCrates[2].itemId == 248693,
        "When Silver/Iron Bars spike, Journeyman Ingots drops out of Top 2 (Artisan Ingots #1, Expert Textiles #2)")

    -- 4. Price shift: Empty crate itself spikes -> drops out even if Silver Bars are cheap again
    _G.PCF_DB.prices[2842].minBuyout = 1000 -- Silver Bars cheap again (1g total)
    _G.PCF_DB.prices[248706].minBuyout = 50000 -- Empty crate spikes to 5g -> total 6g / 20 = 30s/Favor
    local crateSpikeTop = LL.SupplyEngine.FindTopWaylaidCrates()
    Assert(crateSpikeTop[1].itemId == 248712 and crateSpikeTop[2].itemId == 248693,
        "When empty Journeyman Ingots crate spikes, combined cost drops it out of Top 2")

    -- 5. Stepped Order-Book walking for Waylaid Crate fill materials
    _G.PCF_DB.prices[248706].minBuyout = 5000 -- 50s crate
    local obCrate = LL.SupplyEngine.EvaluateWaylaidCrate(LL.SupplyDatabase.GetWaylaidCrateById(248706), {
        customOrderBooks = {
            [248706] = { { unitPrice = 5000, quantity = 1 } },
            [2842] = { { unitPrice = 500, quantity = 4 }, { unitPrice = 2000, quantity = 10 } },
        },
    })
    -- 5000 crate + (4*500 + 6*2000 = 14000) fill = 19000c
    Assert(obCrate ~= nil and obCrate.fillCost == 14000 and obCrate.totalCost == 19000 and obCrate.verified == true,
        "Waylaid Crate walks stepped AH order books for fill materials (4@5s + 6@20s = 1g 40s)")

    -- 6. Craftsman's Writs efficiency across Journeyman (75), Expert (125), Artisan (200)
    SetMockPrices({
        -- Journeyman: Shadow Goggles (264034, +75 Rep) = 30s writ + 1g 20s item = 1g 50s (15000c) -> 200c/Rep
        [264034] = 3000,
        [4373]   = 12000,

        -- Expert: Ornate Spyglass (264029, +125 Rep) = 50s writ + 1g 50s item = 2g (20000c) -> 160c/Rep
        [264029] = 5000,
        [5507]   = 15000,

        -- Artisan: Field Repair Bot 74A (264139, +200 Rep) = 1g writ + 3g item = 4g (40000c) -> 200c/Rep
        [264139] = 10000,
        [18232]  = 30000,

        -- Journeyman: Azure Silk Hood (264049, +75 Rep) = 20s writ + 3g item = 3g 20s (32000c) -> 426.7c/Rep
        [264049] = 2000,
        [7048]   = 30000,
    })

    local topWrits, evalWritCount = LL.SupplyEngine.FindTopCraftsmanWrits()
    Assert(#topWrits == 2 and evalWritCount == 4,
        "FindTopCraftsmanWrits returns strictly Top 2 plays out of 4 priced writs")
    Assert(topWrits[1].writItemId == 264029 and topWrits[1].repReward == 125 and topWrits[1].costPerRep == 160,
        "Expert Ornate Spyglass writ (+125 Rep, 1s 60c/Rep) ranks #1")
    -- Tie-break at 200c/Rep: Artisan (+200 Rep) beats Journeyman (+75 Rep)
    Assert(topWrits[2].writItemId == 264139 and topWrits[2].repReward == 200 and topWrits[2].costPerRep == 200,
        "Artisan Field Repair Bot writ (+200 Rep, 2s/Rep) wins tie-break over Journeyman (+75 Rep) for #2")

    -- 7. Craftsman's Writ Buy-vs-Craft optimization (uses vendor + AH reagents when crafting is cheaper!)
    local charKey = LL.GetCharacterKey()
    LevelingLad_DB.charRecipes = {
        [charKey] = {
            ["r_shadow_goggles"] = {
                recipeId = 3946,
                name = "Shadow Goggles",
                outputItemId = 4373,
                minMade = 1,
                reagents = {
                    { itemId = 2319, name = "Medium Leather", quantity = 4 }, -- AH: 4 * 5s = 20s
                    { itemId = 2320, name = "Coarse Thread",  quantity = 2 }, -- Vendor: 2 * 10c = 20c
                },
            },
        },
    }
    _G.PCF_DB.prices[2319] = { minBuyout = 500, marketValue = 500, count = 40, lastSeen = Mock.currentTime }
    -- Shadow Goggles craft cost = 2020c vs AH buyout 12000c! Writ (3000c) + Craft (2020c) = 5020c / 75 Rep = 66.93c/Rep!
    local craftWrits = LL.SupplyEngine.FindTopCraftsmanWrits()
    Assert(craftWrits[1].writItemId == 264034
        and craftWrits[1].acquireMethod == "CRAFT"
        and craftWrits[1].itemCost == 2020
        and craftWrits[1].totalCost == 5020
        and #craftWrits[1].shoppingList == 3,
        "Craftsman's Writ chooses CRAFT over BUY when known recipe mats (with vendor arbitrage) are cheaper")

    -- 8. Dynamic Live-AH Discovery of uncurated "Craftsman's Writ: <Item>"
    LevelingLad_DB.charRecipes = {}
    LevelingLad_DB.itemCache = {
        [264999] = { name = "Craftsman's Writ: Mithril Coif", quality = 3, itemLevel = 1 },
        [7922]   = { name = "Mithril Coif", quality = 2, itemLevel = 40 },
    }
    _G.PCF_DB.prices[264999] = { minBuyout = 1000, marketValue = 1000, count = 5, lastSeen = Mock.currentTime }
    _G.PCF_DB.prices[7922]   = { minBuyout = 4000, marketValue = 4000, count = 5, lastSeen = Mock.currentTime }
    -- Total 5000c / 125 Rep (Expert inferred from ilvl 40) = 40c/Rep -> #1!
    local discoveredWrits = LL.SupplyEngine.FindTopCraftsmanWrits()
    Assert(discoveredWrits[1].writItemId == 264999
        and discoveredWrits[1].tier == "Expert"
        and discoveredWrits[1].repReward == 125
        and discoveredWrits[1].costPerRep == 40,
        "Dynamically discovered AH Craftsman's Writ resolves target item, infers Expert (125 Rep), and ranks #1")

    -- 9. Budget cap & player level gating
    SetMockPrices({
        [248683] = 2000,  [2770]  = 400,   -- Apprentice Ore (req 10): 10000c / 5 Favor
        [248712] = 20000, [11371] = 10000, -- Artisan Ingots (req 35): 40000c / 40 Favor
    })
    local budgetCrates = LL.SupplyEngine.FindTopWaylaidCrates({ budgetCopper = 15000 })
    Assert(#budgetCrates == 1 and budgetCrates[1].itemId == 248683,
        "Budget cap (1g 50s) excludes 4g Artisan Ingots crate and keeps 1g Apprentice Ore")
    local levelCrates = LL.SupplyEngine.FindTopWaylaidCrates({ maxPlayerLevel = 20 })
    Assert(#levelCrates == 1 and levelCrates[1].itemId == 248683,
        "maxPlayerLevel=20 excludes Level 35 Artisan crate")

    -- 10. Unified LL_API.FindTopSupplyPlays + SideWindow Supply Tab + DetailWindow Shopping List + /ll supply
    SetMockPrices({
        [248706] = 5000,  [2842]  = 1000, [3575] = 1500, -- Journeyman Ingots (Silver Bar)
        [248683] = 2000,  [2770]  = 400,                 -- Apprentice Ore (Copper Ore)
        [264029] = 5000,  [5507]  = 15000,               -- Expert Ornate Spyglass
        [264034] = 3000,  [4373]  = 12000,               -- Journeyman Shadow Goggles
    })
    LevelingLad_DB.itemCache = {}
    local unified = LL_API.FindTopSupplyPlays({ faction = "Horde" })
    Assert(unified.faction.name == "Durotar Supply & Logistics"
        and #unified.crates == 2
        and #unified.writs == 2,
        "LL_API.FindTopSupplyPlays returns faction info + Top 2 Waylaid Crates + Top 2 Craftsman's Writs")

    -- Test /ll supply slash command & SideWindow rendering
    _G.SlashCmdList["LEVELINGLAD"]("supply")
    Assert(LL.SideWindow.GetTab() == "SUPPLY",
        "/ll supply switches SideWindow to SUPPLY tab")
    local crateBtn1 = _G["LL_SideCrateBtn1"]
    local writBtn1 = _G["LL_SideWritBtn1"]
    Assert(crateBtn1 and crateBtn1:IsShown()
        and crateBtn1.mainText:GetText():find("Journeyman Ingots") ~= nil
        and crateBtn1.subText:GetText():find("10x Silver Bar") ~= nil,
        "SideWindow Supply tab renders Crate #1 with best fill material (10x Silver Bar)")
    Assert(writBtn1 and writBtn1:IsShown()
        and writBtn1.mainText:GetText():find("Ornate Spyglass") ~= nil
        and writBtn1.mainText:GetText():find("+125 Rep") ~= nil,
        "SideWindow Supply tab renders Writ #1 with reputation gain (+125 Rep)")

    -- Clicking Crate #1 opens DetailWindow with 2-item shopping list (Crate + Silver Bar)
    crateBtn1:Click("LeftButton")
    Assert(LL.DetailWindow.frame and LL.DetailWindow.frame:IsShown()
        and LL.DetailWindow.frame.titleText:GetText():find("Journeyman Ingots") ~= nil
        and #LevelingLad_DB.activePlay.shoppingList == 2
        and LevelingLad_DB.activePlay.shoppingList[1].itemId == 248706
        and LevelingLad_DB.activePlay.shoppingList[2].itemId == 2842,
        "Clicking Supply Crate #1 opens DetailWindow with Empty Crate + Cheapest Fill Material shopping list")

    -- Restore clean state for any subsequent tests
    LL.SideWindow.SetTab("PROFESSIONS")
    if LL.DetailWindow.frame then LL.DetailWindow.frame:Hide() end
    _G.PCF_DB.prices = savedPcfPrices
    _G.PCF_DB.history = savedPcfHistory
    LevelingLad_DB.orderBookCache = savedOrderBook
    LevelingLad_DB.itemCache = savedItemCache
    LevelingLad_DB.charRecipes = savedCharRecipes
end
