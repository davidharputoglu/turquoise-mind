<details><summary>Directory Metadata (for smart change detection)</summary>

```json
{
  "doc_type": "directory_index",
  "directory_path": "_docs/lib",
  "directory_hash": "0b4e02582203901956a84dd4ddbd767430a38749f310d7c56188721ec7312e5c",
  "file_count": 2,
  "file_hashes": {
    "main.dart": "0c1f56ef6bb6cba0",
    "superwall_setup.dart": "f409169708ccdeb6"
  }
}
```

</details>

[Documentation Home](../README.md) > [lib](./README.md) > **lib**

---

# 📁 lib

> **Purpose:** Holds the application's core Dart source code including the Flutter app entry point, Superwall SDK integration, shared models, services, and reusable widgets used by the app.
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

The lib directory contains the runtime source for the application. At the root level it provides main.dart, which contains the application's entry point and root Flutter widget, and superwall_setup.dart, which integrates the Superwall paywall SDK and exposes a simple upgrade button widget that opens a configured Superwall placement. These root files bootstrap the app and surface the paywall integration to the UI.

Beneath the root there are focused subdirectories that organize domain models (models/), runtime services (services/), and shared UI helpers/widgets (widgets/). The models directory holds domain model definitions and enumerations used across the application (for example game-mode enums). The services directory groups runtime services and utility containers such as update management and game-related utilities. The widgets directory centralizes shared UI helpers and reusable components used by game screens. Additional configuration-level controllers live under config/ and screen-level UI implementations under screens/ (both present but currently contain no documented files), and there is an undocumented utils/ subdirectory present at this level. Together, these components provide the app structure: root entry and SDK glue at lib/, domain types in models/, cross-cutting runtime behaviors in services/, and shared presentation in widgets/, enabling cohesive app composition and reuse.


### File Organization

Root-level files provide app entry and integration points (main.dart and superwall_setup.dart). Domain models, runtime services, and reusable UI widgets are organized into dedicated subdirectories (models/, services/, widgets/) to separate concerns and enable easy imports across the app. Configuration controllers and screens are placed in their own directories (config/, screens/) even when empty, indicating intended feature areas. A utils/ directory exists for miscellaneous helpers but is not documented here.

## 📂 Subdirectories

This directory contains the following subdirectories:

### [📁 models](./models/README.md)

**Purpose:** Holds domain model definitions and enumerations used across the application, such as game-mode enums and other model types.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 services](./services/README.md)

**Purpose:** Collection of runtime services used by the application, including update management and game-related utility containers.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 widgets](./widgets/README.md)

**Purpose:** Holds shared UI helpers and reusable widgets used by the game's screens, centralizing common presentation components.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 config](./config/README.md)

**Purpose:** Holds configuration-level controllers and shared configuration used to manage timed game runtime and persistence across multiple simple games.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 screens](./screens/README.md)

**Purpose:** Holds the app's screen-level UI implementations and reusable screen components that provide entry points and full-screen experiences for games and core app screens.

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 utils](./utils/README.md)

**Purpose:** Undocumented utilities and helper code (present but not documented in detail in the provided context).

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
| `Flutter` | Used by main.dart as the framework for the app and widgets; the root widget and UI components rely on Flutter. |
| `Superwall SDK` | Integrated in superwall_setup.dart to provide paywall placement functionality and an upgrade flow exposed to the app. |

### Internal Dependencies

| Dependency | Usage |
| --- | --- |
| [models/services/widgets subpackages](../models/services/widgets subpackages.md) | Internal code in this directory imports and uses types, services, and widgets from these subdirectories to compose the app's behavior and UI. |

## Architecture Notes

- Root-level files are reserved for app bootstrap and third-party SDK integration (entry point and paywall setup) while domain, service, and UI helper code live in dedicated subdirectories to minimize coupling.
- Presence of empty config/ and screens/ directories indicates a feature-oriented placement for controllers and full-screen UI, suggesting that new feature code should be placed in the corresponding directory to maintain organization.

---

## Navigation

**↑ Parent Directory:** [Go up](../README.md)
**🔗 Related:** [models](./models/README.md) • [services](./services/README.md) • [widgets](./widgets/README.md) • [config](./config/README.md) • [screens](./screens/README.md)

---

*Generated by Woden Docbot*