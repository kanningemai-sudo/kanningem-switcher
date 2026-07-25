import Testing

@testable import SwitcherCore

struct WordBufferTests {
  @Test func buffersOneWordAndConsumesIt() {
    var buffer = WordBuffer()
    let firstAppend = buffer.append("при")
    let secondAppend = buffer.append("вет")
    #expect(firstAppend)
    #expect(secondAppend)
    #expect(buffer.value == "привет")
    let consumed = buffer.consume()
    #expect(consumed == "привет")
    #expect(buffer.value.isEmpty)
  }

  @Test func backspaceAndLimitAreBounded() {
    var buffer = WordBuffer(maximumLength: 4)
    let appended = buffer.append("hello")
    #expect(appended)
    #expect(buffer.value == "ello")
    buffer.deleteLast()
    #expect(buffer.value == "ell")
  }

  @Test func delimiterIsRejected() {
    var buffer = WordBuffer()
    let appended = buffer.append(" ")
    #expect(!appended)
    #expect(buffer.value.isEmpty)
  }

  @Test func buffersPunctuationKeysThatRepresentLettersInTheOtherLayout() {
    var buffer = WordBuffer()
    let appended = buffer.append("hf,jnftn")

    #expect(appended)
    #expect(buffer.value == "hf,jnftn")
  }
}
