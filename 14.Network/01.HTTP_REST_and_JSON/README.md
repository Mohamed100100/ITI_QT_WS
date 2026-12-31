# 01 — HTTP, REST and JSON

> **Goal:** learn the vocabulary and data formats behind every network request — frontend vs backend, APIs, JSON objects and arrays, HTTP requests and responses, REST resources, and status codes — and see how a response is parsed into a `ListModel` that drives a `ListView`.

**The one-sentence version:**

> A Qt Quick app is the frontend, an API on a server is the backend, HTTP carries the request and response between them, JSON is the text inside the response, and in QML `JSON.parse()` turns that text into JavaScript values that `ListModel` and `ListView` can display.

This topic is the first topic of [chapter 14 — Network and REST](../README.md).

---

## Summary

Networking starts with a simple division of responsibility: the **frontend** shows UI and sends requests; the **backend** stores and processes data and returns responses through an **API**. Most web APIs are **REST**-style APIs reached over **HTTP** with methods like `GET` and `POST`, and most return **JSON** text made of objects `{}` and arrays `[]`. On the QML side the data path is always the same: receive text → `JSON.parse()` → read fields such as `data.users[i].firstName` → `ListModel.append()` → `ListView` delegate updates automatically. This topic covers those fundamentals; its local example parses a sample response with no network involved, so the data bridge is clear before adding `XMLHttpRequest` in topic 02.

```text
Frontend (QML) ── HTTP request ──► REST API (backend) ──► database
       ▲                                                       │
       └──────────── HTTP response (JSON text) ◄──────────────┘
                              │
                    JSON.parse() → ListModel → ListView
```

![Diagram of HTTP, REST and JSON: an HTTP GET request to dummyjson.com/users and a 200 OK JSON response, then responseText is parsed with JSON.parse() into a JavaScript object, appended to a ListModel, and displayed as ListView rows.](images/json-to-listview.png)

---

## Table of contents

