# Đặc Tả Quy Trình & Logic Nghiệp Vụ (Business Logic Specification)

Tài liệu này đi sâu vào logic xử lý nội bộ của các tính năng cốt lõi, giúp người kế nhiệm hiểu rõ "tại sao" và "như thế nào" các chức năng hoạt động.

---

## 1. Module: Chấm Công Khuôn Mặt AI (Face Check-in)

### 1.1. Luồng xử lý chính
1.  **Tiền kiểm (Pre-check)**: 
    *   Hệ thống yêu cầu quyền Camera + Location.
    *   Tự động tải danh sách tọa độ các chi nhánh cho phép chấm công từ API `getAttendanceLocations`.
2.  **Xác thực không gian**: 
    *   Sử dụng `Geolocator` để lấy tọa độ thực tế.
    *   So sánh tọa độ thực tế với danh sách chi nhánh (thường xử lý ở Backend, App truyền Lat/Long).
3.  **Nhận diện & Chấm công**:
    *   App chụp ảnh và crop khuôn mặt -> Gửi tới API `checkIn`.
    *   **Logic phản hồi (Code-based)**:
        *   `200`: Thành công -> Hiển thị Toast và quay về trang chủ sau 5s.
        *   `400` + `notRegister`: Khuôn mặt chưa có trong hệ thống -> Chuyển hướng sang màn hình Đăng ký khuôn mặt mới.
        *   `404`: Không tìm thấy dữ liệu khuôn mặt.
4.  **Hậu xử lý**: Reset trạng tái Camera về `Live Preview` sau mỗi lần chụp để sẵn sàng cho lần quét kế tiếp.

---

## 2. Module: Đăng Ký Nghỉ Phép (Leave Request)

### 2.1. Logic Chọn Người Phê Duyệt (Approver Selection)
*   **Trigger**: Khi User chọn `StartDate`, `EndDate` và `LeaveType`.
*   **Dynamic Approvers**: API `getApprover` sẽ trả về danh sách những người có quyền duyệt cho đơn này dựa trên chức vụ của User và loại nghỉ.
*   **Ràng buộc**: Mọi người duyệt trong danh sách `pendingApprovers` phải được chọn User cụ thể mới cho phép nhấn nút "Gửi đơn".

### 2.2. Tính Toán Thời Gian
*   Hàm `calculateTime` tự động quy đổi khoảng cách giữa 2 mốc thời gian sang định dạng: `< 1h` -> Phút, `> 24h` -> Ngày, còn lại -> Giờ & Phút.

### 2.3. Quản Lý Trạng Thái (State Transitions)
*   `LeaveState`: Quản lý các trạng thái đơn (Draft, Confirmed, Validated, Refused, Cancelled).
*   Logic UI: Nút "Hủy đơn" hoặc "Phê duyệt" chỉ hiển thị khi `isVisibleBottomButton` trả về `true` (Dựa trên trạng thái hiện tại của đơn).

---

## 3. Module: Bảng Công & Timesheet (V2 Management)

### 3.1. Cơ chế Cache & Prefetching
Để tối ưu tốc độ hiển thị lịch công, `TimeKeepingController` áp dụng:
*   **Cache theo tháng**: Lưu kết quả API vào `_attendanceCache` với key là `YYYY-MM`.
*   **Hết hạn Cache**: Mặc định 30 phút (`_cacheExpiry`).
*   **Prefetching**: Khi User đang xem tháng hiện tại, App âm thầm gọi API cho tháng trước và tháng sau để khi User vuốt lịch sẽ thấy dữ liệu ngay lập tức.
*   **Fallback**: Nếu API lỗi, App sẽ tự động hiển thị dữ liệu từ Cache gần nhất nếu có.

---

## 4. Module: Dashboard Tài Sản & Bảo Trì

### 4.1. Quy tắc Khoảng Thời Gian (3-Month Rule)
*   Logic mặc định: Dashboard luôn hiển thị dữ liệu trong khoảng 3 tháng kể từ ngày bắt đầu.
*   Nếu User điều chỉnh ngày, hàm `updateDateRange` sẽ tự động tính toán và ràng buộc ngày kết thúc phải là ngày cuối cùng của tháng thứ 3 kể từ ngày bắt đầu đã chọn.

