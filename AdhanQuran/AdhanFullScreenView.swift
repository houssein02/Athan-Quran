import SwiftUI

/// Full-screen adhan shown when prayer time enters while the app is open,
/// or when the app is opened from a prayer notification.
/// The adhan sound starts automatically; the button stops it and closes.
struct AdhanFullScreenView: View {
    let prayer: PrayerTime
    let adhanIndex: Int
    let onClose: () -> Void

    @EnvironmentObject private var audio: AudioPlayerManager

    var body: some View {
        ZStack {
            IslamicBackground()
            VStack(spacing: Theme.isTV ? 44 : 24) {
                DomeHeader()
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: Theme.isTV ? 120 : 72))
                    .foregroundStyle(Theme.gold)

                Text("حان وقت صلاة \(prayer.nameAr)")
                    .font(.system(size: Theme.isTV ? 84 : 40, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text(prayer.timeString)
                    .font(.system(size: Theme.isTV ? 72 : 36, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.gold)
                    .monospacedDigit()

                Text("مسجد Guyancourt UMG")
                    .font(Theme.isTV ? .system(size: 40) : .title3)
                    .foregroundStyle(.white.opacity(0.85))

                Text("بصوت المؤذن: \(AudioPlayerManager.muezzin(at: adhanIndex).nameAr)")
                    .font(Theme.isTV ? .system(size: 36) : .title3)
                    .foregroundStyle(.white.opacity(0.85))

                Button {
                    audio.stop()
                    onClose()
                } label: {
                    Label("إيقاف الأذان", systemImage: "stop.fill")
                        .font(Theme.bodyFont)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.gold)
            }
            .padding(Theme.isTV ? 80 : 32)
        }
        .onAppear {
            audio.playAdhan(index: adhanIndex)
        }
    }
}
