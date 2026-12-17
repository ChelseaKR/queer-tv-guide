import XCTest
@testable import GuideCore

/// Static gates over `ios/`. These fail the build if the product's premise
/// stops being literally true: one host, one URLSession, no third-party
/// code, a privacy manifest that matches the APIs actually used, and the
/// placeholder product name in exactly one place.
final class SourceTreeGuardTests: XCTestCase {
    /// Text files that could carry a URL or an import. `.json` is data the
    /// app only ever hands to `openURL`; it is scanned by `testJSONDataFilesAreNotFetched`
    /// instead of the host gate.
    // "yml" covers `project.yml`: XcodeGen's source of truth for
    // QueerTVGuide.xcodeproj (see the Makefile — `xcodegen generate`
    // regenerates the committed .pbxproj from it). A host or a remote
    // package added there would otherwise reach the real build without
    // ever being scanned, since it isn't Swift, a plist, or the pbxproj
    // itself.
    private static let codeExtensions: Set<String> = ["swift", "plist", "xcprivacy", "xcconfig", "pbxproj", "xcscheme", "xcstrings", "entitlements", "xctestplan", "yml"]

    private static let hostPattern = try! NSRegularExpression(pattern: #"https?://([A-Za-z0-9.-]+)"#)

    /// The plist DOCTYPE line carries a DTD identifier that is never fetched.
    private static let dtdToken = "http://www.apple.com/DTDs/PropertyList-1.0.dtd"

    private func read(_ url: URL) throws -> String {
        try String(contentsOf: url, encoding: .utf8)
    }

    private func swiftFiles() -> [URL] {
        Repo.sourceFiles(extensions: ["swift"])
    }

    private func codeFiles() -> [URL] {
        var files = Repo.sourceFiles(extensions: Self.codeExtensions)
        // Makefile has no extension.
        let makefile = Repo.iosRoot.appendingPathComponent("Makefile")
        if FileManager.default.fileExists(atPath: makefile.path) { files.append(makefile) }
        return files
    }

    // MARK: 1. One host

    /// The one exception to "one host": the App Store review sheet, which
    /// the About screen's "Rate" row hands to the system `openURL`. The app
    /// never fetches it (the URLSession test below still allows exactly one
    /// session, the snapshot's), and it may appear in this one file only.
    static let handOffHosts: [String: String] = ["apps.apple.com": "AppStoreReview.swift"]

    /// Hosts in `text` that this guard refuses for a file named `fileName`.
    static func disallowedHosts(in text: String, fileName: String) -> [String] {
        let text = text.replacingOccurrences(of: dtdToken, with: "")
        let range = NSRange(text.startIndex..., in: text)
        var out: [String] = []
        for m in hostPattern.matches(in: text, range: range) {
            let host = String(text[Range(m.range(at: 1), in: text)!]).lowercased()
            if host == SnapshotEndpoint.host.lowercased() { continue }
            if handOffHosts[host] == fileName { continue }
            out.append(host)
        }
        return out
    }

    func testOnlyTheSnapshotHostAppearsInSource() throws {
        var offenders: [String] = []
        for file in codeFiles() {
            for host in Self.disallowedHosts(in: try read(file), fileName: file.lastPathComponent) {
                offenders.append("\(file.lastPathComponent): \(host)")
            }
        }
        XCTAssertEqual(offenders, [], "hosts other than \(SnapshotEndpoint.host) found in ios/: \(offenders)")
    }

    /// Negative control for the exception above: the App Store host is
    /// refused in any other file, and any other host is refused in that
    /// file. Built with a split scheme so this file holds no URL itself.
    func testTheAppStoreHostIsAllowedInOneFileOnly() {
        let scheme = "https"
        let appStore = "\(scheme)://apps.apple.com/app/id1?action=write-review"
        XCTAssertEqual(Self.disallowedHosts(in: appStore, fileName: "AppStoreReview.swift"), [])
        XCTAssertEqual(Self.disallowedHosts(in: appStore, fileName: "AboutView.swift"), ["apps.apple.com"])
        XCTAssertEqual(Self.disallowedHosts(in: "\(scheme)://example.com/", fileName: "AppStoreReview.swift"), ["example.com"])
        let found = Repo.sourceFiles(extensions: ["swift"]).filter { $0.lastPathComponent == "AppStoreReview.swift" }
        XCTAssertEqual(found.count, 1, "the one file allowed the App Store host must exist, once")
    }

    func testSnapshotEndpointIsHTTPS() {
        XCTAssertEqual(SnapshotEndpoint.url.scheme, "https")
        XCTAssertFalse(SnapshotEndpoint.host.isEmpty)
    }

    // MARK: 2. One URLSession, no other network code

    func testExactlyOneURLSessionConstructionSite() throws {
        var sites: [String] = []
        for file in swiftFiles() where !file.path.contains("/Tests/") && !file.path.contains("Tests/") {
            let text = try read(file)
            for line in text.split(separator: "\n") where line.contains("URLSession(") || line.contains("URLSession.shared") {
                sites.append("\(file.lastPathComponent): \(line.trimmingCharacters(in: .whitespaces))")
            }
        }
        XCTAssertEqual(sites.count, 1, "expected exactly one URLSession construction, found: \(sites)")
        XCTAssertTrue(sites.first?.hasPrefix("SnapshotRefresher.swift") ?? false, "\(sites)")
    }

    /// The one file that may name StoreKit (DECISIONS 0017, accepted): it
    /// imports it for SwiftUI's `requestReview` and nothing else.
    static let storeKitFile = "ReviewRequest.swift"

    /// StoreKit's purchase, product, receipt and store-sheet API. The app
    /// is paid up front (DECISIONS 0003, 0011), so none of it may appear in
    /// any file, the review-request file included.
    static let purchaseTokens = ["SKPaymentQueue", "SKProduct", "SKReceipt", "SKStoreProductViewController", "appStoreReceiptURL", "Product.products", "Product.PurchaseResult", "Transaction.", "AppTransaction", "AppStore.sync", "StoreView", "ProductView", "SubscriptionStoreView", "SKAdNetwork", ".purchase("]

    /// Banned network, web and StoreKit tokens in `text`, for a file named
    /// `fileName`.
    static func bannedTokens(in text: String, fileName: String) -> [String] {
        var banned = ["NWConnection", "NWBrowser", "CFStreamCreatePair", "NSURLConnection", "WKWebView", "SFSafariViewController", "getaddrinfo", "CFSocket", "NSStream", "URLSessionWebSocketTask", "MultipeerConnectivity", "CKContainer", "NSUbiquitousKeyValueStore"] + purchaseTokens
        if fileName != storeKitFile { banned.append("StoreKit") }
        return banned.filter { text.contains($0) }
    }

    func testNoOtherNetworkOrWebPrimitives() throws {
        var offenders: [String] = []
        for file in swiftFiles() where !file.path.contains("Tests/") {
            for token in Self.bannedTokens(in: try read(file), fileName: file.lastPathComponent) {
                offenders.append("\(file.lastPathComponent): \(token)")
            }
        }
        XCTAssertEqual(offenders, [])
    }

    /// Negative controls for the StoreKit allowance: StoreKit is refused in
    /// any other file, and purchase API is refused in that file too.
    func testStoreKitIsAllowedForTheReviewRequestOnly() throws {
        let review = "import StoreKit\n@Environment(\\.requestReview) var requestReview\n"
        XCTAssertEqual(Self.bannedTokens(in: review, fileName: Self.storeKitFile), [])
        XCTAssertEqual(Self.bannedTokens(in: review, fileName: "AboutView.swift"), ["StoreKit"])
        for purchase in ["try await Product.products(for: ids)", "for await update in Transaction.updates {}", "SKPaymentQueue.default()", "let r = Bundle.main.appStoreReceiptURL", "try await product.purchase()"] {
            XCTAssertFalse(Self.bannedTokens(in: purchase, fileName: Self.storeKitFile).isEmpty, "not refused: \(purchase)")
        }
        let found = swiftFiles().filter { $0.lastPathComponent == Self.storeKitFile }
        XCTAssertEqual(found.count, 1, "the review-request file must exist, once")
        let text = try read(XCTUnwrap(found.first))
        XCTAssertTrue(text.contains("import StoreKit"), "the allowance is for importing StoreKit there")
        XCTAssertTrue(text.contains("requestReview"), "the allowance is for requestReview")
    }

    // MARK: 3. No third-party code

    func testImportsAreSystemOrOurs() throws {
        // UserNotifications: Apple's local notification scheduler, for the
        // optional episode reminders. Local only: no push, no server.
        // WidgetKit: Apple's, for the home-screen widget and the app's one
        // call asking it to redraw.
        // StoreKit: in `storeKitFile` only, for the review prompt.
        // AgeAssurance: ours, the vendored app-store age-signal package
        // (ios/AgeAssurance). DeclaredAgeRange and PermissionKit: Apple's,
        // which that package calls to ask Apple for the age range a state
        // law requires; the answer stays in memory. Combine: Apple's, for
        // its ObservableObject session.
        // CoreSpotlight: Apple's, for listing the catalog in Spotlight on
        // the device. AppIntents: Apple's, for the Shortcuts and Siri
        // actions. UniformTypeIdentifiers: Apple's names for "a link" and
        // "text", which the share extension and the Spotlight entries use.
        // None of the three makes a request.
        let allowed: Set<String> = ["Foundation", "SwiftUI", "XCTest", "Observation", "GuideCore", "QueerTVGuide", "PackageDescription", "UIKit", "UserNotifications", "WidgetKit", "AgeAssurance", "DeclaredAgeRange", "PermissionKit", "Combine", "CoreSpotlight", "AppIntents", "UniformTypeIdentifiers"]
        let importLine = try NSRegularExpression(pattern: #"^\s*(?:@testable\s+)?import\s+([A-Za-z_][A-Za-z0-9_]*)"#, options: [.anchorsMatchLines])
        var offenders: [String] = []
        for file in swiftFiles() {
            let text = try read(file)
            for m in importLine.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
                let module = String(text[Range(m.range(at: 1), in: text)!])
                if module == "StoreKit", file.lastPathComponent == Self.storeKitFile { continue }
                if !allowed.contains(module) { offenders.append("\(file.lastPathComponent): import \(module)") }
            }
        }
        XCTAssertEqual(offenders, [], "unexpected imports: \(offenders)")
    }

    func testNoRemotePackagesOrPods() throws {
        for file in Repo.sourceFiles(extensions: ["pbxproj"]) {
            let text = try read(file)
            XCTAssertFalse(text.contains("XCRemoteSwiftPackageReference"), "\(file.lastPathComponent) references a remote package")
            XCTAssertFalse(text.contains("Pods"), "\(file.lastPathComponent) references CocoaPods")
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: Repo.iosRoot.appendingPathComponent("Podfile").path))
        let packageText = try read(Repo.iosRoot.appendingPathComponent("GuideCore/Package.swift"))
        XCTAssertFalse(packageText.contains("dependencies: [\n        .package"), "GuideCore must not depend on other packages")
        XCTAssertFalse(packageText.contains(".package(url"), "GuideCore must not depend on other packages")

        // project.yml is XcodeGen's source of truth for QueerTVGuide.xcodeproj
        // (Makefile: "xcodegen generate regenerates ... from project.yml").
        // A remote package declared there (XcodeGen's `url:` key) would only
        // show up in the .pbxproj scan above after a regenerate; catch it at
        // the source instead. The one legitimate package (GuideCore) uses
        // `path:`, never `url:`.
        let projectYMLText = try read(Repo.iosRoot.appendingPathComponent("project.yml"))
        XCTAssertFalse(projectYMLText.contains("url:"), "project.yml declares a package by url: (remote); only path: (local, like GuideCore) is allowed")
    }

