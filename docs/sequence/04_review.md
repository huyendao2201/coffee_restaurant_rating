# 📊 SƠ ĐỒ SEQUENCE - PHẦN 4: ĐÁNH GIÁ

> Mô tả luồng tương tác khi người dùng viết, sửa, xóa đánh giá

---

## 4.1 Viết đánh giá mới

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Chi tiết
    participant Màn hình Viết đánh giá
    participant Xử lý đánh giá
    participant Kho lưu trữ ảnh
    participant Cơ sở dữ liệu
    participant Hàm đám mây
    actor Chủ quán

    Người dùng->>Màn hình Chi tiết: Nhấn nút Viết đánh giá
    Màn hình Chi tiết->>Màn hình Chi tiết: Kiểm tra đã đăng nhập chưa
    
    alt Chưa đăng nhập
        Màn hình Chi tiết->>Người dùng: Chuyển đến Màn hình Đăng nhập
    else Đã đăng nhập
        Màn hình Chi tiết->>Màn hình Viết đánh giá: Mở màn hình viết đánh giá
        Người dùng->>Màn hình Viết đánh giá: Chọn số sao, nhập nội dung
        Người dùng->>Màn hình Viết đánh giá: Chọn ảnh đính kèm (tùy chọn)
        Người dùng->>Màn hình Viết đánh giá: Nhấn nút Gửi
        
        Màn hình Viết đánh giá->>Xử lý đánh giá: Gửi yêu cầu tạo đánh giá
        
        opt Có ảnh đính kèm
            Xử lý đánh giá->>Kho lưu trữ ảnh: Tải ảnh lên
            Kho lưu trữ ảnh-->>Xử lý đánh giá: Trả về đường dẫn ảnh
        end
        
        Xử lý đánh giá->>Cơ sở dữ liệu: Lưu đánh giá mới
        Cơ sở dữ liệu-->>Xử lý đánh giá: Xác nhận lưu thành công
        
        Xử lý đánh giá->>Cơ sở dữ liệu: Cập nhật điểm trung bình của quán
        Cơ sở dữ liệu-->>Xử lý đánh giá: Xác nhận cập nhật
        
        Note over Cơ sở dữ liệu,Hàm đám mây: Kích hoạt tự động khi có đánh giá mới
        Cơ sở dữ liệu->>Hàm đám mây: Kích hoạt sự kiện
        Hàm đám mây->>Hàm đám mây: Lấy mã thiết bị của chủ quán
        Hàm đám mây->>Chủ quán: Gửi thông báo đẩy
        Hàm đám mây->>Cơ sở dữ liệu: Lưu thông báo vào hệ thống
        
        Xử lý đánh giá-->>Màn hình Viết đánh giá: Gửi thành công
        Màn hình Viết đánh giá->>Người dùng: Hiển thị thông báo thành công, quay về
    end
```

---

## 4.2 Sửa đánh giá

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Chi tiết
    participant Màn hình Viết đánh giá
    participant Xử lý đánh giá
    participant Kho lưu trữ ảnh
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Chi tiết: Nhấn nút Sửa đánh giá
    Màn hình Chi tiết->>Màn hình Viết đánh giá: Mở với dữ liệu đánh giá cũ
    Màn hình Viết đánh giá->>Màn hình Viết đánh giá: Tải dữ liệu đánh giá hiện tại
    Màn hình Viết đánh giá->>Người dùng: Hiển thị form với dữ liệu cũ
    
    Người dùng->>Màn hình Viết đánh giá: Chỉnh sửa số sao, nội dung, ảnh
    Người dùng->>Màn hình Viết đánh giá: Nhấn nút Cập nhật
    
    Màn hình Viết đánh giá->>Xử lý đánh giá: Gửi yêu cầu cập nhật
    
    opt Có ảnh mới
        Xử lý đánh giá->>Kho lưu trữ ảnh: Tải ảnh mới lên
        Kho lưu trữ ảnh-->>Xử lý đánh giá: Trả về đường dẫn ảnh mới
    end
    
    opt Xóa ảnh cũ
        Xử lý đánh giá->>Kho lưu trữ ảnh: Xóa ảnh cũ
        Kho lưu trữ ảnh-->>Xử lý đánh giá: Xác nhận xóa
    end
    
    Xử lý đánh giá->>Cơ sở dữ liệu: Cập nhật đánh giá
    Cơ sở dữ liệu-->>Xử lý đánh giá: Xác nhận cập nhật
    
    Xử lý đánh giá->>Xử lý đánh giá: Tính lại điểm trung bình
    Xử lý đánh giá->>Cơ sở dữ liệu: Cập nhật điểm quán
    
    Xử lý đánh giá-->>Màn hình Viết đánh giá: Cập nhật thành công
    Màn hình Viết đánh giá->>Người dùng: Hiển thị thông báo thành công
```

