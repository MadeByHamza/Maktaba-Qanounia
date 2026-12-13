# Building the APK

What the build needs, what it fails with when a piece is missing, and the
versions this project was last built with. Written after a sandbox reset took
the toolchain with it and the build had to be rediscovered.

## What it needs

| Piece | Version last used | Why |
| --- | --- | --- |
| Flutter | 3.50.3, stable (framework `493b58a7f9`) | the SDK the app is written against |
| JDK | 17 (Temurin 17.0.21.1) | Android Gradle Plugin 9.3.1 and Gradle 9.5 both refuse to run on 11, which is what a stock Ubuntu image ships |
| Android SDK platform | 35 (36 also installed by the build) | `compileSdk = flutter.compileSdkVersion` |
| Build tools | 35.0.0 (36.0.0 also installed) | |
| NDK | 28.2.13676358 (r28c) | installed on the first build, needed by the Flutter engine |
| Platform tools | 37.0.3 | |
| Memory | more than 2 GB, no swap is not enough | see below |

The command line tools are the Google package `commandlinetools-linux-11076708`,
unpacked so that `sdkmanager` sits at `$ANDROID_HOME/cmdline-tools/latest/bin`.

`android/local.properties` carries the two paths and is not committed:

```
sdk.dir=/home/sandbox/android-sdk
flutter.sdk=/home/sandbox/fl/flutter
```

## The command

```
export JAVA_HOME=<jdk17>
export ANDROID_HOME=<sdk>        # ANDROID_SDK_ROOT to the same path
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$FLUTTER/bin:$PATH"
flutter build apk --release --target-platform android-arm64
```

The APK lands at `build/app/outputs/flutter-apk/app-release.apk`. It is copied
out and named `dostor-arm64-<short commit>.apk`, which is the name the earlier
builds were handed over under.

## Memory

This is the part that costs an evening if it is not written down. The build runs
Gradle, the Kotlin compiler and the Dart AOT compiler, and `android/gradle.properties`
asks for `-Xmx8G` because that is what a normal machine gives it.

On a 2 GB box with no swap the build dies with

```
FAILURE: Build failed with an exception.
* What went wrong:
Gradle build daemon disappeared unexpectedly (it may have been killed or may have crashed)
```

and `dmesg` shows the cause:

```
oom-kill: ... task=java ...
Out of memory: Killed process (java) ... anon-rss:1077200kB
```

Lowering the heap in `android/gradle.properties` (800 MB, in-process Kotlin, one
worker, no daemon) does not save it: the three compilers together still cross the
limit, and the same kill comes back. **Build on a machine with room for the
committed 8 GB setting.** Do not commit a smaller heap to work around a small
box; that changes the build for everyone to suit one machine.

## Checks before handing an APK over

1. `flutter analyze` clean, `flutter test` passing except the text guard, which
   reports the defects the extraction still carries by design.
2. The renders in `test/goldens/` are regenerated against the text that ships:
   `flutter test test/golden_test.dart --update-goldens`.
3. The article counts the APK shows come from the files, not from a constant:
   the home rows read `articles_base` (612 for the criminal code, with its 129
   sub-articles called out), and the reader's counter reads the stored entries.
