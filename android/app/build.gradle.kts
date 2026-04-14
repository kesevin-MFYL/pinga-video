plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.bxrhhy.pinga_video"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.bxrhhy.pinga_video"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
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

    packagingOptions {
        pickFirst("lib/arm64-v8a/libaosl.so")
        pickFirst("lib/armeabi-v7a/libaosl.so")
        pickFirst("lib/x86/libaosl.so")
        pickFirst("lib/x86_64/libaosl.so")
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("io.agora.infra:aosl:1.2.13")

    val devFile = rootDir.parentFile.resolve("android/.plugin_dev")
    if (devFile.exists()) {
        implementation(fileTree("dir" to rootDir.parentFile.resolve("android/libs"), "include" to listOf("*.aar")))
    }

    implementation("com.banuba.sdk:banuba_sdk:1.17.+")
    implementation("com.banuba.sdk.android:agora-extension:1.5.+")
}

// Add the lines below to copy effects into App:
tasks.register<Copy>("copyEffects") {
    from("../../assets/effects")
    into("src/main/assets/bnb-resources/effects")
}

gradle.projectsEvaluated {
    tasks.named("preBuild") {
        dependsOn(tasks.named("copyEffects"))
    }
}
