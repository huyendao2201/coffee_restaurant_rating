# 📊 SƠ ĐỒ SEQUENCE - PHẦN 7: QUẢN LÝ QUÁN

> Mô tả luồng tương tác khi người dùng/chủ quán quản lý quán

---

## 7.1 Thêm quán mới

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Thêm quán
    participant Màn hình Chọn vị trí
    participant Xử lý dữ liệu quán
    participant Kho lưu trữ ảnh
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Thêm quán: Mở màn hình thêm quán
    Người dùng->>Màn hình Thêm quán: Nhập thông tin quán
    Note over Màn hình Thêm quán: - Tên quán<br/>- Địa chỉ<br/>- Danh mục<br/>- Số điện thoại<br/>- Mô tả<br/>- Giờ mở cửa
    
    Người dùng->>Màn hình Thêm quán: Nhấn Chọn vị trí
    Màn hình Thêm quán->>Màn hình Chọn vị trí: Mở bản đồ chọn vị trí
    
    Người dùng->>Màn hình Chọn vị trí: Chọn vị trí trên bản đồ
    Người dùng->>Màn hình Chọn vị trí: Nhấn Xác nhận
    Màn hình Chọn vị trí-->>Màn hình Thêm quán: Trả về tọa độ đã chọn
    
    Người dùng->>Màn hình Thêm quán: Chọn ảnh quán (tùy chọn)
    Người dùng->>Màn hình Thêm quán: Nhấn nút Lưu
    
    Màn hình Thêm quán->>Xử lý dữ liệu quán: Gửi yêu cầu tạo quán
    
    opt Có ảnh
        Xử lý dữ liệu quán->>Kho lưu trữ ảnh: Tải ảnh lên
        Kho lưu trữ ảnh-->>Xử lý dữ liệu quán: Trả về đường dẫn ảnh
    end
    
    Xử lý dữ liệu quán->>Xử lý dữ liệu quán: Thiết lập trạng thái chờ duyệt
    Note over Xử lý dữ liệu quán: Trạng thái: Chưa duyệt<br/>ID chủ quán: Người dùng hiện tại
    
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Lưu thông tin quán mới
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Xác nhận lưu thành công
    Xử lý dữ liệu quán-->>Màn hình Thêm quán: Tạo thành công
    Màn hình Thêm quán->>Người dùng: Hiển thị: Quán đã gửi, vui lòng chờ duyệt
```

---

## 7.2 Xem danh sách quán của tôi

```mermaid
sequenceDiagram
    actor Chủ quán
    participant Màn hình Quán của tôi
    participant Xử lý dữ liệu quán
    participant Cơ sở dữ liệu

    Chủ quán->>Màn hình Quán của tôi: Mở từ Hồ sơ
    Màn hình Quán của tôi->>Xử lý dữ liệu quán: Yêu cầu tải quán của tôi
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Lấy quán có ID chủ = người dùng hiện tại
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về danh sách quán
    
    alt Có quán
        Xử lý dữ liệu quán-->>Màn hình Quán của tôi: Cập nhật danh sách
        Màn hình Quán của tôi->>Chủ quán: Hiển thị danh sách quán
        Note over Màn hình Quán của tôi: Mỗi quán hiển thị:<br/>- Ảnh, tên, địa chỉ<br/>- Trạng thái: Chờ duyệt / Đã duyệt
    else Không có quán
        Xử lý dữ liệu quán-->>Màn hình Quán của tôi: Danh sách rỗng
        Màn hình Quán của tôi->>Chủ quán: Hiển thị: Bạn chưa có quán nào
    end
```

---

## 7.3 Sửa thông tin quán

```mermaid
sequenceDiagram
    actor Chủ quán
    participant Màn hình Chi tiết
    participant Màn hình Sửa quán
    participant Xử lý dữ liệu quán
    participant Kho lưu trữ ảnh
    participant Cơ sở dữ liệu

    Chủ quán->>Màn hình Chi tiết: Nhấn nút Sửa quán
    Màn hình Chi tiết->>Màn hình Sửa quán: Mở với dữ liệu quán hiện tại
    Màn hình Sửa quán->>Màn hình Sửa quán: Tải dữ liệu quán
    Màn hình Sửa quán->>Chủ quán: Hiển thị form với dữ liệu cũ
    
    Chủ quán->>Màn hình Sửa quán: Chỉnh sửa thông tin
    Chủ quán->>Màn hình Sửa quán: Nhấn nút Cập nhật
    
    Màn hình Sửa quán->>Xử lý dữ liệu quán: Gửi yêu cầu cập nhật
    
    opt Có ảnh mới
        Xử lý dữ liệu quán->>Kho lưu trữ ảnh: Tải ảnh mới lên
        Kho lưu trữ ảnh-->>Xử lý dữ liệu quán: Trả về đường dẫn ảnh mới
    end
    
    opt Xóa ảnh cũ
        Xử lý dữ liệu quán->>Kho lưu trữ ảnh: Xóa ảnh đã bị xóa
        Kho lưu trữ ảnh-->>Xử lý dữ liệu quán: Xác nhận xóa
    end
    
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Cập nhật thông tin quán
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Xác nhận cập nhật
    Xử lý dữ liệu quán-->>Màn hình Sửa quán: Cập nhật thành công
    Màn hình Sửa quán->>Chủ quán: Hiển thị: Cập nhật thành công
```

---

## 7.4 Xóa quán

```mermaid
sequenceDiagram
    actor Chủ quán
    participant Màn hình Chi tiết
    participant Xử lý dữ liệu quán
    participant Kho lưu trữ ảnh
    participant Cơ sở dữ liệu

    Chủ quán->>Màn hình Chi tiết: Nhấn nút Xóa quán
    Màn hình Chi tiết->>Màn hình Chi tiết: Hiển thị hộp thoại xác nhận
    Chủ quán->>Màn hình Chi tiết: Xác nhận xóa
    
    Màn hình Chi tiết->>Xử lý dữ liệu quán: Gửi yêu cầu xóa quán
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Lấy thông tin quán
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về thông tin (có ảnh)
    
    opt Quán có ảnh
        Xử lý dữ liệu quán->>Kho lưu trữ ảnh: Xóa tất cả ảnh của quán
        Kho lưu trữ ảnh-->>Xử lý dữ liệu quán: Xác nhận xóa
    end
    
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Xóa quán
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Xác nhận xóa
    
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Xóa các đánh giá liên quan
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Xác nhận xóa
    
    Xử lý dữ liệu quán-->>Màn hình Chi tiết: Xóa thành công
    Màn hình Chi tiết->>Chủ quán: Hiển thị: Đã xóa quán, quay về trang chủ
```
