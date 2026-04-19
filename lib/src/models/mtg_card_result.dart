import 'package:scryfall_api/scryfall_api.dart';

import '../edhrec/models/edhrec_card_data.dart';
import '../edhrec/models/edhrec_commander_data.dart';

export '../edhrec/models/edhrec_card_data.dart' show EdhrecCardEntry;

/// A card result that wraps Scryfall data with optional EDHREC data.
///
/// The [card] field is optional, allowing construction from EDHREC data alone
/// without requiring a Scryfall fetch. Use [MtgCardApi.decorateWithEdhrec] or
/// [MtgCardApi.decorateWithCommanderEdhrec] to populate EDHREC fields.
class MtgCardResult {
  /// The Scryfall card data, or null if not yet fetched.
  final MtgCard? card;

  /// Minimal EDHREC entry data (e.g. from top commanders list).
  /// For richer EDHREC data, use [edhrecData] after calling decorateWithEdhrec.
  final EdhrecCardEntry? edhrecEntry;

  /// EDHREC card data, or null if not yet fetched.
  final EdhrecCardData? edhrecData;

  /// EDHREC commander data, or null if not yet fetched.
  final EdhrecCommanderData? edhrecCommanderData;

  const MtgCardResult({
    this.card,
    this.edhrecEntry,
    this.edhrecData,
    this.edhrecCommanderData,
  });

  /// Whether this card can be used as a commander.
  ///
  /// Checks that the card is legal in commander format and has a type line
  /// indicating it can sit in the command zone (Legendary Creature or
  /// Legendary Planeswalker, or background, etc.).
  /// Returns false if card data is not available.
  bool get isValidCommander {
    if (card == null) return false;
    if (card!.legalities.commander != Legality.legal) return false;
    final type = card!.typeLine.toLowerCase();
    return type.contains('legendary creature') ||
        type.contains('legendary planeswalker') ||
        type.contains('background');
  }

  /// Returns a copy with [edhrecData] attached.
  MtgCardResult withEdhrecData(EdhrecCardData data) {
    return MtgCardResult(
      card: card,
      edhrecEntry: edhrecEntry,
      edhrecData: data,
      edhrecCommanderData: edhrecCommanderData,
    );
  }

  /// Returns a copy with [edhrecCommanderData] attached.
  MtgCardResult withCommanderData(EdhrecCommanderData data) {
    return MtgCardResult(
      card: card,
      edhrecEntry: edhrecEntry,
      edhrecData: edhrecData,
      edhrecCommanderData: data,
    );
  }
}
