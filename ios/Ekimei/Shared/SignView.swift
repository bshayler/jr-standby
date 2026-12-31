import SwiftUI

/// Washi-and-green palette. The brand green is the Yamanote Line colour; the seal red is the hanko stamp.
struct SignTheme {
    let paper: Color
    let ink: Color
    let muted: Color
    let brand: Color
    let seal: Color

    static let light = SignTheme(paper: Color(hex: "#f4f1e4"), ink: Color(hex: "#14281b"), muted: Color(hex: "#5d6e5a"),
                                 brand: Color(hex: "#80c241"), seal: Color(hex: "#cf3a26"))
    static let dark = SignTheme(paper: Color(hex: "#0d2216"), ink: Color(hex: "#f1efdd"), muted: Color(hex: "#9db59a"),
                                brand: Color(hex: "#80c241"), seal: Color(hex: "#e4513a"))
    /// Cream-on-black, for the Black and None backgrounds.
    static let night = SignTheme(paper: .black, ink: Color(hex: "#f1efdd"), muted: Color(hex: "#9db59a"),
                                 brand: Color(hex: "#80c241"), seal: Color(hex: "#e4513a"))

    /// Picks the palette. A removed container background (StandBy) counts as dark.
    static func resolve(appearance: Appearance, backdrop: Backdrop, scheme: ColorScheme, forceDark: Bool = false) -> SignTheme {
        if backdrop != .panel { return .night }
        if forceDark { return .dark }
        switch appearance {
        case .light: return .light
        case .dark: return .dark
        case .system: return scheme == .dark ? .dark : .light
        }
    }
}

enum SignPart { case full, left, right }

/// Seigaiha: rows of overlapping wave scales, drawn as arcs.
struct Seigaiha: Shape {
    let scale: CGFloat
    func path(in r: CGRect) -> Path {
        var p = Path()
        let d = scale * 2, rowH = scale / 2
        var row = 0
        var y = r.maxY + rowH
        while y > r.minY - scale {
            var x = (row % 2 == 0 ? 0 : scale) - scale
            while x < r.maxX + scale {
                for k in [1.0, 0.66, 0.32] {
                    let rad = scale * k
                    // Upper half circle as a polyline, so the drawing direction cannot be flipped by the coordinate system.
                    for s in 0...20 {
                        let a = Double.pi + Double.pi * Double(s) / 20
                        let pt = CGPoint(x: x + rad * CGFloat(cos(a)), y: y + rad * CGFloat(sin(a)))
                        if s == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
                    }
                }
                x += d
            }
            y -= rowH; row += 1
        }
        return p
    }
}

struct Triangle: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

/// The station sign. Wide frames (iPad, medium widget, app) set the name in vertical kanji beside the details;
/// square and tall frames (small widget, StandBy) stack everything.
/// The clock uses Text(_:style:), which keeps itself up to date inside widgets.
struct SignView: View {
    let line: Line
    let index: Int
    let dir: Int
    let theme: SignTheme
    var backdrop: Backdrop = .panel
    var part: SignPart = .full
    /// Gap between the two StandBy widgets, in sign units (a widget is 60 units wide).
    var seam: CGFloat = 6
    /// Which parts to show (date, next station, line map).
    var opts = SignOptions()
    /// The time to show. Widgets pass their timeline entry's date; when nil the clock ticks by itself (app).
    var now: Date? = nil

    private var current: Station { line.stations[index] }
    private var previous: Station? { line.neighbour(of: index, step: -dir) }
    private var next: Station? { line.neighbour(of: index, step: dir) }

    /// A clock or date label that is correct both in widgets (fixed entry date) and in the app (updates every minute).
    @ViewBuilder
    private func clock(time: Bool) -> some View {
        if let now {
            stamp(now, time: time)
        } else {
            TimelineView(.everyMinute) { ctx in stamp(ctx.date, time: time) }
        }
    }

    private func format(_ d: Date, _ pattern: String, template: Bool) -> String {
        let f = DateFormatter()
        if template { f.locale = .current; f.setLocalizedDateFormatFromTemplate(pattern) }
        else { f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = pattern }
        return f.string(from: d)
    }

