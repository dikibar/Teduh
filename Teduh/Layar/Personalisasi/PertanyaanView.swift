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
                    Kepingan(judul: satu.nama, terpilih: jawaban.situasi.contains(satu)) { pilih(satu) }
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

    /// "Aku belum tahu" tidak bisa dipilih bersama jawaban lain.
    private func pilih(_ satu: Situasi) {
        if satu == .belumTahu {
            jawaban.situasi = jawaban.situasi == [.belumTahu] ? [] : [.belumTahu]
        } else {
            jawaban.situasi.remove(.belumTahu)
            jawaban.situasi.formSymmetricDifference([satu])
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
                    .clipShape(.rect(cornerRadius: 22))
                    .kartu()
                    .overlay {
                        if terpilih {
                            RoundedRectangle(cornerRadius: 22).strokeBorder(Color(.violet), lineWidth: 1.5)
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

/// Judul, pilihan, dan catatan. Dipakai saat pertama kali bertanya maupun saat mengubah jawaban.
struct LembarPertanyaan<Bawah: View>: View {
    let pertanyaan: Jawaban.Pertanyaan
    @Binding var jawaban: Jawaban
    var diProfil = false
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @ViewBuilder let bawah: Bawah

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(pertanyaan.judul)
                            .font(.title.bold())
                            .foregroundStyle(Color(.teksUtama))
                            .accessibilityAddTraits(.isHeader)
                        Text(pertanyaan.keterangan)
                            .font(.subheadline)
                            .foregroundStyle(Color(.teksKedua))
                    }
                    .padding(.horizontal, 8)
                    IsiPertanyaan(pertanyaan: pertanyaan, jawaban: $jawaban)
                    if ukuranTeks.isAccessibilitySize { catatan }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 16) {
                // Pada teks sangat besar, catatan ikut tergulir supaya pilihannya tetap terlihat.
                if !ukuranTeks.isAccessibilitySize { catatan }
                bawah
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 8)
        }
        .background(Color(.latarTeduh))
    }

    private var catatan: some View {
        KartuCatatan(
            tokoh: pertanyaan.tokoh,
            teks: Text(pertanyaan.catatan(ajakan: jawaban.ajakan, diProfil: diProfil)))
    }
}
