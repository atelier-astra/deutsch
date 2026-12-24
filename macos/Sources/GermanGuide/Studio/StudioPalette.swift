import AppKit
import SwiftUI

// =============================================================================
// Atelier Astra Design System — Drop-In SwiftUI Token & Primitive Starter
// Target: macOS 14.0+, Swift 6
// Reference: https://github.com/atelier-astra/design-system
// =============================================================================

/// User-selectable surface mode. Fresh Atelier Astra macOS apps default to `.system`.
public enum StudioSurfaceMode: String, CaseIterable, Codable, Identifiable, Sendable {
    case system
    case blackboard
    case paper

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .system: "Match macOS"
        case .blackboard: "Blackboard"
        case .paper: "Paper"
        }
    }
}

/// Tactile Paper & Blackboard design token palette.
/// - **Archival Drafting Paper (Light):** Warm cotton paper + deep charcoal ink + mineral accents.
/// - **Matte Blackboard (Dark):** Mineral chalkboard slate + warm chalk ink + pastel chalk accents.
public struct StudioPalette: Sendable {
    public let isDark: Bool

    public let canvas: Color
    public let sidebar: Color
    public let surfaceElevated: Color
    public let surfaceSubtle: Color
    public let surfaceHover: Color
    public let hairline: Color
    public let hairlineStrong: Color

    public let inkPrimary: Color
    public let inkSecondary: Color
    public let inkTertiary: Color

    public let ctaFill: Color
    public let ctaInk: Color

    public let amber: Color
    public let sage: Color
    public let terracotta: Color
    public let slate: Color
    public let plum: Color

    public var preferredColorScheme: ColorScheme {
        isDark ? .dark : .light
    }

    public static let blackboard = StudioPalette(
        isDark: true,
        canvas: Color(red: 0.090, green: 0.102, blue: 0.098),          // #171A19
        sidebar: Color(red: 0.071, green: 0.082, blue: 0.078),         // #121514
        surfaceElevated: Color(red: 0.118, green: 0.133, blue: 0.125), // #1E2220
        surfaceSubtle: Color(red: 0.941, green: 0.925, blue: 0.890).opacity(0.042),
        surfaceHover: Color(red: 0.941, green: 0.925, blue: 0.890).opacity(0.068),
        hairline: Color(red: 0.941, green: 0.925, blue: 0.890).opacity(0.11),
        hairlineStrong: Color(red: 0.941, green: 0.925, blue: 0.890).opacity(0.24),
        inkPrimary: Color(red: 0.941, green: 0.925, blue: 0.890),      // #F0ECE3 warm chalk
        inkSecondary: Color(red: 0.608, green: 0.624, blue: 0.592),    // #9B9F97 chalk dust
        inkTertiary: Color(red: 0.424, green: 0.443, blue: 0.416),     // #6C716A
        ctaFill: Color(red: 0.941, green: 0.925, blue: 0.890),         // #F0ECE3 chalk block
        ctaInk: Color(red: 0.082, green: 0.094, blue: 0.090),          // #151817
        amber: Color(red: 0.898, green: 0.710, blue: 0.404),           // #E5B567 chalk ochre
        sage: Color(red: 0.525, green: 0.722, blue: 0.569),            // #86B891 sage chalk
        terracotta: Color(red: 0.875, green: 0.478, blue: 0.388),      // #DF7A63 terracotta chalk
        slate: Color(red: 0.529, green: 0.671, blue: 0.761),           // #87ABC2 slate chalk
        plum: Color(red: 0.718, green: 0.600, blue: 0.788)             // #B799C9 lavender chalk
    )

