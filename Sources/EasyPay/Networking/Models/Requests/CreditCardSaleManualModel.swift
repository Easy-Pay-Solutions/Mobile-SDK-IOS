
import Foundation

public struct TransactionRequest: Codable {
    let creditCardInfo: CreditCardInfo
    let accountHolder: AccountHolder
    let endCustomer: EndCustomer?
    let amounts: Amounts
    let purchItems: PurchItems
    let merchantId: Int?
    
    public init(creditCardInfo: CreditCardInfo,
                accountHolder: AccountHolder,
                endCustomer: EndCustomer?,
                amounts: Amounts,
                purchItems: PurchItems,
                merchantId: Int?) {
        self.creditCardInfo = creditCardInfo
        self.accountHolder = accountHolder
        self.endCustomer = endCustomer
        self.amounts = amounts
        self.purchItems = purchItems
        self.merchantId = merchantId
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
                "AccountNumber": creditCardInfo.accountNumber,
                "ExpMonth": creditCardInfo.expirationMonth as Any,
                "ExpYear": creditCardInfo.expirationYear as Any,
                "CSV": creditCardInfo.cvv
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
}
