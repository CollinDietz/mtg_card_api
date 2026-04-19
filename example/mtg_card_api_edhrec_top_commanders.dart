import 'package:mtg_card_api/mtg_card_api.dart';

void main() async {
  final api = MtgCardApi();

  try {
    var count = 0;

    print('index,name,url,num_decks');

    await for (final result in api.streamTopCommanders(
      EdhrecTopCommandersFilter.year,
    )) {
      count++;
      final entry = result.edhrecEntry!;

      print(
        '$count,"${entry.name}",https://edhrec.com/${entry.url},${entry.numDecks}',
      );
    }

    // print('\nTotal fetched: $count commanders');
  } finally {
    api.close();
  }
}
