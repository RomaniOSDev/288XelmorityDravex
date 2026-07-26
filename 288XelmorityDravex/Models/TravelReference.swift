import Foundation

struct CurrencyInfo: Identifiable, Codable, Equatable {
    var id: String { code }
    let code: String
    let name: String
    /// Units of this currency equal to 1 USD.
    let rateToUSD: Double
}

struct TravelPhrase: Identifiable, Codable, Equatable {
    var id: String
    var english: String
    var translation: String
    var language: String
}

enum TravelReferenceCatalog {
    static let currencies: [CurrencyInfo] = [
        CurrencyInfo(code: "USD", name: "US Dollar", rateToUSD: 1.0),
        CurrencyInfo(code: "EUR", name: "Euro", rateToUSD: 0.92),
        CurrencyInfo(code: "GBP", name: "British Pound", rateToUSD: 0.79),
        CurrencyInfo(code: "JPY", name: "Japanese Yen", rateToUSD: 151.0),
        CurrencyInfo(code: "CAD", name: "Canadian Dollar", rateToUSD: 1.36),
        CurrencyInfo(code: "AUD", name: "Australian Dollar", rateToUSD: 1.53),
        CurrencyInfo(code: "CHF", name: "Swiss Franc", rateToUSD: 0.88),
        CurrencyInfo(code: "CNY", name: "Chinese Yuan", rateToUSD: 7.24),
        CurrencyInfo(code: "MXN", name: "Mexican Peso", rateToUSD: 17.1),
        CurrencyInfo(code: "BRL", name: "Brazilian Real", rateToUSD: 5.05),
        CurrencyInfo(code: "INR", name: "Indian Rupee", rateToUSD: 83.2),
        CurrencyInfo(code: "KRW", name: "South Korean Won", rateToUSD: 1350.0),
        CurrencyInfo(code: "THB", name: "Thai Baht", rateToUSD: 35.5),
        CurrencyInfo(code: "TRY", name: "Turkish Lira", rateToUSD: 32.2),
        CurrencyInfo(code: "AED", name: "UAE Dirham", rateToUSD: 3.67)
    ]

    static let phrases: [TravelPhrase] = [
        TravelPhrase(id: "es1", english: "Hello", translation: "Hola", language: "Spanish"),
        TravelPhrase(id: "es2", english: "Thank you", translation: "Gracias", language: "Spanish"),
        TravelPhrase(id: "es3", english: "Where is the bathroom?", translation: "¿Dónde está el baño?", language: "Spanish"),
        TravelPhrase(id: "es4", english: "How much does this cost?", translation: "¿Cuánto cuesta esto?", language: "Spanish"),
        TravelPhrase(id: "fr1", english: "Hello", translation: "Bonjour", language: "French"),
        TravelPhrase(id: "fr2", english: "Thank you", translation: "Merci", language: "French"),
        TravelPhrase(id: "fr3", english: "Where is the train station?", translation: "Où est la gare ?", language: "French"),
        TravelPhrase(id: "fr4", english: "I need help", translation: "J'ai besoin d'aide", language: "French"),
        TravelPhrase(id: "de1", english: "Hello", translation: "Hallo", language: "German"),
        TravelPhrase(id: "de2", english: "Thank you", translation: "Danke", language: "German"),
        TravelPhrase(id: "de3", english: "Do you speak English?", translation: "Sprechen Sie Englisch?", language: "German"),
        TravelPhrase(id: "de4", english: "The check, please", translation: "Die Rechnung, bitte", language: "German"),
        TravelPhrase(id: "it1", english: "Hello", translation: "Ciao", language: "Italian"),
        TravelPhrase(id: "it2", english: "Thank you", translation: "Grazie", language: "Italian"),
        TravelPhrase(id: "it3", english: "Where is the hotel?", translation: "Dov'è l'hotel?", language: "Italian"),
        TravelPhrase(id: "jp1", english: "Hello", translation: "こんにちは", language: "Japanese"),
        TravelPhrase(id: "jp2", english: "Thank you", translation: "ありがとう", language: "Japanese"),
        TravelPhrase(id: "jp3", english: "Excuse me", translation: "すみません", language: "Japanese"),
        TravelPhrase(id: "pt1", english: "Hello", translation: "Olá", language: "Portuguese"),
        TravelPhrase(id: "pt2", english: "Thank you", translation: "Obrigado", language: "Portuguese")
    ]
}
