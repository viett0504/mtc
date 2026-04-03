# Hướng Dẫn Kỹ Thuật & Bảo Trì Hệ Thống (Technical & Maintenance Guide)

Tài liệu này chuẩn hóa cấu trúc và cách tiếp cận kỹ thuật trong dự án, giúp lập trình viên mới dễ dàng nắm bắt và duy trì hệ thống.

---

## 1. Kiến Trúc Tổng Quan (Architecture Overview)

Dự án được xây dựng dựa trên sự kết hợp giữa **Clean Architecture (phong cách đơn giản)** và **Feature-driven Development**, sử dụng **GetX** làm nền tảng chính cho quản lý trạng thái và điều hướng.

### 1.1. Luồng Dữ Liệu (Data Flow)
Mô hình chuẩn cho mọi chức năng:
`View (UI)` -> `Controller (GetxController)` -> `Repository (Core Layer)` -> `ApiService (Network/Local Source)`

*   **View**: Chỉ chứa code UI và lắng nghe sự thay đổi từ Controller qua `Obx` hoặc `GetBuilder`.
*   **Controller**: Chứa logic xử lý nghiệp vụ, gọi Repository để lấy dữ liệu và cập nhật `Rx` variables.
*   **Repository**: Điểm truy cập duy nhất cho dữ liệu. Repository quyết định lấy dữ liệu từ Remote (API) hay Local (Cache).
*   **ApiService**: Sử dụng `Retrofit` để định nghĩa các endpoints.

---

## 2. Cấu Trúc Thư Mục Chuẩn (Directory Standards)

*   `lib/config/`: Chứa các cấu hình toàn cục (Global Configs).
    *   `injection/`: Đăng ký các dependencies (GetIt).
    *   `network/`: Cấu hình Dio, Interceptors, Base URL.
    *   `router/`: Định nghĩa các route và page mapping.
    *   `style/`: Theme, Màu sắc, Phông chữ.
*   `lib/core/`: Tầng cốt lõi của ứng dụng.
    *   `models/`: Các POJO classes, sử dụng `json_serializable`.
    *   `repository/`: Các Repository quản lý dữ liệu cho từng module.
    *   `sources/`: Giao tiếp trực tiếp với nguồn dữ liệu (Remote API hoặc Local Storage).
*   `lib/presentation/`: Tầng giao diện, chia theo tính năng (Login, Leave, Asset...).
    *   `feature_name/view.dart`: Giao diện chính.
    *   `feature_name/controller.dart`: Logic cho feature.
    *   `feature_name/widgets/`: Các widget nhỏ chỉ dùng cho feature này.
*   `lib/utils/`: Các hàm tiện ích, extensions và common widgets dùng chung cho toàn bộ app.

---

## 3. Quy Tắc Lập Trình (Coding Standards)

### 3.1. Đặt Tên (Naming)
*   **Class/Model**: PascalCase (ví dụ: `UserLogin`, `LeaveRequestController`).
*   **Biến/Hàm**: camelCase (ví dụ: `isLogin`, `getListTask`).
*   **File**: snake_case (ví dụ: `api_service.dart`, `create_leave_page.dart`).
*   **Rx Variables**: Sử dụng hậu tố `.obs` hoặc đặt tên theo `count = 0.obs`.

### 3.2. Quản Lý Trạng Thái (State Management)
*   Sử dụng `Obx(() => ...)` để UI tự động cập nhật khi dữ liệu Rx thay đổi.
*   Luôn init controller bằng `Get.put()` hoặc `Get.lazyPut()` trong `initState` hoặc qua `Bindings`.
*   Sử dụng `Get.find<T>()` để truy cập instance hiện có thay vì tạo mới.

---

## 4. Xử Lý Mạng & Giao Tiếp Client-Server

*   **Dio Manager**: Quản lý tập trung tại `lib/config/network/dio_manager.dart`.
*   **Interceptors**:
    *   `ErrorHandleInterceptor`: Tự động bắt lỗi 401 (Unauthorized) để đá user ra ngoài hoặc hiển thị thông báo lỗi đồng bộ qua `EasyLoading`.
    *   `LoggingInterceptor`: Log CURL command trong Debug mode để dev tiện test API.
*   **Authorization**: Tự động đính kèm `Bearer Token` từ `UserRepository.call.accessToken` vào mọi request nếu đã đăng nhập.

---

## 5. Danh Mục Dependencies Chính (Maintenance Priority)

Khi nâng cấp hoặc sửa lỗi, cần chú ý các thư viện nòng cốt này:
1.  **GetX (`get`)**: Xương sống cho Logic & Navigation.
2.  **Dio & Retrofit**: Xương sống cho kết nối API.
3.  **Get_it**: Service Locator cho các Repository.
4.  **Flutter EasyLoading**: Hệ thống thông báo/loading đồng bộ toàn app.
5.  **Firebase Messaging**: Hệ thống nhận thông báo Real-time.

---

## 6. Hướng Dẫn Bảo Trì (Maintenance Guide)

### 6.1. Thêm Một Tính Năng Mới
1.  Định nghĩa Model tại `lib/core/models/`. Chạy `build_runner` để gen file `.g.dart`.
2.  Thêm Endpoints vào `ApiService` tại `lib/core/sources/remote/api_service.dart`.
3.  Tạo Repository mới (nếu cần) tại `lib/core/repository/` và đăng ký vào `repo_module.dart`.
4.  Tạo Controller xử lý gọi Repo và lưu data.
5.  Xây dựng Page/View và đăng ký Route trong `app_router.dart`.

### 6.2. Sửa Lỗi API
1.  Bật Debug Mode, copy **CURL COMMAND** từ console.
2.  Test CURL trên Postman/Terminal để xác định lỗi do Client hay Server.
3.  Kiểm tra `interceptor` nếu gặp lỗi parse dữ liệu (JSON mapping).

### 6.3. Quản Lý Tài Nguyên
*   **Icon/Image**: Luôn khai báo trong `assets/` và sử dụng `Assets.gen` (nếu có) để tránh lỗi gõ sai tên file.
*   **String**: Nên gom nhóm các chuỗi cố định vào `AppConstants`.
