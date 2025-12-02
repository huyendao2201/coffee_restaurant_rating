# 📊 SƠ ĐỒ USE CASE - ỨNG DỤNG TÌM KIẾM QUÁN CÀ PHÊ/NHÀ HÀNG

## 1. Tổng quan hệ thống

### 1.1 Actors (Tác nhân)

| Actor | Mô tả |
|-------|-------|
| **Guest** | Người dùng chưa đăng nhập, chỉ có thể xem thông tin |
| **User** | Người dùng đã đăng nhập, có thể đánh giá, yêu thích, báo cáo |
| **Owner** | Chủ quán, có thể thêm/sửa quán của mình, phản hồi đánh giá |
| **Admin** | Quản trị viên, có toàn quyền quản lý hệ thống |
| **System** | Hệ thống tự động (Firebase Functions, Push Notification) |

### 1.2 Quan hệ kế thừa
```
Guest ◄── User ◄── Owner ◄── Admin
```
- User kế thừa tất cả quyền của Guest
- Owner kế thừa tất cả quyền của User
- Admin kế thừa tất cả quyền của Owner

---

## 2. Sơ đồ Use Case tổng quan

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                           HỆ THỐNG TÌM KIẾM QUÁN CÀ PHÊ/NHÀ HÀNG                    │
├─────────────────────────────────────────────────────────────────────────────────────┤
│                                                                                      │
│  ┌─────────┐                                                        ┌─────────┐     │
│  │  Guest  │                                                        │  System │     │
│  └────┬────┘                                                        └────┬────┘     │
│       │                                                                  │          │
│       │    ┌──────────────────────────────────────────────────┐         │          │
│       ├───►│ UC01: Xem danh sách quán                         │         │          │
│       ├───►│ UC02: Tìm kiếm quán                              │         │          │
│       ├───►│ UC03: Lọc quán theo danh mục/rating              │         │          │
│       ├───►│ UC04: Xem chi tiết quán                          │         │          │
│       ├───►│ UC05: Xem bản đồ                                 │         │          │
│       ├───►│ UC06: Xem quán gần đây                           │         │          │
│       ├───►│ UC07: Xem chỉ đường đến quán                     │         │          │
│       └───►│ UC08: Xem đánh giá của quán                      │         │          │
│            └──────────────────────────────────────────────────┘         │          │
│                                                                         │          │
│  ┌─────────┐                                                            │          │
│  │  User   │                                                            │          │
│  └────┬────┘                                                            │          │
│       │    ┌──────────────────────────────────────────────────┐         │          │
│       ├───►│ UC09: Đăng ký tài khoản                          │         │          │
│       ├───►│ UC10: Đăng nhập                                  │         │          │
│       ├───►│ UC11: Đăng xuất                                  │         │          │
│       ├───►│ UC12: Quên mật khẩu                              │         │          │
│       ├───►│ UC13: Chỉnh sửa hồ sơ                            │         │          │
│       ├───►│ UC14: Viết đánh giá                              │◄────────┤          │
│       ├───►│ UC15: Sửa đánh giá                               │  <<include>>       │
│       ├───►│ UC16: Xóa đánh giá                               │  Gửi thông báo     │
│       ├───►│ UC17: Thêm/Xóa yêu thích                         │         │          │
│       ├───►│ UC18: Xem danh sách yêu thích                    │         │          │
│       ├───►│ UC19: Báo cáo vi phạm                            │         │          │
│       ├───►│ UC20: Xem thông báo                              │◄────────┤          │
│       ├───►│ UC21: Cài đặt thông báo                          │  Push notification │
│       └───►│ UC22: Thêm quán mới                              │         │          │
│            └──────────────────────────────────────────────────┘         │          │
│                                                                         │          │
│  ┌─────────┐                                                            │          │
│  │  Owner  │                                                            │          │
│  └────┬────┘                                                            │          │
│       │    ┌──────────────────────────────────────────────────┐         │          │
│       ├───►│ UC23: Quản lý quán của tôi                       │         │          │
│       ├───►│ UC24: Sửa thông tin quán                         │         │          │
│       └───►│ UC25: Phản hồi đánh giá                          │         │          │
│            └──────────────────────────────────────────────────┘         │          │
│                                                                         │          │
│  ┌─────────┐                                                            │          │
│  │  Admin  │                                                            │          │
│  └────┬────┘                                                            │          │
│       │    ┌──────────────────────────────────────────────────┐         │          │
│       ├───►│ UC26: Xem Dashboard thống kê                     │         │          │
│       ├───►│ UC27: Duyệt/Từ chối quán                         │         │          │
│       ├───►│ UC28: Quản lý quán (CRUD)                        │         │          │
│       ├───►│ UC29: Quản lý người dùng                         │         │          │
│       ├───►│ UC30: Quản lý đánh giá                           │         │          │
│       └───►│ UC31: Quản lý báo cáo vi phạm                    │         │          │
│            └──────────────────────────────────────────────────┘         │          │
│                                                                                      │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Đặc tả chi tiết từng Use Case

