import Foundation
import PassKit

public struct ApplePayTransaction {
    let token: PKPaymentToken
    let accountHolder: AccountHolder
    let endCustomer: EndCustomer?
    let amounts: Amounts
    let purchItems: PurchItems
    let merchantId: Int?
    
    public init(token: PKPaymentToken,
                accountHolder: AccountHolder,
                endCustomer: EndCustomer?,
                amounts: Amounts,
                purchItems: PurchItems,
                merchantId: Int?) {
        self.token = token
        self.accountHolder = accountHolder
        self.endCustomer = endCustomer
        self.amounts = amounts
        self.purchItems = purchItems
        self.merchantId = merchantId
    }
    func cardInfo() -> CreditCardInfo {
        return CreditCardInfo.init(accountNumber: stringify(token: token),
                                   expirationMonth: 11,
                                   expirationYear: 2028,
                                   cvv: "111")
    }
    
    public func convertToDictionary() -> [String: Any] {
        var endCustomerConverted: Any
       
        if let endCustomer {
            endCustomerConverted = [
            "EndCustomer": [
                "Firstname": endCustomer.firstName as Any,
                "Lastname": endCustomer.lastName as Any,
                "Company": endCustomer.company as Any,
                "Title": "",
                "Url": "",
                "BillIngAdress": [
                    "Address1": endCustomer.billingAddress?.address1,
                    "Address2": endCustomer.billingAddress?.address2,
                    "City": endCustomer.billingAddress?.city,
                    "State": endCustomer.billingAddress?.state,
                    "ZIP": endCustomer.billingAddress?.zip,
                    "Country": endCustomer.billingAddress?.country
                ],
                "Email": endCustomer.email as Any,
                "Phone": endCustomer.phone as Any
                ]
            ]
        } else {
            endCustomerConverted = [:]
        }
   
        return [
            "ccCardInfo": [
                "AccountNumber": stringify(token: token),
                "ExpMonth": 11,
                "ExpYear": 2028,
            ],
            "AcctHolder": [
                "Firstname": accountHolder.firstName,
                "Lastname": accountHolder.lastName,
                "Company": accountHolder.company as Any,
                "Title": "",
                "Url": "",
                "BillIngAdress": [
                    "Address1": accountHolder.billingAddress.address1,
                    "Address2": accountHolder.billingAddress.address2,
                    "City": accountHolder.billingAddress.city,
                    "State": accountHolder.billingAddress.state,
                    "ZIP": accountHolder.billingAddress.zip,
                    "Country": accountHolder.billingAddress.country
                ],
                "Email": accountHolder.email as Any,
                "Phone": accountHolder.phone as Any
            ],
            "EndCustomer": endCustomerConverted,
            "Amounts": [
                "TotalAmt": ValidatorUtils.stripCurrencyFormatting(from: amounts.totalAmount) as Any,
                "SalesTax": ValidatorUtils.stripCurrencyFormatting(from: amounts.salesAmount) as Any,
                "Surcharge": ValidatorUtils.stripCurrencyFormatting(from: amounts.surcharge) as Any,
                "Tip": 0.0,
                "CashBack": 0.0,
                "ClinicAmount": 0.0,
                "VisionAmount": 0.0,
                "PrescriptionAmount": 0.0,
                "DentalAmount": 0.0,
                "TotalMedicalAmount": 0.0
            ],
            "PurchItems": [
                "ServiceDescrip": purchItems.serviceDescription,
                "ClientRefID": purchItems.clientRefId,
                "RPGUID": purchItems.rpguid
            ],
            "MerchID": merchantId as Any
        ]
    }
    
    //MARK: - Private
    private func stringify(token: PKPaymentToken) -> String {
        let tokenStr = String.init(data: token.paymentData,
                                encoding: .utf8) ?? ""
        let paymentData = "\(tokenStr),\(paymentMethod(token.paymentMethod))"
        let result = """
        APPLE|{"paymentData":\(paymentData), "transactionIdentifier": "\(token.transactionIdentifier)"}
        """
        return result
    }
    
    private func paymentMethod(_ pm: PKPaymentMethod) -> String {
        let displayName = pm.displayName ?? ""
        let network = pm.network?.rawValue ?? ""
        let type = pmStr(pm.type)
        return """
        "paymentMethod": { "displayName": "\(displayName)", "network": "\(network)", "type": "\(type)"
        }
    """
    }
    
    private func pmStr(_ type: PKPaymentMethodType) -> String {
        switch type {
        case .unknown:
            return "Unknown"
        case .debit:
            return "Debit"
        case .credit:
            return "Credit"
        case .prepaid:
            return "Prepaid"
        case .store:
            return "Store"
        case .eMoney:
            return "E-Money"
        @unknown default:
            return "Other"
        }
    }
}


