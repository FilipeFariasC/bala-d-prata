plugins {
    java
    // Add Spring Boot and dependency management plugins with confirmed versions.
}

group = "__MODULE_PATH__"
version = "0.1.0-SNAPSHOT"

java {
    toolchain {
        languageVersion = JavaLanguageVersion.of(__VERSION__)
    }
}

repositories {
    mavenCentral()
}

dependencies {
    // Declare confirmed dependencies and BOMs here.
}

tasks.withType<Test>().configureEach {
    useJUnitPlatform()
}
