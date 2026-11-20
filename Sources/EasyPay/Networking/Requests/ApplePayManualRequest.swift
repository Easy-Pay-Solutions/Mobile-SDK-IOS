import Foundation

public struct ApplePayManualRequest: BaseRequest {
    public init(transactionRequest: ApplePayTransaction) {
        self.transactionRequest = transactionRequest
    }
    
    public var path: String {
         "v1.0.0/CardSale/Manual"
    }
    
    public var httpMethod: String {
        "POST"
    }
        
    public var body: Data {
        return try! JSONSerialization.data(withJSONObject: transactionRequest.convertToDictionary(), options: [])
    }
    
    public let transactionRequest: ApplePayTransaction
}

