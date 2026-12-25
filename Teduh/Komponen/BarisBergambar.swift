import SwiftUI
import TeduhCore

/// "Activity row" di Figma. Pada teks sangat besar, gambar pindah ke atas supaya teks tidak terpotong.
struct BarisBergambar: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let aktivitas: Aktivitas
    let keterangan: Text

    var body: some View {
        Group {
            if ukuranTeks.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 0) {
                    GambarAktivitas(aktivitas: aktivitas).frame(width: 182, height: 110)
                    teks.padding(16)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: 4) {
                    GambarAktivitas(aktivitas: aktivitas).frame(width: 142)
                    teks
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Panah().frame(width: 42)
                }
                .padding(.trailing, 10)
                .frame(minHeight: 86)
            }
        }
        .clipShape(.rect(cornerRadius: 22))
        .kartu()
        .accessibilityElement(children: .combine)
    }

    private var teks: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(aktivitas.nama)
                .font(.headline)
                .foregroundStyle(Color(.teksUtama))
            keterangan
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
        }
        .multilineTextAlignment(.leading)
    }
}

struct Panah: View {
    var body: some View {
        Image(.ikonChevronRight)
            .resizable()
            .frame(width: 20, height: 20)
            .foregroundStyle(Color(.teksUtama))
            .accessibilityHidden(true)
    }
}

/// Kartu latihan untuk petak dua kolom.
struct KartuLatihan: View {
    let aktivitas: Aktivitas
    let keterangan: Text

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            GambarAktivitas(aktivitas: aktivitas).aspectRatio(142 / 86, contentMode: .fit)
            VStack(alignment: .leading, spacing: 0) {
                Text(aktivitas.nama)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color(.teksUtama))
                keterangan
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Color(.teksKedua))
            }
            .multilineTextAlignment(.leading)
            .padding(.leading, 14)
            .padding(.trailing, 8)
            .padding(.vertical, 6)
        }
        // Kartu sebaris sama tinggi walau keterangannya berbeda panjang.
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .clipShape(.rect(cornerRadius: 22))
        .kartu()
        .accessibilityElement(children: .combine)
    }
}

struct PetakLatihan: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let aktivitas: [Aktivitas]
    let keterangan: (Aktivitas) -> Text
    let buka: (Aktivitas) -> Void

    var body: some View {
        let kolom = Array(
            repeating: GridItem(.flexible(), spacing: 11), count: ukuranTeks.isAccessibilitySize ? 1 : 2)
        LazyVGrid(columns: kolom, spacing: 11) {
            ForEach(aktivitas) { satu in
                Button {
                    buka(satu)
                } label: {
                    KartuLatihan(aktivitas: satu, keterangan: keterangan(satu))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
