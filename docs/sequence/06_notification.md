# 📊 SƠ ĐỒ SEQUENCE - PHẦN 6: THÔNG BÁO

> Mô tả luồng tương tác khi người dùng xem và nhận thông báo

---

## 6.1 Xem danh sách thông báo

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Thông báo
    participant Xử lý thông báo
    participant Cơ sở dữ liệu
    participant Màn hình Chi tiết

    Người dùng->>Màn hình Thông báo: Mở màn hình Thông báo
    Màn hình Thông báo->>Xử lý thông báo: Yêu cầu tải danh sách thông báo
    Xử lý thông báo->>Cơ sở dữ liệu: Lấy thông báo của người dùng hiện tại
    Note over Cơ sở dữ liệu: Sắp xếp theo thời gian<br/>mới nhất lên đầu
    Cơ sở dữ liệu-->>Xử lý thông báo: Trả về danh sách thông báo
    Xử lý thông báo-->>Màn hình Thông báo: Cập nhật danh sách
    Màn hình Thông báo->>Người dùng: Hiển thị danh sách thông báo
    
    Người dùng->>Màn hình Thông báo: Nhấn vào một thông báo
    Màn hình Thông báo->>Xử lý thông báo: Đánh dấu đã đọc
    Xử lý thông báo->>Cơ sở dữ liệu: Cập nhật trạng thái đã đọc
    Cơ sở dữ liệu-->>Xử lý thông báo: Xác nhận cập nhật
    
    Màn hình Thông báo->>Màn hình Chi tiết: Chuyển đến quán liên quan
    Màn hình Chi tiết->>Người dùng: Hiển thị chi tiết quán
```

---

## 6.2 Nhận thông báo đẩy (Push Notification)

```mermaid
sequenceDiagram
    participant Cơ sở dữ liệu
    participant Hàm đám mây
    participant Dịch vụ thông báo đẩy
    actor Chủ quán/Người đánh giá

    Note over Cơ sở dữ liệu: Sự kiện: Có đánh giá mới
    Cơ sở dữ liệu->>Hàm đám mây: Kích hoạt hàm xử lý đánh giá mới
    Hàm đám mây->>Cơ sở dữ liệu: Lấy thông tin quán
    Cơ sở dữ liệu-->>Hàm đám mây: Trả về thông tin quán (ID chủ quán)
    Hàm đám mây->>Cơ sở dữ liệu: Lấy thông tin chủ quán
    Cơ sở dữ liệu-->>Hàm đám mây: Trả về thông tin (mã thiết bị)
    
    alt Chủ quán có mã thiết bị
        Hàm đám mây->>Dịch vụ thông báo đẩy: Gửi thông báo
        Note over Dịch vụ thông báo đẩy: Tiêu đề: "⭐ Đánh giá mới"<br/>Nội dung: "{Tên người dùng} đã<br/>đánh giá {số sao} sao"
        Dịch vụ thông báo đẩy->>Chủ quán/Người đánh giá: Hiển thị thông báo đẩy
        Hàm đám mây->>Cơ sở dữ liệu: Lưu thông báo vào hệ thống
    else Không có mã thiết bị
        Hàm đám mây->>Hàm đám mây: Ghi log: Không có mã thiết bị
    end
```

---

## 6.3 Thông báo khi quán được duyệt

```mermaid
sequenceDiagram
    actor Quản trị viên
    participant Cơ sở dữ liệu
    participant Hàm đám mây
    participant Dịch vụ thông báo đẩy
    actor Chủ quán

    Quản trị viên->>Cơ sở dữ liệu: Duyệt quán (cập nhật trạng thái)
    Note over Cơ sở dữ liệu: Trạng thái: Chưa duyệt → Đã duyệt
    
    Cơ sở dữ liệu->>Hàm đám mây: Kích hoạt hàm xử lý duyệt quán
    Hàm đám mây->>Hàm đám mây: Kiểm tra trạng thái thay đổi
    Hàm đám mây->>Cơ sở dữ liệu: Lấy thông tin chủ quán
    Cơ sở dữ liệu-->>Hàm đám mây: Trả về mã thiết bị
    
    Hàm đám mây->>Dịch vụ thông báo đẩy: Gửi thông báo
    Note over Dịch vụ thông báo đẩy: Tiêu đề: "✅ Quán đã được duyệt!"<br/>Nội dung: "{Tên quán} đã được<br/>phê duyệt và hiển thị công khai"
    Dịch vụ thông báo đẩy->>Chủ quán: Hiển thị thông báo đẩy
    Hàm đám mây->>Cơ sở dữ liệu: Lưu thông báo vào hệ thống
```

---

## 6.4 Thông báo khi chủ quán phản hồi

```mermaid
sequenceDiagram
    actor Chủ quán
    participant Cơ sở dữ liệu
    participant Hàm đám mây
    participant Dịch vụ thông báo đẩy
    actor Người đánh giá

    Chủ quán->>Cơ sở dữ liệu: Thêm phản hồi vào đánh giá
    Note over Cơ sở dữ liệu: Cập nhật: Nội dung phản hồi,<br/>Thời gian phản hồi
    
    Cơ sở dữ liệu->>Hàm đám mây: Kích hoạt hàm xử lý phản hồi
    Hàm đám mây->>Hàm đám mây: Kiểm tra có phản hồi mới không
    Hàm đám mây->>Cơ sở dữ liệu: Lấy thông tin người đánh giá
    Cơ sở dữ liệu-->>Hàm đám mây: Trả về mã thiết bị
    Hàm đám mây->>Cơ sở dữ liệu: Lấy tên quán
    Cơ sở dữ liệu-->>Hàm đám mây: Trả về tên quán
    
    Hàm đám mây->>Dịch vụ thông báo đẩy: Gửi thông báo
    Note over Dịch vụ thông báo đẩy: Tiêu đề: "💬 Phản hồi từ {Tên quán}"<br/>Nội dung: "Chủ quán đã trả lời<br/>đánh giá của bạn"
    Dịch vụ thông báo đẩy->>Người đánh giá: Hiển thị thông báo đẩy
    Hàm đám mây->>Cơ sở dữ liệu: Lưu thông báo vào hệ thống
```
