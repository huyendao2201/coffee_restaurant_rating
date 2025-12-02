# 📊 SƠ ĐỒ SEQUENCE - PHẦN 2: XEM & TÌM KIẾM

> Mô tả luồng tương tác khi người dùng xem và tìm kiếm quán

---

## 2.1 Xem danh sách quán

```mermaid
sequenceDiagram
    actor Người dùng
    participant Trang chủ
    participant Xử lý dữ liệu quán
    participant Cơ sở dữ liệu

    Người dùng->>Trang chủ: Mở ứng dụng / Chọn tab Trang chủ
    Trang chủ->>Xử lý dữ liệu quán: Yêu cầu tải danh sách quán
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Truy vấn các quán đã được duyệt
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về danh sách quán
    Xử lý dữ liệu quán->>Xử lý dữ liệu quán: Chuyển đổi dữ liệu
    Xử lý dữ liệu quán-->>Trang chủ: Cập nhật danh sách
    Trang chủ->>Người dùng: Hiển thị danh sách quán
```

---

## 2.2 Tìm kiếm quán

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Tìm kiếm
    participant Xử lý dữ liệu quán
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Tìm kiếm: Nhập từ khóa tìm kiếm
    Màn hình Tìm kiếm->>Màn hình Tìm kiếm: Chờ 300ms để tránh gọi liên tục
    Màn hình Tìm kiếm->>Xử lý dữ liệu quán: Gửi yêu cầu tìm kiếm
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Tìm quán theo tên và địa chỉ
    Note over Cơ sở dữ liệu: Tìm trong tên quán<br/>và địa chỉ
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về kết quả tìm kiếm
    Xử lý dữ liệu quán-->>Màn hình Tìm kiếm: Cập nhật kết quả
    Màn hình Tìm kiếm->>Người dùng: Hiển thị danh sách kết quả
```

---

## 2.3 Lọc quán theo danh mục và đánh giá

```mermaid
sequenceDiagram
    actor Người dùng
    participant Trang chủ
    participant Xử lý dữ liệu quán
    participant Cơ sở dữ liệu

    Người dùng->>Trang chủ: Chọn danh mục "Cà phê"
    Trang chủ->>Xử lý dữ liệu quán: Yêu cầu lọc theo danh mục
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Truy vấn quán theo danh mục "Cà phê"
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về danh sách đã lọc
    Xử lý dữ liệu quán-->>Trang chủ: Cập nhật danh sách
    Trang chủ->>Người dùng: Hiển thị các quán cà phê

    Người dùng->>Trang chủ: Chọn lọc đánh giá từ 4 sao
    Trang chủ->>Xử lý dữ liệu quán: Yêu cầu lọc theo đánh giá
    Xử lý dữ liệu quán->>Xử lý dữ liệu quán: Lọc danh sách có điểm >= 4 sao
    Xử lý dữ liệu quán-->>Trang chủ: Cập nhật danh sách đã lọc
    Trang chủ->>Người dùng: Hiển thị quán có đánh giá từ 4 sao
```

---

## 2.4 Xem chi tiết quán

```mermaid
sequenceDiagram
    actor Người dùng
    participant Trang chủ
    participant Màn hình Chi tiết
    participant Xử lý dữ liệu quán
    participant Xử lý đánh giá
    participant Cơ sở dữ liệu

    Người dùng->>Trang chủ: Nhấn chọn một quán
    Trang chủ->>Màn hình Chi tiết: Chuyển đến trang chi tiết
    Màn hình Chi tiết->>Xử lý dữ liệu quán: Yêu cầu thông tin quán
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Lấy thông tin chi tiết quán
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về thông tin quán
    Xử lý dữ liệu quán-->>Màn hình Chi tiết: Cập nhật thông tin
    
    par Tải đánh giá song song
        Màn hình Chi tiết->>Xử lý đánh giá: Yêu cầu danh sách đánh giá
        Xử lý đánh giá->>Cơ sở dữ liệu: Lấy các đánh giá của quán
        Cơ sở dữ liệu-->>Xử lý đánh giá: Trả về danh sách đánh giá
        Xử lý đánh giá-->>Màn hình Chi tiết: Cập nhật đánh giá
    end
    
    Màn hình Chi tiết->>Người dùng: Hiển thị chi tiết quán và đánh giá
```
