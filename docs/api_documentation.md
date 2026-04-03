# `ApiService` — Danh sách toàn bộ Endpoint

> Base URL: `https://hrm.thinhcuong.vn/`  
> Auth: `Authorization: Bearer <token>` (tự động thêm bởi `DioManager`)

---

## 🔐 Xác thực (Auth)

### `POST /api/jwt/oauth/token` — Đăng nhập
**Field name** (multipart/form-data):

| Field | Kiểu | Bắt buộc | Mô tả |
|---|---|---|---|
| `login` | `String` | ✅ | Email hoặc username |
| `password` | `String` | ✅ | Mật khẩu |
| `db` | `String` | ✅ | Tên database (`"hrm"`) |
| `device_token` | `String?` | ❌ | FCM push token |
| `device_info` | `String?` | ❌ | Device ID |
| `os` | `String?` | ❌ | Tên OS: `"android"` / `"ios"` |
| `os_version` | `String?` | ❌ | Phiên bản OS: `"14.0"` |
| `device_name` | `String?` | ❌ | Tên thiết bị: `"Samsung S21"` |
| `model` | `String?` | ❌ | Model: `"SM-G991B"` |

**Response:** `UserLogin` — chứa `accessToken`, `employeeId`, `partnerId`, roles

---

### `POST /api/create_forgot_password_req` — Quên mật khẩu
**Body JSON:**
```json
{
  "login": "user@company.vn",
  "identification_id": "012345678901",
  "device_info": "abc123", "os": "android",
  "os_version": "13", "device_name": "Pixel", "model": "Pixel 7"
}
```

---

### `POST /api/tc_reset_password` — Đặt lại mật khẩu
**Body JSON:**
```json
{ "validate_code": "123456", "new_password": "NewPass@1" }
```

---

### `POST /api/res.users/change_password` — Đổi mật khẩu
**Form-URL-Encoded:**

| Field | Kiểu | Mô tả |
|---|---|---|
| `c_pass` | `String` | Mật khẩu hiện tại |
| `n_pass` | `String` | Mật khẩu mới |
| `conf_pass` | `String` | Xác nhận mật khẩu mới |
| `db` | `String` | Database (`"hrm"`) |

---

## 👤 Nhân viên (Employee)

### `GET /api/hr.employee/{id}` — Lấy thông tin nhân viên
| Param | Loại | Kiểu | Mô tả |
|---|---|---|---|
| `id` | Path | `int` | `UserRepository.call.userId` |
| `query` | Query | `String` | GraphQL-like fields: `"{name,code,gender,...}"` |

---

### `GET /api/hr.employee` — Tìm kiếm nhân viên (Manager)
| Param | Loại | Kiểu | Mô tả |
|---|---|---|---|
| `query` | Query | `String` | Fields cần lấy |
| `filter` | Query | `String` | Odoo domain: `'[["name","ilike","An"]]'` |
| `page` | Query | `int` | Trang (bắt đầu từ `1`) |
| `page_size` | Query | `int` | Số item mỗi trang |

---

## 🔔 Thông báo (Notification)

### `GET /api/partner.notify.history` — Danh sách thông báo
| Param | Loại | Kiểu | Mô tả |
|---|---|---|---|
| `query` | Query | `String` | Fields cần lấy |
| `filter` | Query | `String` | Odoo domain filter |
| `page` | Query | `int` | Trang |
| `page_size` | Query | `int` | Số item/trang |

### `PUT /api/partner.notify.history/{id}` — Đánh dấu đã đọc
| Param | Loại | Kiểu | Mô tả |
|---|---|---|---|
| `id` | Path | `int` | ID thông báo |
| body | Body | `Map` | `{"is_read": true}` |

---

## ⏱ Chấm công (Attendance / In-Out)

