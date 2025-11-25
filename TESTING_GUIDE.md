# Hướng dẫn Test Ứng dụng Quản lý Thư viện

## Test Giai đoạn 1: Giao diện cơ bản

### Chuẩn bị
```bash
# Chạy ứng dụng
flutter run

# Hoặc chạy ở chế độ debug
flutter run -d chrome  # Chạy trên web browser
flutter run -d windows # Chạy trên Windows
```

### 1. Test Màn hình Đăng nhập/Đăng ký

#### Test Cases:
- [ ] Hiển thị form đăng nhập khi khởi động
- [ ] Toggle giữa "Đăng nhập" và "Đăng ký"
- [ ] Validation email không hợp lệ
- [ ] Validation mật khẩu < 6 ký tự
- [ ] Validation tên người dùng < 3 ký tự (khi đăng ký)
- [ ] Hiển thị/ẩn mật khẩu
- [ ] Gradient background hiển thị đẹp
- [ ] Icon thư viện hiển thị chính xác

**Cách test:**
1. Khởi động app → Màn hình đăng nhập xuất hiện
2. Nhập email không có @ → Hiển thị lỗi "Email không hợp lệ"
3. Nhập mật khẩu 5 ký tự → Hiển thị lỗi "Mật khẩu phải có ít nhất 6 ký tự"
4. Click "Chưa có tài khoản? Đăng ký ngay" → Chuyển sang form đăng ký
5. Click icon mắt → Mật khẩu hiển thị/ẩn

**Tạm thời:**
- Click "ĐĂNG NHẬP" sẽ không làm gì (chờ Giai đoạn 2)
- Để test các màn hình khác, thay đổi trong `main.dart`:
```dart
// Comment dòng này
// home: const LoginScreen(),
// Uncomment dòng này
home: const HomeScreen(),
```

---

### 2. Test Màn hình Chính (HomeScreen)

#### Test Cases:
- [ ] Bottom Navigation Bar hiển thị 3 tabs
- [ ] Tab "Sách" hoạt động
- [ ] Tab "Lịch sử" hoạt động
- [ ] Tab "Cá nhân" hoạt động
- [ ] Icon của mỗi tab hiển thị đúng
- [ ] Chuyển đổi giữa các tabs smooth

**Cách test:**
1. Mở app với `home: const HomeScreen()`
2. Click tab "Sách" → Hiển thị danh sách sách
3. Click tab "Lịch sử" → Hiển thị lịch sử mượn
4. Click tab "Cá nhân" → Hiển thị trang profile

---

### 3. Test Màn hình Danh mục Sách

#### Test Cases:
- [ ] Hiển thị danh sách sách mẫu trong GridView
- [ ] Thanh tìm kiếm hoạt động
- [ ] Filter theo thể loại hoạt động
- [ ] Click vào sách → Chuyển sang màn hình chi tiết
- [ ] Icon "Còn sách"/"Hết sách" hiển thị đúng
- [ ] Floating Action Button hiển thị (cho thêm sách)
- [ ] Icon thông báo trên AppBar

**Cách test:**
1. Vào tab "Sách"
2. Gõ "Clean" vào search → Chỉ hiển thị sách có tên chứa "Clean"
3. Click vào filter chip "Lập trình" → Chỉ hiển thị sách thể loại Lập trình
4. Click nút X trong search → Xóa search query
5. Click vào một card sách → Chuyển sang màn hình chi tiết

**Dữ liệu mẫu:**
- Clean Code (Còn 3/5 cuốn)
- Design Patterns (Còn 1/3 cuốn)
- The Pragmatic Programmer (Còn 4/4 cuốn)

---

### 4. Test Màn hình Chi tiết Sách

#### Test Cases:
- [ ] Hiển thị đầy đủ thông tin sách
- [ ] Placeholder image hiển thị khi không có ảnh bìa
- [ ] Card trạng thái màu xanh nếu còn sách
- [ ] Card trạng thái màu đỏ nếu hết sách
- [ ] Hiển thị số lượng "X/Y cuốn"
- [ ] Nút "MƯỢN SÁCH" chỉ hiển thị khi còn sách
- [ ] Click "MƯỢN SÁCH" → Hiển thị dialog xác nhận
- [ ] Click "Xác nhận" → Hiển thị SnackBar thành công
- [ ] Icon edit trên AppBar (cho thủ thư)

**Cách test:**
1. Click vào một cuốn sách từ danh mục
2. Kiểm tra thông tin hiển thị: Tên, tác giả, thể loại, ISBN
3. Kiểm tra trạng thái: "Còn sách" (màu xanh) hoặc "Hết sách" (màu đỏ)
4. Click nút "MƯỢN SÁCH" → Dialog xuất hiện
5. Click "Xác nhận" → SnackBar màu xanh "Mượn sách thành công!"
6. Click "Hủy" → Dialog đóng

---

### 5. Test Màn hình Lịch sử Mượn

#### Test Cases:
- [ ] Hiển thị 2 tabs: "Đang mượn" và "Lịch sử"
- [ ] Tab "Đang mượn" hiển thị sách đang mượn
- [ ] Tab "Lịch sử" hiển thị sách đã trả
- [ ] Hiển thị ngày mượn, hạn trả đúng định dạng
- [ ] Cảnh báo "Quá hạn X ngày" hiển thị đỏ
- [ ] Status chip màu đúng (Đang mượn: xanh, Đã trả: xanh lá)
- [ ] Nút "TRẢ SÁCH" chỉ hiển thị ở tab "Đang mượn"
- [ ] Click "TRẢ SÁCH" → Dialog xác nhận
- [ ] Empty state khi không có dữ liệu

