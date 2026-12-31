# 02 — REST API with XMLHttpRequest

> **Goal:** fetch live data from a REST API in pure QML using `XMLHttpRequest`, wait for the asynchronous response, parse the JSON with `JSON.parse()`, and fill a `ListModel` that drives a `ListView` — while showing loading, success and error status in the UI.

**The one-sentence version:**

> Clicking a button calls `fetchUsers()`, which clears the model and asks the generic `fetchData(url, callback)` helper to send an HTTP `GET`; when `readyState` reaches `DONE` and `status` is `200`, the callback parses `responseText`, loops over `data.users`, appends full names to the `ListModel`, and the `ListView` updates automatically.

This topic is part of [chapter 14 — Network and REST](../README.md).

---

## Summary

`XMLHttpRequest` is the browser-style JavaScript object available inside QML for sending HTTP requests. The app creates one, calls `open(method, url)` to prepare the request, and `send()` to start it; `send()` returns immediately and the result arrives later through `onreadystatechange`. When `xhr.readyState === XMLHttpRequest.DONE`, the code checks `xhr.status === 200`, then passes `xhr.responseText` to a callback. The callback runs `JSON.parse()`, extracts `firstName` and `lastName` from each entry in `data.users`, and appends `{ "userdata": "First Last" }` rows to a `ListModel`. A `ListView` with a delegate renders every row and refreshes automatically whenever the model changes. This topic's example keeps the source structure — `fetchData`, `fetchUsers`, `addUserToModel` — and adds explicit loading and error feedback around the request.

```text
Button click
     │
     ▼
fetchUsers() ──► listModelId.clear()
     │
     ▼
fetchData("https://dummyjson.com/users", callback)
     │  xhr.open("GET", url)
     │  xhr.send()
     ▼
XMLHttpRequest ──GET──► REST API (dummyjson.com/users)
     │
     ▼
onreadystatechange: readyState DONE, status 200
     │
     ▼
callback(xhr.responseText, xhr.status)
     │
     ▼
JSON.parse(response) ──► data.users array
     │
     ▼
forEach user ──► addUserToModel(firstName, lastName)
     │
     ▼
ListModel.append({ "userdata": firstName + " " + lastName })
     │
     ▼
ListView + delegate render the rows automatically
```

![Diagram of XMLHttpRequest in QML: a button click calls fetchUsers(), then fetchData(url, callback) sends an HTTP GET to the REST API; the lifecycle moves from OPENED to HEADERS_RECEIVED to LOADING to DONE where status 200 passes responseText to the callback, which runs JSON.parse(), data.users.forEach(), addUserToModel(), and updates ListModel → ListView rows.](images/xmlhttprequest-flow.png)

---

## Table of contents

