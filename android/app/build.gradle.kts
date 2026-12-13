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

// USB 케이블로 연결된 기기가 있으면 디버그 빌드 전에 adb reverse를 자동 실행 (실제 기기 → PC 서버 연결)
// 포트는 .env의 API_BASE_URL을 따르고, 주소에 포트가 없으면 8080을 쓴다
// 실패하면 원인을 보여주고 빌드를 멈춘다 (케이블로 연결된 기기가 없으면 그냥 넘어감)
// 윈도우에서 Gradle 한글 출력이 깨지므로 메시지는 영어로 쓴다
val adbReverse by tasks.registering {
    val port = Regex(":(\\d+)").find(envValues["API_BASE_URL"].orEmpty())?.groupValues?.get(1) ?: "8080"
    val adb = android.adbExecutable.absolutePath
    doLast {
        fun runAdb(vararg args: String): String {
            val (code, output) = try {
                val process = ProcessBuilder(adb, *args).redirectErrorStream(true).start()
                val text = process.inputStream.bufferedReader().readText().trim()
                process.waitFor() to text
            } catch (e: java.io.IOException) {
                throw GradleException("[adb reverse FAILED] Could not run adb.\nCause: ${e.message}", e)
            }
            if (code != 0) {
                throw GradleException("[adb reverse FAILED] adb ${args.joinToString(" ")}\nCause: $output")
            }
            return output
        }

        runAdb("devices").lines()
            .filter { "\t" in it }
            .map { it.substringBefore("\t") to it.substringAfter("\t").trim() }
            // 에뮬레이터와 무선 디버깅 기기는 제외하고 케이블로 연결된 기기만
            .filterNot { (id, _) -> id.startsWith("emulator-") || ":" in id || "_adb-tls-connect" in id }
            .forEach { (id, state) ->
                if (state != "device") {
                    val reason = when (state) {
                        "unauthorized" -> "USB debugging is not allowed. Accept the popup on the phone."
                        "offline" -> "The phone is not responding. Unplug and reconnect the cable."
                        else -> "Device state is '$state'."
                    }
                    throw GradleException("[adb reverse FAILED] device $id\nCause: $reason")
                }
                runAdb("-s", id, "reverse", "tcp:$port", "tcp:$port")
                logger.lifecycle("adb reverse connected: $id (port $port)")
            }
    }
}
tasks.matching { it.name == "preDebugBuild" }.configureEach { dependsOn(adbReverse) }
