# Weather App

> **Project type:** Pure-QML Qt 6 Quick app that consumes a live REST API over HTTPS with `XMLHttpRequest`.
>
> **Goal:** apply the network lesson end-to-end — geocode a city, request current weather + a 5-day forecast, parse JSON, and render loading, success and error states.

This project is part of [Projects](../README.md).

---

## Screenshot

![Weather App current conditions and five-day forecast](screenshots/weather-app.png)

*Live Open-Meteo data for Cairo: current conditions, detail metrics and five forecast cards.*

## Overview

Weather App uses the free [Open-Meteo](https://open-meteo.com/) APIs (no API key required) and two asynchronous `XMLHttpRequest` calls:

1. **Geocoding** — search a city name and get latitude/longitude, country and region.
2. **Forecast** — fetch current conditions and a 5-day daily forecast for those coordinates.

The UI shows the current temperature, weather icon/description, feels-like temperature, humidity, wind speed, local time and five forecast cards. A unit toggle switches the display between Celsius and Fahrenheit locally (the API always returns Celsius).

```text
Search city ──► GET geocoding-api.open-meteo.com/v1/search?name=...
                        │
                        ▼  latitude / longitude / country
                GET api.open-meteo.com/v1/forecast?latitude=...&longitude=...
                        │
                        ▼  current + daily JSON
                JSON.parse() ──► UI state + forecast ListModel
```

---

## Features

- **City search** with a text field and a quick-chip row (Alexandria, London, Tokyo, New York, Dubai).
- **Default city** — Cairo loads automatically on startup.
- **Live current conditions:** temperature, feels-like temperature, humidity, wind, WMO weather code mapped to emoji + description, and local observation time.
- **5-day forecast** rendered from `daily.time`, `daily.weather_code`, `daily.temperature_2m_max` and `daily.temperature_2m_min`.
- **Loading state** with a `BusyIndicator` and progress status text.
- **Error handling** for network failures, non-200 HTTP responses, invalid JSON and unknown city names, with **Retry / Try again** buttons.
- **°C ↔ °F unit toggle** computed in QML; data stays in Celsius internally.
- **Request de-duplication guard** (`requestSerial`) ignores stale callbacks when the user starts a new search while an earlier request is still in flight.
- **No C++ networking code:** `XMLHttpRequest` and `JSON.parse()` come from the QML/JS runtime.

---

## Project structure

```text
Weather_App/
├── CMakeLists.txt   # appWeatherApp executable + QML module URI WeatherApp
├── main.cpp         # QGuiApplication + QQmlApplicationEngine launcher
├── Main.qml         # UI, XHR requests, JSON parsing, weather-code mapping, forecast model
└── README.md
```

---

## API details

### 1. Geocoding

```text
GET https://geocoding-api.open-meteo.com/v1/search?name=Cairo&count=1&language=en&format=json
```

The app reads `results[0]`:

| Field | Use |
|---|---|
| `name` | City display name |
| `latitude`, `longitude` | Passed to the forecast endpoint |
| `admin1`, `country` | Subtitle (“Cairo Governorate, Egypt”) |

An empty `results` array shows **“City … was not found.”** instead of making a second request.

### 2. Forecast

```text
GET https://api.open-meteo.com/v1/forecast
    ?latitude=...&longitude=...
    &current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m
    &daily=weather_code,temperature_2m_max,temperature_2m_min
    &timezone=auto&forecast_days=5
```

Response paths consumed:

| Path | Meaning |
|---|---|
| `current.temperature_2m` | Current temperature (°C) |
| `current.apparent_temperature` | Feels-like temperature (°C) |
| `current.relative_humidity_2m` | Humidity (%) |
| `current.wind_speed_10m` | Wind speed (km/h) |
| `current.weather_code` | WMO weather code |
| `current.time` | Local observation time |
| `daily.time[]` | Forecast dates |
| `daily.weather_code[]` | Daily WMO codes |
| `daily.temperature_2m_max[]`, `daily.temperature_2m_min[]` | Daily highs/lows |

Weather codes are mapped by `weatherInfo(code)` to an emoji and label (clear, cloudy, fog, drizzle, rain, snow, showers, thunderstorm).

---

## How the QML code is organised

| Section in `Main.qml` | Responsibility |
|---|---|
| State properties | Loading flag, error text, HTTP status, selected unit, place, current values |
| `forecastModel` (`ListModel`) | Five forecast rows consumed by the `Repeater` |
| `weatherInfo()`, `formatTemp()`, `dayName()` | Pure helper functions |
| `searchCity(city)` | Validates input, sends geocoding XHR, parses result |
| `fetchForecast(lat, lon, serial)` | Sends forecast XHR, parses JSON, fills state and model |
| `fail(message, code)` | Central error state transition |
| UI | Header, search card, status row, error card, current conditions card, forecast row |

### Example request pattern

```qml
var request = new XMLHttpRequest()
request.onreadystatechange = function() {
    if (request.readyState !== XMLHttpRequest.DONE)
        return
    if (request.status !== 200) {
        fail("Forecast request failed (HTTP " + request.status + ").", request.status)
        return
    }
    var data = JSON.parse(request.responseText)
    // ... update UI state and forecastModel
}
request.open("GET", forecastUrl)
request.send()
```

---

## Build and run

### Requirements

- Qt 6.5 or newer (`qt_standard_project_setup(REQUIRES 6.5)`)
- CMake 3.16+
- Qt modules: `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts`
- A C++17 compiler
- **Internet access** to `geocoding-api.open-meteo.com` and `api.open-meteo.com` (HTTPS / port 443)

No extra Qt Network CMake component is required because the app uses QML's built-in `XMLHttpRequest`.

### Command line (Linux / Ninja)

```bash
cmake -S Projects/Weather_App -B /tmp/build-weather \
      -G Ninja -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build /tmp/build-weather
/tmp/build-weather/appWeatherApp
```

Or open `Projects/Weather_App/CMakeLists.txt` in Qt Creator and run `appWeatherApp`.

### Using the app

1. Wait for Cairo's weather to load on startup, or type another city and press **Search** (or click a quick chip).
2. Click the **°C → °F** button to switch units; all current and forecast values update.
3. If a request fails (offline, API outage, misspelled city), read the error card and click **Retry**.

### Command-line API smoke test

```bash
curl 'https://geocoding-api.open-meteo.com/v1/search?name=Cairo&count=1&language=en&format=json'
curl 'https://api.open-meteo.com/v1/forecast?latitude=30.06&longitude=31.25&current=temperature_2m,weather_code&timezone=auto'
```

---

## Notes and limitations

- **Open-Meteo availability:** the app depends on a third-party public API and internet connectivity; it has no offline cache.
- **No location detection:** the city must be typed or picked from the quick chips; the device's GPS/IP location is not used.
- **Only two endpoints are used:** geocoding + current/daily forecast. Hourly forecast, air quality and weather alerts are not shown.
- **Local unit toggle:** values are converted in QML; the API requests stay metric (`°C`, `km/h`).
- **Unknown/missing weather code:** falls back to a generic 🌤️ / “Unknown” label.
- **No request cancellation:** stale responses are ignored with `requestSerial` rather than calling `xhr.abort()`; a slow first request still completes in the background.

---

## Related chapters

- [14 — Network and REST](../../14.Network/README.md) — HTTP, REST, JSON and `XMLHttpRequest`
- [14 / 01 — HTTP, REST and JSON](../../14.Network/01.HTTP_REST_and_JSON/README.md) — JSON parsing into `ListModel`
- [14 / 02 — REST API with XMLHttpRequest](../../14.Network/02.REST_API_with_XMLHttpRequest/README.md) — async request/callback pattern
- [11 — Resizing and Responsive Layouts](../../11.Resizing_and_Responsive_Layouts/README.md) — window minimums and layouts
- [Study — HTTP, API and QML integration](../../Study/session4/HTTP_API.md) — session walkthrough of HTTP → JSON → `ListModel` → `ListView`

---

**Parent:** [Projects](../README.md)
