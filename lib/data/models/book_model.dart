class BookModel {
  final String id;
  final String title;
  final String path;
  final bool isFavorite;
  final List<String> categoryIds;
  final int lastPage;

  BookModel({
    required this.id,
    required this.title,
    required this.path,
    this.isFavorite = false,
    this.lastPage = 1,
    this.categoryIds = const [],
  });

  // أضف هذه الدالة لحل خطأ الصورة
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'path': path,
    'isFavorite': isFavorite,
    'categoryIds': categoryIds,
    'lastPage': lastPage,
  };

  // سنحتاجها لاستعادة البيانات لاحقاً
  factory BookModel.fromJson(Map<String, dynamic> json) => BookModel(
    id: json['id'],
    title: json['title'],
    path: json['path'],
    isFavorite: json['isFavorite'] ?? false,
    categoryIds: List<String>.from(json['categoryIds'] ?? []),
    lastPage: json['lastPage'] ?? 1,
  );

  BookModel copyWith({
    bool? isFavorite,
    List<String>? categoryIds,
    int? lastPage,
  }) {
    return BookModel(
      id: id,
      title: title,
      path: path,
      isFavorite: isFavorite ?? this.isFavorite,
      categoryIds: categoryIds ?? this.categoryIds,
      lastPage: lastPage ?? this.lastPage,
    );
  }
}
