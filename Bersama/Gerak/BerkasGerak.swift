import SwiftUI

/// Bentuk JSON hasil ekspor Figma, dibaca sekali lalu diubah ke `LukisanGerak`.
struct BerkasGerak: Decodable {
    let lebar: Double
    let tinggi: Double
    let bagian: [Bagian]
    let fase: [Fase]

    struct Bagian: Decodable {
        let isi: [Isi]
        let efek: [Efek]
    }

    struct Isi: Decodable {
        let jalur: String
        let genap: Bool
        let cat: [Cat]
        let garis: Garis?
    }

    struct Garis: Decodable {
        let warna: String
        let pekat: Double
        let tebal: Double
    }

    /// Warna rata memakai `warna`. Gradasi memakai `henti` dan `arah`, yaitu a, b, dan c
    /// dari t = a·u + b·v + c, dengan u dan v di dalam kotak bagian.
    struct Cat: Decodable {
        let warna: String?
        let pekat: Double
        let arah: [Double]?
        let henti: [Henti]?
    }

    struct Henti: Decodable {
        let di: Double
        let warna: String
        let pekat: Double
    }

    struct Efek: Decodable {
        enum Jenis: String, Decodable { case dalam, luar, kabur }
        let jenis: Jenis
        let jari: Double
        let warna: String?
        let pekat: Double?
        let x: Double?
        let y: Double?
    }

    struct Fase: Decodable {
        enum Laju: String, Decodable { case halus, melambat, mencepat, tetap }
        let tunggu: Double
        let lama: Double
        let laju: Laju
        let letak: [[Double]]
    }

    /// Berkasnya bagian dari aplikasi. Bila tidak terbaca, paketnya rusak dan gambarnya tidak bisa digantikan.
    static func baca(_ nama: String) -> [String: LukisanGerak] {
        guard let alamat = Bundle.main.url(forResource: nama, withExtension: "json") else {
            preconditionFailure("\(nama).json tidak ada di paket aplikasi")
        }
        do {
            let isi = try JSONDecoder().decode([String: BerkasGerak].self, from: Data(contentsOf: alamat))
            return isi.mapValues(\.lukisan)
        } catch {
            preconditionFailure("\(nama).json tidak terbaca: \(error)")
        }
    }

    private var lukisan: LukisanGerak {
        LukisanGerak(
            ukuran: CGSize(width: lebar, height: tinggi),
            bagian: zip(bagian, fase[0].letak).map { bagian, letak in
                bagian.lukisan(ukuran: CGSize(width: letak[2], height: letak[3]))
            },
            fase: fase.map { satu in
                LukisanGerak.Fase(
                    tunggu: satu.tunggu, lama: satu.lama, laju: satu.laju.kurva,
                    letak: satu.letak.map {
                        LukisanGerak.Letak(
                            x: $0[0], y: $0[1], lebar: $0[2], tinggi: $0[3], putar: $0[4], pekat: $0[5])
                    })
            })
    }
}

extension BerkasGerak.Bagian {
    fileprivate func lukisan(ukuran: CGSize) -> LukisanGerak.Bagian {
        LukisanGerak.Bagian(
            isi: isi.map { satu in
                LukisanGerak.Isi(
                    jalur: Path(jalurSVG: satu.jalur), genap: satu.genap,
                    cat: satu.cat.map { $0.arsiran(ukuran: ukuran) },
                    garis: satu.garis.map { (Color(heks: $0.warna, pekat: $0.pekat), $0.tebal) })
            },
            bayanganDalam: efek.filter { $0.jenis == .dalam }.map(\.bayangan),
            bayanganLuar: efek.first { $0.jenis == .luar }?.bayangan,
            // Figma mengukur kabur sebagai dua kali simpangannya, SwiftUI sebagai simpangan itu sendiri.
            kabur: (efek.first { $0.jenis == .kabur }?.jari ?? 0) / 2)
    }
}

extension BerkasGerak.Efek {
    fileprivate var bayangan: LukisanGerak.Bayangan {
        LukisanGerak.Bayangan(
            warna: Color(heks: warna ?? "000000", pekat: pekat ?? 1),
            geser: CGSize(width: x ?? 0, height: y ?? 0), jari: jari / 2)
    }
}

extension BerkasGerak.Cat {
    fileprivate func arsiran(ukuran: CGSize) -> GraphicsContext.Shading {
        guard let henti, let arah else { return .color(Color(heks: warna ?? "000000", pekat: pekat)) }
        let gradasi = Gradient(
            stops: henti.map { .init(color: Color(heks: $0.warna, pekat: $0.pekat * pekat), location: $0.di) }
        )
        // Garis warna sama tegak lurus terhadap (gx, gy), jadi titik awal dan akhirnya bisa dihitung.
        let gx = arah[0] / ukuran.width
        let gy = arah[1] / ukuran.height
        let panjang = gx * gx + gy * gy
        let awal = CGPoint(x: -arah[2] * gx / panjang, y: -arah[2] * gy / panjang)
        let akhir = CGPoint(x: awal.x + gx / panjang, y: awal.y + gy / panjang)
        return .linearGradient(gradasi, startPoint: awal, endPoint: akhir)
    }
}

extension BerkasGerak.Fase.Laju {
    /// Kurva yang sama dengan Figma. `UnitCurve.easeInOut` milik SwiftUI sedikit berbeda.
    fileprivate var kurva: UnitCurve {
        switch self {
        case .halus: .bezier(startControlPoint: .init(x: 0.42, y: 0), endControlPoint: .init(x: 0.58, y: 1))
        case .melambat: .bezier(startControlPoint: .init(x: 0, y: 0), endControlPoint: .init(x: 0.58, y: 1))
        case .mencepat: .bezier(startControlPoint: .init(x: 0.42, y: 0), endControlPoint: .init(x: 1, y: 1))
        case .tetap: .linear
        }
    }
}

extension Color {
    /// Hanya untuk warna di dalam gambar hasil ekspor. Warna antarmuka tetap dari katalog aset.
    fileprivate init(heks: String, pekat: Double) {
        let nilai = Int(heks, radix: 16) ?? 0
        self.init(
            .sRGB, red: Double(nilai >> 16 & 0xFF) / 255, green: Double(nilai >> 8 & 0xFF) / 255,
            blue: Double(nilai & 0xFF) / 255, opacity: pekat)
    }
}

extension Path {
    /// Membaca perintah M, L, C, dan Z dengan koordinat mutlak, satu-satunya yang diekspor Figma.
    init(jalurSVG teks: String) {
        self.init()
        var perintah: Character = "M"
        var angka: [Double] = []
        for kata in teks.split(separator: " ") {
            var isi = kata
            if let huruf = isi.first, huruf.isLetter {
                perintah = huruf
                isi = isi.dropFirst()
                if huruf == "Z" { closeSubpath() }
            }
            guard let nilai = Double(isi) else { continue }
            angka.append(nilai)
            switch (perintah, angka.count) {
            case ("M", 2): move(to: CGPoint(x: angka[0], y: angka[1]))
            case ("L", 2): addLine(to: CGPoint(x: angka[0], y: angka[1]))
            case ("C", 6):
                addCurve(
                    to: CGPoint(x: angka[4], y: angka[5]), control1: CGPoint(x: angka[0], y: angka[1]),
                    control2: CGPoint(x: angka[2], y: angka[3]))
            default: continue
            }
            angka = []
        }
    }
}
