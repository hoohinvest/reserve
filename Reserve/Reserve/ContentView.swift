//
//  ContentView.swift
//  Reserve
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedTab = 0
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [AppSettings]

    var appSettings: AppSettings? { settings.first }

    var body: some View {
        TabView(selection: $selectedTab) {
            OverviewTab()
                .tabItem { Label("Overview", systemImage: "square.grid.2x2.fill") }
                .tag(0)
            PlanTab()
                .tabItem { Label("Plan", systemImage: "list.bullet.rectangle.fill") }
                .tag(1)
            SpendTab()
                .tabItem { Label("Spend", systemImage: "creditcard.fill") }
                .tag(2)
            InsightsTab()
                .tabItem { Label("Insights", systemImage: "chart.bar.fill") }
                .tag(3)
        }
        .tint(Color.reservePrimary)
        .onAppear { seedIfNeeded() }
    }

    private func seedIfNeeded() {
        let descriptor = FetchDescriptor<PlanItem>()
        guard let count = try? modelContext.fetchCount(descriptor), count == 0 else { return }
        SeedData.seed(context: modelContext)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [PlanItem.self, Transaction.self, BudgetAdjustment.self, Transfer.self, AppSettings.self, PeriodPaid.self])
}