    /// Regression guard for the check above: proves the `url:` substring
    /// test actually matches the shapes XcodeGen's own docs show for a
    /// remote package (quoted, unquoted, with any version-constraint key),
    /// and does not false-positive on the local `path:` syntax GuideCore
    /// legitimately uses.
    func testProjectYMLRemotePackageDetectionCatchesRealisticXcodeGenSyntax() {
        // Built with a split scheme, not a literal "https://…", so this
        // file's own fixture strings don't trip `testOnlyTheSnapshotHostAppearsInSource`
        // (which scans every .swift file, this one included).
        let scheme = "https"
        let remoteExamples = [
            "packages:\n  SomeSDK:\n    url: \(scheme)://example.com/sdk\n    from: 1.0.0\n",
            "packages:\n  SomeSDK:\n    url: \"\(scheme)://example.com/sdk\"\n    exactVersion: 2.1.0\n",
            "packages:\n  SomeSDK:\n    url: git@example.com:sdk.git\n    branch: main\n",
        ]
        for example in remoteExamples {
            XCTAssertTrue(example.contains("url:"), "remote package example should be detected: \(example)")
        }
        let localExample = "packages:\n  GuideCore:\n    path: GuideCore\n"
        XCTAssertFalse(localExample.contains("url:"), "a local path: package must not false-positive")
    }

