# 📊 SƠ ĐỒ SEQUENCE - TẤT CẢ CHỨC NĂNG

> Ứng dụng Tìm kiếm Quán Cà phê/Nhà hàng

---

## PHẦN 1: XÁC THỰC (AUTHENTICATION)

### 1.1 Đăng ký tài khoản

```mermaid
sequenceDiagram
    actor User
    participant RegisterScreen
    participant AuthProvider
    participant AuthRepository
    participant FirebaseAuth
    participant Firestore

    User->>RegisterScreen: Nhập name, email, password
    User->>RegisterScreen: Nhấn Đăng ký
    RegisterScreen->>RegisterScreen: Validate input
    
    alt Validation failed
        RegisterScreen-->>User: Hiển thị lỗi validation
    else Validation passed
        RegisterScreen->>AuthProvider: signUp(email, password, name)
        AuthProvider->>AuthRepository: signUp(email, password, name)
        AuthRepository->>FirebaseAuth: createUserWithEmailAndPassword(email, password)
        
        alt Tạo thành công
            FirebaseAuth-->>AuthRepository: UserCredential
            AuthRepository->>Firestore: set(users/{uid}, userData)
            Note over Firestore: Lưu: id, name, email,<br/>role: user, createdAt
            Firestore-->>AuthRepository: Success
            AuthRepository-->>AuthProvider: UserEntity
            AuthProvider-->>RegisterScreen: Success
            RegisterScreen->>User: Navigate to MainScreen
        else Email đã tồn tại
            FirebaseAuth-->>AuthRepository: Error: email-already-in-use
            AuthRepository-->>AuthProvider: Error
            AuthProvider-->>RegisterScreen: Error message
            RegisterScreen->>User: Hiển thị: Email đã được sử dụng
        end
    end
```

### 1.2 Đăng nhập

```mermaid
sequenceDiagram
    actor User
    participant LoginScreen
    participant AuthProvider
    participant AuthRepository
    participant FirebaseAuth
    participant Firestore
    participant FCM

    User->>LoginScreen: Nhập email, password
    User->>LoginScreen: Nhấn Đăng nhập
    LoginScreen->>AuthProvider: signIn(email, password)
    AuthProvider->>AuthRepository: signIn(email, password)
    AuthRepository->>FirebaseAuth: signInWithEmailAndPassword(email, password)
    
    alt Thành công
        FirebaseAuth-->>AuthRepository: UserCredential
        AuthRepository->>Firestore: get(users/{uid})
        Firestore-->>AuthRepository: UserData
        AuthRepository->>FCM: getToken()
        FCM-->>AuthRepository: fcmToken
        AuthRepository->>Firestore: update(users/{uid}, {fcmToken})
        Firestore-->>AuthRepository: Success
        AuthRepository-->>AuthProvider: UserEntity
        AuthProvider-->>LoginScreen: Success
        LoginScreen->>User: Navigate to MainScreen
    else Sai thông tin
        FirebaseAuth-->>AuthRepository: Error
        AuthRepository-->>AuthProvider: Error
        AuthProvider-->>LoginScreen: Error message
        LoginScreen->>User: Hiển thị lỗi
    end
```

### 1.3 Đăng xuất

```mermaid
sequenceDiagram
    actor User
    participant ProfileScreen
    participant AuthProvider
    participant AuthRepository
    participant Firestore
    participant FirebaseAuth

    User->>ProfileScreen: Nhấn Đăng xuất
    ProfileScreen->>ProfileScreen: Hiển thị dialog xác nhận
    User->>ProfileScreen: Xác nhận
    ProfileScreen->>AuthProvider: signOut()
    AuthProvider->>AuthRepository: signOut()
    AuthRepository->>Firestore: update(users/{uid}, {fcmToken: null})
    Firestore-->>AuthRepository: Success
    AuthRepository->>FirebaseAuth: signOut()
    FirebaseAuth-->>AuthRepository: Success
    AuthRepository-->>AuthProvider: Success
    AuthProvider->>AuthProvider: Clear user state
    AuthProvider-->>ProfileScreen: Success
    ProfileScreen->>User: Navigate to LoginScreen
```

### 1.4 Quên mật khẩu

```mermaid
sequenceDiagram
    actor User
    participant ForgotPasswordScreen
    participant AuthProvider
    participant AuthRepository
    participant FirebaseAuth

    User->>ForgotPasswordScreen: Nhập email
    User->>ForgotPasswordScreen: Nhấn Gửi
    ForgotPasswordScreen->>AuthProvider: resetPassword(email)
    AuthProvider->>AuthRepository: resetPassword(email)
    AuthRepository->>FirebaseAuth: sendPasswordResetEmail(email)
    
    alt Email tồn tại
        FirebaseAuth-->>AuthRepository: Success
        AuthRepository-->>AuthProvider: Success
        AuthProvider-->>ForgotPasswordScreen: Success
        ForgotPasswordScreen->>User: Hiển thị: Đã gửi email reset
    else Email không tồn tại
        FirebaseAuth-->>AuthRepository: Error: user-not-found
        AuthRepository-->>AuthProvider: Error
        AuthProvider-->>ForgotPasswordScreen: Error
        ForgotPasswordScreen->>User: Hiển thị: Email không tồn tại
    end
```

---

## PHẦN 2: XEM & TÌM KIẾM

### 2.1 Xem danh sách quán

