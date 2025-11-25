# Dự án Quản lý Thư viện - Flutter

## Tổng quan
Ứng dụng quản lý thư viện được xây dựng bằng Flutter, sử dụng PostgreSQL làm cơ sở dữ liệu.

## Giai đoạn 1: Hoàn thành ✅

### Cấu trúc thư mục
```
lib/
├── models/              # Data models
│   ├── user.dart       # User model với UserRole enum
│   ├── book.dart       # Book model
│   └── loan.dart       # Loan model với LoanStatus enum
├── screens/            # UI screens
│   ├── auth/
│   │   └── login_screen.dart     # Màn hình đăng nhập/đăng ký
│   ├── home/
│   │   ├── home_screen.dart      # Màn hình chính với BottomNavigationBar
│   │   ├── books_screen.dart     # Danh mục sách
│   │   ├── loans_screen.dart     # Lịch sử mượn sách
│   │   └── profile_screen.dart   # Trang cá nhân
│   └── books/
│       └── book_detail_screen.dart  # Chi tiết sách
├── widgets/            # Reusable widgets
│   └── book_card.dart  # Card hiển thị sách
└── main.dart           # Entry point
```

### Tính năng đã hoàn thành

#### 1. Models
- ✅ **User Model**: Quản lý thông tin người dùng với 3 vai trò (user, librarian, admin)
- ✅ **Book Model**: Quản lý thông tin sách với trạng thái còn/hết
- ✅ **Loan Model**: Quản lý thông tin mượn/trả sách

#### 2. Màn hình đăng nhập/đăng ký
- ✅ Form validation
- ✅ Toggle giữa đăng nhập và đăng ký
- ✅ UI đẹp với gradient background
- ⏳ Tích hợp PostgreSQL (Giai đoạn 2)

#### 3. Màn hình chính
- ✅ BottomNavigationBar với 3 tabs: Sách, Lịch sử, Cá nhân
- ✅ Navigation giữa các màn hình

#### 4. Màn hình danh mục sách
- ✅ Tìm kiếm sách theo tên/tác giả
- ✅ Lọc sách theo thể loại
- ✅ GridView hiển thị danh sách sách
- ✅ Hiển thị trạng thái còn/hết sách
- ⏳ Dữ liệu mẫu (chờ kết nối PostgreSQL)

#### 5. Màn hình chi tiết sách
- ✅ Hiển thị đầy đủ thông tin sách
- ✅ Nút mượn sách (cho sách còn)
- ✅ Dialog xác nhận mượn sách
- ⏳ Tích hợp backend (Giai đoạn 2)

#### 6. Màn hình lịch sử mượn
- ✅ Tab "Đang mượn" và "Lịch sử"
- ✅ Hiển thị ngày mượn, hạn trả
- ✅ Cảnh báo quá hạn
- ✅ Nút trả sách
- ⏳ Dữ liệu từ PostgreSQL (Giai đoạn 2)

#### 7. Màn hình cá nhân
- ✅ Hiển thị thông tin người dùng
- ✅ Menu điều hướng
- ✅ Phân quyền menu (Thủ thư/Admin)
- ✅ Chức năng đăng xuất

### Dependencies đã cài đặt
```yaml
dependencies:
  provider: ^6.1.1          # State management
  postgres: ^3.0.2          # PostgreSQL client
  image_picker: ^1.0.7      # Chọn ảnh
  fl_chart: ^0.66.2         # Vẽ biểu đồ
  http: ^1.2.0              # HTTP client
  shared_preferences: ^2.2.2 # Local storage
  intl: ^0.19.0             # Định dạng ngày tháng
```

## Giai đoạn 2: Tích hợp Backend (Sắp tới)

### Cần thực hiện:
1. **Thiết lập PostgreSQL**
   - [ ] Tạo database schema
   - [ ] Tạo tables: users, books, loans
   - [ ] Thiết lập kết nối từ Flutter

2. **Database Service**
   - [ ] Tạo DatabaseService class
   - [ ] Implement CRUD operations
   - [ ] Connection pooling

3. **State Management với Provider**
   - [ ] AuthProvider: Quản lý authentication
   - [ ] BookProvider: Quản lý danh sách sách
   - [ ] LoanProvider: Quản lý mượn/trả sách

4. **Authentication**
   - [ ] Implement đăng ký/đăng nhập
   - [ ] Password hashing
   - [ ] Session management với SharedPreferences

5. **Tính năng nâng cao**
   - [ ] Real-time updates
   - [ ] Tìm kiếm và lọc từ database
   - [ ] Phân trang

## Giai đoạn 3: Hoàn thiện (Tương lai)

### Tính năng nâng cao:
1. **Thông báo trong app**
   - [ ] NotificationProvider
   - [ ] Nhắc nhở hạn trả sách
   - [ ] Thông báo sách mới

2. **Upload ảnh bìa sách**
   - [ ] Sử dụng image_picker
   - [ ] Lưu trữ ảnh (local/server)

3. **Thống kê (cho Thủ thư)**
   - [ ] Biểu đồ số lượng sách theo thể loại
   - [ ] Biểu đồ lượt mượn theo thời gian
   - [ ] Top sách được mượn nhiều nhất

4. **Tối ưu hóa**
   - [ ] Implement Clean Architecture
   - [ ] Caching
   - [ ] Performance optimization

## Chạy dự án

### Prerequisites
- Flutter SDK (^3.8.1)
- PostgreSQL database
- Dart SDK

### Cài đặt
```bash
# Clone repository
git clone <repository-url>

# Di chuyển vào thư mục dự án
cd flutter_book

# Cài đặt dependencies
flutter pub get

# Chạy ứng dụng
flutter run
```

### Cấu hình Database (Sắp tới)
```dart
// Tạo file lib/config/database_config.dart
class DatabaseConfig {
  static const String host = 'localhost';
  static const int port = 5432;
  static const String database = 'library_db';
  static const String username = 'your_username';
  static const String password = 'your_password';
}
```

## Màn hình ứng dụng

### Người dùng
1. **Đăng nhập/Đăng ký**: Form đăng nhập với validation
2. **Danh mục sách**: Tìm kiếm, lọc, xem danh sách sách
3. **Chi tiết sách**: Xem thông tin đầy đủ và mượn sách
4. **Lịch sử mượn**: Xem sách đang mượn và lịch sử
5. **Cá nhân**: Thông tin cá nhân và cài đặt

### Thủ thư/Admin (Thêm vào Giai đoạn 2)
- Quản lý danh mục sách (thêm/sửa/xóa)
- Quản lý người dùng
- Theo dõi sách đã mượn
- Xem thống kê

## Ghi chú
- Hiện tại ứng dụng sử dụng dữ liệu mẫu (mock data)
- Cần thiết lập PostgreSQL database trước khi triển khai Giai đoạn 2
- Authentication logic sẽ được implement trong Giai đoạn 2
