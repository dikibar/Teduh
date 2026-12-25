import SwiftUI
import TeduhAplikasi
import TeduhCore

struct DaftarBekalView: View {
    @Environment(RuangTeduh.self) private var ruang
    let tutup: () -> Void
    let tambah: () -> Void
    let pakai: (Bekal) -> Void
    let ubah: (Bekal) -> Void
    @State private var terpilih: Bekal?

    var body: some View {
        LayarSesi(judul: "Bekal", latar: .toska, tutup: tutup) {
            if !ruang.bekal.isEmpty {
                TombolBulat(judul: "Tambah bekal", gambar: Image(.ikonPlus), aksi: tambah)
            }
        } isi: {
            if ruang.bekal.isEmpty {
                BekalKosong()
            } else {
                VStack(spacing: 6) {
                    Text("Disiapkan waktu tenang").gayaJudul()
                    Text("Biar nggak perlu mikir lagi waktu berat.")
                        .font(.body)
                        .foregroundStyle(Color(.diAtasToska))
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                Rantang(bekal: ruang.bekal) { terpilih = $0 }
                    .padding(.horizontal, 24)
                    .padding(.top, 18)
                Spacer(minLength: 12)
            }
        } bawah: {
            if ruang.bekal.isEmpty {
                SusunBekal(kalau: nil, aku: nil)
                Button("Isi yang pertama", action: tambah).buttonStyle(.pilTinta)
            } else {
                Button(action: tambah) { LabelPil(judul: "Tambah satu susun", gambar: .ikonPlus) }
                    .buttonStyle(.pilTinta)
            }
        }
        .lembar($terpilih) { satu in
            LembarBekal(
                bekal: satu, pakai: { tutupLembar { pakai(satu) } }, ubah: { tutupLembar { ubah(satu) } },
                hapus: { tutupLembar { withAnimation(.geser) { ruang.hapus(satu) } } })
        }
    }

    private func tutupLembar(lalu aksi: () -> Void) {
        terpilih = nil
        aksi()
    }
}

private struct BekalKosong: View {
    var body: some View {
        VStack(spacing: 6) {
            Text("Rantangnya masih kosong").gayaJudul().frame(maxWidth: 220)
            Text("Isi satu rencana kecil buat saat berat.")
                .font(.body)
                .foregroundStyle(Color(.teksKedua))
        }
        .multilineTextAlignment(.center)
        .padding(.top, 14)
        Spacer(minLength: 0)
        TokohHidup(tokoh: .bekal, lebar: 288)
            .background(alignment: .bottom) {
                BayanganTokoh(
                    warna: Color(.tinta).opacity(0.3), ukuran: CGSize(width: 190, height: 18), kabur: 6
                )
                .offset(y: -10)
            }
            .accessibilityHidden(true)
        Spacer(minLength: 0)
    }
}

/// Setiap rencana satu susun. Gagangnya memanjang mengikuti isinya.
private struct Rantang: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let bekal: [Bekal]
    let pilih: (Bekal) -> Void
    /// Susun minimal, supaya gagangnya tetap utuh.
    private static let susunMinimal = 3

    var body: some View {
        let besar = ukuranTeks.isAccessibilitySize
        VStack(spacing: 5) {
            ForEach(Array(bekal.enumerated()), id: \.element.id) { nomor, satu in
                Button {
                    pilih(satu)
                } label: {
                    SusunBekal(bekal: satu, warna: SusunBekal.Warna.allCases[nomor % 3])
                }
                .buttonStyle(.tekan)
                .accessibilityHint("Membuka pilihan untuk bekal ini")
                .transition(.opacity)
            }
            if !besar {
                ForEach(0..<max(0, Self.susunMinimal - bekal.count), id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 24).fill(.white.opacity(0.35)).frame(height: 92)
                }
            }
        }
        .padding(.horizontal, besar ? 0 : 20)
        .padding(.top, besar ? 0 : 116)
        .padding(.bottom, besar ? 0 : 12)
        .background {
            if !besar {
                Image(.rangkaRantang)
                    .resizable(capInsets: EdgeInsets(top: 130, leading: 0, bottom: 174, trailing: 0))
                    .accessibilityHidden(true)
            }
        }
    }
}

struct LembarBekal: View {
    let bekal: Bekal
    let pakai: () -> Void
    let ubah: () -> Void
    let hapus: () -> Void
    @State private var yakinHapus = false

    var body: some View {
        VStack(spacing: 12) {
            if yakinHapus {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Hapus bekal ini?").gayaJudul()
                    Text("Setelah dihapus, nggak bisa dikembalikan.").gayaKeterangan()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            SusunBekal(bekal: bekal).padding(.vertical, 8)
            if yakinHapus {
                Button("Hapus bekal", action: hapus).buttonStyle(.pilBahaya)
                Button("Batal") { withAnimation(.geser) { yakinHapus = false } }.buttonStyle(.pilGaris)
            } else {
                Button("Pakai sekarang", action: pakai).buttonStyle(.pilTinta)
                Button(action: ubah) { LabelPil(judul: "Ubah isinya", gambar: .ikonPencil) }
                    .buttonStyle(.pilGaris)
                Button("Hapus dari rantang") { withAnimation(.geser) { yakinHapus = true } }
                    .buttonStyle(.pilHapus)
            }
        }
    }
}
