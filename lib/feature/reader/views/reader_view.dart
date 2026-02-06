// lib/features/reader/views/reader_view.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maktaba/data/models/book_model.dart';
import 'package:maktaba/feature/library/providers/library_provider.dart';
import 'package:maktaba/feature/reader/providers/appendix_provider.dart';
import 'package:maktaba/feature/reader/providers/reader_provider.dart';
import 'package:maktaba/feature/reader/services/ocr_service.dart';
import 'package:maktaba/feature/reader/views/appendix_view.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ReaderView extends ConsumerStatefulWidget {
  final BookModel book;
  const ReaderView({super.key, required this.book});

  @override
  ConsumerState<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends ConsumerState<ReaderView> {
  // تعريف الكونترولر هنا يمنع إعادة التحميل عند السكرول
  late PdfViewerController _pdfViewerController;

  @override
  void initState() {
    super.initState();
    _pdfViewerController = PdfViewerController();
    // فتح الكتاب على آخر صفحة محفوظة
    _pdfViewerController.jumpToPage(widget.book.lastPage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.collections_bookmark), // أيقونة الملحق
            tooltip: "ملحق الاقتباسات",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  // نمرر الملحق ونقوم بفلترته داخل الشاشة أو هنا
                  builder: (context) => AppendixView(
                    bookId: widget.book.id,
                    bookTitle: widget.book.title,
                  ),
                ),
              );
            },
          ),
          // زر المسح الضوئي (OCR)
          IconButton(
            icon: const Icon(Icons.document_scanner),
            onPressed: () async {
              // 1. تحويل الصفحة الحالية لصورة (نحتاج لاستدعاء دالة تحويل من السينكفيوجن)
              // 2. إرسال الصورة لخدمة الـ OCR
              final extractedText = await ref
                  .read(ocrServiceProvider)
                  .extractTextFromPdfPage(
                    widget.book.path,
                    _pdfViewerController.pageNumber,
                  );

              // 3. فتح نافذة الحفظ
              _showAddNoteDialog(context, ref, extractedText);
            },
          ),
          // زر ملاحظة سريعة بدون تظليل
          IconButton(
            icon: const Icon(Icons.note_add),
            onPressed: () =>
                _showAddNoteDialog(context, ref, "ملاحظة عامة على الصفحة"),
          ),
          Consumer(
            builder: (context, ref, child) {
              final currentPage = ref.watch(readerProvider).currentPage;
              return Center(child: Text("صفحة: $currentPage  "));
            },
          ),
        ],
      ),
      body: SfPdfViewer.file(
        File(widget.book.path),
        controller: _pdfViewerController,
        onTextSelectionChanged: (PdfTextSelectionChangedDetails details) {
          if (details.selectedText != null &&
              details.selectedText!.isNotEmpty) {
            // فتح نافذة إضافة الملاحظة
            _showAddNoteDialog(context, ref, details.selectedText!);
          }
        },
        onPageChanged: (PdfPageChangedDetails details) {
          // تحديث الحالة بدون التسبب في إعادة بناء القارئ
          ref.read(readerProvider.notifier).updatePage(details.newPageNumber);
          // حفظ التقدم في المكتبة
          ref
              .read(libraryProvider.notifier)
              .updateBookProgress(widget.book.id, details.newPageNumber);
        },
      ),
    );
  }

  void _showAddNoteDialog(
    BuildContext context,
    WidgetRef ref,
    String extractedText,
  ) {
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("إضافة مقتطف وملاحظة"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // عرض النص المظلل للتأكيد
            Text(
              "النص: $extractedText",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                hintText: "اكتب ملاحظتك هنا...",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              // استدعاء الملحق وحفظ البيانات فعلياً
              ref
                  .read(appendixProvider.notifier)
                  .addSnippet(
                    text: extractedText,
                    note: noteController.text,
                    page: _pdfViewerController
                        .pageNumber, // استخدام رقم الصفحة من الكونترولر مباشرة
                    bookId: widget.book.id,
                  );
              Navigator.pop(context);
              // تصفية التظليل بعد الحفظ
              _pdfViewerController.clearSelection();
            },
            child: const Text("حفظ"),
          ),
        ],
      ),
    );
  }
}
