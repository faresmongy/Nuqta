plugins {
    id("com.android.application")
    // The Kotlin plugin must be applied for the kotlin { compilerOptions } block below.
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.faresmongy.farismath"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.faresmongy.farismath"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // التوقيع يُقرأ من متغيّرات البيئة، فلا يُحفظ أي مفتاح أو كلمة مرور في git.
    // لو لم تكن المتغيّرات موجودة (بناء محلي بلا مفتاح) يرجع البناء إلى مفتاح
    // التصحيح حتى يظل `flutter run --release` يعمل.
    signingConfigs {
        create("release") {
            val storePath = System.getenv("NUQTA_KEYSTORE_PATH")
            val storePassword = System.getenv("NUQTA_KEYSTORE_PASSWORD")
            val keyAlias = System.getenv("NUQTA_KEY_ALIAS")
            val keyPassword = System.getenv("NUQTA_KEY_PASSWORD")
            if (!storePath.isNullOrBlank() && !storePassword.isNullOrBlank() && !keyAlias.isNullOrBlank() && !keyPassword.isNullOrBlank()) {
                storeFile = file(storePath)
                this.storePassword = storePassword
                this.keyAlias = keyAlias
                this.keyPassword = keyPassword
            }
        }
    }

    buildTypes {
        release {
            val hasReleaseKey = !System.getenv("NUQTA_KEYSTORE_PATH").isNullOrBlank()
            signingConfig = if (hasReleaseKey) signingConfigs.getByName("release") else signingConfigs.getByName("debug")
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