1. [What it is: the big picture](#1-what-it-is-the-big-picture)
2. [The API being consumed](#2-the-api-being-consumed)
3. [XMLHttpRequest properties, methods and states](#3-xmlhttprequest-properties-methods-and-states)
4. [The asynchronous callback pattern](#4-the-asynchronous-callback-pattern)
5. [JSON parsing and the ListModel bridge](#5-json-parsing-and-the-listmodel-bridge)
6. [Function architecture](#6-function-architecture)
7. [UI states: loading, success and errors](#7-ui-states-loading-success-and-errors)
8. [Example in this folder](#8-example-in-this-folder)
9. [Line by line](#9-line-by-line)
10. [Common mistakes](#10-common-mistakes)
11. [Exercise](#11-exercise)
12. [Quick Q&A](#12-quick-qa)

---

## 1. What it is: the big picture

This is a **pure-QML REST client**: no C++ networking class, no `setContextProperty`, and no `Qt6::Network` CMake component. The window has one button, a status area, and a `ListView`:

```text
┌────────────────────────────────────────────────────────────────────┐
│  REST API with XMLHttpRequest                       pure QML      │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │ [ Fetch Users From API ]   status text ...      spinner      │  │  ← Button → fetchUsers()
│  ├──────────────────────────────────────────────────────────────┤  │
│  │ GET https://dummyjson.com/users        30 rows   HTTP 200    │  │  ← request info + bindings
│  ├──────────────────────────────────────────────────────────────┤  │
│  │  01  Emily Johnson                                           │  │  ← ListView delegate
│  │  02  Michael Williams                                        │  │  ← model: ListModel
│  │  03  Sophia Brown                                            │  │  ← role: userdata
│  │  ...                                                         │  │
│  └──────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────┘
```

### The flow in one sentence

The button calls `fetchUsers()`; `fetchUsers()` clears `ListModel` and calls the reusable `fetchData(url, callback)`; `fetchData()` uses `XMLHttpRequest` to send a `GET`; on a successful response the callback calls `JSON.parse()`, loops through `data.users`, and calls `addUserToModel()`, which appends rows to the `ListModel`; the `ListView` shows them.

### Overview card

```text
┌──────────────────────────────────────────────────────────┐
│                    THE BIG PICTURE                       │
│                                                          │
│   Button Click                                           │
│       │                                                  │
│       ▼                                                  │
│   XMLHttpRequest ──── GET ────►  REST API                │
│                                  (dummyjson.com/users)   │
│                                       │                  │
│                                       ▼                  │
│                                  JSON Response           │
│                                       │                  │
│                                       ▼                  │
│                               JSON.parse(response)       │
│                                       │                  │
│                                       ▼                  │
│                               Loop through users         │
│                                       │                  │
│                                       ▼                  │
│                              ListModel.append({...})     │
│                                       │                  │
│                                       ▼                  │
│                              ListView auto-updates       │
│                              (shows all users)           │
└──────────────────────────────────────────────────────────┘
```

---

## 2. The API being consumed

The example uses [DummyJSON](https://dummyjson.com/) — a free fake REST API for testing.

- **Endpoint:** `https://dummyjson.com/users`
- **Method:** `GET`
- **Response type:** `application/json`

Response structure:

```json
{
  "users": [
    {
      "id": 1,
      "firstName": "Emily",
      "lastName": "Johnson",
      "age": 28,
      "email": "emily@example.com"
    },
    {
      "id": 2,
      "firstName": "Michael",
      "lastName": "Williams"
    }
  ],
  "total": 30,
  "skip": 0,
  "limit": 30
}
```

The example only extracts `firstName` and `lastName` from each user and combines them into one `userdata` role:

```json
{ "userdata": "Emily Johnson" }
```

The other fields (`age`, `email`, `total`, ...) are ignored for now; the exercise asks you to add one. The endpoint is declared once as `readonly property string apiUrl` so you can change it to `/products`, `/posts`, etc., for experiments.

---

## 3. XMLHttpRequest properties, methods and states

`XMLHttpRequest` is a JavaScript object, not a visual QML item. Creating it in a QML function looks like browser JavaScript:

```qml
var xhr = new XMLHttpRequest()
```

No extra import is needed for `XMLHttpRequest` itself; only the UI imports (`QtQuick`, `QtQuick.Controls`, `QtQuick.Layouts`) are needed for the window.

### Key members used here

| Member | Kind | Meaning |
|---|---|---|
| `xhr.readyState` | property (number) | Current stage of the request (see table below) |
| `xhr.status` | property (number) | HTTP status code (`200`, `404`, `0` ...), available once headers arrive / request finishes |
| `xhr.statusText` | property (string) | Human-readable status (`OK`, `Not Found`, ...) |
| `xhr.responseText` | property (string) | Response body as text — JSON text for this API |
| `xhr.onreadystatechange` | callback property | Function called every time `readyState` changes |
| `xhr.open(method, url)` | method | Initialise the request with method and URL |
| `xhr.send()` | method | Send it; returns immediately (asynchronous) |

### `readyState` values

| Value | Constant | Meaning |
|---|---|---|
| `0` | `XMLHttpRequest.UNSENT` | Object created, `open()` not called yet |
| `1` | `XMLHttpRequest.OPENED` | `open()` has been called |
| `2` | `XMLHttpRequest.HEADERS_RECEIVED` | Response status and headers received |
| `3` | `XMLHttpRequest.LOADING` | Response body is loading |
| `4` | `XMLHttpRequest.DONE` | Request complete — check `status` and read `responseText` |

Use the constants rather than magic numbers:

```qml
if (xhr.readyState === XMLHttpRequest.HEADERS_RECEIVED) { ... }
if (xhr.readyState === XMLHttpRequest.DONE) { ... }
```

### Lifecycle diagram

```text
┌──────────────────────────────────────────────────────┐
│              XMLHttpRequest Lifecycle                │
│                                                      │
│   var xhr = new XMLHttpRequest()                     │
│         │                                            │
│         ▼                                            │
│   xhr.open("GET", url)     ← prepare (method + url)  │
│         │                                            │
│         ▼                                            │
│   xhr.send()               ← send the request        │
│         │                                            │
│         ▼                                            │
│   onreadystatechange fires multiple times:           │
│         │                                            │
│         ├─→ readyState = 1 (OPENED)                  │
│         ├─→ readyState = 2 (HEADERS_RECEIVED)        │
│         ├─→ readyState = 3 (LOADING)                 │
│         └─→ readyState = 4 (DONE) ← we use this      │
│                   │                                  │
│                   ▼                                  │
│            Check xhr.status                          │
│            200 = OK → use xhr.responseText           │
│            else = Error                              │
└──────────────────────────────────────────────────────┘
```

### What about other HTTP methods?

The source notes list `GET`, `POST`, `PUT`, `DELETE` as supported. The same `open(method, url)` API works for all of them; methods that send a body additionally call `send(body)` after setting a content type header:

```qml
// POST example (not used by this example)
var xhr = new XMLHttpRequest()
xhr.open("POST", "https://dummyjson.com/users/add")
xhr.setRequestHeader("Content-Type", "application/json")
xhr.onreadystatechange = function() { /* ... */ }
xhr.send(JSON.stringify({ firstName: "Ada", lastName: "Lovelace" }))
```

This topic's example stays on `GET` because it only reads data.

---

## 4. The asynchronous callback pattern

### Why a callback?

Network requests take time. `xhr.send()` does **not** block the GUI thread waiting for the server — it returns immediately, and the response arrives later. You cannot write:

```qml
// WRONG — responseText is not ready yet
var xhr = new XMLHttpRequest()
xhr.open("GET", url)
xhr.send()
var data = JSON.parse(xhr.responseText) // empty / invalid
```

Instead, pass a **callback**: a function to run when the response arrives.

```qml
function fetchData(url, callback) {
    var xhr = new XMLHttpRequest()

    xhr.onreadystatechange = function() {
        if (xhr.readyState === XMLHttpRequest.HEADERS_RECEIVED) {
            console.log("HEADERS_RECEIVED — status:", xhr.status)
        }

        if (xhr.readyState === XMLHttpRequest.DONE) {
            if (xhr.status === 200) {
                callback(xhr.responseText, xhr.status)
            } else {
                console.log("Error: Cannot fetch data from API")
                callback(null, xhr.status)
            }
        }
    }

    xhr.open("GET", url)
    console.log("Sending GET request to:", url)
    xhr.send()
}
```

`callback` is a function parameter. The caller supplies it as the second argument:

```qml
fetchData(root.apiUrl, function(response, statusCode) {
    // runs later, when the response arrives
    if (response) {
        var data = JSON.parse(response)
        // ...
    }
})
```

### Why return two arguments?

- On success: `callback(xhr.responseText, 200)` — the caller gets the JSON text and the status code.
- On HTTP error: `callback(null, xhr.status)` — the caller knows there is no data and can show the exact HTTP code.
- On network failure: `xhr.status` is usually `0`, so `callback(null, 0)` lets the UI say "network error / no response" instead of blaming HTTP.

This keeps `fetchData()` generic: it knows **how** to send a GET request and report the result, but nothing about users, JSON shape, or `ListModel`. The endpoint-specific logic lives in `fetchUsers()`.

### Callback architecture

```text
┌─────────────────────────────────────────────────────────────┐
│                   FUNCTION ARCHITECTURE                     │
│                                                             │
│  fetchUsers()          ← called by button click             │
│       │                                                     │
│       ├── listModelId.clear()       ← clear old data        │
│       │                                                     │
│       └── fetchData(url, callback)  ← generic HTTP function │
│                │                                            │
│                └── callback(response, status)               │
│                        │                                    │
│                        ├── JSON.parse(response)             │
│                        │                                    │
│                        └── forEach → addUserToModel()       │
│                                          │                  │
│                                          └── listModelId    │
│                                              .append({...}) │
│                                                             │
│  fetchData(url, callback)                                   │
│  ─────────────────────────                                  │
│  • GENERIC function (works with any URL)                    │
│  • Creates XMLHttpRequest                                   │
│  • Sends GET request                                        │
│  • Returns response via callback function                   │
│  • Can be REUSED for any API endpoint                       │
│                                                             │
│  addUserToModel(firstName, lastName)                        │
│  ─────────────────────────────────────                      │
│  • Takes first + last name                                  │
│  • Appends combined string to ListModel                     │
│  • listModelId.append({ "userdata": "Emily Johnson" })      │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 5. JSON parsing and the ListModel bridge

### Parsing the response

```qml
try {
    var data = JSON.parse(response)

    if (data.users && data.users.length > 0) {
        console.log("Found " + data.users.length + " users")
        data.users.forEach(function(user) {
            addUserToModel(user.firstName, user.lastName)
        })
    }
} catch (error) {
    root.status = "JSON syntax error: " + error
}
```

`response` is a string: `'{"users":[{"firstName":"Emily","lastName":"Johnson"},...],"total":30,...}'`. After `JSON.parse`:

- `data` is a JavaScript object;
- `data.users` is an array of user objects;
- `data.users[0].firstName` is `"Emily"`;
- `data.users.forEach(function(user) { ... })` visits each user object;
- `data.users.length` is how many users this page returned (`30` on the default request).

### The model and the delegate

```qml
ListModel {
    id: listModelId
}

function addUserToModel(firstName, lastName) {
    listModelId.append({
        "userdata": firstName + " " + lastName
    })
}
```

Each `append` creates one model row with one role, `userdata`. `listModelId.count` becomes `30` after the fetch and drives the row counter binding.

```qml
ListView {
    id: userListView
    model: listModelId
    delegate: delegateId
}

Component {
    id: delegateId

    Rectangle {
        required property string userdata
        required property int index
        // ... visual card ...
        Label { text: userdata }
    }
}
```

- `ListView` creates one delegate per model row and recycles delegates as you scroll.
- `required property string userdata` binds the `userdata` role into the delegate.
- `required property int index` gives the row number for the `01`, `02`, ... label.
- When the model changes (`clear()` or `append()`), the view refreshes automatically via its binding.

### Data flow diagram

```text
┌─────────┐     click      ┌──────────────┐
│  Button │ ──────────────►│ fetchUsers() │
└─────────┘                └──────┬───────┘
                                  │
                         clear old data
                                  │
                                  ▼
                         ┌────────────────┐    HTTP GET    ┌──────────────────┐
                         │  fetchData()   │ ─────────────► │  dummyjson.com   │
                         │  (XHR)         │                │  /users          │
                         └────────┬───────┘                └────────┬─────────┘
                                  │                                 │
                                  │         JSON response           │
                                  │◄────────────────────────────────┘
                                  │
                                  ▼
                         ┌────────────────┐
                         │ JSON.parse()   │
                         │ Extract users  │
                         └────────┬───────┘
                                  │
                         forEach user:
                                  │
                                  ▼
                       ┌────────────────────┐
                       │ addUserToModel()   │
                       │ append to ListModel│
                       └────────┬───────────┘
                                │
                                ▼
                       ┌────────────────────┐
                       │    ListModel       │
                       │  Emily Johnson     │
                       │  Michael Williams  │
                       │  Sophia Brown      │
                       │  ...               │
                       └────────┬───────────┘
                                │
                         auto-binding
                                │
                                ▼
                       ┌────────────────────┐
                       │    ListView        │
                       │ displays all rows  │
                       │ using delegate     │
                       └────────────────────┘
```

---

## 6. Function architecture

The example has three QML functions with one responsibility each:

| Function | Responsibility | Reusable? |
|---|---|---|
| `fetchData(url, callback)` | Create `XMLHttpRequest`, send `GET`, report `(responseText, status)` through callback | Yes — any URL |
| `fetchUsers()` | Endpoint-specific: validate state, clear model, call `fetchData` with the users URL, parse JSON, loop users | No — tied to `/users` shape |
| `addUserToModel(firstName, lastName)` | Build one model row and `append()` it | Yes — small model helper |

```text
fetchUsers()
  ├─ root.loading = true / status = "Fetching..."
  ├─ listModelId.clear()
  └─ fetchData(apiUrl, callback)
        ├─ GET request
        └─ on DONE:
             ├─ 200 → callback(responseText, 200)
             └─ else → callback(null, status)
  callback(response, statusCode)
        ├─ root.loading = false
        ├─ if no response → error message (status 0 = network; else HTTP code)
        └─ JSON.parse(response)
              ├─ data.users valid → forEach user → addUserToModel()
              └─ invalid / empty → status message
```

**Separation of concerns** is the key idea: HTTP mechanics, API-specific parsing, and model mutation stay separate. You can reuse `fetchData()` for `/products` or `/posts` by writing another `fetchProducts()` that calls it.

---

## 7. UI states: loading, success and errors

The source example focuses on the happy path and logs errors to the console. This folder's example keeps the same function names and flow but surfaces state in QML properties so the user gets feedback:

| Property | Type | Purpose |
|---|---|---|
| `loading` | `bool` | True while a request is in flight; disables the button and runs `BusyIndicator` |
| `status` | `string` | Human-readable result: fetching / loaded count / parse error / HTTP error / network error |
| `lastStatusCode` | `int` | Last HTTP status or `0`; colors the status text (green for 200, red for error) |

The status message covers every branch:

```text
loading = true
status  = "Fetching https://dummyjson.com/users ..."
   │
   ├─ response + data.users.length > 0
   │     status = "Loaded 30 users · total field: 30 · HTTP 200"  (green)
   │
   ├─ response but data.users missing/empty
   │     status = "Response parsed, but data.users was empty or missing."
   │
   ├─ response but JSON.parse throws
   │     status = "JSON syntax error: ..."                         (red)
   │
   ├─ no response, statusCode === 0
   │     status = "Network error: no response from ..."           (red)
   │
   └─ no response, statusCode !== 0
         status = "Request failed: HTTP status <code>"            (red)
```

This makes failures visible without looking at the terminal, and keeps the UI responsive because the request itself is asynchronous.

---

## 8. Example in this folder

The runnable example is **`RestUsersExample`** — a complete Qt 6 Quick project using the same `fetchData` / `fetchUsers` / `addUserToModel` structure as the original OnSession/reference lesson, with the UI feedback described above.

### Project structure

```text
02.REST_API_with_XMLHttpRequest/
├── README.md
└── example/
    ├── CMakeLists.txt   # links Quick, QuickControls2, QuickLayouts
    ├── main.cpp         # starts the engine, loads RestUsersExample / Main
    └── Main.qml        # XMLHttpRequest + JSON.parse + ListModel + ListView
```

### Build and run

```bash
cmake -S 14.Network/02.REST_API_with_XMLHttpRequest/example \
      -B /tmp/build-rest-users \
      -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build /tmp/build-rest-users
/tmp/build-rest-users/appRestUsersExample
```

Then press **Fetch Users From API**. The app sends an HTTP `GET` to `https://dummyjson.com/users`; when the response arrives, the status line shows `Loaded 30 users · total field: 30 · HTTP 200`, the row counter shows `30 rows`, and the list fills with user cards.

> **Internet requirement:** this example performs a real request. If the machine is offline, the UI reports a network error instead of crashing. You can verify the endpoint separately with `curl https://dummyjson.com/users`.

### What you should see

- Header: title, explanation, and a "pure QML · no Qt Network C++" badge.
- Button: **Fetch Users From API** → text changes to **Fetching...** and is disabled while loading; the `BusyIndicator` spins.
- Status label: `Fetching ...` → then `Loaded 30 users · total field: 30 · HTTP 200` (or a red error message).
- Info card: `GET https://dummyjson.com/users`, row count, and `HTTP 200`.
- List card: scrollable user cards numbered `01`…`30`, each showing `firstName + " " + lastName`.
- Before the first fetch, an empty-state hint explains what to press.

---

## 9. Line by line

### `apiUrl` and state properties

```qml
readonly property string apiUrl: "https://dummyjson.com/users"
property bool loading: false
property string status: "Press “Fetch Users From API” to send a GET request."
property int lastStatusCode: 0
```

The URL is declared once (change it to test another DummyJSON resource). `loading`, `status` and `lastStatusCode` are root properties: UI controls bind to them, and the functions update them when request state changes.

### Model

```qml
ListModel {
    id: listModelId
}
```

Starts empty; filled by `addUserToModel()` after a successful response.

### `fetchData(url, callback)` — generic HTTP GET

```qml
function fetchData(url, callback) {
    var xhr = new XMLHttpRequest()

    xhr.onreadystatechange = function() {
        if (xhr.readyState === XMLHttpRequest.HEADERS_RECEIVED) {
            console.log("HEADERS_RECEIVED — status:", xhr.status)
        }

        if (xhr.readyState === XMLHttpRequest.DONE) {
            console.log("DONE — status:", xhr.status, xhr.statusText)
            if (xhr.status === 200) {
                callback(xhr.responseText, xhr.status)
            } else {
                console.log("Error: Cannot fetch data from API")
                callback(null, xhr.status)
            }
        }
    }

    xhr.open("GET", url)
    console.log("Sending GET request to:", url)
    xhr.send()
}
```

Step by step:

1. `new XMLHttpRequest()` creates the request object.
2. `xhr.onreadystatechange = function() { ... }` registers the state-change handler.
3. At `HEADERS_RECEIVED` it logs the status (useful for debugging; the body is not ready yet).
4. At `DONE` it checks `xhr.status === 200`.
   - Success: `callback(xhr.responseText, xhr.status)` hands the JSON text and status to the caller.
   - Failure: `callback(null, xhr.status)` signals "no data" and preserves the status code (including `0` for network failure).
5. `xhr.open("GET", url)` initialises the request; `xhr.send()` starts it and returns immediately.

### `fetchUsers()` — endpoint-specific logic

```qml
function fetchUsers() {
    root.loading = true
    root.lastStatusCode = 0
    root.status = "Fetching " + root.apiUrl + " ..."
    listModelId.clear()

    fetchData(root.apiUrl, function(response, statusCode) {
        root.loading = false
        root.lastStatusCode = statusCode

        if (!response) {
            if (statusCode === 0)
                root.status = "Network error: no response from " + root.apiUrl
            else
                root.status = "Request failed: HTTP status " + statusCode
            return
        }

        try {
            var data = JSON.parse(response)

            if (data.users && data.users.length > 0) {
                console.log("Found " + data.users.length + " users")
                data.users.forEach(function(user) {
                    addUserToModel(user.firstName, user.lastName)
                })
                root.status = "Loaded " + data.users.length + " users · total field: "
                            + data.total + " · HTTP " + statusCode
            } else {
                root.status = "Response parsed, but data.users was empty or missing."
            }
        } catch (error) {
            root.status = "JSON syntax error: " + error
        }
    })
}
```

- Sets loading/status immediately (before the async work starts); clears old rows so repeated fetches do not duplicate them.
- Calls `fetchData` with a **callback closure** that receives `(response, statusCode)`.
- Resets loading and `lastStatusCode` as soon as the callback runs.
- Distinguishes network failure (`statusCode === 0`), HTTP failure (`statusCode !== 200`) and JSON/shape errors.
- On success, loops `data.users` and appends one row per user.

### `addUserToModel(firstName, lastName)` — model helper

```qml
function addUserToModel(firstName, lastName) {
    listModelId.append({
        "userdata": firstName + " " + lastName
    })
}
```

Each call appends one object with the single role `userdata`. The delegate reads that role directly.

### The ListView and delegate

```qml
ListView {
    id: userListView
    model: listModelId
    delegate: delegateId
    // ...
}

Component {
    id: delegateId

    Rectangle {
        id: rowCard

        required property string userdata
        required property int index

        width: ListView.view ? ListView.view.width : 0
        height: userdataLabel.implicitHeight + 26

        RowLayout {
            Label { text: String(rowCard.index + 1).padStart(2, "0") }
            Label { id: userdataLabel; text: rowCard.userdata }
        }
    }
}
```

- `model: listModelId` binds the view to the model.
- `delegate: delegateId` instantiates the `Component` for every row.
- `ListView.view.width` makes each card match the list viewport width.
- `String(rowCard.index + 1).padStart(2, "0")` formats row numbers `01`…`30`.
- `required property string userdata` connects the `ListModel` role to the delegate; the delegate id `rowCard` lets child labels qualify the access.

### `main.cpp` and `CMakeLists.txt`

`main.cpp` only starts `QGuiApplication` and `QQmlApplicationEngine`, connects `objectCreationFailed` to exit `-1`, and calls:

```cpp
engine.loadFromModule("RestUsersExample", "Main");
```

`CMakeLists.txt` registers `Main.qml` under URI `RestUsersExample`, links `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts`, and does **not** need `Qt6::Network` because `XMLHttpRequest` comes from the QML/JS runtime.

---

## 10. Common mistakes

| Mistake | Symptom | Fix |
|---|---|---|
| Reading `xhr.responseText` right after `send()` | Empty string / parse error | Wait for `readyState === XMLHttpRequest.DONE` in `onreadystatechange` |
| Not checking `xhr.status` | Parsing a 404/500 error page as data | Check `status === 200` before using `responseText` |
| Calling `JSON.parse()` without `try/catch` | One bad payload breaks the handler | Wrap parse in `try/catch` and show the error |
| Skipping `data.users` validation | `TypeError: Cannot read property 'forEach' of undefined` | Check `data.users && data.users.length > 0` |
| Forgetting `listModelId.clear()` | Second fetch doubles rows | Clear before starting the request |
| Updating UI only in callback and forgetting loading state | Button looks unresponsive while network is slow | Set `loading = true` before `fetchData` and back to `false` in callback |
| Hard-coding endpoint inside `fetchData` | Helper not reusable | Pass `url` as parameter; keep endpoint in `fetchUsers()` |
| Treating callback null as success | Looping over null response | Check `if (!response) { ... return }` |
| Using `model.userdata` on a plain `ListModel` | Role unresolved | Use the role name directly (`userdata`) or `required property string userdata` |
| Assuming `status === 0` is a JSON problem | Misleading error message | Status `0` means no HTTP response — network/DNS/TLS/blocked; show network error |

---

## 11. Exercise

Using the topic 02 example:

1. **Add a second endpoint.** Create `fetchProducts()` using the same `fetchData()` helper to call `https://dummyjson.com/products`, parse `data.products`, and append each product's `title` into the `ListModel`. Add a second button to switch between users and products (clear the model before each fetch).
2. **Add a Clear button.** It should call `listModelId.clear()` and set `root.status = "List cleared. Press Fetch to reload."` Verify the empty-state hint reappears.
3. **Extend the delegate.** Append `{ "userdata": ..., "email": user.email }` in `addUserToModel`, declare `required property string email`, and display the email under the name.
4. **Simulate errors.** Try a wrong URL (`https://dummyjson.com/does-not-exist`), then disable networking / use an invalid domain, and verify the status line distinguishes `HTTP 404` from `Network error`.
5. **Capture the status code.** Log `xhr.status` and `xhr.statusText` in the `DONE` branch; notice the difference between `HEADERS_RECEIVED` (status available, body not yet) and `DONE`.

---

## 12. Quick Q&A

**Q: Does `XMLHttpRequest` require `import QtQuick` or a C++ module?**
No extra module is needed for `XMLHttpRequest` itself — it is part of the QML/JavaScript environment. The window still imports `QtQuick`, `QtQuick.Controls` and `QtQuick.Layouts` for its visual items. CMake only links the Quick/Controls/Layouts modules, not `Qt6::Network`.

**Q: Why use a callback instead of `return`ing the response?**
The response is not available when `fetchData()` returns; `send()` is asynchronous. The callback is the only place where the result exists, so the caller passes a function to run when the response arrives.

**Q: Is `xhr.status` always available in `onreadystatechange`?**
It is available once the response headers have been received (`HEADERS_RECEIVED` and later). At `UNSENT` / `OPENED` it can be `0`. Always read it after `DONE` for the final outcome.

**Q: Why `status === 200`?**
The example's API returns `200 OK` for a successful `GET`. Other successful endpoints may return `201` (created), `204` (no content), or other 2xx codes; a production client would accept the appropriate 2xx range. The source example checks exactly `200`, and this example preserves that.

**Q: What is the difference between `fetchData()` and `fetchUsers()`?**
`fetchData(url, callback)` is generic HTTP transport — it knows nothing about users. `fetchUsers()` knows the endpoint URL and the JSON shape (`data.users`, `firstName`, `lastName`) and turns the response into model rows. Keeping them separate lets you reuse `fetchData()` for other endpoints.

**Q: Which topic should I read next?**
This is the last topic of chapter 14. The next step in a larger app is moving networking into the C++ backend (`QNetworkAccessManager` + `QJsonDocument`) and exposing results through `Q_PROPERTY` / signals — see the [chapter overview](../README.md#6-pure-qml-xmlhttprequest-vs-c-qnetworkaccessmanager) and [chapter 13 — QML and C++ Communication](../../13.QML_CPP_Communication/README.md).

---

**Previous topic:** [01 — HTTP, REST and JSON](../01.HTTP_REST_and_JSON/README.md)  
**Next topic:** — (last topic of chapter 14)
