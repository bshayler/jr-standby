# ekimei 駅名

A Japanese station-board clock in washi cream and Yamanote green: the station name in vertical kanji, a red hanko seal with the station number, and a line map with the current stop ringed.

JR-style station name signs with a live clock, for a desk or bedside iPhone or iPad.

![sign](docs/sign.png)

Two ways to use it:

| | What it is | Works in StandBy? |
|---|---|---|
| `web/` | One full-screen HTML page. Add it to the Home Screen, rotate to landscape, keep the screen awake. | No. Behaves like StandBy, but it is a normal page. |
| `ios/` | SwiftUI app plus a WidgetKit widget (small and medium). | Yes. Widgets appear in StandBy like any other. |

## Lines

All data lives in `data/lines.json` and is shared by the web page and the iOS targets.

| Line | Code | Stations |
|---|---|---|
| **JR East** | | |
| Yamanote Line 山手線 | JY | JY01 Tokyo to JY30 Yurakucho (loop) |
| Chūō Line Rapid 中央線 | JC | JC01 Tokyo to JC32 Otsuki |
| Keihin-Tōhoku Line 京浜東北線 | JK | JK01 Ofuna to JK47 Omiya |
| Chūō-Sōbu Line 中央・総武線 | JB | JB01 Mitaka to JB39 Chiba |
| Saikyō Line 埼京線 | JA | JA08 Osaki to JA26 Omiya |
| Tōkaidō Line 東海道線 | JT | JT01 Tokyo to JT21 Atami |
| Shōnan-Shinjuku Line 湘南新宿ライン | JS | JS06 Zushi to JS24 Omiya |
| Yokosuka / Sōbu Rapid Line 横須賀線・総武快速線 | JO | JO01 Kurihama to JO33 Sakura |
| Jōban Line Rapid 常磐線快速 | JJ | JJ01 Ueno to JJ10 Toride |
| Jōban Line Local 常磐線各駅停車 | JL | JL19 Ayase to JL32 Toride |
| Keiyō Line 京葉線 | JE | JE01 Tokyo to JE17 Chibaminato |
| Musashino Line 武蔵野線 | JM | JM10 Nishi-Funabashi to JM35 Fuchuhommachi |
| Nambu Line 南武線 | JN | JN01 Kawasaki to JN26 Tachikawa |
| Yokohama Line 横浜線 | JH | JH13 Higashi-Kanagawa to JH32 Hachioji |
| Ōme Line 青梅線 | JC | JC51 Nishi-Tachikawa to JC74 Oku-Tama |
| Itsukaichi Line 五日市線 | JC | JC81 Kumagawa to JC86 Musashi-Itsukaichi |
| Tsurumi Line 鶴見線 | JI | JI01 Tsurumi to JI10 Ogimachi |
| Narita Line 成田線 | JO | JO28 Chiba to JO37 Narita Airport Terminal 1 |
| Chūō Main Line (Hatsukari–Shiojiri) 中央本線 | CO | CO33 Hatsukari to CO61 Shiojiri |
| **JR West** | | |
| Osaka Loop Line 大阪環状線 | O | O01 Tennoji to O19 Shin-Imamiya (loop) |
| JR Kyōto / Kōbe Line JR京都線・神戸線 | A | A31 Kyoto to A85 Himeji |
| Yamatoji Line 大和路線 | Q | Q17 JR Namba to Q39 Kamo |
| Hanwa Line 阪和線 | R | R20 Tennoji to R54 Wakayama |
| JR Tōzai Line JR東西線 | H | H41 Kyobashi to H49 Amagasaki |
| Gakkentoshi Line (Katamachi) 学研都市線 | H | H18 Kizu to H41 Kyobashi |
| Fukuchiyama Line (JR Takarazuka) 福知山線 | G | G47 Osaka to G69 Sasayamaguchi |
| Biwako Line 琵琶湖線 | A | A09 Nagahama to A31 Kyoto |
| Kosei Line 湖西線 | B | B08 Tsuruga to B31 Kyoto |
| Sagano Line 嵯峨野線 | E | E01 Kyoto to E16 Sonobe |
| Osaka Higashi Line おおさか東線 | F | F01 Osaka to F15 Kyuhoji |
| Sakurajima Line 桜島線 | P | P14 Nishikujo to P17 Sakurajima |
| Kansai Airport Line 関西空港線 | S | S45 Hineno to S47 Kansai Airport |
| Hokuriku Main Line 北陸本線 | A | A01 Tsuruga to A12 Maibara |
| **JR Hokkaido** | | |
| Chitose Line 千歳線 | H | H02 Naebo to H18 Tomakomai |
| Hakodate Main Line (Sōen–Kuromatsunai) 函館本線 | S | S02 Soen to S30 Kuromatsunai |
| Hakodate Main Line (Atsubetsu–Asahikawa) 函館本線 | A | A04 Atsubetsu to A28 Asahikawa |
| Hakodate Main Line (Higashi-Mori–Shikabe) 函館本線 | N | N63 Higashi-Mori to N68 Shikabe |
| Sasshō Line 学園都市線 | G | G03 Hachiken to G14 Hokkaido-Iryodaigaku |
| **JR Shikoku** | | |
| Dosan Line (Tadotsu–Kōchi) 土讃線 | D | D12 Tadotsu to D45 Kochi |
| Dosan Line (Kōchi–Kubokawa) 土讃線 | K | K00 Kochi to K26 Kubokawa |
| Kōtoku Line 高徳線 | T | T00 Tokushima to T28 Takamatsu |
| Yosan Line 予讃線 | Y | Y00 Takamatsu to Y55 Matsuyama |
| Yosan Line (Matsuyama–Uwajima) 予讃線 | U | U00 Matsuyama to U28 Uwajima |
| Yosan Line (Mukaibara–Iyo-Ōzu) 予讃線 | S | S06 Mukaibara to S18 Iyo-Ozu |
| **JR Kyushu** | | |
| Kagoshima Main Line 鹿児島本線 | JA | JA00 Hakata to JA31 Mojiko |

