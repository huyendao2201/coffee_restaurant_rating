# 📊 SƠ ĐỒ HỆ THỐNG - MERMAID FORMAT

> Ứng dụng Tìm kiếm Quán Cà phê/Nhà hàng

---

## 1. SƠ ĐỒ USE CASE

### 1.1 Use Case Tổng quan

```mermaid
flowchart TB
    subgraph Actors
        Guest((Guest))
        User((User))
        Owner((Owner))
        Admin((Admin))
        System((System))
    end

    subgraph "Hệ thống Tìm kiếm Quán"
        subgraph "Xem & Tìm kiếm"
            UC01[UC01: Xem danh sách quán]
            UC02[UC02: Tìm kiếm quán]
            UC03[UC03: Lọc quán]
            UC04[UC04: Xem chi tiết quán]
            UC05[UC05: Xem bản đồ]
            UC06[UC06: Xem quán gần đây]
            UC07[UC07: Xem chỉ đường]
            UC08[UC08: Xem đánh giá]
        end

        subgraph "Xác thực"
            UC09[UC09: Đăng ký]
            UC10[UC10: Đăng nhập]
            UC11[UC11: Đăng xuất]
            UC12[UC12: Quên mật khẩu]
        end

        subgraph "Đánh giá & Yêu thích"
            UC13[UC13: Chỉnh sửa hồ sơ]
            UC14[UC14: Viết đánh giá]
            UC15[UC15: Sửa đánh giá]
            UC16[UC16: Xóa đánh giá]
            UC17[UC17: Thêm/Xóa yêu thích]
            UC18[UC18: Xem yêu thích]
        end

        subgraph "Báo cáo & Thông báo"
            UC19[UC19: Báo cáo vi phạm]
            UC20[UC20: Xem thông báo]
            UC21[UC21: Cài đặt thông báo]
        end

        subgraph "Quản lý quán"
            UC22[UC22: Thêm quán mới]
            UC23[UC23: Quản lý quán của tôi]
            UC24[UC24: Sửa thông tin quán]
            UC25[UC25: Phản hồi đánh giá]
        end

        subgraph "Quản trị Admin"
            UC26[UC26: Xem Dashboard]
            UC27[UC27: Duyệt/Từ chối quán]
            UC28[UC28: Quản lý quán CRUD]
            UC29[UC29: Quản lý người dùng]
            UC30[UC30: Quản lý đánh giá]
            UC31[UC31: Quản lý báo cáo]
        end
    end

    %% Guest connections
    Guest --> UC01
    Guest --> UC02
    Guest --> UC03
    Guest --> UC04
    Guest --> UC05
    Guest --> UC06
    Guest --> UC07
    Guest --> UC08
    Guest --> UC09
    Guest --> UC10
    Guest --> UC12

    %% Inheritance
    Guest -.->|extends| User
    User -.->|extends| Owner
    Owner -.->|extends| Admin
```

### 1.2 Use Case - Guest

```mermaid
flowchart LR
    Guest((Guest))
    
    UC01[Xem danh sách quán]
    UC02[Tìm kiếm quán]
    UC03[Lọc quán theo danh mục/rating]
    UC04[Xem chi tiết quán]
    UC05[Xem bản đồ]
    UC06[Xem quán gần đây]
    UC07[Xem chỉ đường]
    UC08[Xem đánh giá]
    UC09[Đăng ký tài khoản]
    UC10[Đăng nhập]
    UC12[Quên mật khẩu]

    Guest --> UC01
    Guest --> UC02
    Guest --> UC03
    Guest --> UC04
    Guest --> UC05
    Guest --> UC06
    Guest --> UC07
    Guest --> UC08
    Guest --> UC09
    Guest --> UC10
    Guest --> UC12

    UC02 -.->|include| UC01
    UC03 -.->|include| UC01
    UC07 -.->|extend| UC04
    UC08 -.->|extend| UC04
```

### 1.3 Use Case - User

