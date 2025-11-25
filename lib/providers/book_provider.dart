import 'package:flutter/foundation.dart';
import 'package:flutter_book/models/book.dart';
import 'package:flutter_book/services/database_helper.dart';

/// Book Provider
/// Quản lý state và operations cho sách
class BookProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Book> _books = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Book> get books => _books;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load all books
  Future<void> loadBooks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await _db.getAllBooks();
      _books = results.map((data) => Book(
        id: data['id'],
        title: data['title'],
        author: data['author'],
        isbn: data['isbn'],
        category: data['category'],
        publisher: data['publisher'],
        publishedYear: data['published_year'],
        totalCopies: data['total_copies'],
        availableCopies: data['available_copies'],
        description: data['description'] ?? '',
        coverImageUrl: data['cover_image_url'] ?? '',
      )).toList();
    } catch (e) {
      _errorMessage = 'Lỗi tải danh sách sách: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search books by title or author
  Future<List<Book>> searchBooks(String query) async {
    if (query.isEmpty) return _books;

    try {
      final results = await _db.searchBooks(query);
      return results.map((data) => Book(
        id: data['id'],
        title: data['title'],
        author: data['author'],
        isbn: data['isbn'],
        category: data['category'],
        publisher: data['publisher'],
        publishedYear: data['published_year'],
        totalCopies: data['total_copies'],
        availableCopies: data['available_copies'],
        description: data['description'] ?? '',
        coverImageUrl: data['cover_image_url'] ?? '',
      )).toList();
    } catch (e) {
      _errorMessage = 'Lỗi tìm kiếm: $e';
      return [];
    }
  }

  /// Get books by category
  List<Book> getBooksByCategory(String category) {
    if (category == 'Tất cả') return _books;
    return _books.where((book) => book.category == category).toList();
  }

  /// Get all categories
  List<String> getCategories() {
    final categories = _books.map((book) => book.category).toSet().toList();
    categories.sort();
    return ['Tất cả', ...categories];
  }

  /// Get book by ID
  Future<Book?> getBookById(String id) async {
    try {
      final data = await _db.getBookById(id);
      if (data == null) return null;

      return Book(
        id: data['id'],
        title: data['title'],
        author: data['author'],
        isbn: data['isbn'],
        category: data['category'],
        publisher: data['publisher'],
        publishedYear: data['published_year'],
        totalCopies: data['total_copies'],
        availableCopies: data['available_copies'],
        description: data['description'] ?? '',
        coverImageUrl: data['cover_image_url'] ?? '',
      );
    } catch (e) {
      _errorMessage = 'Lỗi tải thông tin sách: $e';
      return null;
    }
  }

  /// Add new book (for librarian/admin)
  Future<bool> addBook(Book book) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final bookId = 'book-${DateTime.now().millisecondsSinceEpoch}';
      await _db.insertBook({
        'id': bookId,
        'title': book.title,
        'author': book.author,
        'isbn': book.isbn,
        'category': book.category,
        'publisher': book.publisher,
        'published_year': book.publishedYear,
        'total_copies': book.totalCopies,
        'available_copies': book.availableCopies,
        'description': book.description,
        'cover_image_url': book.coverImageUrl,
      });
      
      await loadBooks();
      return true;
    } catch (e) {
      _errorMessage = 'Lỗi thêm sách: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update book (for librarian/admin)
  Future<bool> updateBook(Book book) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _db.updateBook(book.id, {
        'title': book.title,
        'author': book.author,
        'isbn': book.isbn,
        'category': book.category,
        'publisher': book.publisher,
        'published_year': book.publishedYear,
        'total_copies': book.totalCopies,
        'available_copies': book.availableCopies,
        'description': book.description,
        'cover_image_url': book.coverImageUrl,
      });
      
      await loadBooks();
      return true;
    } catch (e) {
      _errorMessage = 'Lỗi cập nhật sách: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete book (for librarian/admin)
  Future<bool> deleteBook(String bookId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _db.deleteBook(bookId);
      _books.removeWhere((book) => book.id == bookId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Lỗi xóa sách: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Refresh books list
  Future<void> refresh() async {
    await loadBooks();
  }
}
