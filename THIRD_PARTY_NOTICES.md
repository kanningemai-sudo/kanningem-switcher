# Third-party notices

[English](THIRD_PARTY_NOTICES.md) |
[Русский](THIRD_PARTY_NOTICES.ru.md)

This file records the authoritative source and license information. The
Russian translation is provided for convenience and does not replace the
original license texts.

## FrequencyWords content

The files under `Sources/SwitcherCore/Resources/Frequency/` are derived from
the English and Russian OpenSubtitles frequency lists in:

- https://github.com/hermitdave/FrequencyWords
- source corpus: OpenSubtitles 2018
- source revision: `525f9b560de45753a5ea01069454e72e9aa541c6`

The FrequencyWords project states that its generated content is licensed under
Creative Commons Attribution-ShareAlike 4.0 (CC BY-SA 4.0). The bundled files
are truncated, tab-separated subsets containing the 20,000 highest-frequency
entries. They remain CC BY-SA 4.0 and are not covered by this repository's MIT
license.

License: https://creativecommons.org/licenses/by-sa/4.0/

No FrequencyWords program code is included.

## Russian Hunspell dictionary

The files under `Sources/SwitcherCore/Resources/RussianMorphology/` are copied
from:

- https://github.com/wooorm/dictionaries/tree/main/dictionaries/ru
- source revision: `8cfea406b505e4d7df52d5a19bce525df98c54ab`
- upstream source: LibreOffice Russian spelling dictionary

The `index.dic` and `index.aff` files are BSD-3-Clause and are not covered by
this repository's MIT license. Their complete copyright notice, redistribution
terms, and disclaimer are bundled beside them in
`LICENSE-BSD-3-Clause.txt` and reproduced inside the signed app bundle.

No Hunspell program code is included. Kanningem Switcher's Swift affix
recognizer is original MIT-licensed code.
