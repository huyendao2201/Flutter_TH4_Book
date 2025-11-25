class Book {
  final String id;
  final String title;
  final String author;
  final String description;
  final String coverImageUrl;
  final String isbn;
  final String category;
  final String publisher;
  final int publishedYear;
  final int totalCopies;
  final int availableCopies;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.coverImageUrl,
    required this.isbn,
    required this.category,
    required this.publisher,
    required this.publishedYear,
    required this.totalCopies,
    required this.availableCopies,
  });

  bool get isAvailable => availableCopies > 0;
  String get coverImage => coverImageUrl;

  // Convert Book to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'description': description,
      'cover_image_url': coverImageUrl,
      'isbn': isbn,
      'category': category,
      'publisher': publisher,
      'published_year': publishedYear,
      'total_copies': totalCopies,
      'available_copies': availableCopies,
    };
  }
  // Create Book from Map
  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as String,
      title: map['title'] as String,
      author: map['author'] as String,
      description: map['description'] as String? ?? '',
      coverImageUrl: map['cover_image_url'] as String? ?? '',
      isbn: map['isbn'] as String,
      category: map['category'] as String,
      publisher: map['publisher'] as String,
      publishedYear: map['published_year'] as int,
      totalCopies: map['total_copies'] as int,
      availableCopies: map['available_copies'] as int,
    );
  }

  // Create a copy with modifications
  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? description,
    String? coverImageUrl,
    String? isbn,
    String? category,
    String? publisher,
    int? publishedYear,
    int? totalCopies,
    int? availableCopies,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      description: description ?? this.description,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      isbn: isbn ?? this.isbn,
      category: category ?? this.category,
      publisher: publisher ?? this.publisher,
      publishedYear: publishedYear ?? this.publishedYear,
      totalCopies: totalCopies ?? this.totalCopies,
      availableCopies: availableCopies ?? this.availableCopies,
    );
  }
}