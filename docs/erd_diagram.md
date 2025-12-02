# 📊 SƠ ĐỒ ERD - CƠ SỞ DỮ LIỆU FIRESTORE

## 1. Tổng quan Database

### 1.1 Công nghệ sử dụng
- **Database**: Cloud Firestore (NoSQL)
- **Storage**: Firebase Storage (ảnh)
- **Authentication**: Firebase Auth

### 1.2 Collections

| Collection | Mô tả | Số lượng documents ước tính |
|------------|-------|----------------------------|
| `users` | Thông tin người dùng | Hàng nghìn |
| `places` | Thông tin quán | Hàng trăm - nghìn |
| `reviews` | Đánh giá của người dùng | Hàng nghìn - chục nghìn |
| `favorites` | Danh sách yêu thích | Hàng nghìn |
| `reports` | Báo cáo vi phạm | Hàng trăm |
| `notifications` | Thông báo | Hàng nghìn |

---

## 2. Sơ đồ ERD (Entity Relationship Diagram)

```
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                              FIRESTORE DATABASE SCHEMA                                   │
└─────────────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────┐          ┌─────────────────────┐          ┌─────────────────────┐
│       USERS         │          │       PLACES        │          │      REVIEWS        │
├─────────────────────┤          ├─────────────────────┤          ├─────────────────────┤
│ PK id: string       │          │ PK id: string       │          │ PK id: string       │
│    name: string     │◄─────────│ FK ownerId: string  │◄─────────│ FK placeId: string  │
│    email: string    │  owns    │    name: string     │  has     │ FK userId: string   │
│    avatar?: string  │          │    address: string  │          │    rating: double   │
│    role: enum       │          │    latitude: double │          │    comment: string  │
│    fcmToken?: string│          │    longitude: double│          │    images: string[] │
│    createdAt: date  │          │    images: string[] │          │    createdAt: date  │
└─────────┬───────────┘          │    avgRating: double│          │    ownerReply?:str  │
          │                      │    reviewCount: int │          │    ownerReplyAt?:dt │
          │                      │    category: enum   │          └─────────┬───────────┘
          │                      │    description?: str│                    │
          │                      │    phone?: string   │                    │
          │                      │    openingHours?:map│                    │
          │                      │    isApproved: bool │                    │
          │                      │    createdAt: date  │                    │
          │                      └─────────────────────┘                    │
          │                                                                 │
          │  ┌─────────────────────┐          ┌─────────────────────┐      │
          │  │     FAVORITES       │          │      REPORTS        │      │
          │  ├─────────────────────┤          ├─────────────────────┤      │
          └──│ PK id: string       │          │ PK id: string       │◄─────┘
   favorites │ FK userId: string   │          │    type: enum       │  reports
             │    placeIds: string[]│          │ FK placeId: string  │
             └─────────────────────┘          │ FK reviewId?: string│
                                              │ FK userId: string   │
          ┌─────────────────────┐             │    userName: string │
          │    NOTIFICATIONS    │             │    placeName: string│
          ├─────────────────────┤             │    message: string  │
          │ PK id: string       │             │    isRead: bool     │
          │ FK userId: string   │             │    createdAt: date  │
          │    type: enum       │             └─────────────────────┘
          │    title: string    │
          │    body: string     │
          │ FK placeId?: string │
          │ FK reviewId?: string│
          │    isRead: bool     │
          │    createdAt: date  │
          └─────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                                    RELATIONSHIPS                                         │
├─────────────────────────────────────────────────────────────────────────────────────────┤
│  USERS (1) ──────────< PLACES (N)        : Một user có thể sở hữu nhiều quán            │
│  USERS (1) ──────────< REVIEWS (N)       : Một user có thể viết nhiều đánh giá          │
│  PLACES (1) ─────────< REVIEWS (N)       : Một quán có nhiều đánh giá                   │
│  USERS (1) ──────────< FAVORITES (1)     : Một user có một document favorites           │
│  USERS (1) ──────────< REPORTS (N)       : Một user có thể gửi nhiều báo cáo            │
│  PLACES (1) ─────────< REPORTS (N)       : Một quán có thể bị báo cáo nhiều lần         │
│  REVIEWS (1) ────────< REPORTS (N)       : Một review có thể bị báo cáo nhiều lần       │
│  USERS (1) ──────────< NOTIFICATIONS (N) : Một user nhận nhiều thông báo                │
└─────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## 3. Chi tiết từng Collection

### 3.1 Collection: `users`

**Path**: `/users/{userId}`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | ✓ | User ID (Firebase Auth UID) |
| `name` | string | ✓ | Họ tên người dùng |
| `email` | string | ✓ | Email đăng nhập |
| `avatar` | string | | URL ảnh đại diện (Firebase Storage) |
| `role` | string | ✓ | Vai trò: `user`, `owner`, `admin` |
| `fcmToken` | string | | Firebase Cloud Messaging token |
| `createdAt` | timestamp | ✓ | Ngày tạo tài khoản |

**Indexes**:
- `role` (ascending)
- `createdAt` (descending)
- `email` (ascending)

**Example Document**:
```json
{
  "id": "abc123xyz",
  "name": "Nguyễn Văn A",
  "email": "nguyenvana@gmail.com",
  "avatar": "https://storage.googleapis.com/...",
  "role": "owner",
  "fcmToken": "dGhpcyBpcyBhIHRva2Vu...",
  "createdAt": "2024-01-15T10:30:00Z"
}
```

---

### 3.2 Collection: `places`

**Path**: `/places/{placeId}`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | ✓ | Place ID (auto-generated) |
| `name` | string | ✓ | Tên quán |
| `address` | string | ✓ | Địa chỉ |
| `latitude` | double | ✓ | Vĩ độ |
| `longitude` | double | ✓ | Kinh độ |
| `images` | array<string> | | Danh sách URL ảnh |
| `ownerId` | string | ✓ | ID người tạo/chủ quán |
| `avgRating` | double | | Rating trung bình (0-5) |
| `reviewCount` | int | | Số lượng đánh giá |
| `category` | string | ✓ | Danh mục: `coffee`, `restaurant`, `bar`, `bakery`, `fastfood` |
| `description` | string | | Mô tả quán |
| `phone` | string | | Số điện thoại |
| `openingHours` | map | | Giờ mở cửa theo ngày |
| `isApproved` | boolean | ✓ | Trạng thái duyệt |
| `createdAt` | timestamp | ✓ | Ngày tạo |

**Indexes**:
- `isApproved` + `createdAt` (composite)
- `isApproved` + `category` (composite)
- `isApproved` + `avgRating` (composite)
- `ownerId` (ascending)

**Example Document**:
```json
{
  "id": "place123",
  "name": "The Coffee House",
  "address": "123 Nguyễn Huệ, Q.1, TP.HCM",
  "latitude": 10.7769,
  "longitude": 106.7009,
  "images": [
    "https://storage.googleapis.com/place123/img1.jpg",
    "https://storage.googleapis.com/place123/img2.jpg"
  ],
  "ownerId": "abc123xyz",
  "avgRating": 4.5,
  "reviewCount": 128,
  "category": "coffee",
  "description": "Quán cà phê yên tĩnh, phù hợp làm việc",
  "phone": "0901234567",
  "openingHours": {
    "monday": "07:00 - 22:00",
    "tuesday": "07:00 - 22:00",
    "sunday": "08:00 - 21:00"
  },
  "isApproved": true,
  "createdAt": "2024-01-20T08:00:00Z"
}
```

---

### 3.3 Collection: `reviews`

**Path**: `/reviews/{reviewId}`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | ✓ | Review ID (auto-generated) |
| `placeId` | string | ✓ | ID quán được đánh giá |
| `userId` | string | ✓ | ID người đánh giá |
| `rating` | double | ✓ | Số sao (1-5) |
| `comment` | string | ✓ | Nội dung đánh giá |
| `images` | array<string> | | Danh sách URL ảnh |
| `createdAt` | timestamp | ✓ | Ngày đánh giá |
| `ownerReply` | string | | Phản hồi từ chủ quán |
| `ownerReplyAt` | timestamp | | Ngày phản hồi |

**Indexes**:
- `placeId` + `createdAt` (composite, descending)
- `userId` + `createdAt` (composite, descending)
- `placeId` + `userId` (composite) - để check đã đánh giá chưa

**Example Document**:
```json
{
  "id": "review456",
  "placeId": "place123",
  "userId": "user789",
  "rating": 4.5,
  "comment": "Cà phê ngon, không gian đẹp, nhân viên thân thiện",
  "images": [
    "https://storage.googleapis.com/review456/img1.jpg"
  ],
  "createdAt": "2024-02-01T14:30:00Z",
  "ownerReply": "Cảm ơn bạn đã ghé thăm! Hẹn gặp lại bạn lần sau.",
  "ownerReplyAt": "2024-02-02T09:00:00Z"
}
```

---

### 3.4 Collection: `favorites`

**Path**: `/favorites/{odcumentId}`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | ✓ | Document ID |
| `userId` | string | ✓ | ID người dùng |
| `placeIds` | array<string> | | Danh sách ID quán yêu thích |

**Indexes**:
- `userId` (ascending)

**Example Document**:
```json
{
  "id": "fav_user789",
  "userId": "user789",
  "placeIds": ["place123", "place456", "place789"]
}
```

---

### 3.5 Collection: `reports`

**Path**: `/reports/{reportId}`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | ✓ | Report ID (auto-generated) |
| `type` | string | ✓ | Loại: `wrong_info`, `closed`, `spam`, `inappropriate`, `other` |
| `placeId` | string | ✓ | ID quán bị báo cáo |
| `reviewId` | string | | ID review bị báo cáo (nếu có) |
| `userId` | string | ✓ | ID người báo cáo |
| `userName` | string | ✓ | Tên người báo cáo |
| `placeName` | string | ✓ | Tên quán |
| `message` | string | ✓ | Nội dung báo cáo |
| `isRead` | boolean | ✓ | Trạng thái đã đọc |
| `createdAt` | timestamp | ✓ | Ngày báo cáo |

**Indexes**:
- `isRead` + `createdAt` (composite, descending)
- `placeId` (ascending)
- `type` (ascending)

**Example Document**:
```json
{
  "id": "report001",
  "type": "wrong_info",
  "placeId": "place123",
  "reviewId": null,
  "userId": "user456",
  "userName": "Trần Văn B",
  "placeName": "The Coffee House",
  "message": "Quán đã chuyển địa chỉ mới, thông tin cũ không còn chính xác",
  "isRead": false,
  "createdAt": "2024-02-15T16:00:00Z"
}
```

---

### 3.6 Collection: `notifications`

**Path**: `/notifications/{notificationId}`

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | ✓ | Notification ID (auto-generated) |
| `userId` | string | ✓ | ID người nhận |
| `type` | string | ✓ | Loại: `new_review`, `owner_reply`, `place_approved` |
| `title` | string | ✓ | Tiêu đề thông báo |
| `body` | string | ✓ | Nội dung thông báo |
| `placeId` | string | | ID quán liên quan |
| `reviewId` | string | | ID review liên quan |
| `isRead` | boolean | ✓ | Trạng thái đã đọc |
| `createdAt` | timestamp | ✓ | Ngày tạo |

**Indexes**:
- `userId` + `createdAt` (composite, descending)
- `userId` + `isRead` (composite)

**Example Document**:
```json
{
  "id": "notif001",
  "userId": "abc123xyz",
  "type": "new_review",
  "title": "⭐ Đánh giá mới cho The Coffee House",
  "body": "Nguyễn Văn A đã đánh giá 4.5 sao",
  "placeId": "place123",
  "reviewId": "review456",
  "isRead": false,
  "createdAt": "2024-02-01T14:30:00Z"
}
```

---

## 4. Enums

### 4.1 UserRole
```dart
enum UserRole {
  user,    // Người dùng thường
  owner,   // Chủ quán
  admin    // Quản trị viên
}
```

### 4.2 PlaceCategory
```dart
enum PlaceCategory {
  coffee,     // Cà phê
  restaurant, // Nhà hàng
  bar,        // Bar
  bakery,     // Tiệm bánh
  fastfood    // Đồ ăn nhanh
}
```

### 4.3 ReportType
```dart
enum ReportType {
  wrongInfo,     // Thông tin sai lệch
  closed,        // Quán đã đóng cửa
  spam,          // Spam/Quảng cáo
  inappropriate, // Nội dung không phù hợp
  other          // Khác
}
```

### 4.4 NotificationType
```dart
enum NotificationType {
  newReview,     // Có đánh giá mới
  ownerReply,    // Chủ quán phản hồi
  placeApproved  // Quán được duyệt
}
```

---

## 5. Firebase Storage Structure

```
gs://[project-id].appspot.com/
├── users/
│   └── {userId}/
│       └── avatar.jpg
├── places/
│   └── {placeId}/
│       ├── image_0.jpg
│       ├── image_1.jpg
│       └── ...
└── reviews/
    └── {reviewId}/
        ├── image_0.jpg
        └── ...
