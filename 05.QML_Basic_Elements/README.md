# 05 — QML Basic Elements

> **Goal:** learn the **visual building blocks** every Qt Quick UI is made of — `Window`, `Item`, `Rectangle`, `Text`, `Image`, `MouseArea` — together with the QML language pieces that drive them: **data types**, **property bindings**, the **`Qt` global object**, **property change handlers**, and **grouped properties**.

This is chapter **05**, right after [04 — Build Pipeline and Runtime](../04.Qml_Build_Pipeline_and_Runtime/README.md). Every topic below is an **index entry of its own**: a sub-folder with a focused `README.md` and a complete runnable project in its `example/` sub-folder (`CMakeLists.txt`, `main.cpp`, fully commented `Main.qml`).

**The one-sentence version:**

> A Qt Quick UI is a **tree of visual elements** (`Window` → `Item` → `Rectangle` / `Text` / `Image`) whose properties are kept in sync automatically by **bindings**, changed by **input** (`MouseArea`), and written with QML's **built-in data types** and **grouped property** syntax.

---

## Table of contents

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 1 | **Window** | [`01.Window`](01.Window/README.md) | The root OS window: size, title, visibility, lifecycle, `Window` vs `Item` vs `ApplicationWindow` |
| 2 | **Rectangle** | [`02.Rectangle`](02.Rectangle/README.md) | Filled rectangles, rounded corners (`radius`), borders, gradients, antialiasing |
| 3 | **Text** | [`03.Text`](03.Text/README.md) | Showing strings: color, font, alignment, wrapping, eliding, rich text |
| 4 | **Data types** | [`04.DataTypes`](04.DataTypes/README.md) | QML value types (`int`, `real`, `string`, `url`, `color`, `point`, `size`, `rect`, …), `var`, JS values, conversions |
| 5 | **Property bindings** | [`05.PropertyBindings`](05.PropertyBindings/README.md) | Reactive `property: expression` bindings, how they update, breaking and re-creating them (`Binding`, `Qt.binding()`), loops |
| 6 | **MouseArea** | [`06.MouseArea`](06.MouseArea/README.md) | Making an area clickable / hoverable: `onClicked`, `onPressed`, `onEntered`, buttons, cursor, mouse event |
| 7 | **QtGlobalObject** | [`07.QtGlobalObject`](07.QtGlobalObject/README.md) | The built-in `Qt` object: colors, date/time, platform/locale, dynamic object creation, MD5, enums |
| 8 | **propertyChangeHandlers** | [`08.PropertyChangeHandlers`](08.PropertyChangeHandlers/README.md) | Reacting to changes with `on<Property>Changed` handlers vs bindings |
| 9 | **Item** | [`09.Item`](09.Item/README.md) | The invisible base container: geometry, parenting, coordinate system, z-order, clipping |
| 10 | **Image** | [`10.Image`](10.Image/README.md) | Displaying images and the **3 ways** to load them: working directory, `.qrc` resource, absolute `file:///` path (+ network URL) |
| 11 | **Grouped Properties** | [`11.GroupedProperties`](11.GroupedProperties/README.md) | Grouping sub-properties (`border.*`, `font.*`, `anchors.*`) in dot, block, and inline syntax |

---

## 1. The map of the chapter

```text
Window  ← the OS window (root of the scene)
└── Item  ← invisible container: x, y, width, height, anchors, clip
    ├── Rectangle   ← filled / rounded / bordered box
    ├── Text        ← styled string
    ├── Image       ← bitmap from working dir, qrc, file:/// or https://
    └── MouseArea   ← invisible click / hover / drag area

Language layer that drives all of them:
  Data types       → what each property holds (int, real, color, url, var, …)
  Property bindings → width: parent.width / 2  (auto-updates)
  Change handlers   → onWidthChanged: { ... }  (side effects)
  Qt global object  → Qt.rgba(), Qt.formatDateTime(), Qt.createQmlObject(), …
  Grouped properties → border { color: "blue"; width: 2 } / font.pointSize: 13
```

---

## 2. How the topics connect

| Layer | Topic | Depends on |
|---|---|---|
| **Root** | [Window](01.Window/README.md) | — |
| **Container** | [Item](09.Item/README.md) | Window |
| **Visual primitives** | [Rectangle](02.Rectangle/README.md), [Text](03.Text/README.md), [Image](10.Image/README.md) | Item |
| **Input** | [MouseArea](06.MouseArea/README.md) | Item / Rectangle |
| **Language** | [Data types](04.DataTypes/README.md) → [Property bindings](05.PropertyBindings/README.md) → [Property change handlers](08.PropertyChangeHandlers/README.md) | — |
| **Helpers** | [QtGlobalObject](07.QtGlobalObject/README.md), [Grouped Properties](11.GroupedProperties/README.md) | Data types |

> **Suggested reading order:** Window → Rectangle → Text → Data types → Property bindings → MouseArea → QtGlobalObject → propertyChangeHandlers → Item → Image → Grouped Properties. That is the order of the numbered folders.

---

## 3. How to run the examples

Every topic folder keeps its notes in `README.md` and its code in an **`example/`** sub-folder, which is a complete, standalone **Qt 6 / CMake project**:

```text
05.QML_Basic_Elements/01.Window/
├── README.md          ← the topic notes
└── example/           ← complete CMake project
    ├── CMakeLists.txt
    ├── main.cpp
    └── Main.qml
```

