pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// ============================================================================
// Weather App — a pure-QML REST API example.
//
// Network flow (two asynchronous XMLHttpRequest calls):
//   1. GET https://geocoding-api.open-meteo.com/v1/search?name=<city>
//      -> latitude / longitude / country
//   2. GET https://api.open-meteo.com/v1/forecast?latitude=..&longitude=..
//      -> current weather + 5-day daily forecast
//
// No API key is needed for Open-Meteo. The app uses XMLHttpRequest from the
// QML/JS runtime, so the C++ side only starts the engine.
// ============================================================================

Window {
    id: window

    width: 1040
    height: 780
    minimumWidth: 860
    minimumHeight: 660
    visible: true
    title: qsTr("Weather App")
    color: "#0b1220"

    // ------------------------------------------------------------------------
    // State
    // ------------------------------------------------------------------------
    property bool loading: false
    property bool hasWeather: false
    property string errorMessage: ""
    property int lastStatusCode: 0
    property string statusText: "Loading weather for Cairo..."
    property string unit: "C"                  // "C" or "F"
    property int requestSerial: 0
    property string lastQuery: "Cairo"

    property string cityName: ""
    property string placeDetail: ""
    property string localTime: ""
    property real temperatureC: 0
    property real feelsLikeC: 0
    property int humidity: 0
    property real windKmh: 0
    property int weatherCode: 0
    property string weatherIcon: "🌤️"
    property string weatherLabel: "—"

    // ------------------------------------------------------------------------
    // 5-day forecast model (filled from data.daily)
    // ------------------------------------------------------------------------
    ListModel {
        id: forecastModel
    }

    // ------------------------------------------------------------------------
    // Helpers
    // ------------------------------------------------------------------------
    function weatherInfo(code) {
        if (code === 0) return { icon: "☀️", label: "Clear sky" }
        if (code === 1) return { icon: "🌤️", label: "Mainly clear" }
        if (code === 2) return { icon: "⛅", label: "Partly cloudy" }
        if (code === 3) return { icon: "☁️", label: "Overcast" }
        if (code === 45 || code === 48) return { icon: "🌫️", label: "Fog" }
        if (code >= 51 && code <= 57) return { icon: "🌦️", label: "Drizzle" }
        if (code >= 61 && code <= 67) return { icon: "🌧️", label: "Rain" }
        if (code >= 71 && code <= 77) return { icon: "🌨️", label: "Snow" }
        if (code >= 80 && code <= 82) return { icon: "🌦️", label: "Rain showers" }
        if (code >= 85 && code <= 86) return { icon: "❄️", label: "Snow showers" }
        if (code >= 95) return { icon: "⛈️", label: "Thunderstorm" }
        return { icon: "🌤️", label: "Unknown" }
    }

    function formatTemp(celsius) {
        if (unit === "F")
            return Math.round(celsius * 9 / 5 + 32) + "°F"
        return Math.round(celsius) + "°C"
    }

    function dayName(isoDate) {
        var names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        var parts = isoDate.split("-")
        if (parts.length !== 3)
            return isoDate
        var date = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]))
        return names[date.getDay()]
    }

    function fail(message, statusCode) {
        loading = false
        lastStatusCode = statusCode || 0
        errorMessage = message
        statusText = message
    }

    // ------------------------------------------------------------------------
    // Step 1: geocoding search, then Step 2: weather forecast
    // ------------------------------------------------------------------------
    function searchCity(city) {
        var query = city.trim()
        if (query.length === 0)
            return

        lastQuery = query
        requestSerial += 1
        var serial = requestSerial
        loading = true
        errorMessage = ""
        lastStatusCode = 0
        statusText = "Searching for “" + query + "” ..."

        var geoUrl = "https://geocoding-api.open-meteo.com/v1/search?name="
                     + encodeURIComponent(query)
                     + "&count=1&language=en&format=json"

        var geoRequest = new XMLHttpRequest()
        geoRequest.onreadystatechange = function() {
            if (geoRequest.readyState !== XMLHttpRequest.DONE)
                return
            if (serial !== requestSerial)
                return                        // a newer search superseded this one

            if (geoRequest.status !== 200) {
                fail(geoRequest.status === 0
                     ? "Network error — check your internet connection."
                     : "Geocoding request failed (HTTP " + geoRequest.status + ").",
                     geoRequest.status)
                return
            }

            try {
                var geoData = JSON.parse(geoRequest.responseText)
                if (!geoData.results || geoData.results.length === 0) {
                    fail("City “" + query + "” was not found.", 200)
                    return
                }
                var place = geoData.results[0]
                cityName = place.name
                placeDetail = [place.admin1, place.country].filter(function(part) {
                    return !!part
                }).join(", ")
                statusText = "Fetching forecast for " + cityName + " ..."
                fetchForecast(place.latitude, place.longitude, serial)
            } catch (error) {
                fail("Could not parse geocoding response: " + error, 200)
            }
        }

        geoRequest.open("GET", geoUrl)
        geoRequest.send()
    }

    function fetchForecast(latitude, longitude, serial) {
        var forecastUrl = "https://api.open-meteo.com/v1/forecast"
                        + "?latitude=" + latitude
                        + "&longitude=" + longitude
                        + "&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m"
                        + "&daily=weather_code,temperature_2m_max,temperature_2m_min"
                        + "&timezone=auto&forecast_days=5"

        var request = new XMLHttpRequest()
        request.onreadystatechange = function() {
            if (request.readyState !== XMLHttpRequest.DONE)
                return
            if (serial !== window.requestSerial)
                return

            if (request.status !== 200) {
                fail(request.status === 0
                     ? "Network error while loading the forecast."
                     : "Forecast request failed (HTTP " + request.status + ").",
                     request.status)
                return
            }

            try {
                var data = JSON.parse(request.responseText)
                if (!data.current || !data.daily) {
                    fail("Unexpected forecast response from the API.", 200)
                    return
                }

                temperatureC = data.current.temperature_2m
                feelsLikeC = data.current.apparent_temperature
                humidity = data.current.relative_humidity_2m
                windKmh = data.current.wind_speed_10m
                weatherCode = data.current.weather_code
                var info = weatherInfo(weatherCode)
                weatherIcon = info.icon
                weatherLabel = info.label
                localTime = String(data.current.time || "").replace("T", " ")

                forecastModel.clear()
                var days = data.daily.time || []
                for (var i = 0; i < days.length; ++i) {
                    var dayInfo = weatherInfo(data.daily.weather_code[i])
                    forecastModel.append({
                        "dayLabel": dayName(days[i]),
                        "dateLabel": days[i],
                        "icon": dayInfo.icon,
                        "description": dayInfo.label,
                        "maxC": data.daily.temperature_2m_max[i],
                        "minC": data.daily.temperature_2m_min[i]
                    })
                }

                hasWeather = true
                loading = false
                lastStatusCode = request.status
                statusText = "Updated live from Open-Meteo · HTTP " + request.status
                console.log("Weather loaded:", cityName, temperatureC + "°C",
                            weatherLabel, "·", forecastModel.count, "forecast days")
            } catch (error) {
                fail("Could not parse forecast response: " + error, 200)
            }
        }

        request.open("GET", forecastUrl)
        request.send()
    }

    function retry() {
        searchCity(lastQuery)
    }

    function toggleUnit() {
        unit = unit === "C" ? "F" : "C"
    }

    Component.onCompleted: searchCity("Cairo")

    // ------------------------------------------------------------------------
    // UI
    // ------------------------------------------------------------------------
    Rectangle {
        anchors.fill: parent

        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0b1220" }
            GradientStop { position: 0.5; color: "#10213b" }
            GradientStop { position: 1.0; color: "#0b1220" }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 16

            // Header -----------------------------------------------------------
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    Layout.preferredWidth: 56
                    Layout.preferredHeight: 56
                    radius: 16
                    color: "#2563eb"

                    Text {
                        anchors.centerIn: parent
                        text: "⛅"
                        font.pixelSize: 30
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Label {
                        Layout.fillWidth: true
                        text: "Weather"
                        color: "#ffffff"
                        font.pixelSize: 26
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Live conditions and 5-day forecast · Open-Meteo REST API via XMLHttpRequest"
                        color: "#94a3b8"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                }

                Button {
                    text: window.unit === "C" ? "°C → °F" : "°F → °C"
                    onClicked: window.toggleUnit()
                }
            }

            // Search card ------------------------------------------------------
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 98
                radius: 16
                color: "#152238"
                border.color: "#2b4265"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        TextField {
                            id: cityInput
                            Layout.fillWidth: true
                            Layout.preferredHeight: 40
                            placeholderText: "Search a city, e.g. Cairo, London, Tokyo..."
                            placeholderTextColor: "#64748b"
                            color: "#f8fafc"
                            font.pixelSize: 14
                            selectByMouse: true
                            text: "Cairo"
                            background: Rectangle {
                                radius: 10
                                color: "#0b1220"
                                border.color: cityInput.activeFocus ? "#3b82f6" : "#2b4265"
                                border.width: 1
                            }
                            onAccepted: window.searchCity(text)
                        }

                        Button {
                            Layout.preferredWidth: 110
                            Layout.preferredHeight: 40
                            text: window.loading ? "Loading..." : "Search"
                            enabled: !window.loading && cityInput.text.trim().length > 0
                            onClicked: window.searchCity(cityInput.text)
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Label {
                            text: "Try:"
                            color: "#64748b"
                            font.pixelSize: 11
                        }

                        Repeater {
                            model: ["Alexandria", "London", "Tokyo", "New York", "Dubai"]

                            delegate: Rectangle {
                                id: cityChip
                                required property string modelData

                                Layout.preferredWidth: chipLabel.implicitWidth + 20
                                Layout.preferredHeight: 24
                                radius: 12
                                color: chipMouse.containsMouse ? "#2563eb" : "#1e3a5f"

                                Behavior on color {
                                    ColorAnimation { duration: 120 }
                                }

                                Label {
                                    id: chipLabel
                                    anchors.centerIn: parent
                                    text: cityChip.modelData
                                    color: "#cbd5e1"
                                    font.pixelSize: 11
                                }

                                MouseArea {
                                    id: chipMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        cityInput.text = cityChip.modelData
                                        window.searchCity(cityChip.modelData)
                                    }
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }
                    }
                }
            }

            // Status row -------------------------------------------------------
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                BusyIndicator {
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 24
                    running: window.loading
                    visible: window.loading
                }

                Label {
                    Layout.fillWidth: true
                    text: window.statusText
                    color: window.errorMessage.length > 0 ? "#fca5a5"
                         : window.hasWeather ? "#86efac"
                         : "#94a3b8"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Button {
                    visible: window.errorMessage.length > 0 && !window.loading
                    text: "Retry"
                    onClicked: window.retry()
                }
            }

            // Error card -------------------------------------------------------
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: window.errorMessage.length > 0 && !window.loading
                radius: 16
                color: "#3b1d24"
                border.color: "#7f1d1d"
                border.width: 1

                ColumnLayout {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 80, 460)
                    spacing: 10

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "⚠️"
                        font.pixelSize: 48
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Could not load weather"
                        color: "#fecaca"
                        font.pixelSize: 20
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                    }

                    Label {
                        Layout.fillWidth: true
                        text: window.errorMessage
                        color: "#fca5a5"
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                    }

                    Button {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Try again"
                        onClicked: window.retry()
                    }
                }
            }

            // Weather content --------------------------------------------------
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: window.hasWeather && !window.loading
                spacing: 16

                // Current conditions card
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 250
                    radius: 20
                    color: "#16263f"
                    border.color: "#2b4265"
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 24
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Label {
                                    text: window.cityName
                                    color: "#ffffff"
                                    font.pixelSize: 28
                                    font.bold: true
                                }

                                Label {
                                    text: window.placeDetail
                                    color: "#94a3b8"
                                    font.pixelSize: 13
                                }

                                Label {
                                    text: "Local time: " + window.localTime
                                    color: "#64748b"
                                    font.pixelSize: 11
                                }
                            }

                            Label {
                                text: window.weatherIcon
                                font.pixelSize: 64
                            }

                            Label {
                                text: window.formatTemp(window.temperatureC)
                                color: "#ffffff"
                                font.pixelSize: 52
                                font.bold: true
                            }
                        }

                        Label {
                            text: window.weatherLabel
                            color: "#bae6fd"
                            font.pixelSize: 17
                            font.bold: true
                        }

                        Item { Layout.fillHeight: true }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            Repeater {
                                model: [
                                    { "icon": "🌡️", "name": "Feels like" },
                                    { "icon": "💧", "name": "Humidity" },
                                    { "icon": "💨", "name": "Wind" }
                                ]

                                delegate: Rectangle {
                                    id: metricCard
                                    required property var modelData

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 72
                                    radius: 12
                                    color: "#0f1c31"

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 2

                                        Label {
                                            text: metricCard.modelData.icon + " " + metricCard.modelData.name
                                            color: "#94a3b8"
                                            font.pixelSize: 11
                                        }

                                        Label {
                                            text: metricCard.modelData.name === "Feels like"
                                                  ? window.formatTemp(window.feelsLikeC)
                                                  : metricCard.modelData.name === "Humidity"
                                                    ? window.humidity + "%"
                                                    : Math.round(window.windKmh) + " km/h"
                                            color: "#f8fafc"
                                            font.pixelSize: 18
                                            font.bold: true
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // 5-day forecast row
                Label {
                    text: "5-day forecast"
                    color: "#cbd5e1"
                    font.pixelSize: 14
                    font.bold: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Repeater {
                        model: forecastModel

                        delegate: Rectangle {
                            id: forecastCard
                            required property string dayLabel
                            required property string dateLabel
                            required property string icon
                            required property string description
                            required property real maxC
                            required property real minC

                            Layout.fillWidth: true
                            Layout.preferredHeight: 168
                            radius: 16
                            color: "#16263f"
                            border.color: "#2b4265"
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 4

                                Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: forecastCard.dayLabel
                                    color: "#ffffff"
                                    font.pixelSize: 14
                                    font.bold: true
                                }

                                Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: forecastCard.dateLabel
                                    color: "#64748b"
                                    font.pixelSize: 10
                                }

                                Label {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: forecastCard.icon
                                    font.pixelSize: 34
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: forecastCard.description
                                    color: "#94a3b8"
                                    font.pixelSize: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                }

                                Item { Layout.fillHeight: true }

                                RowLayout {
                                    Layout.alignment: Qt.AlignHCenter
                                    spacing: 8

                                    Label {
                                        text: window.formatTemp(forecastCard.maxC)
                                        color: "#f8fafc"
                                        font.pixelSize: 13
                                        font.bold: true
                                    }

                                    Label {
                                        text: window.formatTemp(forecastCard.minC)
                                        color: "#64748b"
                                        font.pixelSize: 12
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true; visible: window.loading || !window.hasWeather }

            // Footer -----------------------------------------------------------
            Label {
                Layout.fillWidth: true
                text: "Data: Open-Meteo (geocoding-api.open-meteo.com + api.open-meteo.com) · no API key required"
                color: "#475569"
                font.pixelSize: 11
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
