# 09 — Qt Quick Controls

> **Goal:** learn the standard **Qt Quick Controls** widgets — `Button`, `BusyIndicator`, `CheckBox`, `ComboBox`, `Dial`, `SwipeView`/`PageIndicator`, `ProgressBar`, `RangeSlider`, `Flickable`/`ScrollBar`, `Slider`, `Switch`, and `Pages`/`TabBar` — so you can build a real UI without reinventing every control.

This is chapter **09**, right after [08 — Positioners, Layouts and Model/View](../08.Positioners_Layouts_ModelView/README.md). Every topic below is an **index entry of its own**: a sub-folder with a focused `README.md` and a complete runnable project in its `example/` sub-folder.

**The one-sentence version:**

> **Qt Quick Controls are ready-made, styled, accessible widgets built on top of Qt Quick items; you import them with `import QtQuick.Controls` and configure them with properties and signals instead of drawing them from scratch.**

---

## Table of contents

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 00 | **Button** | [`00.Button`](00.Button/README.md) | Clickable push button: `text`, `highlighted`, `flat`, `checkable`, `RoundButton`, click signals |
| 01 | **BusyIndicator** | [`01.BusyIndicator`](01.BusyIndicator/README.md) | Spinner for unknown-duration work: `running`, size, simulated loading |
| 02 | **CheckBox** | [`02.CheckBox`](02.CheckBox/README.md) | Boolean options: `checked`, `ButtonGroup` exclusive groups, `tristate` "Select all" |
| 03 | **ComboBox** | [`03.ComboBox`](03.ComboBox/README.md) | Dropdown selector: array/`ListModel`, `textRole`, custom `delegate`, `displayText`, `editable` |
| 04 | **Dial / Knob** | [`04.Dial_Knob`](04.Dial_Knob/README.md) | Rotary control: `from`/`to`/`value`, `stepSize`, `wrap`, custom knob styling |
| 05 | **SwipeView + PageIndicator** | [`05.SwipeView_PageIndicator`](05.SwipeView_PageIndicator/README.md) | Swipeable pages and dot indicator with `interactive` dots |
| 06 | **ProgressBar** | [`06.ProgressBar`](06.ProgressBar/README.md) | Determinate `from`/`to`/`value` progress and `indeterminate` mode |
| 07 | **RangeSlider** | [`07.RangleSlider`](07.RangleSlider/README.md) | Two-handle range picker: `first.value` / `second.value`, `stepSize`, vertical |
| 08 | **Flickable + ScrollBar** | [`08.Flickable_ScrollBar`](08.Flickable_ScrollBar/README.md) | Scrollable content: `contentWidth`/`contentHeight`, `clip`, attached `ScrollBar` |
| 09 | **Slider** | [`09.Slider`](09.Slider/README.md) | Single-handle slider: range, `stepSize`, horizontal/vertical, `live: false` |
| 10 | **Switch** | [`10.Switch`](10.Switch/README.md) | On/off toggle: `checked`, `onToggled`, driving other properties |
| 11 | **Pages + TabBar** | [`11.Pages_TabBar`](11.Pages_TabBar/README.md) | Tabs with `TabBar` + `StackLayout`, navigation with `StackView` + `Page` |

> **Note on folder names:** the folders keep the names used in the source session (`04.Dial_Knob`, `07.RangleSlider`, `11.Pages_TabBar`). The Qt types are `Dial`, `RangeSlider`, and `TabBar`/`Page`/`StackView`.

---

## 1. What Qt Quick Controls are

**Qt Quick** gives you the drawing primitives — `Item`, `Rectangle`, `Text`, `Image`, `MouseArea`. **Qt Quick Controls** builds the widgets your users expect on top of them:

- they look like real controls (button, checkbox, slider, combo box, …)
- they handle hover, press, focus, keyboard, and touch automatically
- they follow a **style** (Basic, Fusion, Material, Universal, …) so you can change the entire look with one setting
- they are accessible and consistent across platforms

```qml
import QtQuick            // Window, Rectangle, Item, ...
import QtQuick.Controls   // Button, CheckBox, Slider, ComboBox, ...

Window {
    width: 400
    height: 300
    visible: true

    Button {
        anchors.centerIn: parent
        text: "Click me"
        onClicked: console.log("clicked")
    }
}
```

| | QtQuick | QtQuick Controls |
|---|---|---|
| **Provides** | Basic visual items and input handling | Ready-made UI widgets |
| **Import** | `import QtQuick` | `import QtQuick.Controls` |
| **Examples** | `Rectangle`, `Text`, `Image`, `MouseArea`, `ListView` | `Button`, `CheckBox`, `Slider`, `ComboBox`, `Switch` |
| **Interaction** | You implement it per item | Built in (hover, press, focus, keyboard) |
| **Styling** | You draw everything | Style system + per-control overrides |
| **Use for** | Layout, custom visuals, views | Standard form/control UI |

