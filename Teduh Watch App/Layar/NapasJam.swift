import SwiftUI
import TeduhCore
import WatchKit

struct NapasJam: View {
    let habis: () -> Void
    @State private var jam = PenghitungSesi(
        durasi: WaktuSesi.durasi(PenghitungSesi.durasiBawaan), ritme: .lembut, mulai: .now)

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { konteks in
            let fase = jam.fase(pada: konteks.date)
            LayarJam(judul: "Napas") {
                TokohBernapas(jam: jam)
                Text(fase.arahanPendek).font(.headline)
            } bawah: {
                Text(
                    "Sisa \(Duration.seconds(jam.sisa(pada: konteks.date).rounded(.up)), format: .time(pattern: .minuteSecond(padMinuteToLength: 2)))"
                )
                .font(.footnote)
                .monospacedDigit()
                .foregroundStyle(Color(.teksLembut))
            }
            .onChange(of: fase, initial: true) { _, baru in
                WKInterfaceDevice.current().play(baru == .tarik ? .directionUp : .directionDown)
            }
        }
        .task { if await WaktuSesi.sampaiHabis({ jam.sisa(pada: .now) }) { habis() } }
    }
}

private struct TokohBernapas: View {
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    @Environment(\.isLuminanceReduced) private var redup
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let jam: PenghitungSesi

    var body: some View {
        if !ukuranTeks.isAccessibilitySize {
            TimelineView(.animation(minimumInterval: 1.0 / 20, paused: kurangiGerak || redup)) { konteks in
                let isi = kurangiGerak ? 0.7 : jam.pengembangan(pada: konteks.date)
                Image(.tokohNapas)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 70, height: 54)
                    .scaleEffect(0.88 + 0.2 * isi)
                    .frame(width: 92, height: 92)
                    .background {
                        Circle().strokeBorder(Color(.lila).opacity(0.3), lineWidth: 1.5)
                        Circle().stroke(Color(.lila).opacity(0.18), lineWidth: 1.5).padding(-12)
                    }
            }
            .accessibilityHidden(true)
        }
    }
}
