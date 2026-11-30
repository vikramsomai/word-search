class WordEntry {
  final String word;
  final String category;
  const WordEntry(this.word, this.category);
}

class PlacedWord {
  final String word;
  final int startRow, startCol;
  final int dRow, dCol;
  final List<int> indices;
  PlacedWord({required this.word, required this.startRow, required this.startCol, required this.dRow, required this.dCol, required this.indices});
}

class Puzzle {
  final int size;
  final List<String> grid;
  final List<PlacedWord> words;
  final List<String> wordList;
  Puzzle({required this.size, required this.grid, required this.words, required this.wordList});
}

