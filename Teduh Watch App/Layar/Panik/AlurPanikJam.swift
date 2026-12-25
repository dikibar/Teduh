import SwiftUI
import TeduhAplikasi
import TeduhCore
import WatchKit

/// "Aku lagi panik" di Watch: satu hal setiap layar, bantuan selalu terjangkau, dan tidak dicatat sebagai momen.
struct AlurPanikJam: View {
    @Environment(RuangJam.self) private var ruang
    @Environment(JalurJam.self) private var jalur
    @Environment(\.dismiss) private var tutup
    @State private var rute: Rute<Langkah>
    /// Langkah sebelum layar bantuan dibuka, supaya tombol kembali menuju tempat semula.
    @State private var jejak: [Langkah] = []

    enum Langkah: Hashable { case awal, lihat, getaran, rasanya, bantuan, cekBadan }

    init(_ awal: Langkah = .awal) { _rute = State(initialValue: Rute(awal)) }

    var body: some View {
        PanggungAlur(rute: rute) { langkah in
            switch langkah {
            case .awal: awal
            case .lihat: lihat
            case .getaran:
                GetaranPanikView(kembali: { rute.larut(.lihat) }, selesai: { rute.larut(.rasanya) })
            case .rasanya: rasanya
            case .bantuan: BantuanJamView(orang: ruang.orang.first, kembali: kembali) { buka(.cekBadan) }
            case .cekBadan: cekBadan
            }
        }
    }

    private var awal: some View {
        LayarJam(judul: "Teduh") {
            Tokoh(karakter: .sekitar, lebar: 60)
            Text("Aku temani, ya").font(.headline)
        } bawah: {
            Button("Temani aku") { rute.larut(.lihat) }.buttonStyle(.krem)
            Button("Cari bantuan") { buka(.bantuan) }.buttonStyle(.gelap)
        }
    }

    private var lihat: some View {
        LayarJam(judul: "Temani", kembali: keAwal) {
            Tokoh(karakter: .sekitar, lebar: 74)
            Text("Lihat satu benda di dekatmu").font(.headline)
        } bawah: {
            Button("Lanjut") { rute.larut(.getaran) }.buttonStyle(.krem)
        }
    }

    private var rasanya: some View {
        LayarJam(judul: "Teduh", bisaKembali: false) {
            Text("Gimana rasanya?").font(.headline).padding(.bottom, 4)
        } bawah: {
            Button("Mulai mendingan") { jalur.pulang() }.buttonStyle(.lavender)
            Button("Masih sama") { rute.larut(.lihat) }.buttonStyle(.gelap)
            Button("Makin berat") { buka(.bantuan) }.buttonStyle(.gelap)
        }
    }

    private var cekBadan: some View {
        LayarJam(judul: "Cek dulu", kembali: kembali) {
            Image(.ikonMedic)
                .resizable()
                .frame(width: 24, height: 24)
                .foregroundStyle(Color(.mawar))
                .accessibilityHidden(true)
            Text("Dada nyeri, sesak berat, atau mau pingsan?").font(.headline)
        } bawah: {
            Button {
                if let alamat = NomorBantuan.darurat.alamat { WKApplication.shared().openSystemURL(alamat) }
            } label: {
                LabelIkon(judul: "Telepon 119", gambar: .ikonPhone)
            }
            .buttonStyle(.krem)
            Button("Nggak ada") {
                jejak = []
                rute.larut(.lihat)
            }
            .buttonStyle(.gelap)
        }
    }

    private func keAwal() { rute.larut(.awal) }

    private func buka(_ langkah: Langkah) {
        jejak.append(rute.kini)
        rute.larut(langkah)
    }

    private func kembali() {
        if let sebelumnya = jejak.popLast() { rute.larut(sebelumnya) } else { tutup() }
    }
}
