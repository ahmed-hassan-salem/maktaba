import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pdfx/pdfx.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class OcrService {
  final _textRecognizer = TextRecognizer();

  Future<String> extractTextFromPdfPage(String pdfPath, int pageNumber) async {
    try {
      // 1. فتح المستند لتحويل الصفحة لصورة
      final document = await PdfDocument.openFile(pdfPath);
      final page = await document.getPage(pageNumber);

      // 2. رندر الصفحة كصورة بجودة جيدة للـ OCR
      final pageImage = await page.render(
        width: page.width * 2,
        height: page.height * 2,
        format: PdfPageImageFormat.jpeg,
      );

      // 3. حفظ الصورة مؤقتاً للحصول على imagePath
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/temp_page.jpg');
      await tempFile.writeAsBytes(pageImage!.bytes);

      // 4. إرسال المسار لمحرك Google ML Kit
      final inputImage = InputImage.fromFilePath(tempFile.path);
      final RecognizedText recognizedText = await _textRecognizer.processImage(
        inputImage,
      );

      await page.close();
      await document.close();

      return recognizedText.text;
    } catch (e) {
      return "فشل استخراج النص: $e";
    }
  }

  void dispose() => _textRecognizer.close();
}

final ocrServiceProvider = Provider<OcrService>((ref) {
  return OcrService();
});
