import 'package:mtg_card_api/mtg_card_api.dart';

void main() async {
  final api = MtgCardApi();

  try {
    // Scryfall: fetch commander candidate
    var result = await api.getCardByName('The Ur-Dragon');
    print('${result.card.name} (valid commander: ${result.isValidCommander})');

    if (!result.isValidCommander) {
      print('Not a valid commander, skipping commander decoration.');
      return;
    }

    // EDHREC: decorate with commander-specific data
    result = await api.decorateWithCommanderEdhrec(result);
    final cmdData = result.edhrecCommanderData!;

    print('Decks: ${cmdData.numDecks}');
    print('Type distribution:');
    for (final entry in cmdData.typeDistribution.entries) {
      print('  ${entry.key}: ${entry.value}');
    }

    print('Top themes:');
    for (final tag in cmdData.tags.take(5)) {
      print('  ${tag.name} (${tag.count} decks)');
    }
  } finally {
    api.close();
  }
}
