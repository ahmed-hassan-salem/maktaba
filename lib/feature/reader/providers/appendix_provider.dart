import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/snippet_model.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class AppendixNotifier extends Notifier<List<SnippetModel>> {
  @override
  List<SnippetModel> build() {
    // تحميل الملاحظات المخزنة فور بدء التشغيل
    _loadAppendix();
    return [];
  }

  // 1. وظيفة الحفظ الدائم (JSON)
  Future<void> _saveAppendix() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(state.map((s) => s.toJson()).toList());
    await prefs.setString('saved_appendix', data);
  }

  // 2. وظيفة تحميل البيانات عند فتح التطبيق
  Future<void> _loadAppendix() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('saved_appendix');
    if (data != null) {
      final List decoded = jsonDecode(data);
      state = decoded.map((item) => SnippetModel.fromJson(item)).toList();
    }
  }

  // 3. إضافة مقتطف مع ملاحظة (يدعم النص الرقمي والـ OCR)
  void addSnippet({
    required String text,
    required int page,
    required String bookId,
    String note = "", // إضافة حقل الملاحظة
  }) {
    final newSnippet = SnippetModel(
      text: text,
      pageNumber: page,
      bookId: bookId,
      note: note, // ربط الملاحظة
    );

    state = [...state, newSnippet];
    _saveAppendix(); // حفظ فوري
  }

  void removeSnippet(int index) {
    state = [
      for (int i = 0; i < state.length; i++)
        if (i != index) state[i],
    ];
    _saveAppendix(); // تحديث التخزين بعد الحذف
  }

  void clearAll() {
    state = [];
    _saveAppendix();
  }

  Future<void> exportBookNotes(String bookTitle, String bookId) async {
    final bookSnippets = state.where((s) => s.bookId == bookId).toList();
    if (bookSnippets.isEmpty) return;

    // 1. تنسيق النص
    String content = "ملاحظات كتاب: $bookTitle\n\n";
    for (var snippet in bookSnippets) {
      content += "---------------------------\n";
      content += "النص: ${snippet.text}\n";
      if (snippet.note.isNotEmpty) content += "ملاحظتي: ${snippet.note}\n";
      content += "صفحة: ${snippet.pageNumber}\n";
    }

    // 2. تحديد المسار (مجلد التنزيلات أو المستندات ليظهر في المسح)
    final directory = Directory('/storage/emulated/0/Documents/Maktaba_Notes');
    if (!await directory.exists()) await directory.create(recursive: true);

    // 3. حفظ الملف
    final file = File('${directory.path}/${bookTitle}_ملاحظات.txt');
    await file.writeAsString(content);
  }

  //

  // دالة تصدير PDF (ستظهر في المكتبة)
  Future<void> exportToPdf(String bookTitle, String bookId) async {
    final pdf = pw.Document();
    final bookSnippets = state.where((s) => s.bookId == bookId).toList();
    final font = await PdfGoogleFonts.tajawalRegular();

    pdf.addPage(
      pw.MultiPage(
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: font),
        build: (context) => [
          pw.Header(level: 0, child: pw.Text("ملاحظات: $bookTitle")),
          ...bookSnippets
              .map(
                (s) => pw.Bullet(
                  text:
                      "اقتباس: ${s.text}\nملاحظة: ${s.note}\nصفحة: ${s.pageNumber}",
                ),
              )
              .toList(),
        ],
      ),
    );

    final path = '/storage/emulated/0/Documents/Maktaba_Notes';
    await Directory(path).create(recursive: true);
    final file = File("$path/${bookTitle}_ملاحظات.pdf");
    await file.writeAsBytes(await pdf.save());
  }

  // دالة تصدير TXT (لن تظهر في المكتبة)
  Future<void> exportToTxt(String bookTitle, String bookId) async {
    final bookSnippets = state.where((s) => s.bookId == bookId).toList();
    String content = "ملاحظات: $bookTitle\n\n";
    for (var s in bookSnippets) {
      content +=
          "قيل: ${s.text}\nملاحظتي: ${s.note}\nصفحة: ${s.pageNumber}\n\n";
    }

    final path = '/storage/emulated/0/Documents/Maktaba_Notes';
    await Directory(path).create(recursive: true);
    final file = File("$path/${bookTitle}_ملاحظات.txt");
    await file.writeAsString(content);
  }
}

final appendixProvider = NotifierProvider<AppendixNotifier, List<SnippetModel>>(
  () {
    return AppendixNotifier();
  },
);
