# 11 — Resizing and Responsive Layouts

> **Goal:** make Qt 6 / QML screens resize cleanly — let children follow their parent up to the window edge, distribute space with layouts, deliberately keep some elements fixed, change structure at breakpoints, and package sizing rules into reusable components — without writing a single manual resize handler.

This is chapter **11**, right after [10 — Navigation Between Pages](../10.Navigation_Between_Pages/README.md). Every topic below is an **index entry of its own**: a sub-folder with a focused `README.md` and a complete runnable project in its `example/` sub-folder.

**The one-sentence version:**

> **Resizing in QML is not something you handle — it is something you describe: give every element an explicit relationship to its parent (anchors or layouts), decide per axis whether it stretches or stays fixed, and let bindings, layouts and breakpoints do the rest.**

---

## Table of contents

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 01 | **Window Resizing** | [`01.Window_Resizing`](01.Window_Resizing/README.md) | Resizable `Window`, `width`/`height`, `minimum…`/`maximum…` limits, `visibility`, content root following the window, high DPI |
| 02 | **Anchors and Parent Sizing** | [`02.Anchors_and_Parent_Sizing`](02.Anchors_and_Parent_Sizing/README.md) | `anchors.fill`, opposite-edge anchors, `centerIn`, sibling anchors, fixed vs flexible axes, anchor conflicts, anchors vs layouts |
| 03 | **Layouts: Fill and Stretch** | [`03.Layouts_Fill_and_Stretch`](03.Layouts_Fill_and_Stretch/README.md) | `RowLayout` / `ColumnLayout` / `GridLayout`, `Layout.fillWidth`/`fillHeight`, `preferred`/`minimum`/`maximum`, stretch factors, `visible: false` reflow |
| 04 | **Fixed vs Flexible Sizing** | [`04.Fixed_vs_Flexible`](04.Fixed_vs_Flexible/README.md) | Deciding fixed vs flexible per element, fixed cards/buttons/avatar, spacers, capped centered form columns, `elide` vs `wrapMode` |
| 05 | **Responsive Breakpoints** | [`05.Responsive_Breakpoints`](05.Responsive_Breakpoints/README.md) | Computing compact/medium/wide states, toggling sidebars, `GridLayout.columns` reflow, `Flow` wrapping, responsive margins/typography |
| 06 | **Reusable Auto-Sizing Components** | [`06.Reusable_AutoSizing`](06.Reusable_AutoSizing/README.md) | Content-sized components (`implicitWidth`/`implicitHeight`, `Pill.qml`), layout-flexible components (`FlexCard.qml`), sizing API design rules |

---

## 1. Why resizing is a layout problem, not a resize-event problem

Coming from widget toolkits or manual geometry code, the first instinct is to listen for resize events and compute positions yourself:

```qml
// ❌ Don't do this
onWidthChanged: {
    header.width = root.width - 40
    content.width = root.width - sidebar.width - 60
    // ...and 20 more lines that are never quite right
}
```

In QML this is unnecessary and fragile:

- **Bindings** re-evaluate automatically when `width`/`height` changes.
- **Anchors** express edge relationships declaratively (`left` + `right` = width follows).
- **Layouts** compute positions and sizes from `fill`/`preferred`/`minimum`/`maximum`/stretch rules.
- **Layouts ignore `visible: false` children**, so panels reflow without manual arithmetic.
- **Breakpoints** are just read-only properties bound to width/height.

So the whole chapter is about **describing relationships**, not handling resize events. If you find yourself writing `onWidthChanged`, ask: *which relationship am I failing to declare?*

---

## 2. The mental model: who owns each dimension?

Every element has two independent axes — width and height — and on each axis it is one of three things:

| Type | Behavior on that axis | How you declare it |
|---|---|---|
| **Flexible** | Grows/shrinks with available space | In a layout: `Layout.fillWidth: true` (or `fillHeight`); with anchors: two opposite edges (`left` + `right`, `top` + `bottom`, `fill`) |
| **Fixed** | Keeps an exact size | `Layout.preferredWidth: X` + `Layout.maximumWidth: X` (in a layout), or `width: X` + one edge/center anchor (outside layouts) |
| **Content-sized** | Size follows its own content | `implicitWidth`/`implicitHeight` derived from children (e.g. text); optional `width: implicitWidth` for positioners |

Most layout bugs are one of these mistakes:

