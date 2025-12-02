# 📊 SƠ ĐỒ ACTIVITY - TẤT CẢ CHỨC NĂNG

> Ứng dụng Tìm kiếm Quán Cà phê/Nhà hàng

---

## PHẦN 1: XÁC THỰC (AUTHENTICATION)

### 1.1 Đăng ký tài khoản

```mermaid
flowchart TD
    A((Start)) --> B[Mở màn hình Đăng ký]
    B --> C[Nhập thông tin:<br/>- Họ tên<br/>- Email<br/>- Mật khẩu<br/>- Xác nhận MK]
    C --> D[Nhấn Đăng ký]
    D --> E{Validate dữ liệu?}
    E -->|Email không hợp lệ| F[Hiển thị: Email không đúng định dạng]
    E -->|MK yếu| G[Hiển thị: Mật khẩu phải >= 6 ký tự]
    E -->|MK không khớp| H[Hiển thị: Mật khẩu không khớp]
    F --> C
    G --> C
    H --> C
    E -->|Hợp lệ| I[Hiển thị loading]
    I --> J[Gọi Firebase Auth<br/>createUserWithEmailAndPassword]
    J --> K{Tạo thành công?}
    K -->|Email đã tồn tại| L[Hiển thị: Email đã được sử dụng]
    L --> C
    K -->|Lỗi khác| M[Hiển thị: Đã có lỗi xảy ra]
    M --> C
    K -->|Thành công| N[Tạo document user<br/>trong Firestore]
    N --> O[Lưu thông tin:<br/>- id, name, email<br/>- role: user<br/>- createdAt]
    O --> P[Tự động đăng nhập]
    P --> Q[Chuyển đến MainScreen]
    Q --> R((End))
```

### 1.2 Đăng nhập

```mermaid
flowchart TD
    A((Start)) --> B[Mở màn hình Đăng nhập]
    B --> C[Nhập Email và Mật khẩu]
    C --> D[Nhấn Đăng nhập]
    D --> E{Validate?}
    E -->|Trống| F[Hiển thị: Vui lòng nhập đầy đủ]
    F --> C
    E -->|OK| G[Hiển thị loading]
    G --> H[Gọi Firebase Auth<br/>signInWithEmailAndPassword]
    H --> I{Xác thực?}
    I -->|Sai email| J[Hiển thị: Email không tồn tại]
    I -->|Sai MK| K[Hiển thị: Mật khẩu không đúng]
    J --> C
    K --> C
    I -->|Thành công| L[Lấy UserCredential]
    L --> M[Query Firestore<br/>users/{uid}]
    M --> N[Lấy thông tin user:<br/>name, role, avatar]
    N --> O{Có FCM Token?}
    O -->|Có| P[Cập nhật FCM Token<br/>vào Firestore]
    O -->|Không| Q[Bỏ qua]
    P --> R[Lưu user vào state]
    Q --> R
    R --> S[Chuyển đến MainScreen]
    S --> T((End))
```

### 1.3 Đăng xuất

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Đăng xuất]
    B --> C[Hiển thị dialog xác nhận]
    C --> D{Xác nhận?}
    D -->|Hủy| E((End))
    D -->|Đồng ý| F[Xóa FCM Token<br/>khỏi Firestore]
    F --> G[Gọi Firebase Auth<br/>signOut]
    G --> H[Xóa state user]
    H --> I[Chuyển đến LoginScreen]
    I --> J((End))
```

### 1.4 Quên mật khẩu

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Quên mật khẩu]
    B --> C[Mở màn hình<br/>Quên mật khẩu]
    C --> D[Nhập Email]
    D --> E[Nhấn Gửi]
    E --> F{Email hợp lệ?}
    F -->|Không| G[Hiển thị lỗi format]
    G --> D
    F -->|Có| H[Gọi Firebase Auth<br/>sendPasswordResetEmail]
    H --> I{Gửi thành công?}
    I -->|Email không tồn tại| J[Hiển thị: Email không tồn tại]
    J --> D
    I -->|Thành công| K[Hiển thị: Đã gửi email<br/>reset mật khẩu]
    K --> L[Quay về LoginScreen]
    L --> M((End))
```

---

## PHẦN 2: XEM & TÌM KIẾM

### 2.1 Xem danh sách quán

```mermaid
flowchart TD
    A((Start)) --> B[Mở HomeScreen]
    B --> C[Gọi Firestore<br/>places where isApproved=true]
    C --> D{Load thành công?}
    D -->|Lỗi| E[Hiển thị: Không thể tải dữ liệu]
    E --> F[Hiển thị nút Thử lại]
    F --> G{Nhấn Thử lại?}
    G -->|Có| C
    G -->|Không| H((End))
    D -->|Thành công| I{Có dữ liệu?}
    I -->|Không| J[Hiển thị: Chưa có quán nào]
    I -->|Có| K[Hiển thị danh sách quán]
    K --> L[Mỗi item hiển thị:<br/>- Ảnh đại diện<br/>- Tên quán<br/>- Địa chỉ<br/>- Rating + số đánh giá]
    L --> M{Pull to refresh?}
    M -->|Có| C
    M -->|Không| N{Chọn quán?}
    N -->|Có| O[Mở PlaceDetailScreen]
    N -->|Không| P((End))
    O --> P
    J --> P
```

