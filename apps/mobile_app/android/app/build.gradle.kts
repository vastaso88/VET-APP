import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing, in order of precedence:
//  1. CI distribution key (ANDROID_KEYSTORE_* variables, all four together) so tester
//     APKs can update an existing installation;
//  2. android/key.properties (git-ignored, created and kept by the owner - never
//     committed): storeFile (path relative to this app/ folder), storePassword,
//     keyAlias, keyPassword;
//  3. the debug key, so `flutter run --release` keeps working.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

val releaseStorePath = System.getenv("ANDROID_KEYSTORE_PATH")
val releaseSigningVariables = listOf(
    "ANDROID_KEYSTORE_PATH", "ANDROID_KEYSTORE_PASSWORD", "ANDROID_KEY_ALIAS", "ANDROID_KEY_PASSWORD",
)
val hasReleaseSigning = releaseSigningVariables.any { !System.getenv(it).isNullOrBlank() }
if (hasReleaseSigning) {
    require(releaseSigningVariables.all { !System.getenv(it).isNullOrBlank() }) {
        "All ANDROID_KEYSTORE signing variables must be provided together."
    }
    require(file(releaseStorePath!!).isFile) { "ANDROID_KEYSTORE_PATH must point to a keystore." }
}

android {
    namespace = "com.vetapp.vetapp"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Required by flutter_local_notifications' scheduled notifications.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.vetapp.vetapp"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["mainActivityCategory"] = "android.intent.category.LAUNCHER"
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("distribution") {
                storeFile = file(releaseStorePath!!)
                storePassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("ANDROID_KEY_ALIAS")
                keyPassword = System.getenv("ANDROID_KEY_PASSWORD")
            }
        }
    }

    // Three apps that live side by side on one phone, one per track. `prod`
    // keeps the original application id (the future Play Store listing); the
    // others add a suffix so they install next to it. Not called "main": that
    // would collide with the `main` source set. Always build with --flavor,
    // see docs/runbooks/android_flavors.md.
    buildFeatures {
        // Per-flavor app_name (see productFlavors below).
        resValues = true
    }

    flavorDimensions += "track"
    productFlavors {
        create("prod") {
            dimension = "track"
            resValue("string", "app_name", "Quokka")
            // Its launcher entries are the aliases with the icon of the holidays
            // (src/seasonal/AndroidManifest.xml). INFO is what Android looks for first when
            // asked how to open an app: always the activity, whichever alias is on.
            manifestPlaceholders["mainActivityCategory"] = "android.intent.category.INFO"
        }
        create("francesco") {
            dimension = "track"
            applicationIdSuffix = ".francesco"
            resValue("string", "app_name", "Quokka Francesco")
            // As prod.
            manifestPlaceholders["mainActivityCategory"] = "android.intent.category.INFO"
        }
        create("roberto") {
            dimension = "track"
            applicationIdSuffix = ".roberto"
            resValue("string", "app_name", "Quokka Roberto")
        }
    }

    // The aliases and icons of the holidays; each flavor has its own drawings of them.
    sourceSets {
        for (flavor in listOf("prod", "francesco")) {
            getByName(flavor) {
                manifest.srcFile("src/seasonal/AndroidManifest.xml")
                res.srcDir("src/seasonal/res")
            }
        }
    }

    signingConfigs {
        if (keystoreProperties.getProperty("storeFile") != null) {
            create("release") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // CI distribution key when supplied, else the owner's key.properties key.
            // The debug key is only used when explicitly asked for
            // (`-PallowDebugSigning=true`, local `flutter run --release`): a
            // release APK silently signed with the public debug key could be
            // handed to testers and never updated afterwards.
            val releaseSigning = signingConfigs.findByName(if (hasReleaseSigning) "distribution" else "release")
            val allowDebugSigning = (project.findProperty("allowDebugSigning") as String?) == "true"
            signingConfig = releaseSigning ?: if (allowDebugSigning) {
                logger.warn("WARNING: release build signed with the DEBUG key (allowDebugSigning=true)")
                signingConfigs.getByName("debug")
            } else {
                throw GradleException(
                    "No release signing key: provide android/key.properties or the ANDROID_KEYSTORE_* " +
                        "environment, or pass -PallowDebugSigning=true for a local test build."
                )
            }
            // R8 shrinks release builds: keep what plugins reach by reflection.
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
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

// Never treat the JNI merge step as up to date. On 2026-11-23 a collaudo APK was packaged with the
// previous build's libapp.so (merged_jni_libs kept its old output while the freshly compiled
// Dart code sat in intermediates/flutter/<variant>/jniLibs), so the tester app silently lacked
// the newest strings. Re-running this step is cheap; shipping stale Dart code is not.
tasks.matching { it.name.startsWith("merge") && it.name.endsWith("JniLibFolders") }.configureEach {
    outputs.upToDateWhen { false }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    testImplementation("junit:junit:4.13.2")
    // The one inside Android is only a stub in tests that run on the PC.
    testImplementation("org.json:json:20180813")
}
