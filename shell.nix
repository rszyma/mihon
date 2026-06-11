{
  pkgs ? import <nixpkgs> { },
}:

# Commands:
# NIXPKGS_ACCEPT_ANDROID_SDK_LICENSE=1 NIXPKGS_ALLOW_UNFREE=1 nix-shell --impure
# .share/gradle/bin/gradlew assembleDebug
# .share/gradle/bin/gradlew installDebug
# .share/gradle/bin/gradlew installPreview  # install optimized build
# adb install app/build/outputs/apk/release/app-arm64-v8a-release-unsigned.apk

let
  android = pkgs.androidenv.composeAndroidPackages {
    platformVersions = [
      "35"
      "36"
      "37" # required, I think
    ];
    buildToolsVersions = [
      "35.0.0"
      "36.0.0" # required, I think
      "37.0.0"
    ];

    abiVersions = [
      "arm64-v8a"
      "x86_64"
    ];
  };
  java = pkgs.jdk21;
  gradle = pkgs.gradle_9.override { inherit java; };
  kotlin = pkgs.kotlin.override { jre = java; };

in
pkgs.mkShell rec {
  packages = with pkgs; [
    java
    gradle

    android.platform-tools
    android.androidsdk

    kotlin
    kotlin-language-server
  ];

  ANDROID_HOME = "${android.androidsdk}/libexec/android-sdk";
  ANDROID_SDK_ROOT = "${android.androidsdk}/libexec/android-sdk";
  JAVA_HOME = java;
  GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${ANDROID_SDK_ROOT}/build-tools/36.0.0/aapt2";

  shellHook = ''
    export BASE_DIR=$(pwd)
    mkdir -p $BASE_DIR/.share
    echo "*" > $BASE_DIR/.share/.gitignore

    if [ -L "$BASE_DIR/.share/java" ]; then
      unlink "$BASE_DIR/.share/java"
    fi
    ln -sf ${java}/lib/openjdk $BASE_DIR/.share/java

    if [ -L "$BASE_DIR/.share/gradle" ]; then
      unlink "$BASE_DIR/.share/gradle"
    fi
    ln -sf ${gradle}/libexec/gradle $BASE_DIR/.share/gradle
    export GRADLE_HOME="$BASE_DIR/.share/gradle"

    echo "Android SDK: $ANDROID_SDK_ROOT"
    echo "Java: $JAVA_HOME"
  '';
}
