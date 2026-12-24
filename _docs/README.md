[Documentation Home](README.md)

---

# 📁 _docs

> **Purpose:** Top-level project repository root that organizes platform folders, Flutter app source, tests, packaging assets, and repository metadata for the TurquoiseMind application.
> 

![Organization: Hierarchical](https://img.shields.io/badge/Organization-Hierarchical-blue)

## 📑 Table of Contents


- [Overview](#overview)
- [Subdirectories](#subdirectories)
- [Dependencies](#dependencies)
- [Architecture Notes](#architecture-notes)

---

## Overview

This repository root contains project-wide metadata and configuration files (for example README.md, LICENSE, pubspec.yaml, .gitignore and other repository-level settings) alongside platform-specific subdirectories and the application's source tree. The root-level files provide legal/licensing information, dependency declarations and lockfile state (pubspec.yaml and pubspec.lock), repository configuration, and a high-level README and project structure document that orient contributors. Several additional root files (for example analysis_options.yaml and default_settings.json) hold linting and default configuration used by the codebase.

Below the root level are platform and language-specific subdirectories that implement the application and its delivery. The lib/ directory holds the application's Dart source including the Flutter entry point and Superwall SDK integration; android/, ios/, macos/, windows/, linux/ contain platform-specific build configuration and native runner code used when building for those targets; web/ contains the web entry HTML and static assets; test/ contains automated widget and unit tests that validate game controllers; packaging/ contains packaging and installer tooling scripts (with a linux/ subdirectory for multi-architecture installers). Together these components form a Flutter-based application whose source and platform integrations are coordinated from the root through the provided configuration and metadata files.


### File Organization

Root-level files include repository metadata, licensing, configuration, and dependency manifests. Platform and language-specific code is grouped into named subdirectories (lib, android, ios, macos, web, windows, linux) so platform concerns are isolated. Tests are under test/ and packaging/ holds installer tooling. This hierarchy keeps application source, native/platform runners, and packaging separate and discoverable.

## 📂 Subdirectories

This directory contains the following subdirectories:

### [📁 android](./android/README.md)

**Purpose:** Houses the Android Gradle configuration and module definitions for the project, coordinating plugin management and inclusion of the Flutter-integrated Android application module.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 lib](./lib/README.md)

**Purpose:** Holds the application's core Dart source code including the Flutter app entry point, Superwall SDK integration, shared models, services, and reusable widgets used by the app.

![Files: 2](https://img.shields.io/badge/Files-2-blue)

---

### [📁 test](./test/README.md)

**Purpose:** Holds automated Dart widget and unit tests that validate the behavior of multiple game controllers used by the application.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 web](./web/README.md)

**Purpose:** Houses the web application entry point and static assets for the TurquoiseMind web frontend, including the main HTML entry and asset files.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 packaging](./packaging/README.md)

**Purpose:** Contains packaging and installer tooling used to build distributable installers for TurquoiseMind across supported platforms, with a Linux-focused subdirectory providing scripts for multi-architecture installers.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 windows](./windows/README.md)

**Purpose:** Holds Windows-targeted native code, build configuration, and platform-specific runner and plugin registration sources used when building the application for Windows.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 linux](./linux/README.md)

**Purpose:** Contains the Linux-specific desktop support for the TurquoiseMind Flutter application, including the GTK/GApplication-based runner entrypoint and related build artifacts.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---
## Dependencies

### External Dependencies

| Dependency | Usage |
| --- | --- |
| `Dart/Flutter packages (declared in pubspec.yaml)` | Declared runtime and dev dependencies required by the app; used by the lib/ source and tests. |

### Internal Dependencies

| Dependency | Usage |
| --- | --- |
| `platform directories` | android/, ios/, macos/, windows/, linux/ provide native runners and configuration required to build platform-specific artifacts. |

## Architecture Notes

- The repository separates platform-specific native code and configuration into dedicated directories (android, web, linux, windows) while keeping the Flutter app source under lib/, enabling multi-platform builds from a single codebase.
- Tests are colocated under a top-level test/ directory that exercises both unit and widget behavior for core game controllers, allowing CI to run a consolidated test suite.

---

## Navigation

**↑ Parent Directory:** [Go up](../README.md)
**🔗 Related:** [android](./android/README.md) • [lib](./lib/README.md) • [test](./test/README.md) • [web](./web/README.md) • [packaging](./packaging/README.md)

---

*Generated by Woden Docbot*