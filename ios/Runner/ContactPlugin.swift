import ContactsUI
import Flutter
import UIKit

/// 024: picks one phone number from the system contact list.
///
/// `CNContactPickerViewController` runs outside the app and hands back only
/// what the user picked, so no contacts permission or usage text is needed.
final class ContactPlugin: NSObject, FlutterPlugin, CNContactPickerDelegate {
  private var pending: FlutterResult?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "com.daftary.daftary/contacts", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(ContactPlugin(), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "pick" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard pending == nil, let presenter = topViewController else {
      result(FlutterError(code: "unavailable", message: nil, details: nil))
      return
    }
    pending = result
    let picker = CNContactPickerViewController()
    picker.delegate = self
    picker.displayedPropertyKeys = [CNContactPhoneNumbersKey]
    picker.predicateForEnablingContact = NSPredicate(format: "phoneNumbers.@count > 0")
    // One number: tapping the contact is enough. Several: the user opens the
    // contact and taps the number.
    picker.predicateForSelectionOfContact = NSPredicate(format: "phoneNumbers.@count == 1")
    presenter.present(picker, animated: true)
  }

  func contactPicker(_ picker: CNContactPickerViewController, didSelect contact: CNContact) {
    finish(contact, contact.phoneNumbers.first?.value)
  }

  func contactPicker(
    _ picker: CNContactPickerViewController, didSelect contactProperty: CNContactProperty
  ) {
    finish(contactProperty.contact, contactProperty.value as? CNPhoneNumber)
  }

  func contactPickerDidCancel(_ picker: CNContactPickerViewController) {
    pending?(nil)
    pending = nil
  }

  private func finish(_ contact: CNContact, _ number: CNPhoneNumber?) {
    pending?([
      "name": CNContactFormatter.string(from: contact, style: .fullName) ?? "",
      "phone": number?.stringValue ?? "",
    ])
    pending = nil
  }

  private var topViewController: UIViewController? {
    let windows = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
    var top = (windows.first(where: { $0.isKeyWindow }) ?? windows.first)?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}
