import Foundation

/// Layanan yang bisa ditelepon kapan saja di Indonesia. Teduh hanya membuka aplikasi Telepon.
public enum NomorBantuan: Sendable {
    case darurat
    /// Konselor Healing119 dari Kementerian Kesehatan, lewat 119 ekstensi 8.
    case healing119

    /// Koma berarti jeda sebelum ekstensinya ditekan.
    public var alamat: URL? {
        switch self {
        case .darurat: URL(string: "tel:119")
        case .healing119: URL(string: "tel:119,8")
        }
    }
}
