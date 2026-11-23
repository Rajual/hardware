# [FEATURE: platform_channels] Reglas R8 / ProGuard para Direct Native Interop (package:jni / jnigen)
# Evita que R8 elimine clases o métodos accedidos únicamente desde Dart vía JNI.
-keep class com.github.dart_lang.jni.** { *; }
-keep class android.os.Build { *; }
-keep class android.os.Build$VERSION { *; }
