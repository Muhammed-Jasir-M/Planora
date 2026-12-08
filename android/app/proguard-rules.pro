# Keep Flutter wrapper & native plugin classes under R8 full mode
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep Gson/serialization models used by flutter_local_notifications
-keepattributes *Annotation*
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Flutter Play Store deferred components (unused in APK builds, referenced by io.flutter.embedding)
-dontwarn com.google.android.play.core.**
