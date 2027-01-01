# 14 — Network and REST

> **Goal:** understand how a Qt Quick frontend talks to a backend over HTTP: the frontend/backend/API bridge, JSON data, HTTP requests and responses, REST basics, status codes, and a complete pure-QML example that fetches users with `XMLHttpRequest`, parses JSON with `JSON.parse()`, and displays them in a `ListView`.

This is the roadmap's chapter **14 — Network and REST**. It works directly with [02 — Frontend and Backend](../02.Frontend_Backend/README.md): that chapter explains *why* frontend and backend are separate; this chapter shows the **actual wire between them** and builds a working client. Every topic below is an **index entry of its own**: a sub-folder with a focused `README.md` and a complete runnable project in its `example/` sub-folder.

**The one-sentence version:**

> A Qt Quick app is the frontend; a REST API is the backend door; HTTP is how the request travels; JSON is the shape of the answer; `XMLHttpRequest` sends the request asynchronously; `JSON.parse()` turns the text into objects; and `ListModel` + `ListView` turn those objects into UI rows.

## Overview

![Diagram of Qt Quick Network and REST: a QML frontend sends an HTTP GET /users request to a REST API backend and receives HTTP 200 + JSON, then responseText is parsed with JSON.parse(), extracted from data.users, appended to a ListModel, and rendered as ListView rows.](images/chapter-14-overview.png)

---

## Table of contents

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 01 | **HTTP, REST and JSON** | [`01.HTTP_REST_and_JSON`](01.HTTP_REST_and_JSON/README.md) | Frontend/backend/API roles, JSON objects vs arrays, `JSON.parse()`, HTTP requests/responses and methods, REST endpoints and flow, status codes, and parsing a sample response into a `ListModel` + `ListView` |
| 02 | **REST API with XMLHttpRequest** | [`02.REST_API_with_XMLHttpRequest`](02.REST_API_with_XMLHttpRequest/README.md) | `XMLHttpRequest` lifecycle and `readyState`, async callbacks, `fetchData(url, callback)`, `fetchUsers()` + `addUserToModel()`, handling status/errors/loading, consuming `https://dummyjson.com/users`, and rendering users in a `ListView` |

### Suggested reading order

1. [01 — HTTP, REST and JSON](01.HTTP_REST_and_JSON/README.md) — learn the vocabulary and the data format first; its example parses JSON locally with no network.
2. [02 — REST API with XMLHttpRequest](02.REST_API_with_XMLHttpRequest/README.md) — add the real network request on top of the same `ListModel` → `ListView` pattern.

---

## 1. The bridge between frontend and backend

Every networked app has two sides:

| Side | Who it is | Responsibilities | In this chapter |
|---|---|---|---|
| **Frontend** | The software the user sees and touches | Display UI, collect input, send requests, show the response | Qt Quick / QML `Window`, `Button`, `ListView` |
| **Backend** | The server-side system | Store data, process requests, return responses | `https://dummyjson.com` (a free fake REST API) |

A backend usually consists of a **server**, a **database**, and an **API** in front of them. The frontend never touches the database directly — it asks the API.

```text
┌─────────────────────────────┐          ┌─────────────────────────────┐
│   Frontend — Qt Quick app   │          │   Backend — server          │
│   Window · Button · ListView│          │   Server · Database · API   │
└──────────────┬──────────────┘          └──────────────▲──────────────┘
               │                                        │
               │         HTTP request (GET /users)      │
               └────────────────────────────────────────┘
               │                                        │
               │        HTTP response (JSON body)       │
               └────────────────────────────────────────┘
```

### The communication flow

```text
User
  │ clicks "Fetch Users From API"
  ▼
Qt Quick app (frontend)
  │ HTTP GET https://dummyjson.com/users
  ▼
REST API (backend)
  │ reads from its database
  ▼
API response — JSON text
  │
  ▼
Qt Quick app parses JSON, updates ListModel, ListView refreshes
```

**The bridge is API communication over HTTP.** Most modern web APIs follow the **REST** style and exchange **JSON**.

---

## 2. API, JSON and HTTP in one place

### API — the frontend's door into the backend

**API** = *Application Programming Interface*: a service on the internet that lets programs request data or actions. Your app can ask an API for users, weather, products, news, maps, and more.

