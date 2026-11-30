local LL = _G.LL or {}
_G.LL = LL
_G.LevelingLad = LL

LL.SupplyDatabase = {}

-- ============================================================================
-- WoW: Forever Supply Factions (Azeroth Commerce Authority / Durotar Supply)
-- ============================================================================

LL.SupplyDatabase.FACTIONS = {
    Alliance = {
        key = "Alliance",
        name = "Azeroth Commerce Authority",
        shortName = "Azeroth Commerce",
        npc = "Marcy Baker",
        location = "Three Corners, Redridge Mountains (11, 72)",
    },
    Horde = {
        key = "Horde",
        name = "Durotar Supply & Logistics",
        shortName = "Durotar Supply",
        npc = "Dokimi",
        location = "West of The Crossroads, The Barrens (42, 33)",
    },
}

LL.SupplyDatabase.CURRENCY_NAME = "Merchant's Favor"

LL.SupplyDatabase.FORGED_RECEIPT = {
    name = "Forged Delivery Receipt",
    favorCost = 15,
    repReward = 50,
    minStanding = "Friendly",
}

LL.SupplyDatabase.WRIT_TIER_REP = {
    Journeyman = 75,
    Expert     = 125,
    Artisan    = 200,
}

LL.SupplyDatabase.SEALED_WRITS = {
    { itemId = 262888, name = "Sealed Journeyman's Writ", tier = "Journeyman", repReward = 75,  reqLevel = 10 },
    { itemId = 262889, name = "Sealed Expert's Writ",     tier = "Expert",     repReward = 125, reqLevel = 20 },
    { itemId = 262890, name = "Sealed Artisan's Writ",    tier = "Artisan",    repReward = 200, reqLevel = 35 },
}

-- ============================================================================
-- All 30 Verified WoW: Forever Waylaid Crates (Item IDs 248682-248713)
-- White (quality = 1, raw gathering): 5 / 10 / 15 / 20 Merchant's Favor
-- Green (quality = 2, crafted goods): 10 / 20 / 30 / 40 Merchant's Favor
-- Each crate requires ANY ONE of its fillOptions bundles to seal & turn in.
-- ============================================================================

