#!/usr/bin/env swift

import CoreGraphics
import Foundation

let requestedPID = CommandLine.arguments.dropFirst().first.flatMap(Int32.init)
var count: UInt32 = 0
guard CGGetEventTapList(0, nil, &count) == .success else {
  fputs("Unable to query the event tap list.\n", stderr)
  exit(1)
}

let empty = CGEventTapInformation(
  eventTapID: 0,
  tapPoint: .cgSessionEventTap,
  options: .defaultTap,
  eventsOfInterest: 0,
  tappingProcess: 0,
  processBeingTapped: 0,
  enabled: false,
  minUsecLatency: 0,
  avgUsecLatency: 0,
  maxUsecLatency: 0
)
var taps = [CGEventTapInformation](repeating: empty, count: Int(count))
guard CGGetEventTapList(count, &taps, &count) == .success else {
  fputs("Unable to read the event tap list.\n", stderr)
  exit(1)
}

let matching = taps.prefix(Int(count)).filter { tap in
  requestedPID.map { tap.tappingProcess == $0 } ?? true
}

if matching.isEmpty {
  print("No matching event taps.")
} else {
  for tap in matching {
    print(
      [
        "id=\(tap.eventTapID)",
        "pid=\(tap.tappingProcess)",
        "point=\(tap.tapPoint.rawValue)",
        "options=\(tap.options.rawValue)",
        "mask=0x\(String(tap.eventsOfInterest, radix: 16))",
        "enabled=\(tap.enabled)",
        "avgUsec=\(tap.avgUsecLatency)",
      ].joined(separator: " ")
    )
  }
}