```

---

## 6. Security Rules (Tóm tắt)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users: read all, write own
    match /users/{userId} {
      allow read: if true;
      allow write: if request.auth.uid == userId;
    }
    
    // Places: read approved, write owner/admin
    match /places/{placeId} {
      allow read: if resource.data.isApproved == true 
                  || request.auth.uid == resource.data.ownerId
                  || isAdmin();
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.ownerId 
                            || isAdmin();
    }
    
    // Reviews: read all, write authenticated
    match /reviews/{reviewId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.userId 
                            || isAdmin();
    }
    
    // Favorites: read/write own
    match /favorites/{docId} {
      allow read, write: if request.auth.uid == resource.data.userId;
    }
    
    // Reports: create authenticated, read admin
    match /reports/{reportId} {
      allow create: if request.auth != null;
      allow read, update, delete: if isAdmin();
    }
    
    // Notifications: read/write own
    match /notifications/{notifId} {
      allow read, write: if request.auth.uid == resource.data.userId;
    }
    
    function isAdmin() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

---

## 7. PlantUML ERD Code

```plantuml
@startuml ERD_Firestore
!define TABLE(x) class x << (T,#FFAAAA) >>
!define PK(x) <b>x</b>
!define FK(x) <i>x</i>

skinparam class {
    BackgroundColor White
    BorderColor Black
    ArrowColor Black
}

TABLE(users) {
    PK(id): string
    name: string
    email: string
    avatar?: string
    role: enum
    fcmToken?: string
    createdAt: timestamp
}

TABLE(places) {
    PK(id): string
    FK(ownerId): string
    name: string
    address: string
    latitude: double
    longitude: double
    images: string[]
    avgRating: double
    reviewCount: int
    category: enum
    description?: string
    phone?: string
    openingHours?: map
    isApproved: boolean
    createdAt: timestamp
}

TABLE(reviews) {
    PK(id): string
    FK(placeId): string
    FK(userId): string
    rating: double
    comment: string
    images: string[]
    createdAt: timestamp
    ownerReply?: string
    ownerReplyAt?: timestamp
}

TABLE(favorites) {
    PK(id): string
    FK(userId): string
    placeIds: string[]
}

TABLE(reports) {
    PK(id): string
    type: enum
    FK(placeId): string
    FK(reviewId?): string
    FK(userId): string
    userName: string
    placeName: string
    message: string
    isRead: boolean
    createdAt: timestamp
}

TABLE(notifications) {
    PK(id): string
    FK(userId): string
    type: enum
    title: string
    body: string
    FK(placeId?): string
    FK(reviewId?): string
    isRead: boolean
    createdAt: timestamp
}

users "1" -- "0..*" places : owns
users "1" -- "0..*" reviews : writes
places "1" -- "0..*" reviews : has
users "1" -- "0..1" favorites : has
users "1" -- "0..*" reports : submits
places "1" -- "0..*" reports : receives
reviews "1" -- "0..*" reports : receives
users "1" -- "0..*" notifications : receives

@enduml
```
