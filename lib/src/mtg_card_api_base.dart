import 'package:http/http.dart' as http;
import 'package:scryfall_api/scryfall_api.dart';

import 'edhrec/edhrec_api_client.dart';
import 'edhrec/models/edhrec_card_data.dart';
import 'edhrec/models/edhrec_top_commanders_filter.dart';
import 'models/mtg_card_result.dart';
import 'pagination.dart';
import 'rate_limiter.dart';

/// Unified MTG card API client that wraps Scryfall with rate limiting
/// and provides access to additional data sources like EDHREC.
class MtgCardApi {
  final ScryfallApiClient _scryfallClient;
  final EdhrecApiClient _edhrecClient;
  final RateLimiter _rateLimiter;

  /// Creates a new [MtgCardApi] client.
  ///
  /// All requests go through a shared [RateLimiter] to respect API
  /// rate limits. You can provide your own [httpClient] and
  /// [rateLimiter] for testing or custom configuration.
  MtgCardApi({http.Client? httpClient, RateLimiter? rateLimiter})
    : _rateLimiter = rateLimiter ?? RateLimiter(),
      _scryfallClient = ScryfallApiClient(httpClient: httpClient),
      _edhrecClient = EdhrecApiClient(
        httpClient: httpClient,
        rateLimiter: rateLimiter ?? RateLimiter(),
      );

  // ---------------------------------------------------------------------------
  // Scryfall: Cards
  // ---------------------------------------------------------------------------

  /// Searches for cards matching [query] using Scryfall search syntax.
  Future<PaginableList<MtgCardResult>> searchCards(
    String query, {
    RollupMode? rollupMode,
    SortingOrder? sortingOrder,
    SortingDirection? sortingDirection,
    bool? includeExtras,
    bool? includeMultilingual,
    bool? includeVariations,
    int? page,
  }) async {
    final results = await _rateLimiter.throttle(
      () => _scryfallClient.searchCards(
        query,
        rollupMode: rollupMode,
        sortingOrder: sortingOrder,
        sortingDirection: sortingDirection,
        includeExtras: includeExtras,
        includeMultilingual: includeMultilingual,
        includeVariations: includeVariations,
        page: page,
      ),
    );
    return PaginableList(
      data: results.data.map((card) => MtgCardResult(card: card)).toList(),
      hasMore: results.hasMore,
      nextPage: results.nextPage,
      totalCards: results.totalCards,
      warnings: results.warnings,
    );
  }

  /// Streams cards matching [query] with automatic pagination.
  ///
  /// Automatically fetches pages on-demand and prefetches the next page
  /// before the current page is exhausted. Each card is wrapped in a
  /// [MtgCardResult] so it can be decorated with EDHREC data.
  ///
  /// Example:
  /// ```dart
  /// await for (final result in api.searchCardsStream('type:creature')) {
  ///   print(result.card.name);
  /// }
  /// ```
  Stream<MtgCardResult> searchCardsStream(
    String query, {
    RollupMode? rollupMode,
    SortingOrder? sortingOrder,
    SortingDirection? sortingDirection,
    bool? includeExtras,
    bool? includeMultilingual,
    bool? includeVariations,
  }) {
    return createPaginationStream(
      (page) => searchCards(
        query,
        rollupMode: rollupMode,
        sortingOrder: sortingOrder,
        sortingDirection: sortingDirection,
        includeExtras: includeExtras,
        includeMultilingual: includeMultilingual,
        includeVariations: includeVariations,
        page: page,
      ),
    );
  }

  /// Gets a card by its Scryfall [id].
  Future<MtgCardResult> getCardById(String id) async {
    final card = await _rateLimiter.throttle(
      () => _scryfallClient.getCardById(id),
    );
    return MtgCardResult(card: card);
  }

  /// Gets a card by [name]. Defaults to [SearchType.exact].
  Future<MtgCardResult> getCardByName(
    String name, {
    SearchType searchType = SearchType.exact,
    String? set,
  }) async {
    final card = await _rateLimiter.throttle(
      () =>
          _scryfallClient.getCardByName(name, searchType: searchType, set: set),
    );
    return MtgCardResult(card: card);
  }

  /// Gets a card by set code and collector number.
  Future<MtgCardResult> getCardBySetCodeAndCollectorNumber(
    String setCode,
    String collectorNumber, {
    Language? language,
  }) async {
    final card = await _rateLimiter.throttle(
      () => _scryfallClient.getCardBySetCodeAndCollectorNumber(
        setCode,
        collectorNumber,
        language: language,
      ),
    );
    return MtgCardResult(card: card);
  }

  /// Gets a random card, optionally filtered by [query].
  Future<MtgCardResult> getRandomCard({String? query}) async {
    final card = await _rateLimiter.throttle(
      () => _scryfallClient.getRandomCard(query: query),
    );
    return MtgCardResult(card: card);
  }

