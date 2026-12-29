# ---------------------------------------------------------------------------
# Aturan R8 / ProGuard untuk build release Armada (Flutter)
# ---------------------------------------------------------------------------

# --- Google ML Kit & Firebase Components -----------------------------------
# ML Kit memakai ServiceLoader / meta-data manifest + reflection untuk
# menemukan ComponentRegistrar (mis. CommonComponentRegistrar, TextRegistrar)
# lewat Firebase ComponentDiscoveryService. Tanpa keep rules, R8 me-obfuscate
# / menghapus kelas & konstruktor sehingga MlKitInitProvider crash saat app
# dibuka ("Unsatisfied dependency ... class wz").
-keep class com.google.mlkit.** { *; }
-keep interface com.google.mlkit.** { *; }
-keep class com.google.firebase.** { *; }
-keep interface com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keep interface com.google.android.gms.** { *; }
-keep class com.google_mlkit_commons.** { *; }
-keep class com.google_mlkit_text_recognition.** { *; }
-keep class com.google_mlkit_camera.** { *; }

# Jangan buang / obfuscate provider & service ML Kit yang dideklarasikan di
# manifest dan komponen yang di-resolve lewat nama kelas di meta-data.
-keep class com.google.mlkit.common.internal.MlKitInitProvider { *; }
-keep class com.google.mlkit.common.internal.MlKitComponentDiscoveryService { *; }
-keep class * extends com.google.firebase.components.ComponentRegistrar { *; }
-keep class * implements com.google.firebase.components.ComponentRegistrar { *; }
-keep class com.google.mlkit.common.sdkinternal.** { *; }
-keepclassmembers class * {
    @com.google.firebase.components.* <methods>;
    @com.google.firebase.components.* <fields>;
    @com.google.firebase.components.* <init>(...);
}

# Firebase Components menggunakan Constructor.newInstance & generics.
-keepattributes Signature,InnerClasses,EnclosingMethod,*Annotation*,Exceptions

# Referensi opsional yang tidak dibundel (hanya Latin yang tersedia).
-dontwarn com.google.mlkit.**
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# --- Flutter / plugin Android ----------------------------------------------
-dontwarn io.flutter.plugin.**

# --- Plugin aplikasi (open_filex, camera, image_picker, dll.) --------------
-keep class com.crazecoder.openfile.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class androidx.** { *; }
-keep class * extends android.app.Application { *; }
-keep class * extends android.app.Activity { *; }