### 2.2 Tìm kiếm quán

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn vào ô tìm kiếm]
    B --> C[Mở SearchScreen]
    C --> D[Nhập từ khóa]
    D --> E{Độ dài >= 2?}
    E -->|Không| F[Chờ nhập thêm]
    F --> D
    E -->|Có| G[Debounce 300ms]
    G --> H[Query Firestore<br/>tìm theo name, address]
    H --> I{Có kết quả?}
    I -->|Không| J[Hiển thị: Không tìm thấy]
    I -->|Có| K[Hiển thị danh sách kết quả]
    K --> L{Chọn quán?}
    L -->|Có| M[Mở PlaceDetailScreen]
    L -->|Không| N{Tiếp tục tìm?}
    N -->|Có| D
    N -->|Không| O((End))
    M --> O
    J --> N
```

### 2.3 Lọc quán theo danh mục

```mermaid
flowchart TD
    A((Start)) --> B[Đang ở HomeScreen]
    B --> C[Nhấn vào Category Chips]
    C --> D{Chọn danh mục?}
    D -->|Coffee| E[Filter: category = coffee]
    D -->|Restaurant| F[Filter: category = restaurant]
    D -->|Bar| G[Filter: category = bar]
    D -->|Bakery| H[Filter: category = bakery]
    D -->|Fastfood| I[Filter: category = fastfood]
    D -->|Tất cả| J[Bỏ filter category]
    E --> K[Query Firestore với filter]
    F --> K
    G --> K
    H --> K
    I --> K
    J --> K
    K --> L[Cập nhật danh sách]
    L --> M[Highlight chip đang chọn]
    M --> N((End))
```

### 2.4 Lọc quán theo rating

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn nút Filter]
    B --> C[Hiển thị Filter Dialog]
    C --> D[Chọn mức rating:<br/>- Tất cả<br/>- >= 4 sao<br/>- >= 3 sao<br/>- >= 2 sao]
    D --> E[Nhấn Áp dụng]
    E --> F{Rating filter?}
    F -->|Tất cả| G[Bỏ filter rating]
    F -->|>= 4| H[Filter: avgRating >= 4]
    F -->|>= 3| I[Filter: avgRating >= 3]
    F -->|>= 2| J[Filter: avgRating >= 2]
    G --> K[Áp dụng filter]
    H --> K
    I --> K
    J --> K
    K --> L[Cập nhật danh sách]
    L --> M[Hiển thị chip filter đang áp dụng]
    M --> N((End))
```

### 2.5 Xem chi tiết quán

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn vào quán từ danh sách]
    B --> C[Mở PlaceDetailScreen<br/>với placeId]
    C --> D[Query Firestore<br/>places/{placeId}]
    D --> E{Load thành công?}
    E -->|Lỗi| F[Hiển thị lỗi]
    F --> G((End))
    E -->|Thành công| H[Hiển thị thông tin quán]
    H --> I[Header: Ảnh gallery]
    I --> J[Info: Tên, địa chỉ, SĐT, mô tả]
    J --> K[Rating: Sao + số đánh giá]
    K --> L[Map Preview: Vị trí trên bản đồ]
    L --> M[Load reviews của quán]
    M --> N[Hiển thị danh sách đánh giá]
    N --> O{User đã đăng nhập?}
    O -->|Có| P[Hiển thị nút:<br/>- Viết đánh giá<br/>- Yêu thích<br/>- Báo cáo]
    O -->|Không| Q[Hiển thị nút:<br/>- Chỉ đường<br/>- Gọi điện]
    P --> R((End))
    Q --> R
```

---

## PHẦN 3: BẢN ĐỒ & VỊ TRÍ

### 3.1 Xem bản đồ

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn tab Bản đồ]
    B --> C[Mở MapScreen]
    C --> D[Kiểm tra quyền vị trí]
    D --> E{Có quyền?}
    E -->|Không| F[Yêu cầu cấp quyền]
    F --> G{Đồng ý?}
    G -->|Không| H[Sử dụng vị trí mặc định<br/>TP.HCM]
    G -->|Có| I[Lấy vị trí hiện tại]
    E -->|Có| I
    H --> J[Khởi tạo MapController]
    I --> J
    J --> K[Load danh sách quán<br/>đã duyệt]
    K --> L[Tạo markers cho mỗi quán]
    L --> M[Hiển thị bản đồ<br/>với markers]
    M --> N{Nhấn marker?}
    N -->|Có| O[Hiển thị popup<br/>thông tin quán]
    O --> P{Nhấn Xem chi tiết?}
    P -->|Có| Q[Mở PlaceDetailScreen]
    P -->|Không| N
    N -->|Không| R{Áp dụng filter?}
    R -->|Có| S[Lọc markers theo<br/>category/rating]
    S --> M
    R -->|Không| T((End))
    Q --> T
```

### 3.2 Xem quán gần đây

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Quán gần đây]
    B --> C[Mở NearbyScreen]
    C --> D[Kiểm tra quyền GPS]
    D --> E{Có quyền?}
    E -->|Không| F[Yêu cầu quyền]
    F --> G{Đồng ý?}
    G -->|Không| H[Hiển thị: Cần quyền vị trí]
    H --> I((End))
    G -->|Có| J[Lấy vị trí hiện tại]
    E -->|Có| J
    J --> K[Load tất cả quán đã duyệt]
    K --> L[Tính khoảng cách từ<br/>vị trí hiện tại đến mỗi quán]
    L --> M[Sắp xếp theo khoảng cách<br/>tăng dần]
    M --> N[Hiển thị danh sách<br/>với khoảng cách]
    N --> O{Chọn quán?}
    O -->|Có| P[Mở PlaceDetailScreen]
    O -->|Không| Q((End))
    P --> Q
