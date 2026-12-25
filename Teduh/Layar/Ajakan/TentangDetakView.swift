import SwiftUI
import TeduhCore

/// Dibaca sebelum ajakan dari detak bisa dinyalakan.
struct TentangDetakView: View {
    let menyala: Bool
    /// Semua pertanyaan sudah dijawab.
    let lengkap: Bool
    let kembali: () -> Void
    let nyalakan: () -> Void
    let matikan: () -> Void

    private let penyebab: [LocalizedStringResource] = [
        "Naik tangga", "Kopi", "Senang", "Kurang tidur", "Cemas",
    ]

    var body: some View {
        LayarSesi(judul: "Dari detak jantung", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 14) {
                KepalaAjakan(judul: "Ini masih percobaan", keterangan: "Boleh dicoba, boleh dibiarkan mati.")
                VStack(alignment: .leading, spacing: 14) {
                    Text("Detak bisa naik karena banyak hal")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color(.teksUtama))
                        .accessibilityAddTraits(.isHeader)
                    SusunanAlir {
                        ForEach(penyebab, id: \.key) { satu in
                            Text(satu)
                                .font(.subheadline.weight(.medium))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(Color(.latarTeduh), in: .rect(cornerRadius: 18))
                        }
                    }
                    .accessibilityElement(children: .combine)
                    Text("Teduh nggak tahu yang mana. Jadi ajakannya bisa saja meleset.").font(.body)
                }
                .foregroundStyle(Color(.diAtasMawar))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(Color(.mawar), in: .rect(cornerRadius: Ukuran.radiusBesar))
                VStack(alignment: .leading, spacing: 14) {
                    BarisInfo(
                        gambar: .ikonInfo,
                        teks: Text("Bukan diagnosis, dan nggak menilai kesehatan jantungmu."))
                    BarisInfo(
                        gambar: .ikonEye,
                        teks: Text("Angkanya disembunyikan. Kamu yang memilih mau lihat atau nggak."))
                    BarisInfo(
                        gambar: .ikonBellOff,
                        teks: Text(
                            "\(CatatanAjakan.batasKurangPas) kali kurang pas, Teduh otomatis mematikannya."))
                    if !lengkap {
                        BarisInfo(
                            gambar: .ikonSliders,
                            teks: Text("Semua pertanyaan di Jawabanmu perlu dijawab dulu."))
                    }
                }
                .padding(.horizontal, 8)
                .padding(.top, 6)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            if menyala {
                Button("Biarkan menyala", action: kembali).buttonStyle(.pilTinta)
                Button("Matikan", action: matikan).buttonStyle(.pilGaris)
            } else {
                Button(lengkap ? "Coba nyalakan" : "Jawab pertanyaan dulu", action: nyalakan)
                    .buttonStyle(.pilTinta)
                Button("Biarkan mati", action: kembali).buttonStyle(.pilGaris)
            }
        }
    }
}
