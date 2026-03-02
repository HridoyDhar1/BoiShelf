# Firebase
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.firebase.** { *; }
-keep class org.apache.commons.logging.** { *; }
-keep class android.support.v4.app.** { *; }
-keep interface android.support.v4.app.** { *; }

# Google ML Kit Text Recognition - Keep language-specific classes
-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.mlkit.vision.text.chinese.** { *; }
-keep class com.google.mlkit.vision.text.devanagari.** { *; }
-keep class com.google.mlkit.vision.text.japanese.** { *; }
-keep class com.google.mlkit.vision.text.korean.** { *; }

# TensorFlow Lite - Keep GPU delegate classes
-keep class org.tensorflow.lite.** { *; }
-keep class org.tensorflow.lite.gpu.** { *; }

# Google Play Services
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Cloud Vision API
-keep class com.google.api.** { *; }

# Proguard configurations that might be needed
-dontwarn sun.misc.**
-dontwarn com.google.common.**
-dontwarn java.lang.invoke.**

# Keep BuildConfig
-keep class **.BuildConfig { *; }

# Keep R classes
-keepclassmembers class **.R$* {
    public static <fields>;
}