```mermaid
sequenceDiagram
    actor User
    participant HomeScreen
    participant PlacesProvider
    participant PlaceRepository
    participant Firestore

    User->>HomeScreen: Mở app / Tab Home
    HomeScreen->>PlacesProvider: loadPlaces()
    PlacesProvider->>PlaceRepository: getApprovedPlaces()
    PlaceRepository->>Firestore: query(places, where isApproved == true)
    Firestore-->>PlaceRepository: List<PlaceData>
    PlaceRepository->>PlaceRepository: Map to List<PlaceEntity>
    PlaceRepository-->>PlacesProvider: List<PlaceEntity>
    PlacesProvider->>PlacesProvider: Update state
    PlacesProvider-->>HomeScreen: Notify listeners
    HomeScreen->>User: Hiển thị danh sách quán
```

### 2.2 Tìm kiếm quán

```mermaid
sequenceDiagram
    actor User
    participant SearchScreen
    participant PlacesProvider
    participant PlaceRepository
    participant Firestore

    User->>SearchScreen: Nhập từ khóa "coffee"
    SearchScreen->>SearchScreen: Debounce 300ms
    SearchScreen->>PlacesProvider: searchPlaces("coffee")
    PlacesProvider->>PlaceRepository: searchPlaces("coffee")
    PlaceRepository->>Firestore: query(places, where name contains "coffee")
    Note over Firestore: Tìm trong name và address
    Firestore-->>PlaceRepository: List<PlaceData>
    PlaceRepository-->>PlacesProvider: List<PlaceEntity>
    PlacesProvider-->>SearchScreen: Search results
    SearchScreen->>User: Hiển thị kết quả tìm kiếm
```

### 2.3 Lọc quán theo danh mục và rating

```mermaid
sequenceDiagram
    actor User
    participant HomeScreen
    participant PlacesProvider
    participant PlaceRepository
    participant Firestore

    User->>HomeScreen: Chọn category "coffee"
    HomeScreen->>PlacesProvider: filterByCategory("coffee")
    PlacesProvider->>PlaceRepository: getPlacesByCategory("coffee")
    PlaceRepository->>Firestore: query(places, where category == "coffee", isApproved == true)
    Firestore-->>PlaceRepository: List<PlaceData>
    PlaceRepository-->>PlacesProvider: List<PlaceEntity>
    PlacesProvider-->>HomeScreen: Filtered results
    HomeScreen->>User: Hiển thị quán coffee

    User->>HomeScreen: Chọn rating >= 4
    HomeScreen->>PlacesProvider: filterByRating(4)
    PlacesProvider->>PlacesProvider: Filter local list where avgRating >= 4
    PlacesProvider-->>HomeScreen: Filtered results
    HomeScreen->>User: Hiển thị quán rating >= 4
```

### 2.4 Xem chi tiết quán

```mermaid
sequenceDiagram
    actor User
    participant HomeScreen
    participant PlaceDetailScreen
    participant PlaceProvider
    participant ReviewProvider
    participant PlaceRepository
    participant ReviewRepository
    participant Firestore

    User->>HomeScreen: Nhấn vào quán
    HomeScreen->>PlaceDetailScreen: Navigate(placeId)
    PlaceDetailScreen->>PlaceProvider: getPlaceById(placeId)
    PlaceProvider->>PlaceRepository: getPlaceById(placeId)
    PlaceRepository->>Firestore: get(places/{placeId})
    Firestore-->>PlaceRepository: PlaceData
    PlaceRepository-->>PlaceProvider: PlaceEntity
    PlaceProvider-->>PlaceDetailScreen: Place data
    
    par Load reviews
        PlaceDetailScreen->>ReviewProvider: loadReviews(placeId)
        ReviewProvider->>ReviewRepository: getReviewsByPlace(placeId)
        ReviewRepository->>Firestore: query(reviews, where placeId == placeId)
        Firestore-->>ReviewRepository: List<ReviewData>
        ReviewRepository-->>ReviewProvider: List<ReviewEntity>
        ReviewProvider-->>PlaceDetailScreen: Reviews data
    end
    
    PlaceDetailScreen->>User: Hiển thị chi tiết quán + reviews
```

---

## PHẦN 3: BẢN ĐỒ & VỊ TRÍ

### 3.1 Xem bản đồ

```mermaid
sequenceDiagram
    actor User
    participant MapScreen
    participant LocationService
    participant PlacesProvider
    participant PlaceRepository
    participant Firestore

    User->>MapScreen: Mở tab Bản đồ
    MapScreen->>LocationService: checkPermission()
    
    alt Có quyền
        LocationService-->>MapScreen: Permission granted
        MapScreen->>LocationService: getCurrentLocation()
        LocationService-->>MapScreen: Position(lat, lng)
    else Không có quyền
        LocationService-->>MapScreen: Permission denied
        MapScreen->>LocationService: requestPermission()
        LocationService-->>MapScreen: Permission result
    end
    
    MapScreen->>PlacesProvider: loadPlaces()
    PlacesProvider->>PlaceRepository: getApprovedPlaces()
    PlaceRepository->>Firestore: query(places, isApproved == true)
    Firestore-->>PlaceRepository: List<PlaceData>
    PlaceRepository-->>PlacesProvider: List<PlaceEntity>
    PlacesProvider-->>MapScreen: Places data
    
    MapScreen->>MapScreen: Create markers for each place
    MapScreen->>User: Hiển thị bản đồ với markers
```

