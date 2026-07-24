import SwiftUI

struct SettingsView: View {
  @ObservedObject var model: AppModel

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
    .frame(width: 620, height: 720)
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
          Text("Локальная автоматическая коррекция RU ↔ EN")
            .foregroundStyle(.secondary)
        }
        Spacer()
        Toggle("Включено", isOn: $model.isEnabled)
          .toggleStyle(.switch)
          .labelsHidden()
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
    GroupBox("1. Разрешения macOS") {
      VStack(alignment: .leading, spacing: 12) {
        Text(
          "Приложению нужны только системные разрешения для чтения "
            + "клавиатуры и безопасной замены ошибочного слова."
        )
        .font(.callout)
        .foregroundStyle(.secondary)

        PermissionRow(
          title: "Accessibility",
          isGranted: model.permissions.accessibility,
          requestTitle: "Запросить"
        ) {
          model.requestAccessibility()
        }

        PermissionRow(
          title: "Input Monitoring",
          isGranted: model.permissions.inputMonitoring,
          requestTitle: "Запросить"
        ) {
          model.requestInputMonitoring()
        }

        PermissionRow(
          title: "Event Posting",
          isGranted: model.permissions.eventPosting,
          requestTitle: "Запросить"
        ) {
          model.requestEventPosting()
        }

        HStack {
          Button("Открыть Accessibility") {
            model.openAccessibilitySettings()
          }
          Button("Открыть Input Monitoring") {
            model.openInputMonitoringSettings()
          }
        }
      }
      .padding(8)
    }
  }

  private var behaviorSection: some View {
    GroupBox("2. Поведение") {
      VStack(alignment: .leading, spacing: 10) {
        Toggle("Автоматическая коррекция", isOn: $model.isEnabled)
        HStack {
          Text("Порог уверенности")
          Slider(value: $model.threshold, in: 0.5...8, step: 0.5)
          Text(model.threshold.formatted(.number.precision(.fractionLength(1))))
            .monospacedDigit()
            .frame(width: 30)
        }
        Text("Undo последней коррекции: ⌥⌘Z (в течение 15 секунд)")
          .font(.callout)
          .foregroundStyle(.secondary)
        Text("Исправлений: \(model.correctionsCount). \(model.lastCorrectionText)")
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
    GroupBox("3. Пользовательский словарь") {
      VStack(alignment: .leading, spacing: 10) {
        Text(
          "Добавленные слова считаются правильными и никогда не "
            + "исправляются. Они хранятся только на этом Mac."
        )
        .font(.callout)
        .foregroundStyle(.secondary)
        HStack {
          TextField("Например: RainBrain", text: $model.newUserWord)
            .onSubmit { model.addUserWord() }
          Button("Добавить") {
            model.addUserWord()
          }
        }
        FlowList(
          items: model.userWords,
          emptyText: "Пользовательский словарь пока пуст",
          onRemove: model.removeUserWord
        )
      }
      .padding(8)
    }
  }

  private var exclusionsSection: some View {
    GroupBox("4. Исключения приложений") {
      VStack(alignment: .leading, spacing: 10) {
        Text(
          "В исключённых приложениях ввод не буферизуется. "
            + "Менеджеры паролей уже добавлены по умолчанию."
        )
        .font(.callout)
        .foregroundStyle(.secondary)
        HStack {
          TextField(
            "Bundle ID, например com.example.app",
            text: $model.newExcludedBundleID
          )
          .onSubmit { model.addExcludedBundleID() }
          Button("Добавить") {
            model.addExcludedBundleID()
          }
        }
        FlowList(
          items: model.excludedBundleIDs,
          emptyText: "Исключений нет",
          onRemove: model.removeExcludedBundleID
        )
      }
      .padding(8)
    }
  }

  private var privacySection: some View {
    GroupBox("Приватность") {
      Text(
        "Никакой сети, телеметрии, рекламы и подписок. "
          + "Русский словарь и морфологические правила встроены. "
          + "В памяти находится только текущее слово (до 64 символов); "
          + "защищённые поля и исключённые приложения пропускаются."
      )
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
  let action: () -> Void

  var body: some View {
    HStack {
      Image(systemName: isGranted ? "checkmark.circle.fill" : "xmark.circle")
        .foregroundStyle(isGranted ? .green : .red)
      Text(title)
      Spacer()
      if isGranted {
        Text("Разрешено")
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
      Toggle("Автокоррекция", isOn: $model.isEnabled)
      Text("⌥⌘Z — отменить последнее исправление")
        .font(.caption)
        .foregroundStyle(.secondary)
      Divider()
      Button {
        openWindow(id: "main")
        NSApplication.shared.activate(ignoringOtherApps: true)
      } label: {
        Label("Настройки…", systemImage: "gear")
      }
      Button("Завершить Kanningem Switcher") {
        model.quit()
      }
    }
    .padding(14)
    .frame(width: 310)
  }
}