  /// Autocompletes a partial card name.
  Future<Catalog> autocompleteCardName(String query, {bool? includeExtras}) {
    return _rateLimiter.throttle(
      () => _scryfallClient.autocompleteCardName(
        query,
        includeExtras: includeExtras,
      ),
    );
  }

  /// Gets multiple cards by identifiers in a single request.
  Future<CardList> getCardsByIdentifiers(List<CardIdentifier> identifiers) {
    return _rateLimiter.throttle(
      () => _scryfallClient.getCardsByIdentifiers(identifiers),
    );
  }

  // ---------------------------------------------------------------------------
  // Scryfall: Sets
  // ---------------------------------------------------------------------------

  /// Gets all MTG sets.
  Future<PaginableList<MtgSet>> getAllSets() {
    return _rateLimiter.throttle(() => _scryfallClient.getAllSets());
  }

  /// Gets a set by its [code].
  Future<MtgSet> getSetByCode(String code) {
    return _rateLimiter.throttle(() => _scryfallClient.getSetByCode(code));
  }

  // ---------------------------------------------------------------------------
  // Scryfall: Rulings
  // ---------------------------------------------------------------------------

  /// Gets rulings for a card by its Scryfall [id].
  Future<PaginableList<Ruling>> getRulingsById(String id) {
    return _rateLimiter.throttle(() => _scryfallClient.getRulingsById(id));
  }

  // ---------------------------------------------------------------------------
  // Scryfall: Symbology
  // ---------------------------------------------------------------------------

  /// Gets all card symbols.
  Future<PaginableList<CardSymbol>> getAllCardSymbols() {
    return _rateLimiter.throttle(() => _scryfallClient.getAllCardSymbols());
  }

  /// Parses a mana cost string.
  Future<ManaCost> parseMana(String manaCost) {
    return _rateLimiter.throttle(() => _scryfallClient.parseMana(manaCost));
  }

  // ---------------------------------------------------------------------------
  // EDHREC
  // ---------------------------------------------------------------------------

  /// Decorates a [MtgCardResult] with EDHREC data.
  ///
  /// Returns a new [MtgCardResult] with commander usage stats,
  /// similar cards, combos, and more attached.
  Future<MtgCardResult> decorateWithEdhrec(MtgCardResult result) async {
    final cardName = result.card?.name ?? result.edhrecEntry?.name;
    if (cardName == null) {
      throw StateError(
        'Cannot decorate: result has neither card nor edhrecEntry',
      );
    }
    final edhrecData = await _edhrecClient.getCardData(cardName);
    return result.withEdhrecData(edhrecData);
  }

  /// Decorates a [MtgCardResult] with EDHREC commander data.
  ///
  /// Throws [StateError] if the card is not a valid commander.
  /// Use [MtgCardResult.isValidCommander] to check first.
  Future<MtgCardResult> decorateWithCommanderEdhrec(
    MtgCardResult result,
  ) async {
    if (!result.isValidCommander) {
      final cardName = result.card?.name ?? 'Unknown';
      throw StateError('"$cardName" is not a valid commander');
    }
    final data = await _edhrecClient.getCommanderData(result.card!.name);
    return result.withCommanderData(data);
  }

  /// Gets EDHREC data for a card by its display name.
  ///
  /// Returns commander usage stats, similar cards, combos, and more.
  Future<EdhrecCardData> getEdhrecData(String cardName) {
    return _edhrecClient.getCardData(cardName);
  }

  /// Streams top commanders from EDHREC, following all pages automatically.
  ///
  /// The [filter] determines which commanders are returned.
  ///
  /// Returns [MtgCardResult] with EDHREC entry data (no Scryfall card fetched).
  /// The [MtgCardResult.edhrecEntry] field contains commander stats.
  /// Call [getCardByName] to fetch full card details if needed.
  ///
  /// Example:
  /// ```dart
  /// await for (final result in api.streamTopCommanders(EdhrecTopCommandersFilter.year)) {
  ///   final entry = result.edhrecEntry!;
  ///   print('${entry.name}: ${entry.numDecks} decks');
  /// }
  /// ```
  Stream<MtgCardResult> streamTopCommanders(
    EdhrecTopCommandersFilter filter,
  ) async* {
    final first = await _edhrecClient.getTopCommanders(filter);
    for (final commander in first.commanders) {
      yield MtgCardResult(edhrecEntry: commander);
    }

    String? more = first.more;
    while (more != null) {
      final page = await _edhrecClient.getMoreCommanders(more);
      for (final commander in page.commanders) {
        yield MtgCardResult(edhrecEntry: commander);
      }
      more = page.more;
    }
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Closes all underlying HTTP clients.
  void close() {
    _scryfallClient.close();
    _edhrecClient.close();
  }
}