### 3.2 Xem quán gần đây

```mermaid
sequenceDiagram
    actor User
    participant NearbyScreen
    participant LocationService
    participant PlacesProvider
    participant PlaceRepository
    participant Firestore

    User->>NearbyScreen: Mở Quán gần đây
    NearbyScreen->>LocationService: getCurrentLocation()
    LocationService-->>NearbyScreen: Position(lat, lng)
    
    NearbyScreen->>PlacesProvider: loadPlaces()
    PlacesProvider->>PlaceRepository: getApprovedPlaces()
    PlaceRepository->>Firestore: query(places, isApproved == true)
    Firestore-->>PlaceRepository: List<PlaceData>
    PlaceRepository-->>PlacesProvider: List<PlaceEntity>
    PlacesProvider-->>NearbyScreen: Places data
    
    loop For each place
        NearbyScreen->>LocationService: calculateDistance(userLat, userLng, placeLat, placeLng)
        LocationService-->>NearbyScreen: distance in km
    end
    
    NearbyScreen->>NearbyScreen: Sort by distance ascending
    NearbyScreen->>User: Hiển thị danh sách theo khoảng cách
```

### 3.3 Xem chỉ đường

```mermaid
sequenceDiagram
    actor User
    participant PlaceDetailScreen
    participant DirectionsScreen
    participant LocationService
    participant OSRM_API

    User->>PlaceDetailScreen: Nhấn Chỉ đường
    PlaceDetailScreen->>LocationService: getCurrentLocation()
    LocationService-->>PlaceDetailScreen: Position(userLat, userLng)
    PlaceDetailScreen->>DirectionsScreen: Navigate(userPos, placePos)
    
    DirectionsScreen->>OSRM_API: GET /route/v1/driving/{userLng},{userLat};{placeLng},{placeLat}
    
    alt API Success
        OSRM_API-->>DirectionsScreen: Route data (geometry, distance, duration)
        DirectionsScreen->>DirectionsScreen: Decode polyline
        DirectionsScreen->>User: Hiển thị route trên bản đồ
    else API Error
        OSRM_API-->>DirectionsScreen: Error
        DirectionsScreen->>User: Hiển thị lỗi + nút mở Google Maps
    end
    
    opt User nhấn Mở Google Maps
        User->>DirectionsScreen: Nhấn nút
        DirectionsScreen->>DirectionsScreen: Launch Google Maps URL
    end
```

---

## PHẦN 4: ĐÁNH GIÁ

### 4.1 Viết đánh giá mới

```mermaid
sequenceDiagram
    actor User
    participant PlaceDetailScreen
    participant WriteReviewScreen
    participant ReviewProvider
    participant ReviewRepository
    participant Storage
    participant Firestore
    participant CloudFunction

    User->>PlaceDetailScreen: Nhấn Viết đánh giá
    PlaceDetailScreen->>PlaceDetailScreen: Check isLoggedIn
    
    alt Chưa đăng nhập
        PlaceDetailScreen->>User: Navigate to LoginScreen
    else Đã đăng nhập
        PlaceDetailScreen->>WriteReviewScreen: Navigate(placeId)
        User->>WriteReviewScreen: Chọn rating, nhập comment
        User->>WriteReviewScreen: Chọn ảnh (optional)
        User->>WriteReviewScreen: Nhấn Gửi
        
        WriteReviewScreen->>ReviewProvider: createReview(review)
        
        opt Có ảnh
            ReviewProvider->>Storage: uploadImages(files)
            Storage-->>ReviewProvider: List<imageUrls>
        end
        
        ReviewProvider->>ReviewRepository: createReview(review)
        ReviewRepository->>Firestore: add(reviews, reviewData)
        Firestore-->>ReviewRepository: reviewId
        
        ReviewRepository->>Firestore: update(places/{placeId}, {avgRating, reviewCount})
        Firestore-->>ReviewRepository: Success
        
        Note over Firestore,CloudFunction: Firestore Trigger: onNewReview
        Firestore->>CloudFunction: Trigger onCreate
        CloudFunction->>CloudFunction: Get owner FCM token
        CloudFunction->>CloudFunction: Send push notification to owner
        CloudFunction->>Firestore: add(notifications, notifData)
        
        ReviewRepository-->>ReviewProvider: Success
        ReviewProvider-->>WriteReviewScreen: Success
        WriteReviewScreen->>User: Hiển thị thành công, quay về
    end
```

### 4.2 Sửa đánh giá

