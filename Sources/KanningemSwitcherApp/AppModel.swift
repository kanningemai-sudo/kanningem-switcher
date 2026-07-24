import AppKit
import Combine
import Foundation
import SwitcherCore
import SwitcherLocalization

@MainActor
final class AppModel: ObservableObject {
  @Published var language: AppLanguage {
    didSet {
      defaults.set(language.rawValue, forKey: Keys.language)
      diagnosticsText = eventTapController.diagnosticsSnapshot().summary(
        using: strings
      )
    }
  }
  @Published var isEnabled: Bool {
    didSet {
      defaults.set(isEnabled, forKey: Keys.isEnabled)
      applyRuntimeState()
    }
  }
  @Published var threshold: Double {
    didSet {
      defaults.set(threshold, forKey: Keys.threshold)
    }
  }
  @Published private(set) var permissions: PermissionStatus
  @Published private(set) var correctionsCount: Int
  @Published private(set) var diagnosticsText: String
  @Published private(set) var userWords: [String]
  @Published private(set) var excludedBundleIDs: [String]
  @Published var newUserWord = ""
  @Published var newExcludedBundleID = ""
  @Published private var status = Status.key(.initializing)
  @Published private var latestCorrection: String?

  private let defaults = UserDefaults.standard
  private let permissionManager = PermissionManager()
  private let dictionaryStore: UserDictionaryStore
  private let engine: CorrectionEngine
  private var permissionTimer: Timer?

  private lazy var eventTapController: EventTapController = {
    let controller = EventTapController(engine: engine)
    controller.userWordsProvider = { [weak self] in
      Set(self?.userWords ?? [])
    }
    controller.excludedBundleIDsProvider = { [weak self] in
      Set(self?.excludedBundleIDs ?? [])
    }
    controller.thresholdProvider = { [weak self] in
      self?.threshold ?? 2.0
    }
    controller.correctionHandler = { [weak self] decision in
      Task { @MainActor in
        self?.recordCorrection(decision)
      }
    }
    controller.statusHandler = { [weak self] message in
      Task { @MainActor in
        self?.status = .key(message)
      }
    }
    return controller
  }()

  init() {
    let storedLanguage =
      UserDefaults.standard.string(forKey: Keys.language)
      .flatMap(AppLanguage.init(rawValue:)) ?? .system
    language = storedLanguage
    diagnosticsText = AppStrings(language: storedLanguage).text(
      .diagnosticsStarting
    )

    dictionaryStore = UserDictionaryStore()
    userWords = dictionaryStore.words.sorted()

    let defaultExclusions = Self.defaultExcludedBundleIDs
    let persistedExclusions = UserDefaults.standard.stringArray(
      forKey: Keys.excludedBundleIDs
    )
    excludedBundleIDs = (persistedExclusions ?? defaultExclusions).sorted()

    isEnabled =
      UserDefaults.standard.object(forKey: Keys.isEnabled) == nil
      ? true
      : UserDefaults.standard.bool(forKey: Keys.isEnabled)
    let storedThreshold = UserDefaults.standard.double(forKey: Keys.threshold)
    let initialThreshold = storedThreshold == 0 ? 2.0 : storedThreshold
    threshold = initialThreshold
    correctionsCount = UserDefaults.standard.integer(
      forKey: Keys.correctionsCount
    )
    permissions = permissionManager.currentStatus()

    do {
      engine = CorrectionEngine(
        lexicon: try FrequencyLexicon.bundled(),
        threshold: initialThreshold
      )
    } catch {
      engine = CorrectionEngine(
        lexicon: FrequencyLexicon(english: [:], russian: [:]),
        threshold: initialThreshold
      )
      status = .dictionaryLoadError(error.localizedDescription)
    }

    permissionTimer = Timer.scheduledTimer(
      withTimeInterval: 1.0,
      repeats: true
    ) { [weak self] _ in
      Task { @MainActor in
        self?.refreshPermissions()
      }
    }

    DispatchQueue.main.async { [weak self] in
      self?.applyRuntimeState()
    }
  }

  deinit {
    permissionTimer?.invalidate()
  }

  var isRuntimeActive: Bool {
    isEnabled && permissions.allGranted && eventTapController.isRunning
  }

