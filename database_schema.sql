-- Database Schema cho Ứng dụng Quản lý Thư viện
-- PostgreSQL Database

-- Tạo database
CREATE DATABASE library_db;

-- Kết nối vào database
\c library_db;

-- ====================
-- TABLE: users
-- ====================
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL, -- Sẽ hash trước khi lưu
    role VARCHAR(20) NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'librarian', 'admin')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Index cho tìm kiếm nhanh
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);

-- ====================
-- TABLE: books
-- ====================
CREATE TABLE books (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    description TEXT,
    cover_image VARCHAR(500), -- URL hoặc path đến ảnh
    isbn VARCHAR(20) UNIQUE,
    category VARCHAR(100) NOT NULL,
    total_copies INTEGER NOT NULL DEFAULT 1 CHECK (total_copies >= 0),
    available_copies INTEGER NOT NULL DEFAULT 1 CHECK (available_copies >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT check_available_copies CHECK (available_copies <= total_copies)
);

-- Index cho tìm kiếm
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_author ON books(author);
CREATE INDEX idx_books_category ON books(category);
CREATE INDEX idx_books_isbn ON books(isbn);

-- Full text search index (optional, for advanced search)
CREATE INDEX idx_books_title_trgm ON books USING gin(title gin_trgm_ops);
CREATE INDEX idx_books_author_trgm ON books USING gin(author gin_trgm_ops);

-- ====================
-- TABLE: loans
-- ====================
CREATE TABLE loans (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
    loan_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    due_date TIMESTAMP NOT NULL,
    return_date TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'returned', 'overdue', 'cancelled')),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Index cho queries thường dùng
CREATE INDEX idx_loans_user_id ON loans(user_id);
CREATE INDEX idx_loans_book_id ON loans(book_id);
CREATE INDEX idx_loans_status ON loans(status);
CREATE INDEX idx_loans_due_date ON loans(due_date);

-- ====================
-- TABLE: notifications
-- ====================
CREATE TABLE notifications (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) NOT NULL CHECK (type IN ('due_soon', 'overdue', 'returned', 'new_book', 'general')),
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Index
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_is_read ON notifications(is_read);

-- ====================
-- TABLE: loan_history (Optional - for analytics)
-- ====================
CREATE TABLE loan_history (
    id SERIAL PRIMARY KEY,
    loan_id INTEGER REFERENCES loans(id) ON DELETE SET NULL,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
    action VARCHAR(50) NOT NULL CHECK (action IN ('borrowed', 'returned', 'overdue', 'cancelled')),
    action_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notes TEXT
);

-- Index
CREATE INDEX idx_loan_history_user_id ON loan_history(user_id);
CREATE INDEX idx_loan_history_book_id ON loan_history(book_id);
CREATE INDEX idx_loan_history_action_date ON loan_history(action_date);

-- ====================
-- TRIGGERS
-- ====================

-- Trigger để update updated_at tự động
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger cho các tables
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_books_updated_at BEFORE UPDATE ON books
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_loans_updated_at BEFORE UPDATE ON loans
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger để cập nhật available_copies khi mượn sách
CREATE OR REPLACE FUNCTION update_book_availability()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT' AND NEW.status = 'active') THEN
        UPDATE books SET available_copies = available_copies - 1 WHERE id = NEW.book_id;
    ELSIF (TG_OP = 'UPDATE' AND OLD.status = 'active' AND NEW.status IN ('returned', 'cancelled')) THEN
        UPDATE books SET available_copies = available_copies + 1 WHERE id = NEW.book_id;
    END IF;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_book_availability_on_loan AFTER INSERT OR UPDATE ON loans
    FOR EACH ROW EXECUTE FUNCTION update_book_availability();

-- Trigger để tự động update status sang 'overdue'
CREATE OR REPLACE FUNCTION update_overdue_loans()
RETURNS void AS $$
BEGIN
    UPDATE loans
    SET status = 'overdue'
    WHERE status = 'active' AND due_date < CURRENT_TIMESTAMP;
END;
$$ language 'plpgsql';

-- ====================
-- FUNCTIONS
-- ====================

-- Function để tạo notification khi sách sắp đến hạn
CREATE OR REPLACE FUNCTION create_due_soon_notifications()
RETURNS void AS $$
BEGIN
    INSERT INTO notifications (user_id, title, message, type)
    SELECT 
        l.user_id,
        'Sách sắp đến hạn trả',
        CONCAT('Sách "', b.title, '" sẽ đến hạn trả vào ', TO_CHAR(l.due_date, 'DD/MM/YYYY')),
        'due_soon'
    FROM loans l
    JOIN books b ON l.book_id = b.id
    WHERE l.status = 'active'
    AND l.due_date BETWEEN CURRENT_TIMESTAMP AND CURRENT_TIMESTAMP + INTERVAL '3 days'
    AND NOT EXISTS (
        SELECT 1 FROM notifications n
        WHERE n.user_id = l.user_id
        AND n.type = 'due_soon'
        AND n.created_at > CURRENT_TIMESTAMP - INTERVAL '1 day'
    );
END;
$$ language 'plpgsql';

-- Function để tạo notification khi sách quá hạn
CREATE OR REPLACE FUNCTION create_overdue_notifications()
RETURNS void AS $$
BEGIN
    INSERT INTO notifications (user_id, title, message, type)
    SELECT 
        l.user_id,
        'Sách quá hạn trả',
        CONCAT('Sách "', b.title, '" đã quá hạn trả từ ', TO_CHAR(l.due_date, 'DD/MM/YYYY')),
        'overdue'
    FROM loans l
    JOIN books b ON l.book_id = b.id
    WHERE l.status = 'overdue'
    AND NOT EXISTS (
        SELECT 1 FROM notifications n
        WHERE n.user_id = l.user_id
        AND n.type = 'overdue'
        AND n.created_at > CURRENT_TIMESTAMP - INTERVAL '1 day'
    );