**Cách test:**
1. Vào tab "Lịch sử"
2. Tab "Đang mượn" → Xem sách đang mượn
3. Kiểm tra ngày mượn, hạn trả format dd/MM/yyyy
4. Nếu có sách quá hạn → Box màu đỏ cảnh báo
5. Click "TRẢ SÁCH" → Dialog xuất hiện
6. Click "Xác nhận" → SnackBar "Trả sách thành công!"
7. Tab "Lịch sử" → Xem sách đã trả

**Dữ liệu mẫu:**
- Clean Code: Đang mượn (hạn trả 4 ngày nữa)
- Design Patterns: Đã trả 15 ngày trước

---

### 6. Test Màn hình Cá nhân (Profile)

#### Test Cases:
- [ ] Hiển thị thông tin user: Avatar, tên, email, role
- [ ] Gradient background đẹp
- [ ] Menu items có icon và chevron
- [ ] Menu "QUẢN TRỊ" chỉ hiển thị cho Thủ thư/Admin
- [ ] Click "Đăng xuất" → Dialog xác nhận
- [ ] Các menu item có thể click (tạm thời chưa làm gì)

**Cách test:**
1. Vào tab "Cá nhân"
2. Kiểm tra thông tin: Avatar tròn, tên, email, role chip
3. Scroll menu → Kiểm tra các items:
   - Thông tin cá nhân
   - Thông báo
   - Lịch sử mượn sách
   - (Nếu là thủ thư) Quản lý sách, Quản lý người dùng, Thống kê
   - Cài đặt
   - Trợ giúp
   - Đăng xuất (màu đỏ)
4. Click "Đăng xuất" → Dialog xác nhận
5. Click "Đăng xuất" trong dialog → (Tạm thời chỉ đóng dialog)

**User mẫu:**
- Tên: "Người dùng mẫu"
- Email: "user@example.com"
- Role: User

**Để test role Thủ thư:**
Trong `profile_screen.dart`, thay đổi:
```dart
User get _currentUser => User(
  ...
  role: UserRole.librarian, // Thay đổi ở đây
);
```

---

## Kiểm tra Visual

### Desktop (Windows)
```bash
flutter run -d windows
```
Kiểm tra:
- [ ] Responsive layout
- [ ] Hover effects
- [ ] Click interactions

### Mobile (Android/iOS)
```bash
flutter run
```
Kiểm tra:
- [ ] Touch interactions
- [ ] Scrolling smooth
- [ ] Keyboard không che input fields
- [ ] Bottom Navigation accessible

### Web
```bash
flutter run -d chrome
```
Kiểm tra:
- [ ] Responsive design
- [ ] Browser compatibility
- [ ] Navigation with mouse

---

## Known Issues (Giai đoạn 1)

### ⚠️ Chức năng chưa hoạt động:
1. **Đăng nhập/Đăng ký**: Form validation hoạt động nhưng không kết nối backend
2. **Mượn sách**: Chỉ hiển thị dialog, không lưu dữ liệu
3. **Trả sách**: Chỉ hiển thị dialog, không cập nhật dữ liệu
4. **Thông báo**: Icon hiển thị nhưng chưa có màn hình thông báo
5. **Quản lý sách**: Menu hiển thị nhưng chưa có màn hình quản lý
6. **Upload ảnh**: FloatingActionButton và Edit button chưa hoạt động

### ✅ Chức năng hoạt động:
1. **Navigation**: Tất cả navigation giữa các màn hình
2. **UI/UX**: Tất cả giao diện hiển thị đẹp
3. **Search & Filter**: Tìm kiếm và lọc sách từ dữ liệu mẫu
4. **Form Validation**: Tất cả validation trong form đăng nhập
5. **Tabs**: TabBar trong màn hình lịch sử mượn

---

## Checklist Hoàn thành Giai đoạn 1

- [x] Models (User, Book, Loan)
- [x] Màn hình đăng nhập/đăng ký với form validation
- [x] Màn hình chính với BottomNavigationBar
- [x] Màn hình danh mục sách với search & filter
- [x] Màn hình chi tiết sách
- [x] Màn hình lịch sử mượn với tabs
- [x] Màn hình profile với menu phân quyền
- [x] BookCard widget
- [x] No errors in flutter analyze
- [x] Dependencies installed
- [x] Assets folders created
- [x] Documentation (README, PROJECT_STATUS)

---

## Chuẩn bị cho Giai đoạn 2

### Cần cài đặt:
1. PostgreSQL database
2. Thiết lập schema (xem file `database_schema.sql` sẽ tạo)
3. Cấu hình connection string

### Các file cần tạo:
- `lib/services/database_service.dart`
- `lib/services/auth_service.dart`
- `lib/providers/auth_provider.dart`
- `lib/providers/book_provider.dart`
- `lib/providers/loan_provider.dart`
- `lib/config/database_config.dart`

---

## Ghi chú
- Tất cả TODO comments đánh dấu chức năng cần implement trong Giai đoạn 2
- Dữ liệu mẫu được hard-code trong các màn hình
- Sau khi hoàn thành Giai đoạn 2, cần test lại toàn bộ với dữ liệu thực
