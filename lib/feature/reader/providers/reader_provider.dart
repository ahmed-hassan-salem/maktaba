import 'package:flutter_riverpod/flutter_riverpod.dart';

// State model for the reader
class ReaderState {
  final int currentPage;
  final String selectedText;

  ReaderState({this.currentPage = 1, this.selectedText = ""});

  ReaderState copyWith({int? currentPage, String? selectedText}) {
    return ReaderState(
      currentPage: currentPage ?? this.currentPage,
      selectedText: selectedText ?? this.selectedText,
    );
  }
}

class ReaderNotifier extends Notifier<ReaderState> {
  @override
  ReaderState build() {
    return ReaderState();
  }

  void updatePage(int page) {
    state = state.copyWith(currentPage: page);
  }

  void updateSelectedText(String text) {
    state = state.copyWith(selectedText: text);
  }
}

final readerProvider = NotifierProvider<ReaderNotifier, ReaderState>(() {
  return ReaderNotifier();
});