    private func stamp(_ d: Date, time: Bool) -> Text {
        if time {
            switch opts.clock {
            case .auto: return Text(d, style: .time)
            case .h12: return Text(format(d, "h:mm a", template: false))
            case .h24: return Text(format(d, "HH:mm", template: false))
            }
        }
        switch opts.dateFormat {
        case .full: return Text(d, style: .date)
        case .short: return Text(format(d, "MMMd", template: true))
        case .weekday: return Text(format(d, "EEEMMMd", template: true))
        }
    }

    /// Accent colour for rules and labels.
    private var accent: Color { opts.accent == .line ? line.tint : theme.brand }

    private func mincho(_ size: CGFloat) -> Font { .custom("HiraMinProN-W6", fixedSize: size) }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let wide = w / max(h, 1) >= 1.25
            let u = wide ? min(w / 100, h / 52) : w / 60

            ZStack {
                if part != .full {
                    seamless(w: w, h: h)
                } else if backdrop == .panel {
                    theme.paper
                    Seigaiha(scale: u * 5.5)
                        .stroke(theme.brand.opacity(0.26), lineWidth: u * 0.3)
                        .frame(height: h * 0.44)
                        .mask(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom))
                        .frame(maxHeight: .infinity, alignment: .bottom)
                } else if backdrop == .black {
                    Color.black
                }