```text
https://dummyjson.com/users   → "give me the list of users"
https://dummyjson.com/products → "give me the list of products"
```

### JSON — the text format of the response

**JSON** = *JavaScript Object Notation*: a text format for sending structured data between programs.

| Shape | Syntax | Meaning |
|---|---|---|
| **Object** | `{ "firstName": "Emily", "lastName": "Johnson" }` | One item with named keys |
| **Array** | `[ { ... }, { ... }, { ... } ]` | An ordered list of items |

APIs usually return one top-level object wrapping an array, for example:

```json
{
  "users": [
    { "id": 1, "firstName": "Emily", "lastName": "Johnson", "age": 28 },
    { "id": 2, "firstName": "Michael", "lastName": "Williams", "age": 34 }
  ],
  "total": 30,
  "skip": 0,
  "limit": 30
}
```

In QML's JavaScript engine, `JSON.parse(text)` converts that text into a normal JavaScript value: `data.users` is an array, `data.users[0].firstName` is `"Emily"`, and `data.users.length` is the number of items. The reverse operation, `JSON.stringify(value)`, converts a JavaScript value into JSON text for a request body.

### HTTP — the language of the request and response

**HTTP** = *Hypertext Transfer Protocol*: the rules computers use to exchange messages over the internet. Think of **mail**: the client writes a request, and the server sends back a response.

A **request** carries:

- **Method / verb** — what you want to do (`GET`, `POST`, `PUT`, `DELETE`),
- **URL** — which resource (`https://dummyjson.com/users`),
- **Headers** — extra metadata such as content type,
- **Body** — optional data (for example JSON sent by `POST`).

A **response** carries:

- **Status code** — did it work? (`200 OK`, `404 Not Found`),
- **Headers** — metadata about the response,
- **Body** — the actual data, often JSON.

| Method | Purpose |
|---|---|
| `GET` | Retrieve data |
| `POST` | Send / create new data |
| `PUT` | Update existing data |
| `DELETE` | Remove data |

### REST — resources and endpoints

**REST** = *Representational State Transfer*: a design style for web APIs built around **resources** addressed by URLs (`/users`, `/products`, `/posts`, `/orders`). The verb says what to do to the resource:

```text
GET    /users       → read the list of users
GET    /users/1     → read one user
POST   /users       → create a new user
PUT    /users/1     → update user 1
DELETE /users/1     → remove user 1
```

### Status codes — how the response says "it worked" or "it failed"

| Code | Meaning |
|---|---|
| `200` | OK — request succeeded |
| `201` | Created — a new resource was created |
| `400` | Bad Request — invalid request |
| `401` | Unauthorized — missing credentials |
| `403` | Forbidden — no access |
| `404` | Not Found — resource does not exist |
| `500` | Server Error — something broke on the server |

The client should check `status === 200` before treating `responseText` as data, and show or log an error otherwise.

---

## 3. How QML makes the request (the short version)

Pure QML has a built-in JavaScript-style **`XMLHttpRequest`** object. No extra QML import is required and no C++ wrapper is needed for this chapter's example.

```qml
function fetchData(url, callback) {
    var xhr = new XMLHttpRequest()

    xhr.onreadystatechange = function() {
        if (xhr.readyState === XMLHttpRequest.DONE) {
            if (xhr.status === 200)
                callback(xhr.responseText, xhr.status)
            else
                callback(null, xhr.status)
        }
    }

    xhr.open("GET", url) // prepare method + URL
    xhr.send()           // send; returns immediately
}
```

The request is **asynchronous**: `send()` returns before the server answers. The response arrives later in `onreadystatechange`, which is why the result is delivered through a **callback** function.

```text
xhr = new XMLHttpRequest()
        │
        ▼
xhr.open("GET", url) ──► readyState 1 (OPENED)
        │
        ▼
xhr.send()            ──► readyState 2 (HEADERS_RECEIVED)
                      ──► readyState 3 (LOADING)
                      ──► readyState 4 (DONE)  ← check xhr.status
                                  │
                     ┌────────────┴─────────────┐
                  status 200                 other status
                     │                          │
            callback(responseText)       callback(null, status)
                     │
              JSON.parse(response)
                     │
           data.users.forEach(...)
                     │
          listModelId.append({...})
                     │
              ListView refreshes
```

