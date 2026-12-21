// ============================================================================
// 10.Navigation_Between_Pages / 06.Navigation_Controller / example /
// NavigationController.qml
// ----------------------------------------------------------------------------
// A small, reusable QML navigation controller.
//
// Instead of pages pushing each other's files/components directly, every page
// asks the controller for a ROUTE NAME. The controller owns:
//   • the route table   (route name -> Component)
//   • the StackView      (the container that actually shows the pages)
//   • the history array  (which route is where on the stack)
//   • the currentRoute   (convenient for toolbars and bindings)
//
// Pages therefore never import or reference one another — you can rename,
// move or swap a page by changing one register() call in Main.qml.
// ============================================================================

import QtQuick
import QtQuick.Controls

QtObject {
    id: nav

    // The StackView this controller drives. Assign it from Main.qml.
    property StackView stackView: null

    // Route table: route name (string) -> Component.
    property var routes: ({})

    // Route names in stack order, oldest first (parallel to the StackView).
    property var history: []

    // Route name currently on top of the stack ("" before the first navigate).
    property string currentRoute: ""

    // Emitted after any successful navigation / go-back / reset.
    signal navigated(string route)

    // Emitted when a route name is unknown or the stack is missing.
    signal navigationFailed(string route)

    // Register a component under a route name. Call once per page at startup.
    function register(route, component) {
        nav.routes[route] = component
    }

    // Push a route on top of the stack. Returns true on success.
    function navigate(route, params) {
        if (!nav.stackView) {
            console.warn("NavigationController: stackView is not set")
            nav.navigationFailed(route)
            return false
        }
        if (!nav.routes[route]) {
            console.warn("NavigationController: unknown route '" + route + "'")
            nav.navigationFailed(route)
            return false
        }

        const args = params || {}
        nav.stackView.push(nav.routes[route], args)
        nav.history.push(route)
        nav.currentRoute = route
        nav.navigated(route)
        return true
    }

    // Swap the top route for another one (no history entry added).
    function replace(route, params) {
        if (!nav.stackView || !nav.routes[route]) {
            if (!nav.routes[route])
                console.warn("NavigationController: unknown route '" + route + "'")
            nav.navigationFailed(route)
            return false
        }

        nav.stackView.replace(nav.routes[route], params || {})
        if (nav.history.length > 0)
            nav.history[nav.history.length - 1] = route
        else
            nav.history.push(route)
        nav.currentRoute = route
        nav.navigated(route)
        return true
    }

    // Go one page back. Returns false when already at the root.
    function back() {
        if (!nav.stackView || nav.stackView.depth <= 1)
            return false

        nav.stackView.pop()
        nav.history.pop()
        nav.currentRoute = nav.history.length > 0
                ? nav.history[nav.history.length - 1]
                : ""
        nav.navigated(nav.currentRoute)
        return true
    }

    // Throw away the whole stack and start again at a given route.
    function reset(route, params) {
        if (!nav.stackView || !nav.routes[route]) {
            if (!nav.routes[route])
                console.warn("NavigationController: unknown route '" + route + "'")
            nav.navigationFailed(route)
            return false
        }

        // clear() is immediate (no transitions), so pushing right after is safe.
        nav.stackView.clear()
        nav.stackView.push(nav.routes[route], params || {})
        nav.history = [route]
        nav.currentRoute = route
        nav.navigated(route)
        return true
    }
}
