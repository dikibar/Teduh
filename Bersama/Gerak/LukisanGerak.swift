import SwiftUI

/// Gambar vektor bergerak dari Figma: bentuk tiap bagian dan letaknya di setiap fase.
/// Nilainya diekspor apa adanya, jadi mengubah gerak berarti mengekspor ulang, bukan menyunting kode.
struct LukisanGerak {
    let ukuran: CGSize
    let bagian: [Bagian]
    let fase: [Fase]

    struct Bagian {
        let isi: [Isi]
        let bayanganDalam: [Bayangan]
        let bayanganLuar: Bayangan?
        let kabur: CGFloat
    }

    struct Isi {
        let jalur: Path
        let genap: Bool
        let cat: [GraphicsContext.Shading]
        let garis: (warna: Color, tebal: CGFloat)?
    }

    struct Bayangan {
        let warna: Color
        let geser: CGSize
        let jari: CGFloat
    }

    /// Satu fase diam selama `tunggu`, lalu berpindah ke fase berikutnya selama `lama`.
    struct Fase {
        let tunggu: Double
        let lama: Double
        let laju: UnitCurve
        let letak: [Letak]
    }

    /// Titik tengah, ukuran, putaran dalam derajat, dan kepekatan satu bagian.
    struct Letak: Equatable {
        var x, y, lebar, tinggi, putar, pekat: Double

        func menuju(_ lain: Letak, _ bagian: Double) -> Letak {
            func antara(_ dari: Double, _ ke: Double) -> Double { dari + (ke - dari) * bagian }
            return Letak(
                x: antara(x, lain.x), y: antara(y, lain.y), lebar: antara(lebar, lain.lebar),
                tinggi: antara(tinggi, lain.tinggi), putar: antara(putar, lain.putar),
                pekat: antara(pekat, lain.pekat))
        }
    }

    /// Lama satu putaran penuh, termasuk perpindahan dari fase terakhir kembali ke yang pertama.
    var lamaPutaran: Double { fase.reduce(0) { $0 + $1.tunggu + $1.lama } }

    /// Letak semua bagian pada satu waktu. `sekali` berhenti di fase terakhir, selain itu berulang.
    func letak(detik: Double, sekali: Bool = false) -> [Letak] {
        guard lamaPutaran > 0 else { return fase[0].letak }
        var sisa = max(0, detik)
        if !sekali { sisa = sisa.truncatingRemainder(dividingBy: lamaPutaran) }
        for (nomor, satu) in fase.enumerated() {
            if sisa < satu.tunggu { return satu.letak }
            sisa -= satu.tunggu
            if sekali, nomor == fase.count - 1 { break }
            if sisa < satu.lama {
                return letak(
                    dari: nomor, ke: (nomor + 1) % fase.count, bagian: satu.laju.value(at: sisa / satu.lama))
            }
            sisa -= satu.lama
        }
        return fase[fase.count - 1].letak
    }

    /// Letak di antara dua fase, untuk karakter yang mengikuti jam sesi, bukan putarannya sendiri.
    func letak(dari: Int, ke: Int, bagian: Double) -> [Letak] {
        zip(fase[dari].letak, fase[ke].letak).map { $0.menuju($1, bagian) }
    }

    func lukis(_ letak: [Letak], di konteks: GraphicsContext) {
        for (nomor, satu) in letak.enumerated() where satu.pekat > 0 {
            let dasar = fase[0].letak[nomor]
            let bentuk = bagian[nomor]
            var kuas = konteks
            kuas.opacity *= satu.pekat
            kuas.translateBy(x: satu.x, y: satu.y)
            kuas.rotate(by: .degrees(satu.putar))
            // Garis lurus tidak punya tinggi, jadi tidak bisa menjadi pembagi.
            kuas.scaleBy(
                x: dasar.lebar > 0 ? satu.lebar / dasar.lebar : 1,
                y: dasar.tinggi > 0 ? satu.tinggi / dasar.tinggi : 1)
            kuas.translateBy(x: -dasar.lebar / 2, y: -dasar.tinggi / 2)
            if bentuk.kabur > 0 { kuas.addFilter(.blur(radius: bentuk.kabur)) }
            if let luar = bentuk.bayanganLuar {
                kuas.addFilter(
                    .shadow(color: luar.warna, radius: luar.jari, x: luar.geser.width, y: luar.geser.height))
            }
            for isi in bentuk.isi { lukis(isi, bayangan: bentuk.bayanganDalam, di: kuas) }
        }
    }

    private func lukis(_ isi: Isi, bayangan: [Bayangan], di kuas: GraphicsContext) {
        let gaya = FillStyle(eoFill: isi.genap)
        for cat in isi.cat { kuas.fill(isi.jalur, with: cat, style: gaya) }
        if let garis = isi.garis { kuas.stroke(isi.jalur, with: .color(garis.warna), lineWidth: garis.tebal) }
        for satu in bayangan {
            var dalam = kuas
            dalam.clip(to: isi.jalur, style: gaya)
            dalam.addFilter(
                .shadow(
                    color: satu.warna, radius: satu.jari, x: satu.geser.width, y: satu.geser.height,
                    options: [.invertsAlpha, .shadowOnly]))
            dalam.fill(isi.jalur, with: .color(.black), style: gaya)
        }
    }
}
