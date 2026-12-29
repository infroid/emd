import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// `--dart-define=EMD_APP=nurse` makes the app of one job, with its own name, icon and place on the phone. Without it: all in one.
val staffApps = mapOf("owner" to "EMD Owner", "reception" to "EMD Reception", "doctor" to "EMD Doctor", "nurse" to "EMD Nurse")
val staffApp: String? =
    (findProperty("dart-defines") as String?).orEmpty().split(",").filter { it.isNotEmpty() }
        .map { String(Base64.getDecoder().decode(it)) }
        .firstOrNull { it.startsWith("EMD_APP=") }?.substringAfter("=")
require(staffApp == null || staffApp in staffApps) { "No staff app is called $staffApp. There are: ${staffApps.keys}" }

android {
    namespace = "com.easemydisease.emd_provider"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.easemydisease.emd_provider"
        if (staffApp != null) applicationIdSuffix = ".$staffApp"
        manifestPlaceholders["staffName"] = staffApps[staffApp] ?: "EMD Clinic"
        manifestPlaceholders["staffIcon"] = "@mipmap/ic_${staffApp ?: "launcher"}"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26 // Health Connect needs it
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
