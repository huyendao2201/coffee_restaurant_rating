# 📋 DANH SÁCH CHỨC NĂNG - ỨNG DỤNG TÌM KIẾM QUÁN CÀ PHÊ/NHÀ HÀNG

> **Tài liệu liên quan:** [Sơ đồ Use Case & Đặc tả chi tiết](./usecase_diagram.md)

---

## 📊 Tổng quan

| Thống kê | Số lượng |
|----------|----------|
| **Tổng số chức năng** | 31 Use Cases |
| **Actors** | 5 (Guest, User, Owner, Admin, System) |
| **Màn hình** | 28 screens |

---

## 🔐 Authentication & User Management

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Đăng ký | Tạo tài khoản với email/password | Guest |
| Đăng nhập | Xác thực Firebase Auth | Guest |
| Đăng xuất | Logout và clear session | User+ |
| Quên mật khẩu | Gửi email reset password | Guest |
| Chỉnh sửa hồ sơ | Cập nhật tên, avatar | User+ |
| Phân quyền | User / Owner / Admin roles | System |

---

## 🏠 Home & Tìm kiếm

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Danh sách quán | Hiển thị tất cả quán đã duyệt | All |
| Tìm kiếm | Tìm theo tên quán, địa chỉ | All |
| Lọc theo danh mục | Coffee, Restaurant, Bakery, Bar, Fastfood | All |
| Lọc theo rating | Từ 1-5 sao | All |
| Sắp xếp | Mới nhất, Rating cao/thấp, Tên A-Z | All |
| Pull to refresh | Làm mới danh sách | All |

---

## 🗺️ Bản đồ & Vị trí

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Xem bản đồ | OpenStreetMap với markers | All |
| Vị trí hiện tại | GPS location | All |
| Highlight quán | Đánh dấu quán được chọn | All |
| Filter trên map | Lọc theo category/rating | All |
| Quán gần đây | NearbyScreen - sắp xếp theo khoảng cách | All |
| Chỉ đường | DirectionsScreen - đường đi từ vị trí hiện tại | All |
| Mở Google Maps | Chỉ đường chi tiết bằng app ngoài | All |

---

## 📍 Chi tiết quán

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Thông tin quán | Tên, địa chỉ, SĐT, mô tả | All |
| Hình ảnh | Gallery ảnh quán (fullscreen) | All |
| Rating trung bình | Hiển thị sao và số đánh giá | All |
| Danh sách đánh giá | Reviews từ users | All |
| Xem trên bản đồ | Map preview | All |
| Chỉ đường | Navigation đến quán | All |
| Gọi điện | Mở app điện thoại | All |

---

## ⭐ Đánh giá (Reviews)

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Viết đánh giá | Rating 1-5 sao + comment | User+ |
| Chụp ảnh | Camera capture | User+ |
| Chọn ảnh từ gallery | Image picker | User+ |
| Sửa đánh giá | Edit review đã viết | User+ |
| Xóa đánh giá | Delete review | User+ |
| Đánh giá của tôi | MyReviewsScreen - xem tất cả review đã viết | User+ |
| Phản hồi từ owner | Owner reply to reviews | Owner+ |

---

## ❤️ Yêu thích

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Thêm yêu thích | Toggle favorite | User+ |
| Danh sách yêu thích | FavoritesScreen | User+ |
| Xóa khỏi yêu thích | Remove from favorites | User+ |

---

## 🏪 Quản lý quán (Owner/User)

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Thêm quán mới | AddEditPlaceScreen với form đầy đủ | User+ |
| Chọn vị trí trên map | LocationPickerScreen | User+ |
| Upload ảnh quán | Multiple images | User+ |
| Quán của tôi | MyPlacesScreen - danh sách quán đã gửi | Owner+ |
| Trạng thái duyệt | Hiển thị "Chờ duyệt" / "Đã duyệt" | Owner+ |
| Sửa thông tin quán | Edit place (chỉ quán của mình) | Owner+ |

---

