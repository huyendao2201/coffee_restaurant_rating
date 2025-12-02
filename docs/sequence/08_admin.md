# 📊 SƠ ĐỒ SEQUENCE - PHẦN 8: QUẢN TRỊ ADMIN

> Mô tả luồng tương tác khi quản trị viên quản lý hệ thống

---

## 8.1 Xem bảng điều khiển (Dashboard)

```mermaid
sequenceDiagram
    actor Quản trị viên
    participant Bảng điều khiển
    participant Xử lý quản trị
    participant Cơ sở dữ liệu

    Quản trị viên->>Bảng điều khiển: Mở tab Quản trị
    Bảng điều khiển->>Xử lý quản trị: Yêu cầu tải thống kê
    
    par Tải tất cả thống kê song song
        Xử lý quản trị->>Cơ sở dữ liệu: Đếm tổng số quán
        Cơ sở dữ liệu-->>Xử lý quản trị: Số lượng quán
        Xử lý quản trị->>Cơ sở dữ liệu: Đếm quán chờ duyệt
        Cơ sở dữ liệu-->>Xử lý quản trị: Số quán chờ duyệt
        Xử lý quản trị->>Cơ sở dữ liệu: Đếm tổng người dùng
        Cơ sở dữ liệu-->>Xử lý quản trị: Số người dùng
        Xử lý quản trị->>Cơ sở dữ liệu: Đếm tổng đánh giá
        Cơ sở dữ liệu-->>Xử lý quản trị: Số đánh giá
        Xử lý quản trị->>Cơ sở dữ liệu: Đếm báo cáo chưa xử lý
        Cơ sở dữ liệu-->>Xử lý quản trị: Số báo cáo chưa đọc
    end
    
    Xử lý quản trị-->>Bảng điều khiển: Trả về dữ liệu thống kê
    Bảng điều khiển->>Quản trị viên: Hiển thị bảng điều khiển với thống kê
```

---

## 8.2 Duyệt quán

```mermaid
sequenceDiagram
    actor Quản trị viên
    participant Màn hình Quản lý quán
    participant Xử lý dữ liệu quán
    participant Cơ sở dữ liệu
    participant Hàm đám mây
    actor Chủ quán

    Quản trị viên->>Màn hình Quản lý quán: Mở tab Chờ duyệt
    Màn hình Quản lý quán->>Xử lý dữ liệu quán: Yêu cầu tải quán chờ duyệt
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Lấy quán có trạng thái chưa duyệt
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về danh sách
    Xử lý dữ liệu quán-->>Màn hình Quản lý quán: Cập nhật danh sách
    Màn hình Quản lý quán->>Quản trị viên: Hiển thị danh sách quán chờ duyệt
    
    Quản trị viên->>Màn hình Quản lý quán: Chọn quán và nhấn Duyệt
    Màn hình Quản lý quán->>Xử lý dữ liệu quán: Gửi yêu cầu duyệt quán
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Cập nhật trạng thái: Đã duyệt
    
    Note over Cơ sở dữ liệu,Hàm đám mây: Kích hoạt khi quán được duyệt
    Cơ sở dữ liệu->>Hàm đám mây: Kích hoạt sự kiện
    Hàm đám mây->>Hàm đám mây: Lấy mã thiết bị chủ quán
    Hàm đám mây->>Chủ quán: Gửi thông báo: Quán đã được duyệt!
    Hàm đám mây->>Cơ sở dữ liệu: Lưu thông báo
    
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Xác nhận cập nhật
    Xử lý dữ liệu quán-->>Màn hình Quản lý quán: Duyệt thành công
    Màn hình Quản lý quán->>Quản trị viên: Hiển thị: Đã duyệt quán
```

---

## 8.3 Từ chối/Xóa quán