```

### 3.3 Xem chỉ đường

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Chỉ đường<br/>từ chi tiết quán]
    B --> C[Kiểm tra quyền GPS]
    C --> D{Có quyền?}
    D -->|Không| E[Yêu cầu quyền]
    E --> F{Đồng ý?}
    F -->|Không| G[Hiển thị: Cần quyền vị trí]
    G --> H((End))
    F -->|Có| I[Lấy vị trí hiện tại]
    D -->|Có| I
    I --> J[Mở DirectionsScreen]
    J --> K[Gọi OSRM API<br/>để lấy route]
    K --> L{API thành công?}
    L -->|Lỗi| M[Hiển thị: Không thể<br/>tải đường đi]
    M --> N[Hiển thị nút<br/>Mở Google Maps]
    L -->|Thành công| O[Parse route coordinates]
    O --> P[Vẽ polyline trên bản đồ]
    P --> Q[Hiển thị thông tin:<br/>- Khoảng cách<br/>- Thời gian ước tính]
    Q --> R{Nhấn Mở Google Maps?}
    N --> R
    R -->|Có| S[Mở Google Maps app<br/>với tọa độ đích]
    R -->|Không| T((End))
    S --> T
```

---

## PHẦN 4: ĐÁNH GIÁ

### 4.1 Viết đánh giá mới

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Viết đánh giá]
    B --> C{Đã đăng nhập?}
    C -->|Không| D[Chuyển đến LoginScreen]
    D --> E((End))
    C -->|Có| F[Kiểm tra đã đánh giá<br/>quán này chưa]
    F --> G{Đã đánh giá?}
    G -->|Có| H[Mở form sửa đánh giá]
    G -->|Không| I[Mở WriteReviewScreen]
    H --> J[Load đánh giá cũ]
    J --> K[Hiển thị form với<br/>dữ liệu cũ]
    I --> L[Hiển thị form trống]
    K --> M[Chọn rating 1-5 sao]
    L --> M
    M --> N[Nhập nội dung đánh giá]
    N --> O{Thêm ảnh?}
    O -->|Có| P[Chọn nguồn ảnh]
    P --> Q{Camera hay Gallery?}
    Q -->|Camera| R[Mở Camera]
    Q -->|Gallery| S[Mở Image Picker]
    R --> T[Chụp ảnh]
    S --> U[Chọn ảnh]
    T --> V[Thêm vào danh sách ảnh]
    U --> V
    V --> W{Thêm ảnh nữa?}
    W -->|Có| P
    W -->|Không| X[Nhấn Gửi đánh giá]
    O -->|Không| X
    X --> Y{Validate?}
    Y -->|Rating = 0| Z[Hiển thị: Chọn số sao]
    Y -->|Comment trống| AA[Hiển thị: Nhập nội dung]
    Z --> M
    AA --> N
    Y -->|OK| AB[Hiển thị loading]
    AB --> AC{Có ảnh?}
    AC -->|Có| AD[Compress ảnh]
    AD --> AE[Upload lên Firebase Storage]
    AE --> AF[Lấy URLs ảnh]
    AC -->|Không| AG[Tạo review object]
    AF --> AG
    AG --> AH[Lưu vào Firestore<br/>reviews collection]
    AH --> AI[Cập nhật avgRating<br/>và reviewCount của quán]
    AI --> AJ[Firebase Function<br/>gửi notification cho Owner]
    AJ --> AK[Hiển thị: Đánh giá thành công]
    AK --> AL[Quay về PlaceDetailScreen]
    AL --> AM((End))
```

### 4.2 Sửa đánh giá

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Sửa đánh giá]
    B --> C[Mở WriteReviewScreen<br/>với existingReview]
    C --> D[Load dữ liệu đánh giá cũ]
    D --> E[Hiển thị form với:<br/>- Rating cũ<br/>- Comment cũ<br/>- Ảnh cũ]
    E --> F[Chỉnh sửa thông tin]
    F --> G[Nhấn Cập nhật]
    G --> H{Có thay đổi?}
    H -->|Không| I[Quay về]
    I --> J((End))
    H -->|Có| K{Có ảnh mới?}
    K -->|Có| L[Upload ảnh mới]
    L --> M[Xóa ảnh cũ khỏi Storage]
    M --> N[Cập nhật review<br/>trong Firestore]
    K -->|Không| N
    N --> O[Tính lại avgRating<br/>của quán]
    O --> P[Hiển thị: Cập nhật thành công]
    P --> Q[Quay về PlaceDetailScreen]
    Q --> R((End))
```

