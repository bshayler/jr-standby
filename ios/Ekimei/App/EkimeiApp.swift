import SwiftUI

@main
struct EkimeiApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @State private var s = SignSettings.load()
    @State private var fullScreen = false
    @Environment(\.colorScheme) private var scheme

    private var theme: SignTheme { SignTheme.resolve(appearance: s.appearance, backdrop: s.backdrop, scheme: scheme) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Line") {
                    Picker("Line", selection: $s.lineID) {
                        ForEach(Line.companies, id: \.self) { company in
                            Section(company) {
                                ForEach(Line.all.filter { $0.company == company }) { Text($0.name).tag($0.id) }
                            }
                        }
                    }
                    .onChange(of: s.lineID) { _, _ in s.index = s.line.start }
                    Picker("Station", selection: $s.index) {
                        ForEach(s.line.stations.indices, id: \.self) { i in
                            let st = s.line.stations[i]
                            Text("\(s.line.pre)\(st.number)  \(st.kanji)  \(st.romaji)").tag(i)
                        }
                    }
                    Toggle("Reverse direction", isOn: $s.reversed)
                    Picker("Ride mode", selection: $s.ride) {
                        ForEach(RideMode.allCases) { Text($0.label).tag($0) }
                    }
                }
                Section("Look") {
                    Picker("Appearance", selection: $s.appearance) {
                        ForEach(Appearance.allCases) { Text($0.label).tag($0) }
                    }
                    Picker("Background", selection: $s.backdrop) {
                        ForEach(Backdrop.allCases) { Text($0.label).tag($0) }
                    }
                }
                Section {
                    Toggle("Date", isOn: Binding(get: { s.options.showDate }, set: { s.showDate = $0 }))
                    Toggle("Next station", isOn: Binding(get: { s.options.showNext }, set: { s.showNext = $0 }))
                    Toggle("Station number", isOn: Binding(get: { s.options.showSeal }, set: { s.showSeal = $0 }))
                    Toggle("Line mark", isOn: Binding(get: { s.options.showLineMark }, set: { s.showLineMark = $0 }))
                    Toggle("Hiragana reading", isOn: Binding(get: { s.options.showKana }, set: { s.showKana = $0 }))
                    Toggle("Romaji name", isOn: Binding(get: { s.options.showRomaji }, set: { s.showRomaji = $0 }))
                    Toggle("Neighbour station names", isOn: Binding(get: { s.options.showNeighbours }, set: { s.showNeighbours = $0 }))
                    Toggle("Larger clock", isOn: Binding(get: { s.options.bigClock }, set: { s.bigClock = $0 }))
                    Picker("Clock format", selection: Binding(get: { s.options.clock }, set: { s.clock = $0 })) {
                        ForEach(ClockFormat.allCases) { Text($0.label).tag($0) }
                    }
                    Picker("Date format", selection: Binding(get: { s.options.dateFormat }, set: { s.dateFormat = $0 })) {
                        ForEach(DateFormatStyle.allCases) { Text($0.label).tag($0) }
                    }
                    Picker("Accent colour", selection: Binding(get: { s.options.accent }, set: { s.accent = $0 })) {
                        ForEach(AccentStyle.allCases) { Text($0.label).tag($0) }
                    }
                    Picker("Bottom line", selection: Binding(get: { s.options.map }, set: { s.map = $0 })) {
                        ForEach(MapStyle.allCases) { Text($0.label).tag($0) }
                    }
                } header: {
                    Text("Show on the sign")
                } footer: {
                    Text("Turn things off for a simpler sign. The kanji station name and the clock always stay.")
                }
                Section("StandBy preview") {
                    GeometryReader { geo in
                        let side = (geo.size.width - geo.size.width * 0.0) / (2 + CGFloat(s.seam) / 60)
                        HStack(spacing: side * CGFloat(s.seam) / 60) {
                            pane(.left).frame(width: side, height: side)
                            pane(.right).frame(width: side, height: side)
                        }
                    }
                    .aspectRatio(2.1, contentMode: .fit)
                    .listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
                    .listRowBackground(Color.black)
                    VStack(alignment: .leading) {
                        Text("Gap between widgets").font(.footnote).foregroundStyle(.secondary)
                        Slider(value: $s.seam, in: 0...16, step: 0.5)
                    }
                    NavigationLink("StandBy setup guide") { StandByGuide() }
                }
                Section {
                    sign(.full).aspectRatio(2.1, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .listRowInsets(EdgeInsets())
                    Button("Show full screen") { fullScreen = true }
                } header: {
                    Text("Full sign")
                } footer: {
                    Text("Full screen keeps the display awake. Turn the device to landscape and put it on a charger.")
                }
                Section("About") {
                    Text("Station data from English Wikipedia, licensed CC BY-SA 4.0. Ekimei is an independent app and is not affiliated with any railway company.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Ekimei 駅名")
            .onChange(of: s) { _, new in new.save() }
        }
        .fullScreenCover(isPresented: $fullScreen) {
            sign(.full)
                .background(s.backdrop == .clear ? Color.black : Color.clear)
                .ignoresSafeArea()
                .persistentSystemOverlays(.hidden)
                .statusBarHidden()
                .onTapGesture { fullScreen = false }
                .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
                .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        }
    }

    private func sign(_ part: SignPart) -> some View {
        SignView(line: s.line, index: s.safeIndex, dir: s.dir, theme: theme, backdrop: s.backdrop, part: part, seam: CGFloat(s.seam), opts: s.options)
    }

    private func pane(_ part: SignPart) -> some View {
        sign(part)
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(s.backdrop == .panel ? 0 : 0.15)))
    }
}

struct StandByGuide: View {
    private let steps = [
        "Settings › StandBy: turn StandBy on.",
        "Charge the iPhone and lay it on its side (landscape). StandBy starts on its own.",
        "Touch and hold the widget area, then tap + (or Customize).",
        "Pick Ekimei, then add “Sign – Left” on the left and “Sign – Right” on the right.",
        "Change line, station or background in this app. The widgets update right away.",
    ]

    var body: some View {
        List {
            ForEach(Array(steps.enumerated()), id: \.offset) { i, text in
                Label(text, systemImage: "\(i + 1).circle.fill")
            }
            Section {
                Text("iOS may remove widget backgrounds in StandBy by itself, and the Night Mode (red) option tints everything. Setting Background to Black or None makes the two halves read as one sign either way.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("StandBy guide")
    }
}
