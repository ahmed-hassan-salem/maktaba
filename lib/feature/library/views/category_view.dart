import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maktaba/feature/reader/views/reader_view.dart';
import '../providers/category_provider.dart';
import '../providers/library_provider.dart';

class CategoriesView extends ConsumerWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider);
    final libraryState = ref.watch(libraryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("الأقسام"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            onPressed: () => _showAddCategoryDialog(context, ref),
          ),
        ],
      ),
      body: categories.isEmpty
          ? const Center(child: Text("لم تقم بإنشاء أقسام بعد"))
          : ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];

                return ExpansionTile(
                  title: Text(category.name),
                  leading: const Icon(Icons.folder, color: Colors.amber),
                  subtitle: Text("${category.bookIds.length} كتب"),
                  children: category.bookIds.map((bookId) {
                    // Find the book details from the library state
                    final book = libraryState.value?.firstWhere(
                      (b) => b.id == bookId,
                    );
                    return ListTile(
                      title: Text(book?.title ?? "Unknown Book"),
                      leading: const Icon(Icons.description, size: 20),
                      onTap: () {
                        if (book != null) {
                          // الانتقال للقارئ مع تمرير بيانات الكتاب
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReaderView(book: book),
                            ),
                          );
                        }
                      },
                    );
                  }).toList(),
                );
              },
            ),
    );
  }

  void _showAddCategoryDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("قسم جديد"),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                ref
                    .read(categoryProvider.notifier)
                    .addCategory(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text("إضافة"),
          ),
        ],
      ),
    );
  }
}