> For layout helpers (`ColumnLayout`, `GridLayout`, `StackLayout`) you also need `import QtQuick.Layouts`. The controls themselves do **not** include layout types.

---

## 2. The twelve controls at a glance

| Control | Purpose | Core property / signal | Topic |
|---|---|---|---|
| `Button` / `RoundButton` | Trigger an action | `text`, `onClicked` | [00](00.Button/README.md) |
| `BusyIndicator` | Show activity with unknown duration | `running` | [01](01.BusyIndicator/README.md) |
| `CheckBox` | Boolean option / tristate / exclusive group | `checked`, `checkState`, `ButtonGroup.group` | [02](02.CheckBox/README.md) |
| `ComboBox` | Pick one item from a list | `model`, `currentIndex`, `onActivated` | [03](03.ComboBox/README.md) |
| `Dial` | Pick a value by rotating (a "knob") | `value`, `angle`, `wrap` | [04](04.Dial_Knob/README.md) |
| `SwipeView` + `PageIndicator` | Swipe between pages / show dots | `currentIndex`, `count` | [05](05.SwipeView_PageIndicator/README.md) |
| `ProgressBar` | Show progress or busy bar | `value`, `indeterminate` | [06](06.ProgressBar/README.md) |
| `RangeSlider` | Pick a min … max range | `first.value`, `second.value` | [07](07.RangleSlider/README.md) |
| `Flickable` + `ScrollBar` | Scroll content larger than the view | `contentHeight`, `ScrollBar.vertical` | [08](08.Flickable_ScrollBar/README.md) |
| `Slider` | Pick one value on a track | `value`, `from`, `to` | [09](09.Slider/README.md) |
| `Switch` | Immediate on/off setting | `checked`, `onToggled` | [10](10.Switch/README.md) |
| `Pages` + `TabBar` | Tabs and push/pop navigation | `TabBar.currentIndex`, `StackView.push` | [11](11.Pages_TabBar/README.md) |

---

## Preview gallery

Screenshots of every example in this chapter (click a preview to open its topic):

| | | |
|---|---|---|
| [![Button example](00.Button/images/button.png)](00.Button/README.md)<br>**00 · Button** | [![BusyIndicator example](01.BusyIndicator/images/busyindicator.png)](01.BusyIndicator/README.md)<br>**01 · BusyIndicator** | [![CheckBox example](02.CheckBox/images/checkbox.png)](02.CheckBox/README.md)<br>**02 · CheckBox** |
| [![ComboBox example](03.ComboBox/images/combobox.png)](03.ComboBox/README.md)<br>**03 · ComboBox** | [![Dial example](04.Dial_Knob/images/dial-knob.png)](04.Dial_Knob/README.md)<br>**04 · Dial / Knob** | [![SwipeView and PageIndicator example](05.SwipeView_PageIndicator/images/swipeview-pageindicator.png)](05.SwipeView_PageIndicator/README.md)<br>**05 · SwipeView + PageIndicator** |
| [![ProgressBar example](06.ProgressBar/images/progressbar.png)](06.ProgressBar/README.md)<br>**06 · ProgressBar** | [![RangeSlider example](07.RangleSlider/images/rangeslider.png)](07.RangleSlider/README.md)<br>**07 · RangeSlider** | [![Flickable and ScrollBar example](08.Flickable_ScrollBar/images/flickable-scrollbar.png)](08.Flickable_ScrollBar/README.md)<br>**08 · Flickable + ScrollBar** |
| [![Slider example](09.Slider/images/slider.png)](09.Slider/README.md)<br>**09 · Slider** | [![Switch example](10.Switch/images/switch.png)](10.Switch/README.md)<br>**10 · Switch** | [![Pages and TabBar example](11.Pages_TabBar/images/pages-tabbar.png)](11.Pages_TabBar/README.md)<br>**11 · Pages + TabBar** |

---

## 3. How the examples are built

Every topic folder keeps its notes in `README.md`, its code in an **`example/`** sub-folder (a complete, standalone **Qt 6 / CMake project**), and its screenshot in `images/`:

```text
09.QuickControls/00.Button/
├── README.md          ← the topic notes (with the screenshot embedded)
├── images/
│   └── button.png     ← screenshot of the running example
└── example/           ← complete CMake project
    ├── CMakeLists.txt
    ├── main.cpp
    └── Main.qml
```

