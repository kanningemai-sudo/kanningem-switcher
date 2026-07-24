## Summary / Что изменено

<!-- Explain the focused change in English or Russian. -->
<!-- Опишите сфокусированное изменение на английском или русском. -->

## Why / Зачем

<!-- Describe the problem and root cause. / Опишите проблему и первопричину. -->

## Privacy and security / Приватность и безопасность

<!-- Note changes to permissions, typed data, persistence, clipboard, network, or model use. -->
<!-- Укажите изменения разрешений, обработки текста, хранения, clipboard, сети или моделей. -->

## Verification / Проверка

<!-- List automated and live tests. / Перечислите автоматические и живые тесты. -->

- [ ] `swift format lint --strict --recursive Package.swift Sources Tests Scripts`
- [ ] `git diff --check`
- [ ] `swift test -c release`
- [ ] New behavior has regression coverage / Новое поведение покрыто регрессионным тестом
- [ ] EN/RU documentation is synchronized / Документация EN/RU синхронизирована
- [ ] No secrets or private typed text are included / Нет секретов или приватного текста
