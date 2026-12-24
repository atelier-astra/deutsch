import SwiftUI
import AppKit

struct StudioNavItem: Identifiable {
    let id: String
    let title: String
    let symbol: String
}

/// Shared native shell; study pages are supplied by the application.
struct StudioShell<Content: View>: View {
    @Binding var selection: String
    let items: [StudioNavItem]
    @ViewBuilder let content: (String, StudioPalette) -> Content

    @Environment(\.colorScheme) private var systemScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("studio.surface") private var surface = StudioSurfaceMode.system.rawValue
    @AppStorage("studio.translucency") private var translucency = 1.0
    @AppStorage("studio.sidebarExpanded") private var expanded = false
    @AppStorage("studio.motion") private var motion = true
    @State private var showingSettings = false
    @State private var showingCommands = false
    @State private var query = ""
    @State private var commandIndex = 0
    @FocusState private var focusedNav: String?
    @FocusState private var commandFocused: Bool

    private var mode: StudioSurfaceMode { StudioSurfaceMode(rawValue: surface) ?? .system }
    private var palette: StudioPalette { StudioPalette.resolve(mode, systemScheme: systemScheme) }
    private var translucent: Bool { translucency > 0 && !reduceTransparency }
    private var filteredItems: [StudioNavItem] { items.filter { query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) } }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .frame(width: expanded ? 204 : 74)
                .background { material(.sidebar, color: palette.sidebar, opacity: palette.sidebarTintOpacity(translucencyLevel: translucency, isTranslucent: translucent)) }
            Rectangle().fill(palette.hairline).frame(width: 0.75)
            Group {
                if showingSettings { settings }
                else { content(selection, palette) }
            }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background { material(.underWindowBackground, color: palette.canvas, opacity: palette.canvasTintOpacity(translucencyLevel: translucency, isTranslucent: translucent)) }
        }
        .background(StudioWindowConfigurator(isDark: mode == .system ? nil : palette.isDark, isTranslucent: translucent, canvasColor: palette.canvas).frame(width: 0, height: 0))
        .foregroundStyle(palette.inkPrimary)
        .frame(minWidth: 960, minHeight: 640)
        .preferredColorScheme(mode == .system ? nil : palette.preferredColorScheme)
        .background {
            Group {
                Button("Toggle Sidebar") { toggleSidebar() }.keyboardShortcut("\\", modifiers: .command)
                Button("Commands") { query = ""; commandIndex = 0; showingCommands = true }.keyboardShortcut("k", modifiers: .command)
                Button("Settings") { showingSettings = true }.keyboardShortcut(",", modifiers: .command)
                Button("Toggle Paper / Blackboard") { toggleSurface() }.keyboardShortcut("t", modifiers: [.command, .option])
            }.hidden()
        }
        .sheet(isPresented: $showingCommands) { commands }
    }

    @ViewBuilder private func material(_ kind: NSVisualEffectView.Material, color: Color, opacity: Double) -> some View {
        ZStack {
            if translucent { StudioVisualEffectBackdrop(material: kind, isDark: palette.isDark) }
            color.opacity(opacity)
            StudioGrainOverlay(isDark: palette.isDark).allowsHitTesting(false)
        }.ignoresSafeArea()
    }

    private var sidebar: some View {
        VStack(spacing: 0) {
            if expanded {
                HStack(spacing: 9) {
                    StudioGuideMark(palette: palette).frame(width: 22, height: 22)
                    Text("Deutsch").font(.system(size: 18, design: .serif)).lineLimit(1)
                    Spacer(minLength: 0)
                    Button { toggleSidebar() } label: {
                        Image(systemName: "sidebar.left").font(.system(size: 12)).foregroundStyle(palette.inkSecondary).frame(width: 28, height: 26).contentShape(Rectangle())
                    }.buttonStyle(.plain).focusEffectDisabled().focused($focusedNav, equals: "__sidebar")
                        .overlay { if focusedNav == "__sidebar" { RoundedRectangle(cornerRadius: 4).stroke(palette.amber, lineWidth: 1.5) } }
                        .help("Collapse sidebar (⌘\\)").accessibilityLabel("Collapse sidebar")
                }.padding(.horizontal, 16).padding(.top, 44).padding(.bottom, 18)
                Rectangle().fill(palette.hairline).frame(height: 0.75).padding(.horizontal, 16).padding(.bottom, 12)
            } else {
                VStack(spacing: 10) {
                    Button { toggleSidebar() } label: {
                        StudioGuideMark(palette: palette).frame(width: 23, height: 23).frame(width: 28, height: 24).contentShape(Rectangle())
                    }.buttonStyle(.plain).focusEffectDisabled()
                        .help("Expand sidebar (⌘\\)").accessibilityLabel("Expand sidebar")
                    Button { toggleSidebar() } label: {
                        Image(systemName: "sidebar.left").font(.system(size: 12.5)).foregroundStyle(palette.inkTertiary).frame(width: 28, height: 24).contentShape(Rectangle())
                    }.buttonStyle(.plain).focusEffectDisabled().focused($focusedNav, equals: "__sidebar")
                        .overlay { if focusedNav == "__sidebar" { RoundedRectangle(cornerRadius: 4).stroke(palette.amber, lineWidth: 1.5) } }
                        .help("Expand sidebar (⌘\\)").accessibilityLabel("Expand sidebar")
                    Rectangle().fill(palette.hairline).frame(width: 24, height: 0.75).padding(.top, 2)
                }.frame(maxWidth: .infinity).padding(.top, 44).padding(.bottom, 12)
            }
            ScrollView(showsIndicators: false) {
              VStack(spacing: 0) {
                ForEach(items) { item in
                    Button {
                        selection = item.id
                        showingSettings = false
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: item.symbol).font(.system(size: 15, weight: .medium)).frame(width: 20)
                            if expanded { Text(item.title).font(.system(size: 12, weight: .medium)); Spacer(minLength: 0) }
                        }
                        .frame(maxWidth: .infinity, minHeight: 32, alignment: expanded ? .leading : .center)
                        .padding(.horizontal, expanded ? 19 : 0)
                        .background(!showingSettings && selection == item.id ? palette.surfaceHover : .clear)
                        .overlay(alignment: .leading) {
                            if !showingSettings && selection == item.id { Rectangle().fill(palette.inkPrimary).frame(width: 2.5).padding(.vertical, 7) }
                        }
                        .overlay { if focusedNav == item.id { RoundedRectangle(cornerRadius: 4).stroke(palette.amber, lineWidth: 1.5).padding(3) } }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain).focusEffectDisabled().focused($focusedNav, equals: item.id)
                    .help(item.title).accessibilityLabel(item.title).accessibilityAddTraits(!showingSettings && selection == item.id ? .isSelected : [])
                }
              }
            }.frame(maxHeight: .infinity, alignment: .top)
            Button { query = ""; commandIndex = 0; showingCommands = true } label: {
                railLabel("Commands", symbol: "magnifyingglass")
            }.buttonStyle(.plain).focusEffectDisabled().focused($focusedNav, equals: "__commands")
                .overlay { if focusedNav == "__commands" { RoundedRectangle(cornerRadius: 4).stroke(palette.amber, lineWidth: 1.5).padding(3) } }
                .help("Commands (⌘K)").accessibilityLabel("Commands")
            Button { showingSettings = true } label: {
                railLabel("Settings", symbol: "slider.horizontal.3")
            }.buttonStyle(.plain).focusEffectDisabled().focused($focusedNav, equals: "__settings")
                .overlay { if focusedNav == "__settings" { RoundedRectangle(cornerRadius: 4).stroke(palette.amber, lineWidth: 1.5).padding(3) } }
                .help("Settings (⌘,)").accessibilityLabel("Settings")
            Rectangle().fill(palette.hairline).frame(height: 0.75).padding(.horizontal, expanded ? 16 : 12).padding(.vertical, 8)
            Button { toggleSurface() } label: {
                HStack(spacing: 6) {
                    Image(systemName: palette.isDark ? "doc.plaintext" : "moon.fill").font(.system(size: 11.5))
                    if expanded { Text(palette.isDark ? "Paper" : "Blackboard").font(.system(size: 10.5, weight: .medium)) }
                }
                .foregroundStyle(palette.inkSecondary).frame(maxWidth: .infinity).frame(height: 26)
                .background(palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 5))
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(palette.hairline, lineWidth: 0.8))
                .contentShape(Rectangle())
            }.buttonStyle(StudioTactileButtonStyle()).focusEffectDisabled().focused($focusedNav, equals: "__surface")
                .overlay { if focusedNav == "__surface" { RoundedRectangle(cornerRadius: 5).stroke(palette.amber, lineWidth: 1.5) } }
                .padding(.horizontal, expanded ? 16 : 12)
                .help(palette.isDark ? "Switch to Paper (⌥⌘T)" : "Switch to Blackboard (⌥⌘T)")
                .accessibilityLabel(palette.isDark ? "Switch to Paper" : "Switch to Blackboard")
            Color.clear.frame(height: 18)
        }
    }

    private func railLabel(_ title: String, symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).font(.system(size: 14)).frame(width: 20)
            if expanded { Text(title).font(.system(size: 12)); Spacer(minLength: 0) }
        }
        .frame(maxWidth: .infinity, minHeight: 36, alignment: expanded ? .leading : .center)
        .padding(.horizontal, expanded ? 19 : 0).contentShape(Rectangle())
    }

    private func toggleSurface() {
        surface = (palette.isDark ? StudioSurfaceMode.paper : StudioSurfaceMode.blackboard).rawValue
    }

    private func toggleSidebar() {
        if motion && !reduceMotion { withAnimation(.easeOut(duration: 0.16)) { expanded.toggle() } }
        else { expanded.toggle() }
    }

    private var settings: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("STUDIO PREFERENCES").font(.system(size: 9, weight: .semibold, design: .monospaced)).tracking(1.2).foregroundStyle(palette.inkTertiary)
                        Text("Settings").font(.system(size: 26, design: .serif)).foregroundStyle(palette.inkPrimary)
                        Text("Make your study space your own.").font(.system(size: 12.5, design: .serif)).italic().foregroundStyle(palette.inkSecondary)
                    }
                    Spacer()
                    Button { showingSettings = false } label: {
                        Text("Done").font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(palette.ctaInk).padding(.horizontal, 14).padding(.vertical, 7)
                            .background(palette.ctaFill, in: RoundedRectangle(cornerRadius: 6))
                    }.buttonStyle(StudioTactileButtonStyle()).keyboardShortcut(.cancelAction).focusEffectDisabled()
                }
                Rectangle().fill(palette.hairline).frame(height: 0.85)
                VStack(alignment: .leading, spacing: 12) {
                    settingsEyebrow("STUDIO SURFACE")
                    HStack(spacing: 10) {
                        ForEach(StudioSurfaceMode.allCases) { option in
                            let selected = mode == option
                            Button { surface = option.rawValue } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(spacing: 7) {
                                        surfaceSwatch(option)
                                        Text(option.label).font(.system(size: 12, weight: selected ? .semibold : .medium)).foregroundStyle(palette.inkPrimary)
                                    }
                                    Text(option == .system ? "Follow your Mac" : option == .paper ? "Archival drafting paper" : "Matte mineral slate")
                                        .font(.system(size: 10)).foregroundStyle(palette.inkSecondary).lineLimit(1)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading).padding(11)
                                .background(selected ? palette.surfaceElevated : palette.surfaceSubtle, in: RoundedRectangle(cornerRadius: 7))
                                .overlay(RoundedRectangle(cornerRadius: 7).stroke(selected ? palette.inkPrimary : palette.hairline, lineWidth: selected ? 1.1 : 0.8))
                                .contentShape(Rectangle())
                            }.buttonStyle(.plain).focusEffectDisabled().accessibilityAddTraits(selected ? .isSelected : [])
                        }
                    }
                    StudioDraftingSlider(title: "Translucency Intensity", value: $translucency, palette: palette)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Translucency intensity")
                        .accessibilityValue("\(Int((translucency * 100).rounded())) percent")
                        .accessibilityAdjustableAction { direction in
                            switch direction {
                            case .increment: translucency = min(1, translucency + 0.02)
                            case .decrement: translucency = max(0, translucency - 0.02)
                            @unknown default: break
                            }
                        }
                    if reduceTransparency { Text("macOS Reduce Transparency is enabled.").font(.caption).foregroundStyle(palette.inkSecondary) }
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Subtle Studio Motion").font(.system(size: 12, weight: .medium))
                            Text("Quiet transitions that respect your Mac’s Reduce Motion setting.").font(.system(size: 11)).foregroundStyle(palette.inkSecondary)
                        }
                        Spacer()
                        Toggle("Subtle Studio Motion", isOn: $motion).labelsHidden().tint(palette.amber)
                    }.padding(.vertical, 4)
                    if reduceMotion { Text("macOS Reduce Motion is enabled.").font(.caption).foregroundStyle(palette.inkSecondary) }
                }
                Rectangle().fill(palette.hairline).frame(height: 0.85)
                VStack(alignment: .leading, spacing: 10) {
                    settingsEyebrow("KEYBOARD SHORTCUTS")
                    settingsShortcut("⌘K", "Open command palette")
                    settingsShortcut("⌘\\", "Expand or collapse the sidebar")
                    settingsShortcut("⌥⌘T", "Switch Paper / Blackboard")
                    settingsShortcut("⌘,", "Open settings")
                }
            }
            .frame(maxWidth: 760, alignment: .leading).padding(.horizontal, 38).padding(.vertical, 34)
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }
    private func settingsEyebrow(_ text: String) -> some View {
        Text(text).font(.system(size: 9, weight: .semibold, design: .monospaced)).tracking(1.1).foregroundStyle(palette.inkTertiary)
    }
    private func settingsShortcut(_ key: String, _ title: String) -> some View {
        HStack {
            Text(title).font(.system(size: 12)).foregroundStyle(palette.inkPrimary)
            Spacer()
            Text(key).font(.system(size: 10.5, weight: .medium, design: .monospaced)).foregroundStyle(palette.inkSecondary)
        }.padding(.vertical, 3).overlay(alignment: .bottom) { Rectangle().fill(palette.hairline).frame(height: 0.75).offset(y: 4) }
    }
    @ViewBuilder private func surfaceSwatch(_ mode: StudioSurfaceMode) -> some View {
        if mode == .system {
            HStack(spacing: 0) {
                StudioPalette.paper.canvas
                StudioPalette.blackboard.canvas
            }.frame(width: 15, height: 15).clipShape(Circle()).overlay(Circle().stroke(palette.hairlineStrong, lineWidth: 0.75))
        } else {
            Circle().fill(mode == .paper ? StudioPalette.paper.canvas : StudioPalette.blackboard.canvas)
                .frame(width: 15, height: 15).overlay(Circle().stroke(palette.hairlineStrong, lineWidth: 0.75))
        }
    }

    private func executeCommand() {
        guard filteredItems.indices.contains(commandIndex) else { return }
        selection = filteredItems[commandIndex].id
        showingSettings = false
        showingCommands = false
    }

    private var commands: some View {
        VStack(alignment: .leading, spacing: 0) {
            TextField("Go to a section…", text: $query)
                .textFieldStyle(.plain).focusEffectDisabled().focused($commandFocused)
                .font(.system(size: 16)).padding(18)
                .onChange(of: query) { _, _ in commandIndex = 0 }
                .onSubmit { executeCommand() }
                .onMoveCommand { direction in
                    guard !filteredItems.isEmpty else { return }
                    if direction == .down { commandIndex = min(commandIndex + 1, filteredItems.count - 1) }
                    if direction == .up { commandIndex = max(commandIndex - 1, 0) }
                }
                .overlay(alignment: .bottom) { Rectangle().fill(commandFocused ? palette.amber : palette.hairline).frame(height: 1) }
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    ForEach(Array(filteredItems.enumerated()), id: \.element.id) { index, item in
                        Button { selection = item.id; showingSettings = false; showingCommands = false } label: {
                            HStack { Image(systemName: item.symbol).frame(width: 22); Text(item.title); Spacer(); Image(systemName: "arrow.turn.down.left").foregroundStyle(palette.inkTertiary) }
                                .padding(.horizontal, 18).padding(.vertical, 10).background(index == commandIndex ? palette.surfaceHover : .clear).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                        Rectangle().fill(palette.hairline).frame(height: 0.75)
                    }
                    Button { showingCommands = false; showingSettings = true } label: {
                        HStack { Image(systemName: "slider.horizontal.3").frame(width: 22); Text("Settings"); Spacer() }.padding(.horizontal, 18).padding(.vertical, 10).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
            }.frame(maxHeight: 320)
        }.frame(width: 460).foregroundStyle(palette.inkPrimary).background(palette.surfaceElevated)
            .onAppear { commandFocused = true }
    }
}

