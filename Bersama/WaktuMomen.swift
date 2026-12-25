import Foundation

extension Date {
    /// Jam menurut zona saat kejadian, bukan zona perangkat sekarang.
    func jam(di zona: TimeZone) -> String {
        var gaya = Date.FormatStyle.dateTime.hour().minute()
        gaya.timeZone = zona
        return formatted(gaya)
    }
}
