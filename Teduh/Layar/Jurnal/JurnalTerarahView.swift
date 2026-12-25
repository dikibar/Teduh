import SwiftUI
import TeduhCore

/// Langkah pertama: khawatirnya, ditulis seadanya.
struct TulisKhawatirView: View {
    @Binding var sesi: SesiTerarah
    let tutup: () -> Void
    let lanjut: () -> Void
    let selesai: () -> Void
    @State private var teks: String
    @State private var konfirmasi = false
    @FocusState private var fokus: Bool

    init(
        sesi: Binding<SesiTerarah>, tutup: @escaping () -> Void, lanjut: @escaping () -> Void,
        selesai: @escaping () -> Void
    ) {
        _sesi = sesi
        _teks = State(initialValue: sesi.wrappedValue.tulisan)
        self.tutup = tutup
        self.lanjut = lanjut
        self.selesai = selesai
    }

    private var kosong: Bool { teks.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        RangkaTerarah(
            langkah: 1, silang: true, judul: "Apa yang lagi kamu khawatirkan?",
            keterangan: Text("Tulis seadanya. Nggak perlu rapi."),
            kembali: { if kosong { tutup() } else { konfirmasi = true } }
        ) {
            KolomTulis(
                judul: "Apa yang lagi kamu khawatirkan?", contoh: "Besok presentasi. Takut lupa urutannya.",
                teks: $teks, batas: SesiTerarah.panjangMaksimum, baris: 2...6, tinggi: 96
            )
            .focused($fokus)
        } bawah: {
            Button("Lanjut") { bawa(lanjut) }.buttonStyle(.pilTinta).disabled(kosong)
            PasanganPil {
                Button("Lewati") { bawa(lanjut) }
                Button("Selesai dulu") { bawa(selesai) }
            }
            .buttonStyle(.pilTenang)
        }
        .konfirmasiKeluarJurnal($konfirmasi, keluar: tutup)
        .onAppear { fokus = kosong }
    }

    /// Yang sudah diketik selalu ikut, supaya tidak hilang diam-diam.
    private func bawa(_ aksi: () -> Void) {
        fokus = false
        sesi.tulis(teks)
        aksi()
    }
}

/// Langkah kedua: memisahkan yang bisa dikerjakan dari yang di luar kendali.
struct PilahKhawatirView: View {
    @Binding var sesi: SesiTerarah
    let kembali: () -> Void
    let lanjut: () -> Void
    let selesai: () -> Void
    @Namespace private var tempat

    var body: some View {
        RangkaTerarah(
            langkah: 2, judul: "Mana yang bisa kamu kerjakan?",
            keterangan: Text("Ketuk satu kalimat untuk memindahkannya."), kembali: kembali
        ) {
            kelompok(
                "Bisa aku kerjakan", gambar: .ikonCheck, kalimat: sesi.bisaDikerjakan,
                warna: Color(.mintLembut),
                warnaJudul: Color(.diAtasMint), tujuan: "Pindahkan ke di luar kendaliku")
            kelompok(
                "Di luar kendaliku", gambar: .ikonCloud, kalimat: sesi.diLuarKendali,
                warna: Color(.langitJurnal), warnaJudul: Color(.diAtasLangit),
                tujuan: "Pindahkan ke bisa aku kerjakan")
        } bawah: {
            BarisInfo(gambar: .ikonInfo, teks: Text("Yang di luar kendali boleh dibiarkan dulu."))
                .padding(.horizontal, 8)
            Button("Lanjut", action: lanjut).buttonStyle(.pilTinta)
            PasanganPil {
                Button("Lewati", action: lanjut)
                Button("Selesai dulu", action: selesai)
            }
            .buttonStyle(.pilTenang)
        }
        .sensoryFeedback(.selection, trigger: sesi)
    }

