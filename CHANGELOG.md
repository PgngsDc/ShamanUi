# Changelog

## 2.1.0 - Executor-oriented distribution

- Repositioned the project as a client-side Lua UI library primarily for executor-style environments.
- Added a single-file `dist/NocturneUI.lua` distribution and reproducible build script.
- Removed the component runtime's dependency on a ModuleScript folder tree.
- Added optional `gethui()` parenting with CoreGui and PlayerGui fallbacks.
- Kept Studio module installation as a secondary supported workflow.
- Clarified that the library provides UI primitives only, not gameplay automation or game-manipulation features.
