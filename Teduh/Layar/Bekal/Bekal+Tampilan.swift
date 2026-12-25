import SwiftUI
import TeduhCore

extension Bekal.Pemicu {
    /// Judul pilihan, dan judul rencana di daftar.
    var nama: String {
        switch self {
        case .berdebar: String(localized: "Jantung mulai berdebar")
        case .presentasi: String(localized: "Mau presentasi")
        case .pikiranBerputar: String(localized: "Pikiran berputar-putar")
        case .susahTidur: String(localized: "Susah tidur")
        case .panik: String(localized: "Mulai panik lagi")
        case .sendiri(let isi): isi.hurufAwal(besar: true)
        }
    }

    /// Sambungan setelah kata "Kalau".
    var sambungan: String { nama.hurufAwal(besar: false) + "," }
}

extension Bekal.Tindakan {
    var nama: String {
        switch self {
        case .sebutLima: String(localized: "Sebut lima benda di sekitar")
        case .minumAir: String(localized: "Minum air, lalu duduk")
        case .lihatBenda: String(localized: "Lihat satu benda di dekatku")
        case .rasakanLantai: String(localized: "Tempelkan telapak kaki ke lantai")
        case .kirimPesan(let nama): String(localized: "Kirim pesan ke \(nama)")
        case .sendiri(let isi): isi.hurufAwal(besar: true)
        }
    }

    /// Sambungan setelah kata "aku".
    var sambungan: String { nama.hurufAwal(besar: false) + "." }
}

extension Bekal.Pengingat.Mendahului {
    var nama: LocalizedStringResource {
        switch self {
        case .pasJamnya: "Pas jamnya"
        case .limaBelasMenit: "\(rawValue) menit sebelum"
        case .satuJam: "1 jam sebelum"
        }
    }
}

extension String {
    fileprivate func hurufAwal(besar: Bool) -> String {
        guard let awal = first else { return self }
        return (besar ? awal.uppercased() : awal.lowercased()) + dropFirst()
    }
}

/// "Susun bekal" di Figma: rencana "Kalau … aku …" di dalam satu susun rantang.
struct SusunBekal: View {
    enum Warna: CaseIterable {
        case krem, toska, mawar

        fileprivate var atas: Color {
            switch self {
            case .krem: Color(.kremAtas)
            case .toska: Color(.susunToskaAtas)
            case .mawar: Color(.susunMawarAtas)
            }
        }
        fileprivate var bawah: Color {
            switch self {
            case .krem: Color(.kremBawah)
            case .toska: Color(.susunToskaBawah)
            case .mawar: Color(.susunMawarBawah)
            }
        }
        fileprivate var tepi: Color {
            switch self {
            case .krem: Color(.kremTepi)
            case .toska: Color(.susunToskaTepi)
            case .mawar: Color(.susunMawarTepi)
            }
        }
        fileprivate var label: Color {
            switch self {
            case .krem: Color(.diAtasAprikot)
            case .toska: Color(.diAtasToska)
            case .mawar: Color(.diAtasMawar)
            }
        }
    }

    /// `nil` berarti belum diisi.
    let kalau: String?
    let aku: String?
    var warna = Warna.krem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            baris("Kalau", kalau)
            baris("aku", aku)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(colors: [warna.atas, warna.bawah], startPoint: .top, endPoint: .bottom)
                        .shadow(.inner(color: .white.opacity(0.7), radius: 2.5, x: 2, y: 3))
                        .shadow(.inner(color: warna.tepi.opacity(0.3), radius: 4.5, x: -3, y: -4)))
        }
        .accessibilityElement(children: .combine)
    }

    private func baris(_ label: LocalizedStringKey, _ isi: String?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(label)
                .font(.body.weight(.medium))
                .foregroundStyle(warna.label)
                .fixedSize()
                .frame(minWidth: 44, alignment: .leading)
            Text(isi ?? "…")
                .contentTransition(.opacity)
                .animation(.pilih, value: isi)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color(.teksUtama))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .multilineTextAlignment(.leading)
    }
}

extension SusunBekal {
    init(bekal: Bekal, warna: Warna = .krem) {
        self.init(kalau: bekal.kalau.sambungan, aku: bekal.aku.sambungan, warna: warna)
    }
}
