# Data sources

`data/lines.json` holds every line and station shown by the web page and the iOS app.

**Where it comes from.** Station numbers, kanji and romaji were extracted from the station tables on English Wikipedia (the pages for each line, plus the Negishi Line page for the southern end of the Keihin-Tōhoku Line). Extraction was automated and then cross-checked: the numbers and names for the original JR East lines were compared one by one, and the kanji for every station was compared with its romaji by converting the hiragana reading back to romaji.

**What was added by hand.** Hiragana readings (taken from the existing hand-checked data where available, otherwise generated and checked), the line colours, the single-kanji line marks and the default station for each line. A few station readings and one romaji (Chitose Line, Numanohata) were corrected manually.

**Known limits.**
- A line is included only if Wikipedia's table lists complete station numbers for it. Hakodate Main Line's southern section is left out for this reason.
- Where a line's numbering has a gap larger than one missing number, the line is split and only the section containing the default station is kept (Nambu Line branch, Tsurumi Line branches, Chitose Line east of Tomakomai).
- Some romaji follows Wikipedia's spelling (for example `Moto-Yawata` was kept as `Motoyawata` from the original data, `Shim-Misato` and `Fuchuhommachi` come straight from Wikipedia and differ from JR's own signs).
- Colours are approximations of each line's colour.

**Licence.** Text on Wikipedia is available under CC BY-SA 4.0. Station names and numbers are facts, but credit the source anyway: if this ships in an app, list "Station data from English Wikipedia (CC BY-SA 4.0)" on an About or Acknowledgements screen.
