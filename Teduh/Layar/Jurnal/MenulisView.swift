import SwiftUI
import TeduhAplikasi
import TeduhCore

struct MenulisView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @Binding var sesi: SesiJurnal
    let tutup: () -> Void
    let selesai: () -> Void
    @State private var teks = ""
    @State private var konfirmasi = false
    @FocusState private var fokus: Bool
    private static let akhir = "akhir"

    private var adaTulisan: Bool { !teks.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TombolBulat(judul: "Tutup", gambar: Image(.ikonX)) {
                    if sesi.kosong && !adaTulisan { tutup() } else { konfirmasi = true }
                }
                Text("Jurnal terpandu")
                    .font(.title3.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .frame(maxWidth: .infinity)
                    .accessibilityAddTraits(.isHeader)
                Color.clear.frame(width: 52, height: 52)
            }
            .padding(.horizontal, 20)
            ScrollViewReader { gulir in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        ForEach(Array(sesi.bagian.enumerated()), id: \.offset) { _, satu in
                            tanya(satu.pertanyaan, lama: true)
                            Text(satu.jawaban)
                                .font(.callout)
                                .foregroundStyle(Color(.teksUtama))
                                .padding(.horizontal, 18)
                                .padding(.vertical, 14)
                                .background(
                                    Color(.lavender),
                                    in: .rect(
                                        topLeadingRadius: 22, bottomLeadingRadius: 22,
                                        bottomTrailingRadius: 6,
                                        topTrailingRadius: 22)
                                )
                                .frame(maxWidth: .infinity, alignment: .trailing)
                                .padding(.leading, 60)
                        }
                        tanya(pertanyaan, lama: false).id(Self.akhir)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: sesi) { withAnimation { gulir.scrollTo(Self.akhir, anchor: .bottom) } }
                .onAppear { gulir.scrollTo(Self.akhir, anchor: .bottom) }
                .onChange(of: fokus) { gulir.scrollTo(Self.akhir, anchor: .bottom) }
            }
            VStack(spacing: 8) {
                TextField(
                    "Tulis di sini", text: $teks, prompt: contoh.foregroundStyle(Color(.teksKedua)),
                    axis: .vertical
                )
                .font(.callout)
                .foregroundStyle(Color(.teksUtama))
                .lineLimit(ukuranTeks.isAccessibilitySize ? 2...3 : fokus ? 3...5 : 4...6)
                .focused($fokus)
                .accessibilityLabel(pertanyaan)
                .padding(20)
                .permukaanPilihan(
                    terpilih: false, dasar: Color(.kartuTeduh), garis: Color(.violet),
                    radius: Ukuran.radiusSorotan)
                Button("Lanjut") {
                    sesi.jawab(teks)
                    maju()
                }
                .buttonStyle(.pilTinta)
                .disabled(!adaTulisan)
                ViewThatFits(in: .horizontal) {
                    HStack { tombolTenang.fixedSize().frame(maxWidth: .infinity) }
                    VStack(spacing: 0) { tombolTenang }
                }
                .buttonStyle(.pilTenang)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 8)
        }
        .background(Color(.latarTeduh))
        .confirmationDialog("Keluar tanpa menyimpan?", isPresented: $konfirmasi, titleVisibility: .visible) {
            Button("Keluar", role: .destructive, action: tutup)
            Button("Lanjut menulis", role: .cancel) {}
        } message: {
            Text("Tulisan di sesi ini akan hilang.")
        }
    }

    @ViewBuilder private var tombolTenang: some View {
        if sesi.kini != nil {
            Button("Lewati pertanyaan") {
                sesi.lewati()
                maju()
            }
        }
        Button("Selesai dulu") {
            // Yang sudah diketik ikut dibawa, supaya tidak hilang diam-diam.
            sesi.jawab(teks)
            teks = ""
            selesai()
        }
    }

    /// Setelah kembali dari layar simpan, tulisan tambahan disambung ke jawaban terakhir.
    private var pertanyaan: String { sesi.kini ?? String(localized: "Masih ada yang mau ditambahkan?") }

    private func maju() {
        teks = ""
        if sesi.kini == nil { selesai() }
    }

    /// Contoh dari jawaban "Situasi", hanya untuk pertanyaan pertama.
    private var contoh: Text {
        guard sesi.pertama,
            let situasi = Situasi.allCases.first(where: {
                $0 != .belumTahu && ruang.jawaban.situasi.contains($0)
            })
        else { return Text("Tulis di sini") }
        return Text("Misalnya, soal \(String(localized: situasi.nama).lowercased())")
    }

    private func tanya(_ isi: String, lama: Bool) -> some View {
        HStack(alignment: .top, spacing: 10) {
            if !ukuranTeks.isAccessibilitySize {
                Image(.tokohJurnal).resizable().scaledToFit().frame(width: 38, height: 34)
                    .accessibilityHidden(true)
            }
            Text(isi)
                .font(lama ? .callout : .title3)
                .foregroundStyle(lama ? Color(.teksKedua) : Color(.teksUtama))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
