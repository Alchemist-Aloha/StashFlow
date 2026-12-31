# StashFlow v1.49.1

## 🐧 Linux

- Fixed the AppImage crashing at startup on some systems, often with a "No provider of glGetShaderiv found" error. It now uses your system's own graphics libraries instead of bundled copies that could clash with your driver.
- The AppImage now also uses your system's C++ runtime, as the ZIP already does, so older distributions may need an update to run it.