### 4.3 Xóa đánh giá

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Xóa đánh giá]
    B --> C[Hiển thị dialog xác nhận]
    C --> D{Xác nhận xóa?}
    D -->|Hủy| E((End))
    D -->|Đồng ý| F[Hiển thị loading]
    F --> G{Review có ảnh?}
    G -->|Có| H[Xóa ảnh từ<br/>Firebase Storage]
    H --> I[Xóa review từ Firestore]
    G -->|Không| I
    I --> J[Tính lại avgRating<br/>và reviewCount]
    J --> K[Cập nhật place document]
    K --> L[Hiển thị: Đã xóa đánh giá]
    L --> M[Refresh danh sách reviews]
    M --> N((End))
```

### 4.4 Xem đánh giá của tôi

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Đánh giá của tôi<br/>từ Profile]
    B --> C[Mở MyReviewsScreen]
    C --> D[Query Firestore<br/>reviews where userId = currentUser]
    D --> E{Load thành công?}
    E -->|Lỗi| F[Hiển thị lỗi]
    F --> G((End))
    E -->|Thành công| H{Có reviews?}
    H -->|Không| I[Hiển thị: Bạn chưa có<br/>đánh giá nào]
    H -->|Có| J[Hiển thị danh sách reviews]
    J --> K[Mỗi item hiển thị:<br/>- Tên quán<br/>- Rating<br/>- Comment<br/>- Ngày đánh giá]
    K --> L{Chọn review?}
    L -->|Có| M[Mở PlaceDetailScreen<br/>của quán đó]
    L -->|Không| N((End))
    M --> N
    I --> N
```

---

## PHẦN 5: YÊU THÍCH

### 5.1 Thêm/Xóa yêu thích

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn nút Yêu thích<br/>trên PlaceDetailScreen]
    B --> C{Đã đăng nhập?}
    C -->|Không| D[Hiển thị: Đăng nhập<br/>để sử dụng]
    D --> E((End))
    C -->|Có| F[Kiểm tra trạng thái<br/>yêu thích hiện tại]
    F --> G{Đã yêu thích?}
    G -->|Có| H[Xóa placeId khỏi<br/>favorites array]
    G -->|Không| I[Thêm placeId vào<br/>favorites array]
    H --> J[Cập nhật Firestore<br/>favorites/{userId}]
    I --> J
    J --> K[Cập nhật UI:<br/>Icon heart filled/outline]
    K --> L[Hiển thị snackbar:<br/>Đã thêm/xóa yêu thích]
    L --> M((End))
```

### 5.2 Xem danh sách yêu thích

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn tab Yêu thích]
    B --> C[Mở FavoritesScreen]
    C --> D{Đã đăng nhập?}
    D -->|Không| E[Hiển thị: Đăng nhập<br/>để xem yêu thích]
    E --> F((End))
    D -->|Có| G[Query favorites/{userId}]
    G --> H[Lấy danh sách placeIds]
    H --> I{Có favorites?}
    I -->|Không| J[Hiển thị: Chưa có<br/>quán yêu thích]
    I -->|Có| K[Query places với<br/>danh sách placeIds]
    K --> L[Hiển thị danh sách quán]
    L --> M{Chọn quán?}
    M -->|Có| N[Mở PlaceDetailScreen]
    M -->|Không| O{Xóa yêu thích?}
    O -->|Có| P[Swipe để xóa]
    P --> Q[Cập nhật favorites]
    Q --> L
    O -->|Không| R((End))
    N --> R
    J --> R
```

---

## PHẦN 6: BÁO CÁO VI PHẠM

### 6.1 Báo cáo quán

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Báo cáo<br/>từ PlaceDetailScreen]
    B --> C{Đã đăng nhập?}
    C -->|Không| D[Chuyển đến LoginScreen]
    D --> E((End))
    C -->|Có| F[Mở ReportScreen]
    F --> G[Hiển thị tên quán<br/>đang báo cáo]
    G --> H[Chọn loại vi phạm:<br/>- Thông tin sai<br/>- Đã đóng cửa<br/>- Spam/Quảng cáo<br/>- Không phù hợp<br/>- Khác]
    H --> I[Nhập mô tả chi tiết<br/>tùy chọn]
    I --> J[Nhấn Gửi báo cáo]
    J --> K{Validate?}
    K -->|Chưa chọn loại| L[Hiển thị: Chọn loại vi phạm]
    L --> H
    K -->|OK| M[Tạo report object]
    M --> N[Lưu vào Firestore<br/>reports collection]
    N --> O[Hiển thị: Đã gửi báo cáo<br/>Cảm ơn bạn!]
    O --> P[Quay về PlaceDetailScreen]
    P --> Q((End))
```

### 6.2 Báo cáo đánh giá

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Báo cáo<br/>trên một review]
    B --> C{Đã đăng nhập?}
    C -->|Không| D[Chuyển đến LoginScreen]
    D --> E((End))
    C -->|Có| F[Mở ReportScreen<br/>với reviewId]
    F --> G[Hiển thị nội dung review<br/>đang báo cáo]
    G --> H[Chọn loại vi phạm:<br/>- Spam<br/>- Ngôn từ không phù hợp<br/>- Thông tin sai<br/>- Khác]
    H --> I[Nhập mô tả chi tiết]
    I --> J[Nhấn Gửi báo cáo]
    J --> K[Tạo report với<br/>reviewId]
    K --> L[Lưu vào Firestore]
    L --> M[Hiển thị: Đã gửi báo cáo]
    M --> N[Quay về]
    N --> O((End))
```

---

## PHẦN 7: THÔNG BÁO