| File (inside `example/`) | Role |
|---|---|
| `CMakeLists.txt` | Build script — creates the executable and registers `Main.qml` as a QML module |
| `main.cpp` | C++ entry point — `QGuiApplication` + `QQmlApplicationEngine` loading `Main.qml` (fully commented) |
| `Main.qml` | The QML example itself (fully commented) |
| `resources.qrc`, `images/` | Only in [`10.Image/example/`](10.Image/example) — embeds `bmwImg.jpg` for the `qrc:/` method |

### Option A — Qt Creator (recommended)

Open the topic's `example/CMakeLists.txt` as a project, select a Qt 6 kit, press **Run**.

### Option B — terminal (CMake)

```bash
cd 05.QML_Basic_Elements/01.Window/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appWindowExample
```

Replace the `CMAKE_PREFIX_PATH` with your Qt 6 installation (for example `~/Qt/6.10.2/gcc_64`). The executable to launch per folder:

| Folder | Executable / target | QML module URI |
|---|---|---|
| `01.Window` | `appWindowExample` | `WindowExample` |
| `02.Rectangle` | `appRectangleExample` | `RectangleExample` |
| `03.Text` | `appTextExample` | `TextExample` |
| `04.DataTypes` | `appDataTypesExample` | `DataTypesExample` |
| `05.PropertyBindings` | `appPropertyBindingsExample` | `PropertyBindingsExample` |
| `06.MouseArea` | `appMouseAreaExample` | `MouseAreaExample` |
| `07.QtGlobalObject` | `appQtGlobalObjectExample` | `QtGlobalObjectExample` |
| `08.PropertyChangeHandlers` | `appPropertyChangeHandlersExample` | `PropertyChangeHandlersExample` |
| `09.Item` | `appItemExample` | `ItemExample` |
| `10.Image` | `appImageExample` | `ImageExample` |
| `11.GroupedProperties` | `appGroupedPropertiesExample` | `GroupedPropertiesExample` |

> **Image example:** build it with CMake to see all three methods — the `.qrc` resource is embedded in the binary, and the `images/` folder is copied next to the build output so the working-directory path works too. The third image uses a placeholder absolute path; edit it in `example/Main.qml`.

### Option C — Qt's `qml` runtime (no build, fastest for quick edits)

```bash
cd 05.QML_Basic_Elements/01.Window/example
qml Main.qml
```

`qml` ships with Qt 6 (in the Qt installation's `bin/` folder). Run it from the example's folder so relative paths resolve. Capabilities such as `Button` / `Slider` come from `import QtQuick.Controls`; everything else only needs `import QtQuick`.

---

## 4. One-page quick reference

| Concept | Minimal syntax | Where |
|---|---|---|
| Window | `Window { width: 640; height: 480; visible: true; title: "App" }` | [01](01.Window/README.md) |
| Rectangle | `Rectangle { width: 100; height: 100; color: "red"; radius: 12 }` | [02](02.Rectangle/README.md) |
| Text | `Text { text: "Hello"; color: "white"; font.pixelSize: 20 }` | [03](03.Text/README.md) |
| Property | `property int count: 0` | [04](04.DataTypes/README.md) |
| Binding | `width: parent.width / 2` | [05](05.PropertyBindings/README.md) |
| Clickable | `MouseArea { anchors.fill: parent; onClicked: ... }` | [06](06.MouseArea/README.md) |
| Qt singleton | `Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm:ss")` | [07](07.QtGlobalObject/README.md) |
| Change handler | `onCountChanged: console.log(count)` | [08](08.PropertyChangeHandlers/README.md) |
| Container | `Item { id: box; width: 400; height: 250 }` | [09](09.Item/README.md) |
| Image (3 ways) | `source: "file:a.jpg"` / `"qrc:/images/a.jpg"` / `"file:///abs/a.jpg"` | [10](10.Image/README.md) |
| Grouped property | `border { color: "blue"; width: 4 }` | [11](11.GroupedProperties/README.md) |

---

## 5. Key takeaways

- **`Window` is the root, `Item` is the invisible base, and `Rectangle` / `Text` / `Image` are the visible primitives** — all of them are pre-written C++ classes exposed to QML (see [02 → QML vs Qt Quick](../02.Frontend_Backend/README.md#3-qml-vs-qt-quick)).
- **Properties are typed by QML's data types**; assigning an expression creates a **binding** that re-evaluates whenever any dependency changes.
- **Bindings compute values; change handlers (`onXChanged`) perform side effects** — keep handlers lightweight and avoid writing to the same property inside its own handler.
- **`MouseArea` adds input without drawing anything**, so it is usually declared inside the item it should make clickable.
- **Grouped properties** (`border.*`, `font.*`, `anchors.*`) are just value-type sub-properties and can be written in dot, block, or inline form.
- **For images, prefer `.qrc` resources** for assets that ship with the app; relative paths depend on the working directory and absolute paths are machine-specific.

---

## 6. References

- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — basic elements, data types, bindings, `Qt` global object, change handlers, Items, Images.
- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8).
- Qt documentation: [QML Types](https://doc.qt.io/qt-6/qmltypes.html) · [Property Binding](https://doc.qt.io/qt-6/qtqml-syntax-propertybinding.html) · [Signal and Handler Event System](https://doc.qt.io/qt-6/qtqml-syntax-signals.html) · [Image](https://doc.qt.io/qt-6/qml-qtquick-image.html) · [The Qt Resource System](https://doc.qt.io/qt-6/resources.html).
- Local source exercises: [`OnSession/session_2/`](../OnSession/session_2/README.md).

---

**Previous chapter:** [04 — QML Build Pipeline and Runtime](../04.Qml_Build_Pipeline_and_Runtime/README.md)  
**Next chapter:** [06 — QML More Elements](../06.QML_More_Elements/README.md)
