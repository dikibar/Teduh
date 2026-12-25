import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Tempat dan tema Beranda. Mengetuk tempat yang sudah terpilih kembali mengikuti jawaban.
struct AturBerandaView: View {
    @Environment(RuangTeduh.self) private var ruang
    let tutup: () -> Void
    @State private var pengaturan: PengaturanBeranda

    init(awal: PengaturanBeranda, tutup: @escaping () -> Void) {
        _pengaturan = State(initialValue: awal)
        self.tutup = tutup
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TombolBulat(judul: "Kembali", gambar: Image(.ikonArrowLeft), aksi: tutup)
                Spacer()
            }
            .padding(.horizontal, 20)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Atur beranda").gayaJudul()
                        keterangan.gayaKeterangan()
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
                    JudulKecil(judul: "Tempat")
                    LazyVGrid(
                        columns: [GridItem(.flexible(), spacing: 11), GridItem(.flexible())], spacing: 11
                    ) {
                        ForEach(TempatBeranda.allCases) { satu in
                            KartuTempat(tempat: satu, waktu: waktu, terpilih: satu == tempat) {
                                withAnimation(.pilih) {
                                    pengaturan.tempat = satu == pengaturan.tempat ? nil : satu
                                }
                            }
                        }
                    }
                    JudulKecil(judul: "Tema").padding(.top, 8)
                    PilihanTema(tema: $pengaturan.tema)
                    Text("\"Ikut jam\" berganti sendiri pagi, siang, dan malam.")
                        .gayaKeterangan()
                        .padding(.horizontal, 8)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
            }
            Button("Simpan") {
                ruang.simpan(pengaturan)
                tutup()
            }
            .buttonStyle(.pilTinta)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background(Color(.latarTeduh))
        .sensoryFeedback(.selection, trigger: pengaturan)
    }

    private var tempat: TempatBeranda { pengaturan.tempat(saran: ruang.saran) }
    private var waktu: WaktuAdegan {
        pengaturan.waktu(padaJam: Calendar.teduh.component(.hour, from: .now))
    }

    private var keterangan: Text {
        if pengaturan.tempat != nil {
            Text("Ketuk tempat yang terpilih untuk kembali mengikuti jawabanmu.")
        } else if ruang.jawaban.lengkap {
            Text("Sekarang mengikuti jawabanmu: \(String(localized: tempat.kegiatan)).")
        } else {
            Text("Pilih tempat yang kamu suka.")
        }
    }
}

/// Judul bagian yang lebih kecil daripada `JudulBagian`, untuk layar pengaturan.
struct JudulKecil: View {
    let judul: LocalizedStringKey

    var body: some View {
        Text(judul)
            .font(.body.weight(.semibold))
            .foregroundStyle(Color(.teksUtama))
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, 8)
    }
}

private struct KartuTempat: View {
    let tempat: TempatBeranda
    let waktu: WaktuAdegan
    let terpilih: Bool
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            VStack(alignment: .leading, spacing: 0) {
                pratinjau
                VStack(alignment: .leading, spacing: 0) {
                    Text(tempat.nama)
                        .font(.body.weight(.medium))
                        .foregroundStyle(Color(.teksUtama))
                    Text(tempat.kegiatan)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Color(.teksKedua))
                }
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 14)
                .padding(.top, 7)
                .padding(.bottom, 9)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color(.lembut))
            .clipShape(.rect(cornerRadius: Ukuran.radiusKartu))
            .overlay {
                RoundedRectangle(cornerRadius: Ukuran.radiusKartu)
                    .strokeBorder(
                        terpilih ? Color(.violet) : Color(.garisTombol), lineWidth: terpilih ? 2 : 1)
            }
            .overlay(alignment: .topTrailing) {
                if terpilih {
                    TandaPilih(terpilih: true, ukuran: 28)
                        .padding(10)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .buttonStyle(.tekan)
        .accessibilityAddTraits(terpilih ? .isSelected : [])
    }

    private var pratinjau: some View {
        Color.clear
            .frame(height: 122)
            .overlay(alignment: .top) {
                Image(Adegan.tempat(tempat, waktu).gambar)
                    .resizable()
                    .frame(width: 192, height: 416)
                    .offset(y: tempat == .meja ? -103 : -110)
                    .id(waktu)
                    .transition(.opacity)
            }
            .overlay(alignment: .bottomLeading) {
                Image(tempat.aktivitas.tokoh)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80)
                    .padding(.leading, 25)
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

private struct PilihanTema: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @Binding var tema: PengaturanBeranda.Tema

    var body: some View {
        let susunan =
            ukuranTeks > .xLarge
            ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        susunan {
            ForEach(PengaturanBeranda.Tema.allCases) { satu in
                let terpilih = satu == tema
                Button {
                    withAnimation(.pilih) { tema = satu }
                } label: {
                    Text(satu.nama)
                        .font(.subheadline.weight(.medium))
                        .lineLimit(1)
                        .foregroundStyle(terpilih ? Color(.diAtasLavender) : Color(.teksUtama))
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(terpilih ? Color(.lavender) : .clear, in: .capsule)
                        .overlay {
                            Capsule().strokeBorder(
                                terpilih ? Color(.violet) : Color(.garisTombol), lineWidth: terpilih ? 2 : 1)
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.tekan)
                .accessibilityAddTraits(terpilih ? .isSelected : [])
            }
        }
    }
}
