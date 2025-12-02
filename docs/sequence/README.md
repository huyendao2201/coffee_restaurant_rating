# 📊 SƠ ĐỒ SEQUENCE - TỔNG HỢP

> Ứng dụng Tìm kiếm Quán Cà phê/Nhà hàng

---

## 📁 Cấu trúc thư mục

```
docs/sequence/
├── README.md                    # File này
├── 01_auth.md                   # Xác thực (4 sơ đồ)
├── 02_browse.md                 # Xem & Tìm kiếm (4 sơ đồ)
├── 03_map.md                    # Bản đồ & Vị trí (3 sơ đồ)
├── 04_review.md                 # Đánh giá (4 sơ đồ)
├── 05_favorite_report.md        # Yêu thích & Báo cáo (4 sơ đồ)
├── 06_notification.md           # Thông báo (4 sơ đồ)
├── 07_place_management.md       # Quản lý quán (4 sơ đồ)
├── 08_admin.md                  # Quản trị Admin (6 sơ đồ)
└── 09_profile.md                # Hồ sơ & Cài đặt (4 sơ đồ)
```

---

## 📋 Danh sách sơ đồ

### Phần 1: Xác thực (`01_auth.md`)
| STT | Sơ đồ | Mô tả |
|-----|-------|-------|
| 1.1 | Đăng ký tài khoản | Người dùng tạo tài khoản mới |
| 1.2 | Đăng nhập | Người dùng đăng nhập vào hệ thống |
| 1.3 | Đăng xuất | Người dùng thoát khỏi hệ thống |
| 1.4 | Quên mật khẩu | Người dùng yêu cầu đặt lại mật khẩu |

### Phần 2: Xem & Tìm kiếm (`02_browse.md`)
| STT | Sơ đồ | Mô tả |
|-----|-------|-------|
| 2.1 | Xem danh sách quán | Hiển thị danh sách quán đã duyệt |
| 2.2 | Tìm kiếm quán | Tìm quán theo từ khóa |
| 2.3 | Lọc quán | Lọc theo danh mục và đánh giá |
| 2.4 | Xem chi tiết quán | Xem thông tin chi tiết và đánh giá |

### Phần 3: Bản đồ & Vị trí (`03_map.md`)
| STT | Sơ đồ | Mô tả |
|-----|-------|-------|
| 3.1 | Xem bản đồ | Hiển thị quán trên bản đồ |
| 3.2 | Xem quán gần đây | Danh sách quán theo khoảng cách |
| 3.3 | Xem chỉ đường | Chỉ đường đến quán |

### Phần 4: Đánh giá (`04_review.md`)
| STT | Sơ đồ | Mô tả |
|-----|-------|-------|
| 4.1 | Viết đánh giá mới | Người dùng viết đánh giá |
| 4.2 | Sửa đánh giá | Chỉnh sửa đánh giá đã viết |
| 4.3 | Xóa đánh giá | Xóa đánh giá của mình |
| 4.4 | Chủ quán phản hồi | Chủ quán trả lời đánh giá |

### Phần 5: Yêu thích & Báo cáo (`05_favorite_report.md`)
| STT | Sơ đồ | Mô tả |
|-----|-------|-------|
| 5.1 | Thêm/Xóa yêu thích | Quản lý danh sách yêu thích |
| 5.2 | Xem danh sách yêu thích | Hiển thị quán đã yêu thích |
| 5.3 | Báo cáo quán | Báo cáo quán vi phạm |
| 5.4 | Báo cáo đánh giá | Báo cáo đánh giá vi phạm |

### Phần 6: Thông báo (`06_notification.md`)
| STT | Sơ đồ | Mô tả |
|-----|-------|-------|
| 6.1 | Xem danh sách thông báo | Hiển thị thông báo trong app |
| 6.2 | Nhận thông báo đẩy | Nhận thông báo khi có đánh giá mới |
| 6.3 | Thông báo quán được duyệt | Chủ quán nhận thông báo duyệt |
| 6.4 | Thông báo phản hồi | Người đánh giá nhận phản hồi |

### Phần 7: Quản lý quán (`07_place_management.md`)
| STT | Sơ đồ | Mô tả |
|-----|-------|-------|
| 7.1 | Thêm quán mới | Người dùng thêm quán |
| 7.2 | Xem quán của tôi | Danh sách quán đã tạo |
| 7.3 | Sửa thông tin quán | Chủ quán cập nhật thông tin |
| 7.4 | Xóa quán | Chủ quán xóa quán |

### Phần 8: Quản trị Admin (`08_admin.md`)
| STT | Sơ đồ | Mô tả |
|-----|-------|-------|
| 8.1 | Xem bảng điều khiển | Thống kê tổng quan |
| 8.2 | Duyệt quán | Admin duyệt quán mới |
| 8.3 | Từ chối/Xóa quán | Admin xóa quán |
| 8.4 | Quản lý người dùng | Quản lý vai trò người dùng |
| 8.5 | Quản lý đánh giá | Xóa đánh giá vi phạm |
| 8.6 | Quản lý báo cáo | Xử lý báo cáo vi phạm |

### Phần 9: Hồ sơ & Cài đặt (`09_profile.md`)
| STT | Sơ đồ | Mô tả |
|-----|-------|-------|
| 9.1 | Chỉnh sửa hồ sơ | Cập nhật thông tin cá nhân |
| 9.2 | Cài đặt thông báo | Bật/tắt thông báo đẩy |
| 9.3 | Xem đánh giá của tôi | Danh sách đánh giá đã viết |
| 9.4 | Đổi mật khẩu | Thay đổi mật khẩu |

---

## 🎨 Cách xem sơ đồ Mermaid

1. **VS Code**: Cài extension "Markdown Preview Mermaid Support" → `Ctrl+Shift+V`
2. **GitHub/GitLab**: Tự động render khi push
3. **Online**: https://mermaid.live/
4. **Obsidian**: Native support

---

## 📊 Thống kê

| Phần | Số sơ đồ |
|------|----------|
| Xác thực | 4 |
| Xem & Tìm kiếm | 4 |
| Bản đồ & Vị trí | 3 |
| Đánh giá | 4 |
| Yêu thích & Báo cáo | 4 |
| Thông báo | 4 |
| Quản lý quán | 4 |
| Quản trị Admin | 6 |
| Hồ sơ & Cài đặt | 4 |
| **Tổng cộng** | **37 sơ đồ** |

---

## 🔤 Quy ước đặt tên

Tất cả sơ đồ sử dụng **tiếng Việt** để mô tả:

| Thành phần | Mô tả |
|------------|-------|
| `actor Người dùng` | Người dùng cuối |
| `actor Chủ quán` | Chủ sở hữu quán |
| `actor Quản trị viên` | Admin hệ thống |
| `participant Màn hình X` | Giao diện người dùng |
| `participant Xử lý X` | Logic xử lý (Provider/Repository) |
| `participant Cơ sở dữ liệu` | Firestore |
| `participant Kho lưu trữ ảnh` | Firebase Storage |
| `participant Firebase Auth` | Xác thực Firebase |
| `participant Hàm đám mây` | Cloud Functions |
| `participant Dịch vụ thông báo đẩy` | FCM |
