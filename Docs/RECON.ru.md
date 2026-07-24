# Recon API macOS и словарей

[English](RECON.md) | [Русский](RECON.ru.md)

Дата recon: 2026-07-24. Локальная среда сборки: macOS 26.5.2, Xcode 26.2,
Swift 6.2.3, Apple Silicon.

## Выбранные API

- `CGEvent.tapCreate`: документированный Quartz Event Tap для наблюдения и
  фильтрации событий клавиатуры. Достаточно активного tap на уровне сессии;
  root-доступ после выдачи assistive access не требуется.
- `CGPreflightListenEventAccess` / `CGRequestListenEventAccess`:
  документированные API предварительной проверки и запроса Input Monitoring
  в macOS 10.15+.
- `CGPreflightPostEventAccess` / `CGRequestPostEventAccess`:
  документированные API проверки и запроса синтеза событий в macOS 10.15+.
- `AXIsProcessTrustedWithOptions`: состояние доверия Accessibility и системный
  запрос разрешения.
- `AXUIElementCreateSystemWide` вместе с
  `kAXFocusedUIElementAttribute`, `kAXRoleAttribute` и
  `kAXSubroleAttribute`: проверка элемента в фокусе.
  `kAXSecureTextFieldSubrole` считается защищённым.
- `TISCopyCurrentKeyboardInputSource`, `TISCreateInputSourceList` и
  `TISSelectInputSource`: документированные HIToolbox API для выбора
  источника ввода.
- `NSWorkspace.frontmostApplication`: bundle ID для исключений приложений.

Реализация не использует private API, kernel extension, драйвер или сеть.

Основные ссылки:

- Apple `CGEvent`, включая Event Tap, Unicode strings и posting в конкретный
  process: https://developer.apple.com/documentation/coregraphics/cgevent
- Apple Input Monitoring preflight:
  https://developer.apple.com/documentation/coregraphics/cgpreflightlisteneventaccess()
- Apple Event Posting request:
  https://developer.apple.com/documentation/coregraphics/cgrequestposteventaccess()
- Apple Accessibility trust:
  https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions
- Apple secure text-field subrole:
  https://developer.apple.com/documentation/applicationservices/kaxsecuretextfieldsubrole

## Решение по словарям

FrequencyWords предоставляет частотности английских и русских tokens,
полученные из OpenSubtitles. README проекта явно указывает лицензию CC BY-SA
4.0 для содержимого. Небольшой атрибутированный набор даёт полезный scoring при
низкой стоимости запуска и памяти.

Источник: https://github.com/hermitdave/FrequencyWords

Русский Hunspell-пакет из нормализованного каталога `wooorm/dictionaries`
встроен на версии
`8cfea406b505e4d7df52d5a19bce525df98c54ab`. Он содержит 146 269 записей и
суффиксные правила русского словоизменения. Файлы словаря и аффиксов имеют
лицензию BSD-3-Clause; оригинальные copyright и license включены в resource
bundle приложения.

Источник: https://github.com/wooorm/dictionaries/tree/main/dictionaries/ru

Источник использует односимвольные flags и только суффиксные правила. Поэтому
Kanningem Switcher выполняет обратное распознавание суффиксов по
отсортированным основам, а не заранее генерирует все формы. Это покрывает
падежи и числа существительных, род/падеж/число прилагательных, а также
лицо/время/повелительные формы глаголов без локальной модели и большого
развёрнутого набора в памяти.

OpenCorpora полезна для будущего расширения русской морфологии, но её данные CC
BY-SA 3.0 потребовали бы отдельной границы атрибуции и share-alike. Сейчас они
не включены.

## Намеренно отложено

Маленькая локальная LLM в будущем может быть опциональным обработчиком
неоднозначностей. Для русской морфологии она не требуется. Такая модель не
должна получать каждое нажатие, обязана иметь строгий лимит памяти и времени и
не должна быть необходимой для офлайн-детерминированной коррекции.