---

### UC01: Xem danh sách quán

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC01 |
| **Tên Use Case** | Xem danh sách quán |
| **Actor** | Guest, User, Owner, Admin |
| **Mô tả** | Người dùng xem danh sách tất cả các quán đã được duyệt |
| **Tiền điều kiện** | Không |
| **Hậu điều kiện** | Hiển thị danh sách quán |

**Luồng chính:**
1. Người dùng mở ứng dụng
2. Hệ thống hiển thị màn hình Home với danh sách quán
3. Hệ thống load dữ liệu từ Firestore (chỉ quán đã duyệt)
4. Hiển thị danh sách quán với: tên, địa chỉ, rating, ảnh đại diện

**Luồng thay thế:**
- 4a. Không có quán nào: Hiển thị thông báo "Chưa có quán nào"
- 4b. Lỗi kết nối: Hiển thị thông báo lỗi và nút thử lại

**Yêu cầu đặc biệt:**
- Pull to refresh để làm mới danh sách
- Lazy loading khi scroll

---

### UC02: Tìm kiếm quán

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC02 |
| **Tên Use Case** | Tìm kiếm quán |
| **Actor** | Guest, User, Owner, Admin |
| **Mô tả** | Người dùng tìm kiếm quán theo tên hoặc địa chỉ |
| **Tiền điều kiện** | Đang ở màn hình Home hoặc Search |
| **Hậu điều kiện** | Hiển thị kết quả tìm kiếm |

**Luồng chính:**
1. Người dùng nhấn vào ô tìm kiếm
2. Hệ thống hiển thị màn hình Search
3. Người dùng nhập từ khóa tìm kiếm
4. Hệ thống tìm kiếm real-time khi người dùng gõ
5. Hiển thị kết quả phù hợp

**Luồng thay thế:**
- 5a. Không tìm thấy: Hiển thị "Không tìm thấy kết quả"

---

### UC03: Lọc quán theo danh mục/rating

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC03 |
| **Tên Use Case** | Lọc quán theo danh mục/rating |
| **Actor** | Guest, User, Owner, Admin |
| **Mô tả** | Người dùng lọc danh sách quán theo tiêu chí |
| **Tiền điều kiện** | Đang xem danh sách quán |
| **Hậu điều kiện** | Hiển thị danh sách quán đã lọc |

**Luồng chính:**
1. Người dùng chọn filter (danh mục hoặc rating)
2. Hệ thống áp dụng bộ lọc
3. Hiển thị danh sách quán phù hợp với filter

**Danh mục có sẵn:**
- Coffee (Cà phê)
- Restaurant (Nhà hàng)
- Bar
- Bakery (Tiệm bánh)
- Fast Food (Đồ ăn nhanh)

**Rating filter:**
- 4+ sao (Cao)
- 3-4 sao (Trung bình)
- Dưới 3 sao (Thấp)

---

### UC04: Xem chi tiết quán

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC04 |
| **Tên Use Case** | Xem chi tiết quán |
| **Actor** | Guest, User, Owner, Admin |
| **Mô tả** | Người dùng xem thông tin chi tiết của một quán |
| **Tiền điều kiện** | Đã chọn một quán từ danh sách |
| **Hậu điều kiện** | Hiển thị màn hình chi tiết quán |

**Luồng chính:**
1. Người dùng nhấn vào một quán trong danh sách
2. Hệ thống điều hướng đến PlaceDetailScreen
3. Hiển thị thông tin chi tiết:
   - Tên quán
   - Địa chỉ
   - Số điện thoại
   - Mô tả
   - Gallery ảnh
   - Rating trung bình
   - Số lượng đánh giá
   - Danh sách đánh giá
   - Bản đồ vị trí

