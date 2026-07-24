import SwiftUI
import SwitcherLocalization

struct SettingsView: View {
  @ObservedObject var model: AppModel

  private var strings: AppStrings {
    model.strings
  }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 22) {
        header
        permissionSection
        behaviorSection
        userDictionarySection
        exclusionsSection
        privacySection
      }
      .padding(24)
    }
    .frame(width: 660, height: 760)
  }

  private var header: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack {
        Image(systemName: "keyboard.badge.ellipsis")
          .font(.system(size: 34))
          .foregroundStyle(.tint)
        VStack(alignment: .leading) {
          Text("Kanningem Switcher")
            .font(.title.bold())
          Text(strings.text(.subtitle))
            .foregroundStyle(.secondary)
        }
        Spacer()
        VStack(alignment: .trailing, spacing: 8) {
          HStack(spacing: 8) {
            Text(strings.text(.interfaceLanguage))
              .font(.caption)
              .foregroundStyle(.secondary)
            Picker(
              strings.text(.interfaceLanguage),
              selection: $model.language
            ) {
              ForEach(AppLanguage.allCases) { language in
                Text(strings.languageName(language))
                  .tag(language)
              }
            }
            .labelsHidden()
            .frame(width: 125)
          }
          Toggle(strings.text(.enabled), isOn: $model.isEnabled)
            .toggleStyle(.switch)
            .labelsHidden()
        }
      }
      Label(
        model.statusMessage,
        systemImage: model.isRuntimeActive
          ? "checkmark.circle.fill"
          : "exclamationmark.circle"
      )
      .foregroundStyle(model.isRuntimeActive ? .green : .orange)
    }
  }

  private var permissionSection: some View {
    GroupBox(strings.text(.macOSPermissions)) {
      VStack(alignment: .leading, spacing: 12) {
        Text(strings.text(.permissionsExplanation))
          .font(.callout)
          .foregroundStyle(.secondary)

        PermissionRow(
          title: strings.text(.accessibility),
          isGranted: model.permissions.accessibility,
          requestTitle: strings.text(.request),
          grantedTitle: strings.text(.granted)
        ) {
          model.requestAccessibility()
        }

        PermissionRow(
          title: strings.text(.inputMonitoring),
          isGranted: model.permissions.inputMonitoring,
          requestTitle: strings.text(.request),
          grantedTitle: strings.text(.granted)
        ) {
          model.requestInputMonitoring()
        }

        PermissionRow(
          title: strings.text(.eventPosting),
          isGranted: model.permissions.eventPosting,
          requestTitle: strings.text(.request),
          grantedTitle: strings.text(.granted)
        ) {
          model.requestEventPosting()
        }

        HStack {
          Button(strings.text(.openAccessibility)) {
            model.openAccessibilitySettings()
          }
          Button(strings.text(.openInputMonitoring)) {
            model.openInputMonitoringSettings()
          }
        }
      }
      .padding(8)
    }
  }

  private var behaviorSection: some View {
    GroupBox(strings.text(.behavior)) {
      VStack(alignment: .leading, spacing: 10) {
        Toggle(strings.text(.automaticCorrection), isOn: $model.isEnabled)
        HStack {
          Text(strings.text(.confidenceThreshold))
          Slider(value: $model.threshold, in: 0.5...8, step: 0.5)
          Text(model.threshold.formatted(.number.precision(.fractionLength(1))))
            .monospacedDigit()
            .frame(width: 30)
        }
        Text(strings.text(.undoHint))
          .font(.callout)
          .foregroundStyle(.secondary)
        Text(model.correctionsSummary)
          .font(.callout)
        Text(model.diagnosticsText)
          .font(.system(.caption, design: .monospaced))
          .foregroundStyle(.secondary)
          .textSelection(.enabled)
      }
      .padding(8)
    }
  }

  private var userDictionarySection: some View {
    GroupBox(strings.text(.userDictionary)) {
      VStack(alignment: .leading, spacing: 10) {
        Text(strings.text(.userDictionaryExplanation))
          .font(.callout)
          .foregroundStyle(.secondary)
        HStack {
          TextField(
            strings.text(.userWordPlaceholder),
            text: $model.newUserWord
          )
          .onSubmit { model.addUserWord() }
          Button(strings.text(.add)) {
            model.addUserWord()
          }
        }
        FlowList(
          items: model.userWords,
          emptyText: strings.text(.emptyUserDictionary),
          onRemove: model.removeUserWord
        )
      }
      .padding(8)
    }
  }

  private var exclusionsSection: some View {
    GroupBox(strings.text(.applicationExclusions)) {
      VStack(alignment: .leading, spacing: 10) {
        Text(strings.text(.exclusionsExplanation))
          .font(.callout)
          .foregroundStyle(.secondary)
        HStack {
          TextField(
            strings.text(.bundleIdentifierPlaceholder),
            text: $model.newExcludedBundleID
          )
          .onSubmit { model.addExcludedBundleID() }
          Button(strings.text(.add)) {
            model.addExcludedBundleID()
          }
        }
        FlowList(
          items: model.excludedBundleIDs,
          emptyText: strings.text(.emptyExclusions),
          onRemove: model.removeExcludedBundleID
        )
      }
      .padding(8)
    }
  }

  private var privacySection: some View {
    GroupBox(strings.text(.privacy)) {
      Text(strings.text(.privacyExplanation))
        .font(.callout)
        .foregroundStyle(.secondary)
        .padding(8)
    }
  }
}

