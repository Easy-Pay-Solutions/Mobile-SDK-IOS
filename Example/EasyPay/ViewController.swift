
import UIKit
import EasyPay
import PassKit

class ViewController: BaseViewController {
    let verManager = VersionManager()
    @IBOutlet weak var applePayTxt: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    @IBAction private func prefilledCreditCardSaleManualButtonTapped(_ sender: UIButton) {
        let vc = CreditCardSaleManualViewController(viewModel: preparePrefilledCreditCardSaleViewModel())
        self.navigationController?.pushViewController(vc!, animated: true)
    }
    
    @IBAction private func creditCardSaleManualButtonTapped(_ sender: UIButton) {
        let vc = CreditCardSaleManualViewController(viewModel: CrediCardSaleManualViewModel())
        self.navigationController?.pushViewController(vc!, animated: true)
    }
    
    @IBAction private func annualConsentButtonTapped(_ sender: UIButton) {
        let vc = MainManualConsentViewController(viewModel: MainManualConsentViewModel(isPrefilled: false))
        self.navigationController?.pushViewController(vc!, animated: true)
    }
    
    @IBAction private func prefilledAnnualConsentButtonTapped(_ sender: UIButton) {
        let vc = MainManualConsentViewController(viewModel: MainManualConsentViewModel(isPrefilled: true))
        self.navigationController?.pushViewController(vc!, animated: true)
    }
    
    @IBAction private func managePaymentsWidgetButtonTapped(_ sender: UIButton) {
        let slideVC = WidgetParametersViewController(state: .payment)
        self.present(slideVC!, animated: true, completion: nil)
    }
    
    @IBAction private func managePaymentsSelectionWidgetButtonTapped(_ sender: UIButton) {
        let slideVC = WidgetParametersViewController(state: .selection)
        self.present(slideVC!, animated: true, completion: nil)
    }
    //MARK: - Apple Pay Preparation
    @IBAction private func onApplePayClicked(_ sender: UIButton) {
        guard PKPaymentAuthorizationViewController.canMakePayments(usingNetworks: [.masterCard, .visa]) else {
            self.showAlert(message: "apple_pay_unavailable")
            return
        }
        let amount =  applePayTxt.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if amount.isEmpty {
            return
        }
        if applePayTxt.isEditing {
            applePayTxt.endEditing(true)
        }
        let request = prepareRequest(amount: NSDecimalNumber(string: amount))
        guard let paymentVC = PKPaymentAuthorizationViewController(paymentRequest: request) else {
            self.showAlert(message: "apple_pay_no_authorization")
            return
        }
        paymentVC.delegate = self
        self.present(paymentVC, animated: true, completion: nil)
    }

    private func prepareRequest(amount: NSDecimalNumber) -> PKPaymentRequest {
        
        let paymentItem = PKPaymentSummaryItem.init(label: "Groceries",
                                                    amount: amount)
        let request = PKPaymentRequest.init()
        request.currencyCode = "USD"
        request.countryCode = "US"
        request.merchantIdentifier = "merchant.easypay5.com"
        request.merchantCapabilities = PKMerchantCapability.capability3DS
        request.supportedNetworks = [.masterCard, .visa]
        request.paymentSummaryItems = [paymentItem]
        
        return request
    }
    
    //MARK: - Data Preparation
    private func preparePrefilledCreditCardSaleViewModel() -> CrediCardSaleManualViewModel {
        return CrediCardSaleManualViewModel(
            merchantId: "1",
            expirationMonth: "10",
            expirationYear: "28",
            cvv: "999",
            accountHolderFirstName: "Name",
            accountHolderLastName: "Surname",
            accountHolderCompany: "Another company",
            accountHolderPhone: "8775558472",
            accountHolderEmail: "someEmail@gmail.com",
            accountHolderAddress1: "123 Fake St.",
            accountHolderAddress2: "",
            accountHolderCity: "Portland",
            accountHolderState: "ME",
            accountHolderZip: "04005",
            accountHolderCountry: "USA",
            endCustomerFirstName: "Anna",
            endCustomerLastName: "Some surname",
            endCustomerCompany: "",
            endCustomerPhone: "8775558472",
            endCustomerEmail: "someEmail@gmail.com",
            endCustomerAddress1: "123 Fake St.",
            endCustomerAddress2: "",
            endCustomerCity: "Portland",
            endCustomerState: "ME",
            endCustomerZip: "04005",
            endCustomerCountry: "USA",
            totalAmount: "10",
            salesAmount: "0",
            surcharge: "0",
            serviceDescription: "FROM API TESTER",
            clientRefId: "12456",
            rpguid: "3d3424a6-c5f3-4c28")
    }
}

extension ViewController: UIViewControllerTransitioningDelegate {
    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
        PresentationController(presentedViewController: presented, presenting: presenting)
    }
}

extension ViewController: PKPaymentAuthorizationViewControllerDelegate {
    func paymentAuthorizationViewControllerDidFinish(_ controller: PKPaymentAuthorizationViewController) {
        dismiss(animated: true, completion: nil)
    }
    
    func paymentAuthorizationViewController(_ controller: PKPaymentAuthorizationViewController,
                                            didAuthorizePayment payment: PKPayment,
                                            handler completion: @escaping (PKPaymentAuthorizationResult) -> Void) {
        
        let request = ApplePayManualRequest.init(transactionRequest: generateApplePayTransaction(token: payment.token))
        EasyPay.shared.apiClient.chargeApplePay(request: request) { result in
            switch result {
            case .success(let response):
                if response.data.errorMessage != "" && response.data.errorCode != 0 {
                    completion(
                        PKPaymentAuthorizationResult(
                            status: .failure,
                            errors: nil
                        )
                    )
                } else {
                    completion(
                        PKPaymentAuthorizationResult(
                            status: .success,
                            errors: nil
                        )
                    )
                }
            case .failure(let error):
                completion(
                    PKPaymentAuthorizationResult(
                        status: .failure,
                        errors: [error]
                    )
                )
            }
        }
    }
    
    private func generateApplePayTransaction(token: PKPaymentToken) -> ApplePayTransaction {
        return ApplePayTransaction(
            token: token,
            accountHolder: AccountHolder(
                firstName: "Sean",
                lastName: "Wood",
                company: "",
                billingAddress:
                    BillingAddress(
                        address1: "123 Fake St.",
                        address2: "",
                        city: "PORTLAND",
                        state: "ME",
                        zip: "04005",
                        country: "USA"),
                email: "testing@easypaysolutions.com",
                phone: "8775558472"),
            endCustomer: EndCustomer(
                firstName: "Sean",
                lastName: "Wood",
                company: "",
                billingAddress:
                    EndCustomerBillingAddress(
                        address1: "123 Fake St.",
                        address2: "",
                        city: "PORTLAND",
                        state: "ME",
                        zip: "04005",
                        country: "USA"),
                email: "robert@easypaysolutions.com",
                phone: "8775558472"),
            amounts: Amounts(
                totalAmount: "10.0",
                salesAmount: "0.0",
                surcharge: "0.0"),
            purchItems: PurchItems(
                serviceDescription: "FROM API TESTER",
                clientRefId: "12456",
                rpguid: "3d3424a6-c5f3-4c28"),
            merchantId: 1)
    }
}
