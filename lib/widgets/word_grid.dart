import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/word_entry.dart';
import '../providers/game_provider.dart';

class WordGrid extends StatefulWidget {
  final GameProvider game;
  const WordGrid({super.key, required this.game});
  @override
  State<WordGrid> createState()=>_WordGridState();
}

class _WordGridState extends State<WordGrid> {
  Offset? start, end;
  int? startIndex;

  int _indexFromOffset(Offset o, double cell) {
    final c=(o.dx/cell).floor().clamp(0, widget.game.puzzle!.size-1);
    final r=(o.dy/cell).floor().clamp(0, widget.game.puzzle!.size-1);
    return r*widget.game.puzzle!.size+c;
  }

  void _onPanStart(DragStartDetails d, double cell){
    HapticFeedback.lightImpact();
    startIndex=_indexFromOffset(d.localPosition, cell);
    setState(()=>start=d.localPosition);
  }
  void _onPanUpdate(DragUpdateDetails d, double cell){
    setState(()=>end=d.localPosition);
    final i=_indexFromOffset(d.localPosition, cell);
    if(!widget.game.selected.contains(i)) widget.game.selectCell(i);
  }
  void _onPanEnd(DragEndDetails d){
    widget.game.checkSelection();
    setState(()=>selectedEnd=null);
    start=null; end=null; startIndex=null;
  }

  Offset? selectedEnd;

  @override
  Widget build(BuildContext context) {
    final p=widget.game.puzzle!; final size=p.size;
    return AspectRatio(aspectRatio:1, child: LayoutBuilder(builder:(ctx,cons){
      final cell=cons.maxWidth/size;
      return GestureDetector(
        onPanStart:(d)=>_onPanStart(d,cell),
        onPanUpdate:(d)=>_onPanUpdate(d,cell),
        onPanEnd:_onPanEnd,
        child: CustomPaint(
          painter: GridPainter(puzzle:p, game:widget.game, start:start, end:end, cellSize:cell),
          size:Size(cons.maxWidth,cons.maxWidth),
        ),
      );
    }));
  }
}

class GridPainter extends CustomPainter {
  final Puzzle puzzle; final GameProvider game; final Offset? start,end; final double cellSize;
  GridPainter({required this.puzzle,required this.game,required this.start,required this.end,required this.cellSize});

  @override
  void paint(Canvas canvas, Size size) {
    final tp=TextPainter(textDirection:TextDirection.ltr);
    // found highlights
    for(int wi=0; wi<puzzle.words.length; wi++){
      final w=puzzle.words[wi];
      if(game.foundWords.contains(w.word)){
        final paint=Paint()..color=Colors.primaries[wi%Colors.primaries.length].withOpacity(0.3)..strokeWidth=cellSize*0.7..strokeCap=StrokeCap.round;
        for(int i=0;i<w.indices.length-1;i++){
          final a=Offset((w.indices[i]%puzzle.size+0.5)*cellSize,(w.indices[i]~/puzzle.size+0.5)*cellSize);
          final b=Offset((w.indices[i+1]%puzzle.size+0.5)*cellSize,(w.indices[i+1]~/puzzle.size+0.5)*cellSize);
          canvas.drawLine(a,b,paint);
        }
      }
    }
    // current selection
    if(start!=null && end!=null){
      final paint=Paint()..color=Colors.blue.withOpacity(0.3)..strokeWidth=cellSize*0.7..strokeCap=StrokeCap.round;
      canvas.drawLine(start!,end!,paint);
    }
    // letters
    for(int r=0;r<puzzle.size;r++){
      for(int c=0;c<puzzle.size;c++){
        final letter=puzzle.grid[r*puzzle.size+c];
        tp.text=TextSpan(text:letter,style:TextStyle(fontSize:cellSize*0.5,color:Colors.black87,fontWeight:FontWeight.bold));
        tp.layout();
        tp.paint(canvas,Offset(c*cellSize+(cellSize-tp.width)/2,r*cellSize+(cellSize-tp.height)/2));
      }
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter old)=>true;
}

