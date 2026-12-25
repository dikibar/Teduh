import SwiftUI

/// "Pilihan besar" di Figma: satu tujuan setiap baris, untuk saat pengguna butuh jalan yang jelas.
struct PilihanBesar: View {
    let gambar: ImageResource
    let judul: LocalizedStringResource
    let keterangan: LocalizedStringResource
    var warna = Color(.kartuTeduh)
    var lencana = Color(.latarTeduh)
    var warnaKeterangan = Color(.teksKedua)
    let aksi: () -> Void

    var body: some View {
        Button(action: aksi) {
            HStack(spacing: 14) {
                Image(gambar)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(Color(.diAtasLavender))
                    .frame(width: 48, height: 48)
                    .background(lencana, in: .circle)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(judul).font(.body.weight(.semibold)).foregroundStyle(Color(.teksUtama))
                    Text(keterangan).font(.subheadline).foregroundStyle(warnaKeterangan)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Panah()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(minHeight: 80)
            .kartu(radius: Ukuran.radiusSorotan, warna: warna)
        }
        .buttonStyle(.tekan)
        .accessibilityElement(children: .combine)
    }
}
