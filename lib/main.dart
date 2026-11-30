import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/game_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final g=GameProvider();
  await g.load();
  runApp(ChangeNotifierProvider.value(value:g,child:const MyApp()));
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title:'Word Search',
      theme:ThemeData(
        colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF3B82F6)),
        useMaterial3:true,
        scaffoldBackgroundColor:const Color(0xFFF4F7FB),
        textTheme:GoogleFonts.nunitoTextTheme(),
      ),
      home:const HomeScreen(),
    );
  }
}

