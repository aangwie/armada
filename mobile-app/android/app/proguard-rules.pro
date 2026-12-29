# google_mlkit_text_recognition hanya menyertakan model Latin secara runtime,
# sedangkan script Jepang/Korea/China/Devanagari dideklarasikan compileOnly.
# Abaikan peringatan kelas yang memang tidak dibundel saat R8 minify release.
-dontwarn com.google.mlkit.vision.text.**
-dontwarn com.google.mlkit.**
-keep class com.google_mlkit_text_recognition.** { *; }
-keep class com.google.mlkit.vision.text.** { *; }