END;
$$ language 'plpgsql';

-- ====================
-- SAMPLE DATA
-- ====================

-- Thêm user mẫu (password: "123456" - cần hash trong production)
INSERT INTO users (username, email, password, role) VALUES
('admin', 'admin@library.com', '123456', 'admin'),
('librarian', 'librarian@library.com', '123456', 'librarian'),
('user1', 'user1@library.com', '123456', 'user'),
('user2', 'user2@library.com', '123456', 'user');

-- Thêm sách mẫu
INSERT INTO books (title, author, description, category, isbn, total_copies, available_copies) VALUES
('Clean Code', 'Robert C. Martin', 'A Handbook of Agile Software Craftsmanship', 'Lập trình', '978-0132350884', 5, 3),
('Design Patterns', 'Gang of Four', 'Elements of Reusable Object-Oriented Software', 'Lập trình', '978-0201633610', 3, 1),
('The Pragmatic Programmer', 'Andrew Hunt, David Thomas', 'Your Journey to Mastery', 'Lập trình', '978-0135957059', 4, 4),
('Introduction to Algorithms', 'Thomas H. Cormen', 'Comprehensive introduction to algorithms', 'Khoa học máy tính', '978-0262033848', 3, 2),
('Effective Java', 'Joshua Bloch', 'Best practices for the Java platform', 'Lập trình', '978-0134685991', 4, 3),
('You Don''t Know JS', 'Kyle Simpson', 'Deep dive into JavaScript', 'Lập trình', '978-1491924464', 5, 5),
('Python Crash Course', 'Eric Matthes', 'A Hands-On, Project-Based Introduction', 'Lập trình', '978-1593279288', 6, 4),
('The Art of Computer Programming', 'Donald Knuth', 'Fundamental Algorithms', 'Khoa học máy tính', '978-0201896831', 2, 1);

-- Thêm loans mẫu
INSERT INTO loans (user_id, book_id, loan_date, due_date, status) VALUES
(3, 1, CURRENT_TIMESTAMP - INTERVAL '10 days', CURRENT_TIMESTAMP + INTERVAL '4 days', 'active'),
(4, 2, CURRENT_TIMESTAMP - INTERVAL '5 days', CURRENT_TIMESTAMP + INTERVAL '9 days', 'active');

INSERT INTO loans (user_id, book_id, loan_date, due_date, return_date, status) VALUES
(3, 2, CURRENT_TIMESTAMP - INTERVAL '30 days', CURRENT_TIMESTAMP - INTERVAL '16 days', CURRENT_TIMESTAMP - INTERVAL '15 days', 'returned');

-- Thêm notifications mẫu
INSERT INTO notifications (user_id, title, message, type) VALUES
(3, 'Chào mừng!', 'Chào mừng bạn đến với hệ thống thư viện', 'general'),
(4, 'Sách sắp đến hạn', 'Sách "Design Patterns" sẽ đến hạn trả sau 9 ngày', 'due_soon');

-- ====================
-- VIEWS (Optional - for reporting)
-- ====================

-- View: Thống kê sách được mượn nhiều nhất
CREATE VIEW popular_books AS
SELECT 
    b.id,
    b.title,
    b.author,
    COUNT(l.id) as borrow_count
FROM books b
LEFT JOIN loans l ON b.id = l.book_id
GROUP BY b.id, b.title, b.author
ORDER BY borrow_count DESC;

-- View: Người dùng mượn nhiều sách nhất
CREATE VIEW active_readers AS
SELECT 
    u.id,
    u.username,
    u.email,
    COUNT(l.id) as loan_count
FROM users u
LEFT JOIN loans l ON u.id = l.user_id
GROUP BY u.id, u.username, u.email
ORDER BY loan_count DESC;

-- View: Sách quá hạn
CREATE VIEW overdue_books AS
SELECT 
    l.id as loan_id,
    u.username,
    u.email,
    b.title,
    b.author,
    l.loan_date,
    l.due_date,
    CURRENT_TIMESTAMP - l.due_date as overdue_duration
FROM loans l
JOIN users u ON l.user_id = u.id
JOIN books b ON l.book_id = b.id
WHERE l.status = 'overdue'
ORDER BY l.due_date;

-- ====================
-- SCHEDULED JOBS (Cần cài pg_cron extension)
-- ====================

-- Uncomment nếu sử dụng pg_cron
-- CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Chạy hàng ngày để update overdue loans
-- SELECT cron.schedule('update-overdue-loans', '0 0 * * *', 'SELECT update_overdue_loans()');

-- Chạy hàng ngày để tạo notifications
-- SELECT cron.schedule('create-due-notifications', '0 8 * * *', 'SELECT create_due_soon_notifications()');
-- SELECT cron.schedule('create-overdue-notifications', '0 8 * * *', 'SELECT create_overdue_notifications()');

-- ====================
-- PERMISSIONS (for application user)
-- ====================

-- Tạo user cho application (thay đổi password)
-- CREATE USER library_app WITH PASSWORD 'your_secure_password';
-- GRANT CONNECT ON DATABASE library_db TO library_app;
-- GRANT USAGE ON SCHEMA public TO library_app;
-- GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO library_app;
-- GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO library_app;

-- ====================
-- NOTES
-- ====================

-- 1. Nhớ hash password trước khi lưu vào database
-- 2. Sử dụng prepared statements để tránh SQL injection
-- 3. Backup database thường xuyên
-- 4. Monitor query performance
-- 5. Index thêm nếu cần cho các queries phức tạp
-- 6. Cân nhắc partitioning cho loan_history nếu data lớn
