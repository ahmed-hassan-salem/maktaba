class CategoryModel {
  final String id;
  final String name;
  final List<String> bookIds; // Store IDs to link back to LibraryProvider

  CategoryModel({
    required this.id,
    required this.name,
    this.bookIds = const [],
  });

  // Manual copyWith for immutability
  CategoryModel copyWith({String? name, List<String>? bookIds}) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      bookIds: bookIds ?? this.bookIds,
    );
  }

  // أضف هذه الدوال داخل كلاس CategoryModel
  // lib/data/models/category_model.dart

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'bookIds': bookIds, // تأكد من وجود هذا السطر
  };

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'],
    name: json['name'],
    bookIds: List<String>.from(json['bookIds'] ?? []),
  );
}
