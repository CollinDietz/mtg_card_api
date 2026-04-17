import 'package:mtg_card_api/mtg_card_api.dart';

void main() async {
  final api = MtgCardApi();

  try {
    // Scryfall: search for a card (rate-limited)
    final card = await api.getCardByName('Sol Ring');
    print('${card.name} - ${card.oracleText}');

    // EDHREC: get commander stats
    final edhrecData = await api.getEdhrecData('Sol Ring');
    print('Top commanders using ${edhrecData.name}:');
    for (final commander in edhrecData.topCommanders.take(5)) {
      final pct = (commander.inclusionRate * 100).toStringAsFixed(1);
      print('  ${commander.name} - $pct% of ${commander.potentialDecks} decks');
    }
  } finally {
    api.close();
  }
}
