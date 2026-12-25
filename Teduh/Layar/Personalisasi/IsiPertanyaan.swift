import SwiftUI
import TeduhCore

struct IsiPertanyaan: View {
    let pertanyaan: Jawaban.Pertanyaan
    @Binding var jawaban: Jawaban

    var body: some View {
        switch pertanyaan {
        case .situasi:
            SusunanAlir {
                ForEach(Situasi.allCases) { satu in
                    Kepingan(judul: satu.nama, terpilih: jawaban.situasi.contains(satu)) {
                        jawaban.pilih(satu)
                    }
                }
            }
        case .pengalaman:
            VStack(spacing: 10) {
                ForEach(Pengalaman.allCases) { satu in
                    BarisPilihan(judul: satu.nama, terpilih: jawaban.pengalaman.contains(satu)) {
                        jawaban.pengalaman.formSymmetricDifference([satu])
                    }
                }
            }
        case .napas:
            VStack(spacing: 10) {
                ForEach(KenyamananNapas.allCases) { satu in
                    BarisPilihan(
                        judul: satu.nama,
                        keterangan: satu == .kurang && jawaban.napas == .kurang
                            ? "Kita mulai tanpa latihan napas dulu." : nil,
                        terpilih: jawaban.napas == satu
                    ) { jawaban.napas = satu }
                }
            }
        case .bantuan:
            PetakBantuan(pilihan: $jawaban.bantuan)
        case .waktuTenang:
            VStack(spacing: 10) {
                ForEach(WaktuTenang.allCases) { satu in
                    BarisPilihan(
                        judul: satu.nama, keterangan: satu.keterangan, terpilih: jawaban.waktuTenang == satu
                    ) { jawaban.waktuTenang = satu }
                }
            }
        case .ajakan:
            VStack(spacing: 10) {
                ForEach(KesediaanAjakan.allCases) { satu in
                    BarisPilihan(
                        judul: satu.nama, keterangan: satu.keterangan, terpilih: jawaban.ajakan == satu
                    ) { jawaban.ajakan = satu }
                }
            }
        }
    }
}

private struct PetakBantuan: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @Binding var pilihan: Set<Bantuan>

    var body: some View {
        LazyVGrid(
            columns: Array(
                repeating: GridItem(.flexible(), spacing: 11), count: ukuranTeks.isAccessibilitySize ? 1 : 2),
            spacing: 11
        ) {
            ForEach(Bantuan.allCases) { satu in
                let terpilih = pilihan.contains(satu)
                Button {
                    pilihan.formSymmetricDifference([satu])
                } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        GambarAktivitas(aktivitas: satu.aktivitas, langitPenuh: true)
                            .aspectRatio(142 / 86, contentMode: .fit)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(satu.nama)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Color(.teksUtama))
                            Text(satu.keterangan)
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(Color(.teksKedua))
                        }
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .clipShape(.rect(cornerRadius: Ukuran.radiusBaris))
                    .kartu()
                    .overlay {
                        if terpilih {
                            RoundedRectangle(cornerRadius: Ukuran.radiusBaris).strokeBorder(
                                Color(.violet), lineWidth: 1.5)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if terpilih { TandaPilih(terpilih: true).padding(9) }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(terpilih ? [.isButton, .isSelected] : .isButton)
            }
        }
    }
}
