import SwiftUI
import TeduhAplikasi
import TeduhCore

enum Suntingan: Identifiable {
    case baru(String)
    case ubah(PesanDiri)

    var id: String {
        switch self {
        case .baru: "baru"
        case .ubah(let pesan): pesan.id.uuidString
        }
    }
}

struct PenyuntingPesan: View {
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
