import SwiftUI

// MARK: - AppColors

struct AppColors {
    static let primary         = Color(red: 0.10, green: 0.13, blue: 0.20)
    static let accent          = Color(red: 0.18, green: 0.43, blue: 0.76)
    static let secondaryAccent = Color(red: 0.16, green: 0.58, blue: 0.50)
    static let danger          = Color(red: 0.85, green: 0.18, blue: 0.18)
    static let warning         = Color(red: 0.95, green: 0.60, blue: 0.10)
    static let success         = Color(red: 0.18, green: 0.72, blue: 0.42)
    static let background      = Color(UIColor.systemGroupedBackground)
    static let cardBg          = Color(UIColor.secondarySystemGroupedBackground)
    static let separator       = Color(UIColor.separator)

    static let gradientPrimary = LinearGradient(
        colors: [Color(red: 0.10, green: 0.13, blue: 0.20), Color(red: 0.08, green: 0.10, blue: 0.16)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let gradientAccent = LinearGradient(
        colors: [Color(red: 0.18, green: 0.43, blue: 0.76), Color(red: 0.14, green: 0.35, blue: 0.65)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

// MARK: - BRL Formatter

struct BRL {
    static func format(_ value: Double) -> String {
        let f           = NumberFormatter()
        f.numberStyle   = .currency
        f.locale        = Locale(identifier: "pt_BR")
        f.currencyCode  = "BRL"
        return f.string(from: NSNumber(value: value)) ?? "R$ 0,00"
    }
}

// MARK: - Date Helpers

extension Date {
    var brFormatted: String {
        let f       = DateFormatter()
        f.locale    = Locale(identifier: "pt_BR")
        f.dateStyle = .short
        f.timeStyle = .none
        return f.string(from: self)
    }

    var brFormattedLong: String {
        let f       = DateFormatter()
        f.locale    = Locale(identifier: "pt_BR")
        f.dateStyle = .long
        f.timeStyle = .short
        return f.string(from: self)
    }

    var isOverdue: Bool { self < Date() }
}

// MARK: - String Helpers

extension String {
    var cnpjMasked: String {
        let digits = filter { $0.isNumber }
        guard digits.count == 14 else { return self }
        let d = Array(digits)
        return "\(d[0...1]).\(d[2...4]).\(d[5...7])/\(d[8...11])-\(d[12...13])"
    }

    var isValidCNPJ: Bool {
        let digits = filter { $0.isNumber }
        return digits.count == 14
    }

    var isValidEmail: Bool {
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let pred  = NSPredicate(format: "SELF MATCHES %@", regex)
        return pred.evaluate(with: self)
    }
}
