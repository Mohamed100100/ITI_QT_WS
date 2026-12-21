# 03 — Component API

> **Goal:** design the public surface of a QML component deliberately — properties, aliases, readonly derived values, signals, functions and defaults — and keep its implementation private.

**The one-sentence version:**

> A component file has a documented public API at the top (properties with defaults, signals for events, functions for commands, aliases only when necessary) and a private implementation below; callers use only the API, never the internal ids.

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

A QML component is a reusable type. What makes it pleasant to use — or painful — is its **API**: the set of properties, signals and functions that other files are allowed to touch. If a caller can reach into any child item by id, the component has no API at all; changing its layout becomes a breaking change.

The pattern used in `StatusCard.qml` is deliberately simple:

```text
┌──────────────────────────────  StatusCard.qml  ──────────────────────────────┐
│  id: root                                                                    │
│                                                                              │
│  ── PUBLIC API (stable, documented, used by callers) ──                      │
│  property string title / value / detail      ← inputs with defaults          │
│  property color accent                        ← styling input                │
│  property bool active                         ← state input/output           │
│  property alias badgeText                     ← controlled access to a child │
│  readonly property string summary             ← derived, read-only output    │
│  signal toggled(bool active)                  ← event output                 │
│  function reset()                             ← command                       │
│                                                                              │
│  ── PRIVATE IMPLEMENTATION (internal, can change) ──                         │
│  MouseArea, ColumnLayout, accentDot, badge Label, colors, margins, ...       │
└──────────────────────────────────────────────────────────────────────────────┘
```

### What belongs in the public API?

