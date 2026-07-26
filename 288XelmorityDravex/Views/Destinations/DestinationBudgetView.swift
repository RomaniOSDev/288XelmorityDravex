import SwiftUI

struct DestinationBudgetView: View {
    @EnvironmentObject private var store: AppDataStore
    let destinationId: UUID

    @State private var budgetText = ""
    @State private var showAdd = false
    @State private var title = ""
    @State private var amountText = ""
    @State private var category: ExpenseCategory = .food
    @State private var date = Date()

    private var destination: Destination? {
        store.destinations.first { $0.id == destinationId }
    }

    private var spent: Double { store.totalSpent(for: destinationId) }
    private var limit: Double { destination?.budgetLimit ?? 0 }
    private var remaining: Double { limit - spent }
    private var progress: Double {
        guard limit > 0 else { return 0 }
        return min(spent / limit, 1)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                SoftCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Trip Budget")
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                        HStack {
                            Text("Spent")
                                .foregroundStyle(Color("AppTextSecondary"))
                            Spacer()
                            Text(money(spent))
                                .font(.headline)
                                .foregroundStyle(Color("AppTextPrimary"))
                        }
                        HStack {
                            Text("Limit")
                                .foregroundStyle(Color("AppTextSecondary"))
                            Spacer()
                            Text(limit > 0 ? money(limit) : "Not set")
                                .font(.headline)
                                .foregroundStyle(Color("AppTextPrimary"))
                        }
                        if limit > 0 {
                            ProgressView(value: progress)
                                .tint(remaining < 0 ? .red : Color("AppPrimary"))
                            Text(remaining >= 0 ? "Remaining \(money(remaining))" : "Over by \(money(-remaining))")
                                .font(.caption)
                                .foregroundStyle(remaining >= 0 ? Color("AppTextSecondary") : .red.opacity(0.9))
                        }
                        HStack {
                            TextField("Set budget", text: $budgetText)
                                .keyboardType(.decimalPad)
                            Button("Save") {
                                let value = Double(budgetText.replacingOccurrences(of: ",", with: ".")) ?? 0
                                store.setBudgetLimit(destinationId: destinationId, limit: value)
                            }
                            .foregroundStyle(Color("AppPrimary"))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                AccentButtonImage(title: "Add Expense") {
                    showAdd = true
                }

                ForEach(store.expenses(for: destinationId)) { expense in
                    SoftCard {
                        HStack(spacing: 12) {
                            Image(systemName: expense.category.icon)
                                .foregroundStyle(Color("AppPrimary"))
                                .frame(width: 28)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(expense.title)
                                    .font(.headline)
                                    .foregroundStyle(Color("AppTextPrimary"))
                                    .lineLimit(1)
                                Text(expense.category.title)
                                    .font(.caption)
                                    .foregroundStyle(Color("AppTextSecondary"))
                            }
                            Spacer()
                            Text(money(expense.amount))
                                .font(.headline)
                                .foregroundStyle(Color("AppAccent"))
                        }
                    }
                    .contextMenu {
                        Button(role: .destructive) {
                            store.deleteExpense(expense)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 24)
        }
        .navigationTitle("Budget")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppSurface"), for: .navigationBar)
        .screenBackground()
        .onAppear {
            if let limit = destination?.budgetLimit, limit > 0 {
                budgetText = String(format: "%.0f", limit)
            }
        }
        .sheet(isPresented: $showAdd) {
            NavigationStack {
                Form {
                    TextField("Title", text: $title)
                    TextField("Amount", text: $amountText)
                        .keyboardType(.decimalPad)
                    Picker("Category", selection: $category) {
                        ForEach(ExpenseCategory.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
                .scrollContentBackground(.hidden)
                .screenBackground()
                .navigationTitle("Add Expense")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showAdd = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Add") {
                            let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")) ?? 0
                            store.addExpense(
                                destinationId: destinationId,
                                title: title,
                                amount: amount,
                                category: category,
                                date: date
                            )
                            title = ""
                            amountText = ""
                            showAdd = false
                        }
                    }
                }
            }
            .preferredColorScheme(store.appearance.preferredColorScheme)
        }
    }

    private func money(_ value: Double) -> String {
        String(format: "$%.2f", value)
    }
}