### 7.1 Xem thông báo

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn icon Thông báo]
    B --> C[Mở NotificationsScreen]
    C --> D[Query notifications<br/>where userId = currentUser]
    D --> E[Sắp xếp theo createdAt<br/>giảm dần]
    E --> F{Có thông báo?}
    F -->|Không| G[Hiển thị: Không có<br/>thông báo mới]
    F -->|Có| H[Hiển thị danh sách<br/>thông báo]
    H --> I[Mỗi item hiển thị:<br/>- Icon theo type<br/>- Title<br/>- Body<br/>- Thời gian<br/>- Trạng thái đọc]
    I --> J{Nhấn thông báo?}
    J -->|Có| K[Đánh dấu đã đọc]
    K --> L{Type = new_review?}
    L -->|Có| M[Mở PlaceDetailScreen]
    L -->|owner_reply| N[Mở PlaceDetailScreen<br/>scroll đến review]
    L -->|place_approved| O[Mở PlaceDetailScreen]
    J -->|Không| P{Đánh dấu tất cả đã đọc?}
    P -->|Có| Q[Update tất cả<br/>isRead = true]
    Q --> H
    P -->|Không| R((End))
    M --> R
    N --> R
    O --> R
    G --> R
```

### 7.2 Nhận Push Notification

```mermaid
flowchart TD
    A((Start)) --> B[Firebase Function<br/>trigger event]
    B --> C{Event type?}
    C -->|New Review| D[Lấy thông tin review]
    C -->|Owner Reply| E[Lấy thông tin reply]
    C -->|Place Approved| F[Lấy thông tin place]
    D --> G[Lấy FCM token<br/>của owner]
    E --> H[Lấy FCM token<br/>của reviewer]
    F --> I[Lấy FCM token<br/>của owner]
    G --> J[Gửi FCM message]
    H --> J
    I --> J
    J --> K[Lưu notification<br/>vào Firestore]
    K --> L{App đang mở?}
    L -->|Có| M[Hiển thị local notification]
    L -->|Không| N[Hiển thị system notification]
    M --> O{User tap notification?}
    N --> O
    O -->|Có| P[Mở app và navigate<br/>đến màn hình liên quan]
    O -->|Không| Q((End))
    P --> Q
```

---

## PHẦN 8: QUẢN LÝ QUÁN (USER/OWNER)

### 8.1 Thêm quán mới

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Thêm quán mới]
    B --> C{Đã đăng nhập?}
    C -->|Không| D[Chuyển đến Login]
    D --> E((End))
    C -->|Có| F[Mở AddEditPlaceScreen]
    F --> G[Nhập thông tin bắt buộc:<br/>- Tên quán<br/>- Địa chỉ<br/>- Danh mục]
    G --> H[Nhập thông tin tùy chọn:<br/>- SĐT<br/>- Mô tả<br/>- Giờ mở cửa]
    H --> I[Nhấn Chọn vị trí<br/>trên bản đồ]
    I --> J[Mở LocationPickerScreen]
    J --> K[Hiển thị bản đồ<br/>với marker có thể kéo]
    K --> L{Tìm địa chỉ?}
    L -->|Có| M[Nhập địa chỉ tìm kiếm]
    M --> N[Geocoding: địa chỉ -> tọa độ]
    N --> O[Di chuyển marker<br/>đến vị trí]
    L -->|Không| P[Kéo marker đến<br/>vị trí mong muốn]
    O --> Q[Nhấn Xác nhận vị trí]
    P --> Q
    Q --> R[Trả về tọa độ<br/>lat, lng]
    R --> S{Thêm ảnh?}
    S -->|Có| T[Chọn nhiều ảnh<br/>từ Gallery/Camera]
    T --> U[Preview ảnh đã chọn]
    U --> V{Thêm ảnh nữa?}
    V -->|Có| T
    V -->|Không| W[Nhấn Lưu]
    S -->|Không| W
    W --> X{Validate?}
    X -->|Thiếu tên| Y[Hiển thị: Nhập tên quán]
    X -->|Thiếu địa chỉ| Z[Hiển thị: Nhập địa chỉ]
    X -->|Chưa chọn vị trí| AA[Hiển thị: Chọn vị trí]
    Y --> G
    Z --> G
    AA --> I
    X -->|OK| AB[Hiển thị loading]
    AB --> AC{Có ảnh?}
    AC -->|Có| AD[Compress ảnh]
    AD --> AE[Upload lên Storage]
    AE --> AF[Lấy URLs]
    AC -->|Không| AG[Tạo place object]
    AF --> AG
    AG --> AH[Set isApproved = false]
    AH --> AI[Set ownerId = currentUser.id]
    AI --> AJ[Lưu vào Firestore<br/>places collection]
    AJ --> AK[Hiển thị: Quán đã được gửi<br/>Vui lòng chờ admin duyệt]
    AK --> AL[Quay về MyPlacesScreen]
    AL --> AM((End))
```