### `GET /hrm/attendance/get_list` — Lịch sử chấm công
| Param | Loại | Kiểu | Mô tả | Ví dụ |
|---|---|---|---|---|
| `employee_id` | Query | `int` | Auto: `UserRepository.call.userId` | `1234` |
| `start_date` | Query | `String` | Format `"dd/MM/yyyy"` | `"01/06/2024"` |
| `end_date` | Query | `String` | Format `"dd/MM/yyyy"` | `"30/06/2024"` |
| `page` | Query | `int` | Trang | `1` |
| `page_size` | Query | `int` | Số item | `20` |

---

### `POST /api/approval.request` — Tạo phiếu sửa công
Body JSON (qua `InoutRepo.requestEditInOut`):
```json
{
  "data": {
    "approval_type_id": 13,
    "attendance_id": 5678,
    "request_checkin": "2024-06-15 01:30:00",
    "request_checkout": "2024-06-15 09:00:00",
    "description": "Quên chấm công",
    "deadline": "20/06/2024",
    "employee_id": 1234,
    "currency_id": 24
  }
}
```

---

### `GET /api/approval.request` — Danh sách phiếu sửa công
| Param | Kiểu | Mô tả |
|---|---|---|
| `query` | `String` | Fields GraphQL |
| `filter` | `String` | `'[["employee_id","=",1234],["state","=","pending"]]'` |
| `page` | `int` | Trang |
| `page_size` | `int` | Số item |

---

### `GET /api/hr.adjustment.time` — Danh sách phiếu sửa công v2
| Param | Kiểu | Mô tả |
|---|---|---|
| `query` | `String?` | Fields |
| `filter` | `String?` | Domain |
| `order` | `String?` | Sắp xếp: `"create_date DESC"` |
| `page` | `int` | Trang |
| `page_size` | `int` | Số item |

---

### `POST /api/hr.adjustment.time` — Tạo phiếu sửa công v2
Body JSON (qua `InoutRepo.createInOut`):
```json
{
  "params": {
    "data": {
      "employee_id": 1234,
      "date": "2024-06-15",
      "type": "check_in",
      "reason": "Quên chấm công",
      "approver_id": 42,
      "time": "2024-06-15 01:30"
    }
  }
}
```

> ⚠️ `time` phải là **UTC**. `"check_in"` hoặc `"check_out"`.

---

### `POST /object/hr.adjustment.time/{id}/action_send` — Gửi duyệt phiếu sửa công
| Param | Loại | Kiểu | Mô tả |
|---|---|---|---|
| `id` | Path | `int` | ID phiếu sửa công |

---

### `POST /api/ir.attachment` — Upload ảnh đính kèm (sửa công)
Body JSON:
```json
{
  "params": {
    "data": [{
      "name": "anh.jpg",
      "type": "binary",
      "mimetype": "image/jpeg",
      "res_model": "hr.adjustment.time",
      "res_id": 789,
      "datas": "<base64 string>"
    }]
  }
}
```

---

### `POST /hrm/api/manager_approve_attendance_request` _(các action duyệt sửa công)_

| Endpoint | Mô tả |
|---|---|
| `POST /object/hr.adjustment.time/{id}/action_approve` | Duyệt phiếu |
| `POST /object/hr.adjustment.time/{id}/action_refuse` | Từ chối phiếu |
| `POST /object/hr.adjustment.time/{id}/action_cancel` | Hủy phiếu |

Body từ chối/hủy:
```json
{ "params": { "kwargs": { "reason": "Lý do..." } } }
```

---

## 📅 Nghỉ phép (Leave)

### `POST /api/hr.leave` — Tạo đơn nghỉ
Body JSON (qua `LeaveRequestRepo.createLeaveRequest`):
```json
{
  "data": {
    "holiday_status_id": 3,
    "holiday_type": "employee",
    "request_date_from": "10/06/2024",
    "request_date_to": "12/06/2024",
    "date_from": "2024-06-10 00:00:00",
    "date_to": "2024-06-12 23:59:59",
    "name": "Việc gia đình",
    "employee_id": 1234,
    "approver_ids": [[0, 0, {"id": 42}]]
  }
}
```

---