```mermaid
flowchart LR
    User((User))
    
    UC11[Đăng xuất]
    UC13[Chỉnh sửa hồ sơ]
    UC14[Viết đánh giá]
    UC15[Sửa đánh giá]
    UC16[Xóa đánh giá]
    UC17[Thêm/Xóa yêu thích]
    UC18[Xem danh sách yêu thích]
    UC19[Báo cáo vi phạm]
    UC20[Xem thông báo]
    UC21[Cài đặt thông báo]
    UC22[Thêm quán mới]

    User --> UC11
    User --> UC13
    User --> UC14
    User --> UC15
    User --> UC16
    User --> UC17
    User --> UC18
    User --> UC19
    User --> UC20
    User --> UC21
    User --> UC22

    UC15 -.->|extend| UC14
    UC16 -.->|extend| UC14
```

### 1.4 Use Case - Owner

```mermaid
flowchart LR
    Owner((Owner))
    
    UC23[Quản lý quán của tôi]
    UC24[Sửa thông tin quán]
    UC25[Phản hồi đánh giá]

    Owner --> UC23
    Owner --> UC24
    Owner --> UC25

    UC24 -.->|extend| UC23
```

### 1.5 Use Case - Admin

```mermaid
flowchart LR
    Admin((Admin))
    
    UC26[Xem Dashboard thống kê]
    UC27[Duyệt/Từ chối quán]
    UC28[Quản lý quán CRUD]
    UC29[Quản lý người dùng]
    UC30[Quản lý đánh giá]
    UC31[Quản lý báo cáo]

    Admin --> UC26
    Admin --> UC27
    Admin --> UC28
    Admin --> UC29
    Admin --> UC30
    Admin --> UC31

    UC27 -.->|extend| UC28
```

### 1.6 Use Case - System

```mermaid
flowchart LR
    System((System))
    
    SYS01[Gửi Push Notification]
    SYS02[Cập nhật Rating trung bình]
    SYS03[Lưu FCM Token]

    System --> SYS01
    System --> SYS02
    System --> SYS03
```

---

## 2. SƠ ĐỒ CLASS (CLASS DIAGRAM)

### 2.1 Domain Entities

```mermaid
classDiagram
    class UserEntity {
        +String id
        +String name
        +String email
        +String? avatar
        +UserRole role
        +String? fcmToken
        +DateTime createdAt
        +fromJson(Map) UserEntity
        +toJson() Map
    }

    class PlaceEntity {
        +String id
        +String name
        +String address
        +double latitude
        +double longitude
        +List~String~ images
        +String ownerId
        +double avgRating
        +int reviewCount
        +PlaceCategory category
        +String? description
        +String? phone
        +Map? openingHours
        +bool isApproved
        +DateTime createdAt
        +fromJson(Map) PlaceEntity
        +toJson() Map
    }

    class ReviewEntity {
        +String id
        +String placeId
        +String userId
        +double rating
        +String comment
        +List~String~ images
        +DateTime createdAt
        +String? ownerReply
        +DateTime? ownerReplyAt
        +String? userName
        +String? userAvatar
        +fromJson(Map) ReviewEntity
        +toJson() Map
    }

    class ReportEntity {
        +String id
        +ReportType type
        +String placeId
        +String? reviewId
        +String userId
        +String userName
        +String placeName
        +String message
        +bool isRead
        +DateTime createdAt
        +fromJson(Map) ReportEntity
        +toJson() Map
    }

    class NotificationEntity {
        +String id
        +String userId
        +String type
        +String title
        +String body
        +String? placeId
        +String? reviewId
        +bool isRead
        +DateTime createdAt
        +fromJson(Map) NotificationEntity
        +toJson() Map
    }

    class FavoriteEntity {
        +String id
        +String userId
        +List~String~ placeIds
        +fromJson(Map) FavoriteEntity
        +toJson() Map
    }

    %% Relationships
    UserEntity "1" --> "*" PlaceEntity : owns
    UserEntity "1" --> "*" ReviewEntity : writes
    PlaceEntity "1" --> "*" ReviewEntity : has
    UserEntity "1" --> "1" FavoriteEntity : has
    UserEntity "1" --> "*" ReportEntity : submits
    PlaceEntity "1" --> "*" ReportEntity : receives
    ReviewEntity "1" --> "*" ReportEntity : receives
    UserEntity "1" --> "*" NotificationEntity : receives
```

