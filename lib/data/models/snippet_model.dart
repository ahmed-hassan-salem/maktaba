class SnippetModel {
  final String text;
  final int pageNumber;
  final String bookId;
  final String note; // أضف هذا السطر

  SnippetModel({
    required this.text,
    required this.pageNumber,
    required this.bookId,
    this.note = "", // قيمة افتراضية فارغة
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'pageNumber': pageNumber,
    'bookId': bookId,
    'note': note,
  };

  factory SnippetModel.fromJson(Map<String, dynamic> json) => SnippetModel(
    text: json['text'],
    pageNumber: json['pageNumber'],
    bookId: json['bookId'],
    note: json['note'] ?? "",
  );
}
