import AppKit
import CoreGraphics
import Foundation
import SwitcherCore
import SwitcherLocalization

struct EventTapDiagnostics {
  let physicalEvents: Int
  let protectedEvents: Int
  let excludedEvents: Int
  let bufferedFragments: Int
  let delimiterEvents: Int
  let correctionEvents: Int
  let disableEvents: Int
  let focusIsProtected: Bool
  let deliveryMethod: DeliveryMethod

  func summary(using strings: AppStrings) -> String {
    strings.diagnostics(
      physicalEvents: physicalEvents,
      bufferedFragments: bufferedFragments,
      delimiterEvents: delimiterEvents,
      correctionEvents: correctionEvents,
      protectedEvents: protectedEvents,
      excludedEvents: excludedEvents,
      disableEvents: disableEvents,
      focusIsProtected: focusIsProtected,
      deliveryMethod: deliveryMethod
    )
  }
}

final class EventTapController {
  var userWordsProvider: () -> Set<String> = { [] }
  var excludedBundleIDsProvider: () -> Set<String> = { [] }
  var thresholdProvider: () -> Double = { 2.0 }
  var correctionHandler: (CorrectionDecision) -> Void = { _ in }
  var statusHandler: (AppStringKey) -> Void = { _ in }

  private let engine: CorrectionEngine
  private let focusMonitor: FocusSafetyMonitor
  private let inputSourceManager: InputSourceManager
  private let poster: EventPoster
  private var eventTap: CFMachPort?
  private var runLoopSource: CFRunLoopSource?
  private var wordBuffer = WordBuffer()
  private var lastBundleIdentifier = ""
  private var lastCorrection: LastCorrection?
  private var physicalEvents = 0
  private var protectedEvents = 0
  private var excludedEvents = 0
  private var bufferedFragments = 0
  private var delimiterEvents = 0
  private var correctionEvents = 0
  private var disableEvents = 0

  init(
    engine: CorrectionEngine,
    focusMonitor: FocusSafetyMonitor = FocusSafetyMonitor(),
    inputSourceManager: InputSourceManager = InputSourceManager(),
    poster: EventPoster = EventPoster()
  ) {
    self.engine = engine
    self.focusMonitor = focusMonitor
    self.inputSourceManager = inputSourceManager
    self.poster = poster
  }

  deinit {
    stop(reportStatus: false)
  }

  var isRunning: Bool {
    eventTap.map(CGEvent.tapIsEnabled(tap:)) ?? false
  }

  func diagnosticsSnapshot() -> EventTapDiagnostics {
    EventTapDiagnostics(
      physicalEvents: physicalEvents,
      protectedEvents: protectedEvents,
      excludedEvents: excludedEvents,
      bufferedFragments: bufferedFragments,
      delimiterEvents: delimiterEvents,
      correctionEvents: correctionEvents,
      disableEvents: disableEvents,
      focusIsProtected: focusMonitor.isProtected(),
      deliveryMethod: poster.lastDeliveryMethod
    )
  }

  @discardableResult
  func start() -> Bool {
    if isRunning {
      return true
    }

    let eventMask = CGEventMask(1 << CGEventType.keyDown.rawValue)
    let callback: CGEventTapCallBack = {
      _,
      type,
      event,
      userInfo
      in
      guard let userInfo else {
        return Unmanaged.passUnretained(event)
      }
      let controller = Unmanaged<EventTapController>
        .fromOpaque(userInfo)
        .takeUnretainedValue()
      return controller.handle(type: type, event: event)
    }

    guard
      let tap = CGEvent.tapCreate(
        tap: .cgAnnotatedSessionEventTap,
        place: .headInsertEventTap,
        options: .defaultTap,
        eventsOfInterest: eventMask,
        callback: callback,
        userInfo: Unmanaged.passUnretained(self).toOpaque()
      )
    else {
      statusHandler(.eventTapCreationFailed)
      return false
    }

    let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
    CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
    CGEvent.tapEnable(tap: tap, enable: true)
    eventTap = tap
    runLoopSource = source
    focusMonitor.start()
    statusHandler(.autocorrectionActive)
    return true
  }

  func stop(reportStatus: Bool = true) {
    if let eventTap {
      CGEvent.tapEnable(tap: eventTap, enable: false)
    }
    if let runLoopSource {
      CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
    }
    eventTap = nil
    runLoopSource = nil
    focusMonitor.stop()
    wordBuffer.reset()
    if reportStatus {
      statusHandler(.autocorrectionPaused)
    }
  }

