import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Database Helper
/// Quản lý SQLite database cho ứng dụng
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('library.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Xóa database cũ để tạo lại với dữ liệu mới (uncomment nếu cần reset)
    // await deleteDatabase(path);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Drop old tables and recreate with new data
      await db.execute('DROP TABLE IF EXISTS loans');
      await db.execute('DROP TABLE IF EXISTS books');
      await db.execute('DROP TABLE IF EXISTS users');
      await _createDB(db, newVersion);
    }
  }

  Future<void> _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        full_name TEXT NOT NULL,
        phone TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user',
        registered_at TEXT NOT NULL
      )
    ''');

    // Books table
    await db.execute('''
      CREATE TABLE books (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        isbn TEXT UNIQUE NOT NULL,
        category TEXT NOT NULL,
        publisher TEXT NOT NULL,
        published_year INTEGER NOT NULL,
        total_copies INTEGER NOT NULL DEFAULT 1,
        available_copies INTEGER NOT NULL DEFAULT 1,
        description TEXT,
        cover_image_url TEXT
      )
    ''');

    // Loans table
    await db.execute('''
      CREATE TABLE loans (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        book_id TEXT NOT NULL,
        borrow_date TEXT NOT NULL,
        due_date TEXT NOT NULL,
        return_date TEXT,
        status TEXT NOT NULL DEFAULT 'borrowed',
        fine REAL NOT NULL DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (book_id) REFERENCES books (id)
      )
    ''');

    // Insert sample admin user (password: admin123)
    await db.insert('users', {
      'id': 'admin-001',
      'email': 'admin@library.com',
      'full_name': 'Admin',
      'phone': '0123456789',
      'password_hash': '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', // admin123
      'role': 'admin',
      'registered_at': DateTime.now().toIso8601String(),
    });

    // Insert sample books
    final sampleBooks = [
      {
        'id': 'book-001',
        'title': 'Clean Code',
        'author': 'Robert C. Martin',
        'isbn': '9780132350884',
        'category': 'Công nghệ',
        'publisher': 'Prentice Hall',
        'published_year': 2008,
        'total_copies': 5,
        'available_copies': 5,
        'description': 'Sách hướng dẫn viết code sạch và dễ maintain',
        'cover_image_url': 'https://m.media-amazon.com/images/I/51E2055ZGUL._SY445_SX342_.jpg',
      },
      {
        'id': 'book-002',
        'title': 'Design Patterns',
        'author': 'Gang of Four',
        'isbn': '9780201633610',
        'category': 'Công nghệ',
        'publisher': 'Addison-Wesley',
        'published_year': 1994,
        'total_copies': 3,
        'available_copies': 3,
        'description': 'Các mẫu thiết kế phần mềm kinh điển',
        'cover_image_url': 'https://m.media-amazon.com/images/I/51szD9HC9pL._SY445_SX342_.jpg',
      },
      {
        'id': 'book-003',
        'title': 'The Pragmatic Programmer',
        'author': 'Andy Hunt, Dave Thomas',
        'isbn': '9780135957059',
        'category': 'Công nghệ',
        'publisher': 'Addison-Wesley',
        'published_year': 2019,
        'total_copies': 4,
        'available_copies': 4,
        'description': 'Hướng dẫn trở thành lập trình viên thực dụng',
        'cover_image_url': 'https://m.media-amazon.com/images/I/71f1jieYHNL._SY466_.jpg',
      },
    ];

    for (var book in sampleBooks) {
      await db.insert('books', book);
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }

  // ============ USER OPERATIONS ============

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  Future<Map<String, dynamic>?> getUserById(String id) async {
    final db = await database;
    final results = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  Future<String> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    await db.insert('users', user);
    return user['id'];
  }

  Future<void> updateUser(String id, Map<String, dynamic> updates) async {
    final db = await database;
    await db.update(
      'users',
      updates,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============ BOOK OPERATIONS ============

  Future<List<Map<String, dynamic>>> getAllBooks() async {
    final db = await database;
    return await db.query('books', orderBy: 'title ASC');
  }

  Future<Map<String, dynamic>?> getBookById(String id) async {
    final db = await database;
    final results = await db.query(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> searchBooks(String query) async {
    final db = await database;
    return await db.query(
      'books',
      where: 'title LIKE ? OR author LIKE ? OR isbn LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'title ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getBooksByCategory(String category) async {
    final db = await database;
    return await db.query(
      'books',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'title ASC',
    );
  }

  Future<String> insertBook(Map<String, dynamic> book) async {
    final db = await database;
    await db.insert('books', book);
    return book['id'];
  }

  Future<void> updateBook(String id, Map<String, dynamic> updates) async {
    final db = await database;
    await db.update(
      'books',
      updates,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteBook(String id) async {
    final db = await database;
    await db.delete(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ============ LOAN OPERATIONS ============

  Future<List<Map<String, dynamic>>> getUserLoans(String userId) async {
    final db = await database;
    return await db.query(
      'loans',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'borrow_date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getAllLoans() async {
    final db = await database;
    return await db.query('loans', orderBy: 'borrow_date DESC');
  }

  Future<List<Map<String, dynamic>>> getActiveLoans(String userId) async {
    final db = await database;
    return await db.query(
      'loans',
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, 'borrowed'],
      orderBy: 'due_date ASC',
    );
  }

  Future<String> insertLoan(Map<String, dynamic> loan) async {
    final db = await database;
    
    // Giảm available_copies
    await db.rawUpdate(
      'UPDATE books SET available_copies = available_copies - 1 WHERE id = ?',
      [loan['book_id']],
    );

    await db.insert('loans', loan);
    return loan['id'];
  }

  Future<void> returnLoan(String loanId, DateTime returnDate, double fine) async {
    final db = await database;
    
    // Lấy book_id từ loan
    final loan = await db.query(
      'loans',
      where: 'id = ?',
      whereArgs: [loanId],
    );

    if (loan.isNotEmpty) {
      final bookId = loan.first['book_id'];

      // Tăng available_copies
      await db.rawUpdate(
        'UPDATE books SET available_copies = available_copies + 1 WHERE id = ?',
        [bookId],
      );

      // Cập nhật loan
      await db.update(
        'loans',
        {
          'return_date': returnDate.toIso8601String(),
          'status': 'returned',
          'fine': fine,
        },
        where: 'id = ?',
        whereArgs: [loanId],
      );
    }
  }
}
