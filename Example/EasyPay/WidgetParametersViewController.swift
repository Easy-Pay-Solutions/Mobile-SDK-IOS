import UIKit
import PassKit
import EasyPay

class WidgetParametersViewController: BaseViewController {

    @IBOutlet private weak var amountLabel: UILabel!
    @IBOutlet private weak var amountTextField: UITextField!
    @IBOutlet private weak var customerRefIdTextField: UITextField!
    @IBOutlet private weak var rpguidTextField: UITextField!
    @IBOutlet private weak var actionButton: UIButton!

    private let state: ManageCardState

    init?(state: ManageCardState) {
        self.state = state
        super.init(nibName: "WidgetParametersViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addGestureForController()
        initComponents()
    }

    // MARK: - IBActions

    @IBAction private func managePaymentsWidgetButtonTapped(_ sender: UIButton) {
        var vc: UIViewController
        do {
            vc = try createWidget()
        } catch {
            if let error = error as? CardSelectionViewControllerInitError {
                vc = createErrorAlert(error: error)
            } else {
                vc = createErrorAlert(error: error.localizedDescription)
            }
        }
        present(vc, animated: true, completion: nil)
    }

    // MARK: - Widgets creation

    private func createWidget() throws -> UIViewController {
        switch state {
        case .selection:
            return try createSelectionWidget()
        case .payment:
            return try createPaymentWidget()
        }
    }

    private func createSelectionWidget() throws -> UIViewController {
        return try CardSelectionViewController(selectionDelegate: self,
                                               preselectedCardId: 3374,
                                               paymentDetails: getWidgetViewModel(),
                                               enableApplePay: false)
    }

    private func createPaymentWidget() throws -> UIViewController {
        let amount = convertDecimalFormatting(amountTextField.text)
        return try CardSelectionViewController(amount: amount,
                                           paymentDelegate: self,
                                           preselectedCardId: 3374,
                                           paymentDetails: getWidgetViewModel(),
                                               enableApplePay: true)
    }

    private func getWidgetViewModel() -> AddAnnualConsentWidgetModel {
        let customerRefId = customerRefIdTextField.text
        let rpguid = rpguidTextField.text
        return AddAnnualConsentWidgetModel(merchantId: "1",
                                           endCustomerFirstName: "Fname",
                                           endCustomerLastName: "Lname",
                                           endCustomerAddress1: "a1",
                                           endCustomerAddress2: "",
                                           endCustomerCity: "Newark",
                                           endCustomerState: "AZ",
                                           endCustomerZip: "90210",
                                           customerReferenceId: customerRefId,
                                           rpguid: rpguid,
                                           limitPerCharge: "1000.0",
                                           limitLifetime: "10000.0")
    }

    // MARK: - Components init

    private func initComponents() {
        switch state {
        case .selection:
            initSelectionComponents()
        case .payment:
            initPaymentComponents()
        }
    }

    private func initSelectionComponents() {
        actionButton.setTitle("Manage Payments", for: .normal)
        amountTextField.isHidden = true
        amountLabel.isHidden = true
    }

    private func initPaymentComponents() {
        actionButton.setTitle("Pay", for: .normal)
    }

    // MARK: - Helpers

    private func createErrorAlert(error: CardSelectionViewControllerInitError) -> UIAlertController {
        return createErrorAlert(error: error.localizedDescription)
    }

    private func createErrorAlert(error: String) -> UIAlertController {
        let alert = UIAlertController(title: "Initialization error",
                                      message: error,
                                      preferredStyle: .alert)
        let action = UIAlertAction(title: "OK", style: .default, handler: {_ in })
        alert.addAction(action)
        return alert
    }

    private func convertDecimalFormatting(_ string: String?) -> String {
        guard let string = string else { return "" }
        return string.replacingOccurrences(of: ",", with: ".")
    }

    @objc private func hideKeyboard() {
        amountTextField.endEditing(true)
        customerRefIdTextField.endEditing(true)
        rpguidTextField.endEditing(true)
    }

    private func addGestureForController() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.hideKeyboard))
        tapGesture.cancelsTouchesInView = true
        self.view.addGestureRecognizer(tapGesture)
    }
}

extension WidgetParametersViewController: CardSelectionDelegate, CardPaymentDelegate {
    func didSelectApplePay(vc: CardSelectionViewController) {
        let paymentItem = PKPaymentSummaryItem.init(label: "Test Me",
                                                    amount: 7.99)
        let request = PKPaymentRequest.init()
        request.currencyCode = "USD"
        request.countryCode = "US"
        request.merchantIdentifier = "merchant.easypay5.com"
        request.merchantCapabilities = PKMerchantCapability.capability3DS
        request.supportedNetworks = [.masterCard, .visa]
        request.paymentSummaryItems = [paymentItem]
        vc.dismiss(animated: true) {
            EasyPay.shared.apiClient.chargeApplePay(request: request,
                                             vc: self,
                                             delegate: self) { result in
                // Your logic here
            }
        }
    }
    
    func didSaveCard(consentId: Int?,
                     expMonth: Int?,
                     expYear: Int?,
                     last4digits: String?,
                     success: Bool) {
        if success {
            print("Last four digits \(last4digits!)")
            print("Expiration \(expMonth!)/\(expYear!)")
        }
    }
    
    func didPayWithCard(consentId: Int?, paymentData: PaymentData?, success: Bool) {
        if success {
            if let presentedVC = self.presentedViewController {
                if presentedVC is UIAlertController {
                    presentedVC.dismiss(animated: false) {
                        self.showSuccessAlert(consentId: consentId, paymentData: paymentData)
                    }
                } else {
                    presentedVC.dismiss(animated: true) {
                        self.showSuccessAlert(consentId: consentId, paymentData: paymentData)
                    }
                }
            } else {
                showSuccessAlert(consentId: consentId, paymentData: paymentData)
            }
        } else {
            showFailureAlert(consentId: consentId)
        }
    }

    func didDeleteCard(consentId: Int, success: Bool) {
        print("Deleted consent id: \(consentId)")
    }
    func didSelectCard(consentId: String) {}

    private func showSuccessAlert(consentId: Int?, paymentData: PaymentData?) {
        let message = consentId != nil
        ? "Payment successful with consent ID: \(String(describing: consentId)), TxID: \(String(describing: paymentData?.txId))"
        : "Payment successful, TxID: \(String(describing: paymentData?.txId))"
        showAlert(title: "Success",
                  accessibilityIdentifier: "paymentSuccessfulAlert",
                  message: message)
    }

    private func showFailureAlert(consentId: Int?) {
        let message = consentId != nil
        ? "Payment failed with consent ID: \(String(describing: consentId))"
        : "Payment failed"
        showAlert(title: "Failure",
                  accessibilityIdentifier: "paymentFailedAlert",
                  message: message)
    }
}

extension WidgetParametersViewController : EasyPayApplePayDelegate {
    func easyPayDidFinish(_ response: Result<CreditCardSaleResponse, any Error>) {
        
    }
    
    func easyPayDidFail(_ error: ApplePaymentError) {
        
    }
    
    func easyPayShouldAuthorize(_ payment: PKPayment) -> ApplePayManualRequest? {
        return nil
    }
}
