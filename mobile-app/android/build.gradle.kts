allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")

    // Android Lint (CommentDetector) crashes on some plugin sources (mis. ExifDataCopier.java
    // di image_picker_android) saat task lintVitalAnalyzeRelease, sehingga build release gagal.
    // Lint bukan bagian dari artefak release, jadi cukup dimatikan untuk semua subproject plugin.
    tasks.matching {
        it.name.startsWith("lint") || it.name.startsWith("lintVital")
    }.configureEach {
        enabled = false
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
