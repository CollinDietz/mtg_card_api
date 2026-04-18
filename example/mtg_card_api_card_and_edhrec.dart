import 'package:mtg_card_api/mtg_card_api.dart';

void main() async {
  final api = MtgCardApi();

  try {
    // Scryfall: fetch card
    var result = await api.getCardByName('Sol Ring');
    print('${result.card.name} - ${result.card.oracleText}');

    // EDHREC: decorate with card usage stats
    result = await api.decorateWithEdhrec(result);
    final edhrecData = result.edhrecData!;

    print('Top commanders using ${edhrecData.name}:');
    for (final commander in edhrecData.topCommanders.take(5)) {
      final pct = (commander.inclusionRate * 100).toStringAsFixed(1);
      print('  ${commander.name} - $pct% of ${commander.potentialDecks} decks');
    }
  } finally {
    api.close();
  }
}
