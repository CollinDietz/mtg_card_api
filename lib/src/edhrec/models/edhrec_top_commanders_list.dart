import 'edhrec_card_data.dart';

/// Top commanders list from EDHREC for a given timeframe or color filter.
///
/// Contains ranked list of commanders sorted by popularity/usage.
/// May have a [more] path for the next page of results.
class EdhrecTopCommandersList {
  /// List of top commanders ranked by popularity.
  final List<EdhrecCardEntry> commanders;

  /// The filter used (e.g. "year", "mono-red", "azorius").
  final String filter;

  /// Path fragment for the next page, if any (e.g. "commanders/year-past2years-1.json").
  final String? more;

  const EdhrecTopCommandersList({
    required this.commanders,
    required this.filter,
    this.more,
  });

  factory EdhrecTopCommandersList.fromJson(
    Map<String, dynamic> json,
    String filter,
  ) {
    final container = json['container'] as Map<String, dynamic>? ?? {};
    final jsondict = container['json_dict'] as Map<String, dynamic>? ?? {};
    final cardlists = jsondict['cardlists'] as List<dynamic>? ?? [];

    // First cardlist contains top commanders
    final commanders = <EdhrecCardEntry>[];
    String? more;
    if (cardlists.isNotEmpty) {
      final firstList = cardlists.first as Map<String, dynamic>? ?? {};
      final cardviews = firstList['cardviews'] as List<dynamic>? ?? [];
      for (final view in cardviews) {
        commanders.add(EdhrecCardEntry.fromJson(view as Map<String, dynamic>));
      }
      more = firstList['more'] as String?;
    }

    return EdhrecTopCommandersList(
      commanders: commanders,
      filter: filter,
      more: more,
    );
  }
}

/// A continuation page from an EDHREC paginated commanders response.
class EdhrecCommandersPage {
  final List<EdhrecCardEntry> commanders;
  final String? more;

  const EdhrecCommandersPage({required this.commanders, this.more});

  factory EdhrecCommandersPage.fromJson(Map<String, dynamic> json) {
    final cardviews = json['cardviews'] as List<dynamic>? ?? [];
    return EdhrecCommandersPage(
      commanders: cardviews
          .map((e) => EdhrecCardEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      more: json['more'] as String?,
    );
  }
}
