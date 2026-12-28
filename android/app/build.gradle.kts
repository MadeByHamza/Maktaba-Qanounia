import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release key lives outside the repository, in android/key.properties, which
// is not committed. When it is absent the build falls back to the debug key so a
// fresh clone still runs; a build handed to a reader is the one signed with the
// release key, and the keystore is backed up with its properties file beside it.
// A test build installs beside the real app instead of over it: its own package
// id, its own label, and the debug key, so it cannot collide with the copy he
// already has and cannot need an uninstall. Turned on with -PdostorTestBuild=true.
val testBuild = (project.findProperty("dostorTestBuild") as String?) == "true"

val keyFile = rootProject.file("key.properties")
val keyProperties = Properties().apply {
    if (keyFile.exists()) {
        keyFile.inputStream().use { load(it) }
    }
}

android {
    namespace = "ma.maktabaqanounia.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = if (testBuild) "ma.maktabaqanounia.app.test" else "ma.maktabaqanounia.app"
        // The launcher label comes from here so a test build is named as one.
        manifestPlaceholders["appLabel"] =
            if (testBuild) "المكتبة القانونية (تجربة)" else "المكتبة القانونية"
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

    signingConfigs {
        if (keyFile.exists()) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // A test build is signed with the debug key on purpose: it is a
            // different package, so nothing has to match what is installed.
            signingConfig = if (testBuild) {
                signingConfigs.getByName("debug")
            } else if (keyFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