### 8.2 Xem quán của tôi

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Quán của tôi<br/>từ Profile]
    B --> C[Mở MyPlacesScreen]
    C --> D[Query places<br/>where ownerId = currentUser]
    D --> E{Load thành công?}
    E -->|Lỗi| F[Hiển thị lỗi]
    F --> G((End))
    E -->|Thành công| H{Có quán?}
    H -->|Không| I[Hiển thị: Bạn chưa có quán<br/>Nhấn + để thêm]
    H -->|Có| J[Hiển thị danh sách quán]
    J --> K[Mỗi item hiển thị:<br/>- Ảnh, tên, địa chỉ<br/>- Badge trạng thái:<br/>  Chờ duyệt / Đã duyệt]
    K --> L{Chọn quán?}
    L -->|Có| M[Mở PlaceDetailScreen]
    L -->|Không| N{Nhấn FAB +?}
    N -->|Có| O[Mở AddEditPlaceScreen]
    N -->|Không| P((End))
    M --> P
    O --> P
    I --> N
```

### 8.3 Sửa thông tin quán

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Sửa quán<br/>từ PlaceDetailScreen]
    B --> C{Là owner của quán?}
    C -->|Không| D[Ẩn nút Sửa]
    D --> E((End))
    C -->|Có| F[Mở AddEditPlaceScreen<br/>với existingPlace]
    F --> G[Load dữ liệu quán hiện tại]
    G --> H[Hiển thị form với<br/>dữ liệu đã có]
    H --> I[Chỉnh sửa thông tin]
    I --> J{Thay đổi vị trí?}
    J -->|Có| K[Mở LocationPicker<br/>với vị trí hiện tại]
    K --> L[Chọn vị trí mới]
    L --> M[Cập nhật tọa độ]
    J -->|Không| N{Thay đổi ảnh?}
    M --> N
    N -->|Xóa ảnh cũ| O[Xóa ảnh khỏi list]
    N -->|Thêm ảnh mới| P[Chọn ảnh mới]
    O --> Q[Nhấn Cập nhật]
    P --> Q
    N -->|Không| Q
    Q --> R{Có thay đổi?}
    R -->|Không| S[Quay về]
    S --> T((End))
    R -->|Có| U[Upload ảnh mới nếu có]
    U --> V[Xóa ảnh cũ từ Storage<br/>nếu bị xóa]
    V --> W[Cập nhật place document]
    W --> X[Hiển thị: Cập nhật thành công]
    X --> Y[Quay về PlaceDetailScreen]
    Y --> Z((End))
```

### 8.4 Phản hồi đánh giá (Owner)

```mermaid
flowchart TD
    A((Start)) --> B[Owner xem review<br/>trên quán của mình]
    B --> C{Review có reply?}
    C -->|Có| D[Hiển thị reply hiện tại<br/>Nút: Sửa phản hồi]
    C -->|Không| E[Hiển thị nút:<br/>Phản hồi đánh giá]
    D --> F{Nhấn Sửa?}
    E --> G{Nhấn Phản hồi?}
    F -->|Có| H[Mở dialog với<br/>nội dung cũ]
    G -->|Có| I[Mở dialog trống]
    F -->|Không| J((End))
    G -->|Không| J
    H --> K[Chỉnh sửa nội dung]
    I --> L[Nhập nội dung phản hồi]
    K --> M[Nhấn Gửi]
    L --> M
    M --> N{Nội dung trống?}
    N -->|Có| O[Hiển thị: Nhập nội dung]
    O --> K
    N -->|Không| P[Cập nhật review:<br/>- ownerReply<br/>- ownerReplyAt]
    P --> Q{Reply mới?}
    Q -->|Có| R[Firebase Function<br/>gửi notification<br/>cho reviewer]
    Q -->|Sửa reply| S[Không gửi notification]
    R --> T[Hiển thị: Đã gửi phản hồi]
    S --> T
    T --> U[Refresh review list]
    U --> V((End))
```

---

## PHẦN 9: QUẢN TRỊ ADMIN

### 9.1 Xem Dashboard

```mermaid
flowchart TD
    A((Start)) --> B[Admin mở app]
    B --> C{Role = admin?}
    C -->|Không| D[Hiển thị UI thường]
    D --> E((End))
    C -->|Có| F[Hiển thị tab Admin<br/>trong bottom nav]
    F --> G[Nhấn tab Admin]
    G --> H[Mở AdminDashboardScreen]
    H --> I[Load thống kê từ Firestore]
    I --> J[Hiển thị cards:<br/>- Tổng số quán<br/>- Quán chờ duyệt<br/>- Tổng users<br/>- Tổng reviews<br/>- Báo cáo chưa xử lý]
    J --> K{Có quán chờ duyệt?}
    K -->|Có| L[Hiển thị alert:<br/>Có X quán chờ duyệt]
    K -->|Không| M[Không hiển thị alert]
    L --> N[Hiển thị menu:<br/>- Quản lý quán<br/>- Quản lý users<br/>- Quản lý reviews<br/>- Quản lý báo cáo]
    M --> N
    N --> O{Chọn menu?}
    O -->|Quán| P[Mở AdminPlacesScreen]
    O -->|Users| Q[Mở AdminUsersScreen]
    O -->|Reviews| R[Mở AdminReviewsScreen]
    O -->|Báo cáo| S[Mở AdminReportsScreen]
    P --> T((End))
    Q --> T
    R --> T
    S --> T
```

### 9.2 Duyệt quán