| File (inside `example/`) | Role |
|---|---|
| `CMakeLists.txt` | Build script — links `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts` and registers `Main.qml` as a QML module |
| `main.cpp` | C++ entry point — `QGuiApplication` + `QQmlApplicationEngine` loading `Main.qml` (fully commented) |
| `Main.qml` | The QML demo (fully commented) |

The examples share a dark, card-based layout so each control is easy to see:

- a `Label` title and explanation at the top
- one or more `Rectangle` "cards" with the control inside
- a status bar or value label that shows the control's current state
- plain `QtQuick` (`Rectangle`, `Row`, `Column`) for the cards — only the control being demonstrated comes from `QtQuick.Controls`

---

## 4. How to run the examples

### Option A — Qt Creator (recommended)

Open the topic's `example/CMakeLists.txt` as a project, select a Qt 6 kit, press **Run**.

### Option B — terminal (CMake)

```bash
cd 09.QuickControls/00.Button/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appButtonExample
```

Replace `CMAKE_PREFIX_PATH` with your Qt 6 installation (for example `~/Qt/6.10.2/gcc_64`). The executable per folder:

| Folder | Executable / target | QML module URI |
|---|---|---|
| `00.Button` | `appButtonExample` | `Button` |
| `01.BusyIndicator` | `appBusyIndicatorExample` | `BusyIndicator` |
| `02.CheckBox` | `appCheckBoxExample` | `CheckBox` |
| `03.ComboBox` | `appComboBoxExample` | `ComboBox` |
| `04.Dial_Knob` | `appDialKnobExample` | `DialKnob` |
| `05.SwipeView_PageIndicator` | `appSwipeViewPageIndicatorExample` | `SwipeViewPageIndicator` |
| `06.ProgressBar` | `appProgressBarExample` | `ProgressBar` |
| `07.RangleSlider` | `appRangeSliderExample` | `RangeSlider` |
| `08.Flickable_ScrollBar` | `appFlickableScrollBarExample` | `FlickableScrollBar` |
| `09.Slider` | `appSliderExample` | `Slider` |
| `10.Switch` | `appSwitchExample` | `Switch` |
| `11.Pages_TabBar` | `appPagesTabBarExample` | `PagesTabBar` |

> The QML module URI is also the `loadFromModule("<URI>", "Main")` argument in `main.cpp`; the files inside each example are always `Main.qml`, `main.cpp`, and `CMakeLists.txt`.

### Option C — Qt's `qml` runtime (no build, fastest for quick edits)

```bash
cd 09.QuickControls/00.Button/example
qml Main.qml
```

