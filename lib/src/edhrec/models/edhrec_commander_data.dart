import 'edhrec_card_data.dart';

/// EDHREC data for a card used as a commander.
///
/// Contains deck-building statistics, recommended cards by category,
/// combos, theme tags, mana curve, and popularity rank over time.
class EdhrecCommanderData {
  /// The commander name as displayed on EDHREC.
  final String name;

  /// URL-safe slug for the commander (e.g. "the-ur-dragon").
  final String sanitized;

  /// Total number of decks registered for this commander.
  final int numDecks;

  /// Average type distribution across decks for this commander.
  final Map<String, int> typeDistribution;

  /// Cards that are similar in function/role.
  final List<EdhrecCardEntry> similarCards;

  /// Card lists by category (e.g. "creatures", "instants", "lands").
  final Map<String, List<EdhrecCardEntry>> cardLists;

  /// Combo references for this commander.
  final List<EdhrecCombo> combos;

  /// External links (e.g. Scryfall).
  final List<EdhrecLink> links;

  /// Theme/tribe tags with deck counts.
  final List<EdhrecTag> tags;

  /// Average mana curve (CMC -> count).
  final Map<int, double> manaCurve;

  /// Popularity rank over time (date string -> rank).
  final Map<String, int> rankOverTime;

  const EdhrecCommanderData({
    required this.name,
    required this.sanitized,
    this.numDecks = 0,
    this.typeDistribution = const {},
    this.similarCards = const [],
    this.cardLists = const {},
    this.combos = const [],
    this.links = const [],
    this.tags = const [],
    this.manaCurve = const {},
    this.rankOverTime = const {},
  });

  factory EdhrecCommanderData.fromJson(Map<String, dynamic> json) {
    final container = json['container'] as Map<String, dynamic>? ?? {};
    final jsondict = container['json_dict'] as Map<String, dynamic>? ?? {};
    final cardlists = jsondict['cardlists'] as List<dynamic>? ?? [];
    final panels = json['panels'] as Map<String, dynamic>? ?? {};

    // Parse type distribution from piechart
    final typeDistribution = <String, int>{};
    final piechart = panels['piechart'] as Map<String, dynamic>?;
    if (piechart != null) {
      final content = piechart['content'] as List<dynamic>? ?? [];
      for (final item in content) {
        final map = item as Map<String, dynamic>;
        typeDistribution[map['label'] as String] = map['value'] as int;
      }
    }

    // Parse similar cards
    final similar = (json['similar'] as List<dynamic>? ?? [])
        .map((e) => EdhrecCardEntry.fromJson(e as Map<String, dynamic>))
        .toList();

    // Parse card lists by tag
    final cardListsMap = <String, List<EdhrecCardEntry>>{};
    for (final list in cardlists) {
      final listMap = list as Map<String, dynamic>;
      final tag = listMap['tag'] as String? ?? '';
      final views = (listMap['cardviews'] as List<dynamic>? ?? [])
          .map((e) => EdhrecCardEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      cardListsMap[tag] = views;
    }

    // Parse combos
    final comboCounts = panels['combocounts'] as List<dynamic>? ?? [];
    final combos = comboCounts
        .map((e) => EdhrecCombo.fromJson(e as Map<String, dynamic>))
        .toList();

    // Parse links — only "View" and "Links" sections, skip tag link sections
    final linkPanels = panels['links'] as List<dynamic>? ?? [];
    final links = <EdhrecLink>[];
    for (final section in linkPanels) {
      final sectionMap = section as Map<String, dynamic>;
      final header = sectionMap['header'] as String? ?? '';
      if (header != 'View' && header != 'Links' && header.isNotEmpty) continue;
      final items = sectionMap['items'] as List<dynamic>? ?? [];
      for (final item in items) {
        links.add(EdhrecLink.fromJson(item as Map<String, dynamic>));
      }
    }

    // Parse tag links
    final tagLinks = panels['taglinks'] as List<dynamic>? ?? [];
    final tags = tagLinks
        .map((e) => EdhrecTag.fromJson(e as Map<String, dynamic>))
        .toList();

    // Parse mana curve
    final manaCurveRaw = panels['mana_curve'] as Map<String, dynamic>? ?? {};
    final manaCurve = <int, double>{};
    for (final entry in manaCurveRaw.entries) {
      manaCurve[int.parse(entry.key)] = (entry.value as num).toDouble();
    }

    // Parse rank over time
    final rankRaw = panels['rank_over_time'] as Map<String, dynamic>? ?? {};
    final rankOverTime = <String, int>{};
    for (final entry in rankRaw.entries) {
      final data = entry.value as Map<String, dynamic>;
      rankOverTime[entry.key] = data['rank'] as int? ?? 0;
    }

    // Extract commander name from header
    final header = json['header'] as String? ?? '';
    final name = header.replaceAll(RegExp(r'\s*\(Commander\)\s*$'), '');

    // Extract card metadata
    final card = jsondict['card'] as Map<String, dynamic>? ?? {};
    final sanitized = card['sanitized'] as String? ?? '';
    final numDecks = card['num_decks'] as int? ?? 0;

    return EdhrecCommanderData(
      name: name,
      sanitized: sanitized,
      numDecks: numDecks,
      typeDistribution: typeDistribution,
      similarCards: similar,
      cardLists: cardListsMap,
      combos: combos,
      links: links,
      tags: tags,
      manaCurve: manaCurve,
      rankOverTime: rankOverTime,
    );
  }
}

/// A theme or tribe tag from EDHREC with a deck count.
class EdhrecTag {
  /// Tag display name (e.g. "Dragons").
  final String name;

  /// URL-safe slug (e.g. "dragons").
  final String slug;

  /// Number of decks using this tag.
  final int count;

  const EdhrecTag({required this.name, required this.slug, this.count = 0});

  factory EdhrecTag.fromJson(Map<String, dynamic> json) {
    return EdhrecTag(
      name: json['value'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      count: json['count'] as int? ?? 0,
    );
  }
}