LL.SupplyDatabase.WAYLAID_CRATES = {
    -- -------------------- APPRENTICE (Level 10+) --------------------
    {
        itemId = 248682,
        name = "Waylaid Crate: Apprentice Herbs",
        tier = "Apprentice",
        category = "Herbs",
        quality = 1,
        reqLevel = 10,
        favorReward = 5,
        silverPayout = 500,
        fillOptions = {
            { itemId = 2447, name = "Peacebloom",  quantity = 20 },
            { itemId = 765,  name = "Silverleaf",  quantity = 20 },
            { itemId = 2449, name = "Earthroot",   quantity = 10 },
            { itemId = 785,  name = "Mageroyal",   quantity = 10 },
            { itemId = 2450, name = "Briarthorn",  quantity = 10 },
        },
    },
    {
        itemId = 248683,
        name = "Waylaid Crate: Apprentice Ore",
        tier = "Apprentice",
        category = "Ore",
        quality = 1,
        reqLevel = 10,
        favorReward = 5,
        silverPayout = 500,
        fillOptions = {
            { itemId = 2770, name = "Copper Ore", quantity = 20 },
            { itemId = 2771, name = "Tin Ore",    quantity = 20 },
        },
    },
    {
        itemId = 248684,
        name = "Waylaid Crate: Apprentice Textiles",
        tier = "Apprentice",
        category = "Textiles",
        quality = 1,
        reqLevel = 10,
        favorReward = 5,
        silverPayout = 500,
        fillOptions = {
            { itemId = 2589, name = "Linen Cloth",   quantity = 40 },
            { itemId = 2318, name = "Light Leather", quantity = 20 },
        },
    },
    {
        itemId = 248685,
        name = "Waylaid Crate: Apprentice Curiosities",
        tier = "Apprentice",
        category = "Curiosities",
        quality = 1,
        reqLevel = 10,
        favorReward = 5,
        silverPayout = 500,
        fillOptions = {
            { itemId = 10940, name = "Strange Dust",          quantity = 20 },
            { itemId = 10939, name = "Greater Magic Essence", quantity = 4 },
            { itemId = 10978, name = "Small Glimmering Shard", quantity = 6 },
            { itemId = 11084, name = "Large Glimmering Shard", quantity = 2 },
        },
    },
    {
        itemId = 248702,
        name = "Waylaid Crate: Apprentice Fabrics",
        tier = "Apprentice",
        category = "Fabrics",
        quality = 2,
        reqLevel = 10,
        favorReward = 10,
        silverPayout = 500,
        fillOptions = {
            { itemId = 2996, name = "Bolt of Linen Cloth", quantity = 20 },
            { itemId = 4231, name = "Cured Light Hide",    quantity = 2 },
        },
    },
    {
        itemId = 248703,
        name = "Waylaid Crate: Apprentice Ingots",
        tier = "Apprentice",
        category = "Ingots",
        quality = 2,
        reqLevel = 10,
        favorReward = 10,
        silverPayout = 500,
        fillOptions = {
            { itemId = 2840, name = "Copper Bar", quantity = 20 },
            { itemId = 3576, name = "Tin Bar",    quantity = 20 },
            { itemId = 2841, name = "Bronze Bar", quantity = 10 },
        },
    },
    {
        itemId = 248704,
        name = "Waylaid Crate: Apprentice Parts",
        tier = "Apprentice",
        category = "Parts",
        quality = 2,
        reqLevel = 10,
        favorReward = 10,
        silverPayout = 500,
        fillOptions = {
            { itemId = 4359, name = "Handful of Copper Bolts", quantity = 16 },
            { itemId = 4361, name = "Copper Tube",             quantity = 16 },
            { itemId = 4363, name = "Copper Modulator",        quantity = 4 },
        },
    },

    -- -------------------- JOURNEYMAN (Level 10+) --------------------
    {
        itemId = 248686,
        name = "Waylaid Crate: Journeyman Herbs",
        tier = "Journeyman",
        category = "Herbs",
        quality = 1,
        reqLevel = 10,
        favorReward = 10,
        silverPayout = 1000,
        fillOptions = {
            { itemId = 3820, name = "Stranglekelp",    quantity = 10 },
            { itemId = 2453, name = "Bruiseweed",      quantity = 10 },
            { itemId = 3355, name = "Wild Steelbloom", quantity = 10 },
            { itemId = 3369, name = "Grave Moss",      quantity = 10 },
            { itemId = 3356, name = "Kingsblood",      quantity = 10 },
        },
    },
    {
        itemId = 248687,
        name = "Waylaid Crate: Journeyman Ore",
        tier = "Journeyman",
        category = "Ore",
        quality = 1,
        reqLevel = 10,
        favorReward = 10,
        silverPayout = 1000,
        fillOptions = {
            { itemId = 2775, name = "Silver Ore", quantity = 10 },
            { itemId = 2772, name = "Iron Ore",   quantity = 20 },
        },
    },
    {
        itemId = 248688,
        name = "Waylaid Crate: Journeyman Textiles",
        tier = "Journeyman",
        category = "Textiles",
        quality = 1,
        reqLevel = 10,
        favorReward = 10,
        silverPayout = 1000,
        fillOptions = {
            { itemId = 2592, name = "Wool Cloth",     quantity = 20 },
            { itemId = 4306, name = "Silk Cloth",     quantity = 40 },
            { itemId = 2319, name = "Medium Leather", quantity = 20 },
        },
    },
    {
        itemId = 248689,
        name = "Waylaid Crate: Journeyman Curiosities",
        tier = "Journeyman",
        category = "Curiosities",
        quality = 1,
        reqLevel = 10,
        favorReward = 10,
        silverPayout = 1000,
        fillOptions = {
            { itemId = 11083, name = "Soul Dust",              quantity = 20 },
            { itemId = 11082, name = "Greater Astral Essence", quantity = 4 },
            { itemId = 11138, name = "Small Glowing Shard",    quantity = 6 },
            { itemId = 11139, name = "Large Glowing Shard",    quantity = 2 },
        },
    },
    {
        itemId = 248705,
        name = "Waylaid Crate: Journeyman Fabrics",
        tier = "Journeyman",
        category = "Fabrics",
        quality = 2,
        reqLevel = 10,
        favorReward = 20,
        silverPayout = 1000,
        fillOptions = {
            { itemId = 2997, name = "Bolt of Woolen Cloth", quantity = 6 },
            { itemId = 4305, name = "Bolt of Silk Cloth",   quantity = 10 },
            { itemId = 4233, name = "Cured Medium Hide",    quantity = 2 },
        },
    },
    {
        itemId = 248706,
        name = "Waylaid Crate: Journeyman Ingots",
        tier = "Journeyman",
        category = "Ingots",
        quality = 2,
        reqLevel = 10,
        favorReward = 20,
        silverPayout = 1000,
        fillOptions = {
            { itemId = 2842, name = "Silver Bar", quantity = 10 },
            { itemId = 3575, name = "Iron Bar",   quantity = 20 },
        },
    },
    {
        itemId = 248707,
        name = "Waylaid Crate: Journeyman Parts",
        tier = "Journeyman",
        category = "Parts",
        quality = 2,
        reqLevel = 10,
        favorReward = 20,
        silverPayout = 1000,
        fillOptions = {
            { itemId = 4371,  name = "Bronze Tube",          quantity = 8 },
            { itemId = 4375,  name = "Whirring Bronze Gizmo", quantity = 7 },
            { itemId = 4382,  name = "Bronze Framework",     quantity = 4 },
            { itemId = 10558, name = "Gold Power Core",      quantity = 45 },
        },
    },

    -- -------------------- EXPERT (Level 20+) --------------------
    {
        itemId = 248690,
        name = "Waylaid Crate: Earthly Expert Herbs",
        tier = "Expert",
        category = "Herbs",
        quality = 1,
        reqLevel = 20,
        favorReward = 15,
        silverPayout = 1500,
        fillOptions = {
            { itemId = 3357, name = "Liferoot",          quantity = 20 },
            { itemId = 3818, name = "Fadeleaf",          quantity = 10 },
            { itemId = 3821, name = "Goldthorn",         quantity = 10 },
            { itemId = 3358, name = "Khadgar's Whisker", quantity = 10 },
        },
    },
    {
        itemId = 248691,
        name = "Waylaid Crate: Flowering Expert Herbs",
        tier = "Expert",
        category = "Herbs",
        quality = 1,
        reqLevel = 20,
        favorReward = 15,
        silverPayout = 1500,
        fillOptions = {
            { itemId = 3819, name = "Wintersbite",  quantity = 10 },
            { itemId = 4625, name = "Firebloom",    quantity = 10 },
            { itemId = 8831, name = "Purple Lotus", quantity = 20 },
            { itemId = 8836, name = "Arthas' Tears", quantity = 10 },
        },
    },
    {
        itemId = 248692,
        name = "Waylaid Crate: Expert Ore",
        tier = "Expert",
        category = "Ore",
        quality = 1,
        reqLevel = 20,
        favorReward = 15,
        silverPayout = 1500,
        fillOptions = {
            { itemId = 2776, name = "Gold Ore",    quantity = 10 },
            { itemId = 3858, name = "Mithril Ore", quantity = 20 },
        },
    },
    {
        itemId = 248693,
        name = "Waylaid Crate: Expert Textiles",
        tier = "Expert",
        category = "Textiles",
        quality = 1,
        reqLevel = 20,
        favorReward = 15,
        silverPayout = 1500,
        fillOptions = {
            { itemId = 4338, name = "Mageweave Cloth", quantity = 40 },
            { itemId = 4234, name = "Heavy Leather",   quantity = 20 },
        },
    },
    {
        itemId = 248694,
        name = "Waylaid Crate: Expert Curiosities",
        tier = "Expert",
        category = "Curiosities",
        quality = 1,
        reqLevel = 20,
        favorReward = 15,
        silverPayout = 1500,
        fillOptions = {
            { itemId = 11137, name = "Vision Dust",            quantity = 20 },
            { itemId = 11135, name = "Greater Mystic Essence", quantity = 4 },
            { itemId = 11177, name = "Small Radiant Shard",    quantity = 6 },
            { itemId = 11178, name = "Large Radiant Shard",    quantity = 2 },
        },
    },
    {
        itemId = 248708,
        name = "Waylaid Crate: Expert Fabrics",
        tier = "Expert",
        category = "Fabrics",
        quality = 2,
        reqLevel = 20,
        favorReward = 30,
        silverPayout = 1500,
        fillOptions = {
            { itemId = 4339, name = "Bolt of Mageweave", quantity = 8 },
            { itemId = 4236, name = "Cured Heavy Hide",  quantity = 2 },
        },
    },
    {
        itemId = 248709,
        name = "Waylaid Crate: Expert Ingots",
        tier = "Expert",
        category = "Ingots",
        quality = 2,
        reqLevel = 20,
        favorReward = 30,
        silverPayout = 1500,
        fillOptions = {
            { itemId = 3577, name = "Gold Bar",    quantity = 10 },
            { itemId = 3859, name = "Steel Bar",   quantity = 15 },
            { itemId = 3860, name = "Mithril Bar", quantity = 20 },
        },
    },
    {
        itemId = 248710,
        name = "Waylaid Crate: Expert Parts",
        tier = "Expert",
        category = "Parts",
        quality = 2,
        reqLevel = 20,
        favorReward = 30,
        silverPayout = 1500,
        fillOptions = {
            { itemId = 4387,  name = "Iron Strut",       quantity = 8 },
            { itemId = 10559, name = "Mithril Tube",     quantity = 5 },
            { itemId = 10560, name = "Unstable Trigger", quantity = 12 },
            { itemId = 10561, name = "Mithril Casing",   quantity = 5 },
        },
    },

    -- -------------------- ARTISAN (Level 35+) --------------------
    {
        itemId = 248695,
        name = "Waylaid Crate: Earthly Artisan Herbs",
        tier = "Artisan",
        category = "Herbs",
        quality = 1,
        reqLevel = 35,
        favorReward = 20,
        silverPayout = 2000,
        fillOptions = {
            { itemId = 8838,  name = "Sungrass",       quantity = 20 },
            { itemId = 8839,  name = "Blindweed",      quantity = 10 },
            { itemId = 8845,  name = "Ghost Mushroom", quantity = 10 },
            { itemId = 13464, name = "Golden Sansam",  quantity = 10 },
            { itemId = 8846,  name = "Gromsblood",     quantity = 10 },
        },
    },
    {
        itemId = 248696,
        name = "Waylaid Crate: Flowering Artisan Herbs",
        tier = "Artisan",
        category = "Herbs",
        quality = 1,
        reqLevel = 35,
        favorReward = 20,
        silverPayout = 2000,
        fillOptions = {
            { itemId = 13463, name = "Dreamfoil",           quantity = 20 },
            { itemId = 13465, name = "Mountain Silversage", quantity = 20 },
            { itemId = 13466, name = "Plaguebloom",         quantity = 20 },
            { itemId = 13467, name = "Icecap",              quantity = 20 },
        },
    },
    {
        itemId = 248697,
        name = "Waylaid Crate: Artisan Ore",
        tier = "Artisan",
        category = "Ore",
        quality = 1,
        reqLevel = 35,
        favorReward = 20,
        silverPayout = 2000,
        fillOptions = {
            { itemId = 7911,  name = "Truesilver Ore", quantity = 10 },
            { itemId = 10620, name = "Thorium Ore",    quantity = 20 },
            { itemId = 11370, name = "Dark Iron Ore",  quantity = 20 },
        },
    },
    {
        itemId = 248698,
        name = "Waylaid Crate: Artisan Textiles",
        tier = "Artisan",
        category = "Textiles",
        quality = 1,
        reqLevel = 35,
        favorReward = 20,
        silverPayout = 2000,
        fillOptions = {
            { itemId = 14047, name = "Runecloth",      quantity = 40 },
            { itemId = 4304,  name = "Thick Leather",  quantity = 20 },
            { itemId = 8170,  name = "Rugged Leather", quantity = 20 },
        },
    },
    {
        itemId = 248699,
        name = "Waylaid Crate: Artisan Curiosities",
        tier = "Artisan",
        category = "Curiosities",
        quality = 1,
        reqLevel = 35,
        favorReward = 20,
        silverPayout = 2000,
        fillOptions = {
            { itemId = 11176, name = "Dream Dust",            quantity = 20 },
            { itemId = 11175, name = "Greater Nether Essence", quantity = 4 },
            { itemId = 14343, name = "Small Brilliant Shard", quantity = 6 },
            { itemId = 14344, name = "Large Brilliant Shard", quantity = 2 },
        },
    },
    {
        itemId = 248711,
        name = "Waylaid Crate: Artisan Fabrics",
        tier = "Artisan",
        category = "Fabrics",
        quality = 2,
        reqLevel = 35,
        favorReward = 40,
        silverPayout = 2000,
        fillOptions = {
            { itemId = 14048, name = "Bolt of Runecloth", quantity = 8 },
            { itemId = 8172,  name = "Cured Thick Hide",  quantity = 2 },
        },
    },
    {
        itemId = 248712,
        name = "Waylaid Crate: Artisan Ingots",
        tier = "Artisan",
        category = "Ingots",
        quality = 2,
        reqLevel = 35,
        favorReward = 40,
        silverPayout = 2000,
        fillOptions = {
            { itemId = 11371, name = "Dark Iron Bar",  quantity = 2 },
            { itemId = 6037,  name = "Truesilver Bar", quantity = 10 },
            { itemId = 12359, name = "Thorium Bar",    quantity = 20 },
        },
    },
    {
        itemId = 248713,
        name = "Waylaid Crate: Artisan Parts",
        tier = "Artisan",
        category = "Parts",
        quality = 2,
        reqLevel = 35,
        favorReward = 40,
        silverPayout = 2000,
        fillOptions = {
            { itemId = 15994, name = "Thorium Widget",         quantity = 5 },
            { itemId = 18631, name = "Truesilver Transformer", quantity = 5 },
            { itemId = 16000, name = "Thorium Tube",           quantity = 2 },
        },
    },
}