    private func kelompok(
        _ judul: LocalizedStringResource, gambar: ImageResource, kalimat: [SesiTerarah.Kalimat], warna: Color,
        warnaJudul: Color, tujuan: LocalizedStringResource
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(gambar).resizable().frame(width: 22, height: 22).accessibilityHidden(true)
                Text(judul).font(.body.weight(.semibold)).accessibilityAddTraits(.isHeader)
            }
            .foregroundStyle(warnaJudul)
            .padding(.horizontal, 4)
            ForEach(kalimat) { satu in
                Button {
                    withAnimation(.geser) { sesi.pindahkan(satu.id) }
                } label: {
                    Text(satu.isi)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color(.teksUtama))
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
                        .background(Color(.latarTeduh), in: .rect(cornerRadius: 18))
                }
                .buttonStyle(.tekan)
                .matchedGeometryEffect(id: satu.id, in: tempat)
                .accessibilityHint(Text(tujuan))
            }
            if kalimat.isEmpty {
                Text("Belum ada")
                    .gayaKeterangan()
                    .padding(.horizontal, 16)
                    .frame(minHeight: 46)
                    .transition(.opacity)
            }
        }
        .padding(14)
        .padding(.top, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(warna, in: .rect(cornerRadius: Ukuran.radiusBesar))
    }
}

/// Langkah ketiga: satu hal kecil dan waktunya.
struct LangkahKecilJurnalView: View {
    @Binding var sesi: SesiTerarah
    let kembali: () -> Void
    let selesai: () -> Void
    @State private var isi: String
    @State private var kapan: LangkahKecil.Kapan

    init(sesi: Binding<SesiTerarah>, kembali: @escaping () -> Void, selesai: @escaping () -> Void) {
        _sesi = sesi
        _isi = State(initialValue: sesi.wrappedValue.langkah?.isi ?? "")
        _kapan = State(initialValue: sesi.wrappedValue.langkah?.kapan ?? .malamIni)
        self.kembali = kembali
        self.selesai = selesai
    }

    var body: some View {
        RangkaTerarah(langkah: 3, kembali: kembali) {
            IsianLangkahKecil(soal: soal, isi: $isi, kapan: $kapan)
        } bawah: {
            Button("Lihat hasilnya", action: bawa)
                .buttonStyle(.pilTinta)
                .disabled(LangkahKecil(isi: isi, kapan: kapan) == nil)
            PasanganPil {
                Button("Lewati") {
                    sesi.langkah = nil
                    selesai()
                }
                Button("Selesai dulu", action: bawa)
            }
            .buttonStyle(.pilTenang)
        }
    }

    private var soal: String? {
        sesi.bisaDikerjakan.first.map { $0.isi.prefix(1).lowercased() + $0.isi.dropFirst() }
    }

    private func bawa() {
        sesi.langkah = LangkahKecil(isi: isi, kapan: kapan)
        selesai()
    }
}

/// Kepala tiga langkah jurnal terarah.
private struct RangkaTerarah<Isi: View, Bawah: View>: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let langkah: Int
    var silang = false
    var judul: LocalizedStringResource?
    var keterangan: Text?
    let kembali: () -> Void
    @ViewBuilder let isi: Isi
    @ViewBuilder let bawah: Bawah
    private static var jumlah: Int { 3 }

    var body: some View {
        LayarSesi(judul: "Jurnal terarah", silang: silang, bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 14) {
                    if !ukuranTeks.isAccessibilitySize {
                        Image(.tokohJurnal).resizable().scaledToFit().frame(width: 60, height: 55)
                    }
                    BilahKemajuan(selesai: langkah, jumlah: Self.jumlah)
                    Text("\(langkah) dari \(Self.jumlah)")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("\(langkah) dari \(Self.jumlah)"))
                if let judul {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(judul).gayaJudul().frame(maxWidth: 270, alignment: .leading)
                        keterangan?.font(.body).foregroundStyle(Color(.teksKedua))
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 4)
                }
                isi
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            bawah
        }
    }
}