### What the two examples build on

```text
01.HTTP_REST_and_JSON
  hard-coded JSON text ──► JSON.parse() ──► ListModel.append() ──► ListView + delegate
  (no network — proves the data side first)

02.REST_API_with_XMLHttpRequest
  Button click ──► XMLHttpRequest GET dummyjson.com/users ──► responseText
               ──► JSON.parse() ──► ListModel.append() ──► ListView + delegate
  (same UI bridge, now fed by a real HTTP response)
```

---

## 4. What the examples look like

### Topic 01 — local JSON → model → view

The first example shows the response text, parses it with `JSON.parse()`, loops over `data.users`, calls `addUserToModel(firstName, lastName)`, and lets the `ListView` display the appended rows. No network is involved, so a failure here is definitely a JSON/model problem — not a network problem.

### Topic 02 — real REST API call

The second example adapts the reference workflow into a complete runnable project:

- `fetchData(url, callback)` — generic HTTP GET helper, reusable for any endpoint;
- `fetchUsers()` — clears the model, calls `fetchData("https://dummyjson.com/users", ...)`, parses JSON, and checks `data.users`;
- `addUserToModel(firstName, lastName)` — appends `{ "userdata": firstName + " " + lastName }` to a `ListModel`;
- `ListView` + delegate — renders one card per row, updating automatically when the model changes;
- loading/status labels — show progress and HTTP/JSON/network errors instead of failing silently.

---

## 5. How the examples are built

```text
14.Network/
├── README.md
├── 01.HTTP_REST_and_JSON/
│   ├── README.md
│   └── example/
│       ├── CMakeLists.txt       # Qt Quick + QuickControls2 + QuickLayouts
│       ├── main.cpp             # loads module JsonParsingExample
│       └── Main.qml            # sample JSON + JSON.parse + ListModel + ListView
└── 02.REST_API_with_XMLHttpRequest/
    ├── README.md
    └── example/
        ├── CMakeLists.txt       # Qt Quick + QuickControls2 + QuickLayouts
        ├── main.cpp             # loads module RestUsersExample
        └── Main.qml            # XMLHttpRequest + JSON.parse + ListModel + ListView
```

Neither CMake project links `Qt6::Network`: the pure-QML `XMLHttpRequest` object comes from the QML/JavaScript runtime, while the UI uses Qt Quick Controls and Layouts. Only the HTTP request itself needs internet access at runtime.

### Build and run an example

From the repo root:

```bash
cmake -S 14.Network/02.REST_API_with_XMLHttpRequest/example \
      -B /tmp/build-rest-users \
      -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build /tmp/build-rest-users
/tmp/build-rest-users/appRestUsersExample
```

To try the local JSON example, use `01.HTTP_REST_and_JSON/example` and run `appJsonParsingExample`.

> **Tip:** the REST example needs internet access to reach `https://dummyjson.com/users`. If the request fails, the status line shows `HTTP <code>` or `Network error: no response ...`; check the endpoint in a browser with `curl https://dummyjson.com/users` to separate network problems from app problems.

---

## 6. Pure-QML `XMLHttpRequest` vs C++ `QNetworkAccessManager`

The reference lesson uses **`XMLHttpRequest` in QML** because it is the shortest path from a button to a JSON list. In production Qt apps, networking is often placed in the C++ backend instead:

| | Pure-QML `XMLHttpRequest` | C++ `QNetworkAccessManager` |
|---|---|---|
| Where the code lives | `Main.qml` functions | C++ `QObject` (exposed with `QML_ELEMENT`, `Q_PROPERTY`, signals) |
| Setup cost | Minimal — one object, `open()`, `send()` | More boilerplate, but structured and testable |
| Request/response API | Browser-style `XMLHttpRequest` | `QNetworkAccessManager`, `QNetworkRequest`, `QNetworkReply`, `QJsonDocument` |
| Best for | Small demos, prototypes, simple single requests | Larger apps, caching, auth headers, retries, cancellation, shared backend logic |
| Chapter | Topics 01–02 here | Follow-up backend work; `Qt6::Network` + `QJsonDocument` |

