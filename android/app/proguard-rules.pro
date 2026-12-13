# Flutter engine & plugin entry points
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# App native components
-keep class com.boilerplate.stop_doom_scrolling.** { *; }

# Google Mobile Ads / UMP SDK (additional rules are merged from AARs)
-dontwarn com.google.android.gms.**
-dontwarn javax.annotation.**
