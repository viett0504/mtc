# Liveness Detection Workflow (Face Check‑In)

> **Mục tiêu**: Mô tả đầy đủ luồng hoạt động Face Check‑In có liveness (anti‑spoofing), tập trung vào realtime performance, các điểm rủi ro trên Android máy yếu, và nguyên nhân gây treo UI.

---

## PHASE 1: KHỞI TẠO (Init)

**Trigger**: User mở màn hình Face Check‑In

### init(isRegister, strCompany)

- `guideText = "Đưa khuôn mặt vào khung hình"`

- Chạy **song song 3 tasks**:

  1. **liveness.loadModel()**

     - Load TFLite model vào RAM (≈ 50–100MB)
     - ⚠️ Model **không dispose**, giữ suốt vòng đời màn hình

  2. **locationService.getLocationWithRetry()**

     - Lấy GPS
     - Cache vào `cachedPosition`

  3. **\_parseCompanyLocations(strCompany)**

     - Parse JSON → `List<AttendanceLocation>`

- `_updateAddressWithCache()`

  - Reverse geocoding → `addressMap`

---

## PHASE 2: BẮT ĐẦU REALTIME TRACKING

### startRealtimeFaceValidation(cam)

**Reset state**:

- `_isValidating = true`
- `isFaceValid = false`
- `_faceHistory.clear()`
- `isLivenessActive = false`
- `currentChallenge = null`
- `_hasDetectedBlink = false`
- `_eyeStateHistory.clear()`

**Reset optimization**:

- `_isProcessingFrame = false`
- `_skippedFrames = 0`
- `_currentInterval = 300ms`

**Camera**:

- `cam.startImageStream(image → _handleImageStream(image, cam))`

**Timers**:

- `_validationTimer` (300ms) → `_performRealtimeValidationOptimized()`
- `_noFaceTimer` (500ms) → timeout không thấy mặt
- `_countdownTimer` (chưa start)

---

## PHASE 3: REALTIME LOOP (≈30 FPS)

### Camera Stream → \_handleImageStream(image)

- Nếu `_isProcessingFrame` → skip
- Nếu < 100ms từ frame trước → throttle
- Lưu frame mới nhất vào `_latestImage`

### \_performRealtimeValidationOptimized()

- Guard:

  - `_latestImage == null` → return
  - `_isProcessingFrame == true` → return

- `_isProcessingFrame = true`

#### Build InputImage

- **Android**: `compute(_buildInputImageAndroidIsolate)`
  ⏱ 100–400ms
- **iOS**: build trực tiếp
  ⏱ 5–20ms

#### Detect Faces (ML Kit)

- `_detector.processImage(inputImage)`

- Timeout: 500ms

- ⏱ 50–300ms

- `_processFaceDetectionResult(faces)`

- `_trackPerformance()` → adaptive interval

- `_isProcessingFrame = false`

---

## PHASE 4: FACE QUALITY & LIVENESS CHALLENGE

### \_processFaceDetectionResult(faces)

**Guard**:

- Không có mặt → hướng dẫn lại
- > 1 khuôn mặt → reset

**Check chất lượng**:

- Mắt mở / phát hiện đủ mắt
- Khuôn mặt đủ lớn
- Không nghiêng / quay quá giới hạn

**Tracking state**:

- Tạo `FaceTrackingState`
- Push vào `_faceHistory` (max 30 frames)

**Phân nhánh**:

- `_isCountingDown` → `_checkAntiSpoofing()`
- `!isLivenessActive` → `_checkReadyForLiveness()`
- else → `_validateLivenessAction()`

### Liveness Challenge

- Random 1 trong 3:

  - Blink
  - Turn Left
  - Turn Right

- Timeout: 10s
- Progress‑based validation

---

## PHASE 5: COUNTDOWN & ANTI‑SPOOFING

### Countdown

- 3 → 2 → 1
- Trong lúc đếm ngược: vẫn check anti‑spoofing mỗi frame

### Anti‑Spoofing Checks

1. **Frozen frame** (yaw/pitch std < threshold)
2. **Uniform movement** (video loop)
3. **Too fast movement** (>30° trong 3 frames)

Fail → reset về realtime loop

---

## PHASE 6: CAPTURE & PROCESS (ĐIỂM NGUY HIỂM)

### capturePhoto()

1. `stopRealtimeFaceValidation()`

   - Cancel timers
   - Stop camera stream (async)

2. ⚠️ **Rủi ro lớn**:

   - Isolate xử lý frame **chưa xong**
   - Camera vừa stop → gọi `takePicture()` ngay
   - → **Deadlock / Crash / Freeze**

3. Image processing (MAIN THREAD):

   - decode / resize / encode (≈ 950ms)
   - crop / enhance / resize / encode (≈ 1150ms)

➡️ **Tổng blocking UI ≈ 2–4 giây trên máy yếu**

4. Detect face lại (ML Kit)
5. Crop & enhance lần cuối

---

## PHASE 7A: ĐĂNG KÝ KHUÔN MẶT

- Navigate ResultScreen
- User xác nhận
- Upload/register face

⚠️ Vấn đề tồn đọng:

- Không dispose `_detector`
- Không dispose liveness model
- Không cleanup temp files

---

## KẾT LUẬN KỸ THUẬT

- **Nguyên nhân treo Android máy yếu không phải do liveness FAIL**
- Mà do:

  - Blocking main thread quá lâu
  - Camera lifecycle + isolate race condition
  - Không cleanup tài nguyên nặng

**Check thiết bị chỉ là phụ trợ** → giải pháp chính là **kiến trúc chịu tải máy yếu**.
