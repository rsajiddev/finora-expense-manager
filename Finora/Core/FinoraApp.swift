//
//  FinoraApp.swift
//  Finora
//
//  Updated: TransactionEngine wired in alongside Router.
//

import SwiftUI
import SwiftData

@main
struct FinoraApp: App {
    @State private var router = Router()
    @State private var engine: TransactionEngine

    private let container: ModelContainer

    init() {
        // Building the container ourselves (instead of only using
        // .modelContainer(for:)) so we can hand its mainContext to
        // TransactionEngine right here at launch.
        let container = try! ModelContainer(for: Transaction.self)
        self.container = container
        #if DEBUG
        if CommandLine.arguments.contains("-seedSampleData") {
            let existing = (try? container.mainContext.fetch(FetchDescriptor<Transaction>())) ?? []
            if existing.isEmpty {
                HomeSampleData.seed(into: container.mainContext)
                UserDefaultsManager.shared.monthlyBudget = 4500
            }
        }
        #endif
        _engine = State(initialValue: TransactionEngine(modelContext: container.mainContext))
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                    SplashScreen()
                    .navigationDestination(for: RouteItem.self) { routeItem in
                        switch routeItem.route {
                        case .onboarding:
                            OnboardingScreen() {
                                router.pushFromSplash(.initalSetup)
                            }
                        case .initalSetup:
                            InitialSetupView {
                                router.push(.tabSection)
                            }
                        case .tabSection:
                            TabbarView()
                        case .notification:
                            EmptyView()
                        }
                }
            }
            .environment(router)
            .environment(engine)
        }
        .modelContainer(container)
    }
}
