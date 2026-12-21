# 10 — Image (3 Ways to Load an Image)

> **Goal:** display an image in QML and know the **three ways to provide its `source`** — a path relative to the **working directory**, a **Qt resource (`.qrc`)** embedded in the binary, and an **absolute `file:///`** path (plus a network URL bonus).

**The one-sentence version:**

> `Image` is a visual item that loads a bitmap from a `url`; that URL can point to a file on disk (relative or absolute), to an embedded resource (`qrc:/` / `:/`), or to the network (`https://`).

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

Files in this folder:

```text
10.Image/
├── README.md
└── example/
    ├── CMakeLists.txt  ← standalone build script (AUTORCC + RESOURCES qrc)
    ├── main.cpp        ← application entry point
    ├── Main.qml        ← the fully commented example
    ├── resources.qrc   ← embeds images/bmwImg.jpg
    └── images/
        └── bmwImg.jpg
```

---

## Table of contents

1. [What `Image` is](#1-what-image-is)
2. [Example in this folder](#2-example-in-this-folder)
3. [Way 1 — Working directory (relative path)](#3-way-1--working-directory-relative-path)
4. [Way 2 — Qt resource file (.qrc)](#4-way-2--qt-resource-file-qrc)
5. [Way 3 — Absolute file path](#5-way-3--absolute-file-path)
6. [Bonus — Network URL and load status](#6-bonus--network-url-and-load-status)
7. [Add to CMake](#7-add-to-cmake)
8. [`Image` properties](#8-image-properties)
9. [Comparison and best practices](#9-comparison-and-best-practices)
10. [Common mistakes](#10-common-mistakes)
11. [Exercise](#11-exercise)

---

## 1. What `Image` is

- A visual `Item` that displays a **bitmap image** (PNG, JPEG, WebP, …; SVG when the Qt SVG module is available).
- Its only required input is `source` — a **`url`** property.
- It has **`implicitWidth` / `implicitHeight`** equal to the image's natural size; set `width` / `height` explicitly to resize.
- It is a pre-written C++ class (`QQuickImage`) drawn through the scene graph.
- If the image cannot be found or decoded, the item stays empty and `status` becomes `Image.Error`.

---

## 2. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), the fully commented [`Main.qml`](example/Main.qml), [`resources.qrc`](example/resources.qrc), and `images/bmwImg.jpg` — three images, one for each loading method:


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 05.QML_Basic_Elements / 10.Image / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Image — loading images in QML, the 3 ways.
// Goal  : show the same bitmap loaded from:
//           1. the working directory  ("file:images/bmwImg.jpg")
//           2. a Qt resource (.qrc)   ("qrc:/images/bmwImg.jpg")
//           3. an absolute file path  ("file:///...")   ← edit to a real file
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt) — the .qrc file
//         embeds images/bmwImg.jpg so way 2 works out of the box — or run:
//           qml Main.qml
//         (with plain `qml`, the qrc resources are not embedded; way 2 then
//          logs "Resource image not found" unless built via CMake.)
// ============================================================================

// Brings Window, Rectangle, Row, Column, Image, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 860
    height: 480
    visible: true
    title: qsTr("05.10 — Loading Images (3 ways)")

    // Dark background for the whole window.
    Rectangle {
        anchors.fill: parent
        color: "#181a20"
    }

    // Row lays the three image columns out horizontally, centered in the window.
    Row {
        anchors.centerIn: parent
        spacing: 24

        // ====================================================================
        // WAY 1 — WORKING DIRECTORY (relative path)
        // `file:` + relative path is looked up on the local filesystem relative
        // to the application's current working directory.
        // ====================================================================
        Column {
            spacing: 8

            Image {
                width: 250
                height: 170

                // PreserveAspectCrop keeps the aspect ratio and fills the
                // 250x170 box, cropping any overflow.
                fillMode: Image.PreserveAspectCrop

                // Path relative to the working directory (where the app runs).
                // With `qml Main.qml` launched in this folder it resolves to
                // this folder's images/bmwImg.jpg.
                source: "file:images/bmwImg.jpg"

                // status becomes Image.Error if the file cannot be loaded.
                onStatusChanged: if (status === Image.Error)
                    console.warn("Working-directory image not found:", source)
            }

            // Caption under the image.
            Text {
                width: 250
                wrapMode: Text.WordWrap
                color: "white"
                font.pixelSize: 13
                text: "1. Working directory\nsource: \"file:images/bmwImg.jpg\""
            }
        }

        // ====================================================================
        // WAY 2 — QT RESOURCE FILE (.qrc)
        // images/bmwImg.jpg is listed in resources.qrc and compiled into the
        // binary by rcc. The URL starts with the qrc scheme (or `:/`).
        // Works from any working directory because the bytes are in the app.
        // ====================================================================
        Column {
            spacing: 8

            Image {
                width: 250
                height: 170
                fillMode: Image.PreserveAspectCrop

                // Resource URL: qrc:/<prefix>/<path in qrc>
                // Equivalent shorthand: ":/images/bmwImg.jpg"
                source: "qrc:/images/bmwImg.jpg"

                onStatusChanged: if (status === Image.Error)
                    console.warn("Resource image not found:", source)
            }

            Text {
                width: 250
                wrapMode: Text.WordWrap
                color: "white"
                font.pixelSize: 13
                text: "2. Qt resource (.qrc)\nsource: \"qrc:/images/bmwImg.jpg\""
            }
        }

        // ====================================================================
        // WAY 3 — ABSOLUTE FILE PATH
        // `file:///` followed by the absolute path. This is machine-specific:
        // replace the placeholder path with an image that exists on your
        // machine (Linux/macOS: file:///home/you/pic.png;
        // Windows: file:///C:/Users/you/pic.png).
        // ====================================================================
        Column {
            spacing: 8

            // Placeholder frame shown behind the image (also visible when the
            // absolute path does not exist on this machine).
            Rectangle {
                width: 250
                height: 170
                color: "#2a2f3a"
                radius: 6

                Image {
                    id: imgAbsolute
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop

                    // EDIT THIS PATH to a real image on your system.
                    source: "file:///home/anas/Downloads/kia.webp"

                    onStatusChanged: if (status === Image.Error)
                        console.warn("Absolute-path image not found:", source)
                }

                // Helpful placeholder text while the image is not loaded
                // (status is Image.Null / Image.Loading / Image.Error).
                Text {
                    anchors.centerIn: parent
                    visible: imgAbsolute.status !== Image.Ready
                    horizontalAlignment: Text.AlignHCenter
                    color: "#9aa5ce"
                    text: "image not found\nedit the path in Main.qml"
                }
            }

            Text {
                width: 250
                wrapMode: Text.WordWrap
                color: "white"
                font.pixelSize: 13
                text: "3. Absolute file path (edit it)\nsource: \"file:///absolute/path/kia.webp\""
            }
        }
    }
}
```

| Column | `source` | Where the bytes come from |
|---|---|---|
| 1 | `"file:images/bmwImg.jpg"` | Filesystem — **relative to the working directory** |
| 2 | `"qrc:/images/bmwImg.jpg"` | **Embedded `.qrc` resource** inside the binary |
| 3 | `"file:///home/anas/Downloads/kia.webp"` | Filesystem — **absolute path** (edit to a file that exists) |

---

## 3. Way 1 — Working directory (relative path)

```qml
Image {
    source: "file:images/bmwImg.jpg"   // relative to the process working directory
}
```

- The `file:` scheme with a **relative path** tells Qt to look for the file on the local filesystem **relative to the application's working directory** (the folder you launched the app from).
- When you run `qml Main.qml` from inside `05.QML_Basic_Elements/10.Image/example/`, the working directory is `example/`, so `images/bmwImg.jpg` is found.
- In a **built** application, the working directory is usually the build folder: copy `images/` there (or set the working directory in Qt Creator → *Projects → Run → Working directory*).
- A plain relative URL (`source: "images/bmwImg.jpg"`) is instead resolved **relative to the QML file** — this is the usual choice for files sitting next to `Main.qml`, but it points into `qrc:/qt/qml/<URI>/…` when the QML is compiled into a module.
- ❌ Fragile: if the image is missing from the working directory, `Image` stays empty and `status === Image.Error`.

---

## 4. Way 2 — Qt resource file (.qrc)

The **Qt Resource System** compiles files listed in a `.qrc` file into the application binary with `rcc` (see [04 → Assets → RCC](../../04.Qml_Build_Pipeline_and_Runtime/README.md#24-assets--rcc)). The image is then always available — no loose files needed at runtime.

### Step 1 — create `resources.qrc`

The `example/` folder contains [`resources.qrc`](example/resources.qrc):

```xml
<RCC>
    <qresource prefix="/">
        <file>images/bmwImg.jpg</file>
    </qresource>
</RCC>
```

- `<file>` paths are relative to the `.qrc` file's own directory.
- `prefix="/"` makes the resource path `/images/bmwImg.jpg`.

### Step 2 — reference it

Both forms are equivalent:

```qml
Image { source: "qrc:/images/bmwImg.jpg" }   // explicit qrc: scheme
Image { source: ":/images/bmwImg.jpg" }      // shorthand — leading colon
```

### Step 3 — tell the build system about the `.qrc`

Add the resource file to the QML module (see [§7](#7-add-to-cmake)):

```cmake
set(CMAKE_AUTORCC ON)          # makes CMake run rcc on .qrc files

qt_add_qml_module(appImages
    URI Images
    VERSION 1.0
    QML_FILES
        Main.qml
    RESOURCES
        resources.qrc          # ← embeds images/bmwImg.jpg
)
```

✅ **Best for assets that ship with the application** — portable across machines and platforms, no working-directory or path issues.

---

## 5. Way 3 — Absolute file path

```qml
Image {
    source: "file:///home/anas/Downloads/kia.webp"     // Linux / macOS
    // source: "file:///C:/Users/You/Pictures/photo.png"  // Windows
}
```

- The `file:///` prefix (scheme `file`, empty host, absolute path) is **required**; a bare `/home/...` or `C:/...` is not a valid URL.
- Linux / macOS paths start with `/` after `file://` (three slashes in total); Windows paths look like `file:///C:/...`.
- Use it for user-chosen files (e.g. from a `FileDialog`) or images outside the project. It is **machine-specific** and therefore poor for shipped assets.
- The app must have permission to read the path.

---

## 6. Bonus — Network URL and load status

```qml
Image {
    width: 250
    height: 170
    source: "https://example.com/image.png"
    asynchronous: true                                  // default is true
    onStatusChanged: {
        if (status === Image.Error)
            console.error("Failed to load:", source)
    }
}
```

- `https://` / `http://` sources load over the network **asynchronously** — the UI is not blocked while downloading.
- `progress` (`0.0`–`1.0`) reports download progress; `status` tracks the lifecycle:

| `status` | Value | Meaning |
|---|---|---|
| `Image.Null` | 0 | No source set |
| `Image.Ready` | 1 | Image loaded and ready to draw |
| `Image.Loading` | 2 | Being loaded (network or async local load) |
| `Image.Error` | 3 | Loading failed (missing file, bad path, network error) |

| Property | Purpose |
|---|---|
| `asynchronous` | Load in the background (default `true`); set `false` only for tiny local images |
| `cache` | Cache the loaded image (default `true`) |
| `sourceSize` | Decode the image at a smaller size (`width`, `height`) to save memory |
| `progress` | Download/load progress from `0.0` to `1.0` |
| `status` | `Null` / `Ready` / `Loading` / `Error` |

---

## 7. Add to CMake

This folder's [`example/CMakeLists.txt`](example/CMakeLists.txt) already wires everything up. The parts that matter for the resource are:

```cmake
cmake_minimum_required(VERSION 3.16)

project(ImageExample VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTORCC ON)                 # ← run rcc on .qrc files

find_package(Qt6 REQUIRED COMPONENTS Quick)
qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appImageExample
    main.cpp
)

qt_add_qml_module(appImageExample
    URI ImageExample
    VERSION 1.0
    QML_FILES
        Main.qml
    RESOURCES
        resources.qrc                 # ← embeds images/bmwImg.jpg
)

target_link_libraries(appImageExample
    PRIVATE Qt6::Quick
)

# Keep images/ next to the build output so the working-directory method
# ("file:images/bmwImg.jpg") also finds the file for the built executable.
file(COPY ${CMAKE_CURRENT_SOURCE_DIR}/images DESTINATION ${CMAKE_CURRENT_BINARY_DIR})
```

Build and run:

```bash
cd 05.QML_Basic_Elements/10.Image/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appImageExample
```

All three methods then work:

| Way | Why it works in the built app |
|---|---|
| 1 — working directory | `file(COPY images …)` puts `images/bmwImg.jpg` in the build directory (the app's working directory) |
| 2 — resource | `resources.qrc` is compiled into the executable, so `qrc:/images/bmwImg.jpg` is always found |
| 3 — absolute path | Works once you replace the placeholder with a real file path on your machine |

> **Why does `qml Main.qml` not show way 2?** Running the `.qml` file directly with the `qml` tool does not invoke `rcc`, so the `.qrc` resource is not embedded in any binary yet. Build with CMake (or list the `.qrc` in your project) to load `qrc:/images/bmwImg.jpg`.
>
> To embed a resource in **another** project (for example `HelloQt6` from [chapter 03](../../03.New_Project/README.md)): set `CMAKE_AUTORCC ON`, and either add the `.qrc` under `RESOURCES` in `qt_add_qml_module()` or list it directly in `qt_add_executable()`'s source list.

---

## 8. `Image` properties

### `fillMode`

Controls how the image is fitted into the item's `width × height`:

| `fillMode` | Behaviour |
|---|---|
| `Image.Stretch` | **Default** — stretches to fill the whole item (may distort) |
| `Image.PreserveAspectFit` | Scales while keeping aspect ratio; whole image visible, empty bands may appear |
| `Image.PreserveAspectCrop` | Scales while keeping aspect ratio; fills the item, overflowing parts are cropped |
| `Image.Tile` | Repeats the image in both directions |
| `Image.TileVertically` | Repeats vertically |
| `Image.TileHorizontally` | Repeats horizontally |
| `Image.Pad` | Keeps the image's natural size; remaining area is transparent |

```text
Source 2:1 image into a 1:1 box:
Stretch             PreserveAspectFit       PreserveAspectCrop
┌────────┐          ┌────────┐              ┌────────┐
│▓▓▓▓▓▓▓▓│          │        │              │▓▓▓▓▓▓▓▓│
│▓▓▓▓▓▓▓▓│          │▓▓▓▓▓▓▓▓│              │▓▓▓▓▓▓▓▓│
│▓▓▓▓▓▓▓▓│          │▓▓▓▓▓▓▓▓│              │▓▓▓▓▓▓▓▓│
│▓▓▓▓▓▓▓▓│          │        │              │▓▓▓▓▓▓▓▓│
└────────┘          └────────┘              └────────┘
(distorted)         (empty bars)            (edges cropped)
```

### Other useful properties

| Property | Description |
|---|---|
| `source` | `url` of the image |
| `sourceSize` | `size` — decode the image at this resolution (memory optimisation) |
| `fillMode` | Fitting behaviour (table above) |
| `asynchronous` | Load in background (default `true`) |
| `cache` | Cache the image (default `true`) |
| `smooth` | Smooth filtering when scaling (default `true`) |
| `mipmap` | Generate mipmaps when scaling down (default `false`) |
| `status` / `progress` | Load state and progress |
| `mirror` | Mirror the image horizontally (default `false`) |
| `horizontalAlignment` / `verticalAlignment` | Placement inside the item when the image is smaller |

---

## 9. Comparison and best practices

| Method | Syntax | Where the file lives | Pros | Cons |
|---|---|---|---|---|
| **Working directory** | `"file:images/a.jpg"` | Next to the running app's cwd | Simple during development | Breaks if cwd changes or file is missing |
| **Qt resource (`.qrc`)** | `"qrc:/images/a.jpg"` or `":/images/a.jpg"` | Embedded in the binary by `rcc` | Portable, fast, no loose files | Must be listed in `.qrc` + CMake before build |
| **Absolute path** | `"file:///home/…/a.jpg"` | Anywhere on the filesystem | Works for user-chosen files | Machine-specific, permissions, not portable |
| **Network URL** | `"https://…/a.jpg"` | Remote server | Always up to date, no bundling | Needs internet, async, error handling |

**Best practices**

1. **Prefer `.qrc` resources** for images that ship with the application.
2. **Handle errors** with `onStatusChanged` / `status === Image.Error`.
3. **Use `sourceSize` / `fillMode`** instead of loading huge images and scaling them visually.
4. **Keep absolute paths** only for user-selected or external files.
5. **Use `qrc:/` or `:/` consistently** — both resolve to the same resource tree.

---

## 10. Common mistakes

- ❌ **Using `file://` for an absolute path with only two slashes** → `file://home/...` treats `home` as a host. Linux/macOS absolute paths need `file:///home/...`.
- ❌ **Forgetting to add the `.qrc` to CMake** → `qrc:/images/bmwImg.jpg` resolves to nothing and you get `Image.Error`.
- ❌ **Mismatched prefix/file in `.qrc`** → with `prefix="/"` and `<file>images/bmwImg.jpg</file>`, the URL is `qrc:/images/bmwImg.jpg`; a different prefix (e.g. `prefix="/assets"`) changes the URL to `qrc:/assets/images/bmwImg.jpg` and a wrong path silently gives `Image.Error`.
- ❌ **Relative path that works in `qml Main.qml` but not in the built app** → the working directory differs after building; use `.qrc` or copy the image to the build/working directory.
- ❌ **Forgetting `width` / `height`** → the `Image` uses the image's natural pixel size, which may be huge.
- ❌ **Relying on a network image for critical UI** → if the network is down or the URL is wrong, `status` becomes `Image.Error` and nothing is drawn.
- ❌ **Expecting `PreserveAspectCrop` to resize the item** → it crops inside the item's fixed bounds; set the desired `width` / `height` yourself.

---

## 11. Exercise

1. Replace the absolute path in `example/Main.qml` with a valid image on your machine and confirm the third column displays it.
2. Add a fourth `Image` using `source: "https://..."` with `asynchronous: true` and log `progress` in `onProgressChanged`.
3. Compare `fillMode: Image.Stretch` vs `Image.PreserveAspectFit` vs `Image.PreserveAspectCrop` on the same image.
4. Add the image to `03.New_Project/HelloQt6` via its `.qrc` and CMake as shown in [§7](#7-add-to-cmake).
5. Bind a `Text` to the image's `status` and show "Loading…" / "Ready" / "Failed".

---

**Previous:** [09 — Item as Container](../09.Item/README.md)  
**Next:** [11 — Grouped Properties](../11.GroupedProperties/README.md)
