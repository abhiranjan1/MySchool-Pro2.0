# EduConnect release build R8/ProGuard rules.
#
# Flutter's own Gradle plugin already contributes rules that keep its
# embedding classes safe. The rules below cover the plugins this app ships
# with that are known to need keep rules under R8 full-mode minification.

# Firebase / Google Play services — keep model classes used by Firestore's
# reflective (de)serialization.
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Hive generated adapters (reflection-based lookups by type name).
-keep class **$*Adapter { *; }

# Razorpay checkout bridge calls back into Dart via reflection-free channels,
# but its own SDK classes still need to survive shrinking.
-keep class com.razorpay.** { *; }
-dontwarn com.razorpay.**
-keepattributes JavascriptInterface
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# Keep annotations and generic signatures needed by Firestore reflection.
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes EnclosingMethod
-keepattributes InnerClasses
