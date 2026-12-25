import SwiftUI
import Testing

@testable import Teduh

/// Gerak diekspor dari Figma. Uji ini menjaga berkasnya tetap lengkap dan putarannya tidak melompat.
@MainActor
struct GerakTests {
    private var semua: [LukisanGerak] { Karakter.allCases.map(\.lukisan) + Suasana.allCases.map(\.lukisan) }

    @Test func setiapFaseMemuatSemuaBagian() {
        for lukisan in semua {
            #expect(!lukisan.bagian.isEmpty)
            #expect(lukisan.fase.allSatisfy { $0.letak.count == lukisan.bagian.count })
            #expect(lukisan.bagian.allSatisfy { $0.isi.allSatisfy { !$0.jalur.isEmpty } })
        }
    }

    @Test func putaranBerulangKeFasePertama() {
        for tokoh in Karakter.allCases {
            let lukisan = tokoh.lukisan
            #expect(lukisan.letak(detik: 0) == lukisan.fase[0].letak)
            #expect(lukisan.letak(detik: lukisan.lamaPutaran) == lukisan.fase[0].letak)
        }
    }

    @Test func faseDiamSebelumBerpindah() {
        let amati = Karakter.sekitar.lukisan
        #expect(amati.letak(detik: amati.fase[0].tunggu * 0.9) == amati.fase[0].letak)
        #expect(amati.letak(detik: amati.fase[0].tunggu + amati.fase[0].lama / 2) != amati.fase[0].letak)
    }

    /// Kelopak dan kertas tidak boleh muncul lagi setelah hilang.
    @Test func gerakSekaliBerhentiDiAkhir() {
        for suasana in [Suasana.selesai, .kertas] {
            let akhir = suasana.lukisan.letak(detik: 60, sekali: true)
            #expect(akhir == suasana.lukisan.fase.last?.letak)
            #expect(akhir.allSatisfy { $0.pekat == 0 })
        }
    }

    @Test func jalurDibacaSesuaiPerintah() {
        let kotak = Path(jalurSVG: "M0 0 L10 0 L10 6 L0 6 Z")
        #expect(kotak.boundingRect == CGRect(x: 0, y: 0, width: 10, height: 6))
        #expect(kotak.contains(CGPoint(x: 5, y: 3)))
    }
}