```mermaid
sequenceDiagram
    actor User
    participant PlaceDetailScreen
    participant WriteReviewScreen
    participant ReviewProvider
    participant ReviewRepository
    participant Storage
    participant Firestore

    User->>PlaceDetailScreen: Nhấn Sửa đánh giá
    PlaceDetailScreen->>WriteReviewScreen: Navigate(placeId, existingReview)
    WriteReviewScreen->>WriteReviewScreen: Load existing review data
    WriteReviewScreen->>User: Hiển thị form với dữ liệu cũ
    
    User->>WriteReviewScreen: Chỉnh sửa rating/comment/ảnh
    User->>WriteReviewScreen: Nhấn Cập nhật
    
    WriteReviewScreen->>ReviewProvider: updateReview(review)
    
    opt Có ảnh mới
        ReviewProvider->>Storage: uploadImages(newFiles)
        Storage-->>ReviewProvider: List<newImageUrls>
    end
    
    opt Xóa ảnh cũ
        ReviewProvider->>Storage: deleteImages(oldUrls)
        Storage-->>ReviewProvider: Success
    end
    
    ReviewProvider->>ReviewRepository: updateReview(review)
    ReviewRepository->>Firestore: update(reviews/{reviewId}, reviewData)
    Firestore-->>ReviewRepository: Success
    
    ReviewRepository->>ReviewRepository: Recalculate avgRating
    ReviewRepository->>Firestore: update(places/{placeId}, {avgRating})
    
    ReviewRepository-->>ReviewProvider: Success
    ReviewProvider-->>WriteReviewScreen: Success
    WriteReviewScreen->>User: Hiển thị thành công
```

### 4.3 Xóa đánh giá

```mermaid
sequenceDiagram
    actor User
    participant PlaceDetailScreen
    participant ReviewProvider
    participant ReviewRepository
    participant Storage
    participant Firestore

    User->>PlaceDetailScreen: Nhấn Xóa đánh giá
    PlaceDetailScreen->>PlaceDetailScreen: Hiển thị dialog xác nhận
    User->>PlaceDetailScreen: Xác nhận xóa
    
    PlaceDetailScreen->>ReviewProvider: deleteReview(reviewId)
    ReviewProvider->>ReviewRepository: deleteReview(reviewId)
    
    ReviewRepository->>Firestore: get(reviews/{reviewId})
    Firestore-->>ReviewRepository: ReviewData (with images)
    
    opt Review có ảnh
        ReviewRepository->>Storage: deleteImages(imageUrls)
        Storage-->>ReviewRepository: Success
    end
    
    ReviewRepository->>Firestore: delete(reviews/{reviewId})
    Firestore-->>ReviewRepository: Success
    
    ReviewRepository->>ReviewRepository: Recalculate avgRating
    ReviewRepository->>Firestore: update(places/{placeId}, {avgRating, reviewCount})
    
    ReviewRepository-->>ReviewProvider: Success
    ReviewProvider-->>PlaceDetailScreen: Success
    PlaceDetailScreen->>PlaceDetailScreen: Refresh reviews list
    PlaceDetailScreen->>User: Hiển thị: Đã xóa đánh giá
```

### 4.4 Owner phản hồi đánh giá

```mermaid
sequenceDiagram
    actor Owner
    participant PlaceDetailScreen
    participant ReviewProvider
    participant ReviewRepository
    participant Firestore
    participant CloudFunction
    actor Reviewer

    Owner->>PlaceDetailScreen: Nhấn Phản hồi trên review
    PlaceDetailScreen->>PlaceDetailScreen: Hiển thị dialog nhập reply
    Owner->>PlaceDetailScreen: Nhập nội dung phản hồi
    Owner->>PlaceDetailScreen: Nhấn Gửi
    
    PlaceDetailScreen->>ReviewProvider: addOwnerReply(reviewId, reply)
    ReviewProvider->>ReviewRepository: addOwnerReply(reviewId, reply)
    ReviewRepository->>Firestore: update(reviews/{reviewId}, {ownerReply, ownerReplyAt})
    
    Note over Firestore,CloudFunction: Firestore Trigger: onOwnerReply
    Firestore->>CloudFunction: Trigger onUpdate
    CloudFunction->>CloudFunction: Check if ownerReply was added
    CloudFunction->>CloudFunction: Get reviewer FCM token
    CloudFunction->>Reviewer: Send push notification
    CloudFunction->>Firestore: add(notifications, notifData)
    
    Firestore-->>ReviewRepository: Success
    ReviewRepository-->>ReviewProvider: Success
    ReviewProvider-->>PlaceDetailScreen: Success
    PlaceDetailScreen->>PlaceDetailScreen: Refresh review
    PlaceDetailScreen->>Owner: Hiển thị reply dưới review
```

---

## PHẦN 5: YÊU THÍCH

### 5.1 Thêm/Xóa yêu thích

```mermaid
sequenceDiagram
    actor User
    participant PlaceDetailScreen
    participant FavoritesProvider
    participant FavoriteRepository
    participant Firestore

    User->>PlaceDetailScreen: Nhấn nút Yêu thích
    PlaceDetailScreen->>FavoritesProvider: toggleFavorite(placeId)
    FavoritesProvider->>FavoriteRepository: isFavorite(userId, placeId)
    FavoriteRepository->>Firestore: get(favorites/{docId})
    Firestore-->>FavoriteRepository: FavoriteData
    
    alt Đã yêu thích
        FavoriteRepository-->>FavoritesProvider: true
        FavoritesProvider->>FavoriteRepository: removeFavorite(userId, placeId)
        FavoriteRepository->>Firestore: update(favorites/{docId}, arrayRemove(placeId))
        Firestore-->>FavoriteRepository: Success
        FavoriteRepository-->>FavoritesProvider: Success
        FavoritesProvider-->>PlaceDetailScreen: isFavorite = false
        PlaceDetailScreen->>User: Icon heart outline + "Đã xóa khỏi yêu thích"
    else Chưa yêu thích
        FavoriteRepository-->>FavoritesProvider: false
        FavoritesProvider->>FavoriteRepository: addFavorite(userId, placeId)
        FavoriteRepository->>Firestore: update(favorites/{docId}, arrayUnion(placeId))
        Firestore-->>FavoriteRepository: Success
        FavoriteRepository-->>FavoritesProvider: Success
        FavoritesProvider-->>PlaceDetailScreen: isFavorite = true
        PlaceDetailScreen->>User: Icon heart filled + "Đã thêm vào yêu thích"
    end
```

