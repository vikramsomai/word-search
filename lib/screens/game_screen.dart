import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../widgets/word_grid.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState()=>_GameScreenState();
}
class _GameScreenState extends State<GameScreen> {
  @override
  Widget build(BuildContext context) {
    final g=context.watch<GameProvider>();
    return Scaffold(
      body: Container(
        decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFFF4F7FB),Color(0xFFE2ECFF)],begin:Alignment.topCenter,end:Alignment.bottomCenter)),
        child: SafeArea(child: Column(children:[
          Padding(padding:const EdgeInsets.all(8),child: Row(children:[
            IconButton(icon:const Icon(Icons.arrow_back),onPressed:()=>Navigator.pop(context)),
            Expanded(child:Text('${g.category} - L1',style:GoogleFonts.nunito(fontWeight:FontWeight.bold),textAlign:TextAlign.center)),
            Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),decoration:BoxDecoration(color:Colors.amber.shade100,borderRadius:BorderRadius.circular(12)),child:Text('${g.coins}',style:GoogleFonts.nunito(fontWeight:FontWeight.bold))),
          ])),
          Padding(padding:const EdgeInsets.all(12),child: Container(decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20),boxShadow:[BoxShadow(color:Colors.black12,blurRadius:8)]),padding:const EdgeInsets.all(8),child:WordGrid(game:g))),
          Padding(padding:const EdgeInsets.all(8),child: Wrap(spacing:6,runSpacing:6,children:[for(final w in g.puzzle!.wordList) TweenAnimationBuilder<double>(key:ValueKey(w==g.lastFound?g.lastFound:w),tween:Tween(begin:w==g.lastFound?1.3:1.0,end:1.0),duration:const Duration(milliseconds:400),builder:(ctx,scale,child)=>Transform.scale(scale:scale,child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:6),decoration:BoxDecoration(color:g.foundWords.contains(w)?Colors.green.shade100:Colors.blue.shade50,borderRadius:BorderRadius.circular(20)),child:Text(w,style:GoogleFonts.nunito(fontWeight:FontWeight.bold,decoration:g.foundWords.contains(w)?TextDecoration.lineThrough:TextDecoration.none,color:g.foundWords.contains(w)?Colors.grey:Colors.black87)))))])),
          Padding(padding:const EdgeInsets.all(8),child: Row(mainAxisAlignment:MainAxisAlignment.center,children:[
            FloatingActionButton.small(heroTag:'hint',onPressed:(){g.hint();},child:Stack(alignment:Alignment.topRight,children:[const Icon(Icons.lightbulb),Positioned(right:0,top:0,child:Container(padding:const EdgeInsets.all(2),decoration:const BoxDecoration(color:Colors.red,shape:BoxShape.circle),child:Text('${g.hints}',style:const TextStyle(fontSize:9,color:Colors.white))))])),
            const SizedBox(width:16),
            Text('Time: ${g.timeLeft}',style:GoogleFonts.nunito(fontWeight:FontWeight.bold)),
          ])),
          if(g.allFound) Padding(padding:const EdgeInsets.all(8),child:ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:Color(0xFF10B981)),onPressed:(){Navigator.pop(context);},child:Text('Next Level',style:GoogleFonts.nunito(fontWeight:FontWeight.bold,color:Colors.white)))),
        ])),
      ),
    );
  }
}