1. [Frontend, backend and the API bridge](#1-frontend-backend-and-the-api-bridge)
2. [JSON: objects and arrays](#2-json-objects-and-arrays)
3. [HTTP: request and response](#3-http-request-and-response)
4. [HTTP methods and REST basics](#4-http-methods-and-rest-basics)
5. [Status codes and errors](#5-status-codes-and-errors)
6. [The QML data bridge: JSON.parse → ListModel → ListView](#6-the-qml-data-bridge-jsonparse--listmodel--listview)
7. [Example in this folder](#7-example-in-this-folder)
8. [Line by line](#8-line-by-line)
9. [Common mistakes](#9-common-mistakes)
10. [Exercise](#10-exercise)
11. [Quick Q&A](#11-quick-qa)

---

## 1. Frontend, backend and the API bridge

### Frontend — what the user sees

The **frontend** is the part of the software the user sees and interacts with. It is responsible for:

- displaying the UI,
- handling user input (clicks, typing, navigation),
- sending requests for data to the backend.

In a Qt Quick app, `Window`, `Button`, `Text`, `ListView` and `TextInput` are frontend building blocks.

### Backend — where the data lives

The **backend** is the server side of the application. It is responsible for:

- storing data,
- processing requests,
- sending responses back to the frontend.

A backend usually has three pieces:

| Component | Purpose |
|---|---|
| **Server** | Runs the application logic; receives requests and builds responses |
| **Database** | Stores the actual information (users, products, posts, orders) |
| **API** | The public interface that lets apps access the data |

Example data stored on the backend:

```json
{
  "users": [
    { "name": "Emily" },
    { "name": "Michael" }
  ]
}
```

### The bridge and the flow

The bridge between frontend and backend is usually **API communication over HTTP**: the app sends a request, the server processes it, and the server returns data — usually JSON.

```text
User
  │
  ▼
Frontend (Qt Quick app)
  │  HTTP request
  ▼
API (server)
  │
  ▼
Database
  │
  ▼
API response (JSON)
  │
  ▼
Frontend UI displays the data
```

### What an API is

**API** = *Application Programming Interface*: a service on the internet that allows programs to request data. Your application can ask an API for users, weather, products, news, maps, and more.

```
https://dummyjson.com/users
```

Semantics: "give me the data about users." The server replies with data in a known format (here, JSON).

**Why not read the database directly?** The database belongs to the backend; exposing it to the client would be unsafe and unmaintainable. The API is the controlled door with a stable URL, data format, and error rules.

---

## 2. JSON: objects and arrays

**JSON** = *JavaScript Object Notation*: a text format used to send data between programs. It is not a QML element and not a C++ type — it is a string with a strict grammar.

### A JSON object `{}` — one item

An object is a set of `"key": value` pairs:

```json
{
  "firstName": "Emily",
  "lastName": "Johnson",
  "age": 29
}
```

| Key | Value |
|---|---|
| `firstName` | `"Emily"` |
| `lastName` | `"Johnson"` |
| `age` | `29` |

### A JSON array `[]` — a list of items

An array is an ordered list. It can contain objects, strings, numbers, or other arrays:

```json
[
  { "name": "Emily" },
  { "name": "Michael" },
  { "name": "Sophia" }
]
```

### A real API response — object wrapping an array

The users endpoint (`https://dummyjson.com/users`) returns one top-level object with a `users` array plus metadata:

```json
{
  "users": [
    { "id": 1, "firstName": "Emily", "lastName": "Johnson", "age": 28 },
    { "id": 2, "firstName": "Michael", "lastName": "Williams", "age": 34 },
    { "id": 3, "firstName": "Sophia", "lastName": "Brown", "age": 31 }
  ],
  "total": 30,
  "skip": 0,
  "limit": 30
}
```

### Converting between text and JavaScript values

Inside QML's JavaScript environment:

```qml
// Text -> JavaScript object / array
var data = JSON.parse(responseText)

data.total                 // 30
data.users.length          // number of users in this response
data.users[0].firstName    // "Emily"
data.users[0].lastName     // "Johnson"

// JavaScript value -> JSON text (used for request bodies)
var body = JSON.stringify({ firstName: "Emily", lastName: "Johnson" })
```

`JSON.parse()` **throws** on invalid JSON, so production code wraps it in `try/catch` (as the example and topic 02 do). Always validate the shape too: `data.users && data.users.length > 0` before looping.

### JSON vs JavaScript object literal

| JSON text | JavaScript object literal |
|---|---|
| Keys must be **double-quoted strings** | Keys can be identifiers: `{ firstName: "Emily" }` |
| Values: object, array, string, number, `true`, `false`, `null` | Values can also be functions, `undefined`, expressions, ... |
| Cannot contain comments or trailing commas | Same syntax in JS allows comments (outside strict JSON) |
| Parsed with `JSON.parse(text)` | Created directly by the JS engine |

When you write `{ "userdata": "Emily Johnson" }` inside `listModelId.append(...)`, you are writing a JavaScript object literal; when you receive `'{"users":[...]}'` from a server, you are holding JSON text that must be parsed first.

---

## 3. HTTP: request and response

**HTTP** = *Hypertext Transfer Protocol*: the language computers use to communicate over the internet. It is a **protocol** — a set of rules for sending and receiving messages between a **client** (your app) and a **server** (the backend).

Think of it like **mail**: your app writes a message (request) to a server, and the server sends back a reply (response). HTTP transmits data such as HTML, JSON, images, and files.

### The request

When your app asks the server for data it sends an **HTTP request**:

```text
GET https://dummyjson.com/users
```

- `GET` → the method (ask to read data)
- `https://dummyjson.com/users` → the URL / resource

A request can contain:

| Part | Purpose | Example |
|---|---|---|
| Method | What to do | `GET`, `POST`, `PUT`, `DELETE` |
| URL | Which resource | `https://dummyjson.com/users` |
| Headers | Metadata | `Accept: application/json`, `Content-Type: application/json` |
| Body | Data sent to server (optional) | `{"firstName":"Emily","lastName":"Johnson"}` |

### The response

The server replies with an **HTTP response** containing:

| Part | Purpose | Example |
|---|---|---|
| Status code | Did the request work? | `200 OK`, `404 Not Found` |
| Headers | Metadata about the response | `Content-Type: application/json` |
| Body | The actual data | JSON text with a `users` array |

Example response represented as text:

```text
Status: 200 OK
Content-Type: application/json

{
  "users": [
    { "firstName": "Emily", "lastName": "Johnson" },
    { "firstName": "Michael", "lastName": "Williams" }
  ]
}
```

Examples of request intent:

- `GET https://dummyjson.com/users` → fetch all users
- `POST https://dummyjson.com/users` → add a new user
- `PUT https://dummyjson.com/users/1` → replace/update user 1
- `DELETE https://dummyjson.com/users/1` → remove user 1

The response body usually arrives as a **string** (`responseText`), not as a ready-made object — that is why `JSON.parse()` exists.

---

## 4. HTTP methods and REST basics

| Method | Purpose | Typical effect |
|---|---|---|
| `GET` | Retrieve data | Read-only; no request body in this chapter |
| `POST` | Send / create new data | Creates a resource; body carries the new data |
| `PUT` | Update existing data | Replaces/updates a resource; body carries the new representation |
| `DELETE` | Remove data | Deletes a resource |

### What is REST?

**REST** = *Representational State Transfer*: a **design style for web APIs** that lets the frontend communicate with the backend using **resources** addressed by URLs.

Example resources:

```text
/users
/products
/posts
/orders
```

Requesting:

```text
GET https://dummyjson.com/users
```

means: "Give me the list of users."

The same base URL plus different paths/methods maps to a different operation:

```text
GET    https://dummyjson.com/users      → read users
POST   https://dummyjson.com/users      → create a user
GET    https://dummyjson.com/products   → read products
DELETE https://dummyjson.com/posts/1    → delete post 1
```

### REST API communication flow

```text
User clicks button
        ↓
Qt Quick app sends HTTP request
        ↓
REST API server receives request
        ↓
Server processes request
        ↓
Server returns JSON response
        ↓
Qt app displays data
```

### Example REST API response from `dummyjson.com/users`

Request:

```text
GET https://dummyjson.com/users
```

Response (JSON):

```json
{
  "users": [
    { "id": 1, "firstName": "Emily", "lastName": "Johnson" },
    { "id": 2, "firstName": "Michael", "lastName": "Williams" }
  ]
}
```

**REST is not a protocol itself** — it is a design style layered on HTTP. The protocol details (method, status, headers, body) come from HTTP; REST is the convention for naming resources with URLs and using the right verb for the operation.

---

## 5. Status codes and errors

Always inspect the status code before parsing the body. A `200` with a `users` array is success; a `404` usually returns an error body, not user data.

| Code | Meaning | What the app should do |
|---|---|---|
| `200` | OK — request succeeded | Parse `responseText` and update the UI |
| `201` | Created — new resource created | Confirm creation, optionally read the returned object |
| `400` | Bad Request — invalid request | Check parameters/body being sent |
| `401` | Unauthorized — missing credentials | Ask for login/token |
| `403` | Forbidden — no access | Show "permission denied" |
| `404` | Not Found — resource does not exist | Check the URL path |
| `500` | Server Error — server broke | Show "server error" / retry later |

Two more practical cases:

- **Status `0`** — no HTTP response at all: no connection, DNS failure, TLS issue, offline network, or a blocked request. In QML `xhr.status` can be `0` when the request fails before reaching an HTTP server.
- **Malformed JSON on a `200`** — the server said OK but the body is not valid JSON; `JSON.parse()` throws and should be caught.

The source lesson's example checks `xhr.status === 200` and passes `null` to the callback otherwise. Topic 02's example preserves the status code so the UI can display `HTTP 404` or `Network error` accurately.

---

## 6. The QML data bridge: JSON.parse → ListModel → ListView

This is the heart of both examples in this chapter:

```text
response / sample text (string)
        │
        ▼
JSON.parse(text) ──► JavaScript object { users: [ { firstName, lastName, ... }, ... ] }
        │
        ▼
data.users.forEach(function(user) { ... })
        │
        ▼
addUserToModel(user.firstName, user.lastName)
        │
        ▼
listModelId.append({ "userdata": firstName + " " + lastName })
        │
        ▼
ListView automatically renders one delegate per row
```

### The model

```qml
ListModel {
    id: listModelId
}
```

- starts empty;
- is filled dynamically after parsing;
- each appended object's keys become **roles**: `listModelId.append({ "userdata": "Emily Johnson" })` gives every row a `userdata` role.

### The view and delegate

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

        Text {
            text: userdata // reads the role from the ListModel row
        }
    }
}
```

- `ListView` creates one **delegate instance** per model row;
- inside the delegate, `userdata` refers to the role stored in that row;
- when `ListModel` changes (`clear()`, `append()`), `ListView` updates **automatically** — no manual refresh call.

### The QML side of the flow (from the source notes)

| Step | What happens |
|---|---|
| 1 | User presses the button / calls the parse or fetch function |
| 2 | The response text (sample or from `XMLHttpRequest`) is available |
| 3 | `JSON.parse(response)` converts it to a JavaScript object |
| 4 | Loop through `data.users` and extract `firstName` / `lastName` |
| 5 | `listModelId.append({ "userdata": ... })` adds one row per user |
| 6 | `ListView` displays each row using its delegate |

Topic 02 replaces the hard-coded sample with a real HTTP request; the model/view half stays the same.

---

## 7. Example in this folder

This topic's runnable example is **`JsonParsingExample`**. It contains a sample JSON response, parses it with `JSON.parse()`, appends the four users to a `ListModel`, and displays them in a `ListView`. It makes **no network request**, so you can verify the data bridge independently of network availability.

### Project structure

```text
01.HTTP_REST_and_JSON/
├── README.md
└── example/
    ├── CMakeLists.txt   # links Quick, QuickControls2, QuickLayouts
    ├── main.cpp         # starts the engine, loads JsonParsingExample / Main
    └── Main.qml        # sampleResponse + parseSample() + ListModel + ListView
```

### Build and run

```bash
cmake -S 14.Network/01.HTTP_REST_and_JSON/example \
      -B /tmp/build-http-rest-json \
      -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build /tmp/build-http-rest-json
/tmp/build-http-rest-json/appJsonParsingExample
```

Then press **Parse sample JSON**. The status line reports how many objects were parsed, the row counter shows `Rows: 4`, and four user cards appear in the list.

### What you should see

- Top card: the raw JSON response text (one long string) before parsing.
- Button **Parse sample JSON**: runs `parseSample()`.
- Status label: `Parsed 4 objects from data.users (total field: 4).`
- Row counter: `Rows: 4`.
- List card: `#1 Emily Johnson`, `#2 Michael Williams`, `#3 Sophia Brown`, `#4 James Davis`.

Pressing the button again clears the model first, so the row count stays `4` rather than growing to `8`.

---

## 8. Line by line

### The sample response string

```qml
readonly property string sampleResponse: '{"users":[' +
    '{"id":1,"firstName":"Emily","lastName":"Johnson","age":28},' +
    '{"id":2,"firstName":"Michael","lastName":"Williams","age":34},' +
    '{"id":3,"firstName":"Sophia","lastName":"Brown","age":31},' +
    '{"id":4,"firstName":"James","lastName":"Davis","age":29}' +
    '],"total":4,"skip":0,"limit":4}'
```

This is a single JavaScript string containing valid JSON — the same shape DummyJSON returns for `/users`. It is declared `readonly` because it is test data, not mutable UI state.

### The model

```qml
ListModel {
    id: listModelId
}
```

`ListModel` holds the parsed rows. Each row will be an object with one role: `userdata`.

### The helper that appends a row

```qml
function addUserToModel(firstName, lastName) {
    listModelId.append({
        "userdata": firstName + " " + lastName
    })
}
```

`append` adds one object to the model. The key `"userdata"` becomes the role name that the delegate reads. Combining first and last name here keeps the model simple (one display role), matching the original lesson.

### The parse function

```qml
function parseSample() {
    listModelId.clear()

    try {
        var data = JSON.parse(root.sampleResponse)

        if (data.users && data.users.length > 0) {
            data.users.forEach(function(user) {
                addUserToModel(user.firstName, user.lastName)
            })
            root.status = "Parsed " + data.users.length
                        + " objects from data.users (total field: " + data.total + ")."
        } else {
            root.status = "The response parsed, but data.users was empty or missing."
        }
    } catch (error) {
        root.status = "JSON syntax error: " + error
    }
}
```

- `clear()` removes rows from the previous parse (prevents duplicates on button re-click).
- `JSON.parse(...)` turns the JSON **text** into a JavaScript **object**; `data.users` is then a normal JS array.
- `data.users.forEach(...)` visits each user object; `user.firstName` and `user.lastName` use dot notation.
- `data.users && data.users.length > 0` validates the shape before iterating.
- `try/catch` catches syntax errors from `JSON.parse` and shows them in the status label instead of crashing the binding.

### The view binding

```qml
ListView {
    id: userListView
    model: listModelId
    delegate: delegateId
}
```

The `model:` binding connects the list to the `ListModel` id. When `parseSample()` changes the model, the view re-renders without any manual refresh.

### The delegate role

```qml
Rectangle {
    id: rowCard

    required property string userdata
    required property int index

    width: ListView.view ? ListView.view.width : 0
    height: textId.implicitHeight + 24

    Label { text: "#" + (rowCard.index + 1) }
    Label { id: textId; text: rowCard.userdata }
}
```

`required property string userdata` declares the model role the delegate expects; `required property int index` is the row's zero-based position (displayed as `#1`, `#2`, ...). With `pragma ComponentBehavior: Bound`, required properties keep delegate access type-safe and explicit; giving the delegate root an id (`rowCard`) lets child items qualify the access (`rowCard.userdata`, `rowCard.index`) and keeps `qmllint` clean.

---

## 9. Common mistakes

| Mistake | Symptom | Fix |
|---|---|---|
| Displaying `responseText` directly | UI shows raw `{"users":[...]}` text | Call `JSON.parse()` first |
| Wrapping `JSON.parse` outside try/catch | One malformed response stops the handler | `try { ... } catch (error) { ... }` |
| Skipping shape validation | `TypeError` on `data.users.forEach` | Check `data.users && data.users.length > 0` |
| Not clearing the model | Re-clicking doubles the list | `listModelId.clear()` before appending |
| Appending the whole user object | Delegate shows `[object Object]` or role mismatch | Append a flat object with the role(s) the delegate reads |
| Reading `model.userdata` instead of `userdata` | Role undefined in delegate | With a plain `ListModel`, role names are directly in delegate scope; use `userdata` (or `required property string userdata`) |
| Confusing JSON object with JSON array | `{}` is one item; `[]` is a list; API often wraps an array in an object | Check the actual response shape (`data.users` is the array here) |
| Assuming `200` always means valid data | Parse succeeds but fields missing | Validate keys and log the response shape |

---

## 10. Exercise

Using the topic 01 example:

1. Add a sixth user object to `sampleResponse` and confirm `Rows: 6` after parsing.
2. Change the delegate to also show `age` by adding an `age` field to `addUserToModel` and appending `"age": age` as another role; declare `required property int age` in the delegate and display it.
3. Break the JSON on purpose (remove a closing brace or a quote), press **Parse sample JSON**, and confirm the status label shows the syntax error instead of crashing.
4. Add a second function `parseSingleUser()` that parses a single JSON object `{"firstName":"Ada","lastName":"Lovelace"}` and appends one row.

---

## 11. Quick Q&A

**Q: Why parse JSON manually instead of reading properties directly from the response?**
Because HTTP delivers a text body. `JSON.parse()` turns that text into JavaScript objects/arrays with real keys; before parsing, the response is only a string.

**Q: Is `JSON.parse()` available in QML without any import?**
Yes. The JSON object is part of the QML/JavaScript environment (like `console` and `Math`), and `JSON.stringify()` is available too.

**Q: What is the difference between the backend API and the `ListModel`?**
The API lives on the server and owns the real data. `ListModel` is a local QML object that stores the subset of data currently loaded into the UI. The `ListView` reads the model; the model does not talk to the network itself.

**Q: What is the difference between HTTP and REST?**
HTTP is the communication protocol (request/response, methods, status codes). REST is a design style for organizing an API over HTTP around resource URLs such as `/users` and `/products`.

**Q: Do I need C++ or `Qt6::Network` for this chapter's example?**
No. `XMLHttpRequest` is available directly in QML for this pure-QML lesson. C++ `QNetworkAccessManager` is the alternative for production backends and is summarized in the [chapter overview](../README.md#6-pure-qml-xmlhttprequest-vs-c-qnetworkaccessmanager).

---

**Previous topic:** — (first topic of chapter 14)  
**Next topic:** [02 — REST API with XMLHttpRequest](../02.REST_API_with_XMLHttpRequest/README.md)
