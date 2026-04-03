# Phân Tích Chi Tiết Chức Năng Ứng Dụng (Exhaustive Deep Dive)

Tài liệu này cung cấp cái nhìn toàn diện và chi tiết nhất về mọi khía cạnh của ứng dụng, bao gồm logic nghiệp vụ, tích hợp hệ thống và danh mục các thư viện hỗ trợ.

---

## 1. Hệ Thống Tài Khoản & Bảo Mật (Authentication & Security)

### 1.1. Đăng Nhập Đa Nền Tảng (Login)
*   **Xác thực**: Tích hợp với hệ thống Identity của Odoo (yêu cầu Database, Username, Password).
*   **Bảo mật thiết bị**: Thu thập thông tin thiết bị (Device ID, Model, OS Version, Device Name) để quản lý phiên đăng nhập và định danh duy nhất cho thông báo đẩy (Push Notifications).
*   **Giao diện**: Hiệu ứng chuyển động mượt mà khi hiện form, hỗ trợ ẩn bàn phím thông minh.

### 1.2. Quản Lý Mật Khẩu (Password Management)
*   **Quên mật khẩu**: Quy trình xác thực qua Email/OTP tích hợp backend.
*   **Đổi mật khẩu bảo mật**: 
    *   Sử dụng mã OTP có thời gian hết hạn (Timer).
    *   Kiểm tra độ mạnh mật khẩu (Complexity validation).
    *   Mã hóa và lưu trữ an toàn thông tin đăng nhập bằng bộ nhớ bảo mật của hệ điều hành.

---

## 2. Hệ Thống Nhân Sự 360 (HR & Profile Management)

Hệ thống quản lý nhân sự tập trung với "8 Phân Mục Vàng":

1.  **Thông tin tóm tắt**: Thẻ nhân viên kỹ thuật số với mã QR định danh.
2.  **Mô tả công việc (JD)**: Chi tiết hóa trách nhiệm, quyền hạn và KPI gắn liền với vị trí.
3.  **Quá trình công tác**: Lược sử thăng tiến, thuyên chuyển bộ phận và các mốc thời gian quan trọng.
4.  **Khen thưởng & Kỷ luật**: Lưu trữ minh bạch các quyết định khen thưởng (Reward) và biên bản vi phạm (Discipline).
5.  **Hiệu quả công việc (Performance)**: Biểu đồ trực quan hóa dữ liệu đánh giá từ quản lý trực tiếp.
6.  **Lương ngày (Daily Wage)**: Theo dõi biến động thu nhập dựa trên công thực tế hàng ngày.
7.  **Sơ đồ tổ chức (Org Chart)**: Hiển thị cấu trúc cây (GraphView) của toàn công ty, cho phép tìm kiếm và xem quan hệ báo cáo giữa các cấp.
8.  **Trích xuất hồ sơ**: Tạo file PDF tóm tắt quá trình làm việc của nhân viên (Dành cho công tác lưu trữ hoặc đánh giá).

---

## 3. Quản Lý Công & Thời Gian Kỹ Thuật Số (Digital Attendance)

### 3.1. Chấm Công Công Nghệ Cao (AI Face Check-in)
*   **Nhận diện**: Tích hợp module xử lý hình ảnh khuôn mặt từ Camera.
*   **Xác thực không gian**: Bắt buộc có dữ liệu GPS (Geolocator) chính xác trong bán kính quy định mới cho phép ghi nhận công.
*   **Kiểm tra tính tuân thủ**: Hệ thống kiểm tra quyền Camera/Vị trí ngay khi mở màn hình để tránh gian lận.

### 3.2. Bảng Công & Lịch Trình (Timesheet & Shift)
*   **Lịch công**: Hiển thị trạng thái công theo màu sắc trên lịch (Table Calendar).
*   **Chi tiết ngày**: Xem giờ quét (In/Out) thực tế, giờ công được phê duyệt, và lý do nếu có sự chênh lệch.
*   **Yêu cầu sửa giờ công**: Cho phép nhân viên gửi đơn "Sửa giờ vào/ra" kèm bằng chứng (hình ảnh/ghi chú) nếu quên quét hoặc lỗi thiết bị.