| Mechanism | Use it for | Example |
|---|---|---|
| `property <type> <name>: <default>` | Data or appearance the caller sets | `title`, `value`, `accent` |
| `property alias <name>: <child>.<prop>` | Deliberate access to one property of an inner item without exposing the item itself | `property alias badgeText: badge.text` |
| `readonly property <type> <name>: <expr>` | Computed value derived from other properties that callers read but must not assign | `readonly property string summary: active ? ... : ...` |
| `signal <name>(<params>)` | Event reported **from** the component **to** its parent | `signal toggled(bool active)` |
| `function <name>(...)` | A command the caller may invoke; keep it small and idempotent when possible | `function reset()` |
| `default property alias ...` | Allow children to be placed inside the component (advanced; used in topic 05's `ThemedCard`) | `default property alias content: contentColumn.data` |

### What must stay private?

- Internal layout (`RowLayout`, `ColumnLayout`) and margins.
- Inner items' ids (`accentDot`, `badge`, `layout`) — these are referenced **inside** the file only.
- Hard-coded colors, sizes, spacing that the caller should not override piecemeal.
- The MouseArea that implements clicking.

A caller that needs the inner `badge` should ask for a new documented alias or property; it should not be given the id. If you later replace the badge with a different widget, the alias keeps callers working.

### API design habits

1. **Every public property has a default.** A component you can instantiate with `StatusCard {}` and still see something sensible is easier to test and debug.
2. **Prefer many small, meaningful properties over a generic `config` object** — but stop before the count explodes. If a component has 20 properties, it probably does several jobs and should be decomposed (topic 01 / 06).
3. **Read-only outputs are explicit.** `readonly property` documents "you can bind to this, but assigning is not allowed".
4. **Signals carry typed parameters.** `signal toggled(bool active)` is self-documenting; the handler in `Main.qml` can name the parameter `onToggled: function(active) { ... }` or use the implicit parameter.
5. **Functions are commands, signals are notifications.** `reset()` changes the component's own state; clicking the card emits `toggled` so the parent can react.
6. **Keep the root id as `root`.** Every file starts with `id: root` on the root item, and `root.<prop>` is used inside the file instead of bare names when clarity helps.
7. **Document the API with comments at the top of the file**, and separate "Public API" from "Private implementation" blocks with a comment banner. Readers can stop scrolling once they reach the private part.

### One-way binding behaviour in the API

When a caller writes:

```qml
StatusCard {
    title: "Wi-Fi"
    value: "HomeWiFi_5G"
}
```

the properties are set as bindings or values. If the caller binds to some outer state:

```qml
StatusCard {
    value: root.currentNetwork
}
```

the card updates automatically when `root.currentNetwork` changes. Inside the card, **never assign to a public property unless it is deliberately mutable** (`root.active = !root.active` is fine because `active` is an input/output toggle property; assigning to `root.title` inside the implementation would break a caller's binding). The same rule from data flow (topic 04) applies at component level: inputs are read, except those explicitly designed to be changed.

---

## 2. Key properties and API

### `StatusCard` public API

| Member | Kind | Type | Default | Meaning |
|---|---|---|---|---|
| `title` | property | `string` | `"Status"` | Heading shown at the top |
| `value` | property | `string` | `"—"` | Main value |
| `detail` | property | `string` | `"No detail provided"` | Small description |
| `accent` | property | `color` | `"#7aa2f7"` | Accent color for dot / active border |
| `active` | property | `bool` | `false` | Toggled by clicking the card |
| `badgeText` | **alias** | `string` | `"IDLE"` (writable by `reset()`) | Text inside the private badge `Label` |
| `summary` | **readonly** property | `string` | derived | `value + " · online"` when active, else `value + " · offline"` |
| `toggled(bool active)` | **signal** | — | — | Emitted after a click toggles `active` |
| `reset()` | **function** | — | — | Sets `active = false` and `badgeText = "IDLE"` |

### Caller-side API usage in `Main.qml`

| Where | API used | Effect |
|---|---|---|
| `StatusCard { title: ...; value: ...; detail: ...; accent: ...; badgeText: ... }` | properties + alias | Configures each card without touching internals |
| `onToggled: function(active) { ... }` | signal handler | Receives the new active state and updates `root.lastEvent` |
| `wifiCard.summary` | readonly property | Live readout updates automatically |
| `wifiCard.reset()` | function | Restores defaults on both cards |

### Supporting QML concepts summary

| Concept | Syntax |
|---|---|
| Public property with default | `property string title: "Status"` |
| Read-only derived property | `readonly property string summary: active ? ... : ...` |
| Property alias to child | `property alias badgeText: badge.text` |
| Signal with parameter | `signal toggled(bool active)` |
| Method | `function reset() { ... }` |
| Signal emission | `root.toggled(root.active)` |

---

## 3. Signals, methods and handlers

```qml
// StatusCard.qml — declaration and emission
signal toggled(bool active)

MouseArea {
    anchors.fill: parent
    onClicked: {
        root.active = !root.active
        root.toggled(root.active)      // emit with the new state
    }
}

function reset() {
    root.active = false
    root.badgeText = "IDLE"
}
```

```qml
// Main.qml — listening and calling
StatusCard {
    onToggled: function(active) {
        root.lastEvent = "Wi-Fi toggled → " + (active ? "ON" : "OFF")
    }
}

Button {
    text: "Call reset() on both cards"
    onClicked: {
        wifiCard.reset()
        bluetoothCard.reset()
        root.lastEvent = "reset() called on both cards"
    }
}
```

**Signal vs property change handler.** Clicking the card sets `root.active`; QML automatically emits the property's change signal `activeChanged()`, which callers could also observe with `onActiveChanged`. The explicit `toggled(bool active)` signal is still useful because it is part of the documented API and can carry exactly the information callers need (and could later carry more, e.g. a reason).

**Handler parameter names.** In Qt 6, writing `onToggled: function(active) { ... }` makes the signal parameter explicit and readable; old-style bare implicit parameters still work but are less clear. The function signature must not have more parameters than the signal.

**Why `summary` is readonly.** It is computed from `value` and `active`. If callers could assign it, they would fight the binding. `readonly` makes the intent clear and `qmllint` enforces it.

---

## 4. How the example is built

### Project structure

```text
03.Component_API/
├── README.md
└── example/
    ├── CMakeLists.txt
    ├── main.cpp
    ├── Main.qml          # caller: uses StatusCard's API twice + reset + readouts
    └── StatusCard.qml    # component: documented public API + private implementation
```

### API surface diagram

```text
Main.qml (caller)
 ├── StatusCard #1  ── sets title/value/detail/accent/badgeText
 │                    └── onToggled → lastEvent    (listens to public signal)
 │                    └── .summary                 (reads readonly derived property)
 │                    └── .reset()                 (calls public function)
 ├── StatusCard #2  ── same API, different values
 └── Button          ── calls reset() on both cards, shows lastEvent
```

### Split inside `StatusCard.qml`

1. Banner comment: public API summary.
2. `id: root` on the root `Rectangle`.
3. **PUBLIC API** block: properties with defaults, alias, readonly computed property, signal, function.
4. **PRIVATE IMPLEMENTATION**: `radius`, colors, border binding to `active`, `implicitHeight` from the inner column, `MouseArea`, `ColumnLayout`, accent dot, badge and labels.

The caller file never references `accentDot`, `badge`, or `layout`; it only uses the documented members.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 03.Component_API / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Component API — how a component exposes a small, documented surface
//         to the rest of the application.
//
// StatusCard.qml defines the API; this file is a CALLER. It only uses the
// documented API:
//   - sets public properties (title, value, detail, accent, badgeText)
//   - reads the readonly derived property (summary)
//   - listens to signals (onToggled)
//   - calls a public method (reset())
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Item, anchors.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    width: 860
    height: 560
    minimumWidth: 600
    minimumHeight: 460
    visible: true
    title: qsTr("12.03 — Component API")
    color: "#12141c"

    // ------------------------------------------------------------------------
    // Screen-level state: the last signal received from a card.
    // ------------------------------------------------------------------------
    property string lastEvent: "No card clicked yet"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header
        Label {
            Layout.fillWidth: true
            text: "Component API — StatusCard.qml"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Click a card: it toggles `active`, emits `toggled(bool)`, and the screen reacts. Both cards receive all their data through properties — they have no hidden coupling to the screen."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // Two instances of the same component with different API values.
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // First card: every property set explicitly, badgeText via alias.
            StatusCard {
                id: wifiCard

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.maximumHeight: 230

                title: "Wi-Fi"
                value: "HomeWiFi_5G"
                detail: "Channel 36 · 5 GHz · strong signal"
                accent: "#5fd39a"
                badgeText: "WIFI"

                // Signal handler: parameter is the new `active` value.
                onToggled: function(active) {
                    root.lastEvent = "Wi-Fi toggled → " + (active ? "ON" : "OFF")
                }
            }

            // Second card: uses default `active` and `badgeText` initially,
            // and a different accent color.
            StatusCard {
                id: bluetoothCard

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.maximumHeight: 230

                title: "Bluetooth"
                value: "AirPods Pro"
                detail: "Battery 82% · connected"
                accent: "#7aa2f7"
                badgeText: "BT"

                onToggled: function(active) {
                    root.lastEvent = "Bluetooth toggled → " + (active ? "ON" : "OFF")
                }
            }
        }

        // Live readout of the readonly `summary` property of both cards.
        Label {
            Layout.fillWidth: true
            text: "Readonly summaries → Wi-Fi: " + wifiCard.summary
                  + "  |  Bluetooth: " + bluetoothCard.summary
            color: "#c0caf5"
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        // Bottom row: last signal + reset button calling the public method.
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                Layout.fillWidth: true
                text: root.lastEvent
                color: "#e79ac4"
                font.pixelSize: 13
                elide: Text.ElideRight
            }

            Button {
                text: "Call reset() on both cards"

                // A public function is called like any other method.
                onClicked: {
                    wifiCard.reset()
                    bluetoothCard.reset()
                    root.lastEvent = "reset() called on both cards"
                }
            }
        }
    }
}
```

### `StatusCard.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 03.Component_API / example / StatusCard.qml
// ----------------------------------------------------------------------------
// The COMPONENT file: a reusable card with a deliberately small, documented
// public API and a private implementation.
//
// How a component file is read by someone else:
//
//   1. id: root            → the root id, used only inside this file.
//   2. "Public API" block  → properties, signals and functions the caller can
//                             use. Treat everything here as a contract.
//   3. "Private" block     → internal ids, layout, colors. The caller must not
//                             depend on them (they may change or disappear).
//
// The public API demonstrated here:
//   properties : title, value, detail, accent, active
//   alias      : badgeText       (lets the caller set a nested Label's text)
//   readonly   : summary         (computed from other properties)
//   signal     : toggled(bool active)
//   function   : reset()         (restores the default state)
// ============================================================================