**Các action có sẵn:**
- Gọi điện
- Xem chỉ đường
- Thêm/Xóa yêu thích (User)
- Viết đánh giá (User)
- Báo cáo (User)

---

### UC05: Xem bản đồ

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC05 |
| **Tên Use Case** | Xem bản đồ |
| **Actor** | Guest, User, Owner, Admin |
| **Mô tả** | Người dùng xem vị trí các quán trên bản đồ |
| **Tiền điều kiện** | Cấp quyền truy cập vị trí (tùy chọn) |
| **Hậu điều kiện** | Hiển thị bản đồ với markers |

**Luồng chính:**
1. Người dùng chọn tab Map từ bottom navigation
2. Hệ thống hiển thị bản đồ OpenStreetMap
3. Hiển thị markers cho tất cả quán đã duyệt
4. Nếu có quyền GPS: hiển thị vị trí hiện tại

**Luồng thay thế:**
- 4a. Không có quyền GPS: Hiển thị bản đồ mặc định (Việt Nam)

**Tương tác:**
- Nhấn marker: Hiển thị popup thông tin quán
- Nhấn popup: Mở chi tiết quán
- Filter: Lọc quán theo danh mục/rating

---

### UC06: Xem quán gần đây

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC06 |
| **Tên Use Case** | Xem quán gần đây |
| **Actor** | Guest, User, Owner, Admin |
| **Mô tả** | Người dùng xem danh sách quán sắp xếp theo khoảng cách |
| **Tiền điều kiện** | Cấp quyền truy cập vị trí |
| **Hậu điều kiện** | Hiển thị danh sách quán gần nhất |

**Luồng chính:**
1. Người dùng chọn "Quán gần đây" từ Home
2. Hệ thống lấy vị trí GPS hiện tại
3. Tính khoảng cách đến từng quán
4. Sắp xếp và hiển thị theo khoảng cách tăng dần

**Luồng thay thế:**
- 2a. Không có quyền GPS: Yêu cầu cấp quyền
- 2b. Từ chối cấp quyền: Hiển thị thông báo cần quyền vị trí

---

### UC07: Xem chỉ đường đến quán

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC07 |
| **Tên Use Case** | Xem chỉ đường đến quán |
| **Actor** | Guest, User, Owner, Admin |
| **Mô tả** | Người dùng xem đường đi từ vị trí hiện tại đến quán |
| **Tiền điều kiện** | Cấp quyền truy cập vị trí |
| **Hậu điều kiện** | Hiển thị đường đi trên bản đồ |

**Luồng chính:**
1. Người dùng nhấn "Chỉ đường" từ chi tiết quán
2. Hệ thống lấy vị trí GPS hiện tại
3. Gọi OSRM API để lấy route
4. Hiển thị đường đi trên bản đồ
5. Hiển thị thông tin: khoảng cách, thời gian ước tính

**Luồng thay thế:**
- 5a. Người dùng chọn "Mở Google Maps": Mở app Google Maps với đường đi

---

### UC08: Xem đánh giá của quán

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC08 |
| **Tên Use Case** | Xem đánh giá của quán |
| **Actor** | Guest, User, Owner, Admin |
| **Mô tả** | Người dùng xem danh sách đánh giá của một quán |
| **Tiền điều kiện** | Đang ở màn hình chi tiết quán |
| **Hậu điều kiện** | Hiển thị danh sách đánh giá |

**Luồng chính:**
1. Người dùng scroll đến phần đánh giá trong chi tiết quán
2. Hệ thống load danh sách đánh giá từ Firestore
3. Hiển thị mỗi đánh giá với:
   - Tên người đánh giá
   - Avatar
   - Rating (sao)
   - Nội dung comment
   - Ảnh đính kèm (nếu có)
   - Thời gian đánh giá
   - Phản hồi từ owner (nếu có)

---

### UC09: Đăng ký tài khoản

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC09 |
| **Tên Use Case** | Đăng ký tài khoản |
| **Actor** | Guest |
| **Mô tả** | Người dùng tạo tài khoản mới |
| **Tiền điều kiện** | Chưa có tài khoản |
| **Hậu điều kiện** | Tài khoản được tạo và đăng nhập |

