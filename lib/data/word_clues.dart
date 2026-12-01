/// Rich repository and resolver for word search riddles and 1-line clues.
class WordClueService {
  WordClueService._();

  static final Map<String, String> _wordClues = {
    // Stage 1 & Food / Baking
    'CAT': 'Whiskered purring feline companion',
    'DOG': 'Loyal canine friend with a wagging tail',
    'BIRD': 'Feathered creature with soaring wings',
    'FISH': 'Finned swimmer navigating blue waters',
    'LION': 'Majestic roar echoing in the savanna',
    'TIGER': 'Fierce apex predator with amber stripes',
    'BEAR': 'Powerful forest beast fond of honeycomb',
    'WOLF': 'Pack hunter howling beneath the full moon',
    'FOX': 'Clever red-coated nocturnal forager',
    'DEER': 'Graceful herbivore with branching antlers',
    'APPLE': 'Crisp orchard fruit that keeps doctors away',
    'BANANA': 'Curved tropical snack rich in potassium',
    'ORANGE': 'Citrus sphere bursting with tangy juice',
    'GRAPE': 'Clustered vineyard fruit pressed for wine',
    'MANGO': 'Juicy golden king of tropical fruits',
    'PEACH': 'Velvety sweet stone fruit from summer orchards',
    'BERRY': 'Small sweet jewel plucked from thorny bushes',
    'LEMON': 'Bright yellow fruit with mouth-puckering zest',
    'MELON': 'Refreshing picnic slice brimming with seeds',
    'CHERRY': 'Glossy crimson pair often topping sundae treats',
    'MUFFIN': 'Sweet morning baked treat in a fluted paper cup',
    'COOKIE': 'Warm oven delight studded with melted chocolate chips',
    'BREAD': 'Daily staple crust risen from yeast and golden wheat',
    'PIE': 'Flaky pastry shell filled with spiced orchard fruit',
    'CAKE': 'Festive layered sponge crowned with swirl frosting',
    'DONUT': 'Glazed ring of fried pastry with sprinkles',
    'BAGEL': 'Chewy boiled ring boiled and baked with sesame',
    'CROISSANT': 'Buttery crescent layers flaky as morning dawn',
    'PANCAKE': 'Golden griddle disk drizzled in maple syrup',
    'WAFFLE': 'Crisp grid pattern trapping butter and sweet syrup',

    // Nature, Elements & Space
    'TREE': 'Rooted forest giant reaching leafy boughs skyward',
    'LEAF': 'Photosynthetic solar collector fluttering in the breeze',
    'RIVER': 'Winding ribbon of freshwater flowing toward the ocean',
    'OCEAN': 'Vast saline expanse covering most of planet Earth',
    'SUN': 'Radiant yellow dwarf star sustaining all earthly life',
    'MOON': 'Silver orbital satellite causing oceanic tides',
    'STAR': 'Twinkling thermonuclear beacon light-years away',
    'RAIN': 'Cloud droplets descending to quench thirsty soil',
    'WIND': 'Invisible atmospheric current rustling the branches',
    'SNOW': 'Hexagonal crystalline precipitation blanketing the ground',
    'EARTH': 'Our fragile blue marble harboring living wonders',
    'MARS': 'The dusty red planet bearing the giant Olympus Mons',
    'VENUS': 'Blistering shrouded neighbor glowing in morning sky',
    'SATURN': 'Gas colossus encircled by majestic icy rings',
    'JUPITER': 'Solar giant crowned with an eternal Great Red Spot',
    'GALAXY': 'Swirling cosmic spiral of a hundred billion stars',
    'COMET': 'Icy celestial wanderer trailing a luminous tail',
    'METEOR': 'Shooting trail of light igniting in our atmosphere',
    'NEBULA': 'Stellar nursery of glowing interstellar dust',
    'ORBIT': 'Curved gravitational trajectory through the cosmos',

    // Gems, Metals & Treasure
    'RUBY': 'Fiery red gemstone prized in royal crowns',
    'EMERALD': 'Vivid green crystal mined from deep emerald veins',
    'SAPPHIRE': 'Deep azure gem reflecting ocean depths',
    'DIAMOND': 'Hardest carbon jewel born under intense pressure',
    'OPAL': 'Iridescent stone shimmering with rainbow fire',
    'PEARL': 'Smooth lustrous treasure formed within an oyster shell',
    'TOPAZ': 'Golden-yellow gem sparkling with crystalline clarity',
    'AMETHYST': 'Royal purple quartz revered by ancient scholars',
    'GOLD': 'Malleable yellow precious metal that never tarnishes',
    'SILVER': 'Lustrous reflective metal forged into currency',
    'COPPER': 'Reddish-orange conductor turning patina green with age',
    'BRONZE': 'Ancient alloy of copper and tin forged for heroic statues',
    'TREASURE': 'Chest of gleaming wealth buried on a pirate isle',
    'JEWEL': 'Faceted stone polished to brilliant perfection',

    // Adventure, Ocean & Legends
    'ISLAND': 'Solitary landmass encircled by endless sapphire tides',
    'SHIP': 'Masted vessel charting unknown maritime horizons',
    'ANCHOR': 'Heavy iron hook securing vessels in choppy bays',
    'CORAL': 'Living marine structure sheltering colorful reefs',
    'WHALE': 'Gentle leviathan singing deep in abyssal trenches',
    'DOLPHIN': 'Playful aquatic mammal leaping over cresting waves',
    'SHARK': 'Streamlined oceanic hunter with cartilage fins',
    'COMPASS': 'Magnetic needle pointing true north across open seas',
    'MAP': 'Parchment grid guiding travelers to secret coordinates',
    'SWORD': 'Honed steel blade forged for valiant knights',
    'SHIELD': 'Defensive barrier bearing heraldic clan crests',
    'HELMET': 'Armored headwear protecting warriors in battle',
    'CASTLE': 'Stone fortress with battlements, moats, and drawbridges',
    'KNIGHT': 'Chivalrous warrior bound by vows of honor and courage',
    'DRAGON': 'Mythical winged reptile breathing searing inferno',
    'PHARAOH': 'Ancient Egyptian sovereign resting in stone pyramids',
    'PYRAMID': 'Monumental four-sided stone tomb rising from desert dunes',
    'SPHINX': 'Limestone riddle guardian with lion body and regal head',
    'TEMPLE': 'Sacred sanctuary constructed of carved marble pillars',
    'AURORA': 'Celestial dancing ribbons of green and violet light',
  };

  /// Returns a concise 1-line clue or riddle for [word].
  /// Falls back to a clean category or letter-based description if not explicitly listed.
  static String getClue(String word, {String? category}) {
    final upper = word.toUpperCase().trim();
    if (_wordClues.containsKey(upper)) {
      return _wordClues[upper]!;
    }

    final cat = (category != null && category.isNotEmpty) ? category : 'Mystery';
    final len = upper.length;
    final firstChar = upper.isNotEmpty ? upper[0] : '';
    final lastChar = upper.isNotEmpty ? upper[upper.length - 1] : '';

    return 'A $len-letter $cat puzzle term starting with "$firstChar" and ending with "$lastChar".';
  }

  /// Returns a masked display string for riddle mode (e.g. "_ _ _ _ (4)")
  static String getMaskedSpelling(String word) {
    final clean = word.trim();
    if (clean.isEmpty) return '';
    return '${List.filled(clean.length, '●').join(' ')} (${clean.length})';
  }
}