-- ============================================================================
-- Curated WoW: Forever Craftsman's Writs (Journeyman 75 / Expert 125 / Artisan 200 Rep)
-- Entries with verified writItemId resolve immediately from AH scan DBs.
-- Entries without a static writItemId (or any other "Craftsman's Writ: <Item>"
-- seen in live PCF / Auctionator scans) are dynamically discovered and bound.
-- ============================================================================

LL.SupplyDatabase.CRAFTSMAN_WRITS = {
    -- -------------------- JOURNEYMAN WRITS (75 Reputation) --------------------
    {
        writItemId = 264034,
        writName = "Craftsman's Writ: Shadow Goggles",
        tier = "Journeyman",
        repReward = 75,
        reqLevel = 10,
        targetItemId = 4373,
        targetItemName = "Shadow Goggles",
        quantity = 1,
        profession = "Engineering",
    },
    {
        writItemId = 264048,
        writName = "Craftsman's Writ: Blue Overalls",
        tier = "Journeyman",
        repReward = 75,
        reqLevel = 10,
        targetItemId = 6263,
        targetItemName = "Blue Overalls",
        quantity = 1,
        profession = "Tailoring",
    },
    {
        writItemId = 264049,
        writName = "Craftsman's Writ: Azure Silk Hood",
        tier = "Journeyman",
        repReward = 75,
        reqLevel = 10,
        targetItemId = 7048,
        targetItemName = "Azure Silk Hood",
        quantity = 1,
        profession = "Tailoring",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Dark Leather Tunic",
        tier = "Journeyman",
        repReward = 75,
        reqLevel = 10,
        targetItemId = 2315,
        targetItemName = "Dark Leather Tunic",
        quantity = 1,
        profession = "Leatherworking",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Heavy Quiver",
        tier = "Journeyman",
        repReward = 75,
        reqLevel = 10,
        targetItemId = 7371,
        targetItemName = "Heavy Quiver",
        quantity = 1,
        profession = "Leatherworking",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Big Bronze Knife",
        tier = "Journeyman",
        repReward = 75,
        reqLevel = 10,
        targetItemId = 3487,
        targetItemName = "Big Bronze Knife",
        quantity = 1,
        profession = "Blacksmithing",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Big Bronze Bomb",
        tier = "Journeyman",
        repReward = 75,
        reqLevel = 10,
        targetItemId = 4380,
        targetItemName = "Big Bronze Bomb",
        quantity = 4,
        profession = "Engineering",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Elixir of Defense",
        tier = "Journeyman",
        repReward = 75,
        reqLevel = 10,
        targetItemId = 3389,
        targetItemName = "Elixir of Defense",
        quantity = 4,
        profession = "Alchemy",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Free Action Potion",
        tier = "Journeyman",
        repReward = 75,
        reqLevel = 10,
        targetItemId = 5634,
        targetItemName = "Free Action Potion",
        quantity = 4,
        profession = "Alchemy",
    },

    -- -------------------- EXPERT WRITS (125 Reputation) --------------------
    {
        writItemId = 264029,
        writName = "Craftsman's Writ: Ornate Spyglass",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 5507,
        targetItemName = "Ornate Spyglass",
        quantity = 1,
        profession = "Engineering",
    },
    {
        writItemId = 264076,
        writName = "Craftsman's Writ: Wicked Mithril Blade",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 7961,
        targetItemName = "Wicked Mithril Blade",
        quantity = 1,
        profession = "Blacksmithing",
    },
    {
        writItemId = 264080,
        writName = "Craftsman's Writ: Mechanical Dragonling",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 4396,
        targetItemName = "Mechanical Dragonling",
        quantity = 1,
        profession = "Engineering",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Advanced Target Dummy",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 4392,
        targetItemName = "Advanced Target Dummy",
        quantity = 1,
        profession = "Engineering",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Mechanical Repair Kit",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 11590,
        targetItemName = "Mechanical Repair Kit",
        quantity = 2,
        profession = "Engineering",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Golden Scale Gauntlets",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 3842,
        targetItemName = "Golden Scale Gauntlets",
        quantity = 1,
        profession = "Blacksmithing",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Barbaric Gloves",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 5966,
        targetItemName = "Barbaric Gloves",
        quantity = 1,
        profession = "Leatherworking",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Wild Leather Shoulders",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 8214,
        targetItemName = "Wild Leather Shoulders",
        quantity = 1,
        profession = "Leatherworking",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Big Voodoo Mask",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 8201,
        targetItemName = "Big Voodoo Mask",
        quantity = 1,
        profession = "Leatherworking",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Big Voodoo Robe",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 8200,
        targetItemName = "Big Voodoo Robe",
        quantity = 1,
        profession = "Leatherworking",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Enchanted Mageweave Pouch",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 22248,
        targetItemName = "Enchanted Mageweave Pouch",
        quantity = 1,
        profession = "Tailoring",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Elixir of Agility",
        tier = "Expert",
        repReward = 125,
        reqLevel = 20,
        targetItemId = 8949,
        targetItemName = "Elixir of Agility",
        quantity = 4,
        profession = "Alchemy",
    },

    -- -------------------- ARTISAN WRITS (200 Reputation) --------------------
    {
        writItemId = 264139,
        writName = "Craftsman's Writ: Field Repair Bot 74A",
        tier = "Artisan",
        repReward = 200,
        reqLevel = 35,
        targetItemId = 18232,
        targetItemName = "Field Repair Bot 74A",
        quantity = 1,
        profession = "Engineering",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Runecloth Boots",
        tier = "Artisan",
        repReward = 200,
        reqLevel = 35,
        targetItemId = 13864,
        targetItemName = "Runecloth Boots",
        quantity = 1,
        profession = "Tailoring",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Rugged Armor Kit",
        tier = "Artisan",
        repReward = 200,
        reqLevel = 35,
        targetItemId = 15564,
        targetItemName = "Rugged Armor Kit",
        quantity = 4,
        profession = "Leatherworking",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Dark Iron Bomb",
        tier = "Artisan",
        repReward = 200,
        reqLevel = 35,
        targetItemId = 16005,
        targetItemName = "Dark Iron Bomb",
        quantity = 2,
        profession = "Engineering",
    },
    {
        writItemId = nil,
        writName = "Craftsman's Writ: Arcanite Skeleton Key",
        tier = "Artisan",
        repReward = 200,
        reqLevel = 35,
        targetItemId = 15872,
        targetItemName = "Arcanite Skeleton Key",
        quantity = 2,
        profession = "Blacksmithing",
    },
}