### `GET /api/hr.leave` — Danh sách đơn nghỉ
| Param | Kiểu | Mô tả |
|---|---|---|
| `query` | `String` | Fields cần lấy |
| `filter` | `String` | `'[["employee_ids","in",[1234]],["state","=","validate"]]'` |
| `page` | `int` | Trang |
| `page_size` | `int` | Số item |

---

### `GET /hrm/api/hr.leave/{id}` — Chi tiết đơn nghỉ
| Param | Loại | Kiểu | Mô tả |
|---|---|---|---|
| `id` | Path | `int` | ID đơn nghỉ |

---

### `POST /object/hr.leave.type/get_leave_type` — Lấy loại nghỉ phép
Body:
```json
{
  "params": {
    "args": [],
    "kwargs": { "date": "2024-06-15" }
  }
}
```

---

### `POST /api/leave_balance` — Số ngày phép còn lại
Body:
```json
{ "employee_id": 1234 }
```

---

### Các action đơn nghỉ:
| Endpoint | Mô tả | Body |
|---|---|---|
| `POST /hrm/object/hr.leave/{id}/approve` | Duyệt | `{"params":{"args":[],"kwargs":{}}}` |
| `POST /hrm/object/hr.leave/{id}/refuse` | Từ chối | `{"params":{"args":["Lý do"],"kwargs":{}}}` |
| `POST /object/hr.leave/{id}/action_cancel` | Hủy | `{"params":{"args":["Lý do"],"kwargs":{}}}` |
| `POST /object/hr.leave/{id}/action_cancel_and_remove` | Xóa | `{"params":{"args":[],"kwargs":{}}}` |

---

## 🕐 Tăng ca (Overtime)

### `POST /hrm/api/create_request_ot` — Tạo đơn tăng ca
Body (qua `TimeKeepingRepo.createOT`):
```json
{
  "data": {
    "title": "OT tháng 6",
    "description": "Hỗ trợ dự án",
    "employee_id": 1234,
    "currency_id": 24,
    "deadline": "2024-06-17 00:00:00",
    "overtime_plan_ids": [[0, 0, {
      "employee_id": 1234,
      "reason_id": 1,
      "date": "15/06/2024",
      "time_start": 8.0,
      "time_end": 12.0,
      "overtime_type_id": 1
    }]],
    "request_approval_user_line_ids": [
      [0, 0, {"user_id": 42, "required": true}]
    ]
  }
}
```

> `time_start` / `time_end`: số thập phân — `8.5` = 8:30, `17.0` = 17:00.

---

### `GET /hrm/api/my_request_ot` — Danh sách đơn OT của tôi
| Param | Kiểu | Mô tả |
|---|---|---|
| `filter` | `String?` | `'["state","=","pending"]'` |
| `page` | `int` | Trang |
| `page_size` | `int` | Số item |

---

### `GET /hrm/api/manager_approve_ot_request` — OT chờ manager duyệt
| Param | Kiểu | Mô tả |
|---|---|---|
| `filter` | `String?` | Domain filter |
| `page` | `int` | Trang |
| `page_size` | `int` | Số item |

---

### Các action OT:
| Endpoint | Mô tả | Body |
|---|---|---|
| `POST /object/approval.request/{id}/action_validate` | Duyệt OT | `{"params":{"data":{}}}` |
| `POST /object/approval.request/{id}/api_action_refuse` | Từ chối OT | `{"params":{"args":["Lý do"],"kwargs":{}}}` |
| `POST /object/approval.request/{id}/action_cancel_reason` | Hủy OT | `{"params":{"args":["Lý do"],"kwargs":{}}}` |

---

## 📊 Lịch chấm công (TimeKeeping)

### `POST /hrm/api/hr.attendance.calendar/get_calendar` — Lịch tháng
Body:
```json
{ "params": { "data": { "date_from": "01/06/2024", "date_to": "30/06/2024" } } }
```

### `POST /hrm/api/hr.attendance.calendar/get_calendar_day` — Chi tiết ngày
Body:
```json
{ "params": { "data": { "date": "15/06/2024" } } }
```