    public static let paper = StudioPalette(
        isDark: false,
        canvas: Color(red: 0.969, green: 0.957, blue: 0.929),          // #F7F4ED archival cotton paper
        sidebar: Color(red: 0.937, green: 0.925, blue: 0.890),         // #EFECE3 warm linen rail
        surfaceElevated: Color(red: 0.988, green: 0.984, blue: 0.969), // #FCFBF7 crisp card sheet
        surfaceSubtle: Color(red: 0.102, green: 0.098, blue: 0.090).opacity(0.040),
        surfaceHover: Color(red: 0.102, green: 0.098, blue: 0.090).opacity(0.062),
        hairline: Color(red: 0.875, green: 0.851, blue: 0.800),        // #DFD9CC ruled ink
        hairlineStrong: Color(red: 0.765, green: 0.737, blue: 0.682),  // #C3BCAE
        inkPrimary: Color(red: 0.102, green: 0.098, blue: 0.090),      // #1A1917 charcoal ink
        inkSecondary: Color(red: 0.420, green: 0.396, blue: 0.361),    // #6B655C warm stone
        inkTertiary: Color(red: 0.588, green: 0.561, blue: 0.514),     // #968F83
        ctaFill: Color(red: 0.114, green: 0.110, blue: 0.102),         // #1D1C1A matte ink block
        ctaInk: Color(red: 0.969, green: 0.957, blue: 0.929),          // #F7F4ED
        amber: Color(red: 0.706, green: 0.510, blue: 0.165),           // #B4822A drafting ochre
        sage: Color(red: 0.267, green: 0.431, blue: 0.318),            // #446E51 forest sage
        terracotta: Color(red: 0.761, green: 0.322, blue: 0.212),      // #C25236 vermilion clay
        slate: Color(red: 0.302, green: 0.420, blue: 0.490),           // #4D6B7D drafting slate
        plum: Color(red: 0.478, green: 0.361, blue: 0.541)             // #7A5C8A mineral plum
    )

    public static func resolve(_ mode: StudioSurfaceMode, systemScheme: ColorScheme) -> StudioPalette {
        switch mode {
        case .blackboard: .blackboard
        case .paper: .paper
        case .system: systemScheme == .dark ? .blackboard : .paper
        }
    }

    /// Opacity tint over `NSVisualEffectView` for a given `translucencyLevel` (0.0 Matte ... 1.0 Frosted).
    public func canvasTintOpacity(translucencyLevel level: Double, isTranslucent: Bool) -> Double {
        guard isTranslucent else { return 1.0 }
        let clamped = min(1.0, max(0.0, level))
        return isDark ? max(0.14, 0.96 - 0.80 * clamped) : max(0.22, 0.96 - 0.72 * clamped)
    }

    public func sidebarTintOpacity(translucencyLevel level: Double, isTranslucent: Bool) -> Double {
        guard isTranslucent else { return 1.0 }
        let clamped = min(1.0, max(0.0, level))
        return isDark ? max(0.08, 0.90 - 0.80 * clamped) : max(0.16, 0.92 - 0.74 * clamped)
    }

    /// Muted architectural paper-cut / dusty-chalk fills for treemaps and categorical visualizations.
    public func treemapFill(index: Int) -> Color {
        if isDark {
            let swatches: [Color] = [
                Color(red: 0.165, green: 0.212, blue: 0.231), // #2A363B dusty slate
                Color(red: 0.243, green: 0.212, blue: 0.149), // #3E3626 dusty ochre
                Color(red: 0.149, green: 0.216, blue: 0.169), // #26372B dusty sage
                Color(red: 0.243, green: 0.173, blue: 0.153), // #3E2C27 dusty terracotta
                Color(red: 0.196, green: 0.192, blue: 0.173), // #32312C warm slate stone
                Color(red: 0.196, green: 0.169, blue: 0.227)  // #322B3A dusty plum
            ]
            return swatches[abs(index) % swatches.count]
        } else {
            let swatches: [Color] = [
                Color(red: 0.659, green: 0.702, blue: 0.725), // #A8B3B9 muted slate paper
                Color(red: 0.831, green: 0.706, blue: 0.482), // #D4B47B warm ochre paper
                Color(red: 0.647, green: 0.729, blue: 0.620), // #A5BA9E soft sage paper
                Color(red: 0.792, green: 0.580, blue: 0.494), // #CA947E dusty terracotta paper
                Color(red: 0.808, green: 0.784, blue: 0.729), // #CEC8BA warm stone paper
                Color(red: 0.745, green: 0.718, blue: 0.659)  // #BEB7A8 archival linen paper
            ]
            return swatches[abs(index) % swatches.count]
        }
    }

    public func treemapBorder(index: Int) -> Color {
        isDark ? inkPrimary.opacity(0.14) : inkPrimary.opacity(0.10)
    }

    public func barAccent(index: Int) -> Color {
        let accents = [slate, amber, sage, terracotta, plum, inkSecondary]
        return accents[abs(index) % accents.count]
    }
}

/// Tactile press-scale & subtle hover micro-interaction for matte ink/chalk controls.
public struct StudioTactileButtonStyle: ButtonStyle {
    public var scaleAmount: CGFloat

    public init(scaleAmount: CGFloat = 0.982) {
        self.scaleAmount = scaleAmount
    }

    public func makeBody(configuration: Configuration) -> some View {
        Content(configuration: configuration, scaleAmount: scaleAmount)
    }

