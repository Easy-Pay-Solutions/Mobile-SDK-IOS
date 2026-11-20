import Foundation

public struct CreditCardInfo: Codable {
    let accountNumber: String //credit card number encoded in base 64
    let expirationMonth: Int?
    let expirationYear: Int?
    let cvv: String
    
    public init(accountNumber: String, expirationMonth: Int?, expirationYear: Int?, cvv: String) {
        self.accountNumber = accountNumber
        self.expirationMonth = expirationMonth
        self.expirationYear = expirationYear
        self.cvv = cvv
    }
}

public struct CreditCardSaleManual: Codable {
    let merchantId: Int
    let accountNumber: String
    let expirationMonth: Int?
    let expirationYear: Int?
    let cvv: Int
    
    let accountHolder: AccountHolder
    let endCustomer: EndCustomer?
    let amounts: Amounts?
    let purchItems: PurchItems?
    
    public init(merchantId: Int,
                accountNumber: String,
                expirationMonth: Int? = nil,
                expirationYear: Int? = nil,
                cvv: Int,
                accountHolder: AccountHolder,
                endCustomer: EndCustomer? = nil,
                amounts: Amounts? = nil,
                purchItems: PurchItems? = nil) {
        self.merchantId = merchantId
        self.accountNumber = accountNumber
        self.expirationMonth = expirationMonth
        self.expirationYear = expirationYear
        self.cvv = cvv
        self.accountHolder = accountHolder
        self.endCustomer = endCustomer
        self.amounts = amounts
        self.purchItems = purchItems
    }
}

public struct AccountHolder: Codable {
    let firstName: String
    let lastName: String
    let company: String?
    let billingAddress: BillingAddress
    let email: String?
    let phone: String?
    
    public init(firstName: String,
                lastName: String,
                company: String? = nil,
                billingAddress: BillingAddress,
                email: String? = nil,
                phone: String? = nil) {
        self.firstName = firstName
        self.lastName = lastName
        self.company = company
        self.billingAddress = billingAddress
        self.email = email
        self.phone = phone
    }
}

public struct BillingAddress: Codable {
    let address1: String
    let address2: String?
    let city: String?
    let state: String?
    let zip: String
    let country: String?
    
    public init(address1: String,
                address2: String? = nil,
                city: String? = nil,
                state: String? = nil,
                zip: String,
                country: String? = nil) {
        self.address1 = address1
        self.address2 = address2
        self.city = city
        self.state = state
        self.zip = zip
        self.country = country
    }
}

public struct EndCustomerBillingAddress: Codable {
    let address1: String?
    let address2: String?
    let city: String?
    let state: String?
    let zip: String?
    let country: String?
    
    public init(address1: String? = nil,
                address2: String? = nil,
                city: String? = nil,
                state: String? = nil,
                zip: String? = nil,
                country: String? = nil) {
        self.address1 = address1
        self.address2 = address2
        self.city = city
        self.state = state
        self.zip = zip
        self.country = country
    }
}

public struct EndCustomer: Codable {
    let firstName: String?
    let lastName: String?
    let company: String?
    let billingAddress: EndCustomerBillingAddress?
    let email: String?
    let phone: String?
    
    public init(firstName: String? = nil,
                lastName: String? = nil,
                company: String? = nil,
                billingAddress: EndCustomerBillingAddress?,
                email: String? = nil,
                phone: String? = nil) {
        self.firstName = firstName
        self.lastName = lastName
        self.company = company
        self.billingAddress = billingAddress
        self.email = email
        self.phone = phone
    }
}

public struct Amounts: Codable {
    let totalAmount: String
    let salesAmount: String?
    let surcharge: String?
    
    public init(totalAmount: String,
                salesAmount: String? = nil,
                surcharge: String? = nil) {
        self.totalAmount = totalAmount
        self.salesAmount = salesAmount
        self.surcharge = surcharge
    }
}

public struct PurchItems: Codable {
    let serviceDescription: String?
    let clientRefId: String?
    let rpguid: String?
    
    public init(serviceDescription: String? = nil,
                clientRefId: String? = nil,
                rpguid: String? = nil) {
        self.serviceDescription = serviceDescription
        self.clientRefId = clientRefId
        self.rpguid = rpguid
    }
}