### 5.2 Xem danh sách yêu thích

```mermaid
sequenceDiagram
    actor User
    participant FavoritesScreen
    participant FavoritesProvider
    participant FavoriteRepository
    participant PlaceRepository
    participant Firestore

    User->>FavoritesScreen: Mở tab Yêu thích
    FavoritesScreen->>FavoritesProvider: loadFavorites()
    FavoritesProvider->>FavoriteRepository: getFavorites(userId)
    FavoriteRepository->>Firestore: get(favorites where userId == currentUser)
    Firestore-->>FavoriteRepository: FavoriteData {placeIds: [...]}
    FavoriteRepository-->>FavoritesProvider: List<placeIds>
    
    alt Có favorites
        FavoritesProvider->>PlaceRepository: getPlacesByIds(placeIds)
        PlaceRepository->>Firestore: query(places, where id in placeIds)
        Firestore-->>PlaceRepository: List<PlaceData>
        PlaceRepository-->>FavoritesProvider: List<PlaceEntity>
        FavoritesProvider-->>FavoritesScreen: Favorite places
        FavoritesScreen->>User: Hiển thị danh sách quán yêu thích
    else Không có favorites
        FavoritesProvider-->>FavoritesScreen: Empty list
        FavoritesScreen->>User: Hiển thị: Chưa có quán yêu thích
    end
```

---

## PHẦN 6: BÁO CÁO VI PHẠM

### 6.1 Báo cáo quán/đánh giá

```mermaid
sequenceDiagram
    actor User
    participant PlaceDetailScreen
    participant ReportScreen
    participant ReportProvider
    participant ReportRepository
    participant Firestore

    User->>PlaceDetailScreen: Nhấn Báo cáo
    PlaceDetailScreen->>ReportScreen: Navigate(placeId, reviewId?)
    ReportScreen->>User: Hiển thị form báo cáo
    
    User->>ReportScreen: Chọn loại vi phạm
    User->>ReportScreen: Nhập mô tả (optional)
    User->>ReportScreen: Nhấn Gửi
    
    ReportScreen->>ReportProvider: createReport(report)
    ReportProvider->>ReportRepository: createReport(report)
    
    Note over ReportRepository: Tạo report object:<br/>type, placeId, reviewId?,<br/>userId, userName, placeName,<br/>message, isRead: false
    
    ReportRepository->>Firestore: add(reports, reportData)
    Firestore-->>ReportRepository: reportId
    ReportRepository-->>ReportProvider: Success
    ReportProvider-->>ReportScreen: Success
    ReportScreen->>User: Hiển thị: Đã gửi báo cáo. Cảm ơn bạn!
    ReportScreen->>PlaceDetailScreen: Navigate back
```

---

## PHẦN 7: THÔNG BÁO

### 7.1 Xem và xử lý thông báo

```mermaid
sequenceDiagram
    actor User
    participant NotificationsScreen
    participant NotificationProvider
    participant NotificationRepository
    participant Firestore
    participant PlaceDetailScreen

    User->>NotificationsScreen: Mở màn hình Thông báo
    NotificationsScreen->>NotificationProvider: loadNotifications()
    NotificationProvider->>NotificationRepository: getNotifications(userId)
    NotificationRepository->>Firestore: query(notifications, where userId == currentUser, orderBy createdAt desc)
    Firestore-->>NotificationRepository: List<NotificationData>
    NotificationRepository-->>NotificationProvider: List<NotificationEntity>
    NotificationProvider-->>NotificationsScreen: Notifications
    NotificationsScreen->>User: Hiển thị danh sách thông báo
    
    User->>NotificationsScreen: Nhấn vào thông báo
    NotificationsScreen->>NotificationProvider: markAsRead(notifId)
    NotificationProvider->>NotificationRepository: markAsRead(notifId)
    NotificationRepository->>Firestore: update(notifications/{notifId}, {isRead: true})
    Firestore-->>NotificationRepository: Success
    
    NotificationsScreen->>PlaceDetailScreen: Navigate(placeId)
    PlaceDetailScreen->>User: Hiển thị chi tiết quán
```

### 7.2 Nhận Push Notification (Firebase Function)

```mermaid
sequenceDiagram
    participant Firestore
    participant CloudFunction
    participant FCM
    actor Owner/Reviewer

    Note over Firestore: Event: New review created
    Firestore->>CloudFunction: Trigger: onNewReview
    CloudFunction->>Firestore: get(places/{placeId})
    Firestore-->>CloudFunction: PlaceData (ownerId)
    CloudFunction->>Firestore: get(users/{ownerId})
    Firestore-->>CloudFunction: UserData (fcmToken)
    
    alt Owner có FCM token
        CloudFunction->>FCM: send(message to fcmToken)
        Note over FCM: title: "⭐ Đánh giá mới"<br/>body: "{userName} đã đánh giá {rating} sao"
        FCM->>Owner/Reviewer: Push notification
        CloudFunction->>Firestore: add(notifications, notifData)
    else Không có token
        CloudFunction->>CloudFunction: Log: Owner has no FCM token
    end
```

