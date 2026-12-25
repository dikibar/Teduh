import ContactsUI
import MessageUI
import SwiftUI
import TeduhCore

/// Pemilih kontak milik sistem. Teduh hanya menerima satu orang yang dipilih, jadi tidak perlu izin membaca kontak.
struct PemilihKontak: UIViewControllerRepresentable {
    @Binding var tampil: Bool
    let dipilih: (OrangTepercaya) -> Void

    func makeCoordinator() -> Penerima { Penerima() }
    /// Pemilih menutup dirinya sendiri, jadi ditampilkan dari pengendali kosong, bukan dari lembar SwiftUI.
    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }

    func updateUIViewController(_ induk: UIViewController, context: Context) {
        context.coordinator.pilih = dipilih
        context.coordinator.selesai = { tampil = false }
        guard tampil, induk.presentedViewController == nil, induk.view.window != nil else { return }
        let pemilih = CNContactPickerViewController()
        pemilih.delegate = context.coordinator
        pemilih.displayedPropertyKeys = [CNContactPhoneNumbersKey]
        pemilih.predicateForEnablingContact = NSPredicate(format: "phoneNumbers.@count > 0")
        // Bila nomornya lebih dari satu, pengguna memilih nomornya sendiri.
        pemilih.predicateForSelectionOfContact = NSPredicate(format: "phoneNumbers.@count == 1")
        induk.present(pemilih, animated: true)
    }

    final class Penerima: NSObject, CNContactPickerDelegate {
        var pilih: (OrangTepercaya) -> Void = { _ in }
        var selesai: () -> Void = {}

        func contactPickerDidCancel(_ picker: CNContactPickerViewController) { selesai() }

        func contactPicker(_ picker: CNContactPickerViewController, didSelect contact: CNContact) {
            terima(contact, contact.phoneNumbers.first?.value)
        }

        func contactPicker(
            _ picker: CNContactPickerViewController, didSelect contactProperty: CNContactProperty
        ) {
            terima(contactProperty.contact, contactProperty.value as? CNPhoneNumber)
        }

        private func terima(_ kontak: CNContact, _ nomor: CNPhoneNumber?) {
            selesai()
            let nama =
                kontak.givenName.isEmpty
                ? CNContactFormatter.string(from: kontak, style: .fullName) ?? "" : kontak.givenName
            if let nomor, let orang = OrangTepercaya(nama: nama, nomor: nomor.stringValue) { pilih(orang) }
        }
    }
}

/// Draf di dalam Teduh. Pengguna masih bisa mengubah isi dan penerimanya, lalu menekan Kirim sendiri.
struct DrafPesan: UIViewControllerRepresentable {
    let nomor: String
    let isi: String
    /// `false` bila drafnya dibatalkan.
    let ditutup: (Bool) -> Void

    static var tersedia: Bool { MFMessageComposeViewController.canSendText() }

    func makeCoordinator() -> Penerima { Penerima(ditutup: ditutup) }

    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let draf = MFMessageComposeViewController()
        draf.recipients = [nomor]
        draf.body = isi
        draf.messageComposeDelegate = context.coordinator
        return draf
    }

    func updateUIViewController(_ draf: MFMessageComposeViewController, context: Context) {}

    final class Penerima: NSObject, MFMessageComposeViewControllerDelegate {
        let ditutup: (Bool) -> Void
        init(ditutup: @escaping (Bool) -> Void) { self.ditutup = ditutup }

        nonisolated func messageComposeViewController(
            _ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult
        ) {
            let lanjut = result != .cancelled
            MainActor.assumeIsolated { ditutup(lanjut) }
        }
    }
}
