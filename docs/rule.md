🔹 RULE 1 — Không phá kiến trúc

Luôn giữ đúng Clean Architecture

Đặt file đúng folder

Không sinh code lung tung

🔹 RULE 2 — State management

Dùng Riverpod 100%

Không dùng setState trừ UI nhỏ

🔹 RULE 3 — UI Modern White

Luôn ưu tiên tone trắng

Card bo tròn

Padding 16

Text nhẹ, font dễ đọc

🔹 RULE 4 — Data

Firestore không gọi trực tiếp từ UI

Các call phải qua Repository

Model phải đầy đủ fromJson/toJson

🔹 RULE 5 — Backend Dart

API phân trang

Middleware kiểm tra token Firebase

Owner chỉ được sửa quán của mình

Admin toàn quyền

🔹 RULE 6 — Error handling

Không để app crash

Bắt lỗi toàn bộ API + Firestore

Hiển thị snackbar rõ ràng

🔹 RULE 7 — Performance

const widget mọi nơi

Tối ưu rebuild bằng Riverpod select

Dùng caching

🔹 RULE 8 — Role logic

User → chỉ đánh giá và xem

Owner → CRUD quán của mình

Admin → toàn quyền

Không cho User sửa xóa review của người khác

🔹 RULE 9 — Output

AI Agent phải trả về:

Code sạch

Dễ bảo trì

File đúng vị trí

Không viết thừa

Không viết sai kiến trúc