### 4.2. Logic Giờ Hoạt Động (Asset Uptime)
*   Theo dõi thời gian vận hành thực tế của máy móc qua API `getAssetListUptime`.
*   Sử dụng `AssetUptimeController` để tính toán tổng giờ chạy và cảnh báo bảo trì dựa trên định mức kỹ thuật.

---

## 5. Module: Luồng Sửa Giờ Công & Đổi Ca

### 5.1. Sửa Giờ Vào/Ra (In/Out Adjustment)
*   **Xác thực**: Cho phép User sửa dữ liệu lịch sử nếu phát hiện sai lệch.
*   **Phê duyệt**: Đơn sửa giờ phải qua `InOutManagerPage` để quản lý kiểm tra và phê duyệt/từ chối.
*   **UI State**: Sử dụng `TabController` để phân tách giữa màn hình "Nộp đơn" và "Danh sách đơn" trong cùng một view.

### 5.2. Đề Nghị Đổi Ca (Shift Change)
*   **Xây dựng Payload**: Phải chọn được ca làm việc mục tiêu từ danh sách ca hợp lệ (`listShiftOptionModel`).
*   **Quy trình Phê Duyệt**: Tương tự như Đơn phép nhưng có thêm thông tin về ca cũ và ca mới để quản lý dễ dàng so sánh sự thay đổi nhân sự.

---

## 6. Module: Hệ Thống Báo Cáo BI (An Taxi & Group)

### 5.1. Lưu Tiến Độ Video
*   **Logic**: App định kỳ gửi thời gian hiện tại (`currentPosition`) của video tới API `updateProgressVideo`.
*   **Tiếp tục học**: Khi mở lại video, App lấy `video_progress` từ chi tiết bài học để nhảy tới đúng vị trí User đã dừng lại trước đó.

### 5.2. Chấm Điểm & Nộp Bài (Quiz)
*   **Data Mapping**: Câu trả lời của User được map vào model `Quiz` qua thuộc tính `userAnswer`.
*   **Submission**: API `submitQuiz` nhận danh sách ID các câu trả lời. Kết quả Đạt/Không đạt do Backend trả về, App chỉ hiển thị màn hình `ResultExamPage` dựa trên mảng kết quả đó.

---

## 6. Module: Trợ Lý Ảo (AI Chat Assistant)

### 6.1. Logic Phản Hồi Tức Thì (Optimistic UI)
*   **Xử lý tin nhắn**: Khi User gửi tin nhắn, App lập tức:
    1. Chèn tin nhắn của User vào danh sách.
    2. Chèn một tin nhắn "giả" với `authorId: -1` (để hiển thị icon loading/chờ đợi).
*   **Cập nhật kết quả**: Sau khi API `postMessage` trả về, App xóa tin nhắn giả và thay bằng nội dung thực từ AI.

---

## 7. Module: Sơ Đồ Tổ Chức (Org Chart)

### 7.1. Cấu Trúc Dữ Liệu Cây (Tree Architecture)
*   **Hiển thị**: Sử dụng thư viện `GraphView` với cấu hình `isTree = true` để vẽ quan hệ cha-con.
*   **Tương tác**: Cho phép nhấn vào từng node nhân viên để xem tóm tắt hoặc gọi API lấy "Mô tả công việc" (Job Description) chi tiết.

---

## 8. Lưu Ý Bảo Trì Quan Trọng

1.  **Luôn chạy build_runner**: Khi thay đổi bất kỳ Model nào trong `lib/core/models/`, phải chạy lệnh `dart run build_runner build` để cập nhật logic parse JSON.
2.  **Dependency Injection**: Mọi Repository phải được gọi qua `Repository.call` (Sử dụng GetIt) để đảm bảo tính Singleton và dễ dàng mock khi viết Unit Test.
3.  **Loading Overlay**: Sử dụng `EasyLoading.show()` có `maskType.black` để ngăn User tương tác khi đang xử lý các tác vụ quan trọng như nộp đơn hoặc chấm công.
