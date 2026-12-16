import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing for Google Play. Create android/key.properties (never commit
// it) with storeFile, storePassword, keyAlias and keyPassword; see
// docs/PUBLISHING.md. Without it, release builds use the debug key so they
// can still be installed for testing, but Play will reject them.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasUploadKey = keystoreProperties.getProperty("storeFile") != null

android {
    namespace = "com.jslab.firstprinciples.js_first_principles_dom_lab"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.jslab.firstprinciples.js_first_principles_dom_lab"
        // Minimum practical API level for Flutter 3.50.3 and androidx.webkit:webkit.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasUploadKey) {
            create("upload") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (hasUploadKey) "upload" else "debug")
            // Added to Flutter's own R8 rules; see the file for why.
            proguardFiles("proguard-rules.pro")
        }
    }

    lint {
        // The release lint pass crashes inside lint itself (NoSuchMethodError
        // in its JavaDoc parser) while scanning some plugin modules. It only
        // reports warnings, so skip it for release builds; run
        // `./gradlew lint` separately when needed.
        checkReleaseBuilds = false
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("androidx.webkit:webkit:1.15.0")
}

flutter {
    source = "../.."
}
