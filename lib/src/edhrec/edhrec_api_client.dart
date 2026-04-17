import 'dart:convert';

import 'package:http/http.dart' as http;

import '../rate_limiter.dart';
import 'models/edhrec_card_data.dart';

/// Client for fetching card data from EDHREC's JSON API.
class EdhrecApiClient {
  static const _baseUrl = 'https://json.edhrec.com';

  final http.Client _httpClient;
  final RateLimiter _rateLimiter;

  /// Creates an EDHREC API client.
  ///
  /// Accepts an optional [httpClient] and [rateLimiter] for dependency
  /// injection and shared rate limiting.
  EdhrecApiClient({
    http.Client? httpClient,
    RateLimiter? rateLimiter,
  })  : _httpClient = httpClient ?? http.Client(),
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

  /// Converts a card display name to the URL-safe slug EDHREC expects.
  ///
  /// Example: "Sol Ring" -> "sol-ring"
  static String sanitizeCardName(String name) {
    return name
        .toLowerCase()
        .replaceAll(RegExp(r"[',.]"), '')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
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