1. **Forgetting to fill the root** — the layout has no relationship to the window, so nothing follows it.
2. **Letting the wrong thing be flexible** — buttons stretch to 400 px, or text forces the whole window wide.
3. **Mixing ownership on one item** — anchors + `Layout.*`, or `width` + left/right anchors on the same axis.
4. **Hiding with `opacity: 0` instead of `visible: false`** — hidden panels keep their space.

A good habit: before writing QML for a screen, draw the boxes and label **each box's width and height** as *flex*, *fixed 200*, *fixed 60*, *content*, or *capped 560*. Then the QML almost writes itself.

---

## 3. The tools at a glance

| Tool | Types / properties | Best for | Watch out for |
|---|---|---|---|
| **Window limits** | `Window.width`, `height`, `minimumWidth`, `minimumHeight`, `maximumWidth`, `maximumHeight`, `visibility` | Initial size and resize constraints | `width`/`height` are content-area sizes; use literals when the user can resize |
| **Anchors** | `anchors.fill`, `left`/`right`/`top`/`bottom`, `centerIn`, `horizontalCenter`/`verticalCenter`, `margins` | A few clear edge relationships; overlays; pinned corners; full-fill backgrounds; background+header+sidebar layouts | Never on direct children of a `Layout`; at most two constraints per axis; `x`/`y` conflict with anchors on the same axis |
| **Layouts** | `RowLayout`, `ColumnLayout`, `GridLayout` + `Layout.fillWidth`/`fillHeight`, `preferredWidth`/`preferredHeight`, `minimum…`, `maximum…`, `horizontalStretchFactor`/`verticalStretchFactor`, `alignment`, `margins`, `rowSpan`/`columnSpan` | Rows/columns/grids of siblings that share space; app shells; forms; dashboards; reflow when children toggle | Need `import QtQuick.Layouts`; root layout must fill its parent; children use `Layout.*`, not anchors/width |
| **Implicit sizes** | `implicitWidth`, `implicitHeight` | Text, controls, reusable components; natural size | Positioners (`Row`/`Column`/`Flow`) read `width`/`height`, not implicit; copy `width: implicitWidth` when needed |
| **Text behavior** | `elide`, `wrapMode`, `maximumLineCount`, `Layout.fillWidth` | Keeping labels from forcing large minimum widths | `elide` needs a bounded width; a wrapping label needs `fillWidth`/a width |
| **Spacers** | `Item { Layout.fillWidth: true }` / `Layout.fillHeight: true` | Pushing groups apart in a layout | Don't leave a spacer's `visible` toggling unpredictably; `visible: false` removes it |
| **Breakpoints** | computed `readonly property int breakpoint: root.width < A ? 0 : root.width < B ? 1 : 2` | Switching structure: sidebar on/off, 1/2/3 columns, margins/font size | Derive thresholds from content; test ±1 px around each threshold; keep thresholds few |
| **`Flow`** | positioner, uses child `width`/`height`, wraps on available width | Tags, chips, buttons that wrap automatically | Not a layout — no `Layout.*` on its children; give the `Flow` itself `Layout.fillWidth` when inside a layout |

**Anchors vs layouts in one sentence:** use **anchors** for a handful of edge relationships or overlays, and **layouts** when multiple siblings share a row/column/grid or need min/preferred/max/stretch rules. They compose by nesting — a layout child can contain anchored content inside it, and an anchored container can hold a layout inside it.

---

## 4. How to make a child follow its parent (up to the window edge)

The user's core requirement — *"make the child element size be related to its parent until it reaches the window"* — is a chain of relationships from the window down:

```text
Window (resizable)
└── root content (anchors.fill: parent or a root layout with anchors.fill: parent)
    ├── fixed-size decorations (height: 56 header, width: 200 sidebar)
    └── flexible content (Layout.fillWidth/Height: true or opposite anchors)
        └── page content (anchors.fill: parent inside its container)
            └── flexible form/labels (Layout.fillWidth: true)
```

### Anchors recipe