### 2.2 Enums

```mermaid
classDiagram
    class UserRole {
        <<enumeration>>
        user
        owner
        admin
    }

    class PlaceCategory {
        <<enumeration>>
        coffee
        restaurant
        bar
        bakery
        fastfood
    }

    class ReportType {
        <<enumeration>>
        wrongInfo
        closed
        spam
        inappropriate
        other
    }

    class ReportStatus {
        <<enumeration>>
        pending
        resolved
        rejected
    }
```

### 2.3 Repository Interfaces

```mermaid
classDiagram
    class AuthRepository {
        <<interface>>
        +signIn(email, password) Future~UserEntity~
        +signUp(email, password, name) Future~UserEntity~
        +signOut() Future~void~
        +resetPassword(email) Future~void~
        +getCurrentUser() UserEntity?
        +authStateChanges() Stream~UserEntity?~
    }

    class UserRepository {
        <<interface>>
        +getUserById(id) Future~UserEntity?~
        +updateUser(user) Future~void~
        +updateFcmToken(userId, token) Future~void~
        +getAllUsers() Future~List~UserEntity~~
        +deleteUser(id) Future~void~
        +updateUserRole(id, role) Future~void~
    }

    class PlaceRepository {
        <<interface>>
        +getAllPlaces() Future~List~PlaceEntity~~
        +getApprovedPlaces() Future~List~PlaceEntity~~
        +getPendingPlaces() Future~List~PlaceEntity~~
        +getPlaceById(id) Future~PlaceEntity?~
        +getPlacesByOwner(ownerId) Future~List~PlaceEntity~~
        +createPlace(place) Future~String~
        +updatePlace(place) Future~void~
        +deletePlace(id) Future~void~
        +approvePlace(id) Future~void~
        +unapprovePlace(id) Future~void~
        +updatePlaceRating(id, rating, count) Future~void~
    }

    class ReviewRepository {
        <<interface>>
        +getReviewsByPlace(placeId) Future~List~ReviewEntity~~
        +getReviewsByUser(userId) Future~List~ReviewEntity~~
        +getReviewById(id) Future~ReviewEntity?~
        +createReview(review) Future~String~
        +updateReview(review) Future~void~
        +deleteReview(id) Future~void~
        +addOwnerReply(id, reply) Future~void~
        +getAllReviews() Future~List~ReviewEntity~~
    }

    class FavoriteRepository {
        <<interface>>
        +getFavorites(userId) Future~List~String~~
        +addFavorite(userId, placeId) Future~void~
        +removeFavorite(userId, placeId) Future~void~
        +isFavorite(userId, placeId) Future~bool~
    }

    class ReportRepository {
        <<interface>>
        +createReport(report) Future~String~
        +getAllReports() Future~List~ReportEntity~~
        +getPendingReports() Future~List~ReportEntity~~
        +markAsRead(id) Future~void~
        +deleteReport(id) Future~void~
    }

    class NotificationRepository {
        <<interface>>
        +getNotifications(userId) Future~List~NotificationEntity~~
        +markAsRead(id) Future~void~
        +markAllAsRead(userId) Future~void~
        +deleteNotification(id) Future~void~
    }
```

### 2.4 Repository Implementations

