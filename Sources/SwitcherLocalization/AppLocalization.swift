import Foundation

public enum AppLanguage: String, Codable, CaseIterable, Identifiable, Sendable {
  case system
  case english
  case russian

  public var id: String {
    rawValue
  }

  public func resolved(
    preferredLanguages: [String] = Locale.preferredLanguages
  ) -> AppLanguage {
    switch self {
    case .english, .russian:
      return self
    case .system:
      let primary = preferredLanguages.first?.lowercased() ?? "en"
      return primary.hasPrefix("ru") ? .russian : .english
    }
  }
}

public enum AppStringKey: CaseIterable, Sendable {
  case subtitle
  case interfaceLanguage
  case languageSystem
  case languageEnglish
  case languageRussian
  case enabled
  case macOSPermissions
  case permissionsExplanation
  case accessibility
  case inputMonitoring
  case eventPosting
  case request
  case openAccessibility
  case openInputMonitoring
  case behavior
  case automaticCorrection
  case confidenceThreshold
  case undoHint
  case userDictionary
  case userDictionaryExplanation
  case userWordPlaceholder
  case add
  case emptyUserDictionary
  case applicationExclusions
  case exclusionsExplanation
  case bundleIdentifierPlaceholder
  case emptyExclusions
  case privacy
  case privacyExplanation
  case granted
  case menuAutocorrection
  case menuUndo
  case settings
  case quit
  case initializing
  case noCorrections
  case diagnosticsStarting
  case confirmAccessibility
  case confirmInputMonitoring
  case confirmEventPosting
  case autocorrectionDisabled
  case permissionsNeeded
  case eventTapCreationFailed
  case autocorrectionActive
  case autocorrectionPaused
  case lastCorrectionUndone
  case input
  case buffer
  case boundaries
  case corrections
  case protected
  case excluded
  case restarts
  case field
  case protectedField
  case normalField
  case delivery
  case deliveryNotStarted
  case temporaryClipboard
  case clipboardUnavailable
  case unicodePostToPid
}

public enum DeliveryMethod: Equatable, Sendable {
  case notStarted
  case temporaryClipboard(bundleIdentifier: String)
  case clipboardUnavailable(bundleIdentifier: String)
  case unicodePostToPid(bundleIdentifier: String)
}

public struct AppStrings: Sendable {
  public let selectedLanguage: AppLanguage
  public let resolvedLanguage: AppLanguage

  public init(
    language: AppLanguage,
    preferredLanguages: [String] = Locale.preferredLanguages
  ) {
    selectedLanguage = language
    resolvedLanguage = language.resolved(preferredLanguages: preferredLanguages)
  }

  public var localeIdentifier: String {
    resolvedLanguage == .russian ? "ru_RU" : "en_US"
  }