**Luồng chính:**
1. Người dùng nhấn "Đăng ký"
2. Hệ thống hiển thị form đăng ký
3. Người dùng nhập:
   - Họ tên
   - Email
   - Mật khẩu
   - Xác nhận mật khẩu
4. Nhấn "Đăng ký"
5. Hệ thống validate dữ liệu
6. Tạo tài khoản Firebase Auth
7. Tạo document user trong Firestore
8. Tự động đăng nhập và chuyển đến Home

**Luồng thay thế:**
- 5a. Email đã tồn tại: Hiển thị lỗi "Email đã được sử dụng"
- 5b. Mật khẩu yếu: Hiển thị lỗi "Mật khẩu phải có ít nhất 6 ký tự"
- 5c. Mật khẩu không khớp: Hiển thị lỗi "Mật khẩu xác nhận không khớp"

---

### UC10: Đăng nhập

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC10 |
| **Tên Use Case** | Đăng nhập |
| **Actor** | Guest |
| **Mô tả** | Người dùng đăng nhập vào hệ thống |
| **Tiền điều kiện** | Đã có tài khoản |
| **Hậu điều kiện** | Đăng nhập thành công |

**Luồng chính:**
1. Người dùng nhấn "Đăng nhập"
2. Hệ thống hiển thị form đăng nhập
3. Người dùng nhập email và mật khẩu
4. Nhấn "Đăng nhập"
5. Hệ thống xác thực với Firebase Auth
6. Lấy thông tin user từ Firestore
7. Chuyển đến màn hình Home

**Luồng thay thế:**
- 5a. Email không tồn tại: Hiển thị lỗi "Tài khoản không tồn tại"
- 5b. Sai mật khẩu: Hiển thị lỗi "Mật khẩu không đúng"

---

### UC11: Đăng xuất

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC11 |
| **Tên Use Case** | Đăng xuất |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng đăng xuất khỏi hệ thống |
| **Tiền điều kiện** | Đã đăng nhập |
| **Hậu điều kiện** | Đăng xuất thành công |

**Luồng chính:**
1. Người dùng vào Settings
2. Nhấn "Đăng xuất"
3. Hệ thống hiển thị dialog xác nhận
4. Người dùng xác nhận
5. Hệ thống đăng xuất Firebase Auth
6. Xóa FCM token
7. Chuyển về màn hình Login

---

### UC12: Quên mật khẩu

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC12 |
| **Tên Use Case** | Quên mật khẩu |
| **Actor** | Guest |
| **Mô tả** | Người dùng yêu cầu reset mật khẩu |
| **Tiền điều kiện** | Đã có tài khoản |
| **Hậu điều kiện** | Email reset mật khẩu được gửi |

**Luồng chính:**
1. Người dùng nhấn "Quên mật khẩu" từ màn hình Login
2. Hệ thống hiển thị form nhập email
3. Người dùng nhập email
4. Nhấn "Gửi"
5. Hệ thống gửi email reset password qua Firebase Auth
6. Hiển thị thông báo "Đã gửi email reset mật khẩu"

**Luồng thay thế:**
- 5a. Email không tồn tại: Hiển thị lỗi "Email không tồn tại trong hệ thống"

---

### UC13: Chỉnh sửa hồ sơ

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC13 |
| **Tên Use Case** | Chỉnh sửa hồ sơ |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng cập nhật thông tin cá nhân |
| **Tiền điều kiện** | Đã đăng nhập |
| **Hậu điều kiện** | Thông tin được cập nhật |

**Luồng chính:**
1. Người dùng vào Profile > Chỉnh sửa hồ sơ
2. Hệ thống hiển thị form với thông tin hiện tại
3. Người dùng có thể thay đổi:
   - Họ tên
   - Avatar (chụp ảnh hoặc chọn từ gallery)
4. Nhấn "Lưu"
5. Hệ thống upload ảnh lên Firebase Storage (nếu có)
6. Cập nhật thông tin trong Firestore
7. Hiển thị thông báo thành công

---

### UC14: Viết đánh giá

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC14 |
| **Tên Use Case** | Viết đánh giá |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng viết đánh giá cho một quán |
| **Tiền điều kiện** | Đã đăng nhập, chưa đánh giá quán này |
| **Hậu điều kiện** | Đánh giá được lưu, rating quán được cập nhật |