```mermaid
sequenceDiagram
    actor Quản trị viên
    participant Màn hình Quản lý quán
    participant Xử lý dữ liệu quán
    participant Kho lưu trữ ảnh
    participant Cơ sở dữ liệu

    Quản trị viên->>Màn hình Quản lý quán: Chọn quán và nhấn Từ chối/Xóa
    Màn hình Quản lý quán->>Màn hình Quản lý quán: Hiển thị hộp thoại xác nhận
    Quản trị viên->>Màn hình Quản lý quán: Xác nhận xóa
    
    Màn hình Quản lý quán->>Xử lý dữ liệu quán: Gửi yêu cầu xóa quán
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Lấy thông tin quán
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về thông tin (có ảnh)
    
    opt Quán có ảnh
        Xử lý dữ liệu quán->>Kho lưu trữ ảnh: Xóa tất cả ảnh
        Kho lưu trữ ảnh-->>Xử lý dữ liệu quán: Xác nhận xóa
    end
    
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Xóa quán
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Xác nhận xóa
    
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Lấy các đánh giá của quán
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Danh sách đánh giá
    
    loop Xóa từng đánh giá liên quan
        Xử lý dữ liệu quán->>Cơ sở dữ liệu: Xóa đánh giá
    end
    
    Xử lý dữ liệu quán-->>Màn hình Quản lý quán: Xóa thành công
    Màn hình Quản lý quán->>Quản trị viên: Hiển thị: Đã xóa quán
```

---

## 8.4 Quản lý người dùng

```mermaid
sequenceDiagram
    actor Quản trị viên
    participant Màn hình Quản lý người dùng
    participant Xử lý người dùng
    participant Cơ sở dữ liệu

    Quản trị viên->>Màn hình Quản lý người dùng: Mở Quản lý người dùng
    Màn hình Quản lý người dùng->>Xử lý người dùng: Yêu cầu tải tất cả người dùng
    Xử lý người dùng->>Cơ sở dữ liệu: Lấy danh sách người dùng
    Cơ sở dữ liệu-->>Xử lý người dùng: Trả về danh sách
    Xử lý người dùng-->>Màn hình Quản lý người dùng: Cập nhật danh sách
    Màn hình Quản lý người dùng->>Quản trị viên: Hiển thị danh sách người dùng
    
    Quản trị viên->>Màn hình Quản lý người dùng: Chọn người dùng và nhấn Đổi vai trò
    Màn hình Quản lý người dùng->>Màn hình Quản lý người dùng: Hiển thị hộp thoại chọn vai trò
    Note over Màn hình Quản lý người dùng: - Người dùng thường<br/>- Chủ quán<br/>- Quản trị viên
    Quản trị viên->>Màn hình Quản lý người dùng: Chọn vai trò mới
    
    Màn hình Quản lý người dùng->>Xử lý người dùng: Gửi yêu cầu cập nhật vai trò
    Xử lý người dùng->>Cơ sở dữ liệu: Cập nhật vai trò người dùng
    Cơ sở dữ liệu-->>Xử lý người dùng: Xác nhận cập nhật
    Xử lý người dùng-->>Màn hình Quản lý người dùng: Cập nhật thành công
    Màn hình Quản lý người dùng->>Quản trị viên: Hiển thị: Đã cập nhật vai trò
```

---

## 8.5 Quản lý đánh giá

