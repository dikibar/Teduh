import SwiftUI
import TeduhCore

struct GetaranPanikView: View {
    let kembali: () -> Void
    let selesai: () -> Void
    @State private var jam = PenghitungSesi(
        durasi: WaktuSesi.durasi(PenghitungSesi.durasiBawaan), mulai: .now)
    @State private var sesiPanjang = SesiPanjang()

    var body: some View {
        LayarJam(judul: "Temani", kembali: kembali) {
            Tokoh(karakter: .getaran, lebar: 86)
            Text("Rasakan kalau mau").font(.headline)
            Text("Getarannya pelan dan senyap").font(.footnote).foregroundStyle(Color(.teksLembut))
        } bawah: {
            Button(action: selesai) { LabelIkon(judul: "Berhenti", gambar: .ikonStop) }.buttonStyle(.gelap)
        }
        .onAppear { sesiPanjang.mulai() }
        .onDisappear { sesiPanjang.berhenti() }
        .task { if await GetaranPelan.jalankan(sampai: { jam.habis(pada: .now) }) { selesai() } }
    }
}