| Desired behavior | Anchors |
|---|---|
| Fill parent with padding | `anchors.fill: parent; anchors.margins: 16` |
| Width follows parent, **height fixed** | `anchors.left: parent.left; anchors.right: parent.right; height: 56` |
| Height follows parent, **width fixed** | `anchors.top: parent.top; anchors.bottom: parent.bottom; width: 200` |
| Fill the space between siblings | `anchors.top: header.bottom; anchors.left: sidebar.right; anchors.right: parent.right; anchors.bottom: footer.top` |
| Stay centered at any size (fixed size) | `anchors.centerIn: parent; width: 240; height: 120` |
| Pinned to a corner | `anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 12; width: 190; height: 34` |
| Width follows, capped and centered | `anchors.horizontalCenter: parent.horizontalCenter; width: Math.min(parent.width, 560)` |
| Background | `anchors.fill: parent` (first child, so it sits behind siblings) |

**Why it reaches the window edge automatically:** the root content's `parent` is the `Window`'s `contentItem`, which is always the window's content size. As long as every layer either fills its parent or is part of a layout that fills its parent, resizing the window propagates down the entire tree.

**Why it stops at a fixed sibling:** the sidebar has only top/bottom anchors plus a fixed `width: 200`; the content is anchored to `sidebar.right`, so when the window narrows the content shrinks and the sidebar stays 200 px.

### Layouts recipe

| Desired behavior | Layout.* on the child |
|---|---|
| Full-width header with fixed height | `Layout.fillWidth: true; Layout.preferredHeight: 62` |
| Fixed-width sidebar, full height | `Layout.fillWidth: false; Layout.preferredWidth: 200; Layout.fillHeight: true` (add `Layout.maximumWidth: 200` for hard fixed) |
| Flexible main content | `Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumWidth: 260` |
| Two flexible panels sharing width | both `Layout.fillWidth: true`; `Layout.horizontalStretchFactor: 2` and `1` |
| Spacer pushing items apart | `Item { Layout.fillWidth: true }` (or `fillHeight` in a column) |
| Toggle a panel | bind `visible`; the layout ignores invisible children and gives their space to the rest |

### The resize propagation chain (tips)

1. **Window → root**: `anchors.fill: parent` on the root background and the root layout/page. Without this, nothing follows the window.
2. **Root → regions**: header/footer full-width fixed height, sidebar fixed width full height, main area flexible in both directions.
3. **Region → content**: inside a sized region, anchor an inner layout with `anchors.fill: parent` + margins (or a `ColumnLayout`/`RowLayout` with `fillWidth`/`fillHeight` if the region is itself a layout child).
4. **Content → text/fields**: `Layout.fillWidth: true` on labels and fields; `elide` for single lines, `wrapMode` for paragraphs.
5. **Never break the chain**: a `Rectangle` without anchors/`Layout.fill*` in the middle of the tree stops following its parent; its size stays at default/fixed.

---

## 5. How to make something fixed size (and why it matters)

Not everything should stretch. The rule from topic 04:

> **Make an element flexible only when it should absorb extra space. Everything else declares a fixed preferred/implicit size and keeps `fillWidth`/`fillHeight` false.**

### Fixed-size recipes

| Context | Fixed size how | Notes |
|---|---|---|
| Child of a layout | `Layout.fillWidth: false; Layout.preferredWidth: 96; Layout.maximumWidth: 96` (same for height) | Pair preferred + maximum so nothing can make it grow |
| Outside a layout (anchored) | explicit `width`/`height` + **one** edge or `centerIn` | Do **not** anchor both opposite edges on the fixed axis |
| Reusable component with constant size | `implicitWidth: 84; implicitHeight: 30` (or fixed `width`/`height` if truly constant) | Layouts use implicit as preferred; consumer can still override |
| Content-sized component | `implicitWidth` derived from content; `width: implicitWidth` for positioners | Pill, chip, badge — size follows content, not parent |
| Fixed-size window | `minimumWidth: width; maximumWidth: width` (same height) | Remove resize handles; `Qt.Dialog`/platform flags can also help |
| Fixed avatar/icon | `Layout.preferredWidth/MaximumWidth: 60` + same height + `radius` | Never stretch round icons |

### Fixed elements still need positioning

A fixed-size element is still placed by its parent:

- in a layout, `Layout.alignment: Qt.AlignTop` / `Qt.AlignRight` / `Qt.AlignVCenter` positions it inside its cell
- with anchors, `anchors.right`/`anchors.bottom` + margins pins it to a corner
- in a row with a spacer (`Item { Layout.fillWidth: true }`) it naturally stays at one end

### Text: the hidden resizing culprit

A `Label` with long text has an implicit width equal to its full single-line width. In a resizable UI that can force a layout's minimum width bigger than the window, pushing fixed siblings off-screen. Fixes:

