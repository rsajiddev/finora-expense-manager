//
//  Router.swift
//  Finora
//
//  Refactored by RaZza on 18/07/2026.
//

import SwiftUI

// MARK: Route Enum
enum Route: Hashable {
    case onboarding
    case initalSetup
    case tabSection
    case notification
}

// MARK: Route Item
struct RouteItem: Hashable {
    let route: Route
    let id = UUID()

    var onDismiss: ((Any?) -> Void)?

    static func == (lhs: RouteItem, rhs: RouteItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: Router
@Observable
@MainActor
final class Router {

    var path = NavigationPath()
    private var routes: [RouteItem] = []

    func push(_ route: Route, onDismiss: ((Any?) -> Void)? = nil) {
        let item = RouteItem(route: route, onDismiss: onDismiss)
        routes.append(item)
        path.append(item)
    }
    
    func pushFromSplash(_ route: Route, onDismiss: ((Any?) -> Void)? = nil) {
        let routeItem = RouteItem(route: route, onDismiss: onDismiss)
        routes.removeAll()
        if path.count > 0 {
            path.removeLast()
        }
        routes.append(routeItem)
        path.append(routeItem)
    }

}
