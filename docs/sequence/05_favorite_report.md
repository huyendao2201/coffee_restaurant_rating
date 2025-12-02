# 📊 SƠ ĐỒ SEQUENCE - PHẦN 5: YÊU THÍCH & BÁO CÁO

> Mô tả luồng tương tác khi người dùng quản lý yêu thích và báo cáo vi phạm

---

## 5.1 Thêm/Xóa yêu thích

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Chi tiết
    participant Xử lý yêu thích
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Chi tiết: Nhấn nút Yêu thích
    Màn hình Chi tiết->>Xử lý yêu thích: Chuyển đổi trạng thái yêu thích
    Xử lý yêu thích->>Cơ sở dữ liệu: Kiểm tra đã yêu thích chưa
    Cơ sở dữ liệu-->>Xử lý yêu thích: Trả về trạng thái hiện tại
    
    alt Đã yêu thích
        Xử lý yêu thích-->>Xử lý yêu thích: Xác định: Đã yêu thích
        Xử lý yêu thích->>Cơ sở dữ liệu: Xóa quán khỏi danh sách yêu thích
        Cơ sở dữ liệu-->>Xử lý yêu thích: Xác nhận xóa
        Xử lý yêu thích-->>Màn hình Chi tiết: Cập nhật: Chưa yêu thích
        Màn hình Chi tiết->>Người dùng: Đổi icon tim rỗng + "Đã xóa khỏi yêu thích"
    else Chưa yêu thích
        Xử lý yêu thích-->>Xử lý yêu thích: Xác định: Chưa yêu thích
        Xử lý yêu thích->>Cơ sở dữ liệu: Thêm quán vào danh sách yêu thích
        Cơ sở dữ liệu-->>Xử lý yêu thích: Xác nhận thêm
        Xử lý yêu thích-->>Màn hình Chi tiết: Cập nhật: Đã yêu thích
        Màn hình Chi tiết->>Người dùng: Đổi icon tim đầy + "Đã thêm vào yêu thích"
    end
```

---

## 5.2 Xem danh sách yêu thích

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Yêu thích
    participant Xử lý yêu thích
    participant Xử lý dữ liệu quán
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Yêu thích: Mở tab Yêu thích
    Màn hình Yêu thích->>Xử lý yêu thích: Yêu cầu tải danh sách yêu thích
    Xử lý yêu thích->>Cơ sở dữ liệu: Lấy danh sách ID quán yêu thích
    Cơ sở dữ liệu-->>Xử lý yêu thích: Trả về danh sách ID quán
    
    alt Có quán yêu thích
        Xử lý yêu thích->>Xử lý dữ liệu quán: Lấy thông tin các quán
        Xử lý dữ liệu quán->>Cơ sở dữ liệu: Truy vấn thông tin quán theo ID
        Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về danh sách quán
        Xử lý dữ liệu quán-->>Xử lý yêu thích: Cập nhật danh sách
        Xử lý yêu thích-->>Màn hình Yêu thích: Trả về danh sách quán yêu thích
        Màn hình Yêu thích->>Người dùng: Hiển thị danh sách quán yêu thích
    else Không có quán yêu thích
        Xử lý yêu thích-->>Màn hình Yêu thích: Trả về danh sách rỗng
        Màn hình Yêu thích->>Người dùng: Hiển thị: Chưa có quán yêu thích
    end
```

---

## 5.3 Báo cáo quán vi phạm

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Chi tiết
    participant Màn hình Báo cáo
    participant Xử lý báo cáo
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Chi tiết: Nhấn nút Báo cáo
    Màn hình Chi tiết->>Màn hình Chi tiết: Kiểm tra đã đăng nhập chưa
    
    alt Chưa đăng nhập
        Màn hình Chi tiết->>Người dùng: Chuyển đến Màn hình Đăng nhập
    else Đã đăng nhập
        Màn hình Chi tiết->>Màn hình Báo cáo: Mở màn hình báo cáo
        Màn hình Báo cáo->>Người dùng: Hiển thị form báo cáo
        
        Người dùng->>Màn hình Báo cáo: Chọn loại vi phạm
        Note over Màn hình Báo cáo: - Thông tin sai<br/>- Đã đóng cửa<br/>- Spam/Quảng cáo<br/>- Không phù hợp<br/>- Khác
        Người dùng->>Màn hình Báo cáo: Nhập mô tả chi tiết (tùy chọn)
        Người dùng->>Màn hình Báo cáo: Nhấn nút Gửi báo cáo
        
        Màn hình Báo cáo->>Xử lý báo cáo: Gửi yêu cầu tạo báo cáo
        Note over Xử lý báo cáo: Tạo báo cáo với:<br/>- Loại vi phạm<br/>- ID quán<br/>- ID người báo cáo<br/>- Nội dung<br/>- Trạng thái: Chưa đọc
        Xử lý báo cáo->>Cơ sở dữ liệu: Lưu báo cáo mới
        Cơ sở dữ liệu-->>Xử lý báo cáo: Xác nhận lưu thành công
        Xử lý báo cáo-->>Màn hình Báo cáo: Gửi thành công
        Màn hình Báo cáo->>Người dùng: Hiển thị: Đã gửi báo cáo. Cảm ơn bạn!
        Màn hình Báo cáo->>Màn hình Chi tiết: Quay về
    end
```

---

## 5.4 Báo cáo đánh giá vi phạm

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Chi tiết
    participant Màn hình Báo cáo
    participant Xử lý báo cáo
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Chi tiết: Nhấn nút Báo cáo trên đánh giá
    Màn hình Chi tiết->>Màn hình Chi tiết: Kiểm tra đã đăng nhập chưa
    
    alt Chưa đăng nhập
        Màn hình Chi tiết->>Người dùng: Chuyển đến Màn hình Đăng nhập
    else Đã đăng nhập
        Màn hình Chi tiết->>Màn hình Báo cáo: Mở với thông tin đánh giá
        Màn hình Báo cáo->>Người dùng: Hiển thị nội dung đánh giá bị báo cáo
        
        Người dùng->>Màn hình Báo cáo: Chọn loại vi phạm
        Note over Màn hình Báo cáo: - Spam<br/>- Ngôn từ không phù hợp<br/>- Thông tin sai<br/>- Khác
        Người dùng->>Màn hình Báo cáo: Nhập mô tả chi tiết
        Người dùng->>Màn hình Báo cáo: Nhấn nút Gửi báo cáo
        
        Màn hình Báo cáo->>Xử lý báo cáo: Gửi yêu cầu tạo báo cáo
        Note over Xử lý báo cáo: Tạo báo cáo với:<br/>- ID đánh giá<br/>- ID quán<br/>- Loại vi phạm
        Xử lý báo cáo->>Cơ sở dữ liệu: Lưu báo cáo
        Cơ sở dữ liệu-->>Xử lý báo cáo: Xác nhận lưu
        Xử lý báo cáo-->>Màn hình Báo cáo: Gửi thành công
        Màn hình Báo cáo->>Người dùng: Hiển thị: Đã gửi báo cáo
        Màn hình Báo cáo->>Màn hình Chi tiết: Quay về
    end
```
