# App Store listing: Ekimei

Everything to paste into App Store Connect. Character counts are checked.

## App information
| Field | Value | Limit |
|---|---|---|
| Name | Ekimei – Station Sign Clock (27) | 30 |
| Subtitle | Japan station sign for StandBy (30) | 30 |
| Keywords | `japanese,train,railway,tokyo,yamanote,widget,nightstand,desk,kanji,osaka,transit,subway,shinkansen` (98) | 100 |
| Promotional text | Turn your StandBy screen into a Japanese station sign. Pick a line and a stop, and let the next station roll in as you work. (124) | 170 |
| Category | Primary: Lifestyle · Secondary: Utilities | |
| Price | Tier 1 ($0.99) | |
| Age rating | 4+ (answer "None" to every question) | |
| Copyright | 2026 Brian Shayler | |
| Support URL | https://bshayler.github.io/jr-standby/site/support.html | |
| Marketing URL | https://bshayler.github.io/jr-standby/site/ | |
| Privacy Policy URL | https://bshayler.github.io/jr-standby/site/privacy.html | |

The keyword field leaves out words already in the name and subtitle (station, sign, clock, StandBy, Japan). It avoids "JR" and other companies' names.

## Description
Ekimei turns your charging iPhone into a Japanese station name sign with a live clock.

Pick a line and a station and your StandBy screen becomes a washi-and-green sign with the name in kanji, the reading in hiragana and romaji, the station number in a red seal and a line map with the next stop.

TWO WIDGETS, ONE SIGN
Add Sign – Left and Sign – Right side by side in StandBy. Set the background to None and the green line runs straight across the gap between them. A seam slider lets you fine-tune it on your phone.

45 LINES, OVER 1,000 STATIONS
Yamanote, Chūō, Keihin-Tōhoku, Shōnan-Shinjuku, Tōzai, Osaka Loop, Kansai and more, plus Hokkaido, Shikoku and Kyushu lines. Station numbers and readings are checked line by line.

RIDE MODE
Let the sign move to the next station every 5, 15 or 30 minutes, as if you were on the train.

THREE WAYS TO LOOK
Washi cream, forest green, or pure black so only the sign glows. Switch background to None, Black or Sign colours.

ALSO ON iPAD AND HOME SCREEN
Use the full-screen sign on iPad, or add the configurable Station Sign widget to your Home Screen.

PRIVATE BY DESIGN
No account, no ads, no tracking. Everything works offline and nothing leaves your device.

One purchase, no subscription.

Ekimei is an independent app and is not affiliated with any railway company. Station data from English Wikipedia (CC BY-SA 4.0).

## What's New (version 1.0)
First release: Left and Right StandBy widgets, 45 lines, ride mode, and three looks.

## App Privacy (App Store Connect › App Privacy)
Select **Data Not Collected**. The app has no network access, analytics or accounts.

## Export compliance
The app uses no encryption beyond Apple's. `ITSAppUsesNonExemptEncryption` is already set to NO in the project, so you won't be asked on each upload.

## Review notes
Ekimei is a clock and sign for the iPhone StandBy screen. No sign-in is required.
To see the widgets: (1) open the app and choose a line and station, (2) go to Settings › StandBy and turn it on, (3) put the iPhone on its side on a charger, (4) touch and hold the widget screen, tap +, and add "Sign – Left" and "Sign – Right" from Ekimei.
The app works offline. Station data comes from English Wikipedia (CC BY-SA 4.0); attribution is in the app (About) and on the website.

## Screenshots (appstore/screenshots, also zipped as screenshots-all-sizes.zip)
Six connected panels per size. Upload them in order 1 to 6.
| Display | Size | Folder |
|---|---|---|
| iPhone 6.9" (required) | 1320 × 2868 | iphone-6.9in-1320x2868 |
| iPhone 6.5" | 1284 × 2778 | iphone-6.5in-1284x2778 |
| iPhone 6.3" | 1206 × 2622 | iphone-6.3in-1206x2622 |
| iPhone 6.1" | 1179 × 2556 | iphone-6.1in-1179x2556 |
| iPad 13" (required for iPad) | 2064 × 2752 | ipad-13in-2064x2752 |
| iPad 12.9" | 2048 × 2732 | ipad-12.9in-2048x2732 |

App Store Connect only requires the 6.9" iPhone and 13" iPad sets and scales them for the other sizes, so the extra folders are optional.

The six panels are cut from one continuous panorama (`appstore/panorama.html`), so the landscape phones and the green line map run across neighbouring screenshots. Upload them in order 1 to 6. The StandBy and settings images inside are real captures from the app (`appstore/real/`); the ride-mode panel is drawn from the app's design, so swap in a capture if you want. Regenerate by loading `panorama.html` from the repo root over a local web server and slicing the output into panels.

## Submission checklist
1. Join the Apple Developer Program ($99/year). Done if you can already upload builds.
2. Set `APP_STORE_URL` on the website and replace the support email in `site/support.html`.
3. In Xcode, set the version to 1.0 and the build number, then Product › Archive and upload.
4. In App Store Connect create the app with the bundle ID `com.bshayler.ekimei`.
5. Paste the text above, upload the screenshots, set price tier 1, fill App Privacy and choose the build.
6. Add Sign – Left / Sign – Right to your review notes if Apple asks how to see the widgets.
7. Submit for review.