---

## PHẦN 8: QUẢN LÝ QUÁN (USER/OWNER)

### 8.1 Thêm quán mới

```mermaid
sequenceDiagram
    actor User
    participant AddEditPlaceScreen
    participant LocationPickerScreen
    participant PlaceProvider
    participant PlaceRepository
    participant Storage
    participant Firestore

    User->>AddEditPlaceScreen: Mở màn hình thêm quán
    User->>AddEditPlaceScreen: Nhập thông tin quán
    User->>AddEditPlaceScreen: Nhấn Chọn vị trí
    AddEditPlaceScreen->>LocationPickerScreen: Navigate
    
    User->>LocationPickerScreen: Chọn vị trí trên bản đồ
    User->>LocationPickerScreen: Nhấn Xác nhận
    LocationPickerScreen-->>AddEditPlaceScreen: Position(lat, lng)
    
    User->>AddEditPlaceScreen: Chọn ảnh (optional)
    User->>AddEditPlaceScreen: Nhấn Lưu
    
    AddEditPlaceScreen->>PlaceProvider: createPlace(place)
    
    opt Có ảnh
        PlaceProvider->>Storage: uploadImages(files, path: places/{placeId})
        Storage-->>PlaceProvider: List<imageUrls>
    end
    
    PlaceProvider->>PlaceRepository: createPlace(place)
    
    Note over PlaceRepository: Set isApproved = false<br/>Set ownerId = currentUser.id
    
    PlaceRepository->>Firestore: add(places, placeData)
    Firestore-->>PlaceRepository: placeId
    PlaceRepository-->>PlaceProvider: Success
    PlaceProvider-->>AddEditPlaceScreen: Success
    AddEditPlaceScreen->>User: Hiển thị: Quán đã gửi, chờ admin duyệt
```

### 8.2 Sửa thông tin quán

```mermaid
sequenceDiagram
    actor Owner
    participant PlaceDetailScreen
    participant AddEditPlaceScreen
    participant PlaceProvider
    participant PlaceRepository
    participant Storage
    participant Firestore

    Owner->>PlaceDetailScreen: Nhấn Sửa quán
    PlaceDetailScreen->>AddEditPlaceScreen: Navigate(existingPlace)
    AddEditPlaceScreen->>AddEditPlaceScreen: Load existing place data
    AddEditPlaceScreen->>Owner: Hiển thị form với dữ liệu cũ
    
    Owner->>AddEditPlaceScreen: Chỉnh sửa thông tin
    Owner->>AddEditPlaceScreen: Nhấn Cập nhật
    
    AddEditPlaceScreen->>PlaceProvider: updatePlace(place)
    
    opt Có ảnh mới
        PlaceProvider->>Storage: uploadImages(newFiles)
        Storage-->>PlaceProvider: List<newImageUrls>
    end
    
    opt Xóa ảnh cũ
        PlaceProvider->>Storage: deleteImages(removedUrls)
        Storage-->>PlaceProvider: Success
    end
    
    PlaceProvider->>PlaceRepository: updatePlace(place)
    PlaceRepository->>Firestore: update(places/{placeId}, placeData)
    Firestore-->>PlaceRepository: Success
    PlaceRepository-->>PlaceProvider: Success
    PlaceProvider-->>AddEditPlaceScreen: Success
    AddEditPlaceScreen->>Owner: Hiển thị: Cập nhật thành công
```

---

## PHẦN 9: QUẢN TRỊ ADMIN

### 9.1 Xem Dashboard

```mermaid
sequenceDiagram
    actor Admin
    participant AdminDashboardScreen
    participant AdminProvider
    participant Firestore

    Admin->>AdminDashboardScreen: Mở Admin Dashboard
    AdminDashboardScreen->>AdminProvider: loadStatistics()
    
    par Load all stats
        AdminProvider->>Firestore: count(places)
        Firestore-->>AdminProvider: totalPlaces
        AdminProvider->>Firestore: count(places where isApproved == false)
        Firestore-->>AdminProvider: pendingPlaces
        AdminProvider->>Firestore: count(users)
        Firestore-->>AdminProvider: totalUsers
        AdminProvider->>Firestore: count(reviews)
        Firestore-->>AdminProvider: totalReviews
        AdminProvider->>Firestore: count(reports where isRead == false)
        Firestore-->>AdminProvider: pendingReports
    end
    
    AdminProvider-->>AdminDashboardScreen: Statistics data
    AdminDashboardScreen->>Admin: Hiển thị dashboard với stats
```

### 9.2 Duyệt quán

