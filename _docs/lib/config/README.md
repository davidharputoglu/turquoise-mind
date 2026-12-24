[Documentation Home](../../README.md) > [lib](../README.md) > [config](./README.md) > **config**

---

# 📁 config

> **Purpose:** Holds configuration-level controllers and shared configuration used to manage timed game runtime and persistence across multiple simple games.
> 

![Organization: Hierarchical](https://img.shields.io/badge/Organization-Hierarchical-blue)

## 📑 Table of Contents


- [Overview](#overview)
- [Subdirectories](#subdirectories)
- [Dependencies](#dependencies)
- [Architecture Notes](#architecture-notes)

---

## Overview

The lib/config directory centralizes configuration and controller components used by the application's simple timed games. At the top level this directory organizes code into feature subdirectories: a common area that provides shared controller abstractions (an abstract TimedGameController that encapsulates runtime and persistence behaviour) and per-game controller implementations that manage local game state and game flow for specific games. The documented subdirectories each contain a single controller implementation or shared abstraction that implements the game's rules, state management, timing, and persistence behaviour.

Specifically, the documented subdirectories include common/ (shared configuration and the TimedGameController abstraction), connect4/ (a Connect Four controller implementing a 7×6 local board and game flow), hangman/ (a HangmanController implementation for a single game), memory/ (a MemoryController for timed matching-pairs gameplay), and taquin/ (a TaquinController for timed sliding-puzzle gameplay). These components work together by providing a common runtime/persistence abstraction in common/ that concrete controllers in the game-specific subdirectories extend or use, enabling consistent timing and persistence behaviour across different games. Additional subdirectories (crossword, localization, rune_themes, sudoku, theme, translation, watermark) are present in this directory but are not documented here.


### File Organization

Files are organized by feature/subsystem: a common subdirectory holds shared controller abstractions and configuration, while each supported game has its own subdirectory with a single controller implementation that encapsulates that game's rules and state management. This keeps shared runtime and persistence behaviour centralized in common/ and concrete game logic isolated in per-game folders.

## 📂 Subdirectories

This directory contains the following subdirectories:

### [📁 common](./common/README.md)

**Purpose:** Holds shared configuration and controller abstractions used by simple timed games to centralize runtime and persistence behaviour.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 connect4](./connect4/README.md)

**Purpose:** Holds the Connect Four game controller implementation that manages a local 7×6 Connect Four game state and game flow.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 hangman](./hangman/README.md)

**Purpose:** Contains the controller implementation that manages a single game of Hangman within the application.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 memory](./memory/README.md)

**Purpose:** Contains controller logic for a timed Memory (matching pairs) game used by the configuration layer of the application.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 taquin](./taquin/README.md)

**Purpose:** Contains the timed game controller specialization for managing Taquin (sliding puzzle) games (3×3 and 4×4) used by the application.

![Files: 1](https://img.shields.io/badge/Files-1-blue)

---

### [📁 crossword](./crossword/README.md)

**Purpose:** []

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 localization](./localization/README.md)

**Purpose:** []

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 rune_themes](./rune_themes/README.md)

**Purpose:** []

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 sudoku](./sudoku/README.md)

**Purpose:** []

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 theme](./theme/README.md)

**Purpose:** []

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 translation](./translation/README.md)

**Purpose:** []

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---

### [📁 watermark](./watermark/README.md)

**Purpose:** []

![Files: 0](https://img.shields.io/badge/Files-0-blue)

---
## Dependencies

### Internal Dependencies

| Dependency | Usage |
| --- | --- |
| `common` | Provides shared controller abstractions and runtime/persistence behaviour consumed by the concrete game controllers in the other subdirectories. |

## Architecture Notes

- A central TimedGameController abstraction in common/ centralizes runtime and persistence concerns so concrete game controllers focus on game-specific rules and state.
- Each game has its own subdirectory with a single controller implementation to keep game logic isolated and maintainable.

---

## Navigation

**↑ Parent Directory:** [Go up](../README.md)
**🔗 Related:** [common](./common/README.md) • [connect4](./connect4/README.md) • [hangman](./hangman/README.md) • [memory](./memory/README.md) • [taquin](./taquin/README.md)

---

*Generated by Woden Docbot*