- **Single-line** titles, list rows, badges: `Layout.fillWidth: true` + `elide: Text.ElideRight` (`ElideMiddle` for paths/emails)
- **Paragraphs**: `Layout.fillWidth: true` + `wrapMode: Text.WordWrap`
- **Limited paragraphs**: add `maximumLineCount: 3` with `elide: Text.ElideRight`
- **Never** put a long unwrapped `Label` beside a fixed button in a `RowLayout` and expect the button to remain visible at all sizes

### Capped content on wide screens

Full flexibility on a 4K monitor makes forms and paragraphs unreadably wide. Cap the reading column:

```qml
ColumnLayout {
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    width: Math.min(parent.width, 560)
    spacing: 10
}
```

or in a layout: `Layout.fillWidth: true; Layout.maximumWidth: 560; Layout.alignment: Qt.AlignHCenter`.

---

## 6. Beyond the basics: more resizing tips

### 6.1 Text and fonts

- Prefer **elide** for single-line labels in flexible rows and **wrapMode** for paragraphs; test at the minimum window width.
- Bind heading `font.pixelSize` to a breakpoint (`compact ? 19 : 24`) — a modest difference is enough; huge jumps cause jumps in layout height.
- Set `minimumWidth`/`minimumHeight` on the `Window` based on the **smallest layout you support**, not on an arbitrary number. If compact mode needs 420 px, that's your minimum width.
- Avoid pixel-perfect assumptions: Qt 6 uses device-independent pixels and high-DPI scaling by default. Test with `QT_SCALE_FACTOR=1.5` and `QT_SCALE_FACTOR=2` to confirm text and fixed boxes still look right.

### 6.2 Layouts: subtle behaviors

- **`Layout.preferred*` without `fill` = fixed-ish**, but pair with `Layout.maximum*` when it must be truly fixed.
- **`Layout.horizontalStretchFactor` / `verticalStretchFactor`** (Qt 6.5+) distribute extra space among `fill` siblings; set them on every flexible sibling so the ratio is unambiguous. They only work on items with `fill` on that axis.
- **`visible: false` removes an item from layout space**; `opacity: 0` does not. Use `visible` to hide panels that should free space.
- **Layouts ignore hidden children automatically** — you don't need to set their `width`/`height` to 0.
- **Width/height on a layout child are overwritten** by the layout; always use `Layout.*` on children. Anchor *inside* a layout child (e.g. a header `Rectangle` that is a layout child can contain a `RowLayout { anchors.fill: parent }`).
- **Nested layouts are fine**, but keep them shallow. Deeply nested layouts and hundreds of layout children cost time on every resize; for long lists use `ListView`/`GridView`, not a `ColumnLayout` with 500 `Rectangle`s.
- **Avoid binding loops**: don't bind a child's `Layout.preferredWidth` to its parent layout's `width`; use `fillWidth` + `maximumWidth`/`minimumWidth` instead.
- **Grid rules:** a `GridLayout`'s children need `Layout.fillWidth`/`fillHeight` to share cells and `Layout.minimumWidth`/`minimumHeight` to stay usable. Use `Layout.rowSpan`/`columnSpan` for headers or wide cards.
- **Size constraints sanity:** keep `minimum <= preferred <= maximum`; conflicting values produce warnings or surprising sizes.

### 6.3 Anchors: subtle behaviors

- **One axis, at most two constraints**: both edges (size follows), one edge (size fixed), or center + one edge? Center plus both edges conflicts. `fill` is shorthand for all four edges.
- **Don't bind `width`/`height` on an axis where both edges are anchored** — the anchors set that dimension.
- **`anchors.margins` applies to all anchored edges**; per-edge `leftMargin` etc. override it. Margins only affect edges that are anchored.
- **Margins + both opposite anchors** = size follows parent minus margins; good for padded containers.
- **Anchoring to a sibling** requires the sibling to have an `id`; siblings share a parent; anchors follow the sibling's actual geometry.
- **Anchored children are not clipped** by their parent — set `clip: true` if content should not draw outside a smaller parent, or cap sizes with `Math.min`.
- **Anchors and `x`/`y` conflict on the same axis**. Likewise, don't combine `anchors.fill: parent` with `anchors.top` etc. on the same item.
- **Direct children of a `Window`** are parented to its `contentItem`; `parent` inside `anchors.fill: parent` means the content area (use `root.width`/`root.height` to read the window size).

