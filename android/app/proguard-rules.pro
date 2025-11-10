# Add this rule to keep EVERYTHING - this is a nuclear option but will fix crashes
-keep class ** { *; }

# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# AdMob
-keep class com.google.android.gms.ads.** { *; }
-keep public class com.google.android.gms.common.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }

# Keep Serializable classes and their members
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Uncomment the following if you're using Kotlin reflection
-keepclassmembers class **.*$WhenMappings {
    <fields>;
}
-keepclassmembers class kotlin.Metadata {
    public <methods>;
}

# For permissions
-keep class com.google.android.** { *; }

# Keep all model classes that might be accessed via reflection
-keep class ** implements java.io.Serializable { *; }
-keep class ** implements android.os.Parcelable { *; }

# Debug only
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Google Mobile Ads
-keep class com.google.android.gms.ads.** { *; }

# Keep Play Core classes
-keep class com.google.android.play.core.** { *; }

# keep other libraries used by your app
-keep class androidx.** { *; }
-keep class com.google.** { *; }

# Firebase
-keep class com.firebase.** { *; }
-keep class org.apache.** { *; }
-keepnames class com.fasterxml.jackson.** { *; }
-keepnames class javax.servlet.** { *; }
-keepnames class org.ietf.jgss.** { *; }
-dontwarn org.w3c.dom.**
-dontwarn org.joda.time.**
-dontwarn org.shaded.apache.**
-dontwarn org.ietf.jgss.** 