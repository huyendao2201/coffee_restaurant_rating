# 📊 SƠ ĐỒ SEQUENCE - PHẦN 1: XÁC THỰC

> Mô tả luồng tương tác giữa các thành phần trong hệ thống

---

## 1.1 Đăng ký tài khoản

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Đăng ký
    participant Xử lý xác thực
    participant Firebase Auth
    participant Cơ sở dữ liệu

    Người dùng->>Màn hình Đăng ký: Nhập họ tên, email, mật khẩu
    Người dùng->>Màn hình Đăng ký: Nhấn nút Đăng ký
    Màn hình Đăng ký->>Màn hình Đăng ký: Kiểm tra dữ liệu nhập
    
    alt Dữ liệu không hợp lệ
        Màn hình Đăng ký-->>Người dùng: Hiển thị thông báo lỗi
    else Dữ liệu hợp lệ
        Màn hình Đăng ký->>Xử lý xác thực: Gửi yêu cầu đăng ký
        Xử lý xác thực->>Firebase Auth: Tạo tài khoản mới
        
        alt Tạo thành công
            Firebase Auth-->>Xử lý xác thực: Trả về thông tin tài khoản
            Xử lý xác thực->>Cơ sở dữ liệu: Lưu thông tin người dùng
            Note over Cơ sở dữ liệu: Lưu: ID, họ tên, email,<br/>vai trò: người dùng,<br/>ngày tạo
            Cơ sở dữ liệu-->>Xử lý xác thực: Xác nhận lưu thành công
            Xử lý xác thực-->>Màn hình Đăng ký: Đăng ký thành công
            Màn hình Đăng ký->>Người dùng: Chuyển đến Trang chủ
        else Email đã tồn tại
            Firebase Auth-->>Xử lý xác thực: Báo lỗi email đã được sử dụng
            Xử lý xác thực-->>Màn hình Đăng ký: Trả về thông báo lỗi
            Màn hình Đăng ký->>Người dùng: Hiển thị: Email đã được sử dụng
        end
    end
```

---

## 1.2 Đăng nhập

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Đăng nhập
    participant Xử lý xác thực
    participant Firebase Auth
    participant Cơ sở dữ liệu
    participant Dịch vụ thông báo

    Người dùng->>Màn hình Đăng nhập: Nhập email và mật khẩu
    Người dùng->>Màn hình Đăng nhập: Nhấn nút Đăng nhập
    Màn hình Đăng nhập->>Xử lý xác thực: Gửi yêu cầu đăng nhập
    Xử lý xác thực->>Firebase Auth: Xác thực thông tin đăng nhập
    
    alt Đăng nhập thành công
        Firebase Auth-->>Xử lý xác thực: Trả về thông tin xác thực
        Xử lý xác thực->>Cơ sở dữ liệu: Lấy thông tin người dùng
        Cơ sở dữ liệu-->>Xử lý xác thực: Trả về dữ liệu người dùng
        Xử lý xác thực->>Dịch vụ thông báo: Lấy mã thiết bị
        Dịch vụ thông báo-->>Xử lý xác thực: Trả về mã thiết bị
        Xử lý xác thực->>Cơ sở dữ liệu: Cập nhật mã thiết bị
        Cơ sở dữ liệu-->>Xử lý xác thực: Xác nhận cập nhật
        Xử lý xác thực-->>Màn hình Đăng nhập: Đăng nhập thành công
        Màn hình Đăng nhập->>Người dùng: Chuyển đến Trang chủ
    else Sai thông tin
        Firebase Auth-->>Xử lý xác thực: Báo lỗi xác thực
        Xử lý xác thực-->>Màn hình Đăng nhập: Trả về thông báo lỗi
        Màn hình Đăng nhập->>Người dùng: Hiển thị: Sai email hoặc mật khẩu
    end
```

---

## 1.3 Đăng xuất

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Hồ sơ
    participant Xử lý xác thực
    participant Cơ sở dữ liệu
    participant Firebase Auth

    Người dùng->>Màn hình Hồ sơ: Nhấn nút Đăng xuất
    Màn hình Hồ sơ->>Màn hình Hồ sơ: Hiển thị hộp thoại xác nhận
    Người dùng->>Màn hình Hồ sơ: Xác nhận đăng xuất
    Màn hình Hồ sơ->>Xử lý xác thực: Gửi yêu cầu đăng xuất
    Xử lý xác thực->>Cơ sở dữ liệu: Xóa mã thiết bị khỏi tài khoản
    Cơ sở dữ liệu-->>Xử lý xác thực: Xác nhận xóa
    Xử lý xác thực->>Firebase Auth: Thực hiện đăng xuất
    Firebase Auth-->>Xử lý xác thực: Xác nhận đăng xuất
    Xử lý xác thực->>Xử lý xác thực: Xóa thông tin phiên đăng nhập
    Xử lý xác thực-->>Màn hình Hồ sơ: Đăng xuất thành công
    Màn hình Hồ sơ->>Người dùng: Chuyển đến Màn hình Đăng nhập
```

---

## 1.4 Quên mật khẩu

```mermaid
sequenceDiagram
    actor Người dùng
    participant Màn hình Quên MK
    participant Xử lý xác thực
    participant Firebase Auth

    Người dùng->>Màn hình Quên MK: Nhập địa chỉ email
    Người dùng->>Màn hình Quên MK: Nhấn nút Gửi
    Màn hình Quên MK->>Xử lý xác thực: Gửi yêu cầu đặt lại mật khẩu
    Xử lý xác thực->>Firebase Auth: Gửi email đặt lại mật khẩu
    
    alt Email tồn tại trong hệ thống
        Firebase Auth-->>Xử lý xác thực: Xác nhận đã gửi email
        Xử lý xác thực-->>Màn hình Quên MK: Gửi thành công
        Màn hình Quên MK->>Người dùng: Hiển thị: Vui lòng kiểm tra email
    else Email không tồn tại
        Firebase Auth-->>Xử lý xác thực: Báo lỗi không tìm thấy tài khoản
        Xử lý xác thực-->>Màn hình Quên MK: Trả về lỗi
        Màn hình Quên MK->>Người dùng: Hiển thị: Email không tồn tại
    end
```
