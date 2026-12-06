# Version Catalogs

Version Catalogs centralize dependency and plugin coordinates and provide
type-safe accessors. They do **not** control dependency resolution.

## Structure

```toml
[versions]
junit = "5.11.0"
spring-boot = "3.4.0"

[libraries]
junit-jupiter = { module = "org.junit.jupiter:junit-jupiter", version.ref = "junit" }

[bundles]
test = ["junit-jupiter"]

[plugins]
spring-boot = { id = "org.springframework.boot", version.ref = "spring-boot" }
```

- Place in `gradle/libs.versions.toml`.
- Use stable aliases; rename deliberately because accessors are generated.
- Use bundles for cohesive groups used together.
- Share a catalog via included builds when multiple builds need the same coordinates.

## Usage

```kotlin
plugins {
    alias(libs.plugins.spring.boot)
}

dependencies {
    testImplementation(libs.junit.jupiter)
    testImplementation(libs.bundles.test)
}
```

## Catalogs vs platforms

- **Catalog:** one authoritative coordinate/version list; type-safe accessors.
  Does not affect transitive resolution.
- **Platform/BOM:** dependency constraints that recommend or enforce versions in
  the resolved graph.
- Use both when appropriate: catalog for known coordinates, platform for graph
  consistency. Do not use `strictly` in a catalog to pretend it is a platform.

## Review checklist

- [ ] No hard-coded versions repeated across modules.
- [ ] Aliases/bundles named by purpose, not arbitrary abbreviations.
- [ ] Platform/BOM imported where resolution consistency matters.
- [ ] Catalog changes reviewed as dependency changes.
