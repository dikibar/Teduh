import SwiftUI
import TeduhAplikasi
import TeduhCore

struct PesanDiriView: View {
    @Environment(RuangTeduh.self) private var ruang
    let tutup: () -> Void
    @State private var terpilih: PesanDiri.ID?
    @State private var suntingan: Suntingan?

    private var tampil: PesanDiri? { ruang.pesan.first { $0.id == terpilih } ?? ruang.pesan.first }

    var body: some View {
        LayarSesi(judul: "Pesan untuk diri", warna: Color(.langitPesan), tutup: tutup) {
            if let tampil {
                TombolBulat(judul: "Ubah pesan ini", gambar: Image(.ikonPencil)) { suntingan = .ubah(tampil) }
            }
        } isi: {
            PanggungTokoh(tokoh: .pesan, lebar: 180).padding(.vertical, 16)
            VStack(alignment: .leading, spacing: 10) {
                if let tampil {
                    KartuPesan(pesan: tampil)
                    let lain = ruang.pesan.filter { $0.id != tampil.id }
                    if !lain.isEmpty {
                        JudulBagian(judul: "Pesan lain").padding(.top, 6)
                        ForEach(lain) { satu in
                            Button {
                                withAnimation(.geser) { terpilih = satu.id }
                            } label: {
                                BarisPesan(teks: satu.teks)
                            }
                            .buttonStyle(.tekan)
                        }
                    }
                } else {
                    PesanKosong { suntingan = .baru($0) }
                }
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Button {
                suntingan = .baru("")
            } label: {
                LabelPil(judul: "Tulis pesan baru", gambar: .ikonPlus)
            }
            .buttonStyle(.pilTinta)
        }
        .sheet(item: $suntingan) { satu in
            PenyuntingPesan(suntingan: satu) { terpilih = $0 }
        }
    }
}

private struct KartuPesan: View {
    let pesan: PesanDiri

    var body: some View {
        VStack(spacing: 14) {
            Text(pesan.teks)
                .font(.title2.weight(.medium))
                .foregroundStyle(Color(.teksUtama))
            Text("Dari kamu, \(pesan.dibuat, format: .dateTime.day().month(.wide))")
                .gayaKeterangan()
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(24)
        .kartu(radius: Ukuran.radiusSorotan)
        .accessibilityElement(children: .combine)
    }
}

private struct BarisPesan: View {
    let teks: String

    var body: some View {
        HStack(spacing: 14) {
            Image(.ikonNote)
                .resizable()
                .frame(width: 22, height: 22)
                .foregroundStyle(Color(.diAtasMentega))
                .accessibilityHidden(true)
            Text(teks)
                .font(.body.weight(.medium))
                .foregroundStyle(Color(.teksUtama))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 17)
        .kartu()
    }
}

/// Contoh hanya menjadi titik awal; tidak tersimpan sebelum pengguna menyimpannya sendiri.
private struct PesanKosong: View {
    let pakai: (String) -> Void
    private static let contoh: [LocalizedStringResource] = [
        "Pelan-pelan saja, satu hal dulu.", "Minum air, lalu duduk sebentar.",
        "Perasaan ini boleh ada. Aku tetap bisa memilih langkah kecil.",
    ]

    var body: some View {
        Text("Tulis hal yang ingin kamu dengar saat merasa cemas.")
            .font(.title3.weight(.medium))
            .foregroundStyle(Color(.teksUtama))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        JudulBagian(judul: "Mulai dari contoh").padding(.top, 6)
        ForEach(Self.contoh, id: \.key) { satu in
            Button {
                pakai(String(localized: satu))
            } label: {
                BarisPesan(teks: String(localized: satu))
            }
            .buttonStyle(.tekan)
        }
    }
}
