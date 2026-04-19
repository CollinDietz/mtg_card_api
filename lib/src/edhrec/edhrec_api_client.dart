import 'dart:convert';

import 'package:http/http.dart' as http;

import '../rate_limiter.dart';
import 'models/edhrec_card_data.dart';
import 'models/edhrec_commander_data.dart';
import 'models/edhrec_top_commanders_filter.dart';
import 'models/edhrec_top_commanders_list.dart';

/// Client for fetching card data from EDHREC's JSON API.
class EdhrecApiClient {
  static const _baseUrl = 'https://json.edhrec.com';

  final http.Client _httpClient;
  final RateLimiter _rateLimiter;

  /// Creates an EDHREC API client.
  ///
  /// Accepts an optional [httpClient] and [rateLimiter] for dependency
  /// injection and shared rate limiting.
  EdhrecApiClient({http.Client? httpClient, RateLimiter? rateLimiter})
    : _httpClient = httpClient ?? http.Client(),
      _rateLimiter = rateLimiter ?? RateLimiter();

  /// Fetches EDHREC data for a card by its sanitized name.
  ///
  /// The [cardName] should be the URL-safe slug (e.g. "sol-ring").
  /// Use [sanitizeCardName] to convert a display name.
  Future<EdhrecCardData> getCardData(String cardName) async {
    final sanitized = sanitizeCardName(cardName);
    final uri = Uri.parse('$_baseUrl/pages/cards/$sanitized.json');

    final response = await _rateLimiter.throttle(() => _httpClient.get(uri));

    if (response.statusCode != 200) {
      throw EdhrecException(
        'Failed to fetch EDHREC data for "$cardName"',
        statusCode: response.statusCode,
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return EdhrecCardData.fromJson(json);
  }

  /// Fetches EDHREC commander data by its sanitized name.
  ///
  /// The [cardName] should be the URL-safe slug (e.g. "the-ur-dragon").
  /// Use [sanitizeCardName] to convert a display name.
  Future<EdhrecCommanderData> getCommanderData(String cardName) async {
    final sanitized = sanitizeCardName(cardName);
    final uri = Uri.parse('$_baseUrl/pages/commanders/$sanitized.json');

    final response = await _rateLimiter.throttle(() => _httpClient.get(uri));

    if (response.statusCode != 200) {
      throw EdhrecException(
        'Failed to fetch EDHREC commander data for "$cardName"',
        statusCode: response.statusCode,
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return EdhrecCommanderData.fromJson(json);
  }

  /// Fetches top commanders by timeframe or color filter.
  ///
  /// Returns list of top commanders sorted by popularity.
  Future<EdhrecTopCommandersList> getTopCommanders(
    EdhrecTopCommandersFilter filter,
  ) async {
    final uri = Uri.parse('$_baseUrl/pages/commanders/${filter.value}.json');

    final response = await _rateLimiter.throttle(() => _httpClient.get(uri));

    if (response.statusCode != 200) {
      throw EdhrecException(
        'Failed to fetch top commanders for filter "${filter.value}"',
        statusCode: response.statusCode,
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return EdhrecTopCommandersList.fromJson(json, filter.value);
  }

  /// Fetches the next page of top commanders using the [morePath] from a
  /// prior [EdhrecTopCommandersList] or [EdhrecCommandersPage].
  ///
  /// [morePath] is the `more` field value, e.g.
  /// `"commanders/year-past2years-1.json"`.
  Future<EdhrecCommandersPage> getMoreCommanders(String morePath) async {
    final uri = Uri.parse('$_baseUrl/pages/$morePath');

    final response = await _rateLimiter.throttle(() => _httpClient.get(uri));

    if (response.statusCode != 200) {
      throw EdhrecException(
        'Failed to fetch top commanders page "$morePath"',
        statusCode: response.statusCode,
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return EdhrecCommandersPage.fromJson(json);
  }

  /// Converts a card display name to the URL-safe slug EDHREC expects.
  ///
  /// Example: "Sol Ring" -> "sol-ring"
  static String sanitizeCardName(String raw) {
    // For split / dual-face names like "Gwen Stacy // Ghost Spider" only use the first part.
    if (raw.contains('//')) {
      raw = raw.split('//')[0].trim();
    }
    var s = raw.replaceAll('+', ' ');
    s = s.toLowerCase();
    // Normalize diacritics to ASCII. We remove combining marks after NFD and also
    // map certain multi-char ligatures.
    // Dart (without third-party) doesn't have direct unicode normalization, but for
    // common commander-name characters we can transliterate via map.
    const multiMap = {
      'æ': 'ae',
      'œ': 'oe',
      'ß': 'ss',
      'ø': 'o',
      'ð': 'd',
      'þ': 'th',
      'å': 'a',
    };
    const singleMap = {
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ä': 'a',
      'ã': 'a',
      'å': 'a',
      'ā': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'ė': 'e',
      'ę': 'e',
      'ē': 'e',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ī': 'i',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'ö': 'o',
      'õ': 'o',
      'ő': 'o',
      'ō': 'o',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ű': 'u',
      'ū': 'u',
      'ý': 'y',
      'ÿ': 'y',
      'ç': 'c',
      'ñ': 'n',
    };
    final buffer = StringBuffer();
    for (final r in s.runes) {
      final ch = String.fromCharCode(r);
      if (multiMap.containsKey(ch)) {
        buffer.write(multiMap[ch]);
      } else if (singleMap.containsKey(ch)) {
        buffer.write(singleMap[ch]);
      } else {
        buffer.write(ch);
      }
    }
    s = buffer.toString();
    // Remove standard colon and modifier letter colon (U+A789) without creating word breaks.
    s = s.replaceAll(RegExp(r'[:꞉]'), '');
    // Remove apostrophes/backticks
    s = s.replaceAll(RegExp(r"['`]"), "");
    // Replace any remaining non-alphanumeric (except space & hyphen) with space
    s = s.replaceAll(RegExp(r"[^a-z0-9\s-]"), " ");
    // Collapse whitespace
    s = s.replaceAll(RegExp(r"\s+"), " ").trim();
    s = s.replaceAll(' ', '-');
    // Collapse multiple hyphens
    s = s.replaceAll(RegExp(r"-+"), "-");
    return s;
  }

  /// Closes the underlying HTTP client.
  void close() {
    _httpClient.close();
  }
}

/// Exception thrown when an EDHREC API request fails.
class EdhrecException implements Exception {
  final String message;
  final int? statusCode;

  const EdhrecException(this.message, {this.statusCode});

  @override
  String toString() => 'EdhrecException: $message (status: $statusCode)';
}
