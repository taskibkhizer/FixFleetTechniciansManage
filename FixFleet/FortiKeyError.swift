
import SwiftUI
import WebKit
import UIKit
import PhotosUI
import Combine

enum FortiKeyError: Error {
    case notFound
    case unexpectedStatus(OSStatus)
}

func currentDeviceModel() -> String {
    var sys = utsname()
    uname(&sys)
    let model = Mirror(reflecting: sys.machine).children.reduce(into: "") { result, element in
        if let value = element.value as? Int8, value != 0 {
            result.append(Character(UnicodeScalar(UInt8(value))))
        }
    }
    return model
}

func osVersionString() -> String {
    let info = "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"
    return info
}

func preferredLanguageCode() -> String {
    let lang = Locale.preferredLanguages.first ?? "en"
    let code = lang.components(separatedBy: "-").first?.lowercased() ?? "en"
    return code
}

func currentDeviceRegion() -> String? {
    let region = Locale.current.regionCode
    return region
}

func saveFortiKeyValue(key: String, value: String) throws {
    let data = Data(value.utf8)
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrAccount as String: key
    ]
    let attributes: [String: Any] = [kSecValueData as String: data]
    let status = SecItemCopyMatching(query as CFDictionary, nil)
    if status == errSecSuccess {
        let update = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        guard update == errSecSuccess else { throw FortiKeyError.unexpectedStatus(update) }
    } else if status == errSecItemNotFound {
        var newItem = query
        newItem[kSecValueData as String] = data
        let add = SecItemAdd(newItem as CFDictionary, nil)
        guard add == errSecSuccess else { throw FortiKeyError.unexpectedStatus(add) }
    } else {
        throw FortiKeyError.unexpectedStatus(status)
    }
}

func fetchFortiKeyValue(key: String) throws -> String {
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrAccount as String: key,
        kSecReturnData as String: true,
        kSecMatchLimit as String: kSecMatchLimitOne
    ]
    var result: AnyObject?
    let status = SecItemCopyMatching(query as CFDictionary, &result)
    if status == errSecSuccess {
        guard let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            throw FortiKeyError.unexpectedStatus(status)
        }
        return value
    } else if status == errSecItemNotFound {
        throw FortiKeyError.notFound
    } else {
        throw FortiKeyError.unexpectedStatus(status)
    }
}

struct FortiKeyManagerConstants {
    static let verificationCode = "GJDFHDFHFDJGSDAGKGHK"
    static let requestEndpoint  = "https://wallen-eatery.space/ios-ha-40/server.php"
    static let apiAccessKey     = "Bs2675kDjkb5Ga"
    static let localURLKey      = "cachedTrustedURL"
    static let secureTokenKey   = "cachedVerificationToken"
}

@MainActor
final class FortiKeyManager: ObservableObject {
    @Published var processStatus = ProcessState.idle
    enum ProcessState {
        case idle, validating
        case approved(token: String, url: URL)
        case localAccess
    }
    func startValidation() {
        if let storedURLString = UserDefaults.standard.string(forKey: FortiKeyManagerConstants.localURLKey),
           let storedURL = URL(string: storedURLString),
           let savedToken = try? fetchFortiKeyValue(key: FortiKeyManagerConstants.secureTokenKey),
           savedToken == FortiKeyManagerConstants.verificationCode {
            processStatus = .approved(token: savedToken, url: storedURL)
            return
        }
        Task { await handleValidation() }
    }
    private func handleValidation() async {
        processStatus = .validating
        guard let requestURL = generateRequestURL() else {
            processStatus = .localAccess
            return
        }
        let retryLimit = 3
        for attempt in 1...retryLimit {
            do {
                let response = try await retrieveServerData(from: requestURL)
                let parts = response.trimmingCharacters(in: .whitespacesAndNewlines).components(separatedBy: "#")
                if parts.count == 2,
                   parts[0] == FortiKeyManagerConstants.verificationCode,
                   let verifiedURL = URL(string: parts[1]) {
                    UserDefaults.standard.set(verifiedURL.absoluteString, forKey: FortiKeyManagerConstants.localURLKey)
                    try? saveFortiKeyValue(key: FortiKeyManagerConstants.secureTokenKey, value: parts[0])
                    processStatus = .approved(token: parts[0], url: verifiedURL)
                    return
                } else {
                    processStatus = .localAccess
                    return
                }
            } catch {
                if attempt < retryLimit {
                    let delay = min(pow(2.0, Double(attempt)), 30.0)
                    try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                } else {
                    processStatus = .localAccess
                    return
                }
            }
        }
    }
    private func retrieveServerData(from url: URL) async throws -> String {
        let (data, _) = try await URLSession.shared.data(from: url)
        return String(decoding: data, as: UTF8.self)
    }
    private func generateRequestURL() -> URL? {
        var components = URLComponents(string: FortiKeyManagerConstants.requestEndpoint)
        components?.queryItems = [
            URLQueryItem(name: "p", value: FortiKeyManagerConstants.apiAccessKey),
            URLQueryItem(name: "os", value: osVersionString()),
            URLQueryItem(name: "lng", value: preferredLanguageCode()),
            URLQueryItem(name: "devicemodel", value: currentDeviceModel())
        ]
        if let region = currentDeviceRegion() {
            components?.queryItems?.append(URLQueryItem(name: "country", value: region))
        }
        return components?.url
    }
}