  var strings: AppStrings {
    AppStrings(language: language)
  }

  var statusMessage: String {
    status.message(using: strings)
  }

  var correctionsSummary: String {
    strings.correctionsSummary(
      count: correctionsCount,
      latest: latestCorrection
    )
  }

  func requestAccessibility() {
    permissionManager.requestAccessibility()
    status = .key(.confirmAccessibility)
  }

  func requestInputMonitoring() {
    permissionManager.requestInputMonitoring()
    status = .key(.confirmInputMonitoring)
  }

  func requestEventPosting() {
    permissionManager.requestEventPosting()
    status = .key(.confirmEventPosting)
  }

  func openAccessibilitySettings() {
    permissionManager.openAccessibilitySettings()
  }

  func openInputMonitoringSettings() {
    permissionManager.openInputMonitoringSettings()
  }

  func addUserWord() {
    do {
      if try dictionaryStore.add(newUserWord) {
        userWords = dictionaryStore.words.sorted()
      }
      newUserWord = ""
    } catch {
      status = .dictionarySaveError(error.localizedDescription)
    }
  }

  func removeUserWord(_ word: String) {
    do {
      try dictionaryStore.remove(word)
      userWords = dictionaryStore.words.sorted()
    } catch {
      status = .dictionarySaveError(error.localizedDescription)
    }
  }

  func addExcludedBundleID() {
    let value = newExcludedBundleID.trimmingCharacters(
      in: .whitespacesAndNewlines
    )
    guard !value.isEmpty, !excludedBundleIDs.contains(value) else {
      return
    }
    excludedBundleIDs.append(value)
    excludedBundleIDs.sort()
    persistExclusions()
    newExcludedBundleID = ""
  }

  func removeExcludedBundleID(_ bundleID: String) {
    excludedBundleIDs.removeAll { $0 == bundleID }
    persistExclusions()
  }

  func quit() {
    NSApplication.shared.terminate(nil)
  }

  private func refreshPermissions() {
    diagnosticsText = eventTapController.diagnosticsSnapshot().summary(
      using: strings
    )
    defaults.set(diagnosticsText, forKey: Keys.runtimeDiagnostics)

    let newStatus = permissionManager.currentStatus()
    guard newStatus != permissions else {
      return
    }
    permissions = newStatus
    applyRuntimeState()
  }

  private func applyRuntimeState() {
    guard isEnabled else {
      eventTapController.stop(reportStatus: false)
      status = .key(.autocorrectionDisabled)
      return
    }
    guard permissions.allGranted else {
      eventTapController.stop(reportStatus: false)
      status = .key(.permissionsNeeded)
      return
    }
    _ = eventTapController.start()
  }

  private func recordCorrection(_ decision: CorrectionDecision) {
    correctionsCount += 1
    defaults.set(correctionsCount, forKey: Keys.correctionsCount)
    let correction = "\(decision.original) → \(decision.replacement)"
    latestCorrection = correction
    status = .corrected(correction)
  }

  private func persistExclusions() {
    defaults.set(excludedBundleIDs, forKey: Keys.excludedBundleIDs)
  }

  private enum Keys {
    static let language = "language"
    static let isEnabled = "isEnabled"
    static let threshold = "threshold"
    static let correctionsCount = "correctionsCount"
    static let excludedBundleIDs = "excludedBundleIDs"
    static let runtimeDiagnostics = "runtimeDiagnostics"
  }

  private enum Status {
    case key(AppStringKey)
    case corrected(String)
    case dictionaryLoadError(String)
    case dictionarySaveError(String)

    func message(using strings: AppStrings) -> String {
      switch self {
      case .key(let key):
        return strings.text(key)
      case .corrected(let correction):
        return strings.correctedStatus(correction)
      case .dictionaryLoadError(let detail):
        return strings.dictionaryLoadError(detail)
      case .dictionarySaveError(let detail):
        return strings.dictionarySaveError(detail)
      }
    }
  }

  private static let defaultExcludedBundleIDs = [
    "com.1password.1password",
    "com.apple.KeychainAccess",
    "com.apple.Passwords",
    "com.apple.SecurityAgent",
    "com.apple.loginwindow",
    "com.bitwarden.desktop",
    "com.keepassxc.keepassxc",
  ]
}
