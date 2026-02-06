import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'library_provider.dart';
import '../../../data/models/book_model.dart';

// This provider filters the main library to only show favorites
final favoritesProvider = Provider<List<BookModel>>((ref) {
  // 1. Watch the main library state
  final libraryState = ref.watch(libraryProvider);

  // 2. Extract the data if it exists, otherwise return an empty list
  // .maybeWhen is used to return data only when it's ready
  return libraryState.maybeWhen(
    data: (books) => books.where((book) => book.isFavorite).toList(),
    orElse: () => [],
  );
});