/// An open conversation mark, finished with a single ochre point.
private struct StudioGuideMark: View {
    let palette: StudioPalette
    var body: some View {
        Canvas { context, size in
            let s = min(size.width, size.height)
            let x = (size.width - s) / 2
            let y = (size.height - s) / 2
            func point(_ a: CGFloat, _ b: CGFloat) -> CGPoint { CGPoint(x: x + s * a, y: y + s * b) }
            // One quiet, open-page stroke and a single ochre point.
            var mark = Path()
            mark.move(to: point(0.16, 0.30))
            mark.addLine(to: point(0.16, 0.60))
            mark.addQuadCurve(to: point(0.50, 0.70), control: point(0.33, 0.54))
            mark.addQuadCurve(to: point(0.84, 0.60), control: point(0.67, 0.54))
            mark.addLine(to: point(0.84, 0.30))
            context.stroke(mark, with: .color(palette.inkPrimary), style: StrokeStyle(lineWidth: max(1.3, s * 0.065), lineCap: .round, lineJoin: .round))
            let dot = CGRect(x: x + s * 0.78, y: y + s * 0.09, width: s * 0.10, height: s * 0.10)
            context.fill(Path(ellipseIn: dot), with: .color(palette.amber))
        }.accessibilityHidden(true)
    }
}

/// Match the reference apps' full-bleed, draggable native window chrome.
private struct StudioWindowConfigurator: NSViewRepresentable {
    let isDark: Bool?
    let isTranslucent: Bool
    let canvasColor: Color

    func makeNSView(context: Context) -> NSView {
        let view = NSView(frame: .zero)
        DispatchQueue.main.async { configure(view.window) }
        return view
    }
    func updateNSView(_ view: NSView, context: Context) {
        DispatchQueue.main.async { configure(view.window) }
    }
    @MainActor private func configure(_ window: NSWindow?) {
        guard let window else { return }
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground = true
        window.appearance = isDark.flatMap { NSAppearance(named: $0 ? .darkAqua : .aqua) }
        window.isOpaque = !isTranslucent
        window.backgroundColor = isTranslucent ? .clear : NSColor(canvasColor)
        window.minSize = NSSize(width: 960, height: 640)
    }
}