### 6.4 Responsive structure (breakpoints)

- Compute **once** at the root: `readonly property int breakpoint: width < 680 ? 0 : width < 1040 ? 1 : 2`; derive `columns`, `compact`, etc. from it.
- **Change structure at breakpoints** (sidebar visibility, grid columns, row↔column, margins, font size), and use fill/stretch/anchors **within** each breakpoint.
- Pick thresholds from **content math** (card min widths + gaps + margins), not device names.
- Test the **exact boundaries** (±1 px) and the **minimum window size**; check for flicker and overlap.
- `Flow` wraps chips/tags automatically with no breakpoints; use it for variable-length items.
- Orientation/height-aware layouts use the same pattern: compute a property from `width`/`height` and bind visibility/rows/columns.
- For truly different layouts (e.g. desktop sidebar vs mobile bottom bar), one tree with breakpoint-driven properties usually beats duplicating trees; duplicate only when structures genuinely diverge.

### 6.5 Reusable components

- Expose **natural size** via `implicitWidth`/`implicitHeight`; don't hard-code `width`/`height` in flexible components.
- Content-sized components used in positioners (`Flow`, `Row`, `Column`) also need `width: implicitWidth; height: implicitHeight` because positioners don't read implicit sizes.
- Let the **consumer** set `Layout.fillWidth`/`Layout.fillHeight` on instances; don't force fill inside the component.
- Anchor the component's internal layout to its root (`anchors.fill: parent` + margins) so children follow whatever size the parent assigns.
- Set minimums at the usage site (`Layout.minimumWidth: 180; Layout.minimumHeight: 104`) so cards stay usable on compact screens.
- Document the component's sizing contract in comments, and list all component files in `QML_FILES` in `CMakeLists.txt`.

### 6.6 State, persistence and resize events

- **Don't persist geometry in `onWidthChanged` directly** — a drag triggers many resize events. Debounce with a `Timer` (`interval: 300; repeat: false; restart()` on change) or save on close.
- **Initial window size**: literals are fine; avoid binding `Window.width` to an expression the user's drag will overwrite (the drag assigns `width`, replacing the binding).
- **Window geometry across runs**: save/restore `width`, `height`, `x`, `y` (and maximized state) via `Settings`/C++ when needed; clamp to the current screen on restore.
- **Resize side effects** (e.g. re-layout a canvas, recompute a chart): use `onWidthChanged`/`onHeightChanged` for *side effects*, not for positioning QML items.
- **Layout first calculation**: final sizes may not be available in `Component.onCompleted` for a window that hasn't been shown/laid out; read sizes in `onWidthChanged`/`onHeightChanged` or after the first frame if you need actual values.

### 6.7 Debugging a resizing problem

1. **Which item stops following its parent?** Walk the chain from window to the offending item; find the first item without anchors/`Layout.fill*`. Check its `width`/`height` read-out live (as the examples do).
2. **Are there warnings?** "Cannot specify left, right, and horizontalCenter anchors" / "Layout polish" warnings point to conflicts; run with `QT_LOGGING_RULES="qt.qml.*=true"` or watch the console.
3. **Is an invisible culprit forcing a minimum?** A long unwrapped label or a fixed-width child can set a layout's minimum. Hide items one by one or inspect their `implicitWidth`.
4. **Is the layout root filling the window?** A layout without `anchors.fill: parent` (or `Layout.fill*` inside a parent layout) has no relation to the window; give it a visible border temporarily to see its actual bounds.
5. **Resize test checklist:** minimum size, compact/medium/wide boundaries, maximized, high-DPI (`QT_SCALE_FACTOR=1.5`), long text, hidden panels, and a window larger than the design size.

---

## 7. How the examples are built

Every topic folder keeps its notes in `README.md` and its code in an **`example/`** sub-folder, which is a complete, standalone **Qt 6 / CMake project**:

```text
11.Resizing_and_Responsive_Layouts/01.Window_Resizing/
├── README.md          ← the topic notes
└── example/           ← complete CMake project
    ├── CMakeLists.txt
    ├── main.cpp
    └── Main.qml
```

`06.Reusable_AutoSizing` has three QML files in `example/`:

```text
06.Reusable_AutoSizing/example/
├── CMakeLists.txt
├── main.cpp
├── Main.qml
├── Pill.qml
└── FlexCard.qml
```

