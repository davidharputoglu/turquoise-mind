[Documentation Home](README.md)

---

# 📁 _docs

> **Purpose:** Repository root: organizes project metadata, platform folders, Flutter app source, web entry assets, and test suites that together form the TurquoiseMind application.
> 

![Organization: Hierarchical](https://img.shields.io/badge/Organization-Hierarchical-blue)

## 📑 Table of Contents


- [Overview](#overview)
- [Subdirectories](#subdirectories)
- [Dependencies](#dependencies)
- [Architecture Notes](#architecture-notes)

---

## Overview

This repository root holds project-level metadata and top-level directories for each supported platform and for the application source. At the root there are project metadata and configuration files (for example license, pubspec.* and analysis settings) plus auxiliary files used by repository tooling and previews. These root files provide project-level configuration, dependency locks, and licensing information that apply across all platform targets and build outputs.

Subdirectories contain the source and assets that implement the application: lib/ holds the core Flutter application entry point and UI composition (including the app root widget and a Superwall paywall SDK integration), test/ contains automated Dart widget and unit tests that validate multiple game controllers used by the app, and web/ contains the web frontend entry (index.html) plus static assets like favicon and manifest. Platform-specific folders (android/, ios/, linux/, macos/, windows/) and packaging/ contain the platform and installer-specific build configuration and packaging scripts. Together, these pieces form a multi-platform Flutter application: root configuration ties dependencies and analysis rules, lib/ provides the runtime code and SDK integrations, web/ and platform folders provide platform entry artifacts and build metadata, and test/ validates core game controller behavior used by the app.


### File Organization

The repository is organized by concern and platform. Top-level directories separate application source (lib/), tests (test/), web assets (web/), and platform-specific projects (android/, ios/, linux/, macos/, windows/). Packaging/ contains installer tooling. Root-level metadata files centralize configuration and dependency management so platform builds and the Flutter app reference a single canonical source of truth.

## 📂 Subdirectories

This directory contains the following subdirectories:

### [📁 lib/](./lib//README.md)

**Purpose:** Contains the application's core Flutter entry point, UI root widget, platform SDK integrations, domain models, shared widgets, and organized feature/support code used by the app.

![Files: 2](https://img.shields.io/badge/Files-2-blue)

---

### [📁 test/](./test//README.md)

**Purpose:** Holds automated Dart widget and unit tests that validate the behavior of multiple game controllers (Taquin, Memory, Connect4, Hangman) used by the application.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 web/](./web//README.md)

**Purpose:** Houses the web application entry point and static assets for the TurquoiseMind web frontend, including the main HTML entry and asset files.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 android/](./android//README.md)

**Purpose:** Holds the Android-specific Gradle configuration and the Android application module for the Flutter project, including module build scripts and the app source layout.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 linux/](./linux//README.md)

**Purpose:** Contains the Linux-specific desktop support for the TurquoiseMind Flutter application, including the GTK/GApplication-based runner entrypoint and related build artifacts.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 packaging/](./packaging//README.md)

**Purpose:** Houses packaging and installer tooling for producing and installing TurquoiseMind application bundles on target platforms, with a Linux-specific subdirectory for POSIX shell-based packaging and installation scripts.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---
## Dependencies

### External Dependencies

| Dependency | Usage |
| --- | --- |
| `Flutter SDK` | Used to build the app and platform runners; lib/ contains Flutter app code and platform folders rely on Flutter project configurations. |
| `Superwall (paywall) SDK` | Integrated via lib/superwall_setup.dart to provide upgrade and paywall functionality within the app. |

## Architecture Notes

- Application code (lib/) is the single cross-platform source of truth for UI and domain logic; platform directories provide platform-specific build artifacts and configuration.
- Tests are colocated in a dedicated test/ directory and include combined widget and unit tests for multiple game controllers to validate both logic and UI behavior.

---

## Navigation

**↑ Parent Directory:** [Go up](../README.md)
**🔗 Related:** [lib/](./lib//README.md) • [test/](./test//README.md) • [web/](./web//README.md) • [android/](./android//README.md) • [linux/](./linux//README.md)

---

*Generated by Woden Docbot*