```mermaid
sequenceDiagram
    actor Admin
    participant AdminPlacesScreen
    participant PlaceProvider
    participant PlaceRepository
    participant Firestore
    participant CloudFunction
    actor Owner

    Admin->>AdminPlacesScreen: Mở Quản lý quán > Tab Chờ duyệt
    AdminPlacesScreen->>PlaceProvider: loadPendingPlaces()
    PlaceProvider->>PlaceRepository: getPendingPlaces()
    PlaceRepository->>Firestore: query(places, where isApproved == false)
    Firestore-->>PlaceRepository: List<PlaceData>
    PlaceRepository-->>PlaceProvider: List<PlaceEntity>
    PlaceProvider-->>AdminPlacesScreen: Pending places
    AdminPlacesScreen->>Admin: Hiển thị danh sách chờ duyệt
    
    Admin->>AdminPlacesScreen: Chọn quán > Nhấn Duyệt
    AdminPlacesScreen->>PlaceProvider: approvePlace(placeId)
    PlaceProvider->>PlaceRepository: approvePlace(placeId)
    PlaceRepository->>Firestore: update(places/{placeId}, {isApproved: true})
    
    Note over Firestore,CloudFunction: Firestore Trigger: onPlaceApproved
    Firestore->>CloudFunction: Trigger onUpdate
    CloudFunction->>CloudFunction: Check if isApproved changed to true
    CloudFunction->>Firestore: get(users/{ownerId})
    Firestore-->>CloudFunction: UserData (fcmToken)
    CloudFunction->>Owner: Push notification: "Quán đã được duyệt!"
    CloudFunction->>Firestore: add(notifications, notifData)
    
    Firestore-->>PlaceRepository: Success
    PlaceRepository-->>PlaceProvider: Success
    PlaceProvider-->>AdminPlacesScreen: Success
    AdminPlacesScreen->>Admin: Hiển thị: Đã duyệt quán
```

### 9.3 Từ chối/Xóa quán

```mermaid
sequenceDiagram
    actor Admin
    participant AdminPlacesScreen
    participant PlaceProvider
    participant PlaceRepository
    participant Storage
    participant Firestore

    Admin->>AdminPlacesScreen: Chọn quán > Nhấn Từ chối/Xóa
    AdminPlacesScreen->>AdminPlacesScreen: Hiển thị dialog xác nhận
    Admin->>AdminPlacesScreen: Xác nhận
    
    AdminPlacesScreen->>PlaceProvider: deletePlace(placeId)
    PlaceProvider->>PlaceRepository: deletePlace(placeId)
    
    PlaceRepository->>Firestore: get(places/{placeId})
    Firestore-->>PlaceRepository: PlaceData (with images)
    
    opt Place có ảnh
        PlaceRepository->>Storage: deleteImages(imageUrls)
        Storage-->>PlaceRepository: Success
    end
    
    PlaceRepository->>Firestore: delete(places/{placeId})
    Firestore-->>PlaceRepository: Success
    
    PlaceRepository->>Firestore: query(reviews, where placeId == placeId)
    Firestore-->>PlaceRepository: List<ReviewData>
    
    loop Delete related reviews
        PlaceRepository->>Firestore: delete(reviews/{reviewId})
    end
    
    PlaceRepository-->>PlaceProvider: Success
    PlaceProvider-->>AdminPlacesScreen: Success
    AdminPlacesScreen->>Admin: Hiển thị: Đã xóa quán
```

### 9.4 Quản lý người dùng

```mermaid
sequenceDiagram
    actor Admin
    participant AdminUsersScreen
    participant UserProvider
    participant UserRepository
    participant Firestore

    Admin->>AdminUsersScreen: Mở Quản lý người dùng
    AdminUsersScreen->>UserProvider: loadAllUsers()
    UserProvider->>UserRepository: getAllUsers()
    UserRepository->>Firestore: query(users)
    Firestore-->>UserRepository: List<UserData>
    UserRepository-->>UserProvider: List<UserEntity>
    UserProvider-->>AdminUsersScreen: Users list
    AdminUsersScreen->>Admin: Hiển thị danh sách users
    
    Admin->>AdminUsersScreen: Chọn user > Đổi role
    AdminUsersScreen->>AdminUsersScreen: Hiển thị dialog chọn role
    Admin->>AdminUsersScreen: Chọn role mới (owner)
    
    AdminUsersScreen->>UserProvider: updateUserRole(userId, "owner")
    UserProvider->>UserRepository: updateUserRole(userId, "owner")
    UserRepository->>Firestore: update(users/{userId}, {role: "owner"})
    Firestore-->>UserRepository: Success
    UserRepository-->>UserProvider: Success
    UserProvider-->>AdminUsersScreen: Success
    AdminUsersScreen->>Admin: Hiển thị: Đã cập nhật role
```

### 9.5 Quản lý báo cáo

```mermaid
sequenceDiagram
    actor Admin
    participant AdminReportsScreen
    participant ReportProvider
    participant ReportRepository
    participant Firestore

    Admin->>AdminReportsScreen: Mở Quản lý báo cáo
    AdminReportsScreen->>ReportProvider: loadReports()
    ReportProvider->>ReportRepository: getAllReports()
    ReportRepository->>Firestore: query(reports, orderBy createdAt desc)
    Firestore-->>ReportRepository: List<ReportData>
    ReportRepository-->>ReportProvider: List<ReportEntity>
    ReportProvider-->>AdminReportsScreen: Reports list
    AdminReportsScreen->>Admin: Hiển thị danh sách báo cáo
    
    Admin->>AdminReportsScreen: Chọn report > Đánh dấu đã đọc
    AdminReportsScreen->>ReportProvider: markAsRead(reportId)
    ReportProvider->>ReportRepository: markAsRead(reportId)
    ReportRepository->>Firestore: update(reports/{reportId}, {isRead: true})
    Firestore-->>ReportRepository: Success
    ReportRepository-->>ReportProvider: Success
    ReportProvider-->>AdminReportsScreen: Success
    AdminReportsScreen->>Admin: Cập nhật UI (report đã đọc)
```

