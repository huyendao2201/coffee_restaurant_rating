# 📊 SƠ ĐỒ SEQUENCE - PHẦN 9: HỒ SƠ & CÀI ĐẶT

> Mô tả luồng tương tác khi người dùng quản lý hồ sơ và cài đặt

---

## 9.1 Chỉnh sửa hồ sơ

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Chỉnh sửa hồ sơ
    participant Xử lý người dùng
    participant Kho lưu trữ ảnh
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Chỉnh sửa hồ sơ: Mở Chỉnh sửa hồ sơ
    Màn hình Chỉnh sửa hồ sơ->>Màn hình Chỉnh sửa hồ sơ: Tải thông tin người dùng hiện tại
    Màn hình Chỉnh sửa hồ sơ->>Người dùng: Hiển thị form với dữ liệu hiện tại
    
    Người dùng->>Màn hình Chỉnh sửa hồ sơ: Thay đổi ảnh đại diện
    Màn hình Chỉnh sửa hồ sơ->>Màn hình Chỉnh sửa hồ sơ: Chọn ảnh từ thư viện hoặc camera
    
    Người dùng->>Màn hình Chỉnh sửa hồ sơ: Thay đổi tên hiển thị
    Người dùng->>Màn hình Chỉnh sửa hồ sơ: Nhấn nút Lưu
    
    Màn hình Chỉnh sửa hồ sơ->>Xử lý người dùng: Gửi yêu cầu cập nhật hồ sơ
    
    opt Có ảnh đại diện mới
        Xử lý người dùng->>Kho lưu trữ ảnh: Tải ảnh mới lên
        Kho lưu trữ ảnh-->>Xử lý người dùng: Trả về đường dẫn ảnh mới
        
        opt Có ảnh cũ
            Xử lý người dùng->>Kho lưu trữ ảnh: Xóa ảnh cũ
            Kho lưu trữ ảnh-->>Xử lý người dùng: Xác nhận xóa
        end
    end
    
    Xử lý người dùng->>Cơ sở dữ liệu: Cập nhật thông tin người dùng
    Cơ sở dữ liệu-->>Xử lý người dùng: Xác nhận cập nhật
    Xử lý người dùng->>Xử lý người dùng: Cập nhật thông tin trong bộ nhớ
    Xử lý người dùng-->>Màn hình Chỉnh sửa hồ sơ: Cập nhật thành công
    Màn hình Chỉnh sửa hồ sơ->>Người dùng: Hiển thị: Cập nhật thành công
```

---

## 9.2 Cài đặt thông báo

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Cài đặt
    participant Dịch vụ thông báo
    participant Xử lý người dùng
    participant Cơ sở dữ liệu
    participant Dịch vụ thông báo đẩy

    Người dùng->>Màn hình Cài đặt: Bật/Tắt thông báo
    
    alt Bật thông báo
        Màn hình Cài đặt->>Dịch vụ thông báo: Yêu cầu quyền thông báo
        Dịch vụ thông báo-->>Màn hình Cài đặt: Kết quả cấp quyền
        
        alt Được cấp quyền
            Màn hình Cài đặt->>Dịch vụ thông báo: Lấy mã thiết bị
            Dịch vụ thông báo->>Dịch vụ thông báo đẩy: Yêu cầu mã thiết bị
            Dịch vụ thông báo đẩy-->>Dịch vụ thông báo: Trả về mã thiết bị
            Dịch vụ thông báo-->>Màn hình Cài đặt: Trả về mã thiết bị
            
            Màn hình Cài đặt->>Xử lý người dùng: Cập nhật mã thiết bị
            Xử lý người dùng->>Cơ sở dữ liệu: Lưu mã thiết bị vào tài khoản
            Cơ sở dữ liệu-->>Xử lý người dùng: Xác nhận lưu
            Xử lý người dùng-->>Màn hình Cài đặt: Cập nhật thành công
            Màn hình Cài đặt->>Người dùng: Hiển thị: Đã bật thông báo
        else Không được cấp quyền
            Màn hình Cài đặt->>Người dùng: Hiển thị: Cần cấp quyền trong Cài đặt hệ thống
        end
    else Tắt thông báo
        Màn hình Cài đặt->>Xử lý người dùng: Xóa mã thiết bị
        Xử lý người dùng->>Cơ sở dữ liệu: Xóa mã thiết bị khỏi tài khoản
        Cơ sở dữ liệu-->>Xử lý người dùng: Xác nhận xóa
        Xử lý người dùng-->>Màn hình Cài đặt: Cập nhật thành công
        Màn hình Cài đặt->>Người dùng: Hiển thị: Đã tắt thông báo
    end
```

