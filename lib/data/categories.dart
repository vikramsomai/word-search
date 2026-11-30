import 'package:flutter/material.dart';

class CategoryInfo {
  final String name;
  final String emoji;
  final Color primaryColor;
  final Color secondaryColor;
  final List<String> words;

  const CategoryInfo({
    required this.name,
    required this.emoji,
    required this.primaryColor,
    required this.secondaryColor,
    required this.words,
  });
}

const List<CategoryInfo> appCategories = [
  CategoryInfo(
    name: 'Animals',
    emoji: '🦁',
    primaryColor: Color(0xFFF59E0B),
    secondaryColor: Color(0xFFFEF3C7),
    words: [
      'LION', 'TIGER', 'ELEPHANT', 'GIRAFFE', 'ZEBRA', 'MONKEY', 'PANDA', 'KANGAROO',
      'DOLPHIN', 'EAGLE', 'WOLF', 'BEAR', 'FOX', 'RABBIT', 'DEER', 'SHARK', 'WHALE',
      'PENGUIN', 'KOALA', 'CAMEL', 'LEOPARD', 'CHEETAH', 'GORILLA', 'HIPPO', 'RHINO',
      'JAGUAR', 'OTTER', 'BEAVER', 'RACCOON', 'BADGER', 'FALCON', 'HAWK', 'OWL',
      'PARROT', 'FLAMINGO', 'SEAL', 'WALRUS', 'TURTLE', 'LIZARD', 'CHAMELEON', 'CROCODILE'
    ],
  ),
  CategoryInfo(
    name: 'Space',
    emoji: '🚀',
    primaryColor: Color(0xFF8B5CF6),
    secondaryColor: Color(0xFFEDE9FE),
    words: [
      'PLANET', 'STAR', 'GALAXY', 'COMET', 'ASTEROID', 'NEBULA', 'ORBIT', 'ROCKET',
      'ASTRONAUT', 'SATELLITE', 'MOON', 'SUN', 'MARS', 'VENUS', 'JUPITER', 'SATURN',
      'URANUS', 'NEPTUNE', 'BLACKHOLE', 'QUASAR', 'SUPERNOVA', 'ECLIPSE', 'COSMOS',
      'METEOR', 'TELESCOPE', 'GRAVITY', 'PULSAR', 'CRATER', 'SOLAR', 'LUNAR', 'HUBBLE',
      'VOYAGER', 'APOLLO', 'SHUTTLE', 'SPACECRAFT', 'ATMOSPHERE', 'ZENITH', 'AURORA', 'INTERSTELLAR', 'INFINITY'
    ],
  ),
  CategoryInfo(
    name: 'Food',
    emoji: '🍕',
    primaryColor: Color(0xFFEF4444),
    secondaryColor: Color(0xFFFEE2E2),
    words: [
      'PIZZA', 'BURGER', 'PASTA', 'SUSHI', 'TACO', 'SALAD', 'STEAK', 'CHICKEN',
      'RICE', 'NOODLES', 'BREAD', 'CHEESE', 'CHOCOLATE', 'ICECREAM', 'CAKE', 'APPLE',
      'BANANA', 'ORANGE', 'GRAPE', 'MANGO', 'PANCAKE', 'WAFFLE', 'SANDWICH', 'SOUP',
      'BURRITO', 'DONUT', 'COOKIE', 'MUFFIN', 'POPCORN', 'NACHOS', 'LOBSTER', 'SHRIMP',
      'STRAWBERRY', 'BLUEBERRY', 'WATERMELON', 'AVOCADO', 'LASAGNA', 'CROISSANT', 'BROWNIE', 'HONEY'
    ],
  ),
  CategoryInfo(
    name: 'Countries',
    emoji: '🌍',
    primaryColor: Color(0xFF3B82F6),
    secondaryColor: Color(0xFFDBEAFE),
    words: [
      'INDIA', 'CHINA', 'JAPAN', 'FRANCE', 'GERMANY', 'BRAZIL', 'CANADA', 'AUSTRALIA',
      'EGYPT', 'MEXICO', 'ITALY', 'SPAIN', 'RUSSIA', 'ENGLAND', 'ARGENTINA', 'KENYA',
      'NORWAY', 'SWEDEN', 'GREECE', 'TURKEY', 'PORTUGAL', 'IRELAND', 'SWITZERLAND',
      'NETHERLANDS', 'THAILAND', 'VIETNAM', 'INDONESIA', 'SINGAPORE', 'MALAYSIA', 'NEPAL',
      'MOROCCO', 'FINLAND', 'DENMARK', 'AUSTRIA', 'BELGIUM', 'CHILE', 'PERU', 'COLOMBIA', 'ICELAND', 'POLAND'
    ],
  ),
  CategoryInfo(
    name: 'Sports',
    emoji: '⚽',
    primaryColor: Color(0xFF10B981),
    secondaryColor: Color(0xFFD1FAE5),
    words: [
      'FOOTBALL', 'CRICKET', 'TENNIS', 'BASKETBALL', 'BASEBALL', 'HOCKEY', 'GOLF',
      'RUGBY', 'SWIMMING', 'BOXING', 'VOLLEYBALL', 'BADMINTON', 'ATHLETICS', 'CYCLING',
      'SKATING', 'SKIING', 'SURFING', 'WRESTLING', 'KARATE', 'JUDO', 'ARCHERY', 'BOWLING',
      'FENCING', 'ROWING', 'SAILING', 'SNOWBOARD', 'TRIATHLON', 'HANDBALL', 'SQUASH',
      'POLO', 'GYMNASTICS', 'DIVING', 'KICKBOXING', 'TAEKWONDO', 'MARATHON', 'SPRINT', 'WEIGHTLIFTING', 'EQUESTRIAN', 'SKATEBOARD', 'CLIMBING'
    ],
  ),
  CategoryInfo(
    name: 'Technology',
    emoji: '💻',
    primaryColor: Color(0xFF6366F1),
    secondaryColor: Color(0xFFE0E7FF),
    words: [
      'COMPUTER', 'LAPTOP', 'MOBILE', 'TABLET', 'KEYBOARD', 'MOUSE', 'MONITOR',
      'PRINTER', 'ROUTER', 'SERVER', 'CLOUD', 'ROBOT', 'DRONE', 'NETWORK', 'DATABASE',
      'SOFTWARE', 'HARDWARE', 'INTERNET', 'BROWSER', 'ALGORITHM', 'CODING', 'PROGRAM',
      'PIXEL', 'PROCESSOR', 'MEMORY', 'STORAGE', 'DISPLAY', 'CAMERA', 'SENSOR', 'CIRCUIT',
      'BLUETOOTH', 'WIRELESS', 'FIBER', 'SATELLITE', 'MICROCHIP', 'FIREWALL', 'COMPILER', 'SECURITY', 'QUANTUM', 'SYSTEM'
    ],
  ),
  CategoryInfo(
    name: 'Nature',
    emoji: '🌲',
    primaryColor: Color(0xFF059669),
    secondaryColor: Color(0xFFA7F3D0),
    words: [
      'FOREST', 'MOUNTAIN', 'RIVER', 'VALLEY', 'CANYON', 'DESERT', 'VOLCANO', 'ISLAND',
      'GLACIER', 'WATERFALL', 'MEADOW', 'JUNGLE', 'PRAIRIE', 'CLIFF', 'STREAM', 'LAKE',
      'SUNRISE', 'SUNSET', 'RAINBOW', 'THUNDER', 'LIGHTNING', 'BLIZZARD', 'BREEZE',
      'AUTUMN', 'SPRING', 'SUMMER', 'WINTER', 'FLOWER', 'BLOSSOM', 'FOLIAGE', 'CAVERN',
      'PLATEAU', 'GEYSER', 'TUNDRA', 'WILDLIFE', 'HORIZON', 'TIMBER', 'RAINFOREST', 'OASIS', 'PINECONE'
    ],
  ),
  CategoryInfo(
    name: 'Oceans',
    emoji: '🐬',
    primaryColor: Color(0xFF0284C7),
    secondaryColor: Color(0xFFBAE6FD),
    words: [
      'CORAL', 'REEF', 'TRENCH', 'CURRENT', 'TIDE', 'WAVE', 'TSUNAMI', 'ICEBERG',
      'SEABED', 'LAGOON', 'HARBOR', 'COAST', 'BEACH', 'SURF', 'ANCHOR', 'VOYAGE',
      'JELLYFISH', 'OCTOPUS', 'SQUID', 'SEAHORSE', 'STARFISH', 'LOBSTER', 'CRAB',
      'STINGRAY', 'MANTA', 'BARNACLE', 'ANEMONE', 'PLANKTON', 'SUBMARINE', 'NAUTILUS',
      'PELICAN', 'SEAGULL', 'ALBATROSS', 'KRILL', 'OCEANIC', 'ABYSS', 'AQUATIC', 'MARITIME', 'PEARL', 'MARIN'
    ],
  ),
];

final Map<String, List<String>> categoryWords = {
  for (final cat in appCategories) cat.name: cat.words,
};
