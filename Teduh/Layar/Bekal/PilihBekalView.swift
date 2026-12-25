import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Langkah pertama: kapan biasanya terasa berat.
struct PilihKalauView: View {
    @Binding var draf: DrafBekal
    let kembali: () -> Void
    let tulis: () -> Void
    let lanjut: () -> Void

    var body: some View {
        RangkaIsiBekal(
            langkah: 1, judul: "Kapan biasanya terasa berat?", draf: draf, akuTampil: false,
            kembali: kembali
        ) {
            ForEach(Bekal.Pemicu.pilihan, id: \.self) { satu in
                BarisPilihan(judul: "\(satu.nama)", terpilih: draf.kalau == satu) {
                    withAnimation(.pilih) { draf.kalau = satu }
                }
            }
            BarisPilihan(judul: "Tulis sendiri", keterangan: tulisan, terpilih: tulisan != nil, aksi: tulis)
        } bawah: {
            Button("Lanjut", action: lanjut).buttonStyle(.pilTinta).disabled(draf.kalau == nil)
        }
        .sensoryFeedback(.selection, trigger: draf.kalau)
    }

    private var tulisan: LocalizedStringResource? {
        if case .sendiri(let isi) = draf.kalau { "\(isi)" } else { nil }
    }
}

/// Langkah kedua: satu hal kecil yang akan dilakukan.
struct PilihAkuView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Binding var draf: DrafBekal
    let kembali: () -> Void
    let tulis: () -> Void
    let lanjut: () -> Void

    var body: some View {
        RangkaIsiBekal(
            langkah: 2, judul: "Waktu itu, kamu mau ngapain?",
            keterangan: "Yang kecil dan bisa langsung dilakukan.", draf: draf, kembali: kembali
        ) {
            ForEach(pilihan, id: \.self) { satu in
                BarisPilihan(judul: "\(satu.nama)", terpilih: draf.aku == satu) {
                    withAnimation(.pilih) { draf.aku = satu }
                }
            }
            BarisPilihan(judul: "Tulis sendiri", keterangan: tulisan, terpilih: tulisan != nil, aksi: tulis)
        } bawah: {
            Button("Lanjut", action: lanjut).buttonStyle(.pilTinta).disabled(draf.aku == nil)
        }
        .sensoryFeedback(.selection, trigger: draf.aku)
    }

    private var pilihan: [Bekal.Tindakan] {
        [.sebutLima] + ruang.orang.prefix(1).map { .kirimPesan(nama: $0.nama) } + [.minumAir]
    }

    private var tulisan: LocalizedStringResource? {
        if case .sendiri(let isi) = draf.aku { "\(isi)" } else { nil }
    }
}

/// Menulis pemicu atau tindakan sendiri. Rencana yang menahan perasaan mendapat saran, tetapi tetap boleh dipakai.
struct TulisBekalView: View {
    enum Bagian { case kalau, aku }

    @Binding var draf: DrafBekal
    let bagian: Bagian
    let kembali: () -> Void
    let lanjut: () -> Void
    @State private var teks = ""
    /// Saran baru muncul setelah "Lanjut", supaya tidak menyela orang yang masih menulis.
    @State private var diperiksa = false
    @FocusState private var fokus: Bool

    private var rapi: String? { Bekal.rapikan(teks) }
    private var menahan: Bool { diperiksa && bagian == .aku && Bekal.menahanPerasaan(teks) }

    var body: some View {
        RangkaIsiBekal(
            langkah: bagian == .kalau ? 1 : 2,
            judul: bagian == .kalau ? "Kapan biasanya terasa berat?" : "Waktu itu, kamu mau ngapain?",
            draf: sementara, akuTampil: bagian == .aku, kembali: kembali
        ) {
            KolomTulis(
                judul: bagian == .kalau ? "Kapan biasanya terasa berat?" : "Waktu itu, kamu mau ngapain?",
                contoh: bagian == .kalau ? "Contoh: bangun tengah malam" : "Contoh: taruh HP dan minum air",
                teks: $teks, batas: Bekal.panjangMaksimum, baris: 1...3
            )
            .focused($fokus)
            if menahan { saran.transition(.opacity) }
        } bawah: {
            if menahan {
                Button("Ganti tulisanku") {
                    withAnimation(.geser) { teks = "" }
                    fokus = true
                }
                .buttonStyle(.pilTinta)
                Button("Tetap pakai ini", action: pakai).buttonStyle(.pilTenang)
            } else {
                Button("Lanjut", action: periksa).buttonStyle(.pilTinta).disabled(rapi == nil)
            }
        }
        .animation(.geser, value: menahan)
        .onChange(of: teks) { diperiksa = false }
        .onAppear {
            switch (bagian, draf.kalau, draf.aku) {
            case (.kalau, .sendiri(let isi), _), (.aku, _, .sendiri(let isi)): teks = isi
            default: break
            }
            fokus = teks.isEmpty
        }
    }

    private var saran: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Ini susah dilakukan waktu cemas")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color(.teksUtama))
                Text("Menahan perasaan kadang malah bikin makin kuat. Coba ganti dengan satu gerakan kecil.")
                    .font(.subheadline)
                    .foregroundStyle(Color(.diAtasMentega))
            }
            SusunanAlir(jarakBaris: 8) {
                ForEach(Self.contoh, id: \.key) { satu in
                    Kepingan(judul: satu, terpilih: false) {
                        withAnimation(.geser) { teks = String(localized: satu) }
                    }
                }
            }
        }
        .padding(18)
        .background(Color(.mentega), in: .rect(cornerRadius: Ukuran.radiusKartu))
    }

    private static let contoh: [LocalizedStringResource] = [
        "Tempelkan kaki", "Minum air", "Keluar sebentar",
    ]

    private var sementara: DrafBekal {
        var hasil = draf
        switch bagian {
        case .kalau: hasil.kalau = rapi.map(Bekal.Pemicu.sendiri)
        case .aku: hasil.aku = menahan ? nil : rapi.map(Bekal.Tindakan.sendiri)
        }
        return hasil
    }

    private func periksa() {
        fokus = false
        diperiksa = true
        if !menahan { pakai() }
    }

    private func pakai() {
        guard let rapi else { return }
        switch bagian {
        case .kalau: draf.kalau = .sendiri(rapi)
        case .aku: draf.aku = .sendiri(rapi)
        }
        lanjut()
    }
}

private struct RangkaIsiBekal<Isi: View, Bawah: View>: View {
    let langkah: Int
    let judul: LocalizedStringResource
    var keterangan: LocalizedStringResource?
    let draf: DrafBekal
    var akuTampil = true
    let kembali: () -> Void
    @ViewBuilder let isi: Isi
    @ViewBuilder let bawah: Bawah

    var body: some View {
        LayarSesi(judul: "Isi bekal", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 10) {
                BilahKemajuan(selesai: langkah, jumlah: 2).frame(width: 94).padding(.leading, 8)
                VStack(alignment: .leading, spacing: 6) {
                    Text(judul).gayaJudul().frame(maxWidth: 270, alignment: .leading)
                    if let keterangan {
                        Text(keterangan).font(.body).foregroundStyle(Color(.teksKedua))
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                isi
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            Spacer(minLength: 12)
        } bawah: {
            SusunBekal(kalau: draf.kalau?.sambungan, aku: akuTampil ? draf.aku?.sambungan : nil)
            bawah
        }
    }
}
