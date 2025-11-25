class Loan {
  final String id;
  final String userId;
  final String bookId;
  final DateTime borrowDate;
  final DateTime dueDate;
  final DateTime? returnDate;
  final String status;
  final double fine;

  Loan({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.borrowDate,
    required this.dueDate,
    this.returnDate,
    required this.status,
    required this.fine,
  });

  bool get isOverdue =>
      status == 'borrowed' && DateTime.now().isAfter(dueDate);

  int get daysOverdue {
    if (!isOverdue) return 0;
    return DateTime.now().difference(dueDate).inDays;
  }

  // Convert Loan to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'book_id': bookId,
      'borrow_date': borrowDate.toIso8601String(),
      'due_date': dueDate.toIso8601String(),
      'return_date': returnDate?.toIso8601String(),
      'status': status,
      'fine': fine,
    };
  }

  // Create Loan from Map
  factory Loan.fromMap(Map<String, dynamic> map) {
    return Loan(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      bookId: map['book_id'] as String,
      borrowDate: DateTime.parse(map['borrow_date'] as String),
      dueDate: DateTime.parse(map['due_date'] as String),
      returnDate: map['return_date'] != null
          ? DateTime.parse(map['return_date'] as String)
          : null,
      status: map['status'] as String,
      fine: (map['fine'] as num).toDouble(),
    );
  }

  // Create a copy with modifications
  Loan copyWith({
    String? id,
    String? userId,
    String? bookId,
    DateTime? borrowDate,
    DateTime? dueDate,
    DateTime? returnDate,
    String? status,
    double? fine,
  }) {
    return Loan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bookId: bookId ?? this.bookId,
      borrowDate: borrowDate ?? this.borrowDate,
      dueDate: dueDate ?? this.dueDate,
      returnDate: returnDate ?? this.returnDate,
      status: status ?? this.status,
      fine: fine ?? this.fine,
    );
  }
}
