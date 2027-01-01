# Understanding API, REST API, HTTP, and QML API Integration

> **Where this fits:** study note for the network part, [14 — Network and REST](../../14.Network/README.md). The same request → JSON → `ListModel` → `ListView` pipeline powers the [Weather App](../../Projects/Weather_App/README.md).

## 1. Introduction

Modern applications often need to **communicate with servers to fetch or send data**.
This communication is usually done using:

* **HTTP protocol**
* **APIs**
* **REST APIs**

In the example project, we created a **Qt/QML application that fetches user data from an online API** and displays it in the UI.

This README explains:

* What **HTTP** is
* What **API** means
* What **REST API** is
* How **QML calls an API**
* How the **example code works**
* Answers to common questions that arise when learning APIs

---

# 2. What is HTTP?

**HTTP (HyperText Transfer Protocol)** is a communication protocol used to transfer data between:

```
Client  →  Server
```

Example clients:

* Web browsers
* Mobile apps
* Qt applications
* Embedded dashboards

Example servers:

* Web servers
* Cloud services
* Backend applications

Example request:

```
Client → GET https://dummyjson.com/users
```

Server response:

```
HTTP/1.1 200 OK
Content-Type: application/json
```

And then the server sends the **data**.

---

## HTTP Request Methods

Common HTTP methods:

| Method | Purpose       |
| ------ | ------------- |
| GET    | Retrieve data |
| POST   | Send data     |
| PUT    | Update data   |
| DELETE | Remove data   |

Example:

```
GET /users
```

means:

```
Give me the list of users
```

---

# 3. What is an API?

API stands for:

```
Application Programming Interface
```

An **API is a contract that defines how one software component communicates with another**.

It describes:

* Available operations (EndPoints) >> it is part of the api
* Required parameters
* Returned data format

Example:

```
GET https://dummyjson.com/users
```

This endpoint is an **API** that returns user data.

---

## Simple API Example (Function API)

In programming, APIs exist even in function calls.

Example in C++:

```
int add(int a, int b);
```

This is an API because it defines:

```
function name
arguments
return type
```

---

## API Analogy

Think of an API like a **restaurant menu**.

Customer (client):

```
I want a pizza
```

Kitchen (server):

```
prepares the pizza
```

The **menu = API contract**

---

# 4. What is a REST API?

REST stands for:

```
Representational State Transfer
```

A **REST API is an API that uses HTTP requests to access resources**.

Example REST endpoints:

```
GET /users
GET /users/1
POST /users
DELETE /users/1
```

REST APIs usually return data in:

```
JSON format
```

Example response:

```json
{
  "users": [
    {
      "id": 1,
      "firstName": "Emily",
      "lastName": "Johnson"
    }
  ]
}
```

---

## REST API Characteristics

REST APIs follow several rules:

1. Use HTTP protocol
2. Use standard HTTP methods
3. Use URLs to represent resources
4. Usually return JSON

Example resource:

```
https://dummyjson.com/users
```

---

# 5. Question: What is an API?

Answer:

An API is a **contract that describes how a client can request data or services from another system**.

It defines:

* endpoints
* request format
* response format

---

# 6. Question: Is an API like a function call?

Yes.

A function call is a **local API**.

Example:

```
int result = add(2,3);
```

A web API is similar but uses **network communication**.

Example:

```
GET /users
```

Both define:

```
input
output
behavior
```

---

# 7. Question: Is API just a virtual concept?

Yes.

An API is a **logical interface**, not necessarily a physical component.

It simply describes:

```
how two software systems communicate
```

---

# 8. Example QML Application Using an API

In the example project we built a **QML application that fetches users from an API**.

API used:

```
https://dummyjson.com/users
```

---

# 9. Code Overview

The application contains three main functions:

```
fetchData()
fetchUsers()
addUserToModel()
```

---

# 10. Function: fetchData()

This function sends an **HTTP request**.

```javascript
function fetchData(url, callback) {
    var xhr = new XMLHttpRequest()
```

`XMLHttpRequest` is used to communicate with servers.

