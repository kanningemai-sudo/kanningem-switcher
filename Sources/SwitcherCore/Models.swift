import Foundation

public enum InputLanguage: String, Codable, CaseIterable, Sendable {
  case english
  case russian

  public var localeIdentifier: String {
    switch self {
    case .english: return "en_US"
    case .russian: return "ru_RU"
    }
  }

  public var opposite: InputLanguage {
    self == .english ? .russian : .english
  }
}

public struct CorrectionDecision: Equatable, Sendable {
  public let original: String
  public let replacement: String
  public let sourceLanguage: InputLanguage
  public let targetLanguage: InputLanguage
  public let originalScore: Double
  public let candidateScore: Double
  public let reason: String

  public init(
    original: String,
    replacement: String,
    sourceLanguage: InputLanguage,
    targetLanguage: InputLanguage,
    originalScore: Double,
    candidateScore: Double,
    reason: String
  ) {
    self.original = original
    self.replacement = replacement
    self.sourceLanguage = sourceLanguage
    self.targetLanguage = targetLanguage
    self.originalScore = originalScore
    self.candidateScore = candidateScore
    self.reason = reason
  }
}

public struct LexiconScore: Equatable, Sendable {
  public let score: Double
  public let recognized: Bool
  public let frequency: Int
  public let isTechnical: Bool
  public let isUserWord: Bool
  public let isMorphological: Bool
}
