Node7WardrobeConfig = {}

Node7WardrobeConfig.Debug = false

-- Commands are open by default. Set true only when you want ACE command gating.
Node7WardrobeConfig.UseAcePermissions = false
Node7WardrobeConfig.RequiredAce = 'node7.wardrobe.use'
Node7WardrobeConfig.AdminAce = 'node7.wardrobe.admin'

Node7WardrobeConfig.NotifyTitle = 'Wardrobe'
Node7WardrobeConfig.NotifyPosition = 'top'

Node7WardrobeConfig.MainCommand = 'wardrobe'
Node7WardrobeConfig.DressCommand = 'dress'
Node7WardrobeConfig.UndressCommand = 'undress'
Node7WardrobeConfig.EnableToggleCommands = true

-- Keeps full undress from removing body-critical categories.
-- Individual commands can still toggle these when the player explicitly asks.
Node7WardrobeConfig.SafeUndress = true
Node7WardrobeConfig.SafeUndressKeep = {
    pants = true,
    boots = true,
    shirts_full = true,
    skirts = true
}

-- RSG-style wardrobe commands mapped to node7-appearance clothing categories.
Node7WardrobeConfig.Categories = {
    { command = 'hat',              name = 'hat',                 category = 'hats',                 hash = 2569388135, label = 'Hat',              icon = 'hat-cowboy' },
    { command = 'shirt',            name = 'shirt',               category = 'shirts_full',          hash = 539411565,  label = 'Shirt',            icon = 'shirt' },
    { command = 'pants',            name = 'pants',               category = 'pants',                hash = 491541130,  label = 'Pants',            icon = 'user' },
    { command = 'boots',            name = 'boots',               category = 'boots',                hash = 2004797167, label = 'Boots',            icon = 'shoe-prints' },
    { command = 'coat',             name = 'coats',               category = 'coats',                hash = 3765252302, label = 'Coat',             icon = 'shirt' },
    { command = 'closedcoat',       name = 'closedcoats',         category = 'coats_closed',         hash = 107129908,  label = 'Closed Coat',      icon = 'shirt' },
    { command = 'gloves',           name = 'glove',               category = 'gloves',               hash = 3938320434, label = 'Gloves',           icon = 'mitten' },
    { command = 'poncho',           name = 'ponchos',             category = 'ponchos',              hash = 2937336075, label = 'Poncho',           icon = 'shirt' },
    { command = 'vest',             name = 'vest',                category = 'vests',                hash = 1214179380, label = 'Vest',             icon = 'vest' },
    { command = 'eyewear',          name = 'eyewear',             category = 'eyewear',              hash = 98860198,   label = 'Eyewear',          icon = 'glasses' },
    { command = 'belt',             name = 'belts',               category = 'belts',                hash = 2798728390, label = 'Belt',             icon = 'circle' },
    { command = 'cloak',            name = 'cloaks',              category = 'cloaks',               hash = 1008366797, label = 'Cloak',            icon = 'shirt' },
    { command = 'chaps',            name = 'chaps',               category = 'chaps',                hash = 822561179,  label = 'Chaps',            icon = 'user' },
    { command = 'mask',             name = 'masks',               category = 'masks',                hash = 1963323202, label = 'Mask',             icon = 'mask' },
    { command = 'neckwear',         name = 'neckwear',            category = 'neckwear',             hash = 1606587013, label = 'Neckwear',         icon = 'ribbon' },
    { command = 'accessories',      name = 'accessories',         category = 'accessories',          hash = 2044190614, label = 'Accessories',     icon = 'gem' },
    { command = 'gauntlets',        name = 'gauntlets',           category = 'gauntlets',            hash = 2446236448, label = 'Gauntlets',        icon = 'mitten' },
    { command = 'neckties',         name = 'neckties',            category = 'neckties',             hash = 2056714954, label = 'Neckties',         icon = 'ribbon' },
    { command = 'loadouts',         name = 'loadouts',            category = 'loadouts',             hash = 2206760584, label = 'Loadouts',         icon = 'briefcase' },
    { command = 'suspenders',       name = 'suspenders',          category = 'suspenders',           hash = 2272931063, label = 'Suspenders',       icon = 'grip-lines' },
    { command = 'satchels',         name = 'satchels',            category = 'satchels',             hash = 2488290598, label = 'Satchels',         icon = 'bag-shopping' },
    { command = 'gunbelt',          name = 'gunbelts',            category = 'gunbelts',             hash = 2603387785, label = 'Gunbelt',          icon = 'circle' },
    { command = 'buckle',           name = 'buckles',             category = 'belt_buckles',         hash = 4209578111, label = 'Buckle',           icon = 'circle-dot' },
    { command = 'skirt',            name = 'skirts',              category = 'skirts',               hash = 2699275135, label = 'Skirt',            icon = 'user' },
    { command = 'armor',            name = 'armor',               category = 'armor',                hash = 1927737204, label = 'Armor',            icon = 'shield' },
    { command = 'hairaccessories',  name = 'hair_accessories',    category = 'hair_accessories',     hash = 2391057066, label = 'Hair Accessory',   icon = 'user' },
    { command = 'leftring',         name = 'jewelry_rings_left',  category = 'jewelry_rings_left',   hash = 4050263331, label = 'Left Ring',        icon = 'ring' },
    { command = 'rightring',        name = 'jewelry_rings_right', category = 'jewelry_rings_right',  hash = 2053881099, label = 'Right Ring',       icon = 'ring' },
    { command = 'leftholster',      name = 'holster_left',        category = 'holsters_left',        hash = 3065385517, label = 'Left Holster',     icon = 'circle' },
    { command = 'rightholster',     name = 'holster_right',       category = 'holsters_right',       hash = 3118660097, label = 'Right Holster',    icon = 'circle' },
    { command = 'bootaccessories',  name = 'boot_accessories',    category = 'boot_accessories',     hash = 0,          label = 'Boot Accessories', icon = 'shoe-prints' },
    { command = 'spats',            name = 'spats',               category = 'spats',                hash = 0,          label = 'Spats',            icon = 'shoe-prints' },
    { command = 'badges',           name = 'badges',              category = 'badges',               hash = 0,          label = 'Badges',           icon = 'certificate' },
    { command = 'bracelets',        name = 'jewelry_bracelets',   category = 'jewelry_bracelets',    hash = 0,          label = 'Bracelets',        icon = 'circle' },
    { command = 'apron',            name = 'aprons',              category = 'aprons',               hash = 0,          label = 'Apron',            icon = 'shirt' },
    { command = 'sleeve',           name = 'sleeve',              category = 'shirts_full',          hash = 0,          label = 'Sleeves',          icon = 'shirt', wearable = 'closed_collar_rolled_sleeve' },
    { command = 'collar1',          name = 'collar1',             category = 'shirts_full',          hash = 0,          label = 'Open Rolled Collar', icon = 'shirt', wearable = 'open_collar_rolled_sleeve' },
    { command = 'collar2',          name = 'collar2',             category = 'shirts_full',          hash = 0,          label = 'Open Full Collar', icon = 'shirt', wearable = 'open_collar_full_sleeve' }
}
