# Flutter uses reflection extensively. Keep all Flutter-related classes.
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.embedding.engine.** { *; }
-keep class io.flutter.embedding.android.** { *; }

# Keep flutter_svg SVG rendering (androidsvg library).
-keep class com.caverock.androidsvg.** { *; }

# Keep video_player_android plugin platform implementation.
-keep class io.flutter.plugins.videoplayer.** { *; }
-keep class io.flutter.plugins.camera.** { *; }

# Keep Flutter plugin registrant and generated registrations.
-keep class io.flutter.plugins.** { *; }
-keep class **.GeneratedPluginRegistrant { *; }

# Keep all classes used by the video_player plugin (ExoPlayer / Media3).
-keep class com.google.android.exoplayer2.** { *; }
-keep class com.google.android.exoplayer2.ext.** { *; }
-keep class com.google.android.exoplayer2.source.** { *; }
-keep class com.google.android.exoplayer2.trackselection.** { *; }
-keep class com.google.android.exoplayer2.ui.** { *; }
-keep class com.google.android.exoplayer2.upstream.** { *; }
-keep class com.google.android.exoplayer2.util.** { *; }
-keep class com.google.android.exoplayer2.decoder.** { *; }
-keep class com.google.android.exoplayer2.metadata.** { *; }
-keep class com.google.android.exoplayer2.audio.** { *; }
-keep class com.google.android.exoplayer2.video.** { *; }
-keep class com.google.android.exoplayer2.drm.** { *; }
-keep class com.google.android.exoplayer2.text.** { *; }
-keep class com.google.android.exoplayer2.offline.** { *; }
-keep class androidx.media3.** { *; }
-keep class androidx.media3.common.** { *; }
-keep class androidx.media3.exoplayer.** { *; }
-keep class androidx.media3.ui.** { *; }
-keep class androidx.media3.datasource.** { *; }
-keep class androidx.media3.decoder.** { *; }

# Keep all classes from google_sign_in, flutter_secure_storage, shared_preferences.
-keep class com.google.android.gms.** { *; }
-keep class com.google.firebase.** { *; }
-keep class net.sqlcipher.** { *; }
-keep class androidx.security.** { *; }

# Keep generic model classes used by Gson/JSON serialization.
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Keep native method names.
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep all application classes (net.eduverseapp.platform).
-keep class net.eduverseapp.platform.** { *; }

# Keep all classes that implement Serializable/Parcelable (used by Flutter channels).
-keepclassmembers class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    !static !transient <fields>;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Keep play-core split install classes (referenced by Flutter's deferred components).
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }

# Suppress warnings for missing play-core classes (not bundled by default).
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.SplitInstallException
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManager
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManagerFactory
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest$Builder
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest
-dontwarn com.google.android.play.core.splitinstall.SplitInstallSessionState
-dontwarn com.google.android.play.core.splitinstall.SplitInstallStateUpdatedListener
-dontwarn com.google.android.play.core.tasks.OnFailureListener
-dontwarn com.google.android.play.core.tasks.OnSuccessListener
-dontwarn com.google.android.play.core.tasks.Task