import AgeAssurance
import CoreSpotlight
import SwiftUI

@main
struct QueerTVGuideApp: App {
    @State private var model = AppModel.shared
    @Environment(\.scenePhase) private var scenePhase
    /// This launch's app-store age signal, in memory only. See
    /// `AgeAssuranceSettings.swift`; nothing reads it but the session.
    @StateObject private var ageAssurance = AppAgeAssurance.makeSession()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(model)
                // Contrast-checked tint for every link, button and row
                // (Views/Components/AccessibleStyle.swift).
                .tint(.accessibleAccent)
                .task {
                    // Counts this launch for the rating prompt's timing
                    // (never the first launch; ReviewPromptPolicy).
                    model.reviewPrompt.recordLaunch(hasFavorites: !model.favorites.entries.isEmpty)
                    await model.loadInitial()
                    UpNextPublisher.publish(model)
                    await model.refresh()
                    UpNextPublisher.publish(model)
                    await ReminderScheduler.reschedule(model)
                    // The catalog's names for Spotlight, on this device
                    // only, after everything the screens wait for.
                    await SpotlightIndexer.index(model.snapshot)
                }
                // "Share" from another app: the share extension hands the
                // link over in an address of the app's own scheme.
                .onOpenURL { url in
                    Task { await model.openShared(url) }
                }
                // A show or character picked in Spotlight.
                .onContinueUserActivity(CSSearchableItemActionType) { activity in
                    guard let identifier = activity.userInfo?[CSSearchableItemActivityIdentifier] as? String else { return }
                    Task { await model.openSpotlightItem(identifier) }
                }
                .task {
                    // "When the application is downloaded and launched."
                    await ageAssurance.requestOnLaunch()
                }
                // The widget's copy of the favorites' next episodes is
                // rewritten as the app leaves the foreground, so a star
                // added or removed anywhere reaches the home screen. Episode
                // reminders (only if the user turned them on) follow the
                // favorites the same way.
                .onChange(of: scenePhase) { _, phase in
                    if phase != .active {
                        UpNextPublisher.publish(model)
                        Task { await ReminderScheduler.reschedule(model) }
                    }
                }
                // An app left in the background for days comes back with
                // its data's age re-read, so a snapshot that went stale
                // meanwhile says so (DG-04), and, when that data is more than
                // ForegroundRefreshGate.staleAfter old, looks for new data
                // once in the background: the same single GET as at launch.
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { Task { await model.refreshIfStaleOnReturn() } }
                }
        }
    }
}

struct RootTabView: View {
    /// The first-run screen shows until it is finished or skipped once.
    /// Read once at launch and then held here, so a launch argument that
    /// sets the key (UI tests) decides the start without pinning it.
    @State private var onboardingSeen = UserDefaults.standard.bool(forKey: OnboardingView.seenKey)
    @State private var tab = Tab.search
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    enum Tab: Hashable {
        case search, favorites, about
    }

    var body: some View {
        if onboardingSeen {
            tabs
        } else {
            // The catalog loads behind it (QueerTVGuideApp's task), so
            // Search is ready when the reader is.
            OnboardingView(finish: {
                UserDefaults.standard.set(true, forKey: OnboardingView.seenKey)
                withAnimation(reduceMotion ? nil : .default) { onboardingSeen = true }
            })
        }
    }

    private var tabs: some View {
        TabView(selection: $tab) {
            SearchView()
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(Tab.search)
            FavoritesView()
                .tabItem { Label("Favorites", systemImage: "star") }
                .tag(Tab.favorites)
            AboutView()
                .tabItem { Label("About", systemImage: "info.circle") }
                .tag(Tab.about)
        }
        // A screen asked for from outside the app opens on Search.
        .onChange(of: model.pendingRoute, initial: true) { _, pending in
            if pending != nil { tab = .search }
        }
        // Every scroll view and labeled value in every tab
        // (AccessibleStyle.swift).
        .legibleScrollEdges()
        .labeledContentStyle(SubduedValueLabeledContentStyle())
        .reduceMotionRespected()
    }
}