-- ============================================================================
-- Lookup Indices & Helpers
-- ============================================================================

local crateById = {}
local writById = {}
local writByTargetNameLower = {}
local writByWritNameLower = {}

local function RebuildIndices()
    crateById = {}
    for _, crate in ipairs(LL.SupplyDatabase.WAYLAID_CRATES) do
        if crate.itemId then
            crateById[crate.itemId] = crate
        end
    end

    writById = {}
    writByTargetNameLower = {}
    writByWritNameLower = {}
    for _, writ in ipairs(LL.SupplyDatabase.CRAFTSMAN_WRITS) do
        if writ.writItemId then
            writById[writ.writItemId] = writ
        end
        if type(writ.targetItemName) == "string" and writ.targetItemName ~= "" then
            writByTargetNameLower[writ.targetItemName:lower()] = writ
        end
        if type(writ.writName) == "string" and writ.writName ~= "" then
            writByWritNameLower[writ.writName:lower()] = writ
        end
    end
end

RebuildIndices()

function LL.SupplyDatabase.GetPlayerFactionInfo(factionOverride)
    local faction = factionOverride
    if not faction and _G.UnitFactionGroup then
        local ok, f = pcall(_G.UnitFactionGroup, "player")
        if ok and type(f) == "string" then
            faction = f
        end
    end
    if faction == "Horde" then
        return LL.SupplyDatabase.FACTIONS.Horde
    end
    return LL.SupplyDatabase.FACTIONS.Alliance
