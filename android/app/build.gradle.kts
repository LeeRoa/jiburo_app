plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 프로젝트 루트의 .env를 읽는다 (Dart의 --dart-define-from-file=.env와 같은 파일).
val envValues: Map<String, String> = rootProject.projectDir.parentFile.resolve(".env")
    .takeIf { it.exists() }
    ?.readLines()
    ?.map { it.trim() }
    ?.filter { it.isNotEmpty() && !it.startsWith("#") && it.contains("=") }
    ?.associate { it.substringBefore("=").trim() to it.substringAfter("=").trim() }
    ?: emptyMap()

android {
    namespace = "com.ondo.jiburo.jiburo_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
//        jvmTarget = JavaVersion.VERSION_17.toString()
    }


    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.ondo.jiburo.jiburo_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // AndroidManifest.xml의 kakao${kakaoNativeAppKey} 스킴에 들어갈 값 (.env의 KAKAO_NATIVE_APP_KEY)
        val kakaoKey = envValues["KAKAO_NATIVE_APP_KEY"].orEmpty()
        if (kakaoKey.isBlank()) logger.warn("WARNING: .env의 KAKAO_NATIVE_APP_KEY가 비어 있습니다. 카카오 로그인 복귀가 동작하지 않습니다.")
        manifestPlaceholders["kakaoNativeAppKey"] = kakaoKey
    }

    // 디버그 키스토어 공유 (카카오 키 해시 통일)
    signingConfigs {
        getByName("debug") {
            storeFile = file("debug.keystore")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            // kakao 설정파일
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}