    private struct Content: View {
        let configuration: Configuration
        let scaleAmount: CGFloat
        @State private var isHovered = false

        var body: some View {
            configuration.label
                .opacity(configuration.isPressed ? 0.86 : (isHovered ? 0.94 : 1.0))
                .scaleEffect(configuration.isPressed ? scaleAmount : 1.0)
                .animation(.spring(response: 0.18, dampingFraction: 0.80), value: configuration.isPressed)
                .animation(.easeOut(duration: 0.12), value: isHovered)
                .onHover { isHovered = $0 }
        }
    }
}

/// Flat hairline ledger row hover & selection tint (zero nested card borders).
public struct StudioLedgerRowModifier: ViewModifier {
    let palette: StudioPalette
    let isSelected: Bool
    @State private var isHovered = false

    public func body(content: Content) -> some View {
        content
            .background(
                Rectangle()
                    .fill(
                        isSelected
                            ? palette.surfaceHover
                            : (isHovered ? palette.surfaceSubtle : Color.clear)
                    )
            )
            .onHover { hovering in
                withAnimation(.easeOut(duration: 0.10)) {
                    isHovered = hovering
                }
            }
    }
}

public extension View {
    func studioLedgerRow(palette: StudioPalette, isSelected: Bool = false) -> some View {
        modifier(StudioLedgerRowModifier(palette: palette, isSelected: isSelected))
    }
}

/// Deterministic one-shot procedural mineral/cotton grain overlay (0% idle CPU).
public struct StudioGrainOverlay: View {
    public let isDark: Bool

    public init(isDark: Bool) {
        self.isDark = isDark
    }

    public var body: some View {
        Canvas(opaque: false, rendersAsynchronously: false) { ctx, size in
            var seed: UInt64 = isDark ? 0x517C_C1B7_2722_0A95 : 0x9E37_79B9_7F4A_7C15
            @inline(__always) func nextRand() -> UInt64 {
                seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
                return seed
            }

            let dotCount = Int(min(2_600, (size.width * size.height) / 360))
            let lightSpeck = isDark
                ? Color(red: 0.95, green: 0.93, blue: 0.89).opacity(0.026)
                : Color(red: 0.18, green: 0.16, blue: 0.13).opacity(0.022)
            let darkSpeck = isDark
                ? Color.black.opacity(0.055)
                : Color(red: 0.45, green: 0.40, blue: 0.33).opacity(0.024)

            for i in 0..<dotCount {
                let rx = Double(nextRand() >> 32) / Double(UInt32.max)
                let ry = Double(nextRand() >> 32) / Double(UInt32.max)
                let x = CGFloat(rx) * size.width
                let y = CGFloat(ry) * size.height
                let side: CGFloat = (i & 3) == 0 ? 1.5 : 1.0
                ctx.fill(
                    Path(CGRect(x: x, y: y, width: side, height: side)),
                    with: .color((i & 1) == 0 ? lightSpeck : darkSpeck)
                )
            }
        }
        .drawingGroup()
        .allowsHitTesting(false)
    }
}

/// Native macOS behind-window frosted backdrop for translucent Paper & Blackboard surfaces.
public struct StudioVisualEffectBackdrop: NSViewRepresentable {
    public let material: NSVisualEffectView.Material
    public let isDark: Bool

    public init(material: NSVisualEffectView.Material, isDark: Bool) {
        self.material = material
        self.isDark = isDark
    }

    public func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.blendingMode = .behindWindow
        view.state = .active
        view.material = material
        view.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        return view
    }

    public func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.blendingMode = .behindWindow
        nsView.state = .active
        nsView.material = material
        nsView.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
    }
}

/// Crisp monospaced ink/chalk stamp badge (`SAFE`, `DEAD`, `LAN`, `RUNNING`).
public struct StudioStampBadge: View {
    public let text: String
    public let tint: Color

    public init(text: String, tint: Color) {
        self.text = text
        self.tint = tint
    }

    public var body: some View {
        Text(text)
            .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
            .tracking(0.5)
            .foregroundStyle(tint)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(tint.opacity(0.10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .strokeBorder(tint.opacity(0.45), lineWidth: 0.75)
                    )
            )
    }
}

/// Minimalist tri-state square ink/chalk checkbox (drafting ledger style).
public struct StudioCheckbox: View {
    public enum CheckState: Sendable { case unchecked, partial, checked }

    public let state: CheckState
    public let palette: StudioPalette
    public let action: () -> Void

