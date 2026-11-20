
import Foundation

class ValidatorFactory {
    static func produce(request: BaseRequest) -> Validator {
        if let cardSaleManualRequest = request as? CardSaleManualRequest {
            return CardSaleManualValidator(dataToValidate: cardSaleManualRequest.transactionRequest)
        }
        if let applePayManualRequest = request as? ApplePayManualRequest {
            let ar = applePayManualRequest.transactionRequest
            let trxRequest = TransactionRequest.init(creditCardInfo: ar.cardInfo(),
                                                     accountHolder: ar.accountHolder,
                                                     endCustomer: ar.endCustomer,
                                                     amounts: ar.amounts,
                                                     purchItems: ar.purchItems,
                                                     merchantId: ar.merchantId)
            return CardSaleManualValidator(dataToValidate: trxRequest)
        }
        if let createAnnualRequestManualRequest = request as? CreateConsentAnnualRequest {
            return CreateConsentAnnualValidator(dataToValidate: createAnnualRequestManualRequest.createConsentAnnualRequest)
        }
        if let consentAnnualListingRequest = request as? ConsentAnnualListingRequest {
            return ConsentAnnualListingValidator(dataToValidate: consentAnnualListingRequest.consentAnnualListingRequest)
        }
        return Validator()
    }
}
