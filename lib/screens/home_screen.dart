import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final g=context.read<GameProvider>();
    return Scaffold(
      body: Container(
        decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFFF4F7FB),Color(0xFFE2ECFF)],begin:Alignment.topCenter,end:Alignment.bottomCenter)),
        child: SafeArea(child: Padding(padding:const EdgeInsets.all(16),child: Column(children:[
          Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
            Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:6),decoration:BoxDecoration(color:Colors.amber.shade100,borderRadius:BorderRadius.circular(20)),child:Row(children:[const Icon(Icons.monetization_on,color:Colors.amber),const SizedBox(width:4),Text('${g.coins}',style:GoogleFonts.nunito(fontWeight:FontWeight.bold))])),
            IconButton(icon:const Icon(Icons.settings),onPressed:(){}),
          ]),
          const SizedBox(height:12),
          Text('WORD SEARCH',style:GoogleFonts.fredoka(fontSize:36,fontWeight:FontWeight.bold,color:Color(0xFF3B82F6))),
          const SizedBox(height:12),
          Card(elevation:4,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),child:Padding(padding:const EdgeInsets.all(16),child:Row(children:[const Icon(Icons.calendar_today,color:Color(0xFFF59E0B)),const SizedBox(width:8),Expanded(child:Text('Daily Challenge',style:GoogleFonts.nunito(fontWeight:FontWeight.bold))),ElevatedButton(style:ElevatedButton.styleFrom(backgroundColor:Color(0xFF10B981)),onPressed:(){g.newPuzzle(dailyMode:true);Navigator.push(context,MaterialPageRoute(builder:(_)=>const GameScreen()));},child:const Text('Play'))]))),
          const SizedBox(height:12),
          Expanded(child: GridView.count(crossAxisCount:2,children:[
            for(final c in ['Animals','Space','Food','Countries','Sports','Technology'])
              Card(elevation:3,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)),child:InkWell(onTap:(){g.newPuzzle(cat:c,diff:'Easy');Navigator.push(context,MaterialPageRoute(builder:(_)=>const GameScreen()));},child:Center(child:Text(c,style:GoogleFonts.nunito(fontSize:18,fontWeight:FontWeight.bold))))),
          ])),
        ]))),
      ),
    );
  }
}