```mermaid
classDiagram
    class AuthRepositoryImpl {
        -FirebaseAuth _auth
        -FirebaseFirestore _firestore
        +signIn(email, password) Future~UserEntity~
        +signUp(email, password, name) Future~UserEntity~
        +signOut() Future~void~
        +resetPassword(email) Future~void~
    }

    class PlaceRepositoryImpl {
        -FirebaseFirestore _firestore
        -FirebaseStorage _storage
        +getAllPlaces() Future~List~PlaceEntity~~
        +createPlace(place) Future~String~
        +updatePlace(place) Future~void~
        +approvePlace(id) Future~void~
    }

    class ReviewRepositoryImpl {
        -FirebaseFirestore _firestore
        -FirebaseStorage _storage
        +getReviewsByPlace(placeId) Future~List~ReviewEntity~~
        +createReview(review) Future~String~
        +addOwnerReply(id, reply) Future~void~
    }

    AuthRepository <|.. AuthRepositoryImpl
    PlaceRepository <|.. PlaceRepositoryImpl
    ReviewRepository <|.. ReviewRepositoryImpl
```

### 2.5 Services

```mermaid
classDiagram
    class FirebaseService {
        +FirebaseFirestore firestore
        +FirebaseAuth auth
        +FirebaseStorage storage
        +FirebaseMessaging messaging
        +initialize() Future~void~
    }

    class NotificationService {
        -FirebaseMessaging _messaging
        -FlutterLocalNotificationsPlugin _local
        +initialize() Future~void~
        +requestPermission() Future~bool~
        +getToken() Future~String?~
        +showLocalNotification(title, body) Future~void~
        +handleMessage(message) void
    }

    class LocationService {
        +getCurrentLocation() Future~Position~
        +getAddressFromCoordinates(lat, lng) Future~String~
        +calculateDistance(lat1, lng1, lat2, lng2) double
        +openGoogleMaps(lat, lng) Future~void~
    }

    class ImageService {
        +pickImage(source) Future~File?~
        +pickMultipleImages() Future~List~File~~
        +compressImage(file) Future~File~
        +uploadImage(file, path) Future~String~
    }

    class RealtimeService {
        -FirebaseFirestore _firestore
        +watchAllPlaces() Stream~List~PlaceEntity~~
        +watchApprovedPlaces() Stream~List~PlaceEntity~~
        +watchReviewsByPlace(placeId) Stream~List~ReviewEntity~~
        +watchUserNotifications(userId) Stream~List~NotificationEntity~~
    }
```

### 2.6 Providers (Riverpod)

```mermaid
classDiagram
    class AuthProvider {
        <<StateNotifierProvider>>
        +state AuthState
        +signIn(email, password) Future
        +signUp(email, password, name) Future
        +signOut() Future
    }

    class PlacesProvider {
        <<StateNotifierProvider>>
        +state PlacesState
        +loadPlaces() Future
        +searchPlaces(query) Future
        +filterByCategory(category) void
        +filterByRating(rating) void
    }

    class ReviewsProvider {
        <<StateNotifierProvider>>
        +state ReviewsState
        +loadReviews(placeId) Future
        +createReview(review) Future
        +updateReview(review) Future
        +deleteReview(id) Future
    }

    class FavoritesProvider {
        <<StateNotifierProvider>>
        +state FavoritesState
        +loadFavorites() Future
        +toggleFavorite(placeId) Future
        +isFavorite(placeId) bool
    }

    class NotificationsProvider {
        <<StateNotifierProvider>>
        +state NotificationsState
        +loadNotifications() Future
        +markAsRead(id) Future
        +markAllAsRead() Future
    }

    class AuthState {
        +UserEntity? user
        +bool isLoading
        +String? error
        +bool isAuthenticated
    }

    class PlacesState {
        +List~PlaceEntity~ places
        +bool isLoading
        +String? error
        +PlaceCategory? categoryFilter
        +double? ratingFilter
    }

    AuthProvider --> AuthState
    PlacesProvider --> PlacesState
```

### 2.7 Screen Classes

