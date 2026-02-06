import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maktaba/feature/reader/views/reader_view.dart';
import '../providers/favorites_provider.dart';
import '../providers/library_provider.dart';

class FavoritesView extends ConsumerWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the filtered list
    final favoriteBooks = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("المفضلة"), centerTitle: true),
      body: favoriteBooks.isEmpty
          ? const Center(child: Text("لا توجد كتب في المفضلة بعد"))
          : ListView.builder(
              itemCount: favoriteBooks.length,
              itemBuilder: (context, index) {
                final book = favoriteBooks[index];
                return ListTile(
                  leading: const Icon(Icons.book, color: Colors.blue),
                  title: Text(book.title),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () {
                      // We still use libraryProvider.notifier to change the state
                      // because it is the "Source of Truth"
                      ref
                          .read(libraryProvider.notifier)
                          .toggleFavorite(book.id);
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReaderView(book: book),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
