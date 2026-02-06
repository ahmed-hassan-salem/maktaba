import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maktaba/feature/library/providers/category_provider.dart';
import 'package:maktaba/feature/reader/views/reader_view.dart';
import '../providers/library_provider.dart';

class LibraryView extends ConsumerWidget {
  const LibraryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the state of the library (AsyncValue)
    final libraryState = ref.watch(libraryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("المكتبة"), // Main Library Title
        centerTitle: true,
      ),
      body: libraryState.when(
        // 1. Data State
        data: (books) {
          return RefreshIndicator(
            // Logic for Pull-to-Refresh
            onRefresh: () => ref.read(libraryProvider.notifier).refresh(),
            child: books.isEmpty
                ? _buildEmptyState() // Handle empty list with a scrollable view
                : ListView.builder(
                    itemCount: books.length,
                    itemBuilder: (context, index) {
                      final book = books[index];
                      // ... inside the ListView.builder ...
                      return ListTile(
                        leading: const Icon(
                          Icons.picture_as_pdf,
                          color: Colors.red,
                        ),
                        title: Text(book.title),
                        subtitle: const Text(
                          "Page: 1",
                        ), // Placeholder for progress
                        // Re-adding the favorite toggle button
                        // ... inside the ListTile in LibraryView ...
                        trailing: Row(
                          mainAxisSize: MainAxisSize
                              .min, // Ensure the Row takes only needed space
                          children: [
                            // Favorite Toggle
                            IconButton(
                              icon: Icon(
                                book.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: book.isFavorite ? Colors.red : null,
                              ),
                              onPressed: () => ref
                                  .read(libraryProvider.notifier)
                                  .toggleFavorite(book.id),
                            ),

                            // Three Dots Menu
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert),
                              onSelected: (categoryId) {
                                // Logic to link the book to the selected category
                                ref
                                    .read(categoryProvider.notifier)
                                    .addBookToCategory(categoryId, book.id);

                                // Show a quick confirmation message (SnackBar)
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "تمت الإضافة إلى القسم بنجاح",
                                    ),
                                  ),
                                );
                              },
                              itemBuilder: (BuildContext context) {
                                // We fetch the current categories to populate the menu
                                final categories = ref.read(categoryProvider);

                                if (categories.isEmpty) {
                                  return [
                                    const PopupMenuItem(
                                      enabled: false,
                                      child: Text("لا توجد أقسام حالياً"),
                                    ),
                                  ];
                                }

                                return categories.map((category) {
                                  return PopupMenuItem<String>(
                                    value: category.id,
                                    child: Text(category.name),
                                  );
                                }).toList();
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          // Navigate to the ReaderView and pass the selected book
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
        },
        // 2. Loading State
        loading: () => const Center(child: CircularProgressIndicator()),
        // 3. Error State (e.g., Permission Denied)
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Error: ${error.toString()}"),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => ref.read(libraryProvider.notifier).refresh(),
                child: const Text("Retry Access"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget for empty state
  // Needs to be scrollable (ListView) for RefreshIndicator to work
  Widget _buildEmptyState() {
    return ListView(
      children: const [
        SizedBox(height: 200),
        Center(child: Text("No PDF files found. Pull down to scan.")),
      ],
    );
  }
}