```mermaid
classDiagram
    class MainScreen {
        -int _currentIndex
        -List~Widget~ _screens
        +build(context) Widget
    }

    class HomeScreen {
        -TextEditingController _searchController
        +build(context) Widget
        -_buildPlaceCard(place) Widget
        -_onPlaceTap(place) void
    }

    class PlaceDetailScreen {
        +String placeId
        +build(context) Widget
        -_buildHeader() Widget
        -_buildInfo() Widget
        -_buildReviews() Widget
        -_buildActions() Widget
    }

    class MapScreen {
        -MapController _mapController
        -List~Marker~ _markers
        +build(context) Widget
        -_buildMarkers(places) void
        -_onMarkerTap(place) void
    }

    class WriteReviewScreen {
        +String placeId
        +ReviewEntity? existingReview
        -double _rating
        -TextEditingController _commentController
        -List~File~ _images
        +build(context) Widget
        -_submitReview() Future
    }

    class AdminDashboardScreen {
        +build(context) Widget
        -_buildStatCard(title, count) Widget
        -_buildPendingAlert() Widget
    }

    class AdminPlacesScreen {
        -String _searchQuery
        -String _categoryFilter
        -String _ratingFilter
        -String _sortBy
        +build(context) Widget
        -_applyFilters(places) List
        -_showFilterDialog() void
    }

    MainScreen --> HomeScreen
    MainScreen --> MapScreen
    HomeScreen --> PlaceDetailScreen
    PlaceDetailScreen --> WriteReviewScreen
```

---

## 3. SƠ ĐỒ ERD (ENTITY RELATIONSHIP)

```mermaid
erDiagram
    USERS {
        string id PK
        string name
        string email
        string avatar
        string role
        string fcmToken
        timestamp createdAt
    }

    PLACES {
        string id PK
        string ownerId FK
        string name
        string address
        double latitude
        double longitude
        array images
        double avgRating
        int reviewCount
        string category
        string description
        string phone
        map openingHours
        boolean isApproved
        timestamp createdAt
    }

    REVIEWS {
        string id PK
        string placeId FK
        string userId FK
        double rating
        string comment
        array images
        timestamp createdAt
        string ownerReply
        timestamp ownerReplyAt
    }

    FAVORITES {
        string id PK
        string userId FK
        array placeIds
    }

    REPORTS {
        string id PK
        string type
        string placeId FK
        string reviewId FK
        string userId FK
        string userName
        string placeName
        string message
        boolean isRead
        timestamp createdAt
    }

    NOTIFICATIONS {
        string id PK
        string userId FK
        string type
        string title
        string body
        string placeId FK
        string reviewId FK
        boolean isRead
        timestamp createdAt
    }

    USERS ||--o{ PLACES : "owns"
    USERS ||--o{ REVIEWS : "writes"
    PLACES ||--o{ REVIEWS : "has"
    USERS ||--o| FAVORITES : "has"
    USERS ||--o{ REPORTS : "submits"
    PLACES ||--o{ REPORTS : "receives"
    REVIEWS ||--o{ REPORTS : "receives"
    USERS ||--o{ NOTIFICATIONS : "receives"
    PLACES ||--o{ NOTIFICATIONS : "related"
    REVIEWS ||--o{ NOTIFICATIONS : "related"
```

---

## 4. SƠ ĐỒ ACTIVITY

### 4.1 Đăng ký tài khoản

```mermaid
flowchart TD
    A((Start)) --> B[Mở màn hình Đăng ký]
    B --> C[Nhập thông tin:\n- Họ tên\n- Email\n- Mật khẩu\n- Xác nhận MK]
    C --> D[Nhấn Đăng ký]
    D --> E{Validate dữ liệu?}
    E -->|Không hợp lệ| F[Hiển thị lỗi validation]
    F --> C
    E -->|Hợp lệ| G[Gọi Firebase Auth]
    G --> H{Tạo thành công?}
    H -->|Thất bại| I[Hiển thị lỗi:\nEmail đã tồn tại]
    I --> C
    H -->|Thành công| J[Tạo document user\ntrong Firestore]
    J --> K[Tự động đăng nhập]
    K --> L[Chuyển đến Home Screen]
    L --> M((End))
```

### 4.2 Đăng nhập

