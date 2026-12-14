# ProGuard / R8 rules for Pipe Bloom release builds.

# Keep Flutter embedding & plugin entry points.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep audioplayers Android plugin callbacks.
-keep class xyz.luan.audioplayers.** { *; }

# Suppress R8 warnings for optional Play Core deferred-component references in Flutter embedding.
-dontwarn com.google.android.play.core.**