**Luồng chính:**
1. Người dùng nhấn "Viết đánh giá" từ chi tiết quán
2. Hệ thống hiển thị WriteReviewScreen
3. Người dùng:
   - Chọn rating (1-5 sao)
   - Nhập nội dung đánh giá
   - Thêm ảnh (tùy chọn)
4. Nhấn "Gửi đánh giá"
5. Hệ thống validate (rating bắt buộc)
6. Upload ảnh lên Firebase Storage (nếu có)
7. Lưu review vào Firestore
8. Cập nhật avgRating và reviewCount của quán
9. **<<include>> Gửi thông báo cho Owner**
10. Quay về chi tiết quán

**Luồng thay thế:**
- 3a. Đã đánh giá trước đó: Chuyển sang UC15 (Sửa đánh giá)

---

### UC15: Sửa đánh giá

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC15 |
| **Tên Use Case** | Sửa đánh giá |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng sửa đánh giá đã viết |
| **Tiền điều kiện** | Đã viết đánh giá cho quán này |
| **Hậu điều kiện** | Đánh giá được cập nhật |

**Luồng chính:**
1. Người dùng nhấn "Sửa" trên đánh giá của mình
2. Hệ thống hiển thị form với dữ liệu hiện tại
3. Người dùng chỉnh sửa rating/comment/ảnh
4. Nhấn "Cập nhật"
5. Hệ thống cập nhật review trong Firestore
6. Cập nhật lại avgRating của quán
7. Hiển thị thông báo thành công

---

### UC16: Xóa đánh giá

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC16 |
| **Tên Use Case** | Xóa đánh giá |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng xóa đánh giá đã viết |
| **Tiền điều kiện** | Đã viết đánh giá |
| **Hậu điều kiện** | Đánh giá bị xóa |

**Luồng chính:**
1. Người dùng nhấn "Xóa" trên đánh giá của mình
2. Hệ thống hiển thị dialog xác nhận
3. Người dùng xác nhận
4. Hệ thống xóa review từ Firestore
5. Xóa ảnh từ Firebase Storage (nếu có)
6. Cập nhật lại avgRating và reviewCount của quán
7. Hiển thị thông báo thành công

---

### UC17: Thêm/Xóa yêu thích

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC17 |
| **Tên Use Case** | Thêm/Xóa yêu thích |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng toggle trạng thái yêu thích của quán |
| **Tiền điều kiện** | Đã đăng nhập |
| **Hậu điều kiện** | Trạng thái yêu thích được cập nhật |

**Luồng chính:**
1. Người dùng nhấn icon heart trên quán
2. Hệ thống kiểm tra trạng thái hiện tại
3. Nếu chưa yêu thích: Thêm vào favorites
4. Nếu đã yêu thích: Xóa khỏi favorites
5. Cập nhật UI (icon heart filled/outlined)

---

### UC18: Xem danh sách yêu thích

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC18 |
| **Tên Use Case** | Xem danh sách yêu thích |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng xem các quán đã yêu thích |
| **Tiền điều kiện** | Đã đăng nhập |
| **Hậu điều kiện** | Hiển thị danh sách yêu thích |

**Luồng chính:**
1. Người dùng chọn tab Favorites từ bottom navigation
2. Hệ thống load danh sách favorites từ Firestore
3. Hiển thị danh sách quán đã yêu thích

**Luồng thay thế:**
- 3a. Chưa có quán yêu thích: Hiển thị "Chưa có quán yêu thích"

---

### UC19: Báo cáo vi phạm

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC19 |
| **Tên Use Case** | Báo cáo vi phạm |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng báo cáo quán hoặc đánh giá vi phạm |
| **Tiền điều kiện** | Đã đăng nhập |
| **Hậu điều kiện** | Báo cáo được gửi đến Admin |

**Luồng chính:**
1. Người dùng nhấn "Báo cáo" từ chi tiết quán
2. Hệ thống hiển thị ReportScreen
3. Người dùng chọn loại vi phạm:
   - Thông tin sai lệch
   - Quán đã đóng cửa
   - Spam/Quảng cáo
   - Nội dung không phù hợp
   - Khác
4. Nhập mô tả chi tiết (tùy chọn)
5. Nhấn "Gửi báo cáo"
6. Hệ thống lưu report vào Firestore
7. Hiển thị thông báo "Đã gửi báo cáo"

