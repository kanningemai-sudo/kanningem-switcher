import AppKit
import Combine
import Foundation
import SwitcherCore

@MainActor
final class AppModel: ObservableObject {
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
  @Published private(set) var statusMessage = "Инициализация…"
  @Published private(set) var correctionsCount: Int
  @Published private(set) var lastCorrectionText = "Пока исправлений нет"
  @Published private(set) var diagnosticsText = "Диагностика запускается…"
  @Published private(set) var userWords: [String]
  @Published private(set) var excludedBundleIDs: [String]
  @Published var newUserWord = ""
  @Published var newExcludedBundleID = ""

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
        self?.statusMessage = message
      }
    }
    return controller
  }()

  init() {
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
      statusMessage = "Ошибка словаря: \(error.localizedDescription)"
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

  func requestAccessibility() {
    permissionManager.requestAccessibility()
    statusMessage = "Подтвердите Accessibility в настройках macOS."
  }

  func requestInputMonitoring() {
    permissionManager.requestInputMonitoring()
    statusMessage = "Подтвердите Input Monitoring в настройках macOS."
  }

  func requestEventPosting() {
    permissionManager.requestEventPosting()
    statusMessage = "Подтвердите управление вводом в настройках macOS."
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
      statusMessage = "Не удалось сохранить словарь: \(error.localizedDescription)"
    }
  }

  func removeUserWord(_ word: String) {
    do {
      try dictionaryStore.remove(word)
      userWords = dictionaryStore.words.sorted()
    } catch {
      statusMessage = "Не удалось сохранить словарь: \(error.localizedDescription)"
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
    diagnosticsText = eventTapController.diagnosticsSnapshot().summary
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
      statusMessage = "Автокоррекция отключена пользователем."
      return
    }
    guard permissions.allGranted else {
      eventTapController.stop(reportStatus: false)
      statusMessage = "Нужны разрешения Accessibility и Input Monitoring."
      return
    }
    _ = eventTapController.start()
  }

  private func recordCorrection(_ decision: CorrectionDecision) {
    correctionsCount += 1
    defaults.set(correctionsCount, forKey: Keys.correctionsCount)
    lastCorrectionText = "\(decision.original) → \(decision.replacement)"
    statusMessage = "Исправлено: \(lastCorrectionText)"
  }

  private func persistExclusions() {
    defaults.set(excludedBundleIDs, forKey: Keys.excludedBundleIDs)
  }

  private enum Keys {
    static let isEnabled = "isEnabled"
    static let threshold = "threshold"
    static let correctionsCount = "correctionsCount"
    static let excludedBundleIDs = "excludedBundleIDs"
    static let runtimeDiagnostics = "runtimeDiagnostics"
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