| File (inside `example/`) | Role |
|---|---|
| `CMakeLists.txt` | Build script — links `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts`; registers all QML files as a QML module (`URI <Topic>Example`) |
| `main.cpp` | C++ entry point — `QGuiApplication` + `QQmlApplicationEngine::loadFromModule("<Topic>Example", "Main")` (fully commented) |
| `Main.qml` (and extra components) | The QML demo — every line commented |
| `Pill.qml`, `FlexCard.qml` | Reusable sized components listed in `QML_FILES` |

Shared conventions across the six examples:

- **Dark card UI** (`#12141c` window, `#1c1f2b` cards, `#2f3547` borders, `#7aa2f7` accents) so size changes are easy to see.
- **Self-contained examples** — no external images, models, or C++ classes; each project builds and runs on its own.
- **Live read-outs** — every example shows actual computed sizes (window, card, grid cell, form width, breakpoint, columns) so resizing is verifiable at a glance.
- **Resizable preset buttons** — most examples include "Compact"/"Wide" buttons that set the window size so you can compare layouts without dragging.
- **Verified with Qt 6.10.2**: every example passes `qmllint` with no warnings, builds with CMake/Ninja, and launches cleanly.

---

## 8. How to run the examples

### Option A — Qt Creator (recommended)

Open the topic's `example/CMakeLists.txt` as a project, select a Qt 6 kit, press **Run**.

### Option B — terminal (CMake)

```bash
cd 11.Resizing_and_Responsive_Layouts/01.Window_Resizing/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appWindowResizingExample
```

Replace `CMAKE_PREFIX_PATH` with your Qt 6 installation (for example `~/Qt/6.10.2/gcc_64`). The executable and QML module URI per folder:

| Folder | Executable / target | QML module URI |
|---|---|---|
| `01.Window_Resizing` | `appWindowResizingExample` | `WindowResizingExample` |
| `02.Anchors_and_Parent_Sizing` | `appAnchorsParentSizingExample` | `AnchorsParentSizingExample` |
| `03.Layouts_Fill_and_Stretch` | `appLayoutsFillStretchExample` | `LayoutsFillStretchExample` |
| `04.Fixed_vs_Flexible` | `appFixedVsFlexibleExample` | `FixedVsFlexibleExample` |
| `05.Responsive_Breakpoints` | `appResponsiveBreakpointsExample` | `ResponsiveBreakpointsExample` |
| `06.Reusable_AutoSizing` | `appReusableAutoSizingExample` | `ReusableAutoSizingExample` |

### Option C — Qt's `qml` runtime (no build, fastest for quick edits)

```bash
cd 11.Resizing_and_Responsive_Layouts/06.Reusable_AutoSizing/example
qml Main.qml
```