```mermaid
flowchart TD
    A((Start)) --> B[Mở màn hình Đăng nhập]
    B --> C[Nhập Email và Mật khẩu]
    C --> D[Nhấn Đăng nhập]
    D --> E[Gọi Firebase Auth]
    E --> F{Xác thực thành công?}
    F -->|Thất bại| G[Hiển thị lỗi:\n- Sai email\n- Sai mật khẩu]
    G --> C
    F -->|Thành công| H[Lấy thông tin user\ntừ Firestore]
    H --> I[Đăng ký FCM Token]
    I --> J[Chuyển đến Home Screen]
    J --> K((End))
```

### 4.3 Tìm kiếm và xem quán

```mermaid
flowchart TD
    A((Start)) --> B[Mở Home Screen]
    B --> C[Load danh sách quán\ntừ Firestore]
    C --> D{Chọn hành động?}
    D -->|Tìm kiếm| E[Nhập từ khóa]
    D -->|Lọc| F[Chọn danh mục/rating]
    D -->|Bản đồ| G[Xem trên Map]
    E --> H[Hiển thị kết quả]
    F --> H
    G --> H
    H --> I[Chọn một quán]
    I --> J[Mở Place Detail Screen]
    J --> K{Chọn hành động?}
    K -->|Xem info| L[Xem thông tin chi tiết]
    K -->|Đánh giá| M[Xem/Viết đánh giá]
    K -->|Yêu thích| N[Thêm vào yêu thích]
    K -->|Chỉ đường| O[Xem chỉ đường]
    L --> P((End))
    M --> P
    N --> P
    O --> P
```

### 4.4 Viết đánh giá

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Viết đánh giá]
    B --> C{Đã đăng nhập?}
    C -->|Chưa| D[Chuyển đến Login]
    D --> E((End))
    C -->|Rồi| F{Đã đánh giá\nquán này?}
    F -->|Rồi| G[Mở form sửa\nđánh giá cũ]
    F -->|Chưa| H[Mở form viết\nđánh giá mới]
    G --> I[Chọn rating 1-5 sao]
    H --> I
    I --> J[Nhập nội dung đánh giá]
    J --> K{Thêm ảnh?}
    K -->|Có| L[Chọn ảnh từ\nCamera/Gallery]
    L --> M[Nhấn Gửi]
    K -->|Không| M
    M --> N[Upload ảnh lên\nFirebase Storage]
    N --> O[Lưu review vào Firestore]
    O --> P[Cập nhật avgRating\ncủa quán]
    P --> Q[Firebase Function gửi\nnotification cho Owner]
    Q --> R[Hiển thị thông báo\nthành công]
    R --> S((End))
```

### 4.5 Thêm quán mới

```mermaid
flowchart TD
    A((Start)) --> B[Nhấn Thêm quán]
    B --> C{Đã đăng nhập?}
    C -->|Chưa| D[Chuyển đến Login]
    D --> E((End))
    C -->|Rồi| F[Mở AddEditPlaceScreen]
    F --> G[Nhập thông tin:\n- Tên quán\n- Địa chỉ\n- Danh mục\n- SĐT\n- Mô tả]
    G --> H[Nhấn Chọn vị trí\ntrên bản đồ]
    H --> I[Mở Location Picker]
    I --> J[Chọn vị trí trên bản đồ]
    J --> K[Xác nhận vị trí]
    K --> L{Thêm ảnh?}
    L -->|Có| M[Chọn nhiều ảnh]
    M --> N[Nhấn Lưu]
    L -->|Không| N
    N --> O{Validate OK?}
    O -->|Không| P[Hiển thị lỗi]
    P --> G
    O -->|OK| Q[Upload ảnh lên Storage]
    Q --> R[Lưu place với\nisApproved = false]
    R --> S[Hiển thị: Quán đã gửi,\nchờ duyệt]
    S --> T((End))
