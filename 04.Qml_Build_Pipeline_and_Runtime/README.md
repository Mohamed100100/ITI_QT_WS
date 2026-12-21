# Build Pipeline and Runtime — From Source Files to a Running Qt Quick App

> **Goal:** understand the **whole journey** of a Qt Quick app: how `.qml`, headers, C++ sources, and assets are turned into one executable at **build time**, and what the **QML Engine** and **V4** actually do with the result at **runtime**.

This is chapter **04** — inserted in reading order after [03 — New Project](../03.New_Project/README.md). It uses the `HelloQt6` project from that chapter as the running example.

**The one-sentence version:**

> Compilers turn your code into **parts** (machine code, a metadata map, bytecode). The **QML Engine** is the runtime system that assembles those parts in RAM, wires QML to C++, runs the bytecode, and keeps the UI reacting — from process start to exit.

---

## Table of contents

1. [The two phases at a glance](#1-the-two-phases-at-a-glance)
2. [Phase 1 — the four inputs and the four tools](#2-phase-1--the-four-inputs-and-the-four-tools)
3. [Then everything becomes machine code](#3-then-everything-becomes-machine-code)
4. [Deep dive: MOC](#4-deep-dive-moc)
5. [Deep dive: the QML compiler](#5-deep-dive-the-qml-compiler)
6. [Bytecode and the V4 engine](#6-bytecode-and-the-v4-engine)
7. [Phase 2 — what the QML Engine does at runtime](#7-phase-2--what-the-qml-engine-does-at-runtime)
8. [Where the engine lives](#8-where-the-engine-lives)
9. [End-to-end summary](#9-end-to-end-summary)
10. [Common misconceptions](#10-common-misconceptions)
11. [References](#11-references)

### Figures

| Figure | File | Shown in |
|---|---|---|
| 1 — Build time vs runtime overview | [`images/01-build-vs-runtime.jpeg`](images/01-build-vs-runtime.jpeg) | [§1](#1-the-two-phases-at-a-glance) |
| 2 — How MOC works | [`images/02-moc.jpeg`](images/02-moc.jpeg) | [§4](#4-deep-dive-moc) |
| 3 — How the QML compiler works | [`images/03-qml-compiler.jpeg`](images/03-qml-compiler.jpeg) | [§5](#5-deep-dive-the-qml-compiler) |
| 4 — How the QML engine works at runtime | [`images/04-qml-engine-runtime.jpeg`](images/04-qml-engine-runtime.jpeg) | [§7](#7-phase-2--what-the-qml-engine-does-at-runtime) |

---

## 1. The two phases at a glance

```text
PHASE 1: BUILD TIME (compilation & assembly)          PHASE 2: RUNTIME (execution & rendering)
─────────────────────────────────────────────         ────────────────────────────────────────
Source files → Qt build tools → C++ toolchain          OS process: QML Engine + V4 VM
   .h  .cpp  .qml  assets                                  ├─ spawns objects in RAM
        │                                                  ├─ reads the meta-object map
        ▼                                                  ├─ triggers bindings on NOTIFY
  moc / qmlcachegen / qmltc / rcc                          └─ runs bytecode (interpreter / JIT)
        │                                                          │
        ▼                                                          ▼
  generated C++ → compiler → linker  ────────►  executable  ──►  scene graph → GPU → screen
```

| | Phase 1 — Build time | Phase 2 — Runtime |
|---|---|---|
| **What exists** | Source files and build tools | Your executable + Qt libraries, running as a process |
| **Who works** | `moc`, `qmlcachegen`/`qmlsc`, `qmltc`, `rcc`, C++ compiler, linker | `QQmlEngine` / `QQmlApplicationEngine`, V4 VM, scene graph, GPU |
| **Result** | One executable file containing code, data, and metadata | A live window with objects, bindings, and 60 FPS rendering |

The engine does **not** exist during Phase 1, and the compilers do **not** exist during Phase 2.

![Phase 1: build time (compilation and assembly) vs Phase 2: runtime (execution and rendering)](images/01-build-vs-runtime.jpeg)

*Figure 1 — The whole pipeline on one page: sources → Qt build tools → C++ toolchain → executable, then the OS process where the QML Engine and V4 take over.*

---

## 2. Phase 1 — the four inputs and the four tools

Your project has four kinds of input. Each one is handled by a different tool, and each produces a different kind of **part** that ends up in the executable.

```text
INPUT                     TOOL                    OUTPUT PART
─────────────             ─────────────           ──────────────────────────────────
C++ headers (.h)     ──►  MOC          ──►  moc_*.cpp   → meta-object map + signal bodies
C++ sources (.cpp)   ─────────────────────►  .cpp        → business logic
QML files (.qml/.js) ──►  qmlcachegen  ──►  *_qml.cpp   → compiled bindings + bytecode
                     └─►  qmltc        ──►  *.h / *.cpp  → QML type as a C++ class (opt-in)
Assets (images, fonts) ─► rcc          ──►  qrc_*.cpp   → embedded byte arrays
                                              │
                                              ▼
                                    C++ compiler → object files → linker → executable
```

### 2.1 C++ headers with `Q_OBJECT` → MOC

- **Input:** `counter.h` with `Q_OBJECT`, `Q_PROPERTY`, `Q_INVOKABLE`, `signals:`, `slots:`.
- **Tool:** `moc` (run automatically by CMake **AUTOMOC**).
- **Output:** `moc_counter.cpp` — standard C++ that the normal compiler can build.
- **Part produced:** the **meta-object map** (a `QMetaObject` table of names and IDs) plus the missing signal bodies and a dispatcher.

Details in [§4](#4-deep-dive-moc).

### 2.2 C++ sources → the C++ compiler

- **Input:** `main.cpp`, your backend classes (`calculatorbackend.cpp`, …).
- **Tool:** GCC / Clang / MSVC.
- **Output:** object files (`.o` / `.obj`).
- **Part produced:** plain machine code. This is the only input that needs no Qt-specific preprocessing.

### 2.3 QML files → the QML compiler

- **Input:** `Main.qml`, plus any `.js` / `.mjs` modules.
- **Tools:**
  - `qmlcachegen` (default, runs because of `qt_add_qml_module()`) — or `qmlsc` when the commercial Qt Quick Compiler Extensions are installed.
  - `qmltc` — optional, opt-in type compiler.
- **Output:** generated C++ (`*_qml.cpp`, or `mybutton.h`/`mybutton.cpp` for `qmltc`).
- **Parts produced:** compiled bindings/functions in C++, **and** V4 bytecode for everything the compiler could not fully understand.

Details in [§5](#5-deep-dive-the-qml-compiler).

### 2.4 Assets → RCC

- **Input:** images, fonts, icons, `.qrc` files, and the original `.qml` sources.
- **Tool:** `rcc` (the Qt Resource Compiler).
- **Output:** `qrc_*.cpp` containing `static const unsigned char` arrays.
- **Part produced:** an embedded virtual filesystem, addressed with the `:/` or `qrc:/` prefix, so no loose files are needed next to the executable.

---

## 3. Then everything becomes machine code

All four outputs above are **just C++ files**. From here the toolchain is completely ordinary:

```text
moc_*.cpp ─┐
your .cpp ─┤
*_qml.cpp ─┼──► C++ compiler (GCC / Clang / MSVC) ──► object files ──► linker ──► executable
qrc_*.cpp ─┘                                              ▲
                                                          │
                                          Qt pre-built libraries:
                                          Qt6Core, Qt6Qml (V4 VM),
                                          Qt6Quick (scene graph)
```

The linker joins your object files with the Qt libraries into a single executable — for example `appHelloQt6`.

Inside that file you now have **four different kinds of content**:

| # | Part | Form in the executable | Dormant until… |
|---|---|---|---|
| 1 | Compiled QML (object structure + typed bindings) | machine code | the engine instantiates it |
| 2 | `QMetaObject` map | machine code / data tables | someone looks something up by name |
| 3 | Backend C++ logic | machine code | the app calls it |
| 4 | V4 bytecode (dynamic JS and untyped bindings) | data arrays in `.rodata` / resources | V4 interprets or JITs it |

**Important:** none of these four can do anything on its own. A blueprint, a map, a toolbox, and a foreign-language manual on a table — they need a manager. That manager is the QML Engine ([§7](#7-phase-2--what-the-qml-engine-does-at-runtime)).

---

## 4. Deep dive: MOC

**Why it exists:** standard C++ has no reflection. A class cannot list its own properties, signals, or invokable methods by name at runtime, and the compiler does not understand Qt keywords like `signals:` or `Q_PROPERTY`.

### Input

```cpp
// counter.h
class Counter : public QObject {
    Q_OBJECT
    Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged)

public:
    explicit Counter(QObject *parent = nullptr);
    int value() const;

public slots:
    void setValue(int newValue);
    void reset();

signals:
    void valueChanged();      // declared only — you never write the body
};
```

MOC ignores normal C++ code and scans only for the Qt markers: `Q_OBJECT`, `Q_PROPERTY`, `Q_INVOKABLE`, `signals:`, `slots:`.

### Output — `moc_counter.cpp` contains three things

**1. The meta-object table (`staticMetaObject`)**

The "map" / phonebook: class name, property names and types, signal IDs, slot and method signatures, all as strings plus integer indices. This is what QML reads at runtime.

**2. Signal implementations**

Because you only declared `valueChanged()`, MOC writes the body:

```cpp
void Counter::valueChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 0, nullptr);
}
```

Calling `emit valueChanged()` now actually notifies every connected slot and every dependent QML binding.

**3. The `qt_metacall` dispatcher**

A central router: it receives a method/property index and dispatches to the real C++ function.

```cpp
switch (methodId) {
    case 0: _t->valueChanged(); break;
    case 1: _t->setValue(...);  break;
    case 2: _t->reset();        break;
}
```

```text
counter.h ──► MOC (build time) ──► moc_counter.cpp ──► C++ compiler ──► machine code
             parses Qt macros        standard C++        GCC/Clang/MSVC
```

### Why it matters

- Without `moc_counter.cpp` you get **linker errors** — the signal bodies and `Q_OBJECT` internals do not exist.
- Without it there is **no** signals/slots, no `Q_PROPERTY`, and **no QML integration at all**: QML would have no map to look names up in.
- MOC runs automatically through CMake AUTOMOC; you never invoke it by hand in a normal build.

![How Qt MOC works: counter.h parsed by moc into moc_counter.cpp with staticMetaObject, signal bodies, and qt_metacall dispatcher](images/02-moc.jpeg)

*Figure 2 — MOC in detail: a header with Qt macros goes in, standard C++ with the metadata map, signal implementations, and dispatcher comes out.*

---

## 5. Deep dive: the QML compiler

In Qt 6, "the QML compiler" is the **Qt Quick Compiler**, and it is actually two tools that handle two different aspects of a `.qml` file.

### 5.1 Script compiler — `qmlcachegen` / `qmlsc`

Compiles the **logic**: property bindings (`width: parent.width / 2`) and JavaScript functions.

| Tool | License | Behaviour |
|---|---|---|
| **`qmlcachegen`** | Open source | Default. Runs automatically via `qt_add_qml_module()`. Emits a compilation unit: document structure + bytecode for everything + C++ for the bindings/functions it fully understands. |
| **`qmlsc`** | Commercial (Qt Quick Compiler Extensions) | Replaces `qmlcachegen` when installed. Adds **Direct Mode** (calls C++ methods directly instead of through the meta-object map) and **Static Mode** (assumes no shadowed properties). |

```text
Strictly typed QML / JS                 Dynamic / untyped JS
property int baseWidth: 100             function add(a, b) { return a + b; }
width: baseWidth * 2                    property var untypedData
function doubleIt(x: int): int { … }
        │                                        │
        ▼                                        ▼
   native C++ function                   V4 bytecode array
   ──► C++ compiler ──► machine code     ──► embedded in .rodata / qrc
   direct, zero VM overhead              ──► interpreter or JIT at runtime
```

The choice is made **per binding / per function**, not per file.

### 5.2 Type compiler — `qmltc`

Compiles the **object structure** — the `Window`, `Rectangle`, `Text` hierarchy — into a real C++ class.

- `MyButton.qml` becomes `mybutton.h` + `mybutton.cpp`, a class you can instantiate from C++ with `new MyButton()`.
- This bypasses the engine's dynamic object-creation path entirely for those types.
- It is **opt-in** (`ENABLE_TYPE_COMPILER` in `qt_add_qml_module`), not enabled by default, and the generated C++ is explicitly not API/ABI stable across Qt versions.

### 5.3 Why not compile *everything* to C++?

C++ requires every type to be known at compile time; QML allows loose, dynamic JavaScript. Typed code (`property int count: 0`, `function add(a: int, b: int): int`) gives the compiler enough information to emit C++, but typing is a helper rather than a hard switch — and whatever stays dynamic is safely handled by bytecode instead of failing the build.

### 5.4 Summary table

| Tool | Compiles | License | Automatic? |
|---|---|---|---|
| `qmlcachegen` | Bindings + JS → C++ where understood, else V4 bytecode | Open source | Yes, via `qt_add_qml_module()` |
| `qmlsc` | Same, plus Direct Mode / Static Mode | Commercial | Yes, if the extensions are installed |
| `qmltc` | QML object hierarchy → C++ class (`.h`/`.cpp`) | Open source | No, opt-in |

![How the Qt 6 QML compiler works: typed QML to native C++ and dynamic JS to V4 bytecode](images/03-qml-compiler.jpeg)

*Figure 3 — The QML compiler splits work by what it can prove: typed logic becomes native C++, dynamic logic falls back to a V4 bytecode array. `qmltc` (dashed) is the optional structure-to-C++ path.*

---

## 6. Bytecode and the V4 engine

**Bytecode** is a middle language between human-readable QML/JS and raw CPU instructions.

| Form | Readable by | Speed |
|---|---|---|
| QML / JS text | humans, and a parser at runtime | slow to start — parsing every launch |
| Bytecode | the V4 virtual machine | compact, flat, fast to start |
| Machine code | the CPU | fastest, but needs static types |

Why bytecode exists:

- **Not raw text** — parsing (scanning characters, matching brackets, operator precedence) is done **once at build time** instead of on every launch.
- **Not always machine code** — machine code needs exact types up front; JavaScript is dynamic. Bytecode stays flexible and safe.

The CPU cannot execute bytecode, so the **V4 engine** (native code inside `Qt6Qml`) runs it in one of two ways:

```text
                [ V4 bytecode in your executable ]
                              │
                              ▼
                    ┌───────────────────┐
                    │   Qt V4 engine    │
                    └─────────┬─────────┘
              ┌───────────────┴───────────────┐
              ▼                               ▼
    Path A: Interpreter              Path B: JIT compiler
    C++ loop + switch reads          translates hot bytecode into
    one instruction at a time        real x86/ARM code in RAM
              │                               │
              └───────────────┬───────────────┘
                              ▼
                        physical CPU
```

- **Interpreter** — starts instantly, tiny memory, works everywhere (including platforms that forbid executable memory, such as iOS).
- **JIT** — kicks in for hot code (e.g. a 60 FPS animation), after which the CPU runs native code directly.

You never install V4 separately: it ships inside `Qt6Qml` ([§8](#8-where-the-engine-lives)).

---

## 7. Phase 2 — what the QML Engine does at runtime

At runtime the executable contains four dormant parts. The **QML Engine** (`QQmlApplicationEngine`, created in `main()`) is the live manager that uses them:

```text
main.cpp:8    QQmlApplicationEngine engine;
main.cpp:16   engine.loadFromModule("HelloQt6", "Main");
```

| # | Engine role | Uses which part | What it actually does |
|---|---|---|---|
| 1 | **Blueprint builder** | compiled QML | Spawns real objects in RAM (`QQuickWindow`, `Rectangle`, `Button`) from the compiled structure and links them into a parent-child tree. Compiled instructions alone create nothing. |
| 2 | **Map reader** | `QMetaObject` (from MOC) | Looks up C++ properties, signals, and methods **by name**, then calls them. Bridges QML types to your backend. |
| 3 | **Traffic controller** | backend C++ | Listens for `NOTIFY` signals and automatically re-runs the dependent compiled bindings. Your backend never knows which QML items use its data. |
| 4 | **Translator + GC** | V4 bytecode | Interprets or JIT-compiles bytecode for the CPU, and garbage-collects temporary JS objects. |

After that the live tree feeds the **Qt Quick scene graph** (RHI), which issues Vulkan / Metal / Direct3D / OpenGL calls to the GPU at 60+ FPS.

```text
EXECUTABLE (dormant parts)                RUNTIME (live)
─────────────────────────                 ─────────────────────────────────────
compiled QML  ──┐                         QML Engine
meta-object map ─┼──► loaded by engine ──► ├─ object tree in RAM (reactive)
backend C++   ──┤                          ├─ bindings re-evaluated on NOTIFY
V4 bytecode   ──┘                          └─ bytecode interpreted / JIT-compiled
                                                        │
                                                        ▼
                                        scene graph (RHI) ──► GPU ──► screen
```

This is why the engine cannot be "compiled away": it is the thing that turns static parts into a running, reactive application.

![How the Qt QML engine works at runtime: blueprint builder, map reader, traffic controller, translator and GC](images/04-qml-engine-runtime.jpeg)

*Figure 4 — The four compiled inputs on the left are dormant; the engine's four roles on the right bring them to life, then the scene graph drives the GPU.*

---

## 8. Where the engine lives

The engine is **not** a build tool, a separate program, or a server. It is library code that becomes a C++ object in your process.

**Dynamic linking (default):**

```text
MyApp/
├── appHelloQt6        ← your code
├── libQt6Core.so
├── libQt6Qml.so       ← the QML engine + V4
└── libQt6Quick.so     ← scene graph
```

The linker records a dependency; at launch the OS loads these libraries into the same process.

**Static linking:**

```text
appHelloQt6            ← your code + Qt6Core + Qt6Qml (V4) + Qt6Quick, all in one file
```

**If `Qt6Qml` is missing**, a Qt Quick app simply fails to start with a "missing library" error. Deployment tools (`windeployqt`, `linuxdeployqt`, `macdeployqt`) exist precisely to copy those libraries next to your executable.

Imports such as `QtQuick.Controls` are separate QML plugin libraries loaded **on demand at runtime** from the Qt installation.

---

## 9. End-to-end summary

```text
BUILD TIME
  counter.h          ── moc ─────────► moc_counter.cpp   (meta-object map, signal bodies, dispatcher)
  Main.qml           ── qmlcachegen ─► *_qml.cpp         (compiled bindings + bytecode)
                     ── qmltc ───────► *.h / *.cpp       (optional: QML type as a C++ class)
  main.cpp, backend  ────────────────► object files      (plain machine code)
  images, fonts      ── rcc ─────────► qrc_*.cpp         (embedded byte arrays)
                                          │
                                          ▼
                     C++ compiler + linker + Qt libraries ──► executable

RUNTIME
  executable starts ──► QQmlEngine ──► loads embedded parts
                                   ──► spawns object tree, wires bindings,
                                       reads the map for C++ calls,
                                       runs bytecode via V4 (interpreter/JIT)
                                   ──► scene graph ──► GPU ──► screen
```

| Question | Answer |
|---|---|
| What turns QML into something fast? | `qmlcachegen` (bindings/JS → C++ + bytecode), optionally `qmltc` (structure → C++ class) |
| What makes C++ visible to QML? | `moc` → `QMetaObject` map |
| What embeds assets? | `rcc` |
| What makes it an executable? | C++ compiler + linker |
| What makes it *run*? | The QML Engine (`libQt6Qml`) + V4 VM + scene graph |

---

## 10. Common misconceptions

- ❌ *"QML is compiled into one big C++ file."* → It becomes a **compilation unit**: structure + bytecode for everything + C++ for what the compiler understood. It is not fully translated to C++.
- ❌ *"Bytecode is a separate `.bin` file next to the exe."* → In a normal `qt_add_qml_module` build it is **data inside the executable**. Standalone `.qmlc` caches exist only in manual/disk-cache setups.
- ❌ *"The engine is only needed for interpreted QML."* → Even fully precompiled QML needs the engine to create objects, track dependencies, and re-evaluate bindings.
- ❌ *"MOC is a preprocessor that runs inside the compiler."* → It is a separate build tool; CMake just calls it for you.
- ❌ *"`qmltc` is the default."* → It is opt-in, and its generated C++ is not API-stable across Qt versions.
- ❌ *"`qmlsc` is just a newer name for `qmlcachegen`."* → `qmlsc` is the commercial variant with Direct Mode and Static Mode; open-source builds use `qmlcachegen`.

---

## 11. References

- [qt_add_qml_module — caching compiled QML sources](https://doc.qt.io/qt-6/qt-add-qml-module.html)
- [Qt Quick Compiler (qmltc / qmlsc / qmlcachegen)](https://doc.qt.io/qt-6/qtqml-qtquick-compiler-tech.html)
- [The Meta-Object System](https://doc.qt.io/qt-6/metaobjects.html)
- [The Qt Resource System](https://doc.qt.io/qt-6/resources.html)
- In this repo: [02 — Frontend and Backend](../02.Frontend_Backend/README.md) ·
  [03 — New Project](../03.New_Project/README.md) ·
  [`HelloQt6/main.cpp`](../03.New_Project/HelloQt6/main.cpp) ·
  [`HelloQt6/CMakeLists.txt`](../03.New_Project/HelloQt6/CMakeLists.txt)

---

**Previous chapter:** [03 — New Project](../03.New_Project/README.md)  
**Next chapter:** [05 — QML Basic Elements](../05.QML_Basic_Elements/README.md)
