# 01 — Installing Qt 6 and Qt Creator

> **Goal:** install a working Qt 6 development environment and verify it on Linux, Windows, or macOS.

This chapter focuses on the **Qt Online Installer**, which is the recommended way to get Qt 6, Qt Creator, CMake, and Ninja in one place. It also covers the most common installation problems.

> Creating and understanding your first project is **not** in this chapter — it has its own chapter: [03 — New Project](../03.New_Project/README.md).

---

## Table of contents

1. [What you need](#1-what-you-need)
2. [Choose a Qt version](#2-choose-a-qt-version)
3. [Install with the Qt Online Installer](#3-install-with-the-qt-online-installer)
4. [Platform notes](#4-platform-notes)
5. [Verify the installation](#5-verify-the-installation)
6. [Create your first project](#6-create-your-first-project)
7. [A short Qt Creator tour](#7-a-short-qt-creator-tour)
8. [Troubleshooting](#8-troubleshooting)
9. [Installation checklist](#9-installation-checklist)
10. [References](#10-references)

---

## 1. What you need

To build Qt 6 / Qt Quick applications you need:

| Requirement | Purpose |
|---|---|
| **Qt 6 libraries** | The framework itself (`QtCore`, `QtQuick`, `QtNetwork`, …). |
| **Qt Creator** | IDE with C++/QML editing, debugging, and UI design. |
| **C++ compiler** | GCC/Clang on Linux and macOS, MSVC or MinGW on Windows. |
| **CMake** | The build-system generator used by Qt 6. |
| **Ninja** | Fast build tool used by CMake. |
| **Git** | Version control (optional, but recommended). |
| **A graphics driver** | OpenGL/Vulkan support for Qt Quick rendering. |

Qt Creator and the Qt Online Installer can install CMake, Ninja, and the compiler toolchain for you. On Linux you may still need a few system packages.

---

## 2. Choose a Qt version

Qt 6 has both **LTS** (Long-Term Support) and **newer feature** releases.

| Version | Type | Recommendation |
|---|---|---|
| **Qt 6.2 LTS** | Older LTS | Fine for legacy projects, but too old for this repo. |
| **Qt 6.5 LTS** | LTS | Stable, widely used, good for learning. |
| **Qt 6.8 LTS** | LTS | **Recommended** — stable, modern, and well supported. |
| **Qt 6.9 / 6.10+** | Newer releases | Use if a course or project requires newer features. |

### Which one should you pick?

- For this revision repo, use **Qt 6.8 LTS** unless a reference project requires something newer.
- If you follow a course that uses Qt 6.10, install that version as well and create a matching **kit**.
- Pick one version and keep all projects on it. Mixing Qt versions across projects is a common source of confusing build errors.
- Qt 6 requires a **C++17** compiler. Modern GCC, Clang, MSVC, and Apple Clang all work.

---

## 3. Install with the Qt Online Installer

### Step 1 — Download the installer

Go to:

<https://www.qt.io/download-qt-installer>

Download the **Qt Online Installer** for your operating system.

- Linux: `qt-online-installer-linux-x64-*.run`
- Windows: `qt-online-installer-windows-x64-*.exe`
- macOS: `qt-online-installer-macOS-*.dmg`

### Step 2 — Make the installer executable (Linux)

```bash
chmod +x qt-online-installer-linux-x64-*.run
./qt-online-installer-linux-x64-*.run
```

On Windows and macOS, run the downloaded file normally.

### Step 3 — Sign in or create a Qt account

The installer asks for a Qt account. A free account is enough for open-source Qt. Sign in, or create an account on the Qt website if you do not have one.

### Step 4 — Choose an installation directory

Use a short path without spaces. For example:

- Linux/macOS: `~/Qt`
- Windows: `C:\Qt`

Avoid paths with spaces or non-ASCII characters; they can cause problems with some build tools.

### Step 5 — Select components

Choose **Custom installation** and select:

#### Required

- **Qt 6.x.x**
  - **Desktop** kit for your platform:
    - Linux: `Desktop (GCC 64-bit)`
    - Windows: `Desktop (MSVC 2019/2022 64-bit)` or `MinGW 64-bit`
    - macOS: `Desktop (Apple Silicon)` or `Desktop (Intel)`
- **Qt Creator** (under *Developer and Designer Tools* or *Qt Tools*)
- **CMake**
- **Ninja**

#### Recommended for this repo

- **Qt Quick** and **Qt Quick Controls** (usually included in the Desktop kit)
- **Qt Quick Layouts**
- **Qt Quick Dialogs**
- **Qt Quick Shapes**
- **Qt Network**
- **Qt SQL** (for SQLite examples)
- **Qt Multimedia** (if you follow the media-player chapter)
- **Qt Test**
- **Qt Debug Information Files** (optional, helps debugging)
- **Sources** (optional, useful for navigating Qt source code)

#### Optional

- Qt Quick 3D
- Qt Charts
- Qt Serial Port
- Qt Bluetooth
- Qt Positioning / Sensors
- Qt WebEngine
- Android/iOS kits (only if you need mobile)

Do not install every module "just in case" — a full Qt installation can be very large. Add modules later with the **Qt Maintenance Tool**.

### Step 6 — Install

Accept the licenses and start the installation. Depending on the selected components and your internet connection, this can take a while.

### Step 7 — Launch Qt Creator

When the installer finishes, launch **Qt Creator** and continue with [Verify the installation](#5-verify-the-installation).

---

## 4. Platform notes

### Linux (Ubuntu / Debian)

The Qt Online Installer is recommended because it gives you a consistent Qt version and Qt Creator. You may still need system libraries for Qt Creator and Qt Quick.

Install the basics:

```bash
sudo apt update
sudo apt install -y build-essential cmake ninja-build git
```

Install common Qt Creator / Qt Quick runtime dependencies:

```bash
sudo apt install -y \
    libgl1-mesa-dev \
    libxkbcommon-x11-0 \
    libxcb-cursor0 \
    libxcb-xinerama0 \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-render-util0 \
    libxcb-shape0
```

Package names vary between Ubuntu/Debian releases. If a package is not found, search for it:

```bash
apt search libxcb
```

#### Alternative: Qt 6 from the distribution

If you do not want to use the Qt Online Installer, Ubuntu/Debian provide Qt 6 packages:

```bash
sudo apt install -y \
    qt6-base-dev \
    qt6-declarative-dev \
    qt6-tools-dev \
    qt6-qmltooling-plugins \
    qml6-module-qtquick \
    qml6-module-qtquick-controls \
    qml6-module-qtquick-layouts
```

The distribution version may be older than the official Qt release. For learning and for this repo, the official installer is usually the better choice.

#### Wayland vs X11

Qt 6 supports both Wayland and X11. If you see platform-plugin errors, try forcing X11:

```bash
QT_QPA_PLATFORM=xcb ./your-app
```

To debug platform-plugin loading:

```bash
QT_DEBUG_PLUGINS=1 ./your-app
```

### Windows

1. Install **Visual Studio 2022 Build Tools** with the **Desktop development with C++** workload, or use the MinGW kit.
2. Run the Qt Online Installer.
3. Select the matching Qt kit:
   - **MSVC 2019/2022 64-bit** if you installed MSVC.
   - **MinGW 64-bit** if you prefer MinGW.
4. Install **Qt Creator**, **CMake**, and **Ninja**.

You do **not** need to add Qt to the system `PATH` when using Qt Creator. For command-line builds, use the `qt-cmake` wrapper or set `CMAKE_PREFIX_PATH` to the Qt kit directory.

### macOS

1. Install the Xcode command-line tools:

   ```bash
   xcode-select --install
   ```

2. Run the Qt Online Installer.
3. Select the macOS Desktop kit:
   - **Apple Silicon** for M1/M2/M3/M4 Macs.
   - **Intel** for older Macs.
4. Install **Qt Creator**, **CMake**, and **Ninja**.

If you use Homebrew, you can also install CMake and Ninja with `brew install cmake ninja`, but the Qt installer versions are fine.

---

## 5. Verify the installation

### From the command line

Open a terminal where the Qt tools are available. The exact path depends on your installation. For example, on Linux with Qt installed in `~/Qt`:

```bash
~/Qt/6.8.0/gcc_64/bin/qt-cmake --version
```

Common checks:

```bash
qt-cmake --version
cmake --version
ninja --version
qmake6 -v
qtpaths6 --query QT_VERSION
```

Expected results:

- `qt-cmake --version` prints the CMake version used by Qt.
- `cmake --version` prints a version of at least 3.16 (3.21+ recommended).
- `ninja --version` prints a version number.
- `qmake6 -v` prints the Qt version, if qmake is installed.
- `qtpaths6 --query QT_VERSION` prints something like `6.8.0`.

If `qt-cmake` is not on your `PATH`, use its full path or add the Qt `bin` directory to `PATH`.

### From Qt Creator

1. Open **Qt Creator**.
2. Go to **Tools → Options → Kits** (Linux/Windows) or **Qt Creator → Preferences → Kits** (macOS).
3. Check that a kit exists and is valid. A valid kit should have:
   - a **Qt version** (e.g., Qt 6.8.0)
   - a **compiler** (GCC, Clang, MSVC, or MinGW)
   - **CMake**
   - a **debugger**
4. If a kit has a red warning, hover over it to see what is missing.

You can also open **Help → About Qt Creator** to confirm the Qt Creator version.

---

## 6. Create your first project

Creating your first Qt Quick project — and understanding every line of the generated `main.cpp` and `Main.qml` — is explained step by step in the next chapter:

- [03 — New Project](../03.New_Project/README.md) — wizard steps, project files, and a line-by-line explanation of `main.cpp`, `Main.qml`, and `CMakeLists.txt`

In short: in Qt Creator choose **File → New Project → Application (Qt) → Qt Quick Application**, use **CMake**, select your Qt 6 kit, and click **Finish**. Full details are in chapter 03.

---

## 7. A short Qt Creator tour

| Area | What it is for |
|---|---|
| **Welcome** | Open recent projects, examples, tutorials. |
| **Edit** | C++ and QML source editing, code completion, refactoring. |
| **Design** | Visual editing for `.ui` files (Widgets) and QML. |
| **Debug** | Breakpoints, call stack, variables, QML debugging. |
| **Projects** | Build settings, run settings, kits, environment. |
| **Analyze** | Profiling, memory analysis, static checks (depending on plugins). |
| **Tools** | External tools, options, form editor, QML preview. |
| **Help** | Documentation, about, plugin information. |

### Useful shortcuts

| Shortcut (Linux/Windows) | Action |
|---|---|
| `Ctrl+R` | Build and run |
| `Ctrl+B` | Build |
| `Ctrl+Shift+B` | Rebuild |
| `F5` | Start debugging |
| `Ctrl+Space` | Code completion |
| `F2` | Go to definition |
| `Ctrl+K` | Locate file |
| `Ctrl+Shift+F` | Search across files |

On macOS, replace `Ctrl` with `Cmd` where appropriate.

### Kits

A **kit** is a combination of:

- Qt version
- compiler
- CMake
- debugger
- environment

If a project does not build, check the selected kit first: **Projects → Build & Run → Kit**.

---

## 8. Troubleshooting

| Problem | Likely cause | Fix |
|---|---|---|
| **"No valid kits found"** | Qt version, compiler, or CMake is missing. | Install the missing component, then check **Tools → Options → Kits**. |
| **"Could not find a package configuration file provided by Qt6"** | CMake cannot find Qt. | Use `qt-cmake` instead of `cmake`, or set `CMAKE_PREFIX_PATH` to the Qt kit directory. |
| **"Unknown module(s) in QT: quick"** | Qt Quick is not installed for that kit. | Install the Qt Quick / Qt Declarative component with the Maintenance Tool. |
| **"QML module not found"** | URI mismatch between CMake, `loadFromModule`, and `import`. | Make the URI identical in all three places. |
| **"module 'QtQuick.Controls' is not installed"** | Qt Quick Controls is missing. | Install Qt Quick Controls for the selected Qt version. |
| **"Failed to create OpenGL context"** | Graphics driver or virtual machine issue. | Update the driver; in a VM try software rendering: `QT_QUICK_BACKEND=software ./app`. |
| **"xcb plugin could not be loaded"** | Missing X11 libraries or a Wayland/X11 mismatch. | Install the `libxcb-*` packages; try `QT_QPA_PLATFORM=xcb`. |
| **"Failed to initialize QSettings"** | Organization/application name not set. | Set `app.setOrganizationName(...)` and `app.setApplicationName(...)` in `main.cpp`. |
| **Installer does not start** | Not executable, or missing runtime libraries. | `chmod +x` the installer; install missing system libraries; run from a terminal to see errors. |
| **"CMake 3.x is too old"** | System CMake is older than Qt requires. | Use the CMake installed by Qt Creator, or install a newer CMake. |
| **Stale build errors** | Old generated files in `build/`. | Delete the build directory and reconfigure. |
| **Qt Creator is slow or crashes on Linux** | GPU/driver or Qt Creator version issue. | Update Qt Creator; try `QT_QUICK_BACKEND=software`; check the terminal output. |

### Debugging tips

- Run the application from a terminal to see Qt's error messages; Qt Creator may hide some of them.
- Set `QT_DEBUG_PLUGINS=1` to see which platform plugins are loaded.
- Set `QML_IMPORT_TRACE=1` to trace QML imports.
- Check the **Application Output** pane in Qt Creator.
- When in doubt, delete the build directory and rebuild.

---

## 9. Installation checklist

- [ ] Qt 6.x installed (preferably Qt 6.8 LTS).
- [ ] Qt Creator installed and launches.
- [ ] A valid kit exists with Qt, compiler, CMake, and debugger.
- [ ] `qt-cmake --version` works in a terminal.
- [ ] `cmake --version` works.
- [ ] `ninja --version` works.
- [ ] Ready to create your first project in chapter 03.
- [ ] You know where your Qt installation lives (e.g., `~/Qt`).

If all of these are true, your environment is ready for chapter 02 — and your first project in chapter 03.

---

## 10. References

### Official documentation

- Qt downloads: <https://www.qt.io/download>
- Qt Online Installer: <https://www.qt.io/download-qt-installer>
- Qt Creator manual: <https://doc.qt.io/qtcreator/>
- Getting started with Qt: <https://doc.qt.io/qt-6/gettingstarted.html>
- CMake manual for Qt: <https://doc.qt.io/qt-6/cmake-manual.html>
- Qt Maintenance Tool: <https://doc.qt.io/qtcreator/creator-how-to-install.html>

### References used for this revision repo

- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8) — lectures 2 and 3 cover installation and project creation.
- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — `03.Qt6_InstallationLinux` and `04.Qt6_QML_HelloWorld`.

---

**Previous chapter:** [00 — Introduction to Qt 6](../00.Qt_Introduction/README.md)  
**Next chapter:** [02 — Frontend and Backend](../02.Frontend_Backend/README.md)
