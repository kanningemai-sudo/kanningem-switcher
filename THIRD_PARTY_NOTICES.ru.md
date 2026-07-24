# Уведомления о сторонних компонентах

[English](THIRD_PARTY_NOTICES.md) |
[Русский](THIRD_PARTY_NOTICES.ru.md)

Этот перевод дан для удобства. Юридически значимыми остаются оригинальные
тексты лицензий и англоязычный
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Данные FrequencyWords

Файлы в `Sources/SwitcherCore/Resources/Frequency/` созданы на основе
английских и русских частотных списков OpenSubtitles из:

- https://github.com/hermitdave/FrequencyWords
- исходный корпус: OpenSubtitles 2018
- версия источника: `525f9b560de45753a5ea01069454e72e9aa541c6`

Проект FrequencyWords указывает для сгенерированного содержимого лицензию
Creative Commons Attribution-ShareAlike 4.0 (CC BY-SA 4.0). В приложение
включены сокращённые tab-separated наборы из 20 000 наиболее частотных записей.
Они сохраняют лицензию CC BY-SA 4.0 и не покрываются MIT-лицензией этого
репозитория.

Лицензия: https://creativecommons.org/licenses/by-sa/4.0/

Программный код FrequencyWords не включён.

## Русский Hunspell-словарь

Файлы в `Sources/SwitcherCore/Resources/RussianMorphology/` скопированы из:

- https://github.com/wooorm/dictionaries/tree/main/dictionaries/ru
- версия источника: `8cfea406b505e4d7df52d5a19bce525df98c54ab`
- первичный источник: русский орфографический словарь LibreOffice

Файлы `index.dic` и `index.aff` распространяются по BSD-3-Clause и не
покрываются MIT-лицензией этого репозитория. Полное оригинальное уведомление об
авторских правах, условия распространения и disclaimer находятся рядом с ними
в `LICENSE-BSD-3-Clause.txt` и включаются в подписанный app bundle.

Программный код Hunspell не включён. Swift-реализация распознавания аффиксов
написана для Kanningem Switcher и распространяется по MIT.
