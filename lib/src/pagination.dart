import 'package:scryfall_api/scryfall_api.dart';

/// Helper for iterating paginated API responses with automatic prefetching.
///
/// Fetches each page on-demand and starts prefetching the next page before
/// the current page is exhausted, providing seamless streaming over paginated
/// API results.
///
/// Example:
/// ```dart
/// Stream<MtgCard> cards = _createPaginationStream(
///   (page) => searchCards('type:creature', page: page),
/// );
/// await for (final card in cards) {
///   print(card.name);
/// }
/// ```
Stream<T> createPaginationStream<T>(
  Future<PaginableList<T>> Function(int page) fetchPage,
) async* {
  int page = 1;
  late PaginableList<T> currentPage;
  Future<PaginableList<T>>? nextPageFuture;

  // Fetch first page
  currentPage = await fetchPage(page);

  while (true) {
    // Iterate current page, prefetching next as we approach the end
    for (int i = 0; i < currentPage.length; i++) {
      // Start prefetch on the last item if more pages exist
      if (i == currentPage.length - 1 && currentPage.hasMore) {
        nextPageFuture ??= fetchPage(page + 1);
      }

      yield currentPage[i];
    }

    // Stop if no more pages
    if (!currentPage.hasMore) break;

    // Move to next page (wait for prefetch if needed)
    currentPage = await nextPageFuture!;
    page++;
    nextPageFuture = null;
  }
}
