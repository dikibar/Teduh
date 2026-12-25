import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Layar pertama dari ikon maupun pintasan muka jam. Latihan berjarak satu ketukan (R1).
struct MenuView: View {
    @Environment(RuangJam.self) private var ruang

    var body: some View {
        NavigationStack {
            Group {
                if let saran = ruang.saran {
                    LayarJam(judul: "Teduh", bisaKembali: false) {
                        Tokoh(gambar: saran.tokoh, tinggi: 38)
                        Text(saran.nama).font(.headline)
                    } bawah: {
                        NavigationLink(value: Tujuan.latihan(saran)) {
                            LabelIkon(judul: "Mulai", gambar: .ikonPlay)
                        }
                        .buttonStyle(.krem)
                        NavigationLink("Pilih yang lain", value: Tujuan.daftar).buttonStyle(.gelap)
                    }
                } else {
                    DaftarJam(awal: true)
                }
            }
            .tujuanJam()
        }
        .fullScreenCover(item: ajakanDibuka) { satu in
            NavigationStack {
                Group {
                    // Isinya berganti sendiri saat penjelasan tiba, tanpa menyela latihan yang sudah dimulai.
                    switch satu {
                    case .ada(let ajakan): KenapaView(ajakan: ajakan)
                    case .menunggu(let id): MenungguPenjelasanView(ajakan: id)
                    }
                }
                .tujuanJam()
            }
            .environment(ruang)
        }
    }

    private var ajakanDibuka: Binding<RuangJam.AjakanDibuka?> {
        Binding {
            ruang.ajakanDibuka
        } set: { baru in
            if baru == nil { ruang.tutupAjakan() }
        }
    }
}

extension View {
    func tujuanJam() -> some View {
        navigationDestination(for: Tujuan.self) { tujuan in
            switch tujuan {
            case .latihan(let aktivitas): AlurJam(aktivitas: aktivitas)
            case .dariAjakan(let id, let aktivitas): AlurJam(aktivitas: aktivitas, ajakan: id)
            case .jeda: JedaJam()
            case .daftar: DaftarJam()
            case .penanda: PenandaView()
            case .hubungi(let orang): CaraMenghubungiView(orang: orang)
            case .telepon(let orang): TeleponView(orang: orang)
            case .lokasi(let orang): LokasiJam(orang: orang)
            case .belumTerhubung: BelumTerhubungView()
            }
        }
    }
}

enum Tujuan: Hashable {
    case latihan(Aktivitas)
    case dariAjakan(Ajakan.ID, Aktivitas)
    case jeda
    case daftar
    case penanda
    case hubungi(OrangTepercaya)
    case telepon(OrangTepercaya)
    case lokasi(OrangTepercaya)
    case belumTerhubung
}

struct DaftarJam: View {
    @Environment(RuangJam.self) private var ruang
    var awal = false

    /// Yang sudah disarankan di layar pertama tidak diulang.
    private var pilihan: [Aktivitas] {
        let urutan: [Aktivitas] =
            awal
            ? Aktivitas.diWatch
            : [.getaranTenang, .suaraTenang, .aturNapas, .amatiSekitar, .pesanDiri, .orangTepercaya]
        return urutan.filter { Aktivitas.diWatch.contains($0) && (awal || $0 != ruang.saran) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                if !ruang.ponselTerjangkau {
                    HStack(spacing: 8) {
                        Image(.ikonOffline).resizable().frame(width: 16, height: 16).accessibilityHidden(true)
                        Text("Bisa tanpa iPhone").font(.footnote)
                    }
                    .foregroundStyle(Color(.teksLembut))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 6)
                } else if awal {
                    Text("Pilih sendiri, atau jawab dulu di iPhone.")
                        .font(.footnote)
                        .foregroundStyle(Color(.teksLembut))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 6)
                }
                ForEach(pilihan) { satu in
                    NavigationLink(value: Tujuan.latihan(satu)) {
                        BarisJam(
                            aktivitas: satu, pesan: ruang.pesan.count, orang: ruang.orang.count,
                            tanpaPonsel: !ruang.ponselTerjangkau)
                    }
                    .buttonStyle(.plain)
                }
                NavigationLink("Tandai momen", value: Tujuan.penanda).buttonStyle(.gelap)
            }
        }
        .judulJam(awal ? "Teduh" : "Pilih yang lain", bisaKembali: !awal)
    }
}

private struct BarisJam: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let aktivitas: Aktivitas
    let pesan: Int
    let orang: Int
    let tanpaPonsel: Bool

    var body: some View {
        HStack(spacing: 8) {
            if !ukuranTeks.isAccessibilitySize {
                Image(aktivitas.tokoh).resizable().scaledToFit().frame(width: 40, height: 36)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(aktivitas.nama).font(.body.weight(.medium)).foregroundStyle(Color(.krem))
                keterangan.font(.footnote).foregroundStyle(Color(.teksLembut))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.leading, 8)
        .padding(.trailing, 6)
        .padding(.vertical, 6)
        .frame(minHeight: 52)
        .background(Color(.timbul), in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }

    private var keterangan: Text {
        switch aktivitas {
        case .amatiSekitar, .aturNapas, .getaranTenang:
            tanpaPonsel ? Text("Siap dipakai") : ciri
        case .suaraTenang:
            tanpaPonsel
                ? Text("\(Suara.tersedia.count) suara siap diputar")
                : Text("\(Suara.tersedia.count) suara di jam")
        case .pesanDiri: pesan == 0 ? Text("Tulis di iPhone") : Text("\(pesan) pesan")
        case .orangTepercaya: orang == 0 ? Text("Tambah di iPhone") : Text("\(orang) orang")
        case .relaksasiOtot, .jurnal: Text(verbatim: "")
        }
    }

    private var ciri: Text {
        switch aktivitas {
        case .amatiSekitar, .aturNapas: Text("3 menit")
        default: Text("Tanpa ritme")
        }
    }
}