---

## Handling Request State

```javascript
xhr.onreadystatechange = function() {
```

This function runs whenever the **request state changes**.

---

### readyState values

| State | Meaning                 |
| ----- | ----------------------- |
| 0     | Request not initialized |
| 1     | Connection opened       |
| 2     | Headers received        |
| 3     | Response loading        |
| 4     | Request finished        |

---

### Important Condition

```
if (xhr.readyState === XMLHttpRequest.DONE)
```

This means:

```
readyState == 4
```

Only at this stage the **full response is available**.

---

## Status Code Checking

```
if (xhr.status === 200)
```

This verifies the request succeeded.

Common HTTP codes:

| Code | Meaning          |
| ---- | ---------------- |
| 200  | Success          |
| 201  | Resource created |
| 400  | Bad request      |
| 401  | Unauthorized     |
| 403  | Forbidden        |
| 404  | Not found        |
| 500  | Server error     |

---

## Sending the Request

```
xhr.open("GET", url)
xhr.send()
```

This sends the HTTP request.

---

# 11. Function: fetchUsers()

This function calls the API.

```
fetchData("https://dummyjson.com/users", function(response)
```

When the response arrives, the **callback function executes**.

---

## Parsing JSON

The server response arrives as **text**.

Example:

```
"{ "users":[...] }"
```

To convert it into a JavaScript object:

```
var data = JSON.parse(response)
```

Now we can access:

```
data.users
```

---

# 12. Loop Through Users

```
data.users.forEach(function(user)
```

This loops through every user in the array.

Example user:

```
{
 id:1,
 firstName:"Emily",
 lastName:"Johnson"
}
```

---

# 13. Add Users to the UI Model

Each user is added to the `ListModel`.

```
addUserToModel(user.firstName, user.lastName)
```

---

# 14. Function: addUserToModel()

```
listModelId.append({
 "userdata": firstName + " " + lastName
})
```

This adds the user to the **QML ListModel**.

Example stored data:

```
Emily Johnson
Michael Williams
Sophia Brown
```

---

# 15. UI Update

In QML:

```
ListModel → ListView
```

When the model changes:

```
UI updates automatically
```

This is part of Qt's **reactive UI system**.

---

# 16. Application Execution Flow

The full execution flow is:

```
User clicks button
        ↓
fetchUsers()
        ↓
fetchData()
        ↓
HTTP request sent
        ↓
Server responds
        ↓
readyState changes multiple times
        ↓
readyState = DONE
        ↓
JSON response received
        ↓
JSON parsed
        ↓
Users added to ListModel
        ↓
ListView updates automatically
```

---

# 17. Question: Why does onreadystatechange run multiple times?

The request progresses through several states.

Typical sequence:

```
readyState = 1
readyState = 2
readyState = 3
readyState = 3
readyState = 4
```

The function runs **each time the state changes**.

Only when:

```
readyState = 4
```

the response is complete.

---

# 18. Question: Is the function called 4 times?

Yes.

Usually about **4 times**.

But the **final call (state 4)** is the important one.

---

# 19. Question: When does the request start?

When we call:

```
xhr.send()
```

---

# 20. Question: When does the callback execute?

The callback executes only when:

```
readyState == DONE
and
status == 200
```

Meaning:

```
request finished successfully
```

---

# 21. What You Built

This example demonstrates a full **API data pipeline**.

```
HTTP Request
      ↓
REST API
      ↓
JSON Response
      ↓
JSON Parsing
      ↓
Model Update
      ↓
UI Update
```

This architecture is used in:

* Qt applications
* Mobile apps
* Web apps
* Embedded dashboards
* Cloud-connected systems

---

# 22. Key Concepts Learned

From this project you learned:

* HTTP protocol
* API concept
* REST APIs
* JSON parsing
* Asynchronous networking
* QML ListModel usage
* API → UI data flow

---

# 23. Example API Used

Public test API:

```
https://dummyjson.com/users
```

Documentation:

```
https://dummyjson.com/docs/users
```

---


