import GuideCore
import UIKit
import UniformTypeIdentifiers

/// The share sheet's entry for the app: takes the link or text another app
/// shared, hands it to the app in one address of the app's own scheme
/// (`ShareIntake.handoffURL`), and closes.
///
/// It has no catalog, makes no request, and keeps nothing: the shared items
/// are read into memory, passed on, and gone when the sheet closes. The app
/// does the matching and opens the show with its answer closed.
final class ShareViewController: UIViewController {
    private var started = false
    private let spinner = UIActivityIndicatorView(style: .large)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        // The hand-over takes a moment when the app is not already running.
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.startAnimating()
        view.addSubview(spinner)
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !started else { return }
        started = true
        Task { @MainActor in
            let shared = await Self.read(extensionContext?.inputItems ?? [])
            guard let url = ShareIntake.handoffURL(for: shared), await open(url) else {
                showCouldNotOpen()
                return
            }
            extensionContext?.completeRequest(returningItems: nil)
        }
    }

    // MARK: Reading what was shared

    /// The web links and the first text among the shared items.
    private static func read(_ items: [Any]) async -> ShareIntake.Shared {
        var shared = ShareIntake.Shared()
        var texts: [String] = []
        for case let item as NSExtensionItem in items {
            if let title = item.attributedTitle?.string { texts.append(title) }
            if let body = item.attributedContentText?.string { texts.append(body) }
            for provider in item.attachments ?? [] {
                if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier),
                   let url = try? await provider.loadItem(forTypeIdentifier: UTType.url.identifier) as? URL {
                    shared.urls.append(url)
                } else if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier),
                          let text = try? await provider.loadItem(forTypeIdentifier: UTType.plainText.identifier) as? String {
                    texts.append(text)
                }
            }
        }
        let joined = texts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }.joined(separator: "\n")
        shared.text = joined.isEmpty ? nil : joined
        return shared
    }

    // MARK: Handing over

    /// Opens the app at `url`. iOS gives a share extension no supported
    /// call for this: `NSExtensionContext.open` is tried first and answers
    /// "no" outside a widget (measured on iOS 26.5). What does work, and what
    /// share extensions that open their own app generally do, is to pass the
    /// address to the application object the extension's view is hosted by,
    /// found by walking up the responder chain. It is a public method called
    /// in a place the SDK does not offer it, so it can stop working in any
    /// iOS release; when it does, the person sees `showCouldNotOpen` and
    /// nothing else breaks. DECISIONS says what this risks at App Review.
    private func open(_ url: URL) async -> Bool {
        if let extensionContext, await extensionContext.open(url) { return true }
        var responder: UIResponder? = self
        while let current = responder {
            if current is UIApplication, current.responds(to: #selector(HostApplication.open(_:options:completionHandler:))) {
                let application = unsafeBitCast(current, to: HostApplication.self)
                let (answers, answer) = AsyncStream<Bool>.makeStream()
                application.open(url, options: [:]) { opened in
                    answer.yield(opened)
                    answer.finish()
                }
                for await opened in answers { return opened }
                return false
            }
            responder = current.next
        }
        return false
    }

    // MARK: When the app could not be opened

    private func showCouldNotOpen() {
        spinner.removeFromSuperview()
        let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? ""
        let message = UILabel()
        message.text = "This link could not be handed to \(name) from here. Open \(name) and search for the show\u{2019}s name."
        message.font = .preferredFont(forTextStyle: .body)
        message.adjustsFontForContentSizeCategory = true
        message.numberOfLines = 0

        let credit = UILabel()
        credit.text = "Queer character data from LezWatch.TV. Schedule data from TVmaze."
        credit.font = .preferredFont(forTextStyle: .footnote)
        credit.adjustsFontForContentSizeCategory = true
        credit.textColor = .secondaryLabel
        credit.numberOfLines = 0

        var configuration = UIButton.Configuration.borderedProminent()
        configuration.title = "Done"
        let done = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
            self?.extensionContext?.completeRequest(returningItems: nil)
        })

        let stack = UIStackView(arrangedSubviews: [message, done, credit])
        stack.axis = .vertical
        stack.spacing = 20
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        view.addSubview(scroll)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -24),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -20),
        ])
        UIAccessibility.post(notification: .screenChanged, argument: message)
    }
}

/// `UIApplication.open(_:options:completionHandler:)`, spelled so that an
/// extension can send it to the application object that hosts it.
@MainActor @objc private protocol HostApplication {
    @objc(openURL:options:completionHandler:)
    func open(_ url: URL, options: [UIApplication.OpenExternalURLOptionsKey: Any], completionHandler: (@MainActor @Sendable (Bool) -> Void)?)
}