```mermaid
flowchart TD
    A((Start)) --> B[Mở AdminPlacesScreen]
    B --> C[Chọn tab Chờ duyệt]
    C --> D[Query places<br/>where isApproved = false]
    D --> E{Có quán chờ?}
    E -->|Không| F[Hiển thị: Không có<br/>quán chờ duyệt]
    E -->|Có| G[Hiển thị danh sách]
    G --> H[Chọn một quán]
    H --> I[Xem chi tiết quán:<br/>- Thông tin<br/>- Ảnh<br/>- Vị trí trên map<br/>- Người gửi]
    I --> J{Quyết định?}
    J -->|Duyệt| K[Hiển thị dialog xác nhận]
    K --> L{Xác nhận?}
    L -->|Hủy| I
    L -->|Đồng ý| M[Update isApproved = true]
    M --> N[Firebase Function<br/>gửi notification cho owner]
    N --> O[Hiển thị: Đã duyệt quán]
    J -->|Từ chối| P[Hiển thị dialog<br/>nhập lý do]
    P --> Q{Xác nhận xóa?}
    Q -->|Hủy| I
    Q -->|Đồng ý| R[Xóa ảnh từ Storage]
    R --> S[Xóa place document]
    S --> T[Hiển thị: Đã từ chối quán]
    O --> U[Refresh danh sách]
    T --> U
    U --> V((End))
    F --> V
```

### 9.3 Hủy duyệt quán

```mermaid
flowchart TD
    A((Start)) --> B[Mở AdminPlacesScreen]
    B --> C[Chọn tab Đã duyệt]
    C --> D[Tìm quán cần hủy duyệt]
    D --> E[Nhấn menu > Hủy duyệt]
    E --> F[Hiển thị dialog xác nhận]
    F --> G{Xác nhận?}
    G -->|Hủy| H((End))
    G -->|Đồng ý| I[Update isApproved = false]
    I --> J[Quán không còn hiển thị<br/>trong danh sách công khai]
    J --> K[Hiển thị: Đã hủy duyệt]
    K --> L[Refresh danh sách]
    L --> M((End))
```

### 9.4 Quản lý người dùng

```mermaid
flowchart TD
    A((Start)) --> B[Mở AdminUsersScreen]
    B --> C[Load tất cả users]
    C --> D[Hiển thị tabs:<br/>- Tất cả<br/>- Users<br/>- Owners<br/>- Admins]
    D --> E[Hiển thị danh sách<br/>theo tab đang chọn]
    E --> F{Tìm kiếm?}
    F -->|Có| G[Nhập tên/email]
    G --> H[Filter danh sách]
    H --> E
    F -->|Không| I{Chọn user?}
    I -->|Có| J[Hiển thị menu:<br/>- Xem chi tiết<br/>- Đổi role<br/>- Xóa user]
    I -->|Không| K((End))
    J --> L{Chọn action?}
    L -->|Xem| M[Hiển thị thông tin user]
    L -->|Đổi role| N[Hiển thị dialog<br/>chọn role mới]
    N --> O{Chọn role?}
    O -->|User| P[Update role = user]
    O -->|Owner| Q[Update role = owner]
    O -->|Admin| R[Update role = admin]
    P --> S[Hiển thị: Đã cập nhật role]
    Q --> S
    R --> S
    L -->|Xóa| T[Hiển thị dialog xác nhận]
    T --> U{Xác nhận?}
    U -->|Hủy| E
    U -->|Đồng ý| V[Xóa user document]
    V --> W[Hiển thị: Đã xóa user]
    S --> X[Refresh danh sách]
    W --> X
    X --> E
    M --> E
```

### 9.5 Quản lý đánh giá

```mermaid
flowchart TD
    A((Start)) --> B[Mở AdminReviewsScreen]
    B --> C[Load tất cả reviews]
    C --> D[Hiển thị danh sách reviews]
    D --> E{Áp dụng filter?}
    E -->|Rating| F[Lọc theo rating]
    E -->|Có/Không reply| G[Lọc theo reply status]
    E -->|Sắp xếp| H[Sort theo tiêu chí]
    F --> D
    G --> D
    H --> D
    E -->|Không| I{Chọn review?}
    I -->|Có| J[Hiển thị menu:<br/>- Xem quán<br/>- Xóa review<br/>- Xóa reply]
    I -->|Không| K((End))
    J --> L{Chọn action?}
    L -->|Xem quán| M[Mở PlaceDetailScreen]
    L -->|Xóa review| N[Dialog xác nhận]
    N --> O{Xác nhận?}
    O -->|Hủy| D
    O -->|Đồng ý| P[Xóa ảnh review từ Storage]
    P --> Q[Xóa review document]
    Q --> R[Cập nhật avgRating quán]
    R --> S[Hiển thị: Đã xóa review]
    L -->|Xóa reply| T[Dialog xác nhận]
    T --> U{Xác nhận?}
    U -->|Hủy| D
    U -->|Đồng ý| V[Update review:<br/>ownerReply = null]
    V --> W[Hiển thị: Đã xóa reply]
    S --> X[Refresh danh sách]
    W --> X
    X --> D
    M --> K
```

### 9.6 Quản lý báo cáo

