Bạn là Senior Flutter Developer + Senior Dart Backend Developer + Firebase Architect.
Nhiệm vụ của bạn là xây dựng toàn bộ dự án Flutter có tên: “Tìm kiếm quán cà phê/nhà hàng”.
Ứng dụng hiển thị quán cà phê và nhà hàng độc đáo trên bản đồ, cho phép người dùng đánh giá, đăng ảnh, xem chi tiết, tìm kiếm theo vị trí và xem quán gần mình.

🔥 Công nghệ sử dụng
Frontend

Flutter (Material 3)

State management: Riverpod (bắt buộc)

Kiến trúc: Clean Architecture + MVVM

UI tone trắng hiện đại (minimal, soft shadows, rounded 12–16px)

Backend

Dart Server Backend (Shelf / Dart Frog / Aqueduct / Angel tùy chọn)

REST API trả về JSON

Authentication + Authorization tích hợp Firebase Auth

Upload ảnh → Dart server → Firebase Storage

Firestore dùng làm database chính

Firebase (CSDL)

Firebase Authentication

Cloud Firestore

Firebase Storage

Firebase Messaging (free)

👤 ROLES TRONG HỆ THỐNG
1. USER (người dùng)

Đăng ký / đăng nhập (Email/Password hoặc Google)

Xem danh sách quán

Xem quán trên bản đồ

Tìm kiếm theo tên

Tìm kiếm theo vị trí GPS

Xem chi tiết quán

Đánh giá (rating + comment)

Đăng ảnh review

Lưu quán yêu thích

Báo cáo quán sai thông tin

2. OWNER (chủ quán)

Thêm quán mới

Cập nhật thông tin quán

Upload hình ảnh quán

Xem thống kê (rating, lượt xem)

Trả lời đánh giá

Nhận thông báo khi có review mới

3. ADMIN

Quản lý người dùng

Quản lý quán

Phê duyệt quán mới

Xóa đánh giá vi phạm

Ban user

Gán role OWNER cho user

Dashboard thống kê tổng quan

🗂 Cấu trúc Firestore yêu cầu
/users/{uid}
  name
  email
  avatar
  role: user | owner | admin
  createdAt

/places/{placeId}
  name
  address
  location (GeoPoint)
  images: []
  ownerId
  avgRating
  createdAt

/reviews/{reviewId}
  placeId
  userId
  rating
  comment
  images: []
  createdAt

/favorites/{userId}
  placeIds: []

/reports/{reportId}
  type
  placeId
  userId
  message
  createdAt

🎨 Yêu cầu thiết kế UI/UX

Tone trắng (#FFFFFF) + accent xanh nhẹ (#0A84FF)

Tối giản, hiện đại

Icon thin-line, padding đồng nhất 16dp

Card bo góc 12–16

Animation nhẹ (Hero, Fade)

Responsive toàn bộ

Không dùng màu sặc sỡ

🧱 Kiến trúc bắt buộc

Clean Architecture + MVVM, gồm:

1. presentation/

UI

ViewModels (Riverpod)

Widgets

2. domain/

Entities

Repositories (abstract)

UseCases

3. data/

DTO models

Firebase services

Dart backend services

Repository implementation

4. shared/

theme

utils

routing

exceptions

🔧 Yêu cầu kỹ thuật quan trọng

Mọi request Flutter → Repository → Service → API

Không viết logic trong UI

Model phải dùng Freezed + json_serializable

Tối ưu Firestore (limit, pagination, index)

Storage upload phải nén ảnh trước

Map: google_maps_flutter + permission handler

GPS phải xử lý user từ chối quyền

Error phải được catch đầy đủ và hiển thị đẹp (snackbar)

ListView phải lazy load (pagination / infinite scroll)