# 02 — Frontend and Backend

> **Goal:** know what the **frontend** is, what the **backend** is, what is used in each one, and that there are ways for the frontend (QML) to talk to the backend (C++).

This chapter is only the concept. There is **no code here on purpose**.

The details of *how* QML talks to C++ will come later in the **Communication** section, after you learn the frontend first and the backend second — in this order:

```text
00 Introduction → 01 Installation → 02 Frontend / Backend (this chapter)
→ 03 New Project → Frontend lessons → Backend lessons → Communication lessons
```

---

## Table of contents

1. [The big picture](#1-the-big-picture)
2. [The frontend](#2-the-frontend)
3. [The backend](#3-the-backend)
4. [Frontend vs backend at a glance](#4-frontend-vs-backend-at-a-glance)
5. [How do they communicate? (preview only)](#5-how-do-they-communicate-preview-only)
6. [Summary](#6-summary)

---

## 1. The big picture

Every Qt 6 / Qt Quick application has two main parts:

- **Frontend** — what the user **sees and interacts with**.
- **Backend** — the **logic and data** behind what the user sees.

```text
User
  ↓  clicks / types / taps
┌─────────────────────────────────────────┐
│  FRONTEND                               │
│  QML + Qt Quick                         │
│  screens, buttons, text, lists, layout  │
└──────────────────┬──────────────────────┘
                   │  communication (explained later)
┌──────────────────▼──────────────────────┐
│  BACKEND                                │
│  C++ + Qt                               │
│  logic, data, database, network, files  │
└──────────────────┬──────────────────────┘
                   ↓
        Database / API / files / devices
```

The golden rule of this whole repo:

> **The frontend shows and interacts. The backend thinks and stores.**

---

## 2. The frontend

### What is the frontend?

The frontend is the part of the app the user sees and touches:

- Windows and screens
- Buttons, text fields, checkboxes, sliders, lists
- Colors, fonts, sizes, and spacing
- Animations and screen transitions
- Layout — where every item sits on the screen
- Navigation between pages

If you change the color of a button or move it to another place on the screen, you are changing the **frontend**.

### What is used in the frontend?

The frontend is built with **QML** and **Qt Quick**.

| Technology | What it is used for |
|---|---|
| **QML** | The language for describing the interface — what items exist and where they are |
| **Qt Quick** | The framework that runs QML and draws it on the screen (GPU-accelerated) |
| **Qt Quick Controls** | Ready-made controls: Button, TextField, CheckBox, Slider, ComboBox, ProgressBar, and more |
| **Qt Quick Layouts** | `RowLayout`, `ColumnLayout`, `GridLayout` for responsive layouts |
| **Qt Quick Dialogs** | File dialog, color dialog, message dialog |
| **Qt Quick Shapes** | Custom drawings, paths, and gradients |
| **Qt Quick 3D** | 3D scenes (optional, advanced) |

### Frontend responsibilities

- **Look** — colors, fonts, sizes, icons, images
- **Layout** — positions, anchors, spacing, resizing behavior
- **Input** — clicks, taps, typing, dragging, keyboard focus
- **Navigation** — moving between pages and screens
- **Animation** — movement, fading, transitions
- **States shown to the user** — loading spinner, error message, empty screen

### What does NOT belong in the frontend?

- Database queries
- Passwords and login logic
- Complex calculations and business rules
- Talking to servers/APIs with secrets or tokens
- Heavy work that would freeze the screen

The frontend only **asks** for data and **shows** the result. It does not own the data.

---

## 3. The backend

### What is the backend?

The backend is the part of the app the user does **not** see:

- The rules of the application (calculations, permissions, workflows)
- Saving and loading data
- Login and security checks
- Talking to databases, servers, and APIs
- Reading and writing files
- Background work (work that must not freeze the screen)
- Talking to hardware (serial port, Bluetooth, sensors, camera)

If you change how a price is calculated or how users are saved in a database, you are changing the **backend**.

### What is used in the backend?

The backend is built with **C++** and **Qt modules**.

| Technology | What it is used for |
|---|---|
| **C++** | The programming language of the backend — classes, logic, algorithms |
| **Qt Core** | The foundation: objects, signals/slots, strings, files, JSON, timers, threads |
| **Qt Network** | Talking to servers and APIs over the internet |
| **Qt SQL** | Databases such as SQLite — saving and loading data |
| **Qt Concurrent / QThread** | Background work without freezing the interface |
| **Qt Multimedia** | Audio, video, camera |
| **Qt SerialPort** | Serial devices (e.g. Arduino, industrial hardware) |
| **Qt Bluetooth** | Bluetooth and BLE devices |
| **Qt Positioning / Sensors** | Location and device sensors |
| **Qt Test** | Testing backend C++ classes without a GUI |

### Backend responsibilities

- **Logic** — the rules and calculations of the app
- **Data** — models of your data in memory
- **Storage** — databases, files, app settings
- **Network** — sending requests and handling responses
- **Security** — login, password hashing, permissions
- **Background work** — long tasks done off the interface thread
- **Errors** — turning low-level failures into useful results for the frontend

### What does NOT belong in the backend?

- Button colors, fonts, or screen positions
- QML items or page layout
- Navigation between screens
- Anything the backend should not need to know about the screen

The backend does not know how the screen looks. It only knows **data** and **operations**.

---

## 4. Frontend vs backend at a glance

| | Frontend | Backend |
|---|---|---|
| **User sees it?** | Yes | No |
| **Language** | QML (+ a little JavaScript) | C++ |
| **Main framework** | Qt Quick / Qt Quick Controls | Qt Core and Qt modules |
| **Job in one sentence** | Shows the interface and handles interaction | Implements logic and owns the data |
| **Examples** | Button color, page layout, animation, `ListView` delegate | SQL query, REST API call, login check, file saving |
| **Changes often when...** | The design changes | The rules or data source change |

Simple test for any feature — ask:

1. *Can the user see or touch it?* → **Frontend**
2. *Is it logic, data, security, or I/O?* → **Backend**

---

## 5. How do they communicate? (preview only)

The frontend and the backend are two different parts: QML on one side and C++ on the other.

**Qt provides built-in ways for the frontend (QML) to communicate with the backend (C++)** — in both directions:

- The frontend can **ask the backend to do something** (for example: "log this user in", "save this task").
- The backend can **tell the frontend that something changed** (for example: "the data is ready", "an error happened").

That is all you need to know in this chapter. **No code and no details here.**

> The communication ways, with examples for each one, will be explained in full later in the **Communication** section — after the Frontend lessons and the Backend lessons.

---

## 6. Summary

- **Frontend = QML + Qt Quick** — what the user sees and touches.
- **Backend = C++ + Qt modules** — logic, data, database, network, files, and hardware.
- **There are ways for QML and C++ to communicate** — details come later in the Communication section.

```text
Frontend (QML)  ←→  communication ways (later)  ←→  Backend (C++)
   sees / interacts                                  thinks / stores
```

---

**Previous chapter:** [01 — Installing Qt 6](../01.Qt6_Installation/README.md)  
**Next chapter:** [03 — New Project: main.cpp and Main.qml line by line](../03.New_Project/README.md)
