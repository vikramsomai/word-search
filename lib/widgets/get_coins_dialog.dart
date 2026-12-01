import 'package:flutter/material.dart';
import '../providers/game_provider.dart';
import 'coin_shop_dialog.dart';

/// Legacy alias for [CoinShopDialog] to ensure backwards compatibility across the project.
class GetCoinsDialog extends StatelessWidget {
  final GameProvider game;
  const GetCoinsDialog({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return CoinShopDialog(game: game);
  }
}