### `POST /object/hr.attendance/get_attendance_status_by_planning_slot_multi_days` — Thống kê công
Body:
```json
{
  "params": {
    "args": [1234, "2024-06-01", "2024-06-30"],
    "kwargs": {}
  }
}
```

---

## 💼 Công tác (Business Trip)

### `GET /hrm/api/my_request_biztrip` — Đơn công tác của tôi
| Param | Kiểu | Mô tả |
|---|---|---|
| `filter` | `String?` | `'[["state","=","confirm"]]'` |
| `page` | `int` | Trang |
| `page_size` | `int` | Số item |

---

### `GET /v1/hrm/api/hr.leave/{id}/detailed` — Chi tiết công tác
| Param | Loại | Kiểu | Mô tả |
|---|---|---|---|
| `id` | Path | `int` | ID đơn công tác |

---

### Các action công tác:
| Endpoint | Mô tả | Body |
|---|---|---|
| `POST /hrm/object/hr.leave/{id}/approve` | Duyệt | `{"params":{"args":[],"kwargs":{}}}` |
| `POST /hrm/object/hr.leave/{id}/refuse` | Từ chối | `{"params":{"args":["Lý do"],"kwargs":{}}}` |
| `POST /object/hr.leave/{id}/action_cancel` | Hủy | `{"params":{"args":[],"kwargs":{}}}` |

---

## 💰 Phiếu lương (Payslip)

### `GET /api/hr.payslip` — Danh sách phiếu lương
| Param | Kiểu | Mô tả |
|---|---|---|
| `query` | `String` | Fields cần lấy |
| `filter` | `String?` | Domain filter |
| `page` | `int` | Trang |
| `page_size` | `int` | Số item |

### `GET /api/hr.payslip/{id}` — Chi tiết phiếu lương
| Param | Loại | Kiểu | Mô tả |
|---|---|---|---|
| `id` | Path | `int` | ID phiếu lương |
| `query` | Query | `String` | Fields cần lấy |

---

## 📰 Blog / Slide

### `GET /api/slide.channel` — Danh sách slide
| Param | Kiểu | Mô tả |
|---|---|---|
| `query` | `String` | Fields |
| `filter` | `String?` | Domain |

### `GET /api/blog.post` — Danh sách bài viết
| Param | Kiểu | Mô tả |
|---|---|---|
| `query` | `String` | Fields |
| `filter` | `String` | Domain |
| `page` | `int` | Trang |
| `page_size` | `int` | Số item |

### `GET /api/blog.post/{id}` — Chi tiết bài viết
| Param | Loại | Kiểu | Mô tả |
|---|---|---|---|
| `id` | Path | `int` | ID bài viết |
| `query` | Query | `String` | Fields |

---

## 🔄 Đổi ca (Change Shift)

### `GET /hrm/api/approval_request/proposed_shift` — Danh sách đổi ca
| Param | Kiểu | Mô tả | Ví dụ |
|---|---|---|---|
| `user_is` | `String` | `"employee"` hoặc `"manager"` | `"employee"` |
| `from_date` | `String` | Format `"yyyy-MM-dd"` | `"2024-06-01"` |
| `to_date` | `String` | Format `"yyyy-MM-dd"` | `"2024-06-30"` |
| `status` | `String` | `""` (tất cả) hoặc `"confirm"`, `"validate"`, `"done"`, `"refuse"`, `"cancel"` | `"confirm"` |

### `GET /hrm/api/approval_request/proposed_shift_detail` — Chi tiết đổi ca
| Param | Kiểu | Mô tả |
|---|---|---|
| `approval_request_id` | `int` | ID phiếu đổi ca |

### `POST /hrm/api/approval_request/proposed_shift` — Tạo đổi ca
Body JSON (tham khảo controller)

### `POST /hrm/object/approval_request/action_refuse` — Từ chối đổi ca
Body:
```json
{ "approval_request_id": 123, "reason": "Lý do..." }
```

