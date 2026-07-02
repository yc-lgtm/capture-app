import SwiftUI

struct ModeSelectionSheet: View {
    var onSelect: (CaptureMode) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            Text("how do you want to capture?")
                .font(.instrument(22))
                .foregroundStyle(AppColor.ink)
                .padding(.top, 26)

            VStack(spacing: 0) {
                ModeCell(
                    title: "Quick",
                    subtitle: "walk through the room. takes 2-4 minutes.",
                    detail: nil,
                    action: { onSelect(.quick) }
                )

                Divider()
                    .frame(height: 0.5)
                    .overlay(AppColor.quietText.opacity(0.22))

                ModeCell(
                    title: "Pro",
                    subtitle: "guided capture with full lighting reconstruction. takes 10-20 minutes.",
                    detail: "best results · slower",
                    action: { onSelect(.pro) }
                )
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .background(Color(uiColor: .systemBackground))
    }
}

private struct ModeCell: View {
    var title: String
    var subtitle: String
    var detail: String?
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.appleDisplay(17, weight: .medium))
                        .foregroundStyle(AppColor.ink)

                    Text(subtitle)
                        .font(.appleText(13))
                        .foregroundStyle(AppColor.quietText)
                        .lineLimit(2)

                    if let detail {
                        Text(detail)
                            .font(.appleText(11))
                            .foregroundStyle(AppColor.peach)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(AppColor.mint)
            }
            .frame(height: 72)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
