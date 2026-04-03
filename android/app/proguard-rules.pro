# Retrofit & Gson
-keep class retrofit2.** { *; }
-keep class com.google.gson.** { *; }
-keep class com.google.firebase.** { *; }
-keepattributes Signature
# TFLite GPU delegate
-keep class org.tensorflow.** { *; }
-dontwarn org.tensorflow.**

# ML Kit
-keep class com.google.mlkit.** { *; }
-dontwarn com.google.mlkit.**