  public func text(_ key: AppStringKey) -> String {
    let pair: (english: String, russian: String)
    switch key {
    case .subtitle:
      pair = (
        "Local automatic RU ↔ EN correction",
        "Локальная автоматическая коррекция RU ↔ EN"
      )
    case .interfaceLanguage:
      pair = ("Interface language", "Язык интерфейса")
    case .languageSystem:
      pair = ("System", "Системный")
    case .languageEnglish:
      pair = ("English", "Английский")
    case .languageRussian:
      pair = ("Russian", "Русский")
    case .enabled:
      pair = ("Enabled", "Включено")
    case .macOSPermissions:
      pair = ("1. macOS permissions", "1. Разрешения macOS")
    case .permissionsExplanation:
      pair = (
        "The app needs only the system permissions required to observe the keyboard and safely replace a mistyped word.",
        "Приложению нужны только системные разрешения для чтения клавиатуры и безопасной замены ошибочного слова."
      )
    case .accessibility:
      pair = ("Accessibility", "Универсальный доступ")
    case .inputMonitoring:
      pair = ("Input Monitoring", "Мониторинг ввода")
    case .eventPosting:
      pair = ("Event Posting", "Управление вводом")
    case .request:
      pair = ("Request", "Запросить")
    case .openAccessibility:
      pair = ("Open Accessibility", "Открыть Универсальный доступ")
    case .openInputMonitoring:
      pair = ("Open Input Monitoring", "Открыть Мониторинг ввода")
    case .behavior:
      pair = ("2. Behavior", "2. Поведение")
    case .automaticCorrection:
      pair = ("Automatic correction", "Автоматическая коррекция")
    case .confidenceThreshold:
      pair = ("Confidence threshold", "Порог уверенности")
    case .undoHint:
      pair = (
        "Undo the latest correction: ⌥⌘Z (within 15 seconds)",
        "Отмена последней коррекции: ⌥⌘Z (в течение 15 секунд)"
      )
    case .userDictionary:
      pair = ("3. User dictionary", "3. Пользовательский словарь")
    case .userDictionaryExplanation:
      pair = (
        "Added words are treated as correct and are never changed. They are stored only on this Mac.",
        "Добавленные слова считаются правильными и никогда не исправляются. Они хранятся только на этом Mac."
      )
    case .userWordPlaceholder:
      pair = ("For example: RainBrain", "Например: RainBrain")
    case .add:
      pair = ("Add", "Добавить")
    case .emptyUserDictionary:
      pair = (
        "The user dictionary is empty",
        "Пользовательский словарь пока пуст"
      )
    case .applicationExclusions:
      pair = ("4. Application exclusions", "4. Исключения приложений")
    case .exclusionsExplanation:
      pair = (
        "Input is not buffered in excluded apps. Password managers are excluded by default.",
        "В исключённых приложениях ввод не буферизуется. Менеджеры паролей уже добавлены по умолчанию."
      )
    case .bundleIdentifierPlaceholder:
      pair = (
        "Bundle ID, for example com.example.app",
        "Bundle ID, например com.example.app"
      )
    case .emptyExclusions:
      pair = ("No exclusions", "Исключений нет")
    case .privacy:
      pair = ("Privacy", "Приватность")
    case .privacyExplanation:
      pair = (
        "No network, telemetry, ads, or subscriptions. The Russian dictionary and morphology rules are built in. Only the current word (up to 64 characters) is kept in memory; protected fields and excluded apps are skipped.",
        "Никакой сети, телеметрии, рекламы и подписок. Русский словарь и морфологические правила встроены. В памяти находится только текущее слово (до 64 символов); защищённые поля и исключённые приложения пропускаются."
      )
    case .granted:
      pair = ("Granted", "Разрешено")
    case .menuAutocorrection:
      pair = ("Autocorrection", "Автокоррекция")
    case .menuUndo:
      pair = (
        "⌥⌘Z — undo the latest correction",
        "⌥⌘Z — отменить последнее исправление"
      )
    case .settings:
      pair = ("Settings…", "Настройки…")
    case .quit:
      pair = ("Quit Kanningem Switcher", "Завершить Kanningem Switcher")
    case .initializing:
      pair = ("Initializing…", "Инициализация…")
    case .noCorrections:
      pair = ("No corrections yet", "Пока исправлений нет")
    case .diagnosticsStarting:
      pair = ("Diagnostics are starting…", "Диагностика запускается…")
    case .confirmAccessibility:
      pair = (
        "Confirm Accessibility in macOS System Settings.",
        "Подтвердите «Универсальный доступ» в настройках macOS."
      )
    case .confirmInputMonitoring:
      pair = (
        "Confirm Input Monitoring in macOS System Settings.",
        "Подтвердите «Мониторинг ввода» в настройках macOS."
      )
    case .confirmEventPosting:
      pair = (
        "Confirm permission to control input in macOS System Settings.",
        "Подтвердите управление вводом в настройках macOS."
      )
    case .autocorrectionDisabled:
      pair = (
        "Autocorrection is disabled by the user.",
        "Автокоррекция отключена пользователем."
      )
    case .permissionsNeeded:
      pair = (
        "Accessibility and Input Monitoring permissions are required.",
        "Нужны разрешения «Универсальный доступ» и «Мониторинг ввода»."
      )
    case .eventTapCreationFailed:
      pair = (
        "Could not create the Event Tap. Check macOS permissions.",
        "Не удалось создать Event Tap: проверьте разрешения macOS."
      )
    case .autocorrectionActive:
      pair = ("Autocorrection is active.", "Автокоррекция активна.")
    case .autocorrectionPaused:
      pair = ("Autocorrection is paused.", "Автокоррекция приостановлена.")
    case .lastCorrectionUndone:
      pair = (
        "The latest autocorrection was undone.",
        "Последняя автокоррекция отменена."
      )
    case .input:
      pair = ("Input", "Ввод")
    case .buffer:
      pair = ("buffer", "буфер")
    case .boundaries:
      pair = ("boundaries", "границы")
    case .corrections:
      pair = ("corrections", "исправления")
    case .protected:
      pair = ("protected", "защищено")
    case .excluded:
      pair = ("excluded", "исключено")
    case .restarts:
      pair = ("restarts", "перезапуски")
    case .field:
      pair = ("field", "поле")
    case .protectedField:
      pair = ("protected", "защищённое")
    case .normalField:
      pair = ("normal", "обычное")
    case .delivery:
      pair = ("delivery", "доставка")
    case .deliveryNotStarted:
      pair = ("not started", "не запускалась")
    case .temporaryClipboard:
      pair = ("temporary clipboard", "временный буфер обмена")
    case .clipboardUnavailable:
      pair = ("clipboard unavailable", "буфер обмена недоступен")
    case .unicodePostToPid:
      pair = ("Unicode/PostToPid", "Unicode/PostToPid")
    }

    return choose(pair)
  }

