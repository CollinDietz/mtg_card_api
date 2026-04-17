/// Data about a card from EDHREC, including commander usage statistics.
class EdhrecCardData {
  /// The card name as displayed on EDHREC.
  final String name;

  /// URL-safe slug for the card (e.g. "sol-ring").
  final String sanitized;

  /// Average type distribution in decks running this card.
  final Map<String, int> typeDistribution;

  /// Cards that are similar in function.
  final List<EdhrecCardEntry> similarCards;

  /// Top commanders that use this card.
  final List<EdhrecCardEntry> topCommanders;

  /// Card lists by category (e.g. "creatures", "instants", "sorceries").
  final Map<String, List<EdhrecCardEntry>> cardLists;

  /// Combo references for this card.
  final List<EdhrecCombo> combos;

  /// External links (e.g. Scryfall).
  final List<EdhrecLink> links;

  const EdhrecCardData({
    required this.name,
    required this.sanitized,
    this.typeDistribution = const {},
    this.similarCards = const [],
    this.topCommanders = const [],
    this.cardLists = const {},
    this.combos = const [],
    this.links = const [],
  });

  factory EdhrecCardData.fromJson(Map<String, dynamic> json) {
    final container = json['container'] as Map<String, dynamic>? ?? {};
    final jsondict = container['jsondict'] as Map<String, dynamic>? ?? {};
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
    final topCommanders = <EdhrecCardEntry>[];
    for (final list in cardlists) {
      final listMap = list as Map<String, dynamic>;
      final tag = listMap['tag'] as String? ?? '';
      final views = (listMap['cardviews'] as List<dynamic>? ?? [])
          .map((e) => EdhrecCardEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      if (tag == 'topcommanders') {
        topCommanders.addAll(views);
      } else {
        cardListsMap[tag] = views;
      }
    }

    // Parse combos
    final comboCounts = panels['combocounts'] as List<dynamic>? ?? [];
    final combos = comboCounts
        .map((e) => EdhrecCombo.fromJson(e as Map<String, dynamic>))
        .toList();

    // Parse links
    final linkPanels = panels['links'] as List<dynamic>? ?? [];
    final links = <EdhrecLink>[];
    for (final section in linkPanels) {
      final sectionMap = section as Map<String, dynamic>;
      final items = sectionMap['items'] as List<dynamic>? ?? [];
      for (final item in items) {
        links.add(EdhrecLink.fromJson(item as Map<String, dynamic>));
      }
    }

    // Extract card name from header
    final header = json['header'] as String? ?? '';
    final name = header.replaceAll(RegExp(r'\s*\(Card\)\s*$'), '');

    // Extract sanitized from container breadcrumb or card data
    final card = jsondict['card'] as Map<String, dynamic>? ?? {};
    final sanitized = card['sanitized'] as String? ?? '';

    return EdhrecCardData(
      name: name,
      sanitized: sanitized,
      typeDistribution: typeDistribution,
      similarCards: similar,
      topCommanders: topCommanders,
      cardLists: cardListsMap,
      combos: combos,
      links: links,
    );
  }
}

/// A card entry from EDHREC with deck inclusion statistics.
class EdhrecCardEntry {
  /// Scryfall card ID.
  final String id;

  /// Card name.
  final String name;

  /// URL-safe slug.
  final String sanitized;

  /// EDHREC relative URL.
  final String url;

  /// Number of decks this card appears in.
  final int numDecks;

  /// Total number of decks where this card could appear.
  final int potentialDecks;

  /// Synergy score (-1 to 1). Higher means more synergistic.
  final double? synergy;

  /// Inclusion percentage (numDecks / potentialDecks).
  double get inclusionRate =>
      potentialDecks > 0 ? numDecks / potentialDecks : 0;

  const EdhrecCardEntry({
    required this.id,
    required this.name,
    required this.sanitized,
    required this.url,
    this.numDecks = 0,
    this.potentialDecks = 0,
    this.synergy,
  });

  factory EdhrecCardEntry.fromJson(Map<String, dynamic> json) {
    return EdhrecCardEntry(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      sanitized: json['sanitized'] as String? ?? '',
      url: json['url'] as String? ?? '',
      numDecks: json['num_decks'] as int? ?? json['inclusion'] as int? ?? 0,
      potentialDecks: json['potential_decks'] as int? ?? 0,
      synergy: (json['synergy'] as num?)?.toDouble(),
    );
  }
}

/// A combo reference from EDHREC.
class EdhrecCombo {
  /// Human-readable combo description.
  final String description;

  /// EDHREC relative URL for the combo.
  final String href;

  const EdhrecCombo({
    required this.description,
    required this.href,
  });

  factory EdhrecCombo.fromJson(Map<String, dynamic> json) {
    return EdhrecCombo(
      description: json['value'] as String? ?? '',
      href: json['href'] as String? ?? '',
    );
  }
}

/// An external link from EDHREC.
class EdhrecLink {
  /// Display text.
  final String label;

  /// URL.
  final String href;

  /// Whether the link is external.
  final bool external;

  const EdhrecLink({
    required this.label,
    required this.href,
    this.external = false,
  });

  factory EdhrecLink.fromJson(Map<String, dynamic> json) {
    return EdhrecLink(
      label: json['value'] as String? ?? '',
      href: json['href'] as String? ?? '',
      external: json['external'] as bool? ?? false,
    );
  }
}
