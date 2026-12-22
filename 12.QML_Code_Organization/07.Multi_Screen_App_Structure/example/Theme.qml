// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure / example / Theme.qml
// ----------------------------------------------------------------------------
// The THEME singleton: every color, spacing, radius and font size used by the
// multi-screen Audio Player example lives in this one file.
//
// `pragma Singleton` + QtObject => one shared instance, read as `Theme.bg`,
// `Theme.accent`, ... from screens and components without creating anything.
//
// CMake note: CMakeLists.txt has
//   set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
// BEFORE qt_add_qml_module(...). For `qml Main.qml` previews the local qmldir
// registers `singleton Theme 1.0 Theme.qml`.
// ============================================================================

pragma Singleton

// QtQuick: provides QtObject.
import QtQuick

QtObject {
    // ------------------------------------------------------------------------
    // COLORS — semantic names, shared by all 3 screens and every component
    // ------------------------------------------------------------------------
    readonly property color bg: "#12141c"             // window / screen background
    readonly property color surface: "#171a24"        // header / footer / panels
    readonly property color surfaceRaised: "#1c1f2b"  // cards on top of panels
    readonly property color surfaceHover: "#232838"   // hovered interactive surface
    readonly property color artworkBg: "#0d0f15"      // player artwork backdrop
    readonly property color border: "#2f3547"         // dividers and outlines
    readonly property color textPrimary: "#ffffff"    // titles and values
    readonly property color textSecondary: "#9aa5ce"  // supporting text
    readonly property color textMuted: "#7c86a8"      // captions and hints
    readonly property color accent: "#7aa2f7"         // primary action color
    readonly property color accentHover: "#93b4fa"    // hovered primary action
    readonly property color accentPressed: "#5d85e0"  // pressed primary action
    readonly property color accentAlt: "#e79ac4"      // secondary highlight
    readonly property color success: "#5fd39a"        // playing / ready status
    readonly property color danger: "#f7768e"         // error / stop highlight

    // ------------------------------------------------------------------------
    // SPACING SCALE
    // ------------------------------------------------------------------------
    readonly property int spacingTiny: 4
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 16
    readonly property int spacingLarge: 24
    readonly property int spacingXLarge: 32

    // ------------------------------------------------------------------------
    // CORNER RADII
    // ------------------------------------------------------------------------
    readonly property int radiusSmall: 8
    readonly property int radiusMedium: 14
    readonly property int radiusLarge: 22

    // ------------------------------------------------------------------------
    // TYPOGRAPHY (pixel sizes)
    // ------------------------------------------------------------------------
    readonly property int fontTiny: 11
    readonly property int fontSmall: 12
    readonly property int fontMedium: 14
    readonly property int fontLarge: 20
    readonly property int fontTitle: 28
    readonly property int fontHero: 34
}
