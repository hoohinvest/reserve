//
//  ReserveApp.swift
//  Reserve
//

import SwiftUI
import SwiftData

@main
struct ReserveApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            PlanItem.self,
            Transaction.self,
            BudgetAdjustment.self,
            Transfer.self,
            AppSettings.self,
            PeriodPaid.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
