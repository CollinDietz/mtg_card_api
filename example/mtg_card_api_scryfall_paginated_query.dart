import 'package:mtg_card_api/mtg_card_api.dart';

void main() async {
  final api = MtgCardApi();

  try {
    var cardCount = 0;
    await for (final result in api.searchCardsStream(
      'type:dragon game:paper',
      sortingOrder: SortingOrder.edhrec,
    )) {
      cardCount++;
      print('$cardCount. ${result.card.name}');
    }

    print('\nTotal: $cardCount cards');
  } finally {
    api.close();
  }
}