Minimal C++ direction (not built in this chapter's examples):

```cpp
// CMake: find_package(Qt6 REQUIRED COMPONENTS Network ...) + link Qt6::Network
auto *manager = new QNetworkAccessManager(this);
QNetworkRequest request{QUrl("https://dummyjson.com/users")};

connect(manager, &QNetworkAccessManager::finished, this,
        [this](QNetworkReply *reply) {
            if (reply->error() == QNetworkReply::NoError) {
                const QJsonObject root =
                    QJsonDocument::fromJson(reply->readAll()).object();
                // root.value("users").toArray() → convert to QVariantList for QML
            }
            reply->deleteLater();
        });

manager->get(request);
```

The concepts from topic 01 (HTTP methods, JSON, REST paths, status codes) apply identically in both approaches — only the object that sends the request changes.

---

## 7. HTTP API integration walkthrough

This section collects the session 4 notes that connect the API concepts to the QML example.

### 7.1 API as a contract

An **API (Application Programming Interface)** is a **contract** that describes how one software component can request data or actions from another. It defines:

- the available operations (endpoints),
- the required parameters,
- the returned data format.

A normal function declaration is also an API — a **local API**:

```cpp
int add(int a, int b);
```

A **web API** is the same idea over **network communication**:

```text
GET /users
```

Both define:
```text
input → behavior → output
```

An API is a **logical interface**, not necessarily a physical component: it only describes how two systems communicate. Think of it like a **restaurant menu** — the customer orders from the menu, the kitchen prepares the food, and the menu is the contract between them. For this chapter, `https://dummyjson.com/users` is the menu/endpoint that returns user data; documentation for it is at `https://dummyjson.com/docs/users`.

### 7.2 The three QML helper functions

The example app is built from three functions:

| Function | Job |
|---|---|
| `fetchData(url, callback)` | Generic transport: create `XMLHttpRequest`, call `open("GET", url)`, call `send()`, and invoke the callback when the request finishes |
| `fetchUsers()` | API-specific logic: clear the model, call `fetchData("https://dummyjson.com/users", ...)`, parse the JSON, loop over `data.users`, and call `addUserToModel()` |
| `addUserToModel(firstName, lastName)` | Model update: `listModelId.append({ "userdata": firstName + " " + lastName })` |

### 7.3 Request lifecycle Q&A

**Why does `onreadystatechange` run multiple times?**

The request passes through several states. A typical sequence is:

```text
readyState = 1  (OPENED)
readyState = 2  (HEADERS_RECEIVED)
readyState = 3  (LOADING)   ← may fire more than once
readyState = 4  (DONE)      ← full response is available
```

The handler runs each time the state changes; only state `4` (`XMLHttpRequest.DONE`) carries the completed response.

**Is the handler called four times?**

Usually around four times, but the exact number can vary (state `3` may fire more than once). Only the final `DONE` call is important.

**When does the request start?**

When `xhr.send()` is called — `xhr.open()` only prepares the method and URL.

**When does the callback execute?**

When the request is complete **and** successful:

```text
readyState === XMLHttpRequest.DONE
and
status === 200
```

Otherwise the callback receives `null` and the status code so the UI can show an error.

### 7.4 End-to-end execution flow

```text
User clicks button
        ↓
fetchUsers()
        ↓
listModelId.clear()
        ↓
fetchData(url, callback)
        ↓
XMLHttpRequest.open + send
        ↓
HTTP GET https://dummyjson.com/users
        ↓
Server responds
        ↓
readyState changes: 1 → 2 → 3 → 4 (DONE)
        ↓
status === 200
        ↓
callback(xhr.responseText, 200)
        ↓
JSON.parse(responseText)
        ↓
data.users.forEach(...)
        ↓
addUserToModel(firstName, lastName)
        ↓
ListModel.append({ "userdata": "First Last" })
        ↓
ListView updates automatically
```

### 7.5 What this pipeline teaches

- **HTTP** — the protocol that carries the request and response.
- **API** — the contract describing endpoints, inputs and output format.
- **REST** — HTTP methods + resource URLs returning JSON.
- **JSON parsing** — `JSON.parse()` turns text into JavaScript objects.
- **Asynchronous networking** — the result arrives in a callback, not immediately after `send()`.
- **QML `ListModel`** — the bridge from parsed data to the `ListView` UI.

The same architecture is used in Qt apps, mobile apps, web apps, embedded dashboards and cloud-connected systems. For a real-world Qt example in this repo, see the [Weather App](../Projects/Weather_App/README.md), which uses the same `XMLHttpRequest` → `JSON.parse()` → `ListModel` → `ListView` pipeline with Open-Meteo.

---

## 8. Common mistakes across all topics

- ❌ **Treating the response as an object before parsing.** `xhr.responseText` is a `string`; call `JSON.parse(responseText)` first, inside `try/catch` for malformed JSON.
- ❌ **Using the result immediately after `send()`.** The request is async; work in the callback / `onreadystatechange`.
- ❌ **Checking only `readyState`.** `readyState === DONE` only means the request finished — also check `xhr.status === 200`.
- ❌ **Forgetting `open()` before `send()`.** `send()` without `open()` throws / sends nothing.
- ❌ **Assuming the API shape.** Check `data.users` exists and is an array before looping; log or display unexpected responses.
- ❌ **Forgetting `listModelId.clear()`.** Repeated fetches append duplicates unless the old rows are cleared first.
- ❌ **Accessing model roles the wrong way.** In a `ListModel` delegate, the appended key `userdata` is the role name: `text: userdata` (or a `required property string userdata` in a bound delegate).
- ❌ **Using `POST`/`PUT` with no body or headers.** Those methods need a request body (usually JSON) and `Content-Type: application/json`; this example is a `GET`, so it needs neither.
- ❌ **Blaming QML for network errors.** Test the endpoint with `curl` first; status `0` usually means no connection/DNS/TLS, while `404` means the URL path is wrong.

---

## 9. Key takeaways

- **Frontend asks, backend answers.** The frontend displays and collects input; the backend owns data; the bridge is an API over HTTP.
- **JSON is text, not an object yet.** Objects use `{}`, arrays use `[]`; `JSON.parse()` turns text into JavaScript values, and `JSON.stringify()` does the reverse.
- **HTTP has verbs and status codes.** `GET` reads, `POST` creates, `PUT` updates, `DELETE` removes; check `200` and handle non-200 / status `0`.
- **REST addresses resources with URLs.** `/users` is a resource; the method says what to do with it.
- **`XMLHttpRequest` is asynchronous.** `open()` + `send()`, then react in `onreadystatechange` when `readyState` is `XMLHttpRequest.DONE`.
- **Wrap the request in a generic callback helper.** `fetchData(url, callback)` stays reusable; `fetchUsers()` holds endpoint-specific logic; `addUserToModel()` handles model updates.
- **`ListModel` is the bridge to UI.** `clear()` old rows, `append()` new objects, and `ListView` + delegate update automatically via bindings.
- **The same knowledge transfers to C++.** `QNetworkAccessManager` + `QJsonDocument` replace `XMLHttpRequest` + `JSON.parse()` when networking belongs in the backend.

---

## 10. References

- **GitHub:** [anaskhamees/Qt6_QML — 14.Network](https://github.com/anaskhamees/Qt6_QML/tree/main/14.Network) — frontend/backend, API, JSON, HTTP, REST notes and the accompanying QML example.
- Qt documentation:
  - [XMLHttpRequest — QML](https://doc.qt.io/qt-6/qml-qtqml-xmlhttprequest.html)
  - [JSON — QML](https://doc.qt.io/qt-6/qml-qtqml-json.html)
  - [Network Programming with Qt](https://doc.qt.io/qt-6/network-programming.html)
  - [QNetworkAccessManager](https://doc.qt.io/qt-6/qnetworkaccessmanager.html)
  - [JSON Support in Qt](https://doc.qt.io/qt-6/json.html)
- Related chapters: [02 — Frontend and Backend](../02.Frontend_Backend/README.md) · [08 — Positioners, Layouts and Model/View](../08.Positioners_Layouts_ModelView/README.md) · [09 — Qt Quick Controls](../09.QuickControls/README.md) · [12 — QML Code Organization](../12.QML_Code_Organization/README.md) · [13 — QML and C++ Communication](../13.QML_CPP_Communication/README.md) · [15 — D-Bus and System Services](../15.DBus/README.md)

---

**Next chapter:** [15 — D-Bus and System Services](../15.DBus/README.md)
