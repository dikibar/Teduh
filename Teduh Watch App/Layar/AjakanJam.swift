import SwiftUI
import TeduhAplikasi
import TeduhCore
import UserNotifications
import WatchKit

/// Tampilan panjang notifikasi. Netral seperti di iPhone; tombol Buka dan Tutup ditambahkan sistem.
final class PengendaliAjakan: WKUserNotificationHostingController<NotifikasiAjakan> {
    override var body: NotifikasiAjakan { NotifikasiAjakan() }
}

struct NotifikasiAjakan: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(.tokohNapas)
                .resizable()
                .scaledToFit()
                .frame(width: 38)
                .frame(width: 52, height: 52)
                .background(Color(.lavender), in: .circle)
                .accessibilityHidden(true)
            Text("Mau jeda sebentar?").font(.headline).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
    }
}

/// Dibuka dari notifikasi, jadi angkanya langsung terlihat bersama waktu ukurnya.
struct KenapaView: View {
    @Environment(RuangJam.self) private var ruang
    let ajakan: Ajakan

    /// Jurnal dan relaksasi otot hanya ada di iPhone, jadi di sini diganti yang bisa langsung dimulai.
    private var aktivitas: Aktivitas {
        Aktivitas.diWatch.contains(ajakan.aktivitas) ? ajakan.aktivitas : ruang.saran ?? .amatiSekitar
    }

    var body: some View {
        let terdahulu = ajakan.terdahulu(pada: .now)
        let jam = ajakan.waktuUkur.jam(di: .current)
        ScrollView {
            VStack(spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(ajakan.bpm, format: .number)
                        .font(.largeTitle.bold())
                        .foregroundStyle(terdahulu ? Color(.teksLembut) : Color(.krem))
                    Text("bpm").font(.body).foregroundStyle(Color(.teksLembut))
                }
                .accessibilityElement(children: .combine)
                Text(terdahulu ? "Pengukuran terdahulu, \(jam)" : "Diukur pukul \(jam)")
                    .font(.footnote.weight(.medium))
                Group {
                    if let pola = ajakan.pola {
                        Text("Biasanya saat diam \(pola.rentang) bpm")
                    } else {
                        Text("Pola pribadi belum tersedia")
                    }
                }
                .font(.footnote)
                .foregroundStyle(Color(.teksLembut))
                .padding(.bottom, 6)
                TombolMulaiAjakan(ajakan: ajakan.id, aktivitas: aktivitas)
                NavigationLink("Pilih yang lain", value: Tujuan.daftar).buttonStyle(.gelap)
                NavigationLink("Jeda ajakan", value: Tujuan.jeda).buttonStyle(.gelap)
                Text("Penyebabnya bisa macam-macam. Ini bukan diagnosis.")
                    .font(.footnote)
                    .foregroundStyle(Color(.teksLembut))
                    .padding(.top, 4)
            }
            .multilineTextAlignment(.center)
        }
        .judulJam("Kenapa?")
    }
}

/// iPhone sedang jauh atau belum sempat mengirim alasannya. Latihan tidak perlu menunggu (R1).
struct MenungguPenjelasanView: View {
    @Environment(RuangJam.self) private var ruang
    let ajakan: Ajakan.ID

    var body: some View {
        let aktivitas = ruang.saran ?? .amatiSekitar
        ScrollView {
            VStack(spacing: 6) {
                Text("Penjelasannya belum sampai dari iPhone").font(.headline)
                Text("Kamu tetap bisa mulai sekarang.")
                    .font(.footnote)
                    .foregroundStyle(Color(.teksLembut))
                    .padding(.bottom, 6)
                TombolMulaiAjakan(ajakan: ajakan, aktivitas: aktivitas)
                NavigationLink("Pilih yang lain", value: Tujuan.daftar).buttonStyle(.gelap)
            }
            .multilineTextAlignment(.center)
        }
        .judulJam("Kenapa?")
    }
}

private struct TombolMulaiAjakan: View {
    let ajakan: Ajakan.ID
    let aktivitas: Aktivitas

    var body: some View {
        NavigationLink(value: Tujuan.dariAjakan(ajakan, aktivitas)) {
            HStack(spacing: 6) {
                Image(.ikonPlay).resizable().frame(width: 16, height: 16).accessibilityHidden(true)
                Text(aktivitas.nama)
            }
        }
        .buttonStyle(.krem)
        .accessibilityLabel("Mulai \(String(localized: aktivitas.nama))")
    }
}

/// Terpisah dari manfaat latihan, dan boleh dilewati.
struct WaktuAjakanView: View {
    let kirim: (KetepatanWaktu?) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Text("Ajakannya tadi pas?").font(.headline).multilineTextAlignment(.center).padding(
                    .bottom, 4)
                Button("Waktunya pas") { kirim(.pas) }.buttonStyle(.lavender)
                Button("Kurang pas") { kirim(.kurangPas) }.buttonStyle(.gelap)
                Button("Lewati") { kirim(nil) }.buttonStyle(.gelap)
            }
        }
        .judulJam("Waktu ajakan", bisaKembali: false)
    }
}

struct JedaJam: View {
    @Environment(RuangJam.self) private var ruang
    @Environment(\.dismiss) private var tutup

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Text("Mau jeda berapa lama?")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 4)
                pilihan("Sampai besok", .sampaiBesok)
                pilihan("3 hari", .tigaHari)
                pilihan("1 minggu", .satuMinggu)
            }
        }
        .judulJam("Jeda ajakan")
    }

    private func pilihan(_ judul: LocalizedStringKey, _ lama: LamaJeda) -> some View {
        Button(judul) {
            ruang.jedaAjakan(lama)
            tutup()
        }
        .buttonStyle(.gelap)
    }
}
