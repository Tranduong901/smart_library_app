# Smart Library App - TH3

Dự án quản lý sách cá nhân được xây dựng bằng Flutter, kết hợp giữa **Open Library API** để khám phá sách và **Firebase Firestore** để quản lý thư viện cá nhân thời gian thực.

## 🚀 Tính năng chính
- **Khám phá sách:** Tìm kiếm sách từ hàng triệu đầu sách của Open Library API.
- **Thư viện cá nhân:** Lưu trữ các cuốn sách yêu thích vào Cloud Firestore.
- **Chi tiết sách:** Xem đầy đủ thông tin mô tả, năm xuất bản.
- **Hiệu ứng Hero Animation:** Chuyển cảnh ảnh bìa mượt mà giữa các màn hình.
- **Ghi chú cá nhân:** Cho phép người dùng lưu lại cảm nhận riêng cho mỗi cuốn sách trong thư viện.
- **Xóa sách:** Quản lý danh sách thư viện bằng cách xóa những sách không còn nhu cầu.

## 🛠 Chi tiết kỹ thuật "Xử lý 3 trạng thái" (Yêu cầu TH3)

Dự án xử lý triệt để các trạng thái của luồng dữ liệu để đảm bảo trải nghiệm người dùng không bị gián đoạn:

1. **Trạng thái Đang tải (Loading):**
   - Sử dụng `FutureBuilder` (khi gọi API) và `StreamBuilder` (khi lắng nghe Firestore).
   - Kiểm tra `ConnectionState.waiting` để hiển thị `CircularProgressIndicator` chính giữa màn hình, tuyệt đối không để màn hình trắng.

2. **Trạng thái Thành công (Success):**
   - Dữ liệu được map từ JSON (API) hoặc DocumentSnapshot (Firestore) vào `BookModel`.
   - Hiển thị danh sách dạng `GridView` (2 cột) với thẻ `Card` gọn gàng.
   - Tiêu đề và tác giả sử dụng `maxLines: 1` và `overflow: TextOverflow.ellipsis` để tránh tràn khung khi chữ quá dài.

3. **Trạng thái Lỗi (Error & Retry):**
   - **Bắt lỗi (Try-Catch):** Toàn bộ logic gọi API và Firestore trong `BookService` được bọc trong khối `try-catch` để bắt các lỗi mạng (SocketException, Timeout) và ném ngoại lệ (`rethrow`) về phía UI.
   - **Giao diện lỗi:** Khi `snapshot.hasError`, ứng dụng hiển thị icon cảnh báo và thông báo lỗi rõ ràng.
   - **Nút Thử lại (Retry):** Bắt buộc có nút "Thử lại" để người dùng thực hiện gọi lại hàm nạp dữ liệu (`setState`) mà không cần khởi động lại ứng dụng.

## 🔄 Cập nhật Realtime
- Sử dụng **`StreamBuilder`** để kết nối trực tiếp với Firestore qua hàm `snapshots()`. 
- Dữ liệu được đồng bộ ngay lập tức giữa App và Firebase: Khi nhấn "Lưu" hoặc "Xóa", danh sách tại màn hình Thư viện sẽ tự động cập nhật mà không cần tải lại trang.

## 🛠 Công nghệ sử dụng
- **Flutter Framework:** UI hiện đại với Material Design 3.
- **Firebase Firestore:** Cơ sở dữ liệu đám mây thời gian thực.
- **Open Library API:** Nguồn dữ liệu sách mở.
- **CachedNetworkImage:** Tối ưu hóa việc tải và lưu bộ nhớ đệm hình ảnh.

## 📦 Cài đặt
1. Clone dự án về máy.
2. Đảm bảo đã có tệp `google-services.json` trong thư mục `android/app/`.
3. Chạy lệnh nạp thư viện: `flutter pub get`
4. Chạy ứng dụng: `flutter run`

---
*Dự án hoàn thành đúng thời hạn và đáp ứng đầy đủ các tiêu chí kỹ thuật của bài thực hành.*