  private func handle(
    type: CGEventType,
    event: CGEvent
  ) -> Unmanaged<CGEvent>? {
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
      disableEvents += 1
      if let eventTap {
        CGEvent.tapEnable(tap: eventTap, enable: true)
      }
      return Unmanaged.passUnretained(event)
    }
    guard type == .keyDown else {
      return Unmanaged.passUnretained(event)
    }
    guard
      event.getIntegerValueField(.eventSourceUserData)
        != EventPoster.syntheticMarker,
      event.getIntegerValueField(.eventSourceUnixProcessID)
        != Int64(ProcessInfo.processInfo.processIdentifier)
    else {
      return Unmanaged.passUnretained(event)
    }
    physicalEvents += 1

    let frontmostApplication = NSWorkspace.shared.frontmostApplication
    let bundleIdentifier =
      frontmostApplication?.bundleIdentifier ?? "unknown"
    let processIdentifier =
      frontmostApplication?.processIdentifier ?? 0
    if bundleIdentifier != lastBundleIdentifier {
      wordBuffer.reset()
      lastBundleIdentifier = bundleIdentifier
    }

    if excludedBundleIDsProvider().contains(bundleIdentifier) {
      excludedEvents += 1
      wordBuffer.reset()
      return Unmanaged.passUnretained(event)
    }
    if focusMonitor.isProtected(
      for: bundleIdentifier,
      processIdentifier: processIdentifier
    ) {
      protectedEvents += 1
      wordBuffer.reset()
      return Unmanaged.passUnretained(event)
    }

    let flags = event.flags
    let keyCode = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))
    if isUndoShortcut(keyCode: keyCode, flags: flags),
      undoLastCorrection(bundleIdentifier: bundleIdentifier)
    {
      return nil
    }

    if flags.contains(.maskCommand)
      || flags.contains(.maskControl)
      || flags.contains(.maskAlternate)
    {
      wordBuffer.reset()
      return Unmanaged.passUnretained(event)
    }

    if keyCode == 51 {
      wordBuffer.deleteLast()
      return Unmanaged.passUnretained(event)
    }

    let unicode = unicodeString(from: event)
    if !unicode.isEmpty, wordBuffer.append(unicode) {
      bufferedFragments += 1
      return Unmanaged.passUnretained(event)
    }

    guard !wordBuffer.value.isEmpty else {
      return Unmanaged.passUnretained(event)
    }
    delimiterEvents += 1

    let original = wordBuffer.consume()
    engine.threshold = thresholdProvider()
    guard
      let decision = engine.decision(
        for: original,
        userWords: userWordsProvider()
      )
    else {
      return Unmanaged.passUnretained(event)
    }

    let delimiter = DelimiterDescriptor(
      keyCode: keyCode,
      flags: flags,
      unicode: unicode
    )
    let correction = LastCorrection(
      decision: decision,
      delimiter: delimiter,
      bundleIdentifier: bundleIdentifier,
      timestamp: Date()
    )
    DispatchQueue.main.async { [weak self] in
      guard let self else {
        return
      }
      self.poster.replace(
        original: decision.original,
        with: decision.replacement,
        delimiter: delimiter,
        bundleIdentifier: bundleIdentifier
      )
      _ = self.inputSourceManager.select(decision.targetLanguage)
      self.stabilizeInputSource(decision.targetLanguage)
      self.lastCorrection = correction
      self.correctionEvents += 1
      self.correctionHandler(decision)
    }
    return nil
  }

  private func undoLastCorrection(
    bundleIdentifier: String
  ) -> Bool {
    guard
      let lastCorrection,
      lastCorrection.bundleIdentifier == bundleIdentifier,
      Date().timeIntervalSince(lastCorrection.timestamp) <= 15
    else {
      return false
    }

    self.lastCorrection = nil
    wordBuffer.reset()
    DispatchQueue.main.async { [weak self] in
      guard let self else {
        return
      }
      self.poster.undo(lastCorrection)
      _ = self.inputSourceManager.select(
        lastCorrection.decision.sourceLanguage
      )
      self.stabilizeInputSource(lastCorrection.decision.sourceLanguage)
      self.statusHandler(.lastCorrectionUndone)
    }
    return true
  }

  private func isUndoShortcut(
    keyCode: CGKeyCode,
    flags: CGEventFlags
  ) -> Bool {
    keyCode == 6
      && flags.contains(.maskCommand)
      && flags.contains(.maskAlternate)
  }

  private func stabilizeInputSource(_ language: InputLanguage) {
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
      _ = self?.inputSourceManager.select(language)
    }
  }

  private func unicodeString(from event: CGEvent) -> String {
    var actualLength = 0
    var buffer = [UniChar](repeating: 0, count: 8)
    buffer.withUnsafeMutableBufferPointer { pointer in
      event.keyboardGetUnicodeString(
        maxStringLength: pointer.count,
        actualStringLength: &actualLength,
        unicodeString: pointer.baseAddress
      )
    }
    guard actualLength > 0 else {
      return ""
    }
    return String(utf16CodeUnits: buffer, count: actualLength)
  }
}