---

## PHẦN 10: HỒ SƠ & CÀI ĐẶT

### 10.1 Chỉnh sửa hồ sơ

```mermaid
sequenceDiagram
    actor User
    participant EditProfileScreen
    participant UserProvider
    participant UserRepository
    participant Storage
    participant Firestore

    User->>EditProfileScreen: Mở Chỉnh sửa hồ sơ
    EditProfileScreen->>EditProfileScreen: Load current user data
    EditProfileScreen->>User: Hiển thị form với dữ liệu hiện tại
    
    User->>EditProfileScreen: Thay đổi avatar
    EditProfileScreen->>EditProfileScreen: Pick image from gallery/camera
    
    User->>EditProfileScreen: Thay đổi tên
    User->>EditProfileScreen: Nhấn Lưu
    
    EditProfileScreen->>UserProvider: updateProfile(name, avatarFile?)
    
    opt Có avatar mới
        UserProvider->>Storage: uploadImage(file, path: users/{userId}/avatar)
        Storage-->>UserProvider: avatarUrl
        
        opt Có avatar cũ
            UserProvider->>Storage: deleteImage(oldAvatarUrl)
            Storage-->>UserProvider: Success
        end
    end
    
    UserProvider->>UserRepository: updateUser(userData)
    UserRepository->>Firestore: update(users/{userId}, {name, avatar?})
    Firestore-->>UserRepository: Success
    UserRepository-->>UserProvider: Success
    UserProvider->>UserProvider: Update local user state
    UserProvider-->>EditProfileScreen: Success
    EditProfileScreen->>User: Hiển thị: Cập nhật thành công
```

### 10.2 Cài đặt thông báo

```mermaid
sequenceDiagram
    actor User
    participant SettingsScreen
    participant NotificationService
    participant UserRepository
    participant Firestore
    participant FCM

    User->>SettingsScreen: Toggle Bật thông báo
    
    alt Bật thông báo
        SettingsScreen->>NotificationService: requestPermission()
        NotificationService-->>SettingsScreen: Permission result
        
        alt Permission granted
            SettingsScreen->>NotificationService: getToken()
            NotificationService->>FCM: getToken()
            FCM-->>NotificationService: fcmToken
            NotificationService-->>SettingsScreen: fcmToken
            
            SettingsScreen->>UserRepository: updateFcmToken(userId, fcmToken)
            UserRepository->>Firestore: update(users/{userId}, {fcmToken})
            Firestore-->>UserRepository: Success
            UserRepository-->>SettingsScreen: Success
            SettingsScreen->>User: Hiển thị: Đã bật thông báo
        else Permission denied
            SettingsScreen->>User: Hiển thị: Cần cấp quyền trong Settings
        end
    else Tắt thông báo
        SettingsScreen->>UserRepository: updateFcmToken(userId, null)
        UserRepository->>Firestore: update(users/{userId}, {fcmToken: null})
        Firestore-->>UserRepository: Success
        UserRepository-->>SettingsScreen: Success
        SettingsScreen->>User: Hiển thị: Đã tắt thông báo
    end
```

---

## TỔNG KẾT

| STT | Sequence Diagram | Actors | Số bước |
|-----|------------------|--------|---------|
| 1 | Đăng ký | User, Firebase | 8 |
| 2 | Đăng nhập | User, Firebase, FCM | 10 |
| 3 | Đăng xuất | User, Firebase | 7 |
| 4 | Quên mật khẩu | User, Firebase | 5 |
| 5 | Xem danh sách quán | User, Firestore | 5 |
| 6 | Tìm kiếm quán | User, Firestore | 5 |
| 7 | Lọc quán | User, Firestore | 6 |
| 8 | Xem chi tiết quán | User, Firestore | 8 |
| 9 | Xem bản đồ | User, Location, Firestore | 8 |
| 10 | Xem quán gần đây | User, Location, Firestore | 7 |
| 11 | Xem chỉ đường | User, Location, OSRM | 6 |
| 12 | Viết đánh giá | User, Storage, Firestore, FCM | 12 |
| 13 | Sửa đánh giá | User, Storage, Firestore | 9 |
| 14 | Xóa đánh giá | User, Storage, Firestore | 8 |
| 15 | Owner phản hồi | Owner, Firestore, FCM | 8 |
| 16 | Thêm/Xóa yêu thích | User, Firestore | 6 |
| 17 | Xem yêu thích | User, Firestore | 6 |
| 18 | Báo cáo vi phạm | User, Firestore | 5 |
| 19 | Xem thông báo | User, Firestore | 6 |
| 20 | Push Notification | Firestore, FCM | 5 |
| 21 | Thêm quán mới | User, Storage, Firestore | 9 |
| 22 | Sửa quán | Owner, Storage, Firestore | 8 |
| 23 | Dashboard Admin | Admin, Firestore | 5 |
| 24 | Duyệt quán | Admin, Firestore, FCM | 10 |
| 25 | Xóa quán | Admin, Storage, Firestore | 8 |
| 26 | Quản lý users | Admin, Firestore | 7 |
| 27 | Quản lý báo cáo | Admin, Firestore | 6 |
| 28 | Chỉnh sửa hồ sơ | User, Storage, Firestore | 8 |
| 29 | Cài đặt thông báo | User, FCM, Firestore | 7 |