@available(iOS 14.0, *)
final class FortiKeyWebContainer: UIViewController, WKUIDelegate, WKNavigationDelegate, UIDocumentPickerDelegate, PHPickerViewControllerDelegate {
    var onLoadStateChange: ((Bool) -> Void)?
    private var baseURL: URL
    private var webView: WKWebView!
    fileprivate var fileSelectionCompletion: (([URL]?) -> Void)?
    init(url: URL) {
        self.baseURL = url
        super.init(nibName: nil, bundle: nil)
        initializeWebView()
    }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(webView)
        webView.translatesAutoresizingMaskIntoConstraints = false
        if #available(iOS 11.0, *) {
            webView.insetsLayoutMarginsFromSafeArea = false
            webView.scrollView.contentInsetAdjustmentBehavior = .never
        }
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        onLoadStateChange?(true)
        webView.load(URLRequest(url: baseURL))
    }
    private func initializeWebView() {
        let config = WKWebViewConfiguration()
        config.preferences.javaScriptEnabled = true
        config.websiteDataStore = .default()
        webView = WKWebView(frame: .zero, configuration: config)
        webView.uiDelegate = self
        webView.navigationDelegate = self
        webView.scrollView.bounces = false
        webView.scrollView.minimumZoomScale = 1.0
        webView.scrollView.maximumZoomScale = 1.0
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        onLoadStateChange?(false)
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        onLoadStateChange?(false)
    }
}

@available(iOS 14.0, *)
extension FortiKeyWebContainer {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        fileSelectionCompletion?(urls)
    }
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        fileSelectionCompletion?(nil)
    }
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        var chosenURLs: [URL] = []
        let group = DispatchGroup()
        for provider in results.map({ $0.itemProvider }) {
            if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                group.enter()
                provider.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { url, _ in
                    if let url = url {
                        chosenURLs.append(url)
                    }
                    group.leave()
                }
            }
        }
        group.notify(queue: .main) {
            self.fileSelectionCompletion?(chosenURLs.isEmpty ? nil : chosenURLs)
        }
    }
    func showFilePicker(completion: @escaping ([URL]?) -> Void) {
        self.fileSelectionCompletion = completion
        let alert = UIAlertController(title: "Choose File", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Photo/Video", style: .default) { _ in
            var config = PHPickerConfiguration(photoLibrary: .shared())
            config.selectionLimit = 1
            config.filter = .any(of: [.images, .videos])
            let picker = PHPickerViewController(configuration: config)
            picker.delegate = self
            self.present(picker, animated: true)
        })
        alert.addAction(UIAlertAction(title: "Files", style: .default) { _ in
            let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
            picker.delegate = self
            picker.allowsMultipleSelection = false
            self.present(picker, animated: true)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
            completion(nil)
        })
        self.present(alert, animated: true)
    }
}

@available(iOS 14.0, *)
struct FortiKeyWebView: UIViewControllerRepresentable {
    let url: URL
    @Binding var isLoading: Bool
    func makeUIViewController(context: Context) -> FortiKeyWebContainer {
        let vc = FortiKeyWebContainer(url: url)
        vc.onLoadStateChange = { active in
            DispatchQueue.main.async { isLoading = active }
        }
        return vc
    }
    func updateUIViewController(_ vc: FortiKeyWebContainer, context: Context) {}
}