    public init(state: CheckState, palette: StudioPalette, action: @escaping () -> Void) {
        self.state = state
        self.palette = palette
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                    .fill(state == .unchecked ? Color.clear : palette.ctaFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                            .strokeBorder(
                                state == .unchecked ? palette.hairlineStrong : palette.ctaFill,
                                lineWidth: 1.0
                            )
                    )
                    .frame(width: 15, height: 15)

                if state == .checked {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(palette.ctaInk)
                } else if state == .partial {
                    Rectangle()
                        .fill(palette.ctaInk)
                        .frame(width: 7.5, height: 1.6)
                }
            }
            .frame(width: 22, height: 22)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Full-width precision horizontal drafting tick-mark ruler with segmented chalk/mineral proportional bar.
public struct DraftingRulerMeter: View {
    public struct Segment: Identifiable, Sendable {
        public let id: String
        public let fraction: Double
        public let color: Color

        public init(id: String, fraction: Double, color: Color) {
            self.id = id
            self.fraction = fraction
            self.color = color
        }
    }

    public let segments: [Segment]
    public let palette: StudioPalette
    public var isScanning: Bool
    public var tickCount: Int

    @State private var scanPhase: CGFloat = -0.25

    public init(
        segments: [Segment],
        palette: StudioPalette,
        isScanning: Bool = false,
        tickCount: Int = 56
    ) {
        self.segments = segments
        self.palette = palette
        self.isScanning = isScanning
        self.tickCount = tickCount
    }

    public var body: some View {
        VStack(spacing: 4) {
            Canvas { ctx, size in
                guard tickCount > 1 else { return }
                let step = size.width / CGFloat(tickCount)
                for i in 0...tickCount {
                    let x = CGFloat(i) * step
                    let isMajor = i % 8 == 0
                    let h: CGFloat = isMajor ? 8 : 4.5
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: size.height - h))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                    ctx.stroke(
                        path,
                        with: .color(palette.inkPrimary.opacity(isMajor ? 0.30 : 0.13)),
                        style: StrokeStyle(lineWidth: isMajor ? 1.0 : 0.7)
                    )
                }
            }
            .frame(height: 9)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                        .fill(palette.surfaceSubtle)
                        .overlay(
                            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                                .strokeBorder(palette.hairline, lineWidth: 0.7)
                        )

                    if isScanning {
                        RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                            .fill(palette.amber.opacity(0.75))
                            .frame(width: geo.size.width * 0.24)
                            .offset(x: scanPhase * geo.size.width)
                            .onAppear {
                                scanPhase = -0.24
                                withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
                                    scanPhase = 0.76
                                }
                            }
                    } else {
                        HStack(spacing: 1.5) {
                            ForEach(segments) { seg in
                                if seg.fraction > 0.002 {
                                    Rectangle()
                                        .fill(seg.color)
                                        .frame(width: max(3, geo.size.width * CGFloat(min(1.0, seg.fraction)) - 1.5))
                                }
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 2.5, style: .continuous))
                    }
                }
            }
            .frame(height: 8.5)
        }
    }
}

/// Joined ink/chalk-bordered segmented control (`List | Treemap | Duplicates`, `CPU | Memory | Ports`).
public struct StudioSegmentedControl<Item: Identifiable & Hashable>: View {
    public let items: [Item]
    @Binding public var selection: Item
    public let title: (Item) -> String
    public let palette: StudioPalette
    public var compact: Bool

    public init(
        items: [Item],
        selection: Binding<Item>,
        title: @escaping (Item) -> String,
        palette: StudioPalette,
        compact: Bool = false
    ) {
        self.items = items
        self._selection = selection
        self.title = title
        self.palette = palette
        self.compact = compact
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                let active = selection == item
                Button {
                    withAnimation(.easeOut(duration: 0.16)) {
                        selection = item
                    }
                } label: {
                    Text(title(item))
                        .font(.system(size: compact ? 10.5 : 11.5, weight: active ? .semibold : .regular))
                        .foregroundStyle(active ? palette.ctaInk : palette.inkSecondary)
                        .padding(.horizontal, compact ? 10 : 13)
                        .padding(.vertical, compact ? 4.5 : 5.5)
                        .background(active ? palette.ctaFill : Color.clear)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if idx < items.count - 1 {
                    Rectangle()
                        .fill(palette.hairlineStrong)
                        .frame(width: 0.75)
                }
            }
        }
        .background(palette.surfaceElevated.opacity(0.65))
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .strokeBorder(palette.hairlineStrong, lineWidth: 0.85)
        )
        .fixedSize(horizontal: true, vertical: true)
    }
}

