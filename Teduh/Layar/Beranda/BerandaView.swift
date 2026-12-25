import SwiftUI
import TeduhAplikasi
import TeduhCore

/// Ke mana pengguna pergi dari Beranda. `LayarUtama` yang membukanya.
enum TujuanBeranda: Hashable {
    case latihan(Aktivitas)
    case suara(Suara)
    case menulis
    case pilihLain
    case pertanyaan
    case atur
    case panik
    case singgah(TempatBeranda)
    case titipKhawatir
    case bukaTitipan
    case titipanBesok
    case bekal(Bekal)
}

/// Semua yang menentukan rupa Beranda pada satu saat.
struct KeadaanBeranda: Equatable {
    let isi: IsiBeranda
    let waktu: WaktuAdegan
    let salam: Salam
    let luring: Bool

    /// Tanpa internet, Beranda menawarkan yang pasti bisa dipakai. Titipan dan bekal tetap didahulukan.
    var pakaiLuring: Bool {
        switch isi {
        case .tempat, .pertanyaan: luring
        case .bukaTitipan, .bekal, .titipLagi: false
        }
    }

    var adegan: Adegan {
        switch isi {
        case .bukaTitipan: .rak
        case .tempat(let tempat) where !pakaiLuring: .tempat(tempat, waktu)
        // Titipan yang menunggu hanya diingatkan larut malam.
        case .titipLagi: .tempat(.pohon, .malam)
        case .bekal, .pertanyaan, .tempat: .tempat(.pohon, waktu)
        }
    }

    var malam: Bool {
        if case .tempat(_, .malam) = adegan { true } else { false }
    }
}

struct BerandaView: View {
    @Environment(RuangTeduh.self) private var ruang
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    @Environment(\.accessibilityReduceMotion) private var kurangiGerak
    let keadaan: KeadaanBeranda
    let buka: (TujuanBeranda) -> Void

    /// Di atas ukuran ini, kartu menutupi karakternya. Isinya pindah ke gulungan.
    private var tergulir: Bool { ukuranTeks > .xLarge }

    var body: some View {
        ZStack {
            PanggungAdegan(adegan: keadaan.adegan) {
                if !tergulir { IsiPanggungBeranda(keadaan: keadaan, buka: buka) }
            }
            .id(keadaan.adegan)
            .transition(.opacity)
            if tergulir {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        kepala
                        bawah
                    }
                    .padding(.top, 8)
                }
                .diAtasBilahTab()
            } else {
                VStack(spacing: 0) {
                    kepala
                    Spacer(minLength: 0)
                    bawah
                }
                .padding(.top, 2)
                .ruangBilahTab()
            }
        }
        .environment(\.diKartuMalam, keadaan.malam)
        .animation(kurangiGerak ? .larutSingkat : .adegan, value: keadaan)
    }

    private var kepala: some View {
        VStack(alignment: .leading, spacing: 12) {
            SapaanBeranda(keadaan: keadaan, situasi: ruang.jawaban.situasi) { buka(.atur) }
                .padding(.horizontal, 28)
            Group {
                CatatanPenyimpanan(gagal: ruang.gagalMenyimpan, adaRusak: ruang.adaBerkasRusak)
                if keadaan.pakaiLuring { StatusLuring() }
            }
            .padding(.horizontal, 20)
        }
    }

    private var bawah: some View {
        VStack(spacing: 10) {
            KartuBeranda(keadaan: keadaan, buka: buka)
            Button {
                buka(.panik)
            } label: {
                HStack(spacing: 8) {
                    Image(.ikonHeart).resizable().frame(width: 20, height: 20).accessibilityHidden(true)
                    Text("Aku lagi panik").font(.body.weight(.semibold))
                }
                .foregroundStyle(Color(.diAtasMawar))
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(Color(.mawar), in: .rect(cornerRadius: Ukuran.radiusSorotan))
            }
            .buttonStyle(.tekan)
        }
        .padding(.horizontal, 20)
    }
}

private struct SapaanBeranda: View {
    let keadaan: KeadaanBeranda
    let situasi: Set<Situasi>
    let atur: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 0) {
                Text(keadaan.salam.nama)
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                if let kalimat { Text(kalimat).font(.body.weight(.medium)) }
            }
            .foregroundStyle(keadaan.adegan.atasTerang ? Color(.teksUtama) : .white)
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: atur) {
                Image(.ikonSliders)
                    .resizable()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(keadaan.adegan.atasTerang ? Color(.teksUtama) : .white)
                    .frame(width: 44, height: 44)
                    .background(latarTombol, in: .circle)
            }
            .buttonStyle(.tekan)
            .accessibilityLabel("Atur beranda")
            .padding(.trailing, -8)
        }
    }

    private var latarTombol: Color {
        switch keadaan.adegan {
        case .rak: Color(.latarTeduh)
        case .tempat(.meja, let waktu) where waktu != .malam: Color(.latarTeduh).opacity(0.7)
        case .tempat, .bukit: .white.opacity(0.2)
        }
    }

    private var kalimat: LocalizedStringResource? {
        if keadaan.pakaiLuring { return nil }
        switch keadaan.isi {
        case .bukaTitipan: return "Stoplesmu sudah bisa dibuka."
        case .bekal(let satu):
            return satu.kalau == .presentasi
                ? "Presentasinya sebentar lagi, ya." : "Acaranya sebentar lagi, ya."
        case .pertanyaan: return "Boleh pilih latihan sendiri dulu."
        case .titipLagi: return "Kepikirannya boleh ditaruh dulu."
        case .tempat(let tempat): return tempat.kalimat(keadaan.waktu, situasi: situasi)
        }
    }
}

private struct StatusLuring: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(.ikonOffline).resizable().frame(width: 24, height: 24).accessibilityHidden(true)
            Text(
                "Lagi nggak ada internet. Latihan dan jurnal tetap bisa dipakai, kok. Yang belum bisa: berbagi lokasi."
            )
            .font(.subheadline)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(Color(.diAtasMentega))
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.mentega), in: .rect(cornerRadius: Ukuran.radiusBaris))
        .accessibilityElement(children: .combine)
    }
}

private struct CatatanPenyimpanan: View {
    let gagal: Bool
    let adaRusak: Bool

    var body: some View {
        if gagal {
            BarisLencana(
                gambar: .ikonInfo, gaya: .mentega, judul: Text("Catatanmu belum tersimpan"),
                keterangan: Text(
                    "Latihan tetap bisa dipakai. Coba buka ulang Teduh atau kosongkan ruang di iPhone."))
        } else if adaRusak {
            BarisLencana(
                gambar: .ikonInfo, gaya: .mentega, judul: Text("Sebagian catatan lama tidak bisa dibuka"),
                keterangan: Text("Catatan baru tetap tersimpan seperti biasa."))
        }
    }
}
