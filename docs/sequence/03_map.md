# 📊 SƠ ĐỒ SEQUENCE - PHẦN 3: BẢN ĐỒ & VỊ TRÍ

> Mô tả luồng tương tác khi người dùng sử dụng tính năng bản đồ

---

## 3.1 Xem bản đồ

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Bản đồ
    participant Dịch vụ Vị trí
    participant Xử lý dữ liệu quán
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Bản đồ: Mở tab Bản đồ
    Màn hình Bản đồ->>Dịch vụ Vị trí: Kiểm tra quyền truy cập vị trí
    
    alt Có quyền truy cập
        Dịch vụ Vị trí-->>Màn hình Bản đồ: Đã được cấp quyền
        Màn hình Bản đồ->>Dịch vụ Vị trí: Lấy vị trí hiện tại
        Dịch vụ Vị trí-->>Màn hình Bản đồ: Trả về tọa độ hiện tại
    else Chưa có quyền
        Dịch vụ Vị trí-->>Màn hình Bản đồ: Chưa được cấp quyền
        Màn hình Bản đồ->>Dịch vụ Vị trí: Yêu cầu cấp quyền
        Dịch vụ Vị trí-->>Màn hình Bản đồ: Kết quả cấp quyền
    end
    
    Màn hình Bản đồ->>Xử lý dữ liệu quán: Yêu cầu danh sách quán
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Lấy các quán đã được duyệt
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về danh sách quán
    Xử lý dữ liệu quán-->>Màn hình Bản đồ: Cập nhật danh sách
    
    Màn hình Bản đồ->>Màn hình Bản đồ: Tạo điểm đánh dấu cho mỗi quán
    Màn hình Bản đồ->>Người dùng: Hiển thị bản đồ với các điểm đánh dấu
```

---

## 3.2 Xem quán gần đây

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Quán gần
    participant Dịch vụ Vị trí
    participant Xử lý dữ liệu quán
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Quán gần: Mở tính năng Quán gần đây
    Màn hình Quán gần->>Dịch vụ Vị trí: Lấy vị trí hiện tại
    Dịch vụ Vị trí-->>Màn hình Quán gần: Trả về tọa độ hiện tại
    
    Màn hình Quán gần->>Xử lý dữ liệu quán: Yêu cầu danh sách quán
    Xử lý dữ liệu quán->>Cơ sở dữ liệu: Lấy các quán đã được duyệt
    Cơ sở dữ liệu-->>Xử lý dữ liệu quán: Trả về danh sách quán
    Xử lý dữ liệu quán-->>Màn hình Quán gần: Cập nhật danh sách
    
    loop Với mỗi quán
        Màn hình Quán gần->>Dịch vụ Vị trí: Tính khoảng cách đến quán
        Dịch vụ Vị trí-->>Màn hình Quán gần: Trả về khoảng cách (km)
    end
    
    Màn hình Quán gần->>Màn hình Quán gần: Sắp xếp theo khoảng cách tăng dần
    Màn hình Quán gần->>Người dùng: Hiển thị danh sách quán kèm khoảng cách
```

---

## 3.3 Xem chỉ đường

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Chi tiết
    participant Màn hình Chỉ đường
    participant Dịch vụ Vị trí
    participant Dịch vụ Bản đồ

    Người dùng->>Màn hình Chi tiết: Nhấn nút Chỉ đường
    Màn hình Chi tiết->>Dịch vụ Vị trí: Lấy vị trí hiện tại
    Dịch vụ Vị trí-->>Màn hình Chi tiết: Trả về tọa độ người dùng
    Màn hình Chi tiết->>Màn hình Chỉ đường: Chuyển đến với vị trí đích
    
    Màn hình Chỉ đường->>Dịch vụ Bản đồ: Yêu cầu tuyến đường
    Note over Dịch vụ Bản đồ: Gửi yêu cầu đến<br/>dịch vụ định tuyến
    
    alt Lấy tuyến đường thành công
        Dịch vụ Bản đồ-->>Màn hình Chỉ đường: Trả về dữ liệu tuyến đường
        Màn hình Chỉ đường->>Màn hình Chỉ đường: Vẽ đường đi trên bản đồ
        Màn hình Chỉ đường->>Người dùng: Hiển thị tuyến đường, khoảng cách, thời gian
    else Không lấy được tuyến đường
        Dịch vụ Bản đồ-->>Màn hình Chỉ đường: Báo lỗi
        Màn hình Chỉ đường->>Người dùng: Hiển thị lỗi và nút mở Google Maps
    end
    
    opt Người dùng nhấn Mở Google Maps
        Người dùng->>Màn hình Chỉ đường: Nhấn nút
        Màn hình Chỉ đường->>Màn hình Chỉ đường: Mở ứng dụng Google Maps
    end
```
