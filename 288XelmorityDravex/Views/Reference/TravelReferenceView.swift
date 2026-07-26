import SwiftUI

struct TravelReferenceView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var mode = 0
    @State private var searchText = ""
    @State private var showAddCurrency = false
    @State private var amountText = "100"
    @State private var fromCode = "USD"
    @State private var toCode = "EUR"
    @State private var resultText = ""
    @State private var selectedPhrase: TravelPhrase?

    private var availableToAdd: [CurrencyInfo] {
        TravelReferenceCatalog.currencies.filter { !store.selectedCurrencies.contains($0.code) }
    }

    private var selectedCurrencyInfos: [CurrencyInfo] {
        TravelReferenceCatalog.currencies.filter { store.selectedCurrencies.contains($0.code) }
    }

    private var filteredCurrencies: [CurrencyInfo] {
        let base = selectedCurrencyInfos
        guard !searchText.isEmpty else { return base }
        return base.filter {
            $0.code.localizedCaseInsensitiveContains(searchText)
                || $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredPhrases: [TravelPhrase] {
        let base = TravelReferenceCatalog.phrases
        let searched: [TravelPhrase]
        if searchText.isEmpty {
            searched = base
        } else {
            searched = base.filter {
                $0.english.localizedCaseInsensitiveContains(searchText)
                    || $0.translation.localizedCaseInsensitiveContains(searchText)
                    || $0.language.localizedCaseInsensitiveContains(searchText)
            }
        }
        return searched.sorted { lhs, rhs in
            let lFav = store.favoritePhrases.contains(lhs.id)
            let rFav = store.favoritePhrases.contains(rhs.id)
            if lFav != rFav { return lFav && !rFav }
            return lhs.language < rhs.language
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("Mode", selection: $mode) {
                Text("Currency Converter").tag(0)
                Text("Common Phrases").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
            .onChange(of: mode) { _ in
                HapticService.light()
                searchText = ""
            }

            if shouldShowEmpty {
                emptyState
            } else {
                content
            }
        }
        .sheet(isPresented: $showAddCurrency) {
            addCurrencySheet
        }
        .sheet(item: $selectedPhrase) { phrase in
            PhraseDetailSheet(phrase: phrase)
        }
    }

    private var shouldShowEmpty: Bool {
        mode == 0 && store.selectedCurrencies.isEmpty
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Image(systemName: "globe")
                .font(.system(size: 58))
                .foregroundStyle(Color("AppPrimary"))
                .shadow(color: Color("AppPrimary").opacity(0.45), radius: 14)
            Text("Start Exploring - Add Currencies/Phrases!")
                .font(.headline)
                .foregroundStyle(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            AccentButtonImage(title: "Add Currencies") {
                showAddCurrency = true
            }
            .padding(.horizontal, 40)
            Button {
                HapticService.light()
                mode = 1
            } label: {
                Text("Browse Phrases")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private var content: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color("AppTextSecondary"))
                TextField(mode == 0 ? "Filter currencies" : "Filter phrases", text: $searchText)
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            .padding(12)
            .background(Color("AppSurface").opacity(0.8))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.horizontal, 16)

            if mode == 0 {
                currencySection
            } else {
                phrasesSection
            }
        }
    }

    private var currencySection: some View {
        ScrollView {
            VStack(spacing: 14) {
                SoftCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Convert")
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                        TextField("Amount", text: $amountText)
                            .keyboardType(.decimalPad)
                            .padding(10)
                            .background(Color("AppBackground").opacity(0.45))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .foregroundStyle(Color("AppTextPrimary"))

                        HStack {
                            currencyPicker(title: "From", selection: $fromCode)
                            Image(systemName: "arrow.right")
                                .foregroundStyle(Color("AppAccent"))
                            currencyPicker(title: "To", selection: $toCode)
                        }

                        if !resultText.isEmpty {
                            Text(resultText)
                                .font(.title3.weight(.bold))
                                .foregroundStyle(Color("AppPrimary"))
                                .lineLimit(2)
                                .minimumScaleFactor(0.7)
                        }

                        Button {
                            convert()
                        } label: {
                            Text("Convert")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }
                .padding(.horizontal, 16)

                HStack {
                    Text("Your Currencies")
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Spacer()
                    Button {
                        HapticService.light()
                        showAddCurrency = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Color("AppPrimary"))
                            .font(.title3)
                    }
                    .frame(minWidth: 44, minHeight: 44)
                }
                .padding(.horizontal, 16)

                LazyVStack(spacing: 10) {
                    ForEach(filteredCurrencies) { currency in
                        SoftCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(currency.code)
                                        .font(.headline)
                                        .foregroundStyle(Color("AppTextPrimary"))
                                    Text(currency.name)
                                        .font(.caption)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                                Spacer()
                                Text(String(format: "%.2f / USD", currency.rateToUSD))
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Color("AppAccent"))
                                Button {
                                    store.removeCurrency(currency.code)
                                } label: {
                                    Image(systemName: "minus.circle")
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                                .buttonStyle(.plain)
                                .frame(minWidth: 44, minHeight: 44)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
    }

    private var phrasesSection: some View {
        List {
            ForEach(filteredPhrases) { phrase in
                Button {
                    HapticService.light()
                    store.recordPhraseView(phrase.id)
                    selectedPhrase = phrase
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(phrase.english)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color("AppTextPrimary"))
                                .lineLimit(2)
                            Text(phrase.translation)
                                .font(.caption)
                                .foregroundStyle(Color("AppAccent"))
                                .lineLimit(2)
                            Text(phrase.language)
                                .font(.caption2)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        Spacer()
                        Button {
                            store.toggleFavoritePhrase(phrase.id)
                        } label: {
                            Image(systemName: store.favoritePhrases.contains(phrase.id) ? "heart.fill" : "heart")
                                .foregroundStyle(Color("AppPrimary"))
                        }
                        .buttonStyle(.plain)
                        .frame(minWidth: 44, minHeight: 44)
                    }
                }
                .listRowBackground(Color("AppSurface").opacity(0.55))
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func currencyPicker(title: String, selection: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
            Picker(title, selection: selection) {
                ForEach(pickerCodes, id: \.self) { code in
                    Text(code).tag(code)
                }
            }
            .pickerStyle(.menu)
            .tint(Color("AppPrimary"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var pickerCodes: [String] {
        let codes = store.selectedCurrencies.isEmpty ? TravelReferenceCatalog.currencies.map(\.code) : store.selectedCurrencies
        return codes
    }

    private func convert() {
        guard let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")),
              let from = TravelReferenceCatalog.currencies.first(where: { $0.code == fromCode }),
              let to = TravelReferenceCatalog.currencies.first(where: { $0.code == toCode }) else {
            HapticService.warning()
            resultText = "Enter a valid amount"
            return
        }
        let usd = amount / from.rateToUSD
        let converted = usd * to.rateToUSD
        resultText = String(format: "%.2f %@ = %.2f %@", amount, from.code, converted, to.code)
        store.runConversion()
    }

    private var addCurrencySheet: some View {
        NavigationStack {
            List {
                if availableToAdd.isEmpty {
                    Text("All currencies added")
                        .foregroundStyle(Color("AppTextSecondary"))
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(availableToAdd) { currency in
                        Button {
                            store.addCurrency(currency.code)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(currency.code)
                                        .foregroundStyle(Color("AppTextPrimary"))
                                    Text(currency.name)
                                        .font(.caption)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(Color("AppPrimary"))
                            }
                        }
                        .listRowBackground(Color("AppSurface").opacity(0.55))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .screenBackground()
            .navigationTitle("Add Currencies")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        HapticService.light()
                        showAddCurrency = false
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct PhraseDetailSheet: View {
    @EnvironmentObject private var store: AppDataStore
    let phrase: TravelPhrase
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                BannerImageCard(height: 120)
                    .padding(.horizontal, 16)
                SoftCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(phrase.language)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color("AppAccent"))
                        Text(phrase.english)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color("AppTextPrimary"))
                        Text(phrase.translation)
                            .font(.title3)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 16)

                Button {
                    store.toggleFavoritePhrase(phrase.id)
                } label: {
                    Text(store.favoritePhrases.contains(phrase.id) ? "Remove Favorite" : "Add Favorite")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 16)

                Spacer()
            }
            .padding(.top, 16)
            .screenBackground()
            .navigationTitle("Phrase")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        HapticService.light()
                        dismiss()
                    }
                }
            }
            .onAppear {
                store.recordPhraseView(phrase.id)
            }
        }
        .preferredColorScheme(.dark)
    }
}