---

### UC20: Xem thông báo

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC20 |
| **Tên Use Case** | Xem thông báo |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng xem danh sách thông báo |
| **Tiền điều kiện** | Đã đăng nhập |
| **Hậu điều kiện** | Hiển thị danh sách thông báo |

**Luồng chính:**
1. Người dùng nhấn icon bell từ AppBar
2. Hệ thống hiển thị NotificationsScreen
3. Load danh sách thông báo từ Firestore
4. Hiển thị thông báo với:
   - Tiêu đề
   - Nội dung
   - Thời gian
   - Trạng thái đã đọc/chưa đọc
5. Nhấn vào thông báo: Điều hướng đến nội dung liên quan

---

### UC21: Cài đặt thông báo

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC21 |
| **Tên Use Case** | Cài đặt thông báo |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng bật/tắt nhận thông báo |
| **Tiền điều kiện** | Đã đăng nhập |
| **Hậu điều kiện** | Cài đặt được lưu |

**Luồng chính:**
1. Người dùng vào Settings
2. Toggle "Nhận thông báo"
3. Nếu bật: Đăng ký FCM token
4. Nếu tắt: Hủy đăng ký FCM token
5. Lưu cài đặt vào local storage

---

### UC22: Thêm quán mới

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC22 |
| **Tên Use Case** | Thêm quán mới |
| **Actor** | User, Owner, Admin |
| **Mô tả** | Người dùng thêm quán mới vào hệ thống |
| **Tiền điều kiện** | Đã đăng nhập |
| **Hậu điều kiện** | Quán được tạo với trạng thái "Chờ duyệt" |

**Luồng chính:**
1. Người dùng nhấn "Thêm quán" từ Profile
2. Hệ thống hiển thị AddEditPlaceScreen
3. Người dùng nhập thông tin:
   - Tên quán (bắt buộc)
   - Địa chỉ (bắt buộc)
   - Số điện thoại
   - Mô tả
   - Danh mục (bắt buộc)
   - Ảnh quán
4. Chọn vị trí trên bản đồ (LocationPickerScreen)
5. Nhấn "Lưu"
6. Hệ thống validate dữ liệu
7. Upload ảnh lên Firebase Storage
8. Lưu quán vào Firestore với isApproved = false
9. Hiển thị thông báo "Quán đã được gửi, chờ Admin duyệt"

---

### UC23: Quản lý quán của tôi

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC23 |
| **Tên Use Case** | Quản lý quán của tôi |
| **Actor** | Owner, Admin |
| **Mô tả** | Owner xem danh sách quán đã tạo |
| **Tiền điều kiện** | Đã đăng nhập với role Owner |
| **Hậu điều kiện** | Hiển thị danh sách quán |

**Luồng chính:**
1. Owner vào Profile > Quán của tôi
2. Hệ thống hiển thị MyPlacesScreen
3. Load danh sách quán có ownerId = userId
4. Hiển thị với trạng thái:
   - "Đã duyệt" (badge xanh)
   - "Chờ duyệt" (badge vàng)

---

### UC24: Sửa thông tin quán

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC24 |
| **Tên Use Case** | Sửa thông tin quán |
| **Actor** | Owner, Admin |
| **Mô tả** | Owner cập nhật thông tin quán của mình |
| **Tiền điều kiện** | Là chủ quán hoặc Admin |
| **Hậu điều kiện** | Thông tin quán được cập nhật |

**Luồng chính:**
1. Owner nhấn "Sửa" trên quán của mình
2. Hệ thống hiển thị AddEditPlaceScreen với dữ liệu hiện tại
3. Owner chỉnh sửa thông tin
4. Nhấn "Cập nhật"
5. Hệ thống cập nhật trong Firestore
6. Hiển thị thông báo thành công

---

### UC25: Phản hồi đánh giá

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC25 |
| **Tên Use Case** | Phản hồi đánh giá |
| **Actor** | Owner |
| **Mô tả** | Owner phản hồi đánh giá của khách hàng |
| **Tiền điều kiện** | Là chủ quán được đánh giá |
| **Hậu điều kiện** | Phản hồi được lưu |

**Luồng chính:**
1. Owner xem đánh giá trên quán của mình
2. Nhấn "Phản hồi"
3. Nhập nội dung phản hồi
4. Nhấn "Gửi"
5. Hệ thống lưu ownerReply vào review document
6. Hiển thị phản hồi dưới đánh giá

