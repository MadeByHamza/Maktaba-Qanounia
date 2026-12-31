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
// A test build installs beside the app the reader already has: its own package
// id, its own label, and the debug key. Without it a build carrying the real
// package id and a debug signature can only be installed after an uninstall of
// the real app, which throws its data away. The release workflow passes
// -PdostorTestBuild=true, which Gradle receives as ORG_GRADLE_PROJECT_.
val testBuild = (project.findProperty("dostorTestBuild") ?: "false")
    .toString().toBoolean()

val keyFile = rootProject.file("key.properties")
val keyProperties = Properties().apply {
    if (keyFile.exists()) {
        keyFile.inputStream().use { load(it) }
    }
}

android {
    namespace = "ma.dostor.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = if (testBuild) "ma.dostor.app.test" else "ma.dostor.app"
        // The launcher label is a placeholder so a test build can say it is one.
        manifestPlaceholders["appLabel"] =
            if (testBuild) "المكتبة (تجربة)" else "المكتبة القانونية"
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
            signingConfig = when {
                testBuild -> signingConfigs.getByName("debug")
                keyFile.exists() -> signingConfigs.getByName("release")
                else -> signingConfigs.getByName("debug")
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