45 lines and 1023 stations. Station numbers, kanji and romaji come from the station tables on English Wikipedia (see DATA.md for sources, method and licence). Hiragana readings were checked by converting them back to romaji and comparing, which catches most errors but not every long-vowel spelling. Line colours are approximate and unchecked. Only lines whose Wikipedia tables carry complete station numbers are included, so Shinkansen, JR Central's Tōkaidō section and most of Hokkaido, Kyushu and Shikoku are not covered yet. Fix `data/lines.json` if anything is off. To add a line, append an entry in the same format (`[kanji, kana, romaji, number]` per station), then run `python3 tools/build.py`.

## Web

```bash
python3 tools/build.py        # regenerates web/lines.js from data/lines.json
python3 -m http.server        # then open http://localhost:8000/web/
```

Tap the sign for settings (line, station, direction, ride mode, theme, clock format, custom sign).
`python3 tools/build.py --standalone out.html` writes a single self-contained file.

## iOS (needs a Mac with Xcode 15 or later, iOS 17+)

```bash
brew install xcodegen
xcodegen                      # creates Ekimei.xcodeproj from project.yml
open Ekimei.xcodeproj
```

Before building, set your team and bundle ids (`com.bshayler.ekimei` and `com.bshayler.ekimei.widget` in `project.yml`, or in Xcode).

Then on the device: long-press the Home Screen, add the **Ekimei** widget, long-press it and choose Edit Widget to pick a station, direction, ride mode and appearance. Put the phone in landscape on a charger and StandBy will show it.

Notes on StandBy:

- StandBy shows small widgets, so the small layout is the one that matters. It is a square version of the sign with the station name, a line map of nearby stops, the neighbouring stations and a live clock.
- StandBy removes the widget background and, in Night Mode, tints everything red. The sign switches to its deep-green night colours when the background is removed.
- Ride mode pre-computes the next 12 hours of stations as timeline entries, so the sign moves along the line without waking the app.
- The app has a full-screen mode that keeps the display awake, if you want the wide sign instead of a widget.

## Deploy

**Web (GitHub Pages).** In the repo, open Settings, then Pages, set Source to "Deploy from a branch", branch `main`, folder `/ (root)`. The sign is then at `https://<user>.github.io/jr-standby/` (the root page redirects to `web/`). Pages on a free account needs a public repo. On the iPhone or iPad, open that URL in Safari, tap Share, then Add to Home Screen. Launched from the Home Screen it runs full screen with no Safari bar. After editing `data/lines.json`, run `python3 tools/build.py` and commit `web/lines.js` too.

**iOS (device install).** Run `xcodegen`, open the project, pick your team under Signing & Capabilities on both targets, plug in the device and press Run. A free Apple ID works but the install expires after 7 days. For a longer-lived install use a paid developer account and TestFlight.

## Layout

```
data/lines.json            station data for every line (single source of truth)
web/                       HTML page (index.html) and generated lines.js
tools/build.py             generates web/lines.js and an optional standalone page
ios/Ekimei/Shared/         models and the SwiftUI sign view (app and widget)
ios/Ekimei/Widget/         widget, timeline provider and configuration intent
ios/Ekimei/App/            companion app
project.yml                XcodeGen project spec
```


## StandBy: Left and Right widgets

Add **Sign – Left** (station name) and **Sign – Right** (clock and line map) side by side in StandBy and they read as one sign.
Both take their settings from the app (line, station, direction, ride mode, appearance), so you change them in one place.
**Background** can be *Sign colours*, *Black* or *None*. iOS may strip widget backgrounds in StandBy itself.

Setup: the app and the widget share settings through an App Group. Change `group.com.bshayler.ekimei` in
`SharedSettings.swift` and `project.yml` to your own, and enable the App Groups capability for both targets.
