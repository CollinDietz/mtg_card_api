import 'dart:async';

/// A rate limiter that enforces a minimum delay between requests.
///
/// Scryfall asks for 50-100ms between requests. This ensures all API
/// calls from any source go through a single queue.
class RateLimiter {
  final Duration delay;

  DateTime _lastRequest = DateTime.fromMillisecondsSinceEpoch(0);
  final _lock = _AsyncLock();

  /// Creates a rate limiter with the given [delay] between requests.
  ///
  /// Defaults to 100ms, which satisfies Scryfall's rate limit guidelines.
  RateLimiter({this.delay = const Duration(milliseconds: 100)});

  /// Executes [action] after waiting for the rate limit window.
  Future<T> throttle<T>(Future<T> Function() action) async {
    return _lock.synchronized(() async {
      final now = DateTime.now();
      final elapsed = now.difference(_lastRequest);
      if (elapsed < delay) {
        await Future<void>.delayed(delay - elapsed);
      }
      _lastRequest = DateTime.now();
      return action();
    });
  }
}

/// Simple async lock to serialize access.
class _AsyncLock {
  Future<void>? _last;

  Future<T> synchronized<T>(Future<T> Function() action) async {
    final previous = _last;
    final completer = Completer<void>();
    _last = completer.future;

    if (previous != null) {
      await previous;
    }

    try {
      return await action();
    } finally {
      completer.complete();
    }
  }
}