`qml` ships with Qt 6 (in the Qt installation's `bin/` folder). Run it from the `example/` folder so relative resources resolve.

---

## 5. Styling and themes

Qt Quick Controls are drawn by a **style**. You can change the whole application's look with one setting:

| Style | Look | How to select |
|---|---|---|
| `Basic` | Flat, neutral — the default when no style is set | `QT_QUICK_CONTROLS_STYLE=Basic` |
| `Fusion` | Desktop-native look (KDE/Windows-like) | `QT_QUICK_CONTROLS_STYLE=Fusion` |
| `Material` | Google Material Design | `QT_QUICK_CONTROLS_STYLE=Material` |
| `Universal` | Microsoft Universal Design | `QT_QUICK_CONTROLS_STYLE=Universal` |
| `Imagine` | Image-based style | `QT_QUICK_CONTROLS_STYLE=Imagine` |

You can set the style in C++ before creating the engine:

```cpp
QQuickStyle::setStyle("Fusion");
```

…or in a `qtquickcontrols2.conf` file placed next to the executable / in the resource system. Inspect the docs for the style you choose — some styles add extra properties (e.g. Material's `accent`).

### Per-control customization

Every control is built from parts so you can restyle a single instance:

| Part | What it is |
|---|---|
| `background` | The control's background item |
| `contentItem` | The text/icon area |
| `indicator` | The check box / switch thumb / slider handle (where applicable) |
| `delegate` | The per-item component in a `ComboBox` popup |
| `handle` | The rotating marker of a `Dial` |

Override them when you need a one-off look; prefer the style system when you want a consistent app-wide theme.

---

## 6. Controls vs plain QtQuick

| You need… | Use |
|---|---|
| A clickable action with text/hover/focus/keyboard | `Button` |
| A boolean form option | `CheckBox` |
| An immediate on/off setting | `Switch` |
| Pick one of many | `ComboBox` |
| Pick a number in a range | `Slider` / `RangeSlider` / `Dial` |
| Show progress | `ProgressBar` (known %) / `BusyIndicator` (unknown) |
| A custom drawn visual (shape, chart, card) | Plain QtQuick (`Rectangle`, `Image`, …) |
| A long scrollable list of data | `ListView` / `GridView` (see [chapter 08](../08.Positioners_Layouts_ModelView/README.md)) |

**Rule of thumb:** if the user expects a standard control, use the Controls type. If you need a bespoke visual or animation, build it from QtQuick items — and only wrap it in a control when it needs a full interactive API.

---

## 7. Common mistakes

- ❌ **Forgetting `import QtQuick.Controls`.** Controls live in a separate module from `QtQuick`.
- ❌ **Using `MouseArea` on top of a control.** Controls already handle pointer, hover and keyboard input.
- ❌ **Forgetting `import QtQuick.Layouts` for `ColumnLayout` / `RowLayout` / `StackLayout`.** Layouts are a different module.
- ❌ **Mixing `Layout.*` and anchors on the same child.** Pick one geometry system per item.
- ❌ **Blocking the GUI thread.** Animated controls (`BusyIndicator`, `ProgressBar`, transitions) cannot animate while a long synchronous task runs.
- ❌ **Hard-coding colors instead of using the palette or style.** The app will look broken under another style.
- ❌ **Setting `visible: false` to disable a control.** Use `enabled: false` to keep the layout stable.
- ❌ **Binding a control's state property and also letting the user change it.** The user's change overwrites the binding; keep one source of truth and update it in the handler.
- ❌ **Creating hundreds of pages or rows eagerly.** `SwipeView` pages and `Flickable` children are all instantiated; use `StackView`/`Loader`/`ListView` for large sets.

---

## 8. Key takeaways

- **Qt Quick Controls = styled, interactive widgets** built on Qt Quick: import `QtQuick.Controls`, lay them out with `QtQuick.Layouts`.
- **Every control follows the same pattern:** a property for its state (`checked`, `value`, `currentIndex`, `running`, …), a signal for user interaction (`clicked`, `activated`, `toggled`, `moved`, …), and a value to bind to.
- **Bind, don't assign:** bind labels and other UI to `value` / `checked` / `currentIndex`; use handlers for side effects.
- **Distinguish user actions from programmatic changes:** `activated` vs `currentIndexChanged`, `toggled` vs `checkedChanged`, `moved` vs `valueChanged`.
- **Pick the right control for the job:** `Switch` vs `CheckBox`, `ProgressBar` vs `BusyIndicator`, `Slider` vs `RangeSlider` vs `Dial`, `SwipeView` vs `StackView`.
- **Scrollable content needs explicit content size:** `Flickable` works only when `contentWidth`/`contentHeight` exceed its own size — and attach `ScrollBar` to show where you are.
- **Styling is a system:** choose a style globally; override `background`/`contentItem`/`indicator` only when you need a local change.

---

## 9. References

- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — the Quick Controls examples this chapter is based on.
- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8).
- Qt documentation: [Qt Quick Controls](https://doc.qt.io/qt-6/qtquick-controls-qmlmodule.html) · [Styled Controls](https://doc.qt.io/qt-6/qtquickcontrols-index.html) · [Button](https://doc.qt.io/qt-6/qml-qtquick-controls-button.html) · [CheckBox](https://doc.qt.io/qt-6/qml-qtquick-controls-checkbox.html) · [ComboBox](https://doc.qt.io/qt-6/qml-qtquick-controls-combobox.html) · [Dial](https://doc.qt.io/qt-6/qml-qtquick-controls-dial.html) · [SwipeView](https://doc.qt.io/qt-6/qml-qtquick-controls-swipeview.html) · [ProgressBar](https://doc.qt.io/qt-6/qml-qtquick-controls-progressbar.html) · [RangeSlider](https://doc.qt.io/qt-6/qml-qtquick-controls-rangeslider.html) · [Slider](https://doc.qt.io/qt-6/qml-qtquick-controls-slider.html) · [Switch](https://doc.qt.io/qt-6/qml-qtquick-controls-switch.html) · [TabBar](https://doc.qt.io/qt-6/qml-qtquick-controls-tabbar.html) · [StackView](https://doc.qt.io/qt-6/qml-qtquick-controls-stackview.html).
- Local source exercises: [`OnSession/session_3/controls/`](../OnSession/session_3/controls/README.md).

---

**Previous chapter:** [08 — Positioners, Layouts and Model/View](../08.Positioners_Layouts_ModelView/README.md)  
**Next chapter:** [10 — Navigation Between Pages](../10.Navigation_Between_Pages/README.md)