---

### UC26: Xem Dashboard thống kê

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC26 |
| **Tên Use Case** | Xem Dashboard thống kê |
| **Actor** | Admin |
| **Mô tả** | Admin xem tổng quan hệ thống |
| **Tiền điều kiện** | Đăng nhập với role Admin |
| **Hậu điều kiện** | Hiển thị Dashboard |

**Luồng chính:**
1. Admin vào Profile > Admin Dashboard
2. Hệ thống hiển thị AdminDashboardScreen
3. Hiển thị thống kê:
   - Tổng số quán
   - Số quán chờ duyệt (badge)
   - Tổng số người dùng
   - Tổng số đánh giá
   - Số báo cáo chưa đọc (badge)
4. Menu điều hướng đến các màn hình quản lý

---

### UC27: Duyệt/Từ chối quán

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC27 |
| **Tên Use Case** | Duyệt/Từ chối quán |
| **Actor** | Admin |
| **Mô tả** | Admin duyệt hoặc từ chối quán mới |
| **Tiền điều kiện** | Có quán đang chờ duyệt |
| **Hậu điều kiện** | Quán được duyệt hoặc từ chối |

**Luồng chính (Duyệt):**
1. Admin vào Quản lý quán > Tab "Chờ duyệt"
2. Xem thông tin quán
3. Nhấn "Duyệt"
4. Hệ thống cập nhật isApproved = true
5. Quán xuất hiện trong danh sách công khai

**Luồng thay thế (Từ chối):**
1. Admin nhấn "Từ chối"
2. Hệ thống xóa quán khỏi Firestore
3. Xóa ảnh từ Storage

---

### UC28: Quản lý quán (CRUD)

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC28 |
| **Tên Use Case** | Quản lý quán (CRUD) |
| **Actor** | Admin |
| **Mô tả** | Admin quản lý toàn bộ quán trong hệ thống |
| **Tiền điều kiện** | Đăng nhập với role Admin |
| **Hậu điều kiện** | Thay đổi được lưu |

**Chức năng:**
- **Xem**: Danh sách tất cả quán với filter (category, rating, sort)
- **Tìm kiếm**: Theo tên, địa chỉ
- **Sửa**: Cập nhật thông tin bất kỳ quán nào
- **Xóa**: Xóa quán (có xác nhận)
- **Duyệt/Hủy duyệt**: Toggle trạng thái isApproved

---

### UC29: Quản lý người dùng

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC29 |
| **Tên Use Case** | Quản lý người dùng |
| **Actor** | Admin |
| **Mô tả** | Admin quản lý tài khoản người dùng |
| **Tiền điều kiện** | Đăng nhập với role Admin |
| **Hậu điều kiện** | Thay đổi được lưu |

**Chức năng:**
- **Xem**: Danh sách tất cả users với filter (role, sort)
- **Tìm kiếm**: Theo tên, email
- **Thay đổi role**: User ↔ Owner ↔ Admin
- **Xóa**: Xóa tài khoản (có xác nhận)

---

### UC30: Quản lý đánh giá

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC30 |
| **Tên Use Case** | Quản lý đánh giá |
| **Actor** | Admin |
| **Mô tả** | Admin quản lý tất cả đánh giá |
| **Tiền điều kiện** | Đăng nhập với role Admin |
| **Hậu điều kiện** | Thay đổi được lưu |

**Chức năng:**
- **Xem**: Danh sách tất cả reviews với filter (rating, reply status, sort)
- **Tìm kiếm**: Theo nội dung, tên người đánh giá
- **Xóa review**: Xóa đánh giá vi phạm
- **Xóa phản hồi**: Xóa owner reply không phù hợp
- **Xem quán**: Điều hướng đến chi tiết quán

---

### UC31: Quản lý báo cáo vi phạm

| Thuộc tính | Mô tả |
|------------|-------|
| **Mã Use Case** | UC31 |
| **Tên Use Case** | Quản lý báo cáo vi phạm |
| **Actor** | Admin |
| **Mô tả** | Admin xử lý các báo cáo từ người dùng |
| **Tiền điều kiện** | Có báo cáo trong hệ thống |
| **Hậu điều kiện** | Báo cáo được xử lý |