## 👨‍💼 Admin Dashboard

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Dashboard | Thống kê tổng quan (quán, users, reviews, reports) | Admin |
| Số quán chờ duyệt | Badge + alert | Admin |
| Duyệt quán mới | Approve pending places | Admin |
| Từ chối/Hủy duyệt quán | Reject/unapprove places | Admin |
| **Quản lý quán** | CRUD tất cả quán + Filter (category, rating, sort) | Admin |
| **Quản lý users** | Xem, thay đổi role, xóa + Filter (role, sort) | Admin |
| **Quản lý đánh giá** | Xem, xóa review/reply + Filter (rating, reply, sort) | Admin |
| **Quản lý reports** | Xem, đánh dấu đã đọc, xóa + Filter (type, sort) | Admin |

---

## 🚨 Báo cáo vi phạm

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Báo cáo quán | Report place | User+ |
| Báo cáo đánh giá | Report review | User+ |
| Chọn lý do | Thông tin sai, Đã đóng cửa, Spam, Không phù hợp, Khác | User+ |
| Mô tả chi tiết | Additional message | User+ |

---

## 🔔 Thông báo (Notifications)

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Push notification | Khi có đánh giá mới cho quán | System → Owner |
| Local notification | Hiển thị khi app đang mở | System |
| Background notification | Nhận khi app ở background | System |
| Tap to navigate | Mở chi tiết quán từ notification | User+ |
| Toggle on/off | Bật/tắt trong Settings | User+ |
| Danh sách thông báo | NotificationsScreen | User+ |

---

## ⚙️ Cài đặt

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Chỉnh sửa hồ sơ | Edit profile | User+ |
| Cài đặt thông báo | Toggle notifications | User+ |
| Về ứng dụng | App info | All |
| Developer Tools | Seed data, debug | Admin |

---

## 🛠️ Developer Tools

| Chức năng | Mô tả | Actor |
|-----------|-------|-------|
| Seed demo data | Tạo dữ liệu mẫu | Admin |
| Create demo accounts | User, Owner, Admin accounts | Admin |
| Clear all data | Xóa toàn bộ dữ liệu | Admin |

---

## 📱 Danh sách màn hình (28 screens)

### Authentication
1. `LoginScreen` - Đăng nhập
2. `RegisterScreen` - Đăng ký
3. `ForgotPasswordScreen` - Quên mật khẩu

### Main
4. `MainScreen` - Bottom navigation container
5. `HomeScreen` - Danh sách quán
6. `SearchScreen` - Tìm kiếm
7. `MapScreen` - Bản đồ
8. `FavoritesScreen` - Yêu thích
9. `ProfileScreen` - Hồ sơ

### Place
10. `PlaceDetailScreen` - Chi tiết quán
11. `AddEditPlaceScreen` - Thêm/Sửa quán
12. `LocationPickerScreen` - Chọn vị trí
13. `MyPlacesScreen` - Quán của tôi
14. `NearbyScreen` - Quán gần đây
15. `DirectionsScreen` - Chỉ đường

### Review
16. `WriteReviewScreen` - Viết đánh giá
17. `MyReviewsScreen` - Đánh giá của tôi

### Profile & Settings
18. `EditProfileScreen` - Chỉnh sửa hồ sơ
19. `SettingsScreen` - Cài đặt
20. `NotificationsScreen` - Thông báo

### Report
21. `ReportScreen` - Báo cáo vi phạm

### Admin
22. `AdminDashboardScreen` - Dashboard
23. `AdminPlacesScreen` - Quản lý quán
24. `AdminUsersScreen` - Quản lý users
25. `AdminReviewsScreen` - Quản lý đánh giá
26. `AdminReportsScreen` - Quản lý báo cáo

### Common
27. `ImageGalleryScreen` - Xem ảnh fullscreen
28. `DevToolsScreen` - Developer tools

---

## 🔑 Ghi chú về Actor

| Ký hiệu | Ý nghĩa |
|---------|---------|
| **All** | Tất cả người dùng (kể cả Guest chưa đăng nhập) |
| **Guest** | Chỉ người chưa đăng nhập |
| **User+** | User, Owner, Admin (đã đăng nhập) |
| **Owner+** | Owner, Admin |
| **Admin** | Chỉ Admin |
| **System** | Hệ thống tự động |