```

### 4.6 Admin duyệt quán

```mermaid
flowchart TD
    A((Start)) --> B[Admin mở Dashboard]
    B --> C[Xem số quán chờ duyệt]
    C --> D[Mở Quản lý quán]
    D --> E[Chọn tab Chờ duyệt]
    E --> F[Chọn một quán để xem]
    F --> G[Xem thông tin quán]
    G --> H{Quyết định?}
    H -->|Từ chối| I[Hiển thị dialog\nxác nhận xóa]
    I --> J[Xóa quán khỏi Firestore]
    J --> K[Hiển thị thông báo\nthành công]
    H -->|Duyệt| L[Cập nhật\nisApproved = true]
    L --> M[Firebase Function gửi\nnotification cho Owner]
    M --> N[Quán xuất hiện trong\ndanh sách công khai]
    N --> K
    K --> O((End))
```

### 4.7 Owner phản hồi đánh giá

```mermaid
flowchart TD
    A((Start)) --> B[Owner nhận notification\nCó đánh giá mới]
    B --> C[Nhấn vào notification]
    C --> D[Mở chi tiết quán]
    D --> E[Xem đánh giá mới]
    E --> F{Muốn phản hồi?}
    F -->|Không| G((End))
    F -->|Có| H[Nhấn Phản hồi]
    H --> I[Nhập nội dung phản hồi]
    I --> J[Nhấn Gửi]
    J --> K[Cập nhật ownerReply\nvà ownerReplyAt]
    K --> L[Firebase Function gửi\nnotification cho Reviewer]
    L --> M[Hiển thị phản hồi\ndưới đánh giá]
    M --> N((End))
```

---

## 5. SƠ ĐỒ SEQUENCE

### 5.1 Đăng nhập

```mermaid
sequenceDiagram
    actor User
    participant LoginScreen
    participant AuthProvider
    participant AuthRepository
    participant FirebaseAuth
    participant Firestore

    User->>LoginScreen: Nhập email, password
    User->>LoginScreen: Nhấn Đăng nhập
    LoginScreen->>AuthProvider: signIn(email, password)
    AuthProvider->>AuthRepository: signIn(email, password)
    AuthRepository->>FirebaseAuth: signInWithEmailAndPassword()
    
    alt Thành công
        FirebaseAuth-->>AuthRepository: UserCredential
        AuthRepository->>Firestore: getDoc(users/{uid})
        Firestore-->>AuthRepository: UserData
        AuthRepository-->>AuthProvider: UserEntity
        AuthProvider-->>LoginScreen: Success
        LoginScreen->>User: Navigate to HomeScreen
    else Thất bại
        FirebaseAuth-->>AuthRepository: Error
        AuthRepository-->>AuthProvider: Error
        AuthProvider-->>LoginScreen: Error message
        LoginScreen->>User: Hiển thị lỗi
    end
```

### 5.2 Viết đánh giá

```mermaid
sequenceDiagram
    actor User
    participant WriteReviewScreen
    participant ReviewProvider
    participant ReviewRepository
    participant Storage
    participant Firestore
    participant CloudFunction

    User->>WriteReviewScreen: Chọn rating, nhập comment
    User->>WriteReviewScreen: Chọn ảnh (optional)
    User->>WriteReviewScreen: Nhấn Gửi
    
    WriteReviewScreen->>ReviewProvider: createReview(review)
    
    alt Có ảnh
        ReviewProvider->>Storage: uploadImages(files)
        Storage-->>ReviewProvider: imageUrls
    end
    
    ReviewProvider->>ReviewRepository: createReview(review)
    ReviewRepository->>Firestore: add(reviews, reviewData)
    Firestore-->>ReviewRepository: reviewId
    
    ReviewRepository->>Firestore: update(places/{placeId}, avgRating)
    
    Note over Firestore,CloudFunction: Firestore Trigger
    Firestore->>CloudFunction: onNewReview
    CloudFunction->>CloudFunction: Get owner FCM token
    CloudFunction->>CloudFunction: Send push notification
    
    ReviewRepository-->>ReviewProvider: Success
    ReviewProvider-->>WriteReviewScreen: Success
    WriteReviewScreen->>User: Hiển thị thành công
