import AppKit
import Foundation

final class PasteboardInserter {
  private typealias ItemSnapshot = [NSPasteboard.PasteboardType: Data]

  private let pasteboard = NSPasteboard.general
  private var baseSnapshot: [ItemSnapshot]?
  private var restoreWorkItem: DispatchWorkItem?

  func paste(
    _ text: String,
    using pasteAction: () -> Void
  ) -> Bool {
    if baseSnapshot == nil {
      baseSnapshot = capture()
    }
    restoreWorkItem?.cancel()

    pasteboard.clearContents()
    guard pasteboard.setString(text, forType: .string) else {
      if let baseSnapshot {
        restore(baseSnapshot)
      }
      baseSnapshot = nil
      return false
    }

    let expectedChangeCount = pasteboard.changeCount
    pasteAction()

    let workItem = DispatchWorkItem { [weak self] in
      self?.restoreIfUnchanged(expectedChangeCount: expectedChangeCount)
    }
    restoreWorkItem = workItem
    DispatchQueue.main.asyncAfter(
      deadline: .now() + 0.5,
      execute: workItem
    )
    return true
  }

  private func capture() -> [ItemSnapshot] {
    (pasteboard.pasteboardItems ?? []).map { item in
      var snapshot: ItemSnapshot = [:]
      for type in item.types {
        if let data = item.data(forType: type) {
          snapshot[type] = data
        }
      }
      return snapshot
    }
  }

  private func restoreIfUnchanged(expectedChangeCount: Int) {
    defer {
      baseSnapshot = nil
      restoreWorkItem = nil
    }
    guard pasteboard.changeCount == expectedChangeCount,
      let baseSnapshot
    else {
      return
    }

    restore(baseSnapshot)
  }

  private func restore(_ snapshots: [ItemSnapshot]) {
    pasteboard.clearContents()
    let items: [NSPasteboardItem] = snapshots.map { snapshot in
      let item = NSPasteboardItem()
      for (type, data) in snapshot {
        item.setData(data, forType: type)
      }
      return item
    }
    if !items.isEmpty {
      pasteboard.writeObjects(items)
    }
  }
}
