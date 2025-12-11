# R8 specific rules for Kotlin metadata compatibility
-dontwarn kotlin.reflect.jvm.internal.**
-dontwarn kotlin.reflect.full.**
-dontwarn kotlin.jvm.internal.**
-dontwarn kotlin.**
-dontwarn kotlinx.**

# Completely skip Kotlin metadata processing
-dontwarn kotlin.Metadata
-ignorewarnings

# Keep all Kotlin metadata classes but don't process them
-keep class kotlin.Metadata { *; }
-keep class kotlin.jvm.** { *; }
-keep class kotlin.reflect.** { *; }

# Ignore all kotlinx metadata completely  
-dontwarn kotlinx.metadata.**
-keep class kotlinx.metadata.** { *; }

# Skip metadata for all kotlinx libraries
-dontwarn kotlinx.coroutines.**
-dontwarn kotlinx.serialization.**
-dontwarn kotlinx.parcelize.**

# Disable R8 kotlin metadata optimization
-keepattributes *Annotation*, InnerClasses, Signature, Exceptions