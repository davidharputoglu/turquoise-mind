[Documentation Home](README.md)

---

# 📁 _docs

> **Purpose:** Top-level project index describing the repository layout, key root-level artifacts, and how primary subdirectories (lib, test, web, platform folders) relate to the application and its build/test workflows.
> 

![Organization: Hierarchical](https://img.shields.io/badge/Organization-Hierarchical-blue)

## 📑 Table of Contents


- [Overview](#overview)
- [Subdirectories](#subdirectories)
- [Dependencies](#dependencies)
- [Architecture Notes](#architecture-notes)

---

## Overview

This repository root holds project metadata and coordination files plus several platform and source subdirectories. At the root there are project-level files such as README.md, LICENSE, pubspec.yaml, pubspec.lock, .gitignore, analysis_options.yaml and other configuration and metadata that govern project licensing, package dependencies, linting, and editor tooling. These root files serve as the entry point for developers to learn about the project, install dependencies, and configure IDEs and CI.

Beneath the root, the repository is organized into focused subdirectories: lib/ contains the core application source including the Flutter app entry point and Superwall SDK integration; test/ holds automated Dart widget and unit tests that validate multiple game controllers; web/ contains the web entry point and static assets; platform-specific folders (android/, ios/, linux/, macos/, windows/) contain native platform build and runner sources; packaging/ contains installer and packaging scripts. Together these components provide the full application source, platform runners, assets, and test coverage required to build, run, and package the application across supported targets.


### File Organization

Top-level files provide repository metadata and configuration (license, package manifests, CI/editor config). Source code and runtime artifacts live in language- and purpose-specific subdirectories: lib/ for core Dart/Flutter source, web/ for web entry and assets, test/ for automated tests, and platform folders for OS-specific runners and packaging. This separation keeps runtime code, tests, static assets, and platform packaging concerns isolated and discoverable.

## 📂 Subdirectories

This directory contains the following subdirectories:

### [📁 lib](./lib/README.md)

**Purpose:** Holds the application's core Dart source code including the Flutter app entry point, Superwall SDK integration, shared models, services, and reusable widgets used by the app.

![Files: 2](https://img.shields.io/badge/Files-2-blue)

---

### [📁 test](./test/README.md)

**Purpose:** Holds automated Dart widget and unit tests that validate the behavior of multiple game controllers (Taquin, Memory, Connect4, Hangman) used by the application.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 web](./web/README.md)

**Purpose:** Houses the web application entry point and static assets for the TurquoiseMind web frontend, including the main HTML entry and asset files.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 windows](./windows/README.md)

**Purpose:** Holds Windows-targeted native code, build configuration, and platform-specific runner and plugin registration sources used when building the application for Windows.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 packaging](./packaging/README.md)

**Purpose:** Contains packaging and installer tooling used to build distributable installers for TurquoiseMind across supported platforms, with a Linux-focused subdirectory providing scripts for multi-architecture installers.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 linux](./linux/README.md)

**Purpose:** Contains the Linux-specific desktop support for the TurquoiseMind Flutter application, including the GTK/GApplication-based runner entrypoint and related build artifacts.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 android](./android/README.md)

**Purpose:** Holds the Android application module, its Gradle configuration, and related build-level settings used to configure keystore and module artifacts for the Android build.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---
## Dependencies

### External Dependencies

| Dependency | Usage |
| --- | --- |
| `pub packages (declared in pubspec.yaml)` | Third-party Dart/Flutter packages required by the app; actual package list lives in pubspec.yaml and is used to fetch dependencies. |

### Internal Dependencies

| Dependency | Usage |
| --- | --- |
| [lib/](../lib/.md) | Primary application source used by all build targets and the place where SDK integrations (Superwall) are implemented. |
| [test/](../test/.md) | Contains test suites that validate application logic and are run during development and CI. |

## Architecture Notes

- Source, tests, platform runners, and packaging scripts are separated into dedicated directories to keep concerns isolated and to simplify platform-specific builds.
- The lib/ directory functions as the single runtime source tree for the Flutter app and integrates external services (for example Superwall) per the project description.

---

## Navigation

**↑ Parent Directory:** [Go up](../README.md)
**🔗 Related:** [lib](./lib/README.md) • [test](./test/README.md) • [web](./web/README.md) • [windows](./windows/README.md) • [packaging](./packaging/README.md)

---

*Generated by Woden Docbot*