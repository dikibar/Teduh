import Foundation

/// Hal yang paling perlu ditawarkan Beranda saat ini.
public enum IsiBeranda: Hashable, Sendable {
    /// Stoples yang waktunya sudah tiba.
    case bukaTitipan([Titipan])
    case bekal(Bekal)
    case pertanyaan
    /// Larut malam, saat masih ada titipan yang menunggu.
    case titipLagi(Titipan)
    case tempat(TempatBeranda)

    /// - Parameter singgah: tempat yang baru saja dituju pengguna. Pilihan ini didahulukan.
    public init(
        singgah: TempatBeranda? = nil, titipan: [Titipan], bekal: [Bekal], jawabanLengkap: Bool,
        tempat: TempatBeranda, pada kini: Date, kalender: Calendar = .teduh
    ) {
        let siap = titipan.bisaDibuka(pada: kini)
        let segera =
            bekal
            .filter { $0.sebentarLagi(pada: kini) }
            .min { ($0.pengingat?.acara ?? kini) < ($1.pengingat?.acara ?? kini) }
        if let singgah {
            self = .tempat(singgah)
        } else if !siap.isEmpty {
            self = .bukaTitipan(siap)
        } else if let segera {
            self = .bekal(segera)
        } else if !jawabanLengkap {
            self = .pertanyaan
        } else if Salam(jam: kalender.component(.hour, from: kini)) == .larut,
            let berikut = titipan.menunggu(pada: kini).first
        {
            self = .titipLagi(berikut)
        } else {
            self = .tempat(tempat)
        }
    }
}
