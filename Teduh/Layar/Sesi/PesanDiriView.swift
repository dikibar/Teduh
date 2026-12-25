import SwiftUI
import TeduhAplikasi
import TeduhCore

struct PesanDiriView: View {
    @Environment(RuangTeduh.self) private var ruang
    let tutup: () -> Void
    @State private var terpilih: PesanDiri.ID?
    @State private var suntingan: Suntingan?

    private var tampil: PesanDiri? { ruang.pesan.first { $0.id == terpilih } ?? ruang.pesan.first }

    var body: some View {
        LayarSesi(judul: "Pesan untuk diri", warna: Color(.mentega), tutup: tutup) {
            if let tampil {
                TombolBulat(judul: "Ubah pesan ini", gambar: Image(.ikonPencil)) { suntingan = .ubah(tampil) }
            }
        } isi: {
            PanggungTokoh(tokoh: .tokohPesan, lebar: 180).padding(.vertical, 16)
            VStack(alignment: .leading, spacing: 10) {
                if let tampil {
                    KartuPesan(pesan: tampil)
                    let lain = ruang.pesan.filter { $0.id != tampil.id }
                    if !lain.isEmpty {
                        JudulBagian(judul: "Pesan lain").padding(.top, 6)
                        ForEach(lain) { satu in
                            Button {
                                terpilih = satu.id
                            } label: {
                                BarisPesan(teks: satu.teks)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } else {
                    PesanKosong { suntingan = .baru($0) }
                }
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        } bawah: {
            Button {
                suntingan = .baru("")
            } label: {
                LabelPil(judul: "Tulis pesan baru", gambar: .ikonPlus)
            }
            .buttonStyle(.pilTinta)
        }
        .sheet(item: $suntingan) { satu in
            PenyuntingPesan(suntingan: satu) { terpilih = $0 }
        }
    }
}

private struct KartuPesan: View {
    let pesan: PesanDiri

    var body: some View {
        VStack(spacing: 14) {
            Text(pesan.teks)
                .font(.title2.weight(.medium))
                .foregroundStyle(Color(.teksUtama))
            Text("Dari kamu, \(pesan.dibuat, format: .dateTime.day().month(.wide))")
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(24)
        .kartu(radius: 26)
        .accessibilityElement(children: .combine)
    }
}

private struct BarisPesan: View {
    let teks: String

    var body: some View {
        HStack(spacing: 14) {
            Image(.ikonNote)
                .resizable()
                .frame(width: 22, height: 22)
                .foregroundStyle(Color(.diAtasMentega))
                .accessibilityHidden(true)
            Text(teks)
                .font(.callout.weight(.medium))
                .foregroundStyle(Color(.teksUtama))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 17)
        .kartu()
    }
}

/// Contoh hanya menjadi titik awal; tidak tersimpan sebelum pengguna menyimpannya sendiri.
private struct PesanKosong: View {
    let pakai: (String) -> Void
    private static let contoh: [LocalizedStringResource] = [
        "Pelan-pelan saja, satu hal dulu.", "Minum air, lalu duduk sebentar.",
        "Perasaan ini boleh ada. Aku tetap bisa memilih langkah kecil.",
    ]

    var body: some View {
        Text("Tulis hal yang ingin kamu dengar saat merasa cemas.")
            .font(.title3.weight(.medium))
            .foregroundStyle(Color(.teksUtama))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        JudulBagian(judul: "Mulai dari contoh").padding(.top, 6)
        ForEach(Self.contoh, id: \.key) { satu in
            Button {
                pakai(String(localized: satu))
            } label: {
                BarisPesan(teks: String(localized: satu))
            }
            .buttonStyle(.plain)
        }
    }
}

private enum Suntingan: Identifiable {
    case baru(String)
    case ubah(PesanDiri)

    var id: String {
        switch self {
        case .baru: "baru"
        case .ubah(let pesan): pesan.id.uuidString
        }
    }
}

private struct PenyuntingPesan: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.dismiss) private var tutup
    let suntingan: Suntingan
    let tersimpan: (PesanDiri.ID) -> Void
    @State private var teks: String
    @State private var konfirmasiHapus = false
    @FocusState private var fokus

    init(suntingan: Suntingan, tersimpan: @escaping (PesanDiri.ID) -> Void) {
        self.suntingan = suntingan
        self.tersimpan = tersimpan
        switch suntingan {
        case .baru(let awal): _teks = State(initialValue: awal)
        case .ubah(let pesan): _teks = State(initialValue: pesan.teks)
        }
    }

    private var lama: PesanDiri? {
        if case .ubah(let pesan) = suntingan { pesan } else { nil }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    TextField(
                        "Tulis pesanmu", text: $teks,
                        prompt: Text("Tulis pesanmu").foregroundStyle(Color(.teksKedua)), axis: .vertical
                    )
                    .font(.title3)
                    .lineLimit(4...8)
                    .focused($fokus)
                    .padding(18)
                    .kartu()
                    .onChange(of: teks) { _, baru in
                        if baru.count > PesanDiri.panjangMaksimum {
                            teks = String(baru.prefix(PesanDiri.panjangMaksimum))
                        }
                    }
                    Text("\(teks.count) dari \(PesanDiri.panjangMaksimum) huruf")
                        .font(.footnote)
                        .foregroundStyle(Color(.teksKedua))
                        .padding(.leading, 8)
                    if lama != nil {
                        Button("Hapus pesan", role: .destructive) { konfirmasiHapus = true }
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                }
                .padding(20)
            }
            .background(Color(.latarTeduh))
            .navigationTitle(lama == nil ? "Pesan baru" : "Ubah pesan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { tutup() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan", action: simpan).disabled(PesanDiri.rapikan(teks) == nil)
                }
            }
            .confirmationDialog("Hapus pesan ini?", isPresented: $konfirmasiHapus, titleVisibility: .visible)
            {
                Button("Hapus", role: .destructive) {
                    if let lama { ruang.hapus(lama) }
                    tutup()
                }
            }
        }
        .presentationDetents([.medium, .large])
        .onAppear { fokus = true }
    }

    private func simpan() {
        guard let pesan = PesanDiri(id: lama?.id ?? UUID(), teks: teks, dibuat: lama?.dibuat ?? .now) else {
            return
        }
        ruang.simpan(pesan)
        tersimpan(pesan.id)
        tutup()
    }
}