    /// Regression guard for `testOnlyTheSnapshotHostAppearsInSource`: proves
    /// `project.yml` is actually in the scanned file set, not just that
    /// "yml" is in the extension list (a typo in the enumerator's filter
    /// could still skip it silently).
    func testProjectYMLIsScannedForHosts() {
        XCTAssertTrue(Self.codeExtensions.contains("yml"), "project.yml must be scanned for stray hosts")
        let matches = codeFiles().filter { $0.lastPathComponent == "project.yml" }
        XCTAssertEqual(matches.count, 1, "project.yml must be included in the scanned file set")
    }

    // MARK: 4. Privacy manifest matches reality

    private func manifest() throws -> [String: Any] {
        let data = try Data(contentsOf: Repo.privacyManifest)
        return try XCTUnwrap(PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
    }

    func testPrivacyManifestDeclaresNothingCollectedAndNoTracking() throws {
        let m = try manifest()
        XCTAssertEqual(m["NSPrivacyTracking"] as? Bool, false)
        XCTAssertEqual((m["NSPrivacyTrackingDomains"] as? [Any])?.count, 0)
        XCTAssertEqual((m["NSPrivacyCollectedDataTypes"] as? [Any])?.count, 0)
    }

    func testPrivacyManifestDeclaresExactlyTheRequiredReasonAPIsUsed() throws {
        let m = try manifest()
        let declared = try XCTUnwrap(m["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let declaredCategories = Set(declared.compactMap { $0["NSPrivacyAccessedAPIType"] as? String })

        // What the app source actually touches (tests excluded).
        var text = ""
        for file in swiftFiles() where !file.path.contains("Tests/") { text += try read(file) }

        let usesUserDefaults = text.contains("UserDefaults")
        let usesFileTimestamp = ["creationDate", "modificationDate", "fileModificationDate", "contentModificationDateKey", "creationDateKey", "getattrlist", "fstat(", "stat(", "lstat(", "fstatat("].contains { text.contains($0) }
        let usesBootTime = ["systemUptime", "mach_absolute_time", "mach_continuous_time"].contains { text.contains($0) }
        let usesDiskSpace = ["volumeAvailableCapacity", "volumeTotalCapacity", "statfs(", "fstatfs(", "systemFreeSize", "systemSize"].contains { text.contains($0) }
        let usesKeyboards = text.contains("activeInputModes")

        func expect(_ category: String, _ used: Bool, reasons: [String]) {
            if used {
                XCTAssertTrue(declaredCategories.contains(category), "\(category) is used but not declared in PrivacyInfo.xcprivacy")
                let entry = declared.first { $0["NSPrivacyAccessedAPIType"] as? String == category }
                let got = Set((entry?["NSPrivacyAccessedAPITypeReasons"] as? [String]) ?? [])
                XCTAssertEqual(got, Set(reasons), "\(category) reasons")
            } else {
                XCTAssertFalse(declaredCategories.contains(category), "\(category) is declared but not used; remove it so the manifest stays exact")
            }
        }

        expect("NSPrivacyAccessedAPICategoryUserDefaults", usesUserDefaults, reasons: ["CA92.1"])
        expect("NSPrivacyAccessedAPICategoryFileTimestamp", usesFileTimestamp, reasons: ["C617.1"])
        expect("NSPrivacyAccessedAPICategorySystemBootTime", usesBootTime, reasons: ["35F9.1"])
        expect("NSPrivacyAccessedAPICategoryDiskSpace", usesDiskSpace, reasons: ["E174.1"])
        expect("NSPrivacyAccessedAPICategoryActiveKeyboards", usesKeyboards, reasons: ["3EC4.1"])
        XCTAssertEqual(declaredCategories.count, declared.count, "duplicate category entries")
    }

    /// Reminders are local notifications only. No remote-notification
    /// registration, no push entitlement, no background mode: the app never
    /// gets a device token to send anywhere.
    func testRemindersAreLocalOnly() throws {
        var text = ""
        for file in swiftFiles() where !file.path.contains("Tests/") { text += try read(file) }
        for token in ["registerForRemoteNotifications", "UNNotificationServiceExtension", "didRegisterForRemoteNotificationsWithDeviceToken", "PKPushRegistry"] {
            XCTAssertFalse(text.contains(token), "\(token) would reach a push server")
        }
        for file in Repo.sourceFiles(extensions: ["entitlements", "plist", "xcconfig", "yml"]) {
            let body = try read(file)
            XCTAssertFalse(body.contains("aps-environment"), "\(file.lastPathComponent) asks for push")
            XCTAssertFalse(body.contains("remote-notification"), "\(file.lastPathComponent) asks for a remote-notification background mode")
        }
    }

    /// The widget extension is its own bundle with its own manifest. It
    /// reads one local file and calls no required-reason API, so it
    /// declares nothing at all.
    func testWidgetPrivacyManifestDeclaresNothing() throws {
        let url = Repo.iosRoot.appendingPathComponent("QueerTVGuideWidgets/PrivacyInfo.xcprivacy")
        let m = try XCTUnwrap(PropertyListSerialization.propertyList(from: try Data(contentsOf: url), format: nil) as? [String: Any])
        XCTAssertEqual(m["NSPrivacyTracking"] as? Bool, false)
        XCTAssertEqual((m["NSPrivacyTrackingDomains"] as? [Any])?.count, 0)
        XCTAssertEqual((m["NSPrivacyCollectedDataTypes"] as? [Any])?.count, 0)
        XCTAssertEqual((m["NSPrivacyAccessedAPITypes"] as? [Any])?.count, 0)

        var text = ""
        for file in swiftFiles() where file.path.contains("/QueerTVGuideWidgets/") { text += try read(file) }
        XCTAssertFalse(text.isEmpty, "no widget source was read")
        for token in ["UserDefaults", "URLSession", "URL(string: \"http", "modificationDate", "creationDate", "systemUptime"] {
            XCTAssertFalse(text.contains(token), "the widget uses \(token); declare it or remove it")
        }
    }

    /// The share extension is its own bundle with its own manifest. It
    /// reads what was shared into memory, hands it to the app and closes,
    /// so it declares nothing, and it has nowhere to keep or send a link:
    /// no network call, no stored setting, no file, no pasteboard, no
    /// shared container and no entitlement at all.
    func testShareExtensionDeclaresNothingAndKeepsNothing() throws {
        let root = Repo.iosRoot.appendingPathComponent("QueerTVGuideShare")
        let url = root.appendingPathComponent("PrivacyInfo.xcprivacy")
        let m = try XCTUnwrap(PropertyListSerialization.propertyList(from: try Data(contentsOf: url), format: nil) as? [String: Any])
        XCTAssertEqual(m["NSPrivacyTracking"] as? Bool, false)
        XCTAssertEqual((m["NSPrivacyTrackingDomains"] as? [Any])?.count, 0)
        XCTAssertEqual((m["NSPrivacyCollectedDataTypes"] as? [Any])?.count, 0)
        XCTAssertEqual((m["NSPrivacyAccessedAPITypes"] as? [Any])?.count, 0)

        var text = ""
        for file in swiftFiles() where file.path.contains("/QueerTVGuideShare/") { text += try read(file) }
        XCTAssertFalse(text.isEmpty, "no share extension source was read")
        XCTAssertEqual(Self.keepingOrSendingTokens(in: text), [])
        XCTAssertTrue(text.contains("ShareIntake.handoffURL(for:"), "the extension hands over through the app's own scheme")

        XCTAssertEqual(Repo.sourceFiles(extensions: ["entitlements"]).filter { $0.path.contains("/QueerTVGuideShare/") }, [], "the share extension needs no entitlement")
        let project = try read(Repo.iosRoot.appendingPathComponent("project.yml"))
        let target = try XCTUnwrap(project.range(of: "\n  QueerTVGuideShare:\n"))
        let end = project.range(of: "\n  QueerTVGuideTests:\n", range: target.upperBound..<project.endIndex)?.lowerBound ?? project.endIndex
        let definition = String(project[target.upperBound..<end])
        XCTAssertFalse(definition.contains("entitlements"), "the share extension target declares entitlements")
        XCTAssertFalse(definition.contains("application-groups"))
        // What it is offered for: one web link, or text. Never everything.
        XCTAssertTrue(definition.contains("NSExtensionActivationSupportsWebURLWithMaxCount: 1"))
        XCTAssertTrue(definition.contains("NSExtensionActivationSupportsText: true"))
        for wider in ["NSExtensionActivationSupportsImageWithMaxCount", "NSExtensionActivationSupportsFileWithMaxCount", "NSExtensionActivationSupportsMovieWithMaxCount", "NSExtensionActivationSupportsAttachmentsWithMaxCount", "NSExtensionActivationRule: TRUEPREDICATE", "NSExtensionJavaScriptPreprocessingFile"] {
            XCTAssertFalse(definition.contains(wider), "the share extension asks for \(wider)")
        }
    }

    /// Anything in `text` that could keep a shared link or send it on.
    static func keepingOrSendingTokens(in text: String) -> [String] {
        ["URLSession", "URLRequest", "UserDefaults", "@AppStorage", "FileManager", ".write(", "UIPasteboard", "SecItem", "NSUbiquitous", "containerURL", "CSSearchable", "NSUserActivity", "os_log", "Logger(", "print(", "NSLog", "modificationDate", "creationDate", "systemUptime"].filter { text.contains($0) }
    }

    /// Negative control: each way of keeping or sending a link is caught.
    func testControlAShareExtensionThatKeepsOrSendsALinkIsCaught() {
        XCTAssertEqual(Self.keepingOrSendingTokens(in: "let shared = await read(items)\nextensionContext?.completeRequest(returningItems: nil)\n"), [])
        for line in ["UserDefaults.standard.set(url, forKey: \"last\")", "try data.write(to: file)", "URLSession.shared.data(from: url)", "UIPasteboard.general.url = url", "print(url)", "FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)"] {
            XCTAssertFalse(Self.keepingOrSendingTokens(in: line).isEmpty, "not caught: \(line)")
        }
    }

    /// The app is opened from outside through three doors: its own address
    /// scheme (the share extension), a Spotlight entry, and an App Intent.
    /// Each ends in `AppModel.open`, which takes an id or search words; the
    /// shared link is matched and dropped, never stored.
    func testASharedLinkIsNotStoredByTheApp() throws {
        let model = try read(Repo.iosRoot.appendingPathComponent("QueerTVGuide/App/AppModel.swift"))
        let start = try XCTUnwrap(model.range(of: "func openShared(_ url: URL) async {"))
        let end = try XCTUnwrap(model.range(of: "\n    }\n", range: start.upperBound..<model.endIndex))
        let body = String(model[start.upperBound..<end.lowerBound])
        XCTAssertTrue(body.contains("CatalogRoute.route(forHandoff: url, in: snapshot)"))
        XCTAssertEqual(Self.keepingOrSendingTokens(in: body), [])
        XCTAssertFalse(body.contains("favorites"), "a shared link never touches favorites")
        // The one address scheme, declared once, and no universal links
        // (which would need an associated-domains entitlement and a host).
        let project = try read(Repo.iosRoot.appendingPathComponent("project.yml"))
        XCTAssertEqual(project.components(separatedBy: "CFBundleURLSchemes").count - 1, 1)
        XCTAssertTrue(project.contains("              - \(ShareIntake.handoffScheme)\n"))
        for file in Repo.sourceFiles(extensions: ["entitlements", "yml"]) {
            XCTAssertFalse(try read(file).contains("associated-domains"), "\(file.lastPathComponent) asks for universal links")
        }
    }

    /// An App Intent hands back nothing: no value, no dialog and no snippet,
    /// so nothing sealed can be spoken by Siri or shown in Shortcuts. Every
    /// one opens the app, where the answer is closed until it is tapped.
    func testAppIntentsReturnNothingAndOpenTheApp() throws {
        let text = try read(Repo.iosRoot.appendingPathComponent("QueerTVGuide/App/CatalogIntents.swift"))
        XCTAssertEqual(Self.intentLeaks(in: text), [])
        let intents = text.components(separatedBy: ": AppIntent {").count - 1
        XCTAssertEqual(intents, 3, "OpenShowIntent, OpenCharacterIntent, LookUpSharedTextIntent")
        XCTAssertEqual(text.components(separatedBy: "static var openAppWhenRun: Bool { true }").count - 1, intents)
        XCTAssertEqual(text.components(separatedBy: "return .result()\n").count - 1, intents)
        XCTAssertEqual(text.components(separatedBy: "-> some IntentResult {").count - 1, intents, "an intent's result carries no value or dialog")
        // Entities show the catalog's own name and facts line.
        XCTAssertEqual(text.components(separatedBy: "SpotlightCatalog.entry(for:").count - 1, 2)
    }

    /// Anything in an intents file that could say or show an answer, or
    /// that reads what a person follows.
    static func intentLeaks(in text: String) -> [String] {
        ["ProvidesDialog", "ReturnsValue", "ShowsSnippetView", "IntentDialog(", "dialog:", "Presentation.death", "showDeaths", "deathsSummary", "deathPlacement", ".death", "cliches", "tropes", "favorites", "FavoritesStore", "IndexedEntity", "donate("].filter { text.contains($0) }
    }

    func testControlAnIntentThatSpeaksAnAnswerIsCaught() {
        XCTAssertEqual(Self.intentLeaks(in: "func perform() async throws -> some IntentResult {\n    return .result()\n}\n"), [])
        for line in ["func perform() async throws -> some IntentResult & ProvidesDialog {", "return .result(dialog: \"Yes\")", "let line = Presentation.death(character.death, name: name)", "let starred = model.favorites.entries"] {
            XCTAssertFalse(Self.intentLeaks(in: line).isEmpty, "not caught: \(line)")
        }
    }

    // MARK: 5. The product name lives in three places that agree

    // This guard file necessarily names the product, the old placeholder
    // and the rejected name in its own source (to describe what it's
    // checking for), so it excludes itself from the scans below — every
    // other file in ios/ is still checked without exception.
    private static let thisFileName = "SourceTreeGuardTests.swift"

    /// DECISIONS 0006. The Swift constant and the home-screen display name.
    static let productName = "Queer Frame"

    private func scannedFiles() -> [URL] {
        var files = codeFiles()
        files += Repo.sourceFiles(extensions: ["json", "md", "strings"])
        return files.filter { $0.lastPathComponent != Self.thisFileName }
    }

    func testProductNameIsSpelledOutInExactlyTheTwoPlacesThatNameTheApp() throws {
        var hits: [String] = []
        for file in scannedFiles() {
            let n = try read(file).components(separatedBy: Self.productName).count - 1
            if n > 0 { hits.append("\(file.lastPathComponent) ×\(n)") }
        }
        // Share.xcconfig: the share extension's display name, which is what
        // the share sheet shows under the app's icon.
        XCTAssertEqual(Set(hits), ["AppIdentity.swift ×1", "Product.xcconfig ×1", "Share.xcconfig ×1"], "the product name must be spelled out only in AppIdentity.swift and as CFBundleDisplayName in Product.xcconfig and Share.xcconfig; found: \(hits)")
    }

    func testDisplayNameAndAppIdentityAgree() throws {
        let identity = try read(Repo.iosRoot.appendingPathComponent("QueerTVGuide/App/AppIdentity.swift"))
        XCTAssertTrue(identity.contains("static let displayName = \"\(Self.productName)\""), "AppIdentity.displayName is not the product name")
        let product = try read(Repo.iosRoot.appendingPathComponent("Config/Product.xcconfig"))
        XCTAssertTrue(product.split(separator: "\n").contains { $0.trimmingCharacters(in: .whitespaces) == "INFOPLIST_KEY_CFBundleDisplayName = \(Self.productName)" }, "CFBundleDisplayName is not the product name")
        let share = try read(Repo.iosRoot.appendingPathComponent("Config/Share.xcconfig"))
        XCTAssertTrue(share.split(separator: "\n").contains { $0.trimmingCharacters(in: .whitespaces) == "INFOPLIST_KEY_CFBundleDisplayName = \(Self.productName)" }, "the share sheet would not show the product name")
    }

    func testTheOldPlaceholderNameIsGone() throws {
        let placeholder = "Queer TV Guide"
        var hits: [String] = []
        for file in scannedFiles() {
            if try read(file).contains(placeholder) { hits.append(file.lastPathComponent) }
        }
        XCTAssertEqual(hits, [], "the working placeholder name is still user-visible in: \(hits)")
    }

    func testTheWordSignalIsNotUsedAsAName() throws {
        // DECISIONS 0004/0006: never "Signal". (A fixture episode title is data, not a name; the check is on code files.)
        for file in codeFiles() where file.lastPathComponent != Self.thisFileName {
            let text = try read(file)
            XCTAssertFalse(text.contains("\"Signal\""), "\(file.lastPathComponent) uses the rejected name")
        }
    }

    // MARK: 6. Data files are never fetched

    func testJSONDataFilesAreNotFetched() throws {
        // The only JSON the app parses from the network is the snapshot body
        // returned by the one GET; every other .json in ios/ is a bundled
        // resource read with Data(contentsOf: <file URL>).
        var text = ""
        for file in swiftFiles() where !file.path.contains("Tests/") { text += try read(file) }
        XCTAssertFalse(text.contains("Data(contentsOf: URL(string:"), "a URL(string:) fed to Data(contentsOf:) is a hidden network fetch")
    }
}
