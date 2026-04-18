import 'package:scryfall_api/scryfall_api.dart';

import '../edhrec/models/edhrec_card_data.dart';
import '../edhrec/models/edhrec_commander_data.dart';

/// A card result that wraps Scryfall data with optional EDHREC data.
///
/// Returned by [MtgCardApi.getCardByName] and other card-fetching methods.
/// Initially has null [edhrecData] and [edhrecCommanderData]; use
/// [MtgCardApi.decorateWithEdhrec] or [MtgCardApi.decorateWithCommanderEdhrec]
/// to populate them.
class MtgCardResult {
  /// The Scryfall card data.
  final MtgCard card;

  /// EDHREC card data, or null if not yet fetched.
  final EdhrecCardData? edhrecData;

  /// EDHREC commander data, or null if not yet fetched.
  final EdhrecCommanderData? edhrecCommanderData;

  const MtgCardResult({
    required this.card,
    this.edhrecData,
    this.edhrecCommanderData,
  });

  /// Whether this card can be used as a commander.
  ///
  /// Checks that the card is legal in commander format and has a type line
  /// indicating it can sit in the command zone (Legendary Creature or
  /// Legendary Planeswalker, or background, etc.).
  bool get isValidCommander {
    if (card.legalities.commander != Legality.legal) return false;
    final type = card.typeLine.toLowerCase();
    return type.contains('legendary creature') ||
        type.contains('legendary planeswalker') ||
        type.contains('background');
  }

  /// Returns a copy with [edhrecData] attached.
  MtgCardResult withEdhrecData(EdhrecCardData data) {
    return MtgCardResult(
      card: card,
      edhrecData: data,
      edhrecCommanderData: edhrecCommanderData,
    );
  }

  /// Returns a copy with [edhrecCommanderData] attached.
  MtgCardResult withCommanderData(EdhrecCommanderData data) {
    return MtgCardResult(
      card: card,
      edhrecData: edhrecData,
      edhrecCommanderData: data,
    );
  }
}
