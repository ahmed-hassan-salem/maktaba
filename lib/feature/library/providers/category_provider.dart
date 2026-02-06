import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/category_model.dart';

class CategoryNotifier extends Notifier<List<CategoryModel>> {
  @override
  List<CategoryModel> build() {
    // Initial state: Empty list of categories
    _loadCategories();
    return [];
  }

  Future<void> _loadCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('saved_categories');

    if (data != null) {
      final List decoded = jsonDecode(data);
      // تحويل الـ JSON إلى كائنات CategoryModel
      state = decoded.map((item) => CategoryModel.fromJson(item)).toList();
    }
  }

  void _saveCategories() async {
    final prefs = await SharedPreferences.getInstance();
    // تحويل الأقسام لـ JSON
    final String data = jsonEncode(state.map((c) => c.toJson()).toList());
    await prefs.setString('saved_categories', data);
  }

  // Add a new category
  void addCategory(String name) {
    final newCategory = CategoryModel(
      id: DateTime.now().toString(), // Simple unique ID
      name: name,
    );
    state = [...state, newCategory];
    _saveCategories();
  }

  // Delete a category
  void deleteCategory(String id) {
    state = state.where((cat) => cat.id != id).toList();
    _saveCategories(); // يجب الحفظ بعد الحذف
  }

  void addBookToCategory(String categoryId, String bookId) {
    // 1. نقوم بإنشاء قائمة جديدة تماماً بناءً على القائمة القديمة
    final updatedCategories = state.map((cat) {
      if (cat.id == categoryId) {
        // التأكد من إضافة الكتاب فقط إذا لم يكن موجوداً (تجنب التكرار)
        final updatedBookIds = List<String>.from(cat.bookIds);
        if (!updatedBookIds.contains(bookId)) {
          updatedBookIds.add(bookId);
        }
        return cat.copyWith(bookIds: updatedBookIds);
      }
      return cat;
    }).toList();

    // 2. تحديث الحالة بالقائمة الجديدة كاملة
    state = updatedCategories;

    // 3. الحفظ الفوري في ذاكرة الهاتف
    _saveCategories();
  }
}

// Manual Provider definition
final categoryProvider =
    NotifierProvider<CategoryNotifier, List<CategoryModel>>(() {
      return CategoryNotifier();
    });
