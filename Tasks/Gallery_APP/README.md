# Gallery App - QML Project

A modern, visually appealing Gallery application built with **Qt Quick/QML**. This project demonstrates various QML concepts including navigation, animations, multimedia integration, and responsive UI design.

## 📋 Table of Contents

- [Features](#features)
- [Project Structure](#project-structure)
- [Screens Overview](#screens-overview)
- [Technical Implementation Details](#technical-implementation-details)
- [Getting Started](#getting-started)
- [Dependencies](#dependencies)
- [UI Design System](#ui-design-system)
- [Contributors](#contributors)

---

## ✨ Features

- **Stack-based Navigation** - Seamless transitions between screens using `StackView`
- **Animated Splash Screen** - With background music and loading indicator
- **Dynamic Home Screen** - Real-time clock, date, and temperature display
- **Interactive Gallery** - Horizontal scrolling list with hover effects and detail popups
- **Auto-Scroll Feature** - Automatic gallery scrolling with background music
- **Modern UI Design** - Gradient backgrounds, rounded corners, and smooth animations
- **Multimedia Support** - Audio playback integration using Qt Multimedia

---

## 📁 Project Structure

```
GalleryApp/
├── main.qml              # Main window with StackView navigation
├── Splash.qml            # Splash screen with audio and loading animation
├── HomeScreen.qml        # Home screen with info cards and navigation buttons
├── Gallery.qml           # Gallery screen with horizontal ListView
├── About.qml             # About/Info screen
├── images/               # Image resources
│   ├── egypt.png
│   └── 110/              # Gallery images
└── sounds/               # Audio resources
    ├── splash_audio.mp3
    └── gallery.mp3
```

---

## 📱 Screens Overview

### 1. Main Window (`main.qml`)
The main application window that hosts a `StackView` for managing navigation between different screens. The initial screen is set to the Splash screen.

### 2. Splash Screen (`Splash.qml`)
- Displays app logo and name with a gradient background
- Plays background music on load using `MediaPlayer` and `AudioOutput`
- Shows a `BusyIndicator` for loading feedback
- Automatically navigates to HomeScreen after 5 seconds using `Timer`
- Music stops automatically before navigation

### 3. Home Screen (`HomeScreen.qml`)
**Three main sections:**

1. **Top Section - Info Cards (Row Layout)**
   - **Date Card (📅)** - Shows current date (`dd MMM yyyy` format) and day of week (`dddd` format)
   - **Time Card (🕐)** - Real-time clock updated every second via `Timer` with `interval: 1000`
   - **Temperature Card (🌡️)** - Simulated system temperature (25-40°C range) with dynamic color coding:
     - Green (`#22c55e`) when temp ≤ 30°C
     - Red (`#ef4444`) when temp > 30°C
   - Each card has semi-transparent background (`#20ffffff`) with subtle border (`#40ffffff`)

2. **Center Section - App Branding (Column Layout)**
   - App logo in a blue rounded rectangle (`#3b82f6`, radius: 25)
   - App name with large bold text (42px)
   - Tagline "Explore • Discover • Share"

3. **Bottom Section - Navigation Buttons (Row Layout)**
   - **Gallery Button** - Blue theme (`#3b82f6`) with hover color animation
   - **About Button** - Green theme (`#10b981`) with hover color animation
   - Both buttons feature:
     - `MouseArea` with `hoverEnabled: true`
     - `cursorShape: Qt.PointingHandCursor` for better UX
     - `Behavior on color` with `ColorAnimation { duration: 200 }`

### 4. Gallery Screen (`Gallery.qml`)
**Key Components:**

1. **Header (BigRectangle_HEADER)**
   - Back button with hover effect (transparent → blue on hover)
   - Title with emoji "🖼️ Gallery"
   - Item count badge showing `productModel.count + " items"`

2. **Scroll Hint Arrows (BigRectangle - Left/Right)**
   - **Left Arrow**: Visible when `galleryList.contentX > 0` (hidden content on left)
   - **Right Arrow**: Visible when `galleryList.contentX < (galleryList.contentWidth - galleryList.width)` (hidden content on right)
   - Both positioned at `z: 10` to stay above other elements
   - Click scrolls list by 200 pixels in respective direction
   - Uses `Math.max` and `Math.min` to prevent scrolling beyond bounds

3. **Horizontal ListView (BigRectangle_HORIZONTAL LIST VIEW)**
   - `orientation: ListView.Horizontal` for left-right scrolling
   - `flickDeceleration: 1500` - Controls how fast scrolling slows down
   - `maximumFlickVelocity: 2500` - Maximum scroll speed
   - `clip: true` - Hides items outside visible area for performance
   - Each item takes 60% of visible width to show hint of next item

4. **Delegate Items (Each Gallery Card)**
   - **Image Container**: 80% of card height with loading placeholder
   - **Loading Animation**: Sequential opacity animation (0.5 ↔ 1.0) while `Image.Loading`
   - **Availability Badge**: Green/red circle at top-right corner
   - **Product Name**: 7% of card height font size for proportional scaling
   - **Hover Effects**:
     - Scale: `1.0 → 1.03` (3% zoom)
     - Border: `#40ffffff → #3b82f6` with width `1 → 2`

5. **Scroll Indicator (BigRectangle_HORIZONTAL SCROLL INDICATOR)**
   - Background track with semi-transparent color
   - Thumb width calculated as: `parent.width * (galleryList.width / galleryList.contentWidth)`
   - Thumb position (x) calculated based on scroll ratio
   - Smooth movement with `Behavior on x { NumberAnimation { duration: 100 } }`

6. **Swipe Hint Text**
   - Shows "← Swipe to explore →" for 3 seconds
   - Fades out with opacity animation (`duration: 500`)

7. **Detail Popup**
   - Modal popup with enter/exit animations (opacity + scale)
   - Close button with hover effect (transparent → red)
   - Product image, name, divider, and availability badge
   - Background overlay (`#80000000`) when popup is visible

8. **Auto-Scroll Feature (BigRectangle_Auto)**
   - Toggle button to start/stop automatic scrolling
   - Timer scrolls by `galleryList.width * 0.7` every 2600ms
   - Plays background music when active
   - Button icon changes: ▶ (play) ↔ ⏸ (pause)

---

## 🔧 Technical Implementation Details

### Navigation System
```qml
// Push new screen onto stack
stackView.push(Qt.createComponent("Gallery.qml"))

// Pop current screen (go back)
stackView.pop()

// Replace current screen (used in splash → home transition)
stackView.replace(Qt.createComponent("HomeScreen.qml"))
```

### Timer Usage
| Timer | Interval | Purpose |
|-------|----------|---------|
| Time Update | 1000ms | Update clock display every second |
| Temperature Update | 3000ms | Simulate temperature changes |
| Splash Navigation | 5000ms | Auto-navigate to home screen |
| Auto-Scroll | 2600ms | Scroll gallery automatically |
| Swipe Hint | 3000ms | Hide hint text after delay |

### ListView Scroll Properties Explained
```qml
// contentX → current horizontal scroll position
// contentWidth → total width of all content/items
// width → visible width of the ListView

// Check if can scroll left:
visible: galleryList.contentX > 0

// Check if can scroll right:
visible: galleryList.contentX < (galleryList.contentWidth - galleryList.width)
```

### Z-Index Layering
- Scroll arrows: `z: 10` (always visible above gallery items)
- Default items: `z: 0`
- Higher z values appear in front of lower values

### Animation Behaviors
```qml
// Color transitions
Behavior on color {
    ColorAnimation { duration: 200 }
}

// Scale transitions
Behavior on scale {
    NumberAnimation { duration: 150 }
}

// Visibility fade
Behavior on visible {
    NumberAnimation { duration: 200 }
}

// Position smoothing
Behavior on x {
    NumberAnimation { duration: 100 }
}
```

### Audio Integration
```qml
MediaPlayer {
    id: splashMusic
    source: "qrc:/sounds/splash_audio.mp3"
    audioOutput: audioOutput
}

AudioOutput {
    id: audioOutput
    volume: 0.8    // Range: 0.0 to 1.0
}

// Control playback
splashMusic.play()
splashMusic.stop()
```

---

## 🚀 Getting Started

### Prerequisites
- Qt 6.5 or higher
- Qt Quick and Qt Multimedia modules

### Building the Project

1. Clone the repository:
```bash
git clone https://github.com/yourusername/gallery-app.git
cd gallery-app
```

2. Open the project in Qt Creator or build via command line:
```bash
qmake GalleryApp.pro
make
```

3. Run the application:
```bash
./GalleryApp
```

---

## 📦 Dependencies

- `QtQuick`
- `QtQuick.Controls`
- `QtQuick.Layouts`
- `QtMultimedia 6.5`

---

## 🎨 UI Design System

### Color Palette
| Color | Hex Code | Usage |
|-------|----------|-------|
| Primary Blue | `#3b82f6` | Buttons, highlights, borders |
| Success Green | `#22c55e` | Available status, About button |
| Error Red | `#ef4444` | Unavailable status, close buttons |
| Text Primary | `#ffffff` | Main text |
| Text Secondary | `#94a3b8` | Subtitles, descriptions |
| Text Muted | `#64748b` | Hints, less important text |
| Background Transparent | `#20ffffff` | Card backgrounds |
| Border Light | `#40ffffff` | Card borders |
| Overlay | `#80000000` | Popup background overlay |

### Gradient Backgrounds
```qml
// Dark purple gradient (used in most screens)
gradient: Gradient {
    GradientStop { position: 0.0; color: "#0f0c29" }
    GradientStop { position: 0.5; color: "#302b63" }
    GradientStop { position: 1.0; color: "#24243e" }
}

// Alternative gradient (splash screen)
gradient: Gradient {
    GradientStop { position: 0.0; color: "#1a1a2e" }
    GradientStop { position: 0.5; color: "#16213e" }
    GradientStop { position: 1.0; color: "#0f3460" }
}
```

### Typography Scale
| Element | Size | Weight |
|---------|------|--------|
| App Title | 42px | Bold |
| Section Headers | 40px | Bold |
| Card Titles | 7% of card height | Bold |
| Body Text | 14-16px | Normal |
| Captions | 10-12px | Normal |
| Icons (Emoji) | 20-50px | - |

### Spacing System
| Element | Value |
|---------|-------|
| Page margins | 20px |
| Card padding | 15px |
| Item spacing | 12-20px |
| Button margins | 40-50px from edges |

### Border Radius Scale
| Element | Radius |
|---------|--------|
| Large cards | 25px |
| Medium cards | 20px |
| Buttons | 15-25px |
| Badges | 12-17px |
| Indicators | 3px |

### Animation Durations
| Type | Duration |
|------|----------|
| Fast (hover effects) | 150ms |
| Normal (color changes) | 200ms |
| Slow (fade effects) | 500ms |

---

## 👥 Contributors

- Mohamed Gamal
- Mostafa Mahgoub
- Yousef Elkashef
- Abd El-Fatah
- Aboelyazed
- Ayman
- Ehab
- Mostafa Hesham
- Youhana
- Seif

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- Qt Framework documentation
- Modern UI/UX design principles
- The Qt Community for support and resources
