# Add any custom ProGuard rules here.
# For more information about R8, please visit:
# https://developer.android.com/tools/building/shrink-code

# Keep all classes and members in the TensorFlow Lite GPU package.
# This prevents R8 from removing classes that are used via reflection.

-keep class org.tensorflow.lite.** { *; }

-keep class org.tensorflow.lite.gpu.** { *; }
-dontwarn org.tensorflow.lite.gpu.**
-keep public class * extends org.tensorflow.lite.Delegate