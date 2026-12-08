import java.util.Properties
import java.io.FileInputStream
import com.google.firebase.crashlytics.buildtools.gradle.CrashlyticsExtension

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing is read from android/key.properties (never committed — see
// android/key.properties.example). When that file or the keystore it points
// to is missing, the release build falls back to the debug keys so
// `flutter run --release` / CI builds keep working out of the box.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.educonnect.edu_connect"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Required by flutter_local_notifications (and some other plugins)
        // which use java.time / java 8+ APIs on minSdk levels that don't
        // natively support them.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Application ID for this app on the Play Store. Changing this after
        // a production release requires migrating to a new Play Store
        // listing, so it's deliberately kept stable rather than placeholder.
        applicationId = "com.educonnect.edu_connect"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Uses the real release keystore once android/key.properties exists;
            // otherwise falls back to the debug keys so the build never breaks.
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            // The installed Crashlytics Gradle plugin (2.8.1) predates Gradle 9 /
            // Groovy 4 and its mapping-file-upload task references a class
            // (groovy.util.XmlSlurper) that Groovy 4 removed, hard-failing
            // :app:uploadCrashlyticsMappingFileRelease on this Gradle version.
            // Disabling mapping upload only affects whether Crashlytics can
            // de-obfuscate stack traces in the Firebase console — crash
            // reporting itself still works; this can be re-enabled after
            // upgrading the Crashlytics Gradle plugin to v3+.
            configure<CrashlyticsExtension> {
                mappingFileUploadEnabled = false
            }
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
