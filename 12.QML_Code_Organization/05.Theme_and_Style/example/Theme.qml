// ============================================================================
// 12.QML_Code_Organization / 05.Theme_and_Style / example / Theme.qml
// ----------------------------------------------------------------------------
// The THEME singleton: every design token used by the application in one file.
//
// `pragma Singleton` + `QtObject` means there is exactly ONE instance of this
// file, available by name (`Theme.bg`, `Theme.accent`, ...) from any QML file
// without instantiating anything.
//
// Why a singleton instead of scattered literals?
//   - one place to change the palette, spacing scale and corner radii
//   - no copy-pasted color strings across screens and components
//   - components read semantic names (Theme.surface, Theme.textPrimary)
//     instead of hard-coded hex values
//
// CMake note: because this file is a singleton, CMakeLists.txt contains
//   set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
// BEFORE qt_add_qml_module(...). For `qml Main.qml` previews the small qmldir
// file in this folder declares `singleton Theme 1.0 Theme.qml`.
// ============================================================================

pragma Singleton

// QtQuick: provides the QtObject type and basic QML value types.
import QtQuick

// Root object of the singleton: it has no visual appearance, only properties.
QtObject {
    // ------------------------------------------------------------------------
    // COLOR TOKENS — semantic names, not "blue1"/"blue2"
    // ------------------------------------------------------------------------
    readonly property color bg: "#12141c"            // window background
    readonly property color surface: "#171a24"       // panels / header
    readonly property color surfaceRaised: "#1c1f2b" // cards on top of panels
    readonly property color border: "#2f3547"        // subtle dividers and outlines

    readonly property color textPrimary: "#ffffff"   // headings and values
    readonly property color textSecondary: "#9aa5ce" // body text
    readonly property color textMuted: "#7c86a8"     // hints and captions

    readonly property color accent: "#7aa2f7"        // primary interactive color
    readonly property color accentHover: "#93b4fa"   // hover state
    readonly property color accentPressed: "#5d85e0" // pressed state
    readonly property color success: "#5fd39a"       // positive state

    // ------------------------------------------------------------------------
    // SPACING SCALE — use these instead of arbitrary numbers in margins
    // ------------------------------------------------------------------------
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 16
    readonly property int spacingLarge: 24

    // ------------------------------------------------------------------------
    // CORNER RADII
    // ------------------------------------------------------------------------
    readonly property int radiusSmall: 8
    readonly property int radiusMedium: 14

    // ------------------------------------------------------------------------
    // TYPOGRAPHY
    // ------------------------------------------------------------------------
    readonly property int fontSmall: 12
    readonly property int fontMedium: 14
    readonly property int fontLarge: 22
}
