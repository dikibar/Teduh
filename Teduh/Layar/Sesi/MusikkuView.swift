import SwiftUI

/// Memilih daftar putar dan kapan berhentinya.
struct MusikkuView: View {
    @Environment(MusikPengguna.self) private var musik
    @Binding var terpilih: MusikPengguna.Daftar?
    @Binding var menit: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Lagu yang kamu suka juga boleh").gayaJudul()
                Text("Teduh cuma memutar dari aplikasi Musik.")
                    .font(.body)
                    .foregroundStyle(Color(.teksKedua))
            }
            .padding(.horizontal, 8)
            switch musik.keadaan {
            case .memuat: ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            case .ditolak: BelumDiizinkan()
            case .kosong:
                Text("Belum ada daftar putar di aplikasi Musik.").gayaKeterangan().padding(.horizontal, 8)
            case .ada(let semua): pilihan(semua)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sensoryFeedback(.selection, trigger: terpilih)
        .task {
            await musik.muat()
            if case .ada(let semua) = musik.keadaan { terpilih = terpilih ?? semua.first }
            await musik.pantau()
        }
    }

    @ViewBuilder private func pilihan(_ semua: [MusikPengguna.Daftar]) -> some View {
        ForEach(Array(semua.enumerated()), id: \.element.id) { nomor, satu in
            BarisDaftarPutar(daftar: satu, nomor: nomor, terpilih: satu == terpilih) {
                withAnimation(.pilih) { terpilih = satu }
            }
        }
        if musik.gagal {
            Text("Daftar putar ini belum bisa diputar. Coba yang lain.")
                .gayaKeterangan()
                .padding(.horizontal, 8)
        }
        JudulBagian(judul: "Berhenti sendiri setelah").padding(.top, 10)
        SusunanAlir {
            ForEach(MusikPengguna.pilihanMenit, id: \.self) { satu in
                Kepingan(judul: "\(satu) menit", terpilih: satu == menit) { menit = satu }
            }
            Kepingan(judul: "Nggak usah", terpilih: menit == nil) { menit = nil }
        }
    }
}

private struct BarisDaftarPutar: View {
    let daftar: MusikPengguna.Daftar
    let nomor: Int
    let terpilih: Bool
    let aksi: () -> Void

    private var gaya: (latar: Color, ikon: Color) {
        switch nomor % 3 {
        case 0: (Color(.langitSuara), Color(.diAtasMawar))
        case 1: (Color(.langitJurnal), Color(.diAtasLangit))
        default: (Color(.langitPesan), Color(.diAtasMentega))
        }
    }

    var body: some View {
        Button(action: aksi) {
            HStack(spacing: 14) {
                Image(.ikonMusic)
                    .resizable()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(gaya.ikon)
                    .frame(width: 54, height: 54)
                    .background(gaya.latar, in: .rect(cornerRadius: 16))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(daftar.nama).font(.body.weight(.semibold)).foregroundStyle(Color(.teksUtama))
                    Text("\(daftar.jumlah) lagu")
                        .font(.subheadline)
                        .foregroundStyle(terpilih ? Color(.diAtasLavender) : Color(.teksKedua))
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(terpilih ? .ikonCheck : .ikonPlay)
                    .resizable()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(terpilih ? Color(.diAtasLavender) : Color(.teksUtama))
                    .accessibilityHidden(true)
            }
            .padding(13)
            .permukaanPilihan(
                terpilih: terpilih, dasar: Color(.kartuTeduh), garis: Color(.garisKartu),
                radius: Ukuran.radiusBaris)
        }
        .buttonStyle(.tekan)
        .accessibilityAddTraits(terpilih ? .isSelected : [])
    }
}

private struct BelumDiizinkan: View {
    @Environment(\.openURL) private var buka

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Teduh belum boleh membuka daftar putarmu. Suara Teduh tetap bisa dipakai.")
                .gayaKeterangan()
            Button("Buka Pengaturan") {
                if let alamat = URL(string: UIApplication.openSettingsURLString) { buka(alamat) }
            }
            .buttonStyle(.pilGaris)
        }
        .padding(18)
        .kartu()
    }
}