```mermaid
flowchart TD
    A((Start)) --> B[Mở AdminReportsScreen]
    B --> C[Load tất cả reports]
    C --> D[Hiển thị tabs:<br/>- Chưa đọc<br/>- Đã đọc]
    D --> E[Hiển thị danh sách<br/>theo tab]
    E --> F{Áp dụng filter?}
    F -->|Loại báo cáo| G[Lọc theo type]
    F -->|Sắp xếp| H[Sort theo thời gian]
    G --> E
    H --> E
    F -->|Không| I{Chọn report?}
    I -->|Có| J[Hiển thị chi tiết:<br/>- Loại vi phạm<br/>- Người báo cáo<br/>- Quán/Review bị báo cáo<br/>- Nội dung]
    I -->|Không| K((End))
    J --> L{Chọn action?}
    L -->|Đánh dấu đã đọc| M[Update isRead = true]
    M --> N[Refresh danh sách]
    L -->|Xem quán| O[Mở PlaceDetailScreen]
    L -->|Xóa report| P[Dialog xác nhận]
    P --> Q{Xác nhận?}
    Q -->|Hủy| E
    Q -->|Đồng ý| R[Xóa report document]
    R --> S[Hiển thị: Đã xóa báo cáo]
    S --> N
    N --> E
    O --> K
```

---

## PHẦN 10: HỒ SƠ & CÀI ĐẶT

### 10.1 Chỉnh sửa hồ sơ

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Chỉnh sửa hồ sơ<br/>từ ProfileScreen]
    B --> C[Mở EditProfileScreen]
    C --> D[Hiển thị form với<br/>thông tin hiện tại:<br/>- Avatar<br/>- Tên]
    D --> E{Đổi avatar?}
    E -->|Có| F[Nhấn vào avatar]
    F --> G[Chọn nguồn ảnh]
    G --> H{Camera/Gallery?}
    H -->|Camera| I[Mở Camera]
    H -->|Gallery| J[Mở Image Picker]
    I --> K[Chụp ảnh]
    J --> L[Chọn ảnh]
    K --> M[Preview ảnh mới]
    L --> M
    M --> N[Crop ảnh nếu cần]
    E -->|Không| O[Chỉnh sửa tên]
    N --> O
    O --> P[Nhấn Lưu]
    P --> Q{Có thay đổi?}
    Q -->|Không| R[Quay về]
    R --> S((End))
    Q -->|Có| T{Có ảnh mới?}
    T -->|Có| U[Compress ảnh]
    U --> V[Upload lên Storage]
    V --> W[Xóa ảnh cũ nếu có]
    W --> X[Lấy URL ảnh mới]
    T -->|Không| Y[Cập nhật user document]
    X --> Y
    Y --> Z[Cập nhật state user]
    Z --> AA[Hiển thị: Cập nhật thành công]
    AA --> AB[Quay về ProfileScreen]
    AB --> AC((End))
```

### 10.2 Cài đặt thông báo

```mermaid
flowchart TD
    A((Start)) --> B[Mở SettingsScreen]
    B --> C[Hiển thị toggle:<br/>Nhận thông báo]
    C --> D{Toggle thông báo?}
    D -->|Bật| E[Kiểm tra quyền notification]
    E --> F{Có quyền?}
    F -->|Không| G[Yêu cầu quyền]
    G --> H{Đồng ý?}
    H -->|Không| I[Hiển thị: Cần cấp quyền<br/>trong Settings]
    I --> C
    H -->|Có| J[Lấy FCM Token]
    F -->|Có| J
    J --> K[Lưu token vào<br/>user document]
    K --> L[Hiển thị: Đã bật thông báo]
    D -->|Tắt| M[Xóa FCM Token<br/>khỏi user document]
    M --> N[Hiển thị: Đã tắt thông báo]
    L --> O[Cập nhật UI toggle]
    N --> O
    O --> P((End))
```

---

## TỔNG KẾT

| STT | Chức năng | Số bước chính |
|-----|-----------|---------------|
| 1 | Đăng ký | 12 |
| 2 | Đăng nhập | 10 |
| 3 | Đăng xuất | 5 |
| 4 | Quên mật khẩu | 7 |
| 5 | Xem danh sách quán | 8 |
| 6 | Tìm kiếm quán | 7 |
| 7 | Lọc theo danh mục | 5 |
| 8 | Lọc theo rating | 5 |
| 9 | Xem chi tiết quán | 10 |
| 10 | Xem bản đồ | 9 |
| 11 | Xem quán gần đây | 8 |
| 12 | Xem chỉ đường | 10 |
| 13 | Viết đánh giá | 18 |
| 14 | Sửa đánh giá | 10 |
| 15 | Xóa đánh giá | 7 |
| 16 | Xem đánh giá của tôi | 6 |
| 17 | Thêm/Xóa yêu thích | 6 |
| 18 | Xem yêu thích | 7 |
| 19 | Báo cáo quán | 8 |
| 20 | Báo cáo đánh giá | 7 |
| 21 | Xem thông báo | 9 |
| 22 | Nhận Push Notification | 8 |
| 23 | Thêm quán mới | 20 |
| 24 | Xem quán của tôi | 6 |
| 25 | Sửa thông tin quán | 12 |
| 26 | Phản hồi đánh giá | 10 |
| 27 | Xem Dashboard | 8 |
| 28 | Duyệt quán | 12 |
| 29 | Hủy duyệt quán | 6 |
| 30 | Quản lý người dùng | 12 |
| 31 | Quản lý đánh giá | 11 |
| 32 | Quản lý báo cáo | 10 |
| 33 | Chỉnh sửa hồ sơ | 12 |
| 34 | Cài đặt thông báo | 8 |