---

## 4.3 Xóa đánh giá

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Chi tiết
    participant Xử lý đánh giá
    participant Kho lưu trữ ảnh
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Chi tiết: Nhấn nút Xóa đánh giá
    Màn hình Chi tiết->>Màn hình Chi tiết: Hiển thị hộp thoại xác nhận
    Người dùng->>Màn hình Chi tiết: Xác nhận xóa
    
    Màn hình Chi tiết->>Xử lý đánh giá: Gửi yêu cầu xóa đánh giá
    Xử lý đánh giá->>Cơ sở dữ liệu: Lấy thông tin đánh giá
    Cơ sở dữ liệu-->>Xử lý đánh giá: Trả về dữ liệu đánh giá (có ảnh)
    
    opt Đánh giá có ảnh
        Xử lý đánh giá->>Kho lưu trữ ảnh: Xóa các ảnh đính kèm
        Kho lưu trữ ảnh-->>Xử lý đánh giá: Xác nhận xóa
    end
    
    Xử lý đánh giá->>Cơ sở dữ liệu: Xóa đánh giá
    Cơ sở dữ liệu-->>Xử lý đánh giá: Xác nhận xóa
    
    Xử lý đánh giá->>Xử lý đánh giá: Tính lại điểm trung bình
    Xử lý đánh giá->>Cơ sở dữ liệu: Cập nhật điểm và số lượng đánh giá
    
    Xử lý đánh giá-->>Màn hình Chi tiết: Xóa thành công
    Màn hình Chi tiết->>Màn hình Chi tiết: Làm mới danh sách đánh giá
    Màn hình Chi tiết->>Người dùng: Hiển thị: Đã xóa đánh giá
```

---

## 4.4 Chủ quán phản hồi đánh giá

```mermaid
sequenceDiagram
    actor Chủ quán
    participant Màn hình Chi tiết
    participant Xử lý đánh giá
    participant Cơ sở dữ liệu
    participant Hàm đám mây
    actor Người đánh giá

    Chủ quán->>Màn hình Chi tiết: Nhấn nút Phản hồi trên đánh giá
    Màn hình Chi tiết->>Màn hình Chi tiết: Hiển thị hộp thoại nhập phản hồi
    Chủ quán->>Màn hình Chi tiết: Nhập nội dung phản hồi
    Chủ quán->>Màn hình Chi tiết: Nhấn nút Gửi
    
    Màn hình Chi tiết->>Xử lý đánh giá: Gửi yêu cầu thêm phản hồi
    Xử lý đánh giá->>Cơ sở dữ liệu: Cập nhật phản hồi vào đánh giá
    Note over Cơ sở dữ liệu: Lưu nội dung phản hồi<br/>và thời gian phản hồi
    
    Note over Cơ sở dữ liệu,Hàm đám mây: Kích hoạt khi có phản hồi mới
    Cơ sở dữ liệu->>Hàm đám mây: Kích hoạt sự kiện cập nhật
    Hàm đám mây->>Hàm đám mây: Kiểm tra có phản hồi mới không
    Hàm đám mây->>Hàm đám mây: Lấy mã thiết bị người đánh giá
    Hàm đám mây->>Người đánh giá: Gửi thông báo đẩy
    Hàm đám mây->>Cơ sở dữ liệu: Lưu thông báo vào hệ thống
    
    Cơ sở dữ liệu-->>Xử lý đánh giá: Xác nhận cập nhật
    Xử lý đánh giá-->>Màn hình Chi tiết: Phản hồi thành công
    Màn hình Chi tiết->>Màn hình Chi tiết: Làm mới đánh giá
    Màn hình Chi tiết->>Chủ quán: Hiển thị phản hồi dưới đánh giá
```