---

## 4. Quy Trình Phê Duyệt Đa Cấp (Unified Workflow Engine)

Hệ thống xử lý mọi loại đơn từ theo quy trình phê duyệt luồng (Workflow):

*   **Nghỉ phép (Leave)**: Tính toán số dư phép năm (Leave Balance) thời gian thực.
*   **Tăng ca (Overtime)**: Đăng ký trước hoặc sau khi làm, tính toán hệ số OT tự động.
*   **Đổi ca (Shift Change)**: 
    *   Nhân viên gửi yêu cầu đổi ca trực với đồng nghiệp hoặc ca làm việc khác.
    *   Hỗ trợ lọc theo trạng thái (Chờ duyệt, Đồng ý, Từ chối) và khoảng thời gian.
*   **Công tác & WFH**: Đăng ký vị trí công tác ngoại tỉnh hoặc làm việc từ xa, hỗ trợ chọn phương tiện vận chuyển và địa điểm.
*   **Sửa giờ công (InOut Adjustment)**: 
    *   Gồm 2 phần: "Sửa giờ vào ra" (để nộp đơn mới) và "Danh sách sửa" (theo dõi lịch sử đơn đã nộp).
    *   Dành cho trường hợp quên quét thẻ hoặc lỗi thiết bị.
*   **Quản lý Mua sắm (Dual purchasing systems)**:
    1.  **Đề xuất mua tài sản (Asset Purchase)**: Tập trung vào các tài sản cố định, máy móc.
    2.  **Đề xuất mua vật tư (Product/Material Purchase)**: Quy trình riêng cho các vật phẩm tiêu hao, vật tư sản xuất.
    *   Hỗ trợ tạo mới, xem danh sách và phê duyệt đa cấp (Multiple approval).

---

## 5. Hệ Sinh Thái Tài Sản (Asset Ecosystem)

### 5.1. Dashboard Điều Hành
*   Tích hợp biểu đồ (Charts) phân tích: Tình trạng tài sản, Chi phí bảo trì, Hiệu suất sử dụng thiết bị.
*   Phân lọc theo đơn vị (Unit) và vị trí (Location).

### 5.2. Quản Lý Toàn Vòng Đời (Lifecycle Management)
*   **Kiểm kê QR**: Quét mã (Mobile Scanner) để xác nhận sự tồn tại và tình trạng tài sản tại chỗ.
*   **Kiểm kê chi tiết**: 
    *   "Danh sách tài sản kiểm kê": Hiển thị mọi tài sản trong phiếu kiểm kê.
    *   "Chi tiết phiếu kiểm kê": Theo dõi tiến độ và ghi chú kiểm kê của từng thiết bị.
*   **Giờ hoạt động (Uptime)**: Theo dõi chi tiết giờ chạy máy cho các tài sản đặc thù để tối ưu hóa hiệu suất và bảo trì.
*   **Bảo trì định kỳ**: Tự động cảnh báo và tạo lệnh bảo trì cho máy móc đến hạn.
*   **Báo cáo hư hỏng**: Nhân viên gửi yêu cầu sửa chữa kèm hình ảnh hiện trạng qua ứng dụng.

---

## 6. Đào Tạo & Khảo Thí (E-Learning & Examination)

*   **Học tập chủ động**: Kho bài giảng Video (Flick Player) và tài liệu PDF chuyên sâu.
*   **Lưu tiến trình**: Tự động ghi nhớ vị trí video đang xem để nhân viên có thể học tiếp bất cứ lúc nào.
*   **Thi trắc nghiệm (Quiz)**: 
    *   Ngân hàng câu hỏi ngẫu nhiên hoặc theo bài học.
    *   Giao diện chọn đáp án trực quan, có đồng hồ đếm ngược (nếu quy định).
    *   Phân tích kết quả chi tiết sau khi nộp (Câu đúng/sai, Tỷ lệ đạt).

