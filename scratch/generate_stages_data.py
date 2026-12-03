import json

stages_info = [
    # 1 - 10
    (1, "Baking", "🍪", "0xFFE91E63", ["CAKE", "COOKIE", "BREAD", "PIE", "DONUT", "MUFFIN", "PASTRY", "FLOUR", "SUGAR", "BAKER", "OVEN", "CREAM", "TART", "CRUST", "SCONE", "WAFFLE"]),
    (2, "Animals", "🦁", "0xFFF59E0B", ["LION", "TIGER", "BEAR", "WOLF", "ZEBRA", "PANDA", "DEER", "FOX", "MONKEY", "CAMEL", "EAGLE", "SHARK", "HORSE", "OTTER", "KOALA", "RABBIT"]),
    (3, "Sports", "⚽", "0xFF0288D1", ["SOCCER", "TENNIS", "HOCKEY", "RUGBY", "CRICKET", "BOXING", "GOLF", "SKATING", "SKIING", "SURFING", "JUDO", "KARATE", "ROWING", "ARCHERY", "DIVING", "POLO"]),
    (4, "Space", "🚀", "0xFF8B5CF6", ["STAR", "MOON", "PLANET", "COMET", "ORBIT", "ROCKET", "MARS", "VENUS", "SUN", "GALAXY", "NEBULA", "METEOR", "SOLAR", "COSMOS", "LUNAR", "APOLLO"]),
    (5, "Tropical", "🌴", "0xFF00796B", ["PALM", "BEACH", "ISLAND", "MANGO", "COCONUT", "OCEAN", "CORAL", "BREEZE", "SUNNY", "LAGOON", "PAPAYA", "GUAVA", "RESORT", "SHORE", "SURF", "TIDE"]),
    (6, "Music", "🎸", "0xFF5E35B1", ["SONG", "GUITAR", "PIANO", "DRUM", "VIOLIN", "FLUTE", "RHYTHM", "CHORD", "TEMPO", "BEAT", "HARP", "BRASS", "CELLO", "MELODY", "TUNE", "OPERA"]),
    (7, "Flowers", "🌸", "0xFFD81B60", ["ROSE", "TULIP", "DAISY", "ORCHID", "LILY", "LOTUS", "JASMINE", "VIOLET", "POPPY", "PETAL", "BLOOM", "GARDEN", "FLOWER", "BLOSSOM", "IRIS", "PEONY"]),
    (8, "Weather", "⚡", "0xFF0097A7", ["RAIN", "STORM", "WIND", "CLOUD", "SNOW", "THUNDER", "LIGHTNING", "FROST", "BREEZE", "CHILL", "HAIL", "CLIMATE", "TEMP", "SUNSHINE", "SHOWER", "WARMTH"]),
    (9, "Candy", "🍬", "0xFFC2185B", ["SWEET", "CANDY", "CHOCOLATE", "FUDGE", "TOFFEE", "CARAMEL", "GUMMY", "JELLY", "LOLLIPOP", "TAFFY", "SUGAR", "MINTS", "LICORICE", "HONEY", "SYRUP", "BONBON"]),
    (10, "Gems", "💎", "0xFF1E88E5", ["DIAMOND", "RUBY", "EMERALD", "SAPPHIRE", "TOPAZ", "OPAL", "JADE", "PEARL", "QUARTZ", "CRYSTAL", "GARNET", "AMBER", "JEWEL", "GOLD", "SILVER", "PLATINUM"]), # Milestone 10

    # 11 - 20
    (11, "Coffee", "☕", "0xFF6D4C41", ["LATTE", "MOCHA", "ESPRESSO", "BREW", "ROAST", "BEANS", "CAFE", "STEAM", "CUP", "AROMA", "FOAM", "DRIP", "CHAI", "CREAM", "SUGAR", "BARISTA"]),
    (12, "Dinosaurs", "🦖", "0xFF388E3C", ["FOSSIL", "BONE", "RAPTOR", "TREX", "FANG", "CLAW", "SCALE", "JURASSIC", "ARMOR", "TAIL", "EGG", "NEST", "ROAR", "HUNT", "PREY", "HERB"]),
    (13, "Fashion", "👠", "0xFF8E24AA", ["DRESS", "SHIRT", "SHOES", "BOOTS", "JACKET", "SCARF", "BELT", "PANTS", "COAT", "HAT", "RING", "GLOVE", "STYLE", "TREND", "MODEL", "FABRIC"]),
    (14, "Magic", "🎩", "0xFF4527A0", ["WAND", "SPELL", "POTION", "WIZARD", "CHARM", "CLOAK", "HAT", "CURSE", "MYSTIC", "ORB", "CRYSTAL", "ENCHANT", "FLY", "BROOM", "SECRET", "RUNE"]),
    (15, "Cinema", "🍿", "0xFFC62828", ["MOVIE", "FILM", "ACTOR", "SCENE", "CAMERA", "TICKET", "POPCORN", "SCREEN", "DIRECTOR", "ACTION", "DRAMA", "COMEDY", "ROLE", "STAGE", "STAR", "STUDIO"]),
    (16, "Travel", "🗺️", "0xFF00838F", ["MAP", "HOTEL", "FLIGHT", "PASSPORT", "TOUR", "PACK", "LUGGAGE", "TRIP", "VOYAGE", "GUIDE", "VISIT", "SIGHTS", "ROUTE", "CRUISE", "TRAIN", "TICKET"]),
    (17, "Castle", "🏰", "0xFF3949AB", ["KING", "QUEEN", "TOWER", "KNIGHT", "SWORD", "SHIELD", "THRONE", "CROWN", "GATE", "MOAT", "WALL", "ROYAL", "GUARD", "PRINCE", "REALM", "ARMOR"]),
    (18, "Ocean", "🐬", "0xFF0277BD", ["WHALE", "SHARK", "DOLPHIN", "OCTOPUS", "CORAL", "JELLYFISH", "SEAL", "TIDE", "WAVE", "CURRENT", "SUBMARINE", "DIVER", "ANEMONE", "SHELL", "PEARL", "REEF"]),
    (19, "Autumn", "🍂", "0xFFE65100", ["LEAF", "PUMPKIN", "ACORN", "HARVEST", "ORANGE", "CHILL", "CIDER", "SWEATER", "CRISP", "WIND", "GOLDEN", "BROWN", "SEASON", "FROST", "SQUASH", "WOODS"]),
    (20, "Heroes", "🦸", "0xFF1565C0", ["SUPER", "BRAVE", "POWER", "SHIELD", "CAPE", "FLIGHT", "SPEED", "HERO", "JUSTICE", "VALOR", "STRENGTH", "SAVE", "RESCUE", "DEFEND", "LEGEND", "CHAMPION"]), # Milestone 20

    # 21 - 30
    (21, "Wild West", "🤠", "0xFF8D6E63", ["COWBOY", "HORSE", "RANCH", "BOOTS", "SPUR", "SADDLE", "ROPE", "SALOON", "DESERT", "CANYON", "SHERIFF", "BADGE", "WAGON", "DUST", "TRAIL", "SUNSET"]),
    (22, "Fantasy", "🐉", "0xFF7E57C2", ["DRAGON", "ELF", "DWARF", "FAIRY", "GNOME", "GOBLIN", "GIANT", "MYTH", "LEGEND", "SWORD", "MAGIC", "CAVERN", "FOREST", "QUEST", "REALM", "BEAST"]),
    (23, "Library", "📚", "0xFF2E7D32", ["BOOK", "NOVEL", "STORY", "PAGE", "READ", "SHELF", "AUTHOR", "CHAPTER", "QUIET", "WORDS", "COVER", "INK", "POEM", "TALE", "PAPER", "STUDY"]),
    (24, "Comics", "💬", "0xFFEF6C00", ["PANEL", "ACTION", "BOOM", "POW", "HERO", "VILLAIN", "SKETCH", "DRAW", "COLOR", "STRIP", "BUBBLE", "EPIC", "PAGE", "INK", "ARTIST", "SERIES"]),
    (25, "Medieval", "🛡️", "0xFF424242", ["KNIGHT", "SHIELD", "ARMOR", "SWORD", "BOW", "ARROW", "SPEAR", "HELMET", "HORSE", "BATTLE", "HONOR", "SIEGE", "DUEL", "CAMP", "FORGE", "BANNER"]),
    (26, "Jungle", "🐒", "0xFF2E7D32", ["VINE", "TREE", "MONKEY", "PARROT", "SNAKE", "JAGUAR", "RIVER", "CANOPY", "RAIN", "TROPIC", "SHADOW", "LEAF", "GREEN", "WILD", "TRAIL", "HUMID"]),
    (27, "Art", "🎨", "0xFFAD1457", ["PAINT", "BRUSH", "CANVAS", "SKETCH", "COLOR", "DRAW", "SHADE", "EASEL", "OIL", "WATER", "GALLERY", "SCULPT", "MUSEUM", "PORTRAIT", "FRAME", "DESIGN"]),
    (28, "Games", "🧩", "0xFFD32F2F", ["PUZZLE", "CHESS", "BOARD", "DICE", "CARD", "TILES", "PLAYER", "MOVE", "SCORE", "WIN", "ROUND", "STRATEGY", "PIECE", "CHECK", "SOLVE", "LEVEL"]),
    (29, "Time", "⏰", "0xFF1976D2", ["CLOCK", "HOUR", "MINUTE", "SECOND", "WATCH", "PAST", "FUTURE", "TODAY", "YEAR", "MONTH", "DAY", "DAWN", "DUSK", "NOON", "NIGHT", "CYCLE"]),
    (30, "Monuments", "🏛️", "0xFF00695C", ["TEMPLE", "PYRAMID", "TOWER", "BRIDGE", "STATUE", "PILLAR", "ARCH", "DOME", "ARENA", "PALACE", "COLISEUM", "STONE", "MARBLE", "RUINS", "HISTORIC", "EMPIRE"]), # Milestone 30

    # 31 - 40
    (31, "Forest", "🌲", "0xFF1B5E20", ["PINE", "OAK", "BARK", "BRANCH", "WOODS", "TRAIL", "MOSS", "FERN", "DEER", "OWL", "RIVER", "CANOPY", "ROOTS", "SHADE", "GROVE", "TIMBER"]),
    (32, "Desserts", "🍨", "0xFFAD1457", ["SUNDAE", "PARFAIT", "GELATO", "SORBET", "SHAKE", "FROST", "SYRUP", "CHERRY", "VANILLA", "BERRY", "FUDGE", "CONE", "SCOOP", "SWEET", "FROZEN", "TREAT"]),
    (33, "Insects", "🦋", "0xFFF57F17", ["BUTTERFLY", "BEE", "ANT", "MOTH", "BEETLE", "CRICKET", "DRAGONFLY", "WASP", "HORNET", "LADYBUG", "WING", "POLLEN", "HIVE", "NECTAR", "CRAWL", "BUG"]),
    (34, "Cars", "🏎️", "0xFFC62828", ["ENGINE", "WHEEL", "TIRE", "SPEED", "BRAKE", "GEAR", "RACE", "DRIVE", "TRACK", "MOTOR", "TURBO", "ROAD", "STEER", "PEDAL", "PISTON", "AUTO"]),
    (35, "Pirates", "🏴‍☠️", "0xFF37474F", ["SHIP", "SAIL", "ISLAND", "MAP", "GOLD", "CHEST", "SWORD", "CANNON", "CAPTAIN", "FLAG", "BOOTY", "PARROT", "ANCHOR", "DECK", "TREASURE", "CREW"]),
    (36, "Robots", "🤖", "0xFF546E7A", ["GEAR", "WIRE", "METAL", "CHIP", "CIRCUIT", "POWER", "BATTERY", "LASER", "SENSOR", "ARM", "MOTOR", "BOT", "PROGRAM", "CORE", "DRIVE", "STEEL"]),
    (37, "Fruits", "🍓", "0xFFE53935", ["APPLE", "BANANA", "BERRY", "PEACH", "GRAPE", "MELON", "LEMON", "LIME", "ORANGE", "CHERRY", "PLUM", "PEAR", "FIG", "KIWI", "BERRY", "JUICE"]),
    (38, "Amusement", "🎡", "0xFF8E24AA", ["COASTER", "WHEEL", "RIDE", "PARK", "TICKET", "TENT", "GAMES", "FUN", "PRIZE", "SLIDE", "FAIR", "CARNIVAL", "CLOWN", "BALLOON", "MUSIC", "JOY"]),
    (39, "Winter", "❄️", "0xFF00ACC1", ["ICE", "SNOW", "COLD", "BLIZZARD", "FROST", "CHILL", "COAT", "BOOTS", "GLOVES", "SLED", "SKATE", "SKI", "SCARF", "WHITE", "GLACIER", "FREEZE"]),
    (40, "Galaxies", "🌌", "0xFF4A148C", ["ANDROMEDA", "SPIRAL", "MILKYWAY", "CLUSTER", "DUST", "LIGHT", "SPACE", "COSMIC", "STARS", "DARK", "MATTER", "EXPAND", "ENERGY", "ORBIT", "GRAVITY", "INFINITY"]), # Milestone 40

    # 41 - 50
    (41, "Vegetables", "🥕", "0xFF2E7D32", ["CARROT", "POTATO", "TOMATO", "ONION", "GARLIC", "PEPPER", "BEANS", "PEAS", "CORN", "CELERY", "BROCCOLI", "SPINACH", "LETTUCE", "RADISH", "BEET", "GREENS"]),
    (42, "Boats", "⛵", "0xFF0277BD", ["YACHT", "CANOE", "KAYAK", "FERRY", "SAIL", "OAR", "MAST", "ANCHOR", "WAVE", "PORT", "CAPTAIN", "VOYAGE", "DECK", "RIVER", "LAKE", "FLOAT"]),
    (43, "Camping", "⛺", "0xFF4E342E", ["TENT", "FIRE", "WOOD", "TRAIL", "PACK", "STOVE", "HIKE", "BOOTS", "STARS", "SLEEP", "NATURE", "MARSH", "CAMP", "GUIDE", "COMPASS", "FOREST"]),
    (44, "Aviation", "✈️", "0xFF1565C0", ["AIRPLANE", "PILOT", "WING", "JET", "TAXI", "RUNWAY", "TOWER", "ALTITUDE", "RADAR", "FLIGHT", "SKY", "CABIN", "TURBINE", "CLOUD", "LAND", "TAKEOFF"]),
    (45, "Circus", "🎪", "0xFFD81B60", ["TENT", "ACROBAT", "JUGGLE", "LION", "RING", "CLOWN", "TRAPEZE", "MAGIC", "APPLAUSE", "PERFORM", "ROPE", "COSTUME", "CHEER", "SHOW", "STAGE", "LIGHTS"]),
    (46, "Underground", "⛏️", "0xFF5D4037", ["MINE", "CAVE", "TUNNEL", "ROCK", "STONE", "GOLD", "ORE", "PICK", "HELMET", "LANTERN", "COAL", "DEPTH", "EARTH", "DIG", "MINER", "QUARRY"]),
    (47, "Pet Shop", "🐶", "0xFFE65100", ["PUPPY", "KITTEN", "HAMSTER", "BIRD", "FISH", "CAGE", "LEASH", "COLLAR", "FOOD", "TOY", "BONE", "TREAT", "PAW", "BARK", "MEOW", "FUR"]),
    (48, "Bikes", "🚲", "0xFF00897B", ["PEDAL", "CHAIN", "WHEEL", "FRAME", "BRAKE", "SEAT", "HELMET", "RIDE", "PATH", "ROAD", "TRAIL", "GEAR", "PUMP", "CYCLIST", "TOUR", "SPOKE"]),
    (49, "Detectives", "🕵️", "0xFF37474F", ["CLUE", "MYSTERY", "CRIME", "PROOF", "SOLVE", "TRACK", "MAGNIFY", "SHADOW", "SECRET", "AGENT", "CODE", "HINT", "NOTE", "GUILTY", "CASE", "SEARCH"]),
    (50, "Treasure", "💰", "0xFFF9A825", ["GOLD", "COIN", "JEWEL", "CHEST", "MAP", "RUBY", "RICH", "LOOT", "HOARD", "CROWN", "SILVER", "VAULT", "FORTUNE", "WEALTH", "ISLAND", "SECRET"]), # Milestone 50

    # 51 - 60
    (51, "Hospital", "🏥", "0xFFC2185B", ["DOCTOR", "NURSE", "CLINIC", "HEAL", "MEDICINE", "CARE", "HEART", "PULSE", "BED", "WARD", "CURE", "PATIENT", "BANDAGE", "HEALTH", "SURGEON", "RESCUE"]),
    (52, "Kitchen", "🍳", "0xFFEF6C00", ["PAN", "POT", "KNIFE", "SPOON", "FORK", "STOVE", "OVEN", "CHEF", "COOK", "CHOP", "BOIL", "FRY", "BAKE", "SPICE", "PLATE", "DISH"]),
    (53, "Birds", "🦜", "0xFF2E7D32", ["EAGLE", "HAWK", "FALCON", "ROBIN", "SPARROW", "PARROT", "DOVE", "SWAN", "DUCK", "GOOSE", "NEST", "FEATHER", "BEAK", "WING", "SONG", "FLY"]),
    (54, "Toys", "🧸", "0xFF7B1FA2", ["DOLL", "TRAIN", "BLOCKS", "ROBOT", "TEDDY", "PUZZLE", "CAR", "BALL", "GAME", "KITE", "TOP", "PLAY", "SHARE", "SMILE", "BOX", "FUN"]),
    (55, "Jewelry", "💍", "0xFF1E88E5", ["RING", "NECKLACE", "BRACELET", "CHAIN", "GEM", "GOLD", "SILVER", "PEARL", "DIAMOND", "EAR", "BROOCH", "PENDANT", "SHINE", "CHARM", "POLISH", "LUXURY"]),
    (56, "Volcanoes", "🌋", "0xFFD32F2F", ["LAVA", "MAGMA", "ASH", "CRATER", "SMOKE", "ERUPT", "ROCK", "HEAT", "FIRE", "CONE", "VENT", "MELT", "BLAST", "EARTH", "PEAK", "ACTIVE"]),
    (57, "School", "🎒", "0xFF1565C0", ["BOOK", "PEN", "DESK", "TEACHER", "CLASS", "GRADE", "LEARN", "STUDY", "MATH", "WRITE", "PENCIL", "RULER", "BELL", "RECESS", "BAG", "EXAM"]),
    (58, "Garden", "🪴", "0xFF43A047", ["SOIL", "SEED", "SPROUT", "WATER", "PLANT", "LEAF", "GREEN", "GROW", "POT", "ROOT", "SUN", "HOE", "RAKE", "HOSE", "BLOOM", "TENDER"]),
    (59, "Reptiles", "🦎", "0xFF558B2F", ["LIZARD", "GECKO", "IGUANA", "SNAKE", "TURTLE", "CROCODILE", "ALLIGATOR", "CHAMELEON", "SCALE", "COLD", "SUN", "EGG", "CREEP", "SWAMP", "TAIL", "FANG"]),
    (60, "Atlantis", "🔱", "0xFF00838F", ["TRIDENT", "LOST", "CITY", "OCEAN", "ANCIENT", "DEPTH", "TEMPLE", "RUINS", "AQUA", "MERMAID", "PEARL", "MAGIC", "EMPIRE", "MYTH", "SUBMERGED", "GOLD"]), # Milestone 60

    # 61 - 70
    (61, "Carnival", "🎪", "0xFFAD1457", ["MASK", "DANCE", "COSTUME", "MUSIC", "PARADE", "DRUM", "STREET", "FEAST", "CROWD", "COLOR", "FLOAT", "CONFETTI", "SAMBA", "NIGHT", "PARTY", "FESTIVAL"]),
    (62, "Mythology", "⚡", "0xFF6A1B9A", ["ZEUS", "HERA", "THOR", "ODIN", "LOKI", "ARES", "APOLLO", "TITAN", "GOD", "MYTH", "LEGEND", "OLYMPUS", "DIVINE", "TEMPLE", "CHAOS", "FATE"]),
    (63, "Subway", "🚇", "0xFF0277BD", ["TRAIN", "TRACK", "TUNNEL", "STATION", "TICKET", "METRO", "RAIL", "PLATFORM", "RIDE", "CITY", "COMMUTE", "LINE", "MAP", "TRANSIT", "SPEED", "CAR"]),
    (64, "Photography", "📷", "0xFF455A64", ["CAMERA", "LENS", "FLASH", "PHOTO", "PICTURE", "FOCUS", "ZOOM", "IMAGE", "CLICK", "SHUTTER", "FILTER", "LIGHT", "FRAME", "PRINT", "ALBUM", "SHOT"]),
    (65, "Bridges", "🌉", "0xFFC2185B", ["ARCH", "BEAM", "CABLE", "STEEL", "RIVER", "CROSS", "SPAN", "TOWER", "SUSPEND", "WATER", "ROAD", "HIGHWAY", "CONNECT", "PILLAR", "STRONG", "VIEW"]),
    (66, "Cosmetics", "💄", "0xFFD81B60", ["LIPSTICK", "BLUSH", "POWDER", "BRUSH", "MASCARA", "MIRROR", "SHADE", "SKIN", "GLOW", "CREAM", "BEAUTY", "PERFUME", "SCENT", "SALON", "STYLE", "SMOOTH"]),
    (67, "Farming", "🚜", "0xFF689F38", ["TRACTOR", "FIELD", "CROP", "BARN", "GRAIN", "WHEAT", "HAY", "COW", "HORSE", "PLOW", "HARVEST", "SILO", "FARMER", "LAND", "SUNRISE", "RURAL"]),
    (68, "Castaways", "🏝️", "0xFF0097A7", ["RAFT", "ISLAND", "DRIFT", "SURVIVE", "SIGNAL", "FIRE", "SHELL", "WATER", "COCONUT", "SEARCH", "SHORE", "HOPE", "STRAND", "RESCUE", "SAIL", "HUT"]),
    (69, "Monsters", "👾", "0xFF673AB7", ["CREATURE", "BEAST", "CLAW", "FANG", "SHADOW", "NIGHT", "ROAR", "SPOOK", "MYSTERY", "CAVE", "GIANT", "SCARY", "LEGEND", "WILD", "STALK", "HORROR"]),
    (70, "Cosmos", "🪐", "0xFF3F51B5", ["SATURN", "RINGS", "NEPTUNE", "ORBIT", "GRAVITY", "PROBE", "RADIO", "SIGNAL", "VOYAGER", "EXPLORE", "DISTANCE", "COLD", "DEEP", "SPACE", "PLANET", "SOLAR"]), # Milestone 70

    # 71 - 80
    (71, "Pottery", "🏺", "0xFF8D6E63", ["CLAY", "WHEEL", "VASE", "POT", "KILN", "GLAZE", "SHAPE", "MOLD", "BAKE", "ART", "CRAFT", "VESSEL", "BOWL", "URN", "EARTH", "SPIN"]),
    (72, "Ice Cream", "🍦", "0xFFEC407A", ["SCOOP", "CONE", "FLAVOR", "CHOCOLATE", "VANILLA", "BERRY", "SPRINKLES", "COLD", "SWEET", "CREAM", "FREEZE", "TREAT", "CUP", "MELT", "SUMMER", "SYRUP"]),
    (73, "Archery", "🏹", "0xFF558B2F", ["BOW", "ARROW", "TARGET", "BULLSEYE", "QUIVER", "AIM", "SHOOT", "STRING", "FEATHER", "RANGE", "ACCURACY", "HIT", "PULL", "DISTANCE", "SKILL", "FLIGHT"]),
    (74, "Stationery", "✏️", "0xFFF57C00", ["PENCIL", "PEN", "ERASER", "RULER", "PAPER", "NOTE", "PAD", "CLIP", "TAPE", "GLUE", "FOLDER", "STAMP", "INK", "STAPLER", "WRITE", "DESK"]),
    (75, "Glaciers", "🏔️", "0xFF00ACC1", ["ICE", "FROST", "COLD", "SNOW", "PEAK", "MOUNTAIN", "CREVASSE", "FREEZE", "ARCTIC", "WHITE", "SLOPE", "WINTER", "CHILL", "MASSIVE", "CLIMB", "ALPINE"]),
    (76, "Ballet", "🩰", "0xFFAB47BC", ["DANCE", "MUSIC", "STAGE", "SHOES", "SPIN", "GRACE", "LEAP", "TUTU", "OPERA", "BALANCE", "SHOW", "BOW", "ART", "THEATER", "PERFORM", "STEP"]),
    (77, "Oasis", "🏜️", "0xFFFFA000", ["DESERT", "WATER", "PALM", "SAND", "DUNES", "CAMEL", "CARAVAN", "SUN", "HEAT", "SPRING", "GREEN", "REST", "SHADE", "TRAVEL", "MIRAGE", "REFRESH"]),
    (78, "Beekeeping", "🐝", "0xFFFBC02D", ["HIVE", "HONEY", "COMB", "QUEEN", "WORKER", "BUZZ", "POLLEN", "FLOWERS", "SWEET", "STING", "WAX", "SMOKER", "SUIT", "BEE", "NECTAR", "SWARM"]),
    (79, "Knights", "⚔️", "0xFF455A64", ["VALOR", "CHIVALRY", "HONOR", "SWORD", "SHIELD", "ARMOR", "HORSE", "LANCE", "QUEST", "OATH", "KING", "DEFEND", "CASTLE", "BATTLE", "NOBLE", "ROYAL"]),
    (80, "Pyramids", "🐫", "0xFFE65100", ["PHARAOH", "TOMB", "GOLD", "SAND", "EGYPT", "NILE", "MUMMY", "STONE", "SPHINX", "DESERT", "HIEROGLYPH", "TREASURE", "ANCIENT", "DYNASTY", "CURSE", "SUN"]), # Milestone 80

    # 81 - 90
    (81, "Circuits", "🔌", "0xFF00897B", ["WIRE", "POWER", "VOLT", "AMPERE", "SWITCH", "BOARD", "CHIP", "ENERGY", "LIGHT", "CURRENT", "SOCKET", "PLUG", "CABLE", "ELECTRON", "RELAY", "FUSE"]),
    (82, "Renaissance", "📜", "0xFF5D4037", ["ART", "SCHOLAR", "PAINT", "INVENT", "DAWN", "ITALY", "POEM", "WRITE", "GENIUS", "SCIENTIST", "STUDY", "CANVAS", "DESIGN", "DISCOVER", "BOOK", "PRINT"]),
    (83, "Constellations", "✨", "0xFF5E35B1", ["ORION", "URSA", "TAURUS", "LEO", "CASSIOPEIA", "CYGNUS", "PEGASUS", "STARS", "SKY", "NIGHT", "ZODIAC", "MAP", "SHINE", "COSMIC", "BRIGHT", "PATTERN"]),
    (84, "Chemistry", "🧪", "0xFF009688", ["ATOM", "BOND", "ELEMENT", "ACID", "BASE", "TEST", "TUBE", "REACTION", "FLASK", "LAB", "MOLECULE", "GAS", "LIQUID", "SOLID", "SCIENCE", "MIX"]),
    (85, "Geology", "🪨", "0xFF795548", ["ROCK", "MINERAL", "FOSSIL", "CRUST", "EARTH", "CORE", "PLATE", "MANTLE", "SEDIMENT", "GRANITE", "BASALT", "CRYSTAL", "STRATA", "FAULT", "STONE", "QUARRY"]),
    (86, "Rainforest", "🦜", "0xFF1B5E20", ["CANOPY", "BIODIVERSE", "TOUCAN", "JAGUAR", "AMAZON", "FERN", "RIVER", "TROPIC", "HUMID", "GREEN", "TREE", "OXYGEN", "HABITAT", "SPECIES", "EXOTIC", "WILD"]),
    (87, "Naval", "⚓", "0xFF0D47A1", ["ADMIRAL", "FLEET", "CRUISER", "RADAR", "SONAR", "SAILOR", "HARBOR", "ANCHOR", "COMMAND", "VOYAGE", "OCEAN", "FLAGSHIP", "VESSEL", "DECK", "STORM", "MARITIME"]),
    (88, "Fairy Tales", "🧚", "0xFFC2185B", ["CASTLE", "PRINCESS", "WISH", "MAGIC", "FOREST", "SPELL", "MIRROR", "CROWN", "DRAGON", "KNIGHT", "HAPPY", "TALE", "APPLE", "BEAST", "CHARM", "GOLDEN"]),
    (89, "Balloons", "🎈", "0xFFE91E63", ["AIR", "FLOAT", "BASKET", "SKY", "FLIGHT", "COLOR", "DRIFT", "GAS", "RISE", "VIEW", "HORIZON", "WIND", "CLOUD", "JOURNEY", "FESTIVAL", "SUNSHINE"]),
    (90, "Aurora", "🌌", "0xFF00B0FF", ["BOREALIS", "GREEN", "PURPLE", "LIGHT", "NIGHT", "POLAR", "ARCTIC", "SKY", "GLOW", "SOLAR", "WIND", "MAGNETIC", "SHIMMER", "COLD", "WAVE", "BEAUTY"]), # Milestone 90

    # 91 - 100
    (91, "Canyons", "🏜️", "0xFFD84315", ["RIVER", "CARVE", "CLIFF", "RED", "ROCK", "DEPTH", "PLATEAU", "VALLEY", "GORGE", "SUNSET", "ECHO", "TRAIL", "DESERT", "STRATA", "NATURAL", "SCENIC"]),
    (92, "Coral Reef", "🪸", "0xFF00BFA5", ["ANEMONE", "CLOWNFISH", "CORAL", "SPONGE", "POLYP", "OCEAN", "BARRIER", "COLOR", "AQUATIC", "MARINE", "SHELL", "WATER", "TROPICAL", "DIVE", "FISH", "LAGOON"]),
    (93, "Spices", "🌶️", "0xFFC2185B", ["PEPPER", "CINNAMON", "CLOVE", "NUTMEG", "GINGER", "CARDAMOM", "SAFFRON", "CUMIN", "CURRY", "TURMERIC", "AROMA", "FLAVOR", "TASTE", "WARMTH", "COOK", "HERB"]),
    (94, "Time Travel", "⏳", "0xFF651FFF", ["PORTAL", "FUTURE", "PAST", "MACHINE", "PARADOX", "CHRONO", "WARP", "SPEED", "RELATIVITY", "QUANTUM", "HISTORY", "TIMELINE", "ERA", "DIMENSION", "CLOCK", "LOOP"]),
    (95, "Winter Sports", "🏂", "0xFF0091EA", ["SNOWBOARD", "SKI", "SLOPE", "SLALOM", "JUMP", "ICE", "HELMET", "GOGGLES", "SPEED", "DOWNHILL", "LIFT", "CHALET", "BLIZZARD", "FROST", "GLIDE", "RACE"]),
    (96, "Lighthouses", "🚨", "0xFF37474F", ["BEACON", "LIGHT", "COAST", "CLIFF", "OCEAN", "SHIP", "SIGNAL", "NIGHT", "STORM", "FOG", "TOWER", "GUIDE", "SAFETY", "HARBOR", "ROCKS", "WATCH"]),
    (97, "Orchestra", "🎻", "0xFF4A148C", ["SYMPHONY", "CONDUCTOR", "BATON", "VIOLIN", "TRUMPET", "DRUM", "CELLO", "FLUTE", "BRASS", "STRINGS", "CONCERT", "HALL", "MUSIC", "HARMONY", "ENCORE", "CRESCENDO"]),
    (98, "Constellation Legends", "⭐", "0xFFFF6D00", ["PEGASUS", "ANDROMEDA", "PERSEUS", "HERCULES", "DRACO", "HYDRA", "PHOENIX", "CENTAUR", "MYTH", "STARS", "HERO", "BEAST", "HEAVENS", "NIGHT", "COSMIC", "LEGEND"]),
    (99, "Deep Abyss", "🦑", "0xFF004D40", ["TRENCH", "PRESSURE", "DARK", "SQUID", "ANGLER", "BIOLUMINESCENT", "DEPTH", "SUBMERSIBLE", "CREATURE", "ABYSS", "COLD", "MYSTERY", "GLOW", "HYDROTHERMAL", "VENT", "OCEAN"]),
    (100, "Grand Champion", "🏆", "0xFFFFD600", ["VICTORY", "CHAMPION", "MASTER", "TRIUMPH", "LEGEND", "TROPHY", "GLORY", "HONOR", "GOLD", "STARS", "SUCCESS", "GENIUS", "SOLVER", "ULTIMATE", "CROWN", "SUMMIT"]), # Milestone 100!
]

code = '''import 'package:flutter/material.dart';

class StageData {
  final int stageNumber;
  final String name;
  final String emoji;
  final Color color;
  final List<String> words;

  const StageData({
    required this.stageNumber,
    required this.name,
    required this.emoji,
    required this.color,
    required this.words,
  });

  bool get isMilestone => stageNumber % 10 == 0;
}

final List<StageData> all100Stages = const [
'''

for s in stages_info:
    num, name, emoji, color_hex, words = s
    words_repr = ", ".join([f"'{w}'" for w in words])
    code += f"""  StageData(
    stageNumber: {num},
    name: '{name}',
    emoji: '{emoji}',
    color: Color({color_hex}),
    words: [{words_repr}],
  ),
"""

code += '''];

final Map<String, List<String>> stageWordsMap = {
  for (final s in all100Stages) s.name.toLowerCase(): s.words,
};

List<String>? getWordsForStage(String stageName) {
  return stageWordsMap[stageName.toLowerCase()];
}
'''

with open('lib/data/stages_data.dart', 'w', encoding='utf-8') as f:
    f.write(code)

print(f"Generated lib/data/stages_data.dart with {len(stages_info)} stages!")
