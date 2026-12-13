import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "dz.usiflow.usiflow"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "dz.usiflow.usiflow"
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

    // Clé de signature stable (mises à jour sans désinstaller) : variables d'environnement
    // de la CI (secrets GitHub) ou android/key.properties en local. Jamais dans le dépôt.
    // Sans clé : signature de débogage (builds locaux de développement).
    val proprietesCle = Properties().apply {
        val f = rootProject.file("key.properties")
        if (f.exists()) FileInputStream(f).use { load(it) }
    }
    fun valeurCle(env: String, prop: String): String? =
        System.getenv(env)?.takeIf { it.isNotBlank() } ?: proprietesCle.getProperty(prop)?.takeIf { it.isNotBlank() }
    val fichierCle = valeurCle("USIFLOW_KEYSTORE_FILE", "storeFile")
    val motDePasseCle = valeurCle("USIFLOW_KEYSTORE_PASSWORD", "storePassword")
    val cleDisponible = fichierCle != null && motDePasseCle != null && file(fichierCle).exists()

    signingConfigs {
        if (cleDisponible) {
            create("usiflow") {
                storeFile = file(fichierCle!!)
                storePassword = motDePasseCle
                keyAlias = valeurCle("USIFLOW_KEY_ALIAS", "keyAlias") ?: "usiflow"
                keyPassword = valeurCle("USIFLOW_KEY_PASSWORD", "keyPassword") ?: motDePasseCle
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (cleDisponible) signingConfigs.getByName("usiflow") else signingConfigs.getByName("debug")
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