```

### 5.3 Admin duyệt quán

```mermaid
sequenceDiagram
    actor Admin
    participant AdminPlacesScreen
    participant PlaceProvider
    participant PlaceRepository
    participant Firestore
    participant CloudFunction
    actor Owner

    Admin->>AdminPlacesScreen: Chọn quán chờ duyệt
    Admin->>AdminPlacesScreen: Nhấn Duyệt
    
    AdminPlacesScreen->>PlaceProvider: approvePlace(placeId)
    PlaceProvider->>PlaceRepository: approvePlace(placeId)
    PlaceRepository->>Firestore: update(places/{placeId}, isApproved: true)
    
    Note over Firestore,CloudFunction: Firestore Trigger
    Firestore->>CloudFunction: onPlaceApproved
    CloudFunction->>CloudFunction: Get owner FCM token
    CloudFunction->>Owner: Push notification: Quán đã được duyệt
    
    Firestore-->>PlaceRepository: Success
    PlaceRepository-->>PlaceProvider: Success
    PlaceProvider-->>AdminPlacesScreen: Refresh list
    AdminPlacesScreen->>Admin: Hiển thị thành công
```

---

## 6. SƠ ĐỒ COMPONENT

```mermaid
flowchart TB
    subgraph "Presentation Layer"
        Screens[Screens]
        Widgets[Widgets]
        Providers[Riverpod Providers]
    end

    subgraph "Domain Layer"
        Entities[Entities]
        Repositories[Repository Interfaces]
        UseCases[Use Cases]
    end

    subgraph "Data Layer"
        RepoImpl[Repository Implementations]
        Services[Services]
        Models[Data Models/DTOs]
    end

    subgraph "External Services"
        Firebase[(Firebase)]
        FirebaseAuth[Firebase Auth]
        Firestore[Cloud Firestore]
        Storage[Firebase Storage]
        FCM[Firebase Cloud Messaging]
        CloudFunctions[Cloud Functions]
    end

    Screens --> Providers
    Providers --> UseCases
    UseCases --> Repositories
    Repositories --> RepoImpl
    RepoImpl --> Services
    Services --> Firebase
    
    Firebase --> FirebaseAuth
    Firebase --> Firestore
    Firebase --> Storage
    Firebase --> FCM
    Firebase --> CloudFunctions
```

---

## 7. SƠ ĐỒ DEPLOYMENT

```mermaid
flowchart TB
    subgraph "Client"
        Android[Android App]
        iOS[iOS App]
    end

    subgraph "Firebase Platform"
        Auth[Firebase Auth]
        DB[(Cloud Firestore)]
        Store[Firebase Storage]
        Messaging[Cloud Messaging]
        Functions[Cloud Functions]
    end

    subgraph "External APIs"
        OSM[OpenStreetMap]
        OSRM[OSRM Routing]
        GoogleMaps[Google Maps]
    end

    Android --> Auth
    iOS --> Auth
    Android --> DB
    iOS --> DB
    Android --> Store
    iOS --> Store
    Android --> Messaging
    iOS --> Messaging
    
    DB --> Functions
    Functions --> Messaging
    
    Android --> OSM
    iOS --> OSM
    Android --> OSRM
    iOS --> OSRM
    Android --> GoogleMaps
    iOS --> GoogleMaps
```

---

## 8. HƯỚNG DẪN SỬ DỤNG

### Xem sơ đồ Mermaid:

1. **VS Code**: Cài extension "Markdown Preview Mermaid Support"
2. **GitHub/GitLab**: Tự động render khi xem file .md
3. **Online Editor**: https://mermaid.live/
4. **Obsidian**: Hỗ trợ native Mermaid

### Export sang hình ảnh:

1. Truy cập https://mermaid.live/
2. Paste code Mermaid
3. Click "Download PNG" hoặc "Download SVG"
