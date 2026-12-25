import SwiftUI

/// Yang dilakukan setelah latihan napas dihentikan karena tidak nyaman.
enum SesudahBerhenti {
    case amatiSekitar, dudukSaja, panik
}

struct LembarNggakNyaman: View {
    /// `nil` berarti melanjutkan latihan napas.
    let pilih: (SesudahBerhenti?) -> Void

    var body: some View {
        VStack(spacing: 10) {
            VStack(spacing: 6) {
                Text("Oke, kita berhenti dulu").gayaJudul()
                Text("Fokus ke napas kadang malah bikin nggak nyaman. Itu wajar, dan bukan salahmu.")
                    .font(.body)
                    .foregroundStyle(Color(.teksKedua))
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            PilihanBesar(
                gambar: .ikonEye, judul: "Ganti ke Amati sekitar", keterangan: "Cukup lihat dan sentuh",
                warna: Color(.mintLembut)
            ) { pilih(.amatiSekitar) }
            PilihanBesar(
                gambar: .ikonLeaf, judul: "Duduk saja sebentar", keterangan: "Tanpa latihan, tanpa waktu"
            ) { pilih(.dudukSaja) }
            PilihanBesar(
                gambar: .ikonHeart, judul: "Aku lagi panik", keterangan: "Temani aku atau cari bantuan",
                warna: Color(.mawar)
            ) { pilih(.panik) }
            Button("Lanjut latihan napas") { pilih(nil) }
                .buttonStyle(.pilTenang)
                .padding(.top, 20)
        }
    }
}
