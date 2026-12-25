import Foundation

/// Mengamati sekitar 5-4-3-2-1, satu indra setiap langkah.
public enum Indra: Int, CaseIterable, Identifiable, Sendable {
    case lihat = 5
    case sentuh = 4
    case dengar = 3
    case cium = 2
    case kecap = 1

    public var id: Self { self }
    public var jumlah: Int { rawValue }
    public var berikutnya: Indra? { Indra(rawValue: rawValue - 1) }
}

/// Temuan tidak wajib lengkap: pengguna boleh lanjut atau melewati kapan saja.
public struct SesiSekitar: Hashable, Sendable {
    /// Perkiraan bila semua langkah dijalani. Tidak ada batas waktunya.
    public static let menit = 3

    public private(set) var indra = Indra.lihat
    public private(set) var temuan = 0
    public private(set) var selesai = false
    /// Langkah yang ditutup dengan "Lanjut", tanpa langkah yang dilewati.
    public private(set) var dijalani = 0

    public init() {}

    /// Mengetuk lingkaran terakhir yang terisi membatalkannya, supaya salah ketuk bisa diperbaiki.
    public mutating func ketuk(_ nomor: Int) {
        guard !selesai, (1...indra.jumlah).contains(nomor) else { return }
        temuan = nomor == temuan ? nomor - 1 : nomor
    }

    public mutating func lanjut() {
        guard !selesai else { return }
        dijalani += 1
        maju()
    }

    public mutating func lewati() {
        guard !selesai else { return }
        maju()
    }

    private mutating func maju() {
        temuan = 0
        if let berikutnya = indra.berikutnya { indra = berikutnya } else { selesai = true }
    }
}
