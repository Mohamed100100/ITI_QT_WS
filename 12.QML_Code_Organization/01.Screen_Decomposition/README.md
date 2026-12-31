# 01 — Screen Decomposition

> **Goal:** take one full screen view, slice it into a few big regions (header, body, bottom bar), give each region its own QML file, and let a screen file compose those regions — so no single QML file is huge and every piece has one job.

**The one-sentence version:**

> Start from the full picture, draw boxes around its big regions, give each box a PascalCase QML file with a small property/signal API, and let the screen file compose them: the header, the body and the bottom bar each live in their own file, and the screen only arranges them and owns the little state they share.

This topic is part of [chapter 12 — QML Code Organization and Design Structure](../README.md).

---

## Table of contents

1. [What it is](#1-what-it-is)
2. [Key properties and API](#2-key-properties-and-api)
3. [Signals, methods and handlers](#3-signals-methods-and-handlers)
4. [How the example is built](#4-how-the-example-is-built)
5. [Example in this folder](#5-example-in-this-folder)
6. [Line by line](#6-line-by-line)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)
9. [Quick Q&A](#9-quick-qa)

---

## 1. What it is

Most QML projects start as one `Main.qml` that grows to hundreds of lines: a title bar, some cards, a status strip and a few buttons all mixed together. Reading it becomes hard because visual layout, styling and behavior are interleaved, and changing one region risks breaking another.

**Screen decomposition** is the habit of looking at the finished screen first, then cutting it into a few large, obvious regions. The workflow — the same one used in `Projects/Wireless_Control` — is:

1. **Look at the full view.** Describe the screen in one sentence: *"a top bar with title + refresh, a body with cards, and a bottom status bar"*.
2. **Draw the boxes.** Sketch the regions on paper or in comments:
   ```text
   ┌──────────────────────────────────────────┐
   │ AppHeader        title · subtitle · Ref │  fixed height
   ├──────────────────────────────────────────┤
   │ DashboardBody    cards / main content    │  fills remaining space
   ├──────────────────────────────────────────┤
   │ BottomBar        status text             │  fixed height
   └──────────────────────────────────────────┘
   ```
3. **Create one QML file per box.** `AppHeader.qml`, `DashboardBody.qml`, `BottomBar.qml`. Each file draws *only* its own region.
4. **Give each file a small public API.** Header takes `title`/`subtitle` and emits `refreshClicked()`; body takes `refreshCount`; bottom bar takes `statusText`. Everything else (colors, margins, inner layout) stays private.
5. **Create the screen file.** `DashboardScreen.qml` composes the three pieces in a `ColumnLayout` and owns the state shared between them (`refreshCount`).
6. **Let the app shell host the screen.** `Main.qml` only creates the `Window` and places `DashboardScreen { anchors.fill: parent }`. In a bigger app with several screens, the shell (`StackView`/`TabBar`) lives in `Main.qml` and pushes screen files like `DashboardScreen.qml`, exactly like `Projects/Wireless_Control/Main.qml` hosts a `StackView` with `Splash` and `Home`, and `WifiScreen/WifiScreen.qml` composes `Header`, `Scan_Button` and the Wi-Fi list.

### Why split a screen at all?

- **Small files are readable.** Each file fits on one screen mentally; the header file never mentions cards, the body file never mentions the bottom bar.
- **Single responsibility.** A region owns its layout and styling; the screen owns the arrangement and the shared state.
- **Independent changes.** Restyle the bottom bar without touching the body; add a button to the header without editing the whole screen.
- **Reuse.** A header or a status bar can be reused by the next screen.
- **Parallel work.** Two people can work on different regions of the same screen without merge conflicts.

### How big should a region be?

Split at **visual and logical boundaries** — not at every widget. A good region:

- has a clear name you would say out loud ("header", "body", "bottom bar", "sidebar", "empty state"),
- is roughly 50–200 lines,
- has a small API (a few properties in, a signal or two out),
- could be moved to another screen without dragging unrelated code with it.

If a region file starts growing past a comfortable size, repeat the same process inside it: split the body into `SummaryCards.qml` and `RecentList.qml`, and let the body compose those. Decomposition is recursive.

### Scaling up: a region can become a folder

In the small example every region is one file next to `DashboardScreen.qml`. In a bigger screen, each region can be a **folder** that holds more than one QML file plus **one combining QML file**; folders can nest as deep as the complexity requires, and at every level there is always one QML file that collects its children:

```text
screens/
└── dashboard/                          ← the big screen folder
    ├── DashboardScreen.qml             ← ONE screen composer: Header + Body + BottomBar
    ├── header/
    │   ├── Header.qml                  ← ONE header composer: title + search + actions
    │   ├── HeaderTitle.qml
    │   ├── HeaderSearch.qml
    │   └── HeaderActions.qml
    ├── body/
    │   ├── DashboardBody.qml           ← ONE body composer: summary + recent list
    │   ├── SummaryCards/
    │   │   ├── SummaryCards.qml        ← ONE composer for the card row
    │   │   ├── SummaryCard.qml
    │   │   └── ...
    │   └── RecentList.qml
    └── bottomBar/
        ├── BottomBar.qml               ← ONE footer composer: status + version
        ├── StatusText.qml
        └── VersionLabel.qml
```

```qml
// screens/dashboard/DashboardScreen.qml — the screen-level composer
import "header"
import "body"
import "bottomBar"

ColumnLayout {
    anchors.fill: parent
    Header { Layout.fillWidth: true }
    DashboardBody { Layout.fillWidth: true; Layout.fillHeight: true }
    BottomBar { Layout.fillWidth: true }
}

// screens/dashboard/header/Header.qml — the header-level composer
import "."

RowLayout {
    HeaderTitle { Layout.fillWidth: true }
    HeaderSearch { Layout.preferredWidth: 220 }
    HeaderActions {}
}
```

Why this scales:

- **The parent only sees one type per region** (`Header`, `DashboardBody`, `BottomBar`), even if the folder behind it contains ten files.
- **Each composer has a small job** — arranging its own children and passing data between them; it does not know about the other regions.
- **Folders can grow independently** — add a new piece inside `header/` and wire it in `header/Header.qml`; `DashboardScreen.qml` does not change.
- **Stop whenever it is simple enough** — a header that has one piece can stay a single `AppHeader.qml` file; promote it to a folder only when it has multiple parts or real complexity.
- **Same rules at every level** — the composer's name is the type its parent uses (`Header.qml` → `Header { }`), base names must stay unique across the module, every nested file goes in `QML_FILES`, and sub-folders are imported for `qml Main.qml` previews (see [topic 02](../02.Files_and_Naming/README.md)).

### Screen vs component vs app shell

| Layer | File example | Responsibility |
|---|---|---|
| **App shell** | `Main.qml` | Window, navigation (`StackView`), global services — knows *which* screen is shown |
| **Screen** | `DashboardScreen.qml` | Arranges the big regions, owns screen state, handles navigation signals |
| **Region / component** | `AppHeader.qml`, `DashboardBody.qml`, `BottomBar.qml` | Draws one region and exposes a small API; knows nothing about the shell |

The arrows point one way: the shell knows about screens, screens know about their regions, regions know only about themselves. A header never imports the screen; it just emits `refreshClicked()` and lets the screen decide what refreshing means.

---

## 2. Key properties and API

### The four files and their contract

| File | Role | Public API | Knows about |
|---|---|---|---|
| `AppHeader.qml` | Top bar | `property string title`, `property string subtitle`, `signal refreshClicked()` | Only itself |
| `DashboardBody.qml` | Main content | `property int refreshCount` | Only itself |
| `BottomBar.qml` | Status strip | `property string statusText` | Only itself |
| `DashboardScreen.qml` | Composes the 3 regions | `property int refreshCount` (screen state) | Its three regions |
| `Main.qml` | Window + hosts one screen | — | `DashboardScreen` |

### Layout API used by the composition

| Property | Where | Why |
|---|---|---|
| `implicitHeight` | `AppHeader`, `BottomBar` | Natural fixed height of a bar; a layout uses it as `preferredHeight` without the screen hard-coding 84 and 56 |
| `Layout.fillWidth: true` | All three regions | Each region spans the full screen width |
| `Layout.fillHeight: true` | `DashboardBody` | The body absorbs all space left between the header and the bottom bar |
| `spacing: 0` | Screen `ColumnLayout` | Regions provide their own internal padding; the dividers touch each other |
| `anchors.fill: parent` | Screen `ColumnLayout`, `Main` → screen | Propagates the window size down to the regions |

### Component API design rules (see topic 03 for depth)

- Give every public property a **sensible default** (`title: "Screen title"`).
- Name properties by **meaning**, not by appearance (`statusText`, not `labelTextOnLeft`).
- **Never** let a child file reference an id from another file. Header reports clicks with a signal; the screen passes data down with properties.
- Keep private ids inside the file (`root`, `accentDot`, internal labels). If the caller needs something from inside, expose a deliberate property or alias instead.

### The state flow in this example

```text
AppHeader  --refreshClicked()-->  DashboardScreen  (refreshCount += 1)
                                        │
                    ┌───────────────────┴───────────────────┐
                    ▼                                       ▼
          DashboardBody                               BottomBar
      refreshCount: screen.refreshCount        statusText: "Ready · refreshed N times"
       (shows N in the third card)                 (shows N in the status line)
```

One increment in the screen updates both the body and the bottom bar through normal property bindings. There is no manual syncing.

---

## 3. Signals, methods and handlers

| Signal / handler | Declared in | Handled in | Effect |
|---|---|---|---|
| `signal refreshClicked()` | `AppHeader.qml` | `DashboardScreen.qml` (`onRefreshClicked`) | `screen.refreshCount += 1` |
| `onRefreshClicked` | — | `DashboardScreen.qml` | Mutates the screen's single state property |
| property binding | `DashboardBody.refreshCount` / `BottomBar.statusText` | — | Re-evaluates automatically when `refreshCount` changes |

```qml
// AppHeader.qml — declare and emit the signal
signal refreshClicked()
Button {
    text: "Refresh"
    onClicked: root.refreshClicked()
}

// DashboardScreen.qml — listen and change state
AppHeader {
    onRefreshClicked: screen.refreshCount += 1
}
```

**Why a signal instead of a callback property?** Signals are the idiomatic QML event mechanism, work with `Connections`, support multiple listeners, and can carry typed parameters (`signal selected(int index)`). The header does not know or care what the screen does when the button is pressed.

**Why `implicitHeight` on the bars?** When a component is a child of a layout, the layout reads its `implicitHeight` as the preferred height. Setting `implicitHeight: 84` inside `AppHeader.qml` keeps the knowledge of "how tall a header is" in the header file, not in the screen layout.

---

## 4. How the example is built

This example is the **first, flat level** of the recursive structure: one screen file (`DashboardScreen.qml`) composing three region files (`AppHeader.qml`, `DashboardBody.qml`, `BottomBar.qml`) that sit next to it in `example/`. If any of those regions later contains several pieces of its own, it becomes a folder with one combining QML file and split parts inside (as shown in [section 1](#scaling-up-a-region-can-become-a-folder)), while `DashboardScreen.qml` keeps composing the regions by their entry-file names.

### Project structure

```text
01.Screen_Decomposition/
├── README.md
└── example/
    ├── CMakeLists.txt      # lists all 5 QML files in QML_FILES
    ├── main.cpp            # loads module ScreenDecompositionExample / Main
    ├── Main.qml            # Window; hosts DashboardScreen
    ├── DashboardScreen.qml # composes header + body + bottom bar
    ├── AppHeader.qml       # top bar (title, subtitle, Refresh signal)
    ├── DashboardBody.qml   # content cards; takes refreshCount
    └── BottomBar.qml       # status strip; takes statusText
```

### Composition diagram

```text
Window (Main.qml)
└── DashboardScreen (Rectangle, anchors.fill)
    └── ColumnLayout (anchors.fill, spacing 0)
        ├── AppHeader           Layout.fillWidth        implicitHeight: 84
        ├── DashboardBody       Layout.fillWidth+Height  ← takes refreshCount
        └── BottomBar           Layout.fillWidth        implicitHeight: 56
```

### How the example is split from one view

1. **Full view** — a dark dashboard with a title bar, three status cards in the middle, and a status strip at the bottom.
2. **Header** → `AppHeader.qml`: accent bar, title, subtitle, Refresh button; `implicitHeight: 84`; emits `refreshClicked()`.
3. **Body** → `DashboardBody.qml`: title, explanation, a `RowLayout` of three cards generated by a `Repeater`; receives `refreshCount` for the third card.
4. **Bottom bar** → `BottomBar.qml`: status dot, status text, hint label; `implicitHeight: 56`; receives `statusText`.
5. **Screen** → `DashboardScreen.qml`: a `ColumnLayout` with header, body, bottom bar; owns `refreshCount` and wires the header signal to that state.
6. **Shell** → `Main.qml`: `Window` with title, size limits, dark background, and one `DashboardScreen` filling it.

The screen file is 70 lines, and each region file is self-contained. If the app gained a second screen, `Main.qml` would hold a `StackView` and push `DashboardScreen` just like `Projects/Wireless_Control/Main.qml` does with its screens.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 01.Screen_Decomposition / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Screen decomposition — the application entry point.
// Goal  : show how the root file stays tiny while the screen itself is split
//         into smaller, single-purpose QML files.
//
// The app window only hosts ONE screen. Everything about the screen's layout
// lives in DashboardScreen.qml, which in turn composes AppHeader,
// DashboardBody and BottomBar.
//
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// Root OS window of the example.
Window {
    id: root

    // Initial window size; it is resizable (see chapter 11 for resizing rules).
    width: 980
    height: 640
    minimumWidth: 680
    minimumHeight: 480
    visible: true

    title: qsTr("12.01 — Screen Decomposition")
    color: "#12141c"

    // The window hosts one screen. The screen fills the whole content area.
    DashboardScreen {
        anchors.fill: parent
    }
}
```

### `DashboardScreen.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 01.Screen_Decomposition
// example / DashboardScreen.qml
// ----------------------------------------------------------------------------
// The SCREEN file: it does not draw the individual regions itself — it
// arranges the three big files that make up the full view:
//
//   ┌──────────────────────────────┐
//   │ AppHeader.qml                │  fixed height (title, subtitle, action)
//   ├──────────────────────────────┤
//   │ DashboardBody.qml            │  fills the remaining height (cards)
//   ├──────────────────────────────┤
//   │ BottomBar.qml                │  fixed height (status line)
//   └──────────────────────────────┘
//
// The screen also owns the small piece of state shared by the regions
// (refreshCount), passes it DOWN as a property, and listens to the header's
// signal coming UP. That keeps header/body/footer independent of each other.
// ============================================================================

// QtQuick: Rectangle, anchors.
import QtQuick

// QtQuick.Layouts: ColumnLayout to stack header/body/footer vertically.
import QtQuick.Layouts

// Root rectangle of the screen — this is what Main.qml places in the Window.
Rectangle {
    id: screen

    // Background color fills the screen.
    color: "#12141c"

    // ------------------------------------------------------------------------
    // Screen-level state (single source of truth for this screen)
    // ------------------------------------------------------------------------
    // Incremented whenever the header's Refresh button is clicked.
    // The body receives it as a property; the bottom bar shows it as text.
    property int refreshCount: 0

    // ------------------------------------------------------------------------
    // The full-view composition: header + body + bottom bar
    // ------------------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // 1) HEADER — full width, natural height from AppHeader's implicitHeight
        AppHeader {
            Layout.fillWidth: true

            // Properties passed DOWN into the header component.
            title: "Wireless Control"
            subtitle: "Dashboard overview — composed from three separate files"

            // Signal coming UP from the header.
            onRefreshClicked: {
                screen.refreshCount += 1
            }
        }

        // 2) BODY — takes all space left between header and bottom bar
        DashboardBody {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Property passed DOWN so the body can display the count.
            refreshCount: screen.refreshCount
        }

        // 3) BOTTOM BAR — full width, fixed height from BottomBar
        BottomBar {
            Layout.fillWidth: true
            statusText: "Ready · refreshed " + screen.refreshCount
                        + " time" + (screen.refreshCount === 1 ? "" : "s")
        }
    }
}
```

### `AppHeader.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 01.Screen_Decomposition / example / AppHeader.qml
// ----------------------------------------------------------------------------
// The HEADER component: one file, one job — the top bar of the screen.
//
// It exposes a small public API so the screen can configure it and react to it:
//   properties : title, subtitle   (text shown in the bar)
//   signal     : refreshClicked()  (emitted when the Refresh button is clicked)
//
// Everything else (colors, margins, structure) is private implementation.
// ============================================================================

// QtQuick: Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Root item of the component (a plain header bar).
Rectangle {
    id: root

    // Natural height of the header. The parent layout uses it as preferred size.
    implicitHeight: 84
    color: "#171a24"

    // ------------------------------------------------------------------------
    // Public API — set from the screen (or default values)
    // ------------------------------------------------------------------------
    property string title: "Screen title"
    property string subtitle: "Screen subtitle"

    // Emitted when the user clicks the Refresh button.
    signal refreshClicked()

    // ------------------------------------------------------------------------
    // Implementation — bottom divider line
    // ------------------------------------------------------------------------
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: "#2f3547"
    }

    // ------------------------------------------------------------------------
    // Implementation — accent bar, title/subtitle column, action button
    // ------------------------------------------------------------------------
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        spacing: 14

        // Small accent bar on the left.
        Rectangle {
            Layout.preferredWidth: 10
            Layout.preferredHeight: 44
            radius: 5
            color: "#7aa2f7"
        }

        // Title + subtitle column takes the remaining width.
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            Label {
                Layout.fillWidth: true
                text: root.title
                color: "white"
                font.pixelSize: 22
                font.bold: true
                elide: Text.ElideRight
            }

            Label {
                Layout.fillWidth: true
                text: root.subtitle
                color: "#9aa5ce"
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }

        // Action button: does not know what refreshing means — it only reports
        // the click through the refreshClicked() signal.
        Button {
            text: "Refresh"
            onClicked: root.refreshClicked()
        }
    }
}
```

### `DashboardBody.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 01.Screen_Decomposition
// example / DashboardBody.qml
// ----------------------------------------------------------------------------
// The BODY component: the main content area of the screen.
//
// It receives data from the screen through a property (refreshCount) and lays
// out three status cards. The cards are generated by a Repeater from a small
// inline array so the body file stays short and readable.
// ============================================================================

// Bound component behavior: the Repeater delegate below is a nested component
// that references the outer `root` id (root.refreshCount).
pragma ComponentBehavior: Bound

// QtQuick: Item, Rectangle, Text.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root item is an Item (not a Rectangle): the screen background shows through.
Item {
    id: root

    // ------------------------------------------------------------------------
    // Public input — passed down by DashboardScreen
    // ------------------------------------------------------------------------
    // Number of times the header's Refresh button was clicked.
    property int refreshCount: 0

    // ------------------------------------------------------------------------
    // Content
    // ------------------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Section title
        Label {
            Layout.fillWidth: true
            text: "Body — DashboardBody.qml"
            color: "white"
            font.pixelSize: 18
            font.bold: true
        }

        // Short explanation of the decomposition
        Label {
            Layout.fillWidth: true
            text: "The body owns the cards. It does not know about the header or the bottom bar — it only displays the refreshCount property passed to it."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD ROW — three cards sharing the width and the remaining height
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // A Repeater creates one delegate per object in the model array.
            Repeater {
                model: [
                    { title: "Wi-Fi", value: "HomeWiFi_5G", accent: "#5fd39a",
                      note: "Value comes from the body's own data" },
                    { title: "Bluetooth", value: "AirPods Pro", accent: "#7aa2f7",
                      note: "Value comes from the body's own data" },
                    { title: "Refreshes", value: "", accent: "#e79ac4",
                      note: "Header Refresh clicks, passed down as refreshCount" }
                ]

                // Each card is a layout child of the RowLayout.
                delegate: Rectangle {
                    id: card

                    // Model data and index declared as required properties.
                    required property var modelData
                    required property int index

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 14
                    color: "#1c1f2b"
                    border.color: "#2f3547"
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 8

                        // Accent dot
                        Rectangle {
                            Layout.preferredWidth: 14
                            Layout.preferredHeight: 14
                            radius: 7
                            color: card.modelData.accent
                        }

                        // Card title
                        Label {
                            text: card.modelData.title
                            color: "white"
                            font.pixelSize: 16
                            font.bold: true
                        }

                        // Card value: the third card shows the live refreshCount.
                        Label {
                            Layout.fillWidth: true
                            text: card.index === 2
                                  ? String(root.refreshCount)
                                  : card.modelData.value
                            color: card.modelData.accent
                            font.pixelSize: 15
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        // Explanation note
                        Label {
                            Layout.fillWidth: true
                            text: card.modelData.note
                            color: "#7c86a8"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }

                        // Spacer pushes the text to the top of the card.
                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }
    }
}
```

### `BottomBar.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 01.Screen_Decomposition / example / BottomBar.qml
// ----------------------------------------------------------------------------
// The BOTTOM BAR component: one file, one job — the status strip at the bottom.
//
// Public API:
//   property string statusText : text shown on the left of the bar
//
// It receives the status text from the screen as a property, so the bar does
// not need to know where the number comes from.
// ============================================================================

// QtQuick: Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root item of the component.
Rectangle {
    id: root

    // Natural height of the bar.
    implicitHeight: 56
    color: "#171a24"

    // ------------------------------------------------------------------------
    // Public API
    // ------------------------------------------------------------------------
    property string statusText: "Ready"

    // ------------------------------------------------------------------------
    // Top divider line
    // ------------------------------------------------------------------------
    Rectangle {
        anchors.top: parent.top
        width: parent.width
        height: 1
        color: "#2f3547"
    }

    // ------------------------------------------------------------------------
    // Content: status dot + status text + hint
    // ------------------------------------------------------------------------
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        spacing: 10

        // Green status dot
        Rectangle {
            Layout.preferredWidth: 10
            Layout.preferredHeight: 10
            radius: 5
            color: "#5fd39a"
        }

        // Status text fills the remaining width and elides if very narrow.
        Label {
            Layout.fillWidth: true
            text: root.statusText
            color: "#c0caf5"
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        // Static hint showing the three-file decomposition.
        Label {
            text: "Header · Body · Bottom bar"
            color: "#7c86a8"
            font.pixelSize: 12
        }
    }
}
```

---

## 6. Line by line

### `Main.qml`

- **`Window { id: root; ... }`** — the only top-level OS window; sets `width`, `height`, `minimumWidth`, `minimumHeight`, dark `color`, and `visible: true`.
- **`DashboardScreen { anchors.fill: parent }`** — the whole screen is placed into the window's content item and follows every resize (chapter 11). Nothing else lives here; when the app grows to multiple screens this is where the `StackView` or `TabBar` shell would go.

### `DashboardScreen.qml`

- **`import QtQuick` / `import QtQuick.Layouts`** — only what this file uses directly. No `QtQuick.Controls` import: the screen composes child files and does not create controls itself.
- **`Rectangle { id: screen; color: "#12141c" }`** — the screen background. It is the root composited into `Main.qml`.
- **`property int refreshCount: 0`** — the single piece of state shared by the regions. It lives in the screen because the header, body and bottom bar all care about it.
- **`ColumnLayout { anchors.fill: parent; spacing: 0 }`** — stacks the three regions vertically and makes them follow the screen size.
- **`AppHeader { Layout.fillWidth: true; title: ...; subtitle: ...; onRefreshClicked: screen.refreshCount += 1 }`** — sets the header's public properties (data down), listens to its signal (event up), and leaves the height to the header's `implicitHeight`.
- **`DashboardBody { Layout.fillWidth: true; Layout.fillHeight: true; refreshCount: screen.refreshCount }`** — fills the leftover vertical space and receives the state as a one-way binding.
- **`BottomBar { Layout.fillWidth: true; statusText: ... }`** — shows a derived string: `"Ready · refreshed N time(s)"`. The ternary pluralization is the screen's decision, not the bar's.

### `AppHeader.qml`

- **`Rectangle { id: root; implicitHeight: 84; color: "#171a24" }`** — root bar; its natural height is declared here.
- **`property string title` / `property string subtitle`** — public inputs with defaults.
- **`signal refreshClicked()`** — public output; the header reports the click but does not act on it.
- **Divider `Rectangle`** — anchored to the bottom edge, 1 px line separating the header from the body.
- **`RowLayout { anchors.fill: parent; anchors.leftMargin: 24; anchors.rightMargin: 24; spacing: 14 }`** — horizontal layout with internal padding.
- **Accent bar `Rectangle`** — 10 × 44 rounded bar, a purely private visual detail.
- **Title/subtitle `ColumnLayout` with `Layout.fillWidth: true`** — takes all remaining width; both `Label`s use `elide: Text.ElideRight` so a long title cannot push the Refresh button out.
- **`Button { text: "Refresh"; onClicked: root.refreshClicked() }`** — emits the signal; the header never touches `refreshCount`.

### `DashboardBody.qml`

- **`pragma ComponentBehavior: Bound`** — tells the engine the `Repeater` delegate is bound to this file's ids, so the delegate may read `root.refreshCount` unqualified-access warning free.
- **`Item { id: root }`** — not a `Rectangle`, so the screen background shows through; only takes `property int refreshCount: 0`.
- **`ColumnLayout { anchors.fill: parent; anchors.margins: 24; spacing: 16 }`** — body padding and vertical rhythm.
- **Section `Label`s** — title and explanation of the decomposition.
- **`RowLayout { Layout.fillWidth: true; Layout.fillHeight: true; spacing: 16 }`** — the card row fills the remaining body area.
- **`Repeater { model: [ { title, value, accent, note }, ... ] }`** — a small inline array of objects; each delegate declares `required property var modelData` and `required property int index`.
- **Card delegate `Rectangle`** — `Layout.fillWidth: true; Layout.fillHeight: true`, rounded, dark surface, the accent dot, title, value and note.
- **`text: card.index === 2 ? String(root.refreshCount) : card.modelData.value`** — the third card displays the live count passed down from the screen; the other two show their own model values.
- **`Item { Layout.fillHeight: true }`** — spacer pushing card content to the top.

### `BottomBar.qml`

- **`Rectangle { id: root; implicitHeight: 56; color: "#171a24" }`** — root strip with its own natural height.
- **`property string statusText: "Ready"`** — public input; the bar does not compute the status.
- **Top divider `Rectangle`** — 1 px line above the content.
- **`RowLayout`** — green status dot, `statusText` label with `Layout.fillWidth: true` + `elide`, and a static hint label on the right. Because the status label fills width and elides, the layout survives narrow windows.

---

## 7. Common mistakes

- ❌ **Building one giant `Main.qml`.** If a file mixes header, body, footer and business state, split it along the visual regions before adding more features.
- ❌ **Splitting at every widget.** A 20-line widget does not need its own file until it is reused or repeated; split by meaningful regions first, then recursively if a region grows.
- ❌ **Making folders without a single combining file per level.** A screen folder or region folder must always have one QML file that composes/collects its children and is the type its parent uses (`header/Header.qml` for the `header/` folder, `DashboardScreen.qml` for the screen); the parent should never import and wire the folder's individual parts directly.
- ❌ **Making the header reach into the body.** `AppHeader` must not reference `DashboardBody` or `screen.refreshCount`. Pass data down as properties and emit signals up.
- ❌ **Hard-coding bar heights in the screen layout.** Put `implicitHeight` inside the bar file; layouts pick it up as the preferred size.
- ❌ **Forgetting `Layout.fillHeight: true` on the flexible middle region.** Without it, the body collapses to its implicit height and leaves empty space at the bottom.
- ❌ **Using `anchors` on `Layout` children.** Inside `ColumnLayout`, use `Layout.fillWidth`/`fillHeight`/`margins`; anchors on a layout child are ignored and warn.
- ❌ **Not setting `minimumWidth`/`minimumHeight` on the window** — shrinking the window can clip labels and buttons.
- ❌ **Splitting files but leaving them coupled through `parent.parent` or implicit scope.** Accessing other files' internals through the object tree is exactly what component files are meant to avoid.
- ❌ **Forgetting to list the new files in `QML_FILES`** in `CMakeLists.txt` (see topic 02). `qml Main.qml` preview can still work while the built app misses the types.
- ❌ **Accidentally reusing a base name** (e.g. two `Header.qml` files). QML modules register types by base name; collisions break resolution (see topic 02).

---

## 8. Exercise

1. **Add a "Clear" signal** to `AppHeader` (`signal resetClicked()`) with a second button, and make `DashboardScreen` reset `refreshCount` to `0` in its handler.
2. **Split the body further:** extract one card into `StatCard.qml` with properties `title`, `value`, `accent`, `note`; change `DashboardBody` to use six `StatCard` instances (two rows) or a `Repeater`. Keep the third card's special "live count" behavior by binding `value` at the usage site.
3. **Add a second screen** `SettingsScreen.qml` composed of a header + body, and host it in `Main.qml` with a `StackView` (chapter 10). The header's Refresh signal is now your navigation trigger.
4. **Move the header to a shared folder** (`components/AppHeader.qml`) and import it from both screens — this previews topics 02 and 06.
5. **Resize the window** from 680 px wide to 1400 px wide and check: header and footer stay full width with fixed height, the body grows, labels elide instead of overflowing.
6. **Turn a region into a folder:** create `dashboard/` with `DashboardScreen.qml`, and inside it `header/` containing `Header.qml` (the combining file), `HeaderTitle.qml`, and `HeaderActions.qml`. Move the title/subtitle and Refresh button from `AppHeader.qml` into the two parts, have `Header.qml` compose them, and update `DashboardScreen.qml` to instantiate `Header { }`. List every new path in `QML_FILES`, then repeat mentally for `body/` and `bottomBar/`.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Where does the screen decomposition start?** | From the full view: draw the big boxes (header, body, footer, sidebar) and name them. Each box becomes a file; the screen becomes the composer. |
| **Should `Main.qml` contain the screen layout?** | No. `Main.qml` is the shell: window, navigation, global services. It hosts a screen file (`DashboardScreen`), which owns the layout of its regions. |
| **How do regions talk to each other?** | They don't. The screen passes data down with properties and listens to signals coming up; it owns the shared state. |
| **Why does `AppHeader` emit `refreshClicked()` instead of incrementing a count?** | Because a header should not know what a refresh is. Emitting a signal keeps it reusable and lets the screen decide the action. |
| **Why use `implicitHeight` instead of `height`?** | Layouts read implicit sizes as preferred sizes; setting `height` directly would be overwritten by the layout anyway and hides the natural size from the API. |
| **Do I need a separate file for every region?** | Split when a region is meaningful and its file would otherwise mix concerns. Three to five big regions per screen is a good starting point; split a region further only when it grows. |
| **What if the body has many repeated cards?** | Extract a single card component (`StatCard.qml`) and repeat it with a `Repeater` or explicit instances. That is the same decomposition applied one level deeper. |
| **How does this relate to `Projects/Wireless_Control`?** | `Main.qml` hosts a `StackView`; each screen file (`HomeScreen/HomeScreen.qml`, `WifiScreen/WifiScreen.qml`) composes region/button files (`Header.qml`, `Scan_Button.qml`, `Wifi_Button.qml`, `Bluetooth_Button.qml`). This example is the minimal version of that structure: one screen with header, body and bottom bar. |
| **What if a region has several parts of its own?** | Turn that region into a folder with one combining QML file and split parts inside (e.g. `header/Header.qml` combining `HeaderTitle.qml`, `HeaderSearch.qml`, `HeaderActions.qml`), and let the screen composer use only `Header { }`. Folders can nest as deep as needed, always with one combining QML per folder. |

---

**Previous:** [Chapter 11 — Resizing and Responsive Layouts](../../11.Resizing_and_Responsive_Layouts/README.md)  
**Next:** [02 — Files, Folders and Naming](../02.Files_and_Naming/README.md)
