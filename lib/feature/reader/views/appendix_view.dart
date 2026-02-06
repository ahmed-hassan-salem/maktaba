import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maktaba/feature/library/providers/library_provider.dart';
import '../providers/appendix_provider.dart';

class AppendixView extends ConsumerWidget {
  final String bookId;
  final String bookTitle;
  const AppendixView({
    super.key,
    required this.bookId,
    required this.bookTitle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allSnippets = ref.watch(appendixProvider);
    // فلترة المقتطفات لتعرض فقط الخاصة بهذا الكتاب
    final snippets = allSnippets.where((s) => s.bookId == bookId).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("ملحق الاقتباسات"),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.download_for_offline),
            onSelected: (value) async {
              if (value == 'pdf') {
                await ref
                    .read(appendixProvider.notifier)
                    .exportToPdf(bookTitle, bookId);
                ref
                    .read(libraryProvider.notifier)
                    .refresh(); // تحديث المكتبة ليظهر الـ PDF
              } else {
                await ref
                    .read(appendixProvider.notifier)
                    .exportToTxt(bookTitle, bookId);
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("تم الحفظ في Documents")),
              );
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'pdf',
                child: Text("تصدير كـ PDF (يظهر في المكتبة)"),
              ),
              const PopupMenuItem(
                value: 'txt',
                child: Text("تصدير كـ TXT (خارجي فقط)"),
              ),
            ],
          ),
        ],
      ),
      body: snippets.isEmpty
          ? const Center(
              child: Text(
                "لا توجد مقتطفات بعد. قم بتحديد نص من الكتاب لإضافته هنا.",
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: snippets.length,
              separatorBuilder: (context, index) => const Divider(),
              // itemBuilder داخل ListView.separated المحدث
              itemBuilder: (context, index) {
                final snippet = snippets[index];
                return InkWell(
                  // حذف المقتطف عند الضغط المطول
                  onLongPress: () =>
                      ref.read(appendixProvider.notifier).removeSnippet(index),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // النص المقتبس
                      Text(
                        "\"${snippet.text}\"",
                        style: const TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                        ),
                      ),

                      // عرض الملاحظة الشخصية إذا كانت موجودة
                      if (snippet.note.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.1),
                            border: const Border(
                              right: BorderSide(color: Colors.amber, width: 3),
                            ),
                          ),
                          child: Text(
                            "ملاحظتي: ${snippet.note}",
                            style: const TextStyle(color: Colors.black87),
                          ),
                        ),
                      ],

                      const SizedBox(height: 8),
                      // رقم الصفحة
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "صفحة: ${snippet.pageNumber}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
