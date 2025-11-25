import 'package:flutter/foundation.dart';
import 'package:flutter_book/models/loan.dart';
import 'package:flutter_book/services/database_helper.dart';

/// Loan Provider
/// Quản lý state và operations cho việc mượn/trả sách
class LoanProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Loan> _loans = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Loan> get loans => _loans;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Get active loans (borrowed books)
  List<Loan> get activeLoans =>
      _loans.where((loan) => loan.status == 'borrowed').toList();

  /// Get loan history (returned books)
  List<Loan> get loanHistory =>
      _loans.where((loan) => loan.status == 'returned').toList();

  /// Get overdue loans
  List<Loan> get overdueLoans => activeLoans
      .where((loan) => DateTime.now().isAfter(loan.dueDate))
      .toList();

  /// Load user loans
  Future<void> loadUserLoans(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await _db.getUserLoans(userId);
      _loans = results.map((data) => Loan(
        id: data['id'],
        userId: data['user_id'],
        bookId: data['book_id'],
        borrowDate: DateTime.parse(data['borrow_date']),
        dueDate: DateTime.parse(data['due_date']),
        returnDate: data['return_date'] != null 
            ? DateTime.parse(data['return_date']) 
            : null,
        status: data['status'],
        fine: (data['fine'] as num).toDouble(),
      )).toList();
    } catch (e) {
      _errorMessage = 'Lỗi tải danh sách mượn sách: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load all loans (for admin/librarian)
  Future<void> loadAllLoans() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await _db.getAllLoans();
      _loans = results.map((data) => Loan(
        id: data['id'],
        userId: data['user_id'],
        bookId: data['book_id'],
        borrowDate: DateTime.parse(data['borrow_date']),
        dueDate: DateTime.parse(data['due_date']),
        returnDate: data['return_date'] != null 
            ? DateTime.parse(data['return_date']) 
            : null,
        status: data['status'],
        fine: (data['fine'] as num).toDouble(),
      )).toList();
    } catch (e) {
      _errorMessage = 'Lỗi tải danh sách mượn sách: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Borrow a book
  Future<bool> borrowBook({
    required String userId,
    required String bookId,
    required DateTime dueDate,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Kiểm tra số lượng sách còn
      final book = await _db.getBookById(bookId);
      if (book == null) {
        throw Exception('Không tìm thấy sách');
      }

      if (book['available_copies'] <= 0) {
        throw Exception('Sách đã hết');
      }

      // Tạo loan
      final loanId = 'loan-${DateTime.now().millisecondsSinceEpoch}';
      await _db.insertLoan({
        'id': loanId,
        'user_id': userId,
        'book_id': bookId,
        'borrow_date': DateTime.now().toIso8601String(),
        'due_date': dueDate.toIso8601String(),
        'status': 'borrowed',
        'fine': 0.0,
      });

      // Reload loans
      await loadUserLoans(userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Return a book
  Future<bool> returnBook(String loanId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Tìm loan
      final loan = _loans.firstWhere((l) => l.id == loanId);
      final returnDate = DateTime.now();

      // Tính phí phạt nếu trả muộn
      double fine = 0.0;
      if (returnDate.isAfter(loan.dueDate)) {
        final daysLate = returnDate.difference(loan.dueDate).inDays;
        fine = daysLate * 5000.0; // 5000 VND/ngày
      }

      await _db.returnLoan(loanId, returnDate, fine);

      // Reload loans
      await loadUserLoans(userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Get loan by ID
  Loan? getLoanById(String loanId) {
    try {
      return _loans.firstWhere((loan) => loan.id == loanId);
    } catch (e) {
      return null;
    }
  }

  /// Check if user has borrowed a specific book
  bool hasUserBorrowedBook(String userId, String bookId) {
    return activeLoans.any(
      (loan) => loan.userId == userId && loan.bookId == bookId,
    );
  }

  /// Get user's borrowed book count
  int getUserBorrowedCount(String userId) {
    return activeLoans.where((loan) => loan.userId == userId).length;
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Refresh loans
  Future<void> refresh(String userId) async {
    await loadUserLoans(userId);
  }
}
