[Documentation Home](../../README.md) > [lib](../README.md) > [screens](./README.md) > **screens**

---

# 📁 screens

> **Purpose:** Holds the app's screen-level UI implementations and reusable screen components that provide entry points and full-screen experiences for games and core app screens.
> 

![Organization: Feature Based](https://img.shields.io/badge/Organization-Feature_Based-blue)

## 📑 Table of Contents


- [Overview](#overview)
- [Subdirectories](#subdirectories)
- [Dependencies](#dependencies)
- [Architecture Notes](#architecture-notes)

---

## Overview

This directory contains the screen-level UI code for the application: reusable screen components and individual feature screens that present and manage full-screen game experiences and primary app navigation. At the repository root level there are dedicated subdirectories for each major screen or game (for example: common, connect4, hangman, main_menu, memory, settings, taquin). Each documented subdirectory currently exposes a single Dart file that implements the screen UI and wires it to the feature-level controllers or state management described in that subdirectory's purpose.

The common subdirectory provides shared, reusable screen-level UI components (notably a timed-game screen implemented with Flutter and Provider) that other game screens can reuse to ensure consistent behavior for time-limited gameplay. The individual game subdirectories (connect4, hangman, memory, taquin) each contain the complete Flutter screen implementation that serves as the gameplay entry point and manages visual layout, interaction, and integration with controllers, localization, and theming where noted. The main_menu and settings subdirectories hold the app's primary navigation entry screen and the settings screen respectively. Collectively, this directory centralizes all full-screen UI implementations for the app so feature-level controllers and higher-level routing can import and present these screens consistently.


### File Organization

Screens are organized by feature: each feature (game or core app screen) has its own subdirectory containing the screen implementation. Shared screen-level components are placed in a common subdirectory so multiple features can reuse them (for example a reusable timed-game screen). This keeps feature screens focused on UI and composition while allowing shared behaviors to live in one place.

## 📂 Subdirectories

This directory contains the following subdirectories:

### [📁 common](./common/README.md)

**Purpose:** Holds shared screen-level UI components used across the app, specifically a reusable timed-game screen implementation.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 connect4](./connect4/README.md)

**Purpose:** Contains the Flutter UI implementation for the Connect 4 game screen, providing the game entry point and gameplay flow for different play modes.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 hangman](./hangman/README.md)

**Purpose:** Contains the Flutter UI screen implementation for the Hangman game, wiring the visual layout to controller-driven game flow with localization and theming.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 main_menu](./main_menu/README.md)

**Purpose:** Houses the main menu screen implementation for the TurquoiseMind Flutter application, providing the primary UI entry point for the app's main navigation.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 memory](./memory/README.md)

**Purpose:** Contains the UI implementation for the Memory (matching pairs) game screen used by the app.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 settings](./settings/README.md)

**Purpose:** Contains the app's settings screen implementation: a StatefulWidget that presents and manages the comprehensive settings UI for the application.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 taquin](./taquin/README.md)

**Purpose:** Contains the UI implementation for the Taquin (sliding puzzle) feature as a single Flutter screen.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 crossword](./crossword/README.md)

**Purpose:** 

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 legal](./legal/README.md)

**Purpose:** 

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 mahjong](./mahjong/README.md)

**Purpose:** 

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 sudoku](./sudoku/README.md)

**Purpose:** 

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---
## Dependencies

### External Dependencies

| Dependency | Usage |
| --- | --- |
| `Flutter` | All screen implementations are Flutter Widgets and rely on Flutter's UI framework. |
| `Provider` | Used by the reusable timed-game screen (common) to manage and supply state to timed gameplay components. |

### Internal Dependencies

| Dependency | Usage |
| --- | --- |
| `feature controllers and localization modules` | Screens import and interact with feature-specific controllers and localization/theming code elsewhere in the app to drive game logic and display localized strings. |

## Architecture Notes

- Screens are organized by feature to keep UI concerns localized and make it straightforward to add or remove screens without affecting other features.
- Shared screen-level behaviors (timed gameplay) are extracted into common/ to avoid duplication and ensure consistent UX across timed games.

---

## Navigation

**↑ Parent Directory:** [Go up](../README.md)
**🔗 Related:** [common](./common/README.md) • [connect4](./connect4/README.md) • [hangman](./hangman/README.md) • [main_menu](./main_menu/README.md) • [memory](./memory/README.md)

---

*Generated by Woden Docbot*