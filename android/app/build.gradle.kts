import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Upload key for Google Play. CI passes it through environment variables
// (see .github/workflows/release.yml); locally it can live in
// android/key.properties, which is git-ignored. See docs/RELEASE.md.
val keyProperties =
    Properties().apply {
        val file = rootProject.file("key.properties")
        if (file.exists()) file.inputStream().use { load(it) }
    }

fun signingValue(
    property: String,
    env: String,
): String? = keyProperties.getProperty(property) ?: System.getenv(env)

val uploadStoreFile = signingValue("storeFile", "PAYRENT_KEYSTORE_PATH")

// A design preview installs next to the regular app under its own id and
// name: `flutter build apk --android-project-arg=payrentPreview=l`.
// See .github/workflows/design-preview.yml.
val designPreview = (project.findProperty("payrentPreview") as String?)?.takeIf { it.isNotBlank() }

android {
    namespace = "app.payrent"
    // flutter_local_notifications needs API 37 to compile against.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications uses java.time on older Android.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Final before the first Google Play upload: it can never change after.
        applicationId = "app.payrent"
        // Android 7.0, see docs/SPEC.md.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        if (designPreview != null) {
            applicationIdSuffix = ".preview.$designPreview"
            versionNameSuffix = "-$designPreview"
            manifestPlaceholders["appLabel"] = "PayRent ${designPreview.uppercase()}"
        } else {
            manifestPlaceholders["appLabel"] = "PayRent"
        }
    }

    signingConfigs {
        if (uploadStoreFile != null) {
            create("upload") {
                storeFile = file(uploadStoreFile)
                storePassword = signingValue("storePassword", "PAYRENT_KEYSTORE_PASSWORD")
                keyAlias = signingValue("keyAlias", "PAYRENT_KEY_ALIAS")
                keyPassword = signingValue("keyPassword", "PAYRENT_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Without an upload key, debug keys keep `flutter run --release`
            // working; such a build can't go to Google Play.
            signingConfig =
                signingConfigs.findByName("upload") ?: signingConfigs.getByName("debug")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // AppCompat launch theme: the app lock's biometric prompt crashes on
    // Android 8 and older without one (local_auth).
    implementation("androidx.appcompat:appcompat:1.7.1")
}
