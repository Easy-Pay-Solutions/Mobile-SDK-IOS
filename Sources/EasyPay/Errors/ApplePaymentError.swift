import Foundation

public enum ApplePaymentError: Error {
    case unavailable
    case not_authorized
    case no_token
}

extension ApplePaymentError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .unavailable:
            return NSLocalizedString("unavailable", comment: "Apple Pay is unavailable")
        case .not_authorized:
            return NSLocalizedString("no_authorization", comment: "Apple Pay is not authorized")
        case .no_token:
            return NSLocalizedString("no_token", comment: "Apple Pay payment token is empty")
        }
    }
}

