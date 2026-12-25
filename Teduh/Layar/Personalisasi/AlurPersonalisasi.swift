import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Sambutan, enam pertanyaan, izin, lalu saran pertama. Setiap jawaban langsung tersimpan, jadi alur ini bisa dilanjutkan kapan saja.
struct AlurPersonalisasi: View {
    @Environment(RuangTeduh.self) private var ruang
    @State private var rute: Rute<Langkah>
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void
    let pilihLain: () -> Void

    enum Langkah: Hashable {
        case sambutan
        case tanya(Jawaban.Pertanyaan)
        case izin
        case saran
    }

    init(
        awal: Langkah, tutup: @escaping () -> Void, mulai: @escaping (Aktivitas) -> Void,
        pilihLain: @escaping () -> Void
    ) {
        _rute = State(initialValue: Rute(awal))
        self.tutup = tutup
        self.mulai = mulai
        self.pilihLain = pilihLain
    }

    var body: some View {
        PanggungAlur(rute: rute) { langkah in
            switch langkah {
            case .sambutan:
                SambutanView {
                    ruang.tandaiDisambut()
                    rute.maju(.tanya(ruang.jawaban.pertanyaanBerikutnya ?? .situasi))
                } langsung: {
                    ruang.tandaiDisambut()
                    pilihLain()
                }
            case .tanya(let pertanyaan):
                VStack(spacing: 0) {
                    KepalaPertanyaan(nomor: pertanyaan.nomor) {
                        if let sebelumnya = pertanyaan.sebelumnya {
                            rute.mundur(.tanya(sebelumnya))
                        } else {
                            tutup()
                        }
                    }
                    LembarPertanyaan(pertanyaan: pertanyaan, jawaban: jawaban) {
                        Button("Lanjut") { lanjut(dari: pertanyaan) }
                            .buttonStyle(.pilTinta)
                            .disabled(!ruang.jawaban.terjawab(pertanyaan))
                    }
                }
                .background(Color(.latarTeduh))
            case .izin:
                IzinView(kembali: { rute.mundur(.tanya(.ajakan)) }, lanjut: { rute.maju(.saran) })
            case .saran:
                if let saran = ruang.saran.first {
                    SaranPertamaView(
                        aktivitas: saran, napasKurangNyaman: ruang.jawaban.napas == .kurang,
                        mulai: { mulai(saran) },
                        pilihLain: pilihLain)
                }
            }
        }
    }

    private var jawaban: Binding<Jawaban> {
        Binding {
            ruang.jawaban
        } set: {
            ruang.simpan($0)
        }
    }

    private func lanjut(dari pertanyaan: Jawaban.Pertanyaan) {
        if let berikutnya = pertanyaan.berikutnya {
            rute.maju(.tanya(berikutnya))
        } else if let tertinggal = ruang.jawaban.pertanyaanBerikutnya {
            rute.maju(.tanya(tertinggal))
        } else {
            // Yang memilih "Jangan dulu" tidak ditanya izin notifikasi.
            rute.maju(ruang.jawaban.ajakan == .jangan ? .saran : .izin)
        }
    }
}

private struct KepalaPertanyaan: View {
    let nomor: Int
    let kembali: () -> Void

    var body: some View {
        let jumlah = Jawaban.Pertanyaan.allCases.count
        HStack(spacing: 20) {
            TombolBulat(judul: "Kembali", gambar: Image(.ikonArrowLeft), aksi: kembali)
            BilahKemajuan(selesai: nomor, jumlah: jumlah)
            Text("\(nomor) dari \(jumlah)")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Color(.teksKedua))
                .fixedSize()
                .frame(minWidth: 52, alignment: .trailing)
        }
        .padding(.horizontal, 20)
    }
}
