import SwiftUI

struct PracticeHubView: View {
    let content: GuideContent
    let palette: StudioPalette
    @Binding var mode: String
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach([("recall", "Active recall"), ("quiz", "Quick quiz"), ("everyday", "Everyday German")], id: \.0) { item in
                    Button { mode = item.0 } label: {
                        Text(item.1).font(.system(size: 11, weight: .medium))
                            .foregroundStyle(mode == item.0 ? palette.ctaInk : palette.inkSecondary)
                            .padding(.horizontal, 14).padding(.vertical, 7)
                            .background(mode == item.0 ? palette.ctaFill : Color.clear).contentShape(Rectangle())
                    }.buttonStyle(.plain).studyFocus(palette)
                        .accessibilityAddTraits(mode == item.0 ? .isSelected : [])
                }
            }.clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(palette.hairlineStrong, lineWidth: 0.75))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28).padding(.top, 24)
            if mode == "quiz" { PracticeView(content: content, palette: palette) }
            else if mode == "everyday" { EverydayView(palette: palette) }
            else { ActiveRecallView(content: content, palette: palette) }
        }
    }
}