/// Precision Paper & Blackboard drafting slider with hairline ticks, ochre fill, and live readout.
public struct StudioDraftingSlider: View {
    public let title: String
    @Binding public var value: Double
    public let palette: StudioPalette
    public var defaultValue: Double
    public var leadingLabel: String
    public var trailingLabel: String
    public var compact: Bool

    @State private var isDragging = false

    public init(
        title: String,
        value: Binding<Double>,
        palette: StudioPalette,
        defaultValue: Double = 1.0,
        leadingLabel: String = "MATTE",
        trailingLabel: String = "FROSTED",
        compact: Bool = false
    ) {
        self.title = title
        self._value = value
        self.palette = palette
        self.defaultValue = defaultValue
        self.leadingLabel = leadingLabel
        self.trailingLabel = trailingLabel
        self.compact = compact
    }

    private var clamped: Double {
        min(1.0, max(0.0, value))
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: compact ? 5 : 7) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(title)
                    .font(.system(size: compact ? 11 : 11.5, weight: .medium))
                    .foregroundStyle(palette.inkSecondary)

                Spacer()

                if abs(clamped - defaultValue) > 0.015 {
                    Button {
                        withAnimation(.easeOut(duration: 0.14)) {
                            value = defaultValue
                        }
                    } label: {
                        Text("Reset")
                            .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                            .foregroundStyle(palette.inkTertiary)
                    }
                    .buttonStyle(.plain)
                }

                Text("\(Int((clamped * 100).rounded()))%")
                    .font(.system(size: compact ? 10.5 : 11, weight: .semibold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(palette.inkPrimary)
                    .frame(minWidth: 34, alignment: .trailing)
            }

            GeometryReader { geo in
                let thumbDiameter: CGFloat = compact ? 12 : 13.5
                let usableWidth = max(1, geo.size.width - thumbDiameter)
                let fillWidth = thumbDiameter * 0.5 + usableWidth * CGFloat(clamped)
                let thumbX = usableWidth * CGFloat(clamped)

                ZStack(alignment: .leading) {
                    Canvas { ctx, sz in
                        let ticks = 10
                        for i in 0...ticks {
                            let frac = CGFloat(i) / CGFloat(ticks)
                            let x = thumbDiameter * 0.5 + usableWidth * frac
                            let major = (i == 0 || i == 5 || i == 10)
                            let tickH: CGFloat = major ? 5.5 : 3.5
                            var p = Path()
                            p.move(to: CGPoint(x: x, y: sz.height - tickH))
                            p.addLine(to: CGPoint(x: x, y: sz.height))
                            ctx.stroke(
                                p,
                                with: .color(palette.inkPrimary.opacity(major ? 0.26 : 0.12)),
                                style: StrokeStyle(lineWidth: major ? 0.9 : 0.7)
                            )
                        }
                    }
                    .frame(height: compact ? 20 : 22)

                    Capsule(style: .continuous)
                        .fill(palette.hairline)
                        .frame(height: 3)
                        .offset(y: -2)

                    Capsule(style: .continuous)
                        .fill(palette.amber)
                        .frame(width: max(3, fillWidth), height: 3)
                        .offset(y: -2)

                    Circle()
                        .fill(palette.surfaceElevated)
                        .frame(width: thumbDiameter, height: thumbDiameter)
                        .overlay(
                            Circle()
                                .strokeBorder(isDragging ? palette.amber : palette.inkPrimary, lineWidth: 1.5)
                        )
                        .shadow(color: Color.black.opacity(palette.isDark ? 0.45 : 0.16), radius: 3, y: 1)
                        .scaleEffect(isDragging ? 1.12 : 1.0)
                        .offset(x: thumbX, y: -2)
                        .animation(.easeOut(duration: 0.10), value: isDragging)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            isDragging = true
                            let raw = (drag.location.x - thumbDiameter * 0.5) / usableWidth
                            let quantized = (min(1.0, max(0.0, Double(raw))) * 50.0).rounded() / 50.0
                            if quantized != value {
                                value = quantized
                            }
                        }
                        .onEnded { _ in
                            isDragging = false
                        }
                )
            }
            .frame(height: compact ? 20 : 22)

            if !compact {
                HStack {
                    Text(leadingLabel)
                    Spacer()
                    Text(trailingLabel)
                }
                .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                .tracking(0.9)
                .foregroundStyle(palette.inkTertiary)
            }
        }
        .padding(.horizontal, compact ? 10 : 12)
        .padding(.vertical, compact ? 8 : 10)
        .background(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(palette.surfaceSubtle)
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(palette.hairline, lineWidth: 0.75)
                )
        )
    }
}
