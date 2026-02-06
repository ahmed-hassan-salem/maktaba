import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maktaba/core/services/permission_service.dart';
import 'package:maktaba/feature/library/services/file_scanner_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/book_model.dart';

// AsyncNotifier handles asynchronous states (Loading, Data, Error) manually
class LibraryNotifier extends AsyncNotifier<List<BookModel>> {
  // Instance of our scanner service
  final FileScannerService _scanner = FileScannerService();
  final PermissionService _permissionService = PermissionService();

  @override
  FutureOr<List<BookModel>> build() async {
    // This is called when the provider is first used
    return _init();
  }

  Future<List<BookModel>> _init() async {
    // 1. طلب الصلاحيات
    final hasPermission = await _permissionService.requestStoragePermission();
    if (!hasPermission) throw Exception("Storage permission required");

    // 2. قراءة البيانات المحفوظة من القرص أولاً
    final prefs = await SharedPreferences.getInstance();
    final String? savedData = prefs.getString('saved_library');
    List<BookModel> cachedBooks = [];
    if (savedData != null) {
      final List decoded = jsonDecode(savedData);
      cachedBooks = decoded.map((item) => BookModel.fromJson(item)).toList();
    }

    // 3. مسح الجهاز بحثاً عن ملفات الـ PDF الحالية
    final List<BookModel> scannedBooks = await _scanner.scanDeviceForPdfs();

    // 4. دمج البيانات: الحفاظ على المفضلات والتقدم للملفات التي لا تزال موجودة
    final List<BookModel> mergedList = scannedBooks.map((scanned) {
      // البحث عن الكتاب الممسوح في القائمة المحفوظة
      final savedBook = cachedBooks.firstWhere(
        (b) => b.path == scanned.path,
        orElse: () => scanned,
      );
      return scanned.copyWith(
        isFavorite: savedBook.isFavorite,
        lastPage: savedBook.lastPage,
      );
    }).toList();

    return mergedList;
  }

  // وظيفة لحفظ حالة الكتب بالكامل (مفضلات + صفحات)
  Future<void> _saveToDisk(List<BookModel> books) async {
    final prefs = await SharedPreferences.getInstance();
    // تحويل القائمة لنص JSON وتخزينها
    final String encodedData = jsonEncode(
      books.map((b) => b.toJson()).toList(),
    );
    await prefs.setString('saved_library', encodedData);
  }

  // Method to manually refresh the scan (e.g. Pull-to-refresh)
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _init());
  }

  // تعديل toggleFavorite للحفظ الدائم
  void toggleFavorite(String bookId) {
    state = state.whenData((books) {
      final updatedList = books.map((book) {
        if (book.id == bookId)
          return book.copyWith(isFavorite: !book.isFavorite);
        return book;
      }).toList();
      _saveToDisk(updatedList); // حفظ في القرص
      return updatedList;
    });
  }

  void updateBookProgress(String bookId, int page) {
    state = state.whenData((books) {
      final updatedList = books.map((book) {
        if (book.id == bookId) {
          return book.copyWith(lastPage: page);
        }
        return book;
      }).toList();

      _saveToDisk(updatedList); // ضروري جداً للحفظ الدائم
      return updatedList;
    });
  }
}

// Manual definition of the LibraryProvider
final libraryProvider = AsyncNotifierProvider<LibraryNotifier, List<BookModel>>(
  () {
    return LibraryNotifier();
  },
);
