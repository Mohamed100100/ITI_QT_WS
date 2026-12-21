// ============================================================================
// 12.QML_Code_Organization / 06.Refactoring_and_Shared_Components
// example / Main.qml
// ----------------------------------------------------------------------------
// Topic : refactoring and shared components.
// Goal  : show how repeated UI blocks become reusable components.
//
// The screen has two sections ("Today's picks" and "On sale"). Both sections
// reuse:
//   - components/SectionTitle.qml  → identical heading style everywhere
//   - components/ProductCard.qml   → identical card layout, badge and click API
//
// The screen keeps only the data and the small piece of state (`lastChoice`).
// Components receive data as properties and report clicks via signals.
// ============================================================================

// QtQuick: Window, Item, anchors.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Shared components from components/ (also needed for `qml Main.qml` previews).
import "components"

Window {
    id: root

    width: 960
    height: 680
    minimumWidth: 680
    minimumHeight: 540
    visible: true
    title: qsTr("12.06 — Refactoring and Shared Components")
    color: "#12141c"

    // ------------------------------------------------------------------------
    // Screen state: which product card was clicked last
    // ------------------------------------------------------------------------
    property string lastChoice: ""

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 18

        // ----------------------------------------------------------------
        // Page header (top margin simulated with a small spacer)
        // ----------------------------------------------------------------
        Item { Layout.preferredHeight: 2 }

        SectionTitle {
            Layout.fillWidth: true
            text: "Refactoring — shared components"
            subtitle: "Two sections, one SectionTitle and one ProductCard — no copy-pasted card blocks."
            accent: "#7aa2f7"
        }

        // ----------------------------------------------------------------
        // SECTION 1: Today's picks
        // ----------------------------------------------------------------
        SectionTitle {
            Layout.fillWidth: true
            text: "Today's picks"
            subtitle: "Repeated heading style comes from components/SectionTitle.qml"
            accent: "#5fd39a"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            ProductCard {
                Layout.fillWidth: true
                name: "Espresso Blend"
                price: "$12.50"
                badge: "PICK"
                note: "Medium roast · 500 g"
                accent: "#5fd39a"
                selected: root.lastChoice === "Espresso Blend"
                onChosen: root.lastChoice = "Espresso Blend"
            }

            ProductCard {
                Layout.fillWidth: true
                name: "Ceramic Pour-Over"
                price: "$26.00"
                badge: "PICK"
                note: "Matte white · size 02"
                accent: "#5fd39a"
                selected: root.lastChoice === "Ceramic Pour-Over"
                onChosen: root.lastChoice = "Ceramic Pour-Over"
            }

            ProductCard {
                Layout.fillWidth: true
                name: "Filter Papers"
                price: "$6.00"
                note: "100 sheets · unbleached"
                accent: "#5fd39a"
                selected: root.lastChoice === "Filter Papers"
                onChosen: root.lastChoice = "Filter Papers"
            }
        }

        // ----------------------------------------------------------------
        // SECTION 2: On sale — same ProductCard component, different data
        // ----------------------------------------------------------------
        SectionTitle {
            Layout.fillWidth: true
            text: "On sale"
            subtitle: "Same component, different properties and accent color"
            accent: "#e79ac4"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            ProductCard {
                Layout.fillWidth: true
                name: "Burr Grinder"
                price: "$79.00"
                badge: "20% OFF"
                note: "Was $99 · stainless steel"
                accent: "#e79ac4"
                selected: root.lastChoice === "Burr Grinder"
                onChosen: root.lastChoice = "Burr Grinder"
            }

            ProductCard {
                Layout.fillWidth: true
                name: "Travel Mug"
                price: "$18.40"
                badge: "20% OFF"
                note: "Was $23 · 350 ml"
                accent: "#e79ac4"
                selected: root.lastChoice === "Travel Mug"
                onChosen: root.lastChoice = "Travel Mug"
            }

            ProductCard {
                Layout.fillWidth: true
                name: "Milk Frother"
                price: "$32.00"
                badge: "SALE"
                note: "Was $40 · battery powered"
                accent: "#e79ac4"
                selected: root.lastChoice === "Milk Frother"
                onChosen: root.lastChoice = "Milk Frother"
            }
        }

        Item { Layout.fillHeight: true }

        // ----------------------------------------------------------------
        // Footer status showing the signal result
        // ----------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: root.lastChoice.length > 0
                  ? "Last chosen: " + root.lastChoice
                  : "Click any product card — the shared ProductCard emits `chosen()` up to this screen."
            color: "#e79ac4"
            font.pixelSize: 13
            elide: Text.ElideRight
        }
    }
}
