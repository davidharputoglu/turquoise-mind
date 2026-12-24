<details><summary>Directory Metadata (for smart change detection)</summary>

```json
{
  "doc_type": "directory_index",
  "directory_path": "_docs/lib",
  "directory_hash": "0b54b662d08ff5e325a752e02199a48153c5cd17d82f64d6334a52329e4a0be4",
  "file_count": 2,
  "file_hashes": {
    "main.dart": "9236f75726f1bea8",
    "superwall_setup.dart": "f409169708ccdeb6"
  }
}
```

</details>

[Documentation Home](../README.md) > [lib](./README.md) > **lib**

---

# 📁 lib

> **Purpose:** Contains the application's core Flutter entry point, UI root widget, platform SDK integrations, domain models, shared widgets, and organized feature/support code used by the app.
> 

![Organization: Hierarchical](https://img.shields.io/badge/Organization-Hierarchical-blue)

## 📑 Table of Contents


- [Overview](#overview)
- [Subdirectories](#subdirectories)
- [All Files](#all-files)
- [Dependencies](#dependencies)
- [Architecture Notes](#architecture-notes)

---

## Overview

At the root level this directory provides the primary application entry and global UI composition: main.dart defines the Flutter app entry point and the root widget composing global state and the UI shell, while superwall_setup.dart integrates the Superwall paywall SDK and exposes a simple upgrade button widget that opens a configured Superwall placement. These root files bootstrap the application and surface a concrete integration with an external paywall SDK.

Beneath the root, the directory is organized into subdirectories that group models, shared widgets, services, screens, and configuration. The models/ subdirectory holds domain model definitions and enumerations (for example game mode enums) used across the app; widgets/ centralizes shared UI helpers and reusable widgets to keep presentation consistent; services/, screens/, and config/ are described as holders for service implementations, screen-level UI code, and configuration controllers respectively. There is also an undocumented utils subdirectory present at this level. Together, the root files and these subdirectories form the application core: entry and integration points at the root plus focused modules for business models, reusable UI, service logic, screens, and configuration that the app's features import and use.


### File Organization

Root files provide app entry and platform SDK integration; subdirectories group related concerns (models, widgets, services, screens, config) so feature code and shared utilities are separated. This keeps the entry point and third-party SDK setup at the top level while domain models and reusable UI live in their own folders.

## 📂 Subdirectories

This directory contains the following subdirectories:

### [📁 models](./models/README.md)

**Purpose:** Holds domain model definitions and enumerations used across the application, such as game-mode enums and other model types.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 widgets](./widgets/README.md)

**Purpose:** Holds shared UI helpers and reusable widgets used by the game's screens, centralizing common presentation components.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 services](./services/README.md)

**Purpose:** Holds service implementations and service-related utilities used by the application, plus language-specific game resources for games like Hangman.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 screens](./screens/README.md)

**Purpose:** Holds screen-level Flutter UI implementations and reusable screen components that provide the app's game and navigation user interfaces.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 config](./config/README.md)

**Purpose:** Holds configuration-level controllers and shared configuration used to manage timed game runtime and persistence across multiple simple games.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 utils](./utils/README.md)

**Purpose:** 

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---
## 📂 All Files

| File | Type |
| --- | --- |
| [main.dart](./main.dart.md) | 📄 DART |
| [superwall_setup.dart](./superwall_setup.dart.md) | 📄 DART |

## Dependencies

### External Dependencies

| Dependency | Usage |
| --- | --- |
| `Superwall SDK` | Integrated via superwall_setup.dart to provide a paywall placement and upgrade button widget for in-app purchases or subscriptions. |
| `Flutter framework` | Used by main.dart and all UI code to build the application entry point and widgets. |

## Architecture Notes

- Entry point and third-party SDK integration are kept at the root to make app bootstrapping and platform integrations easy to locate.
- Domain models and shared UI components are separated into models/ and widgets/ to encourage reuse and keep screen-level code focused on composition.
- Services, screens, and config are grouped into their own folders (even when empty) to provide clear places for feature and infrastructure code as the project grows.

---

## Navigation

**↑ Parent Directory:** [Go up](../README.md)
**🔗 Related:** [models](./models/README.md) • [widgets](./widgets/README.md) • [services](./services/README.md) • [screens](./screens/README.md) • [config](./config/README.md)

---

*Generated by Woden Docbot*