private struct PermissionRow: View {
  let title: String
  let isGranted: Bool
  let requestTitle: String
  let grantedTitle: String
  let action: () -> Void

  var body: some View {
    HStack {
      Image(systemName: isGranted ? "checkmark.circle.fill" : "xmark.circle")
        .foregroundStyle(isGranted ? .green : .red)
      Text(title)
      Spacer()
      if isGranted {
        Text(grantedTitle)
          .foregroundStyle(.secondary)
      } else {
        Button(requestTitle, action: action)
      }
    }
  }
}

private struct FlowList: View {
  let items: [String]
  let emptyText: String
  let onRemove: (String) -> Void

  var body: some View {
    if items.isEmpty {
      Text(emptyText)
        .font(.caption)
        .foregroundStyle(.tertiary)
    } else {
      LazyVGrid(
        columns: [GridItem(.adaptive(minimum: 130), spacing: 8)],
        alignment: .leading,
        spacing: 8
      ) {
        ForEach(items, id: \.self) { item in
          HStack(spacing: 4) {
            Text(item)
              .lineLimit(1)
            Spacer(minLength: 2)
            Button {
              onRemove(item)
            } label: {
              Image(systemName: "xmark.circle.fill")
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
          }
          .padding(.horizontal, 8)
          .padding(.vertical, 5)
          .background(.quaternary, in: Capsule())
        }
      }
    }
  }
}

struct MenuContentView: View {
  @ObservedObject var model: AppModel
  @Environment(\.openWindow) private var openWindow

  private var strings: AppStrings {
    model.strings
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Image(systemName: "keyboard.badge.ellipsis")
          .foregroundStyle(.tint)
        Text("Kanningem Switcher")
          .font(.headline)
        Spacer()
        Circle()
          .fill(model.isRuntimeActive ? .green : .orange)
          .frame(width: 9, height: 9)
      }
      Text(model.statusMessage)
        .font(.caption)
        .foregroundStyle(.secondary)
      Toggle(strings.text(.menuAutocorrection), isOn: $model.isEnabled)
      Picker(
        strings.text(.interfaceLanguage),
        selection: $model.language
      ) {
        ForEach(AppLanguage.allCases) { language in
          Text(strings.languageName(language))
            .tag(language)
        }
      }
      .pickerStyle(.menu)
      Text(strings.text(.menuUndo))
        .font(.caption)
        .foregroundStyle(.secondary)
      Divider()
      Button {
        openWindow(id: "main")
        NSApplication.shared.activate(ignoringOtherApps: true)
      } label: {
        Label(strings.text(.settings), systemImage: "gear")
      }
      Button(strings.text(.quit)) {
        model.quit()
      }
    }
    .padding(14)
    .frame(width: 310)
  }
}