`qml` ships with Qt 6 (in the Qt installation's `bin/` folder). Run it from the `example/` folder so `Pill.qml` and `FlexCard.qml` resolve; in the CMake build they are embedded because they are listed in `QML_FILES`.

---

## 9. Common mistakes across all topics

- ❌ **Writing `onWidthChanged` layout code.** Describe edge relationships with anchors/layouts/bindings instead; reserve resize handlers for side effects.
- ❌ **Forgetting the root `anchors.fill: parent`** on the root layout/background — nothing follows the window.
- ❌ **Setting `width`/`height` or `anchors` on a `Layout` child.** The layout owns the child's geometry; use `Layout.preferredWidth`/`preferredHeight`/`fillWidth`/`fillHeight`/`maximum…`/`minimum…`.
- ❌ **Forgetting `import QtQuick.Layouts`.** `RowLayout`/`ColumnLayout`/`GridLayout` and `Layout.*` won't resolve without it.
- ❌ **Making everything flexible.** Controls, icons, badges and avatars should be fixed; use spacers to push groups apart.
- ❌ **Forgetting `Layout.maximumWidth`/`maximumHeight` on fixed layout items.** `preferredWidth` alone is only a preference.
- ❌ **Hard-coding a long unwrapped `Label` next to fixed items.** Add `Layout.fillWidth: true` + `elide`/`wrapMode` or it pushes siblings out of the window.
- ❌ **Hiding with `opacity: 0`.** Use `visible: false` so layouts reclaim the space.
- ❌ **Over-constraining anchors** (e.g. `fill` + `top`, or `left` + `right` + `horizontalCenter`) or mixing anchors with `x`/`width` on the same axis.
- ❌ **No `minimumWidth`/`minimumHeight` on the window.** The user can shrink the UI until controls clip; set minimums from the smallest supported layout.
- ❌ **Only testing at the design size.** Test minimum, compact/medium/wide boundaries, maximized, HiDPI, and long text.
- ❌ **Confusing `implicitWidth` with `width`.** Layouts use implicit as preferred; positioners use actual `width`/`height`. Copy implicit → width for content-sized components in `Flow`/`Row`.
- ❌ **Setting `Layout.fillWidth: true` inside a reusable component.** Put fill at the usage site so the consumer decides.
- ❌ **Binding `Window.width` to an expression.** The user's resize assigns `width` and replaces the binding; use literals initially.
- ❌ **Persisting geometry on every `widthChanged`.** Debounce or save on close.
- ❌ **Too many breakpoints or thresholds based on device names.** Derive a small number of breakpoints from content sizes and test ±1 px around each.

---

## 10. Key takeaways

- **Resizing is declarative:** anchors, layouts, implicit sizes and breakpoints describe relationships; bindings re-evaluate automatically. You should almost never write resize handlers.
- **Decide per axis:** flexible (`fill`/opposite anchors), fixed (preferred+maximum / explicit size), or content-sized (`implicitWidth`). Label each box's width/height before coding.
- **Follow the chain from the window down:** root fills parent → regions anchored/laid out → content fills its region → labels/fields fill with elide/wrap. A single unfilled item breaks propagation below it.
- **Anchors for edge relationships and overlays; layouts for sharing space among siblings.** Never mix anchors/`Layout.*` on the same layout child; anchor inside a layout child instead.
- **Fixed things stay fixed** with `Layout.preferred*` + `Layout.maximum*` + `fill*: false` (or explicit size + one anchor / `centerIn`); position them with alignment, spacers, or corner anchors.
- **Text drives minimums:** `elide` single lines, `wrapMode` paragraphs, `fillWidth` both; cap reading columns (`min(parent.width, 560)`) on wide windows.
- **Breakpoints change structure** (sidebar visibility, columns, margins, font sizes) while fill/stretch handles the continuous resizing within each breakpoint; `Flow` wraps variable-length items without breakpoints.
- **Reusable components expose natural size** via `implicitWidth`/`implicitHeight`, anchor their inner layout to their root, let the consumer choose stretch, and get listed in `QML_FILES`.
- **Test like a resizer:** minimum size, threshold boundaries, maximized, long text, hidden panels, and high-DPI scale factors.

---

## 11. References

- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — source exercises for positioning, layouts and controls.
- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8) — including *Positioning: X, Y & Z*, *Positioning: Anchors*, *Column and Row*, and *Layouts — RowLayout, ColumnLayout, GridLayout*.
- Qt documentation: [Window](https://doc.qt.io/qt-6/qml-qtquick-window-window.html) · [Positioning with Anchors](https://doc.qt.io/qt-6/qtquick-positioning-anchors.html) · [Qt Quick Layouts Overview](https://doc.qt.io/qt-6/qtquicklayouts-overview.html) · [RowLayout](https://doc.qt.io/qt-6/qml-qtquick-layouts-rowlayout.html) · [ColumnLayout](https://doc.qt.io/qt-6/qml-qtquick-layouts-columnlayout.html) · [GridLayout](https://doc.qt.io/qt-6/qml-qtquick-layouts-gridlayout.html) · [Flow](https://doc.qt.io/qt-6/qml-qtquick-flow.html) · [Text](https://doc.qt.io/qt-6/qml-qtquick-text.html) · [High DPI](https://doc.qt.io/qt-6/highdpi.html).
- Related chapters: [10 — Navigation Between Pages](../10.Navigation_Between_Pages/README.md) · [08 — Positioners, Layouts and Model/View](../08.Positioners_Layouts_ModelView/README.md) · [07 — QML Custom Elements](../07.QML_CustomElements/README.md) · [05 — QML Basic Elements](../05.QML_Basic_Elements/README.md).

---

**Previous chapter:** [10 — Navigation Between Pages](../10.Navigation_Between_Pages/README.md)  
**Next chapter:** [12 — QML Code Organization and Design Structure](../12.QML_Code_Organization/README.md)
