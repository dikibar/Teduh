import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Titip khawatir di Watch. Yang waktunya sudah tiba ditawarkan lebih dulu.
struct AlurTitipJam: View {
    @Environment(RuangJam.self) private var ruang
    var awal: LangkahTitip?

    init(_ awal: LangkahTitip? = nil) { self.awal = awal }

    var body: some View {
        // Hanya nilai saat dibuka yang dipakai; sesudahnya alurnya berpindah sendiri.
        IsiAlurTitip(awal ?? (ruang.titipan.bisaDibuka(pada: .now).isEmpty ? .ucapkan : .waktunya))
    }
}

enum LangkahTitip: Hashable {
    case ucapkan, waktunya
    case hasil(String)
    case dititip(Titipan)
    case baca(Titipan)
}

private struct IsiAlurTitip: View {
    @Environment(RuangJam.self) private var ruang
    @Environment(JalurJam.self) private var jalur
    @State private var rute: Rute<LangkahTitip>

    init(_ awal: LangkahTitip) { _rute = State(initialValue: Rute(awal)) }

    var body: some View { PanggungAlur(rute: rute) { langkah in layar(langkah) } }

    @ViewBuilder private func layar(_ langkah: LangkahTitip) -> some View {
        switch langkah {
        case .ucapkan:
            LayarJam(judul: "Titip") {
                Tokoh(karakter: .titip, lebar: 86)
                Text("Lagi kepikiran apa?").font(.headline)
            } bawah: {
                TextFieldLink(prompt: Text("Lagi kepikiran apa?")) {
                    LabelIkon(judul: "Ucapkan", gambar: .ikonMic)
                } onSubmit: { ucapan in
                    if ucapan.contains(where: { !$0.isWhitespace }) { rute.maju(.hasil(ucapan)) }
                }
                .buttonStyle(.krem)
            }
        case .hasil(let ucapan):
            let buka = WaktuBuka.terdekat(dari: .now)
            LayarJam(judul: "Titip", kembali: mundur(.ucapkan)) {
                KertasJam(isi: ucapan)
            } bawah: {
                Button("Titip ke \(buka.jamBuka)") {
                    if let satu = ruang.titip(ucapan, buka: buka) { rute.maju(.dititip(satu)) }
                }
                .buttonStyle(.krem)
                Button("Ulangi") { rute.mundur(.ucapkan) }.buttonStyle(.gelap)
            }
        case .dititip(let satu):
            LayarJam(judul: "Titip", bisaKembali: false) {
                Tokoh(karakter: .titip, lebar: 96, hidup: true)
                Text("Sudah dititip").font(.headline)
                if ruang.gagalMenyimpan {
                    Text("Belum tersimpan. Kosongkan ruang di jam, lalu coba lagi.").keteranganJam()
                } else {
                    Text("Kita buka jam \(satu.buka.jamBuka)").keteranganJam()
                }
            } bawah: {
                Button("Selesai") { jalur.pulang() }.buttonStyle(.krem)
            }
            .sensoryFeedback(.success, trigger: satu, condition: { _, _ in true })
        case .waktunya:
            LayarJam(judul: "Titipan") {
                Tokoh(karakter: .titip, lebar: 58)
                Text("Waktunya buka titipan").font(.headline)
            } bawah: {
                Button("Buka") { lanjut() }.buttonStyle(.krem)
                Button("Besok saja") {
                    let dipindah = ruang.titipan.bisaDibuka(pada: .now).map { ruang.pindahkanKeBesok($0) }
                    if let satu = dipindah.first { rute.maju(.dititip(satu)) } else { jalur.pulang() }
                }
                .buttonStyle(.gelap)
            }
        case .baca(let satu):
            LayarJam(judul: "Titipan", kembali: mundur(.waktunya)) {
                KertasJam(isi: satu.isi)
            } bawah: {
                Button("Sudah nggak kepikiran") {
                    ruang.selesaikan(satu)
                    lanjut()
                }
                .buttonStyle(.krem)
                Button("Titip lagi besok") {
                    ruang.pindahkanKeBesok(satu)
                    lanjut()
                }
                .buttonStyle(.gelap)
            }
        }
    }

    private func mundur(_ langkah: LangkahTitip) -> () -> Void {
        { rute.mundur(langkah) }
    }

    /// Satu titipan setiap kali, yang paling lama menunggu lebih dulu.
    private func lanjut() {
        if let satu = ruang.titipan.bisaDibuka(pada: .now).first {
            rute.maju(.baca(satu))
        } else {
            jalur.pulang()
        }
    }
}

private struct KertasJam: View {
    let isi: String

    var body: some View {
        Text(verbatim: isi)
            .font(.body.weight(.semibold))
            .foregroundStyle(Color(.tintaJam))
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color(.mentega), in: .rect(cornerRadius: 16))
    }
}

extension Date {
    /// Jam bukanya, dengan "besok" bila bukan hari ini.
    fileprivate var jamBuka: String {
        let jam = jam(di: .current)
        return Calendar.teduh.isDateInToday(self) ? jam : String(localized: "besok \(jam)")
    }
}