end

function LL.SupplyDatabase.GetWaylaidCrates()
    return LL.SupplyDatabase.WAYLAID_CRATES
end

function LL.SupplyDatabase.GetWaylaidCrateById(itemId)
    return itemId and crateById[itemId] or nil
end

function LL.SupplyDatabase.GetCraftsmanWrits()
    return LL.SupplyDatabase.CRAFTSMAN_WRITS
end

function LL.SupplyDatabase.GetCraftsmanWritById(writItemId)
    return writItemId and writById[writItemId] or nil
end

function LL.SupplyDatabase.GetCraftsmanWritByTargetName(targetName)
    if type(targetName) ~= "string" or targetName == "" then
        return nil
    end
    return writByTargetNameLower[targetName:lower()]
end

function LL.SupplyDatabase.GetCraftsmanWritByWritName(writName)
    if type(writName) ~= "string" or writName == "" then
        return nil
    end
    return writByWritNameLower[writName:lower()]
end

function LL.SupplyDatabase.InferWritTierAndRep(itemLevel, writItemId)
    local ilvl = tonumber(itemLevel) or 0
    if ilvl >= 46 then
        return "Artisan", LL.SupplyDatabase.WRIT_TIER_REP.Artisan, 35
    elseif ilvl >= 31 then
        return "Expert", LL.SupplyDatabase.WRIT_TIER_REP.Expert, 20
    elseif ilvl > 0 then
        return "Journeyman", LL.SupplyDatabase.WRIT_TIER_REP.Journeyman, 10
    end
    -- Fallback by WoW: Forever writ ID range when itemLevel is unavailable
    local id = tonumber(writItemId) or 0
    if id >= 264100 then
        return "Artisan", LL.SupplyDatabase.WRIT_TIER_REP.Artisan, 35
    elseif id >= 264060 then
        return "Expert", LL.SupplyDatabase.WRIT_TIER_REP.Expert, 20
    end
    return "Journeyman", LL.SupplyDatabase.WRIT_TIER_REP.Journeyman, 10
end