---

## 9.3 Xem đánh giá của tôi

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Đánh giá của tôi
    participant Xử lý đánh giá
    participant Cơ sở dữ liệu
    participant Màn hình Chi tiết

    Người dùng->>Màn hình Đánh giá của tôi: Mở từ Hồ sơ
    Màn hình Đánh giá của tôi->>Xử lý đánh giá: Yêu cầu tải đánh giá của tôi
    Xử lý đánh giá->>Cơ sở dữ liệu: Lấy đánh giá có ID người dùng = tôi
    Cơ sở dữ liệu-->>Xử lý đánh giá: Trả về danh sách đánh giá
    
    alt Có đánh giá
        Xử lý đánh giá-->>Màn hình Đánh giá của tôi: Cập nhật danh sách
        Màn hình Đánh giá của tôi->>Người dùng: Hiển thị danh sách đánh giá
        Note over Màn hình Đánh giá của tôi: Mỗi đánh giá hiển thị:<br/>- Tên quán<br/>- Số sao<br/>- Nội dung<br/>- Ngày đánh giá
        
        Người dùng->>Màn hình Đánh giá của tôi: Nhấn vào một đánh giá
        Màn hình Đánh giá của tôi->>Màn hình Chi tiết: Chuyển đến quán đó
        Màn hình Chi tiết->>Người dùng: Hiển thị chi tiết quán
    else Không có đánh giá
        Xử lý đánh giá-->>Màn hình Đánh giá của tôi: Danh sách rỗng
        Màn hình Đánh giá của tôi->>Người dùng: Hiển thị: Bạn chưa có đánh giá nào
    end
```

---

## 9.4 Đổi mật khẩu

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Đổi mật khẩu
    participant Xử lý xác thực
    participant Firebase Auth

    Người dùng->>Màn hình Đổi mật khẩu: Mở Đổi mật khẩu
    Màn hình Đổi mật khẩu->>Người dùng: Hiển thị form đổi mật khẩu
    
    Người dùng->>Màn hình Đổi mật khẩu: Nhập mật khẩu hiện tại
    Người dùng->>Màn hình Đổi mật khẩu: Nhập mật khẩu mới
    Người dùng->>Màn hình Đổi mật khẩu: Nhập lại mật khẩu mới
    Người dùng->>Màn hình Đổi mật khẩu: Nhấn nút Đổi mật khẩu
    
    Màn hình Đổi mật khẩu->>Màn hình Đổi mật khẩu: Kiểm tra dữ liệu nhập
    
    alt Mật khẩu mới không khớp
        Màn hình Đổi mật khẩu->>Người dùng: Hiển thị: Mật khẩu mới không khớp
    else Mật khẩu mới quá ngắn
        Màn hình Đổi mật khẩu->>Người dùng: Hiển thị: Mật khẩu phải có ít nhất 6 ký tự
    else Dữ liệu hợp lệ
        Màn hình Đổi mật khẩu->>Xử lý xác thực: Gửi yêu cầu đổi mật khẩu
        Xử lý xác thực->>Firebase Auth: Xác thực lại với mật khẩu hiện tại
        
        alt Mật khẩu hiện tại đúng
            Firebase Auth-->>Xử lý xác thực: Xác thực thành công
            Xử lý xác thực->>Firebase Auth: Cập nhật mật khẩu mới
            Firebase Auth-->>Xử lý xác thực: Cập nhật thành công
            Xử lý xác thực-->>Màn hình Đổi mật khẩu: Đổi mật khẩu thành công
            Màn hình Đổi mật khẩu->>Người dùng: Hiển thị: Đã đổi mật khẩu thành công
        else Mật khẩu hiện tại sai
            Firebase Auth-->>Xử lý xác thực: Lỗi xác thực
            Xử lý xác thực-->>Màn hình Đổi mật khẩu: Mật khẩu không đúng
            Màn hình Đổi mật khẩu->>Người dùng: Hiển thị: Mật khẩu hiện tại không đúng
        end
    end
```