---

## 7. Các Tiện Ích Mở Rộng

*   **Vigo AI Assistant**: Chatbot thông minh hỗ trợ hỏi đáp chính sách nhân sự và hướng dẫn sử dụng App.
*   **Quản lý Công việc (Work Management)**: Theo dõi Task cá nhân và Task dự án theo mô hình Kanban/Timeline.
*   **Hệ thống Báo cáo Quản trị (Advanced BI Reports)**:
    *   **Báo cáo An Taxi**: Báo cáo tài chính doanh thu/chi phí (Realtime hoặc Theo tháng) dành cho mảng vận tải.
    *   **Báo cáo Thịnh Cường**: Các chỉ số vận hành riêng biệt của đơn vị Thịnh Cường.
    *   **Báo cáo Tập đoàn (Group Report)**: Cái nhìn tổng quan về mọi đơn vị thành viên.
    *   **Báo cáo Tài sản & Công việc**: Tổng hợp hiệu suất tài sản và tiến độ công việc toàn cục.
*   **Tin tức & Văn hóa**: Kênh thông báo chính thống từ doanh nghiệp, hỗ trợ xem nội dung Rich Text/HTML và WebView mượt mà.
    *   "Văn hoá Thịnh Cường": Module riêng biệt cho các bài viết về giá trị cốt lõi và tin nội bộ.

---

## 8. Danh Mục Thư viện & Công Nghệ (Libraries & Tech Stack)

Dưới đây là các thư viện lõi phục vụ các nhóm chức năng chính:

| Nhóm chức năng | Thư viện sử dụng | Vai trò/Ý nghĩa |
| :--- | :--- | :--- |
| **Cốt lõi (Core)** | `get` | Quản lý trạng thái, điều hướng và tiêm phụ thuộc (Dependency Injection). |
| | `go_router` | Quản lý định tuyến và điều hướng trang. |
| **Mạng (Network)** | `dio`, `retrofit` | Thực thi các yêu cầu API RESTful và tự động chuyển đổi dữ liệu JSON. |
| **Bảo mật (Security)** | `flutter_secure_storage` | Lưu trữ tokens và dữ liệu nhạy cảm dưới dạng mã hóa. |
| | `local_auth` | Xác thực sinh trắc học (Vân tay/Khuôn mặt) để mở App nhanh. |
| **Hình ảnh & Media** | `camera`, `image_picker` | Chụp ảnh chấm công, chọn ảnh đính kèm đơn từ/báo cáo. |
| | `flick_video_player` | Trình phát video bài giảng với đầy đủ điều khiển. |
| | `syncfusion_flutter_pdfviewer` | Hiển thị tài liệu PDF mượt mà, hỗ trợ bookmark. |
| | `flutter_svg`, `lottie` | Hiển thị icon vector và các chuyển động (animations) cao cấp. |
| **Dữ liệu & UI** | `fl_chart` | Vẽ biểu đồ thống kê hiệu quả công việc và tài sản. |
| | `table_calendar` | Hiển thị lịch chấm công và chọn ngày nghỉ. |
| | `pull_to_refresh` | Hiệu ứng kéo để tải lại danh sách (News, Notifications, Histories). |
| | `flutter_html`, `webview_flutter` | Hiển thị nội dung tin tức, thông báo dạng HTML phức tạp. |
| **Vị trí & Quét** | `geolocator`, `geocoding` | Xác định tọa độ vị trí thực tế khi người dùng chấm công. |
| | `mobile_scanner` | Quét mã QR để truy xuất thông tin tài sản thần tốc. |
| **Khác** | `firebase_*` | Quản lý thông báo đẩy, cấu hình từ xa và phân tích hành vi người dùng. |
| | `record` | Ghi âm giọng nói phục vụ tương tác với trợ lý ảo AI. |
| | `share_plus` | Chia sẻ thông tin hoặc tệp tin từ ứng dụng. |
