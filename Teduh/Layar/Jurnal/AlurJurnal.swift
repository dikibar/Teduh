import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Menulis dengan pertanyaan yang tersimpan di iPhone. Isinya hanya di memori sampai pengguna memilih menyimpannya.
struct AlurJurnal: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.scenePhase) private var keadaanAplikasi
    let tutup: (HasilSesi?) -> Void
    let selesai: (HasilSesi) -> Void
    @State private var langkah: Langkah
    @State private var sesi: SesiJurnal
    @State private var dimulai = Date.now
    @State private var jam = PenghitungSesi(durasi: 6 * 3600, mulai: .now)

    enum Langkah { case awal, menulis, simpan, tersimpan }

    init(
        awal: Langkah = .awal, sesi: SesiJurnal = .baru, tutup: @escaping (HasilSesi?) -> Void,
        selesai: @escaping (HasilSesi) -> Void
    ) {
        _langkah = State(initialValue: awal)
        _sesi = State(initialValue: sesi)
        self.tutup = tutup
        self.selesai = selesai
    }

    var body: some View {
        Group {
            switch langkah {
            case .awal:
                AwalJurnalView(
                    tutup: { tutup(nil) }, mulai: mulai,
                    lihat: ruang.jurnal.isEmpty ? nil : { langkah = .tersimpan })
            case .menulis:
                MenulisView(sesi: $sesi, tutup: { tutup(nil) }) {
                    if sesi.kosong { tutup(nil) } else { langkah = .simpan }
                }
            case .simpan:
                SimpanJurnalView(
                    bagian: sesi.bagian, tanggal: dimulai, kembali: { langkah = .menulis },
                    simpan: {
                        ruang.simpan(Jurnal(dibuat: dimulai, bagian: sesi.bagian))
                        akhiri()
                    }, buang: akhiri)
            case .tersimpan:
                JurnalTersimpanView(tutup: { langkah = .awal }, tulis: mulai)
            }
        }
        .onChange(of: keadaanAplikasi) { _, baru in
            if baru == .active { jam.lanjut(pada: .now) } else { jam.jeda(pada: .now) }
        }
    }

    private func mulai() {
        sesi = .baru
        dimulai = .now
        jam = PenghitungSesi(durasi: 6 * 3600, mulai: dimulai)
        langkah = .menulis
    }

    private func akhiri() {
        selesai(HasilSesi(mulai: dimulai, durasi: jam.terpakai(pada: .now), status: .selesai))
    }
}

extension SesiJurnal {
    static var baru: SesiJurnal {
        SesiJurnal(pertanyaan: [
            String(localized: "Apa yang lagi kamu pikirkan?"),
            String(localized: "Bagian mana yang paling membuatmu khawatir?"),
            String(localized: "Apa satu hal kecil yang ingin kamu siapkan?"),
            String(localized: "Siapa atau apa yang bisa membantumu?"),
            String(localized: "Ada lagi yang ingin kamu tulis?"),
        ])
    }
}

private struct AwalJurnalView: View {
    let tutup: () -> Void
    let mulai: () -> Void
    let lihat: (() -> Void)?

    var body: some View {
        LayarSesi(judul: "Jurnal terpandu", warna: Color(.langitJurnal), tutup: tutup) {
        } isi: {
            PanggungTokoh(tokoh: .tokohJurnal, lebar: 192).padding(.vertical, 16)
            VStack(spacing: 14) {
                JudulTengah(
                    judul: Text("Kita mulai dari\nsatu pertanyaan"),
                    keterangan: Text("Boleh dilewati, boleh berhenti kapan saja."))
                VStack(alignment: .leading, spacing: 12) {
                    BarisInfo(
                        gambar: .ikonEye,
                        teks: Text("Pertanyaannya sudah ada di iPhone. Tidak ada AI yang membaca tulisanmu."))
                    BarisInfo(
                        gambar: .ikonInfo,
                        teks: Text(
                            "Selama menulis, belum ada yang tersimpan. Kalau aplikasi tertutup, tulisanmu bisa hilang."
                        ))
                    BarisInfo(
                        gambar: .ikonLock,
                        teks: Text("Di akhir nanti, kamu yang memilih mau disimpan di iPhone atau tidak."))
                }
                .padding(20)
                .kartu(radius: 24)
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Button("Mulai menulis", action: mulai).buttonStyle(.pilTinta)
            if let lihat { Button("Lihat jurnal tersimpan", action: lihat).buttonStyle(.pilGaris) }
        }
    }
}

private struct MenulisView: View {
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
                    terpilih: false, dasar: Color(.kartuTeduh), garis: Color(.violet), radius: 26)
                Button("Lanjut") {
                    sesi.jawab(teks)
                    maju()
                }
                .buttonStyle(.pilTinta)
                .disabled(!adaTulisan)
                .opacity(adaTulisan ? 1 : 0.4)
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

private struct SimpanJurnalView: View {
    let bagian: [Jurnal.Bagian]
    let tanggal: Date
    let kembali: () -> Void
    let simpan: () -> Void
    let buang: () -> Void

    var body: some View {
        LayarSesi(judul: "Jurnal terpandu", tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Tulisannya mau disimpan?")
                        .font(.title.bold())
                        .foregroundStyle(Color(.teksUtama))
                        .accessibilityAddTraits(.isHeader)
                    Text("Pilihan ini untuk tulisan yang ini saja.")
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                VStack(alignment: .leading, spacing: 12) {
                    Text(tanggal, format: .dateTime.weekday(.wide).day().month(.wide))
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                    ForEach(Array(bagian.enumerated()), id: \.offset) { _, satu in
                        Text(satu.jawaban).font(.callout).foregroundStyle(Color(.teksUtama))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .kartu(radius: 24)
                VStack(alignment: .leading, spacing: 12) {
                    BarisInfo(
                        gambar: .ikonBook,
                        teks: Text("Kalau disimpan, hanya kamu yang bisa membacanya di Jurnal tersimpan."))
                    BarisInfo(gambar: .ikonX, teks: Text("Kalau tidak, tulisanmu langsung dibuang."))
                    BarisInfo(
                        gambar: .ikonEye,
                        teks: Text("Apa pun pilihanmu, tulisan ini tidak dipakai untuk memilih latihan."))
                }
                .padding(.horizontal, 8)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            Button("Simpan di iPhone", action: simpan).buttonStyle(.pilTinta)
            Button("Selesai tanpa menyimpan", action: buang).buttonStyle(.pilGaris)
        }
    }
}
