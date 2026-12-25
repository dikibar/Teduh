import SwiftUI
import TeduhCore
import WatchKit

/// Satu latihan sampai tanggapan. Sesi sudah tercatat sebelum tanggapan ditanyakan.
struct AlurJam: View {
    @Environment(RuangJam.self) private var ruang
    @Environment(\.dismiss) private var tutup
    let aktivitas: Aktivitas
    /// Terisi bila latihan dimulai dari ajakan.
    var ajakan: Ajakan.ID?
    @State private var sudahDitanggapi = false
    @State private var mulai = Date.now
    @State private var jam = PenghitungSesi(durasi: 3600, mulai: .now)
    @State private var tercatat: Momen.ID?
    @State private var sesiPanjang = SesiPanjang()
    @State private var pemutar = PemutarSuara()

    var body: some View {
        Group {
            if sudahDitanggapi, let ajakan {
                WaktuAjakanView { ketepatan in
                    if let ketepatan { ruang.nilaiWaktu(ajakan, ketepatan) }
                    ruang.ajakanTerbuka = nil
                }
            } else if let tercatat {
                TanggapanJam { respons in
                    ruang.tanggapi(tercatat, respons)
                    if ajakan == nil { tutup() } else { sudahDitanggapi = true }
                }
            } else {
                switch aktivitas {
                case .aturNapas: NapasJam { selesai(.selesai) }
                case .amatiSekitar: SekitarJam { selesai($0) }
                case .getaranTenang: GetaranJam { selesai($0) }
                case .suaraTenang: SuaraJam(pemutar: pemutar) { selesai(.selesai) }
                case .pesanDiri: PesanJam()
                case .orangTepercaya: DaftarOrangJam()
                case .relaksasiOtot, .jurnal: EmptyView()
                }
            }
        }
        .onAppear {
            ruang.latihanDimulai()
            if perluSesiPanjang { sesiPanjang.mulai() }
        }
        .onDisappear {
            sesiPanjang.berhenti()
            // Keluar lewat tombol kembali: dicatat berhenti lebih awal (R2).
            if tercatat == nil, dicatat, Sesi.layakDicatat(terpakai) {
                _ = ruang.catat(
                    aktivitas, mulai: mulai, durasi: terpakai,
                    status: aktivitas == .suaraTenang ? .selesai : .terputus)
            }
        }
    }

    /// Membaca pesan atau membuka daftar orang bukan latihan yang dihitung.
    private var dicatat: Bool { aktivitas != .pesanDiri && aktivitas != .orangTepercaya }
    private var perluSesiPanjang: Bool { aktivitas == .aturNapas || aktivitas == .getaranTenang }
    /// Suara yang dijeda tidak dihitung.
    private var terpakai: TimeInterval {
        aktivitas == .suaraTenang ? pemutar.terpakai : jam.terpakai(pada: .now)
    }

    private func selesai(_ status: StatusSesi) {
        guard tercatat == nil else { return }
        sesiPanjang.berhenti()
        guard Sesi.layakDicatat(terpakai) else { return tutup() }
        tercatat = ruang.catat(aktivitas, mulai: mulai, durasi: terpakai, status: status)
    }
}

/// Menunggu sampai waktu habis, juga bila sistem membangunkan sedikit terlambat.
@MainActor
private func tunggu(_ jam: PenghitungSesi) async -> Bool {
    while !jam.habis(pada: .now) {
        do { try await Task.sleep(for: .seconds(jam.sisa(pada: .now)), tolerance: .milliseconds(100)) } catch
        {
            return false
        }
    }
    return true
}

private var durasiLatihan: TimeInterval {
    #if DEBUG
        let uji = UserDefaults.standard.double(forKey: "durasiSesi")
        if uji > 0 { return uji }
    #endif
    return PenghitungSesi.durasiBawaan
}

private struct NapasJam: View {
    let habis: () -> Void
    @State private var jam = PenghitungSesi(durasi: durasiLatihan, ritme: .lembut, mulai: .now)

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
        .task { if await tunggu(jam) { habis() } }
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

private struct SekitarJam: View {
    let selesai: (StatusSesi) -> Void
    @State private var sesi = SesiSekitar()

