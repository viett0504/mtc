#!/bin/bash

# -------------------------------
# 🧱 Cấu hình
PACKAGE_NAME="face_checkin_library"
VERSION="1.0.0"
OUTPUT="../${PACKAGE_NAME}-${VERSION}.tar.gz"
# -------------------------------

echo "🚀 Đang chạy flutter pub get..."
fvm flutter pub get

echo "✅ Kiểm tra pubspec.yaml..."
fvm dart pub publish --dry-run

echo "📦 Đóng gói thư viện thành: $OUTPUT"

# Xóa file cũ nếu đã tồn tại
if [ -f "$OUTPUT" ]; then
    echo "⚠️ Đã tồn tại file $OUTPUT, đang xóa..."
    rm "$OUTPUT"
fi

# Đóng gói loại trừ thư mục không cần
tar --exclude=build \
    --exclude=.dart_tool \
    --exclude=.fvm \
    --exclude=.git \
    -czf "$OUTPUT" .

echo "🎉 Đóng gói hoàn tất: $OUTPUT"
