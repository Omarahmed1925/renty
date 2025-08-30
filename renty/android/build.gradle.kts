// --- Plugins must be first in the file ---
plugins {
    id("com.android.application") apply false
    id("com.android.library") apply false
    id("org.jetbrains.kotlin.android") apply false
    // No explicit version to avoid classpath conflicts (use the one already on classpath)
    id("com.google.gms.google-services") apply false
}

// Repos for all modules
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Optional: custom build directory location
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    // If needed, ensure ':app' is evaluated
    evaluationDependsOn(":app")
}

// Clean task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