### `POST /approval_request/object/approval.request/{id}/action_validate` — Duyệt đổi ca
### `POST /approval_request/object/approval.request/{id}/action_cancel` — Hủy đổi ca

---

## 📊 Phân cấp / Sơ đồ tổ chức

### `GET /api/v1/org_chart` — Sơ đồ tổ chức
| Param | Kiểu | Mô tả |
|---|---|---|
| `page` | `int?` | Trang |
| `limit` | `int?` | Số node mỗi trang (mặc định `30000`) |
| `offset` | `int?` | Bù trang |
| `employee_id` | `int?` | ID nhân viên cụ thể |

---

## 🏗 Tài sản (Assets)

### `GET /hrm/api/assets/maintenance_request` — Yêu cầu bảo trì
| Param | Kiểu | Mô tả |
|---|---|---|
| `keyword` | `String?` | Từ khóa tìm kiếm |

### `POST /api/ir.attachment` (xem phần In-Out)

### Tìm kiếm / Tạo tài sản:
| Endpoint | Method | Mô tả |
|---|---|---|
| `/odoo15/call_odoo16_asset_create` | POST | Thêm tài sản |
| `/odoo15/call_odoo16_asset_search` | POST | Tìm kiếm tài sản |
| `/odoo15/call_odoo16_asset_scan_qr` | POST | Quét QR tài sản |
| `/odoo15/call_odoo16_asset_detail/{id}` | GET | Chi tiết tài sản |

---

## 📁 AI Chat

### `POST /vigo_ai/api/chat/get_my_bot` — Lấy tin nhắn bot
### `POST /vigo_ai/api/chat/chat_with_my_bot` — Gởi tin nhắn
Body:
```json
{ "message": "Xin chào", "session_id": "..." }
```

---

## 🔍 Tìm kiếm người duyệt

### `GET /api/res.users` — Tìm người dùng
| Param | Kiểu | Mô tả | Ví dụ |
|---|---|---|---|
| `query` | `String` | Fields: `'{id,name,login,job_title}'` | |
| `filter` | `String` | `'["\|",["name","ilike","An"],["code","ilike","An"]]'` | |
| `page` | `int` | Trang | `1` |
| `page_size` | `int` | Số item | `20` |

---

## 📋 Công việc (Tasks)

### `GET /hrm/api/my_tasks` — Công việc của tôi
### `GET /hrm/api/project_projects` — Danh sách dự án
### `GET /hrm/api/detail_task` — Chi tiết task
| Param | Kiểu | Mô tả |
|---|---|---|
| `project_id` | `int` | ID dự án |
| `task_id` | `int` | ID task |
| `system_registry_id` | `int` | ID hệ thống |

---

## 📈 Hồ sơ nhân sự (Employee Profile)

| Endpoint | Method | Mô tả |
|---|---|---|
| `/api/v1/employees/info` | POST | Thông tin cơ bản |
| `/api/v1/employees/assessments` | POST | Đánh giá |
| `/api/v1/employees/discipline` | POST | Kỷ luật |
| `/api/v1/employees/rewards` | POST | Khen thưởng |
| `/api/v1/employees/work-history` | POST | Lịch sử công tác |
| `/api/v1/employees/resume` | POST | Trích xuất hồ sơ |
| `/api/v1/assessments/detail` | POST | Chi tiết đánh giá |

Body chung cho các endpoint Profile:
```json
{ "employee_id": 1234, "system_registry_id": 1 }
```

---

## 🗂 Format chung của Odoo Domain Filter

```
'[["field","operator","value"]]'

// Ví dụ:
'[["state","=","confirm"]]'                    // bằng
'[["name","ilike","An"]]'                      // chứa
'[["date",">=","2024-06-01"]]'                 // lớn hơn hoặc bằng
'[["employee_id","in",[1234, 5678]]]'          // trong danh sách

// Kết hợp AND:
'[["state","=","confirm"],["employee_id","=",1234]]'

// Kết hợp OR:
'["|",["name","ilike","An"],["code","ilike","An"]]'
```