// QtQuick: Rectangle, item anchoring.
import QtQuick

// QtQuick.Controls: Label (text), ToolTip not needed.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root item of the component.
Rectangle {
    id: root

    // ------------------------------------------------------------------------
    // PUBLIC API — properties the caller may set (all have sensible defaults)
    // ------------------------------------------------------------------------

    // Main heading of the card.
    property string title: "Status"

    // Main value displayed in the card.
    property string value: "—"

    // Secondary explanatory line under the value.
    property string detail: "No detail provided"

    // Accent color used for the dot and the active border.
    property color accent: "#7aa2f7"

    // Whether the card is currently "active" (toggled by clicking it).
    property bool active: false

    // Public alias: lets the caller change the badge text without exposing the
    // internal Label. The alias name is part of the API; `badge` is private.
    property alias badgeText: badge.text

    // Readonly, derived property: recomputed automatically whenever `value`
    // or `active` changes. Callers can read it but cannot assign to it.
    readonly property string summary: active ? value + " · online"
                                            : value + " · offline"

    // Signal with a typed parameter: emitted when the user clicks the card.
    signal toggled(bool active)

    // Public method: restores the default state of the card.
    function reset() {
        root.active = false
        root.badgeText = "IDLE"
    }

    // ------------------------------------------------------------------------
    // PRIVATE IMPLEMENTATION — only this file should rely on the ids below
    // ------------------------------------------------------------------------

    radius: 14
    color: "#1c1f2b"
    border.color: root.active ? root.accent : "#2f3547"
    border.width: root.active ? 2 : 1
    implicitHeight: layout.implicitHeight + 36

    // Clicking anywhere on the card toggles `active` and reports the change.
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.active = !root.active
            root.toggled(root.active)
        }
    }

    // Content column. Clicks are handled by the MouseArea above, so labels do
    // not need their own input handling.
    ColumnLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 18
        spacing: 8

        // Top row: accent dot + title + badge
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                id: accentDot
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: 5
                color: root.accent
            }

            Label {
                Layout.fillWidth: true
                text: root.title
                color: "white"
                font.pixelSize: 15
                font.bold: true
                elide: Text.ElideRight
            }

            // Small badge whose text is exposed through the `badgeText` alias.
            Rectangle {
                Layout.preferredWidth: badge.implicitWidth + 16
                Layout.preferredHeight: 22
                radius: 11
                color: root.active ? root.accent : "#2a3042"

                Label {
                    id: badge
                    anchors.centerIn: parent
                    text: "IDLE"
                    color: root.active ? "#12141c" : "#9aa5ce"
                    font.pixelSize: 10
                    font.bold: true
                }
            }
        }

        // The big value
        Label {
            Layout.fillWidth: true
            text: root.value
            color: "white"
            font.pixelSize: 26
            font.bold: true
            elide: Text.ElideRight
        }

        // Derived readonly summary: includes extra state (online/offline).
        Label {
            Layout.fillWidth: true
            text: root.summary
            color: root.accent
            font.pixelSize: 13
            font.bold: true
            elide: Text.ElideRight
        }

        // Detail line
        Label {
            Layout.fillWidth: true
            text: root.detail
            color: "#7c86a8"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
```

---

## 6. Line by line

### `StatusCard.qml`

- **Root `Rectangle { id: root }`** — the conventional root id; every public API member is declared directly on the root so callers set them on the `StatusCard` instance.
- **Public properties** (`title`, `value`, `detail`, `accent`, `active`) — defaults keep the card usable with no configuration.
- **`property alias badgeText: badge.text`** — the only controlled window into a child. Callers can set the badge text; they cannot touch the `badge` Label or its parent `Rectangle`.
- **`readonly property string summary: active ? value + " · online" : value + " · offline"`** — derived value; bindings depending on it update whenever `active` or `value` changes.
- **`signal toggled(bool active)`** — typed event; emitted only from the `MouseArea` after toggling.
- **`function reset()`** — a small command that restores default state; callable from the parent.
- **Private styling** — `radius`, `color`, `border.color: root.active ? root.accent : "#2f3547"`, `border.width: root.active ? 2 : 1`. None of this is in the API; restyling the card does not affect callers.
- **`implicitHeight: layout.implicitHeight + 36`** — content-sized height; the internal `ColumnLayout` is vertically centered with 18 px margins (18 × 2 = 36).
- **`MouseArea { anchors.fill: parent; onClicked: ... }`** — the click implementation. It toggles `root.active` and emits `root.toggled(root.active)`. Note it changes only its own public `active` property, which is documented as the toggle state for this component.
- **Badge `Rectangle` + `Label { id: badge; text: "IDLE" }`** — initial text matches the default; `reset()` and callers write through the alias.
- **Value `Label`** — displays `root.value`; **summary `Label`** — displays the readonly derived `root.summary` in the accent color.

### `Main.qml`

- **`property string lastEvent: "No card clicked yet"`** — screen state updated by the cards' signals.
- **Two `StatusCard` instances** — the first sets every property explicitly (`title`, `value`, `detail`, `accent`, `badgeText`); the second uses the same API with different values. Both handle `onToggled` with a typed function parameter and update `root.lastEvent`.
- **Readonly readout `Label`** — reads `wifiCard.summary` and `bluetoothCard.summary` in a binding; clicking a card immediately changes the summary text because `active` changed.
- **Reset `Button`** — calls `wifiCard.reset()` and `bluetoothCard.reset()`, demonstrating public methods, and updates `lastEvent`.

---

## 7. Common mistakes

- ❌ **No defaults on public properties.** `property string title` without a default shows empty text and can produce warnings if a binding depends on it; give every public property a sensible default.
- ❌ **Exposing child items as properties** (e.g. `property Item badgeLabel: badge`). Callers then reach into `badgeLabel.text` and can restructure your internals. Expose a narrow alias or a dedicated property instead.
- ❌ **Callers referencing inner ids across files** (e.g. `card.accentDot.color`). Ids are file-local; if that does not compile, or requires hacks, the API is missing a property. Add it deliberately.
- ❌ **Making a derived property writable.** If `summary` is not `readonly`, a caller's assignment silently breaks its binding; use `readonly property` for computed values.
- ❌ **Assigning to input properties inside the component.** An internal `root.title = ...` overwrites the caller's binding. Only mutate properties designed as mutable state (`active` here) or use an internal state property.
- ❌ **Signals without payloads when the payload is needed.** `signal toggled()` forces callers to read `active` separately; `signal toggled(bool active)` carries the value and documents it.
- ❌ **Doing business work in the component.** `StatusCard` does not call a network API or modify a global count; it reports toggling through `toggled`. The parent decides (`Main.qml` updates `lastEvent`).
- ❌ **Breaking the API silently.** Renaming `badgeText` or changing `summary`'s meaning breaks every caller. Document the API in a banner comment so changes are deliberate.
- ❌ **Too many unrelated properties.** If the card grows `icon`, `progress`, `showCloseButton`, `onClose`, `expandable`, ... it is becoming a screen, not a card; split or compose instead.
- ❌ **Forgetting to list component files in `QML_FILES`.** A component that works via `qml Main.qml` can be missing in the built app if not registered in CMake.

---

## 8. Exercise

1. **Add `signal resetRequested()`** to `StatusCard` — emit it from a small public `function requestReset()` (or on a right-click via a second `MouseArea`), and let `Main.qml` handle `onResetRequested` to update `lastEvent`.
2. **Add a `busy` input** (`property bool busy: false`). When `busy` is true, show a different detail/opacity and ignore clicks in the `MouseArea` (`enabled: !root.busy`). Document it in the public API block.
3. **Replace the `badgeText` alias with a `badgeVisible` property** (`property bool badgeVisible: true`) that binds the badge `Rectangle`'s `visible`. Notice how hiding an implementation detail from the API still covers the caller's need.
4. **Make a derived property with more logic:** `readonly property string healthText: active ? (value.length > 8 ? "connected (long name)" : "connected") : "not connected"`. Verify `qmllint` rejects assigning to it in `Main.qml`.
5. **Write down the API of a component you already have** (from topic 01's `AppHeader`) as a table of public members, and check that none of its implementation ids are used outside its file.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is a component's API?** | The documented members callers may use: public properties, aliases, readonly derived values, signals and functions declared on the root item. Everything else is private implementation. |
| **Why `id: root` on every component?** | Convention: inside the file, referring to `root.title` makes it clear the property belongs to the component's root. It is local to the file and never visible to callers. |
| **When should I use `property alias`?** | When callers need to read/write one specific property of an inner item (like a badge's text) without exposing the inner item itself. Do not use aliases to expose whole subtrees. |
| **What is `readonly property` for?** | Computed values that depend on other properties. QML updates them via bindings; callers can bind to them but cannot assign (assigning is rejected). |
| **Signal or property change handler?** | Use a signal when the component emits a meaningful event (a click, a selection). Use property change handlers for reacting to value changes of an existing property (`onCountChanged`). Both can coexist. |
| **Should `reset()` be a function or a signal?** | `reset()` is a command the parent invokes on the component — a function. If the component wanted to report *that the user requested a reset*, it would emit a signal (`resetRequested()`). |
| **Can callers override defaults?** | Yes — setting `title: "Wi-Fi"` replaces the default for that instance. Defaults exist so the component is valid when instantiated with no configuration. |
| **How do I keep the API small?** | Ask "does the caller need to control this, or only observe it?" Inputs that are only for one layout belong in the implementation; expose semantic inputs (`accent`, `active`) rather than pixel values. |

---

**Previous:** [02 — Files, Folders and Naming](../02.Files_and_Naming/README.md)  
**Next:** [04 — Data Flow and Composition](../04.Data_Flow_and_Composition/README.md)