**Chức năng:**
- **Xem**: Danh sách báo cáo với tabs (Chưa đọc/Đã đọc/Tất cả)
- **Filter**: Theo loại báo cáo, sort
- **Tìm kiếm**: Theo tên quán, người báo cáo, nội dung
- **Đánh dấu đã đọc**: Toggle trạng thái isRead
- **Xem quán**: Điều hướng đến chi tiết quán liên quan
- **Xóa**: Xóa báo cáo đã xử lý

---

## 4. Ma trận Actor - Use Case

| Use Case | Guest | User | Owner | Admin | System |
|----------|:-----:|:----:|:-----:|:-----:|:------:|
| UC01: Xem danh sách quán | ✓ | ✓ | ✓ | ✓ | |
| UC02: Tìm kiếm quán | ✓ | ✓ | ✓ | ✓ | |
| UC03: Lọc quán | ✓ | ✓ | ✓ | ✓ | |
| UC04: Xem chi tiết quán | ✓ | ✓ | ✓ | ✓ | |
| UC05: Xem bản đồ | ✓ | ✓ | ✓ | ✓ | |
| UC06: Xem quán gần đây | ✓ | ✓ | ✓ | ✓ | |
| UC07: Xem chỉ đường | ✓ | ✓ | ✓ | ✓ | |
| UC08: Xem đánh giá | ✓ | ✓ | ✓ | ✓ | |
| UC09: Đăng ký | ✓ | | | | |
| UC10: Đăng nhập | ✓ | | | | |
| UC11: Đăng xuất | | ✓ | ✓ | ✓ | |
| UC12: Quên mật khẩu | ✓ | | | | |
| UC13: Chỉnh sửa hồ sơ | | ✓ | ✓ | ✓ | |
| UC14: Viết đánh giá | | ✓ | ✓ | ✓ | ✓ |
| UC15: Sửa đánh giá | | ✓ | ✓ | ✓ | |
| UC16: Xóa đánh giá | | ✓ | ✓ | ✓ | |
| UC17: Thêm/Xóa yêu thích | | ✓ | ✓ | ✓ | |
| UC18: Xem yêu thích | | ✓ | ✓ | ✓ | |
| UC19: Báo cáo vi phạm | | ✓ | ✓ | ✓ | |
| UC20: Xem thông báo | | ✓ | ✓ | ✓ | ✓ |
| UC21: Cài đặt thông báo | | ✓ | ✓ | ✓ | |
| UC22: Thêm quán mới | | ✓ | ✓ | ✓ | |
| UC23: Quản lý quán của tôi | | | ✓ | ✓ | |
| UC24: Sửa thông tin quán | | | ✓ | ✓ | |
| UC25: Phản hồi đánh giá | | | ✓ | ✓ | |
| UC26: Xem Dashboard | | | | ✓ | |
| UC27: Duyệt/Từ chối quán | | | | ✓ | |
| UC28: Quản lý quán (CRUD) | | | | ✓ | |
| UC29: Quản lý người dùng | | | | ✓ | |
| UC30: Quản lý đánh giá | | | | ✓ | |
| UC31: Quản lý báo cáo | | | | ✓ | |

---

## 5. Quan hệ giữa các Use Case

### 5.1 Include (Bao gồm)
- UC14 (Viết đánh giá) **<<include>>** Gửi thông báo cho Owner
- UC22 (Thêm quán) **<<include>>** Chọn vị trí trên bản đồ

### 5.2 Extend (Mở rộng)
- UC04 (Xem chi tiết) **<<extend>>** UC17 (Thêm yêu thích)
- UC04 (Xem chi tiết) **<<extend>>** UC14 (Viết đánh giá)
- UC04 (Xem chi tiết) **<<extend>>** UC19 (Báo cáo)
- UC04 (Xem chi tiết) **<<extend>>** UC07 (Xem chỉ đường)

### 5.3 Generalization (Tổng quát hóa)
- Guest ◄── User ◄── Owner ◄── Admin

---

## 6. Tổng kết

| Thống kê | Số lượng |
|----------|----------|
| **Tổng số Use Case** | 31 |
| **Use Case cho Guest** | 10 |
| **Use Case cho User** | 22 |
| **Use Case cho Owner** | 25 |
| **Use Case cho Admin** | 31 |
| **Actors** | 5 (Guest, User, Owner, Admin, System) |
