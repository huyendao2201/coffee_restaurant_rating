# Firebase Cloud Functions - Push Notifications

## Mô tả

Cloud Functions xử lý push notifications cho ứng dụng Coffee Restaurant Rating.

## Các Functions

### 1. `onNewReview`
- **Trigger**: Khi có review mới được tạo trong Firestore
- **Action**: Gửi notification đến **chủ quán (owner)**
- **Nội dung**: "⭐ Đánh giá mới cho [Tên quán] - [Tên user] đã đánh giá X.X sao"

### 2. `onOwnerReply`
- **Trigger**: Khi chủ quán phản hồi review
- **Action**: Gửi notification đến **người đã đánh giá (reviewer)**
- **Nội dung**: "💬 Phản hồi từ [Tên quán] - Chủ quán đã trả lời đánh giá của bạn"

### 3. `onPlaceApproved`
- **Trigger**: Khi admin duyệt quán
- **Action**: Gửi notification đến **chủ quán (owner)**
- **Nội dung**: "✅ Quán đã được duyệt! - [Tên quán] đã được admin phê duyệt"

## Cài đặt

### 1. Cài đặt Firebase CLI
```bash
npm install -g firebase-tools
```

### 2. Đăng nhập Firebase
```bash
firebase login
```

### 3. Cài đặt dependencies
```bash
cd firebase/functions
npm install
```

### 4. Deploy
```bash
firebase deploy --only functions
```

## Cấu trúc Firestore cần thiết

### Collection `users`
```json
{
  "id": "user_id",
  "name": "Tên người dùng",
  "email": "email@example.com",
  "fcmToken": "FCM_TOKEN_HERE",  // Quan trọng!
  "fcmTokenUpdatedAt": "Timestamp"
}
```

### Collection `places`
```json
{
  "id": "place_id",
  "name": "Tên quán",
  "ownerId": "owner_user_id",  // Quan trọng!
  "isApproved": true
}
```

### Collection `reviews`
```json
{
  "id": "review_id",
  "placeId": "place_id",
  "userId": "reviewer_user_id",
  "rating": 4.5,
  "comment": "Nội dung đánh giá",
  "ownerReply": "Phản hồi từ chủ quán"  // Optional
}
```

## Flow hoạt động

```
┌─────────────────────────────────────────────────────────────┐
│                    NEW REVIEW FLOW                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  User A viết đánh giá cho quán của User B                  │
│           ↓                                                 │
│  Review được lưu vào Firestore                             │
│           ↓                                                 │
│  Cloud Function `onNewReview` được trigger                 │
│           ↓                                                 │
│  Lấy FCM token của User B (owner) từ Firestore             │
│           ↓                                                 │
│  Gửi push notification đến thiết bị của User B             │
│                                                             │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                   OWNER REPLY FLOW                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  User B (owner) phản hồi review của User A                 │
│           ↓                                                 │
│  Review được update với ownerReply                         │
│           ↓                                                 │
│  Cloud Function `onOwnerReply` được trigger                │
│           ↓                                                 │
│  Lấy FCM token của User A (reviewer) từ Firestore          │
│           ↓                                                 │
│  Gửi push notification đến thiết bị của User A             │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Lưu ý

1. **FCM Token phải được lưu** trong document user khi user đăng nhập
2. **Không gửi notification** nếu owner tự đánh giá quán của mình
3. **Chỉ gửi notification** khi có thay đổi thực sự (new review, new reply)

## Debug

Xem logs:
```bash
firebase functions:log
```

Test locally:
```bash
firebase emulators:start --only functions
```
