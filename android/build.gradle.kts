import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension

plugins {
    id("org.jetbrains.kotlin.android") apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Plugins such as sensors_plus set Java to 17 and leave Kotlin unset.
// Kotlin then follows the Gradle JDK, which is 21 on this machine, and the build fails.
subprojects {
    val alignKotlinToJava17 = {
        extensions.configure<KotlinAndroidProjectExtension>("kotlin") {
            compilerOptions.jvmTarget.set(JvmTarget.JVM_17)
        }
    }
    pluginManager.withPlugin("org.jetbrains.kotlin.android") { alignKotlinToJava17() }
    pluginManager.withPlugin("kotlin-android") { alignKotlinToJava17() }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