                if part != .full {
                    EmptyView()
                } else if wide {
                    HStack(spacing: u * 4) {
                        verticalName(u: u)
                            .padding(.trailing, u * 4)
                            .overlay(alignment: .trailing) { Rectangle().fill(accent).frame(width: u * 0.5) }
                        VStack(alignment: .leading, spacing: u * 1.5) {
                            header(u: u)
                            Spacer(minLength: 0)
                            reading(u: u, wide: true)
                            Spacer(minLength: 0)
                            bottom(u: u, count: 11, full: true)
                        }
                    }
                    .padding(.horizontal, u * 4).padding(.vertical, u * 3.2)
                } else {
                    VStack(spacing: u * 1.5) {
                        header(u: u)
                        Spacer(minLength: 0)
                        horizontalName(u: u)
                        reading(u: u, wide: false)
                        Spacer(minLength: 0)
                        bottom(u: u, count: 7, full: false)
                    }
                    .padding(.horizontal, u * 3.5).padding(.vertical, u * 3)
                }
            }
            .frame(width: w, height: h)
        }
    }

    // MARK: StandBy halves

    /// One wide sign drawn once, then cropped: the left widget shows its left end and the right widget its right end.
    /// The strip between them (the gap iOS leaves between widgets) is simply skipped, so with a Black or None
    /// background the two read as one picture. Nothing important is placed on the seam.
    private func seamless(w: CGFloat, h: CGFloat) -> some View {
        let u = w / 60
        let gap = u * seam
        let W = 2 * w + gap
        let pad = u * 3.5
        let bandH: CGFloat = { switch opts.map { case .full: return u * 15; case .arrow: return u * 6; case .none: return 0 } }()
        let extra: CGFloat = { switch opts.map { case .full: return u * 2.5; case .arrow: return u * 1.5; case .none: return 0 } }()
        return ZStack(alignment: .topLeading) {
            if backdrop == .panel {
                theme.paper
                Seigaiha(scale: u * 5.5)
                    .stroke(theme.brand.opacity(0.26), lineWidth: u * 0.3)
                    .frame(width: W, height: h * 0.44)
                    .mask(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom))
                    .frame(width: W, height: h, alignment: .bottom)
            } else if backdrop == .black {
                Color.black
            }
            leftSide(u: u, w: w, h: h, pad: pad, bandH: bandH + extra)
                .frame(width: w, height: h)
            rightSide(u: u, w: w, h: h, pad: pad, bandH: bandH + extra)
                .frame(width: w, height: h)
                .offset(x: w + gap)
            (opts.map == .full ? AnyView(band(u: u, w: w, gap: gap, pad: pad)) : opts.map == .arrow ? AnyView(arrowLine(u: u, W: W, pad: pad)) : AnyView(EmptyView()))
                .frame(width: W, height: bandH, alignment: .top)
                .offset(y: h - pad - bandH)
        }
        .frame(width: W, height: h, alignment: .topLeading)
        .offset(x: part == .left ? 0 : -(w + gap))
        .frame(width: w, height: h, alignment: .topLeading)
        .clipped()
    }

    private func leftSide(u: CGFloat, w: CGFloat, h: CGFloat, pad: CGFloat, bandH: CGFloat) -> some View {
        let box = u * 6.4
        let chars = Array(current.kanji)
        let size = u * min(12.5, 26 / CGFloat(max(1, chars.count)))
        return VStack(spacing: 0) {
            HStack(spacing: u * 1.4) {
                if opts.showSeal { seal(u: u, box: box) }
                if opts.showLineMark { lineMark(u: u, box: box) }
                Spacer(minLength: 0)
            }
            HStack(spacing: u * 3) {
                VStack(spacing: size * 0.04) {
                    ForEach(Array(chars.enumerated()), id: \.offset) { _, c in
                        Text(c == "ー" ? "｜" : String(c)).font(mincho(size))
                    }
                }
                .foregroundStyle(theme.ink)
                .frame(maxHeight: .infinity)
                Rectangle().fill(accent).frame(width: u * 0.5).padding(.vertical, u * 2)
                VStack(alignment: .leading, spacing: u * 0.8) {
                    Spacer(minLength: 0)
                    if opts.showKana { Text(current.kana).font(mincho(u * 3.6)).foregroundStyle(theme.muted) }
                    if opts.showRomaji { Text(current.romaji).font(.system(size: u * 6, weight: .bold)).foregroundStyle(theme.ink) }
                }
                .lineLimit(1).minimumScaleFactor(0.4)
                Spacer(minLength: 0)
            }
            .padding(.top, u * 1.5)
            .padding(.bottom, u * 1.5)
        }
        .padding(.horizontal, pad).padding(.top, pad)
        .padding(.bottom, pad + bandH)
    }

    private func rightSide(u: CGFloat, w: CGFloat, h: CGFloat, pad: CGFloat, bandH: CGFloat) -> some View {
        let bare = !opts.showDate && !opts.showNext
        return VStack(alignment: .leading, spacing: u * 1.5) {
            if bare { Spacer(minLength: 0) }
            clock(time: true)
                .font(.system(size: u * (bare ? 14 : 12) * (opts.bigClock ? 1.2 : 1), weight: .bold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.4)
                .foregroundStyle(theme.ink)
            if bare { Spacer(minLength: 0) }
            if opts.showDate { clock(time: false)
                .font(.system(size: u * 4, weight: .medium))
                .lineLimit(1).minimumScaleFactor(0.5)
                .foregroundStyle(theme.muted) }
            if !bare { Spacer(minLength: 0) }
            if opts.showNext, let n = next {
                HStack(alignment: .firstTextBaseline, spacing: u * 1.5) {
                    Text("次は").font(mincho(u * 3.4)).foregroundStyle(accent)
                    Text(n.kanji).font(mincho(u * 6.5)).foregroundStyle(theme.ink)
                }
                .lineLimit(1).minimumScaleFactor(0.4)
                Text(n.romaji).font(.system(size: u * 3.4, weight: .medium)).foregroundStyle(theme.muted)
                    .lineLimit(1).minimumScaleFactor(0.5)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, pad).padding(.top, pad)
        .padding(.bottom, pad + bandH)
    }

    /// Bottom of the full sign: the station map, a plain arrow, or nothing.
    @ViewBuilder
    private func bottom(u: CGFloat, count: Int, full: Bool) -> some View {
        switch opts.map {
        case .full: strip(u: u, count: count, full: full)
        case .arrow:
            HStack(spacing: -u * 0.6) {
                Capsule().fill(line.tint).frame(height: u * 1.2)
                Triangle().fill(line.tint).frame(width: u * 3.2, height: u * 4.2)
            }
        case .none: EmptyView()
        }
    }

    /// Just the line and its arrowhead, running through both widgets.
    private func arrowLine(u: CGFloat, W: CGFloat, pad: CGFloat) -> some View {
        let arrow = u * 3
        return ZStack(alignment: .topLeading) {
            Capsule().fill(line.tint)
                .frame(width: W - 2 * pad - arrow, height: u * 1.2)
                .position(x: pad + (W - 2 * pad - arrow) / 2, y: u * 3)
            Triangle().fill(line.tint).frame(width: u * 3.2, height: u * 4.2)
                .position(x: W - pad - u * 1.4, y: u * 3)
        }
    }

    /// The green line map, one capsule running through both widgets. Dots are placed in two groups so none lands in the gap.
    private func band(u: CGFloat, w: CGFloat, gap: CGFloat, pad: CGFloat) -> some View {
        let W = 2 * w + gap
        let win = line.mapWindow(index: index, dir: dir, count: 11)
        let n = win.indices.count
        let nl = n / 2
        let nr = n - nl
        let arrow = win.hasNext ? u * 3 : 0
        let leftA = pad + u, leftB = w - pad - u
        let rightA = w + gap + pad + u, rightB = W - pad - arrow - u
        func x(_ i: Int) -> CGFloat {
            if i < nl { return nl <= 1 ? (leftA + leftB) / 2 : leftA + CGFloat(i) * (leftB - leftA) / CGFloat(nl - 1) }
            let j = i - nl
            return nr <= 1 ? (rightA + rightB) / 2 : rightA + CGFloat(j) * (rightB - rightA) / CGFloat(nr - 1)
        }
        return ZStack(alignment: .topLeading) {
            Capsule().fill(line.tint)
                .frame(width: W - 2 * pad - arrow, height: u * 1.2)
                .position(x: pad + (W - 2 * pad - arrow) / 2, y: u * 3)
            if win.hasNext {
                Triangle().fill(line.tint).frame(width: u * 3.2, height: u * 4.2)
                    .position(x: W - pad - u * 1.4, y: u * 3)
            }
            ForEach(win.indices.indices, id: \.self) { i in
                dot(i: i, cur: win.current, u: u).position(x: x(i), y: u * 3)
            }
            if opts.showNeighbours {
                HStack(alignment: .top) {
                    neighbour(previous, tag: "前", u: u, full: false, trailing: false)
                    Spacer(minLength: 0)
                    neighbour(next, tag: "次", u: u, full: false, trailing: true)
                }
                .padding(.horizontal, pad)
                .frame(width: W)
                .offset(y: u * 7)
            }
        }
    }

    // MARK: name

    private func verticalName(u: CGFloat) -> some View {
        let chars = Array(current.kanji)
        let size = u * min(20, 46 / CGFloat(max(1, chars.count)))
        return VStack(spacing: size * 0.04) {
            ForEach(Array(chars.enumerated()), id: \.offset) { _, c in
                Text(c == "ー" ? "｜" : String(c)).font(mincho(size))
            }
        }
        .foregroundStyle(theme.ink)
        .frame(maxHeight: .infinity)
    }

    private func horizontalName(u: CGFloat) -> some View {
        Text(current.kanji)
            .font(mincho(u * min(20, 54 / CGFloat(max(1, current.kanji.count)))))
            .tracking(u * 0.3)
            .lineLimit(1).minimumScaleFactor(0.3)
            .foregroundStyle(theme.ink)
    }

    private func reading(u: CGFloat, wide: Bool) -> some View {
        VStack(alignment: wide ? .leading : .center, spacing: u * 0.6) {
            if opts.showKana {
                Text(current.kana)
                    .font(mincho(u * 4.4)).tracking(u * 1.0)
                    .foregroundStyle(theme.muted)
            }
            if opts.showRomaji {
                Text(current.romaji)
                    .font(.system(size: u * (wide ? 9 : 7), weight: .bold))
                    .foregroundStyle(theme.ink)
            }
        }
        .lineLimit(1).minimumScaleFactor(0.3)
    }

    // MARK: header

    private func header(u: CGFloat) -> some View {
        let box = u * 6.4
        return HStack(spacing: u * 1.6) {
            clock(time: true)
                .font(.system(size: u * 5.2, weight: .bold)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
                .foregroundStyle(theme.ink)
            Spacer(minLength: 0)
            if opts.showSeal { seal(u: u, box: box) }
            if opts.showLineMark { lineMark(u: u, box: box) }
        }
        .frame(height: box)
    }

    private func seal(u: CGFloat, box: CGFloat) -> some View {
        VStack(spacing: 0) {
            Text(line.pre).font(mincho(u * 1.7))
            Text(current.number).font(mincho(u * 3.3)).monospacedDigit()
        }
        .foregroundStyle(Color(hex: "#fff7ea"))
        .frame(width: box, height: box)
        .background(RoundedRectangle(cornerRadius: u * 0.9).fill(theme.seal))
        .rotationEffect(.degrees(-4))
    }

    private func lineMark(u: CGFloat, box: CGFloat) -> some View {
        Text(line.ch)
            .font(mincho(u * 3.6))
            .foregroundStyle(.white)
            .frame(width: box, height: box)
            .background(Circle().fill(line.tint))
    }

    // MARK: line map

    private func strip(u: CGFloat, count: Int, full: Bool) -> some View {
        let win = line.mapWindow(index: index, dir: dir, count: count)
        return VStack(spacing: u) {
            HStack(spacing: 0) {
                ZStack {
                    Capsule().fill(line.tint).frame(height: u * 1.2)
                    HStack(spacing: 0) {
                        ForEach(win.indices.indices, id: \.self) { i in
                            dot(i: i, cur: win.current, u: u)
                            if i < win.indices.count - 1 { Spacer(minLength: 0) }
                        }
                    }
                }
                .frame(height: u * 6)
                if win.hasNext {
                    Triangle().fill(line.tint).frame(width: u * 3.2, height: u * 4.2).padding(.leading, -u * 0.6)
                }
            }
            if opts.showNeighbours {
            HStack(alignment: .top) {
                neighbour(previous, tag: "前", u: u, full: full, trailing: false)
                Spacer(minLength: u * 3)
                neighbour(next, tag: "次", u: u, full: full, trailing: true)
            }
            }
        }
    }

    @ViewBuilder
    private func dot(i: Int, cur: Int, u: CGFloat) -> some View {
        if i == cur {
            Circle().fill(theme.paper)
                .overlay(Circle().stroke(theme.seal, lineWidth: u * 0.8))
                .frame(width: u * 5.2, height: u * 5.2)
                .background(Circle().stroke(line.tint, lineWidth: u * 0.5).padding(-u * 0.8))
        } else {
            Circle().fill(i < cur ? line.tint : theme.paper)
                .overlay(Circle().stroke(line.tint, lineWidth: u * 0.5))
                .frame(width: u * 2.2, height: u * 2.2)
        }
    }

    private func neighbour(_ s: Station?, tag: String, u: CGFloat, full: Bool, trailing: Bool) -> some View {
        VStack(alignment: trailing ? .trailing : .leading, spacing: u * 0.2) {
            if full {
                Text(s == nil ? " " : tag).font(.system(size: u * 2.1, weight: .bold)).foregroundStyle(accent)
            }
            Text(s?.kanji ?? " ").font(mincho(u * (full ? 3.2 : 3.8))).foregroundStyle(theme.ink)
            if full {
                Text(s?.romaji ?? " ").font(.system(size: u * 2.1, weight: .medium)).foregroundStyle(theme.muted)
            }
        }
        .lineLimit(1).minimumScaleFactor(0.5)
    }
}

#Preview("Wide", traits: .fixedLayout(width: 844, height: 390)) {
    SignView(line: Line.fallback, index: 1, dir: 1, theme: .dark)
}

#Preview("Small", traits: .fixedLayout(width: 170, height: 170)) {
    SignView(line: Line.fallback, index: 1, dir: 1, theme: .light)
}