```mermaid
sequenceDiagram
    actor Quản trị viên
    participant Màn hình Quản lý đánh giá
    participant Xử lý đánh giá
    participant Kho lưu trữ ảnh
    participant Cơ sở dữ liệu

    Quản trị viên->>Màn hình Quản lý đánh giá: Mở Quản lý đánh giá
    Màn hình Quản lý đánh giá->>Xử lý đánh giá: Yêu cầu tải tất cả đánh giá
    Xử lý đánh giá->>Cơ sở dữ liệu: Lấy danh sách đánh giá
    Cơ sở dữ liệu-->>Xử lý đánh giá: Trả về danh sách
    Xử lý đánh giá-->>Màn hình Quản lý đánh giá: Cập nhật danh sách
    Màn hình Quản lý đánh giá->>Quản trị viên: Hiển thị danh sách đánh giá
    
    Quản trị viên->>Màn hình Quản lý đánh giá: Chọn đánh giá và nhấn Xóa
    Màn hình Quản lý đánh giá->>Màn hình Quản lý đánh giá: Hiển thị hộp thoại xác nhận
    Quản trị viên->>Màn hình Quản lý đánh giá: Xác nhận xóa
    
    Màn hình Quản lý đánh giá->>Xử lý đánh giá: Gửi yêu cầu xóa đánh giá
    
    opt Đánh giá có ảnh
        Xử lý đánh giá->>Kho lưu trữ ảnh: Xóa ảnh đánh giá
        Kho lưu trữ ảnh-->>Xử lý đánh giá: Xác nhận xóa
    end
    
    Xử lý đánh giá->>Cơ sở dữ liệu: Xóa đánh giá
    Cơ sở dữ liệu-->>Xử lý đánh giá: Xác nhận xóa
    
    Xử lý đánh giá->>Cơ sở dữ liệu: Cập nhật điểm trung bình của quán
    Cơ sở dữ liệu-->>Xử lý đánh giá: Xác nhận cập nhật
    
    Xử lý đánh giá-->>Màn hình Quản lý đánh giá: Xóa thành công
    Màn hình Quản lý đánh giá->>Quản trị viên: Hiển thị: Đã xóa đánh giá
```

---

## 8.6 Quản lý báo cáo

```mermaid
sequenceDiagram
    actor Quản trị viên
    participant Màn hình Quản lý báo cáo
    participant Xử lý báo cáo
    participant Cơ sở dữ liệu

    Quản trị viên->>Màn hình Quản lý báo cáo: Mở Quản lý báo cáo
    Màn hình Quản lý báo cáo->>Xử lý báo cáo: Yêu cầu tải tất cả báo cáo
    Xử lý báo cáo->>Cơ sở dữ liệu: Lấy danh sách báo cáo
    Note over Cơ sở dữ liệu: Sắp xếp theo thời gian<br/>mới nhất lên đầu
    Cơ sở dữ liệu-->>Xử lý báo cáo: Trả về danh sách
    Xử lý báo cáo-->>Màn hình Quản lý báo cáo: Cập nhật danh sách
    Màn hình Quản lý báo cáo->>Quản trị viên: Hiển thị danh sách báo cáo
    
    Quản trị viên->>Màn hình Quản lý báo cáo: Chọn báo cáo
    Màn hình Quản lý báo cáo->>Quản trị viên: Hiển thị chi tiết báo cáo
    Note over Màn hình Quản lý báo cáo: - Loại vi phạm<br/>- Người báo cáo<br/>- Quán/Đánh giá bị báo cáo<br/>- Nội dung mô tả
    
    alt Đánh dấu đã đọc
        Quản trị viên->>Màn hình Quản lý báo cáo: Nhấn Đánh dấu đã đọc
        Màn hình Quản lý báo cáo->>Xử lý báo cáo: Cập nhật trạng thái
        Xử lý báo cáo->>Cơ sở dữ liệu: Đánh dấu đã đọc
        Cơ sở dữ liệu-->>Xử lý báo cáo: Xác nhận
        Xử lý báo cáo-->>Màn hình Quản lý báo cáo: Cập nhật thành công
    else Xóa báo cáo
        Quản trị viên->>Màn hình Quản lý báo cáo: Nhấn Xóa báo cáo
        Màn hình Quản lý báo cáo->>Xử lý báo cáo: Gửi yêu cầu xóa
        Xử lý báo cáo->>Cơ sở dữ liệu: Xóa báo cáo
        Cơ sở dữ liệu-->>Xử lý báo cáo: Xác nhận xóa
        Xử lý báo cáo-->>Màn hình Quản lý báo cáo: Xóa thành công
    end
    
    Màn hình Quản lý báo cáo->>Quản trị viên: Làm mới danh sách
```
