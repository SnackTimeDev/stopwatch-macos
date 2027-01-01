<p align="center">
<img width="128" height="128" alt="01-chrono-classic-128" src="https://github.com/user-attachments/assets/04f84f67-ea45-4835-bee1-4ba9efe8e053" />
</p>

# Stopwatch.app for macOS (x86_64 arm64)

A dead simple stopwatch for the macOS menu bar. Each running copy of the app is an independent Stopwatch Instance with its own Menu Bar Item showing `HH:MM:SS`.

<img width="534" height="133" alt="image" src="https://github.com/user-attachments/assets/921e7e8e-7ae8-4c51-ae39-a6dfdc38d0a3" />

## Download

Download the latest version from [Releases](https://github.com/SnackTimeDev/stopwatch-macos/releases)

## Build and run

Requires macOS 14+ and Command Line Tools (no Xcode needed).

```sh
make test   # run core stopwatch tests
make app    # build build/Stopwatch.app (ad-hoc signed)
make dmg    # build build/Stopwatch-<version>.dmg for distribution
make run    # build and launch a new Stopwatch Instance (repeat for more)
```

## Use

- **Click the time**: start, pause, or resume.
- **Right-click the time**: open the menu with `Reset`, `New Stopwatch`, and `Quit Stopwatch`.
- **New Stopwatch**: launches another independent instance with its own Menu Bar Item. Opening `Stopwatch.app` again from Finder (or running `open -n build/Stopwatch.app`) does the same.
- State is not persisted; each instance starts stopped at `00:00:00`.

## AI disclosure

Yes.

## Design docs

- [GLOSSARY.md](GLOSSARY.md)