    var body: some View {
        LayarJam(judul: "Amati") {
            HStack(spacing: 4) {
                ForEach(Indra.allCases) { satu in
                    Capsule()
                        .fill(satu.jumlah >= sesi.indra.jumlah ? Color(.lila) : Color(.timbul))
                        .frame(width: satu == sesi.indra ? 24 : 10, height: 6)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Langkah \(6 - sesi.indra.jumlah) dari 5")
            Tokoh(gambar: .tokohSekitar, tinggi: 38)
            Text(sesi.indra.arahan).font(.body.weight(.medium))
        } bawah: {
            Button(sesi.indra == .kecap ? "Selesai" : "Berikutnya") {
                WKInterfaceDevice.current().play(.click)
                sesi.lanjut()
                if sesi.selesai { selesai(.selesai) }
            }
            .buttonStyle(.krem)
        }
    }
}

private struct GetaranJam: View {
    let selesai: (StatusSesi) -> Void
    @State private var jam = PenghitungSesi(durasi: durasiLatihan, mulai: .now)

    var body: some View {
        LayarJam(judul: "Getaran") {
            Tokoh(gambar: .tokohGetaran, tinggi: 66)
            Text("Rasakan getarannya").font(.body.weight(.medium))
        } bawah: {
            Button {
                selesai(.terputus)
            } label: {
                LabelIkon(judul: "Berhenti", gambar: .ikonStop)
            }
            .buttonStyle(.gelap)
        }
        .task {
            // Jarak tetap dan pelan; tidak perlu diikuti dengan napas.
            while !Task.isCancelled, !jam.habis(pada: .now) {
                WKInterfaceDevice.current().play(.click)
                try? await Task.sleep(for: .seconds(1.6))
            }
            if !Task.isCancelled { selesai(.selesai) }
        }
    }
}

private struct SuaraJam: View {
    let pemutar: PemutarSuara
    let selesai: () -> Void

    var body: some View {
        LayarJam(judul: "Suara") {
            Tokoh(gambar: .tokohSuara, tinggi: 42)
            Text(pemutar.suara.nama).font(.body.weight(.medium))
            Text(pemutar.gagal ? "Belum bisa diputar" : "Tersimpan di jam")
                .font(.footnote)
                .foregroundStyle(Color(.teksLembut))
        } bawah: {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) { tombol }
                VStack(spacing: 6) { tombol }
            }
        }
        .task { pemutar.putar() }
        .task { await pemutar.pantauGangguan() }
        .task(id: pemutar.jam) { if await pemutar.tungguHabis() { selesai() } }
        .onDisappear { pemutar.berhenti() }
    }

    @ViewBuilder private var tombol: some View {
        Button {
            pemutar.bersuara ? pemutar.jeda() : pemutar.putar()
        } label: {
            LabelIkon(
                judul: pemutar.bersuara ? "Jeda" : "Putar", gambar: pemutar.bersuara ? .ikonPause : .ikonPlay
            )
            .fixedSize()
        }
        .buttonStyle(.krem)
        Button {
            pemutar.ganti(ke: pemutar.suara.berikutnya)
        } label: {
            Text("Ganti").fixedSize()
        }
        .buttonStyle(.gelap)
    }
}

private struct PesanJam: View {
    @Environment(RuangJam.self) private var ruang
    @State private var nomor = 0

    var body: some View {
        let pesan = ruang.pesan
        LayarJam(judul: "Pesan") {
            Tokoh(gambar: .tokohPesan, tinggi: 32)
            if pesan.isEmpty {
                Text("Tulis pesan untuk dirimu di iPhone. Setelah itu, pesannya muncul di sini.")
                    .font(.body.weight(.medium))
            } else {
                Text(pesan[nomor % pesan.count].teks).font(.body.weight(.medium))
            }
        } bawah: {
            if pesan.count > 1 {
                Button("Pesan lain") { nomor += 1 }.buttonStyle(.gelap)
            }
        }
    }
}

/// Tidak pernah menghalangi: sesi tetap tersimpan walau tanggapan dilewati.
struct TanggapanJam: View {
    let kirim: (Respons) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Text("Latihannya membantu?")
                    .font(.headline)
                    .multilineTextAlignment(.center)

                Button("Membantu") { kirim(.membantu) }.buttonStyle(.lavender)
                Button("Biasa") { kirim(.biasa) }.buttonStyle(.gelap)
                Button("Kurang") { kirim(.kurangCocok) }.buttonStyle(.gelap)
                Button("Lewati") { kirim(.dilewati) }
                    .buttonStyle(.plain)
                    .foregroundStyle(Color(.teksLembut))
                    .frame(maxWidth: .infinity, minHeight: 40)
            }
        }
        .judulJam("Selesai", bisaKembali: false)
    }
}
