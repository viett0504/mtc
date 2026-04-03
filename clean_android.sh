#!/bin/bash
echo "Cleaning Flutter & Android build environment..."

# Xóa build Flutter
flutter clean

# Xóa thư mục build của Android
rm -rf android/.gradle
rm -rf android/build
rm -rf android/app/build

# Xóa cache Gradle trong user (cẩn thận, sẽ tải lại toàn bộ dependency khi build lại)
# uncomment nếu cần thiết
# rm -rf ~/.gradle/caches/
# rm -rf ~/.gradle/wrapper/

# Tải lại dependency
flutter pub get

echo "Clean completed! Now try: flutter run"