  public func languageName(_ language: AppLanguage) -> String {
    switch language {
    case .system:
      return text(.languageSystem)
    case .english:
      return text(.languageEnglish)
    case .russian:
      return text(.languageRussian)
    }
  }

  public func correctionsSummary(count: Int, latest: String?) -> String {
    let latestText = latest ?? text(.noCorrections)
    if resolvedLanguage == .russian {
      return "Исправлений: \(count). \(latestText)"
    }
    return "Corrections: \(count). \(latestText)"
  }

  public func correctedStatus(_ correction: String) -> String {
    if resolvedLanguage == .russian {
      return "Исправлено: \(correction)"
    }
    return "Corrected: \(correction)"
  }

  public func dictionaryLoadError(_ detail: String) -> String {
    if resolvedLanguage == .russian {
      return "Ошибка словаря: \(detail)"
    }
    return "Dictionary error: \(detail)"
  }

  public func dictionarySaveError(_ detail: String) -> String {
    if resolvedLanguage == .russian {
      return "Не удалось сохранить словарь: \(detail)"
    }
    return "Could not save the dictionary: \(detail)"
  }

  public func diagnostics(
    physicalEvents: Int,
    bufferedFragments: Int,
    delimiterEvents: Int,
    correctionEvents: Int,
    protectedEvents: Int,
    excludedEvents: Int,
    disableEvents: Int,
    focusIsProtected: Bool,
    deliveryMethod: DeliveryMethod
  ) -> String {
    let fieldState = text(
      focusIsProtected ? .protectedField : .normalField
    )
    return
      "\(text(.input)): \(physicalEvents), "
      + "\(text(.buffer)): \(bufferedFragments), "
      + "\(text(.boundaries)): \(delimiterEvents), "
      + "\(text(.corrections)): \(correctionEvents), "
      + "\(text(.protected)): \(protectedEvents), "
      + "\(text(.excluded)): \(excludedEvents), "
      + "\(text(.restarts)): \(disableEvents), "
      + "\(text(.field)): \(fieldState), "
      + "\(text(.delivery)): \(deliveryDescription(deliveryMethod))"
  }

  public func deliveryDescription(_ method: DeliveryMethod) -> String {
    switch method {
    case .notStarted:
      return text(.deliveryNotStarted)
    case .temporaryClipboard(let bundleIdentifier):
      return "\(text(.temporaryClipboard)) [\(bundleIdentifier)]"
    case .clipboardUnavailable(let bundleIdentifier):
      return "\(text(.clipboardUnavailable)) [\(bundleIdentifier)]"
    case .unicodePostToPid(let bundleIdentifier):
      return "\(text(.unicodePostToPid)) [\(bundleIdentifier)]"
    }
  }

  private func choose(
    _ pair: (english: String, russian: String)
  ) -> String {
    resolvedLanguage == .russian ? pair.russian : pair.english
  }
}
