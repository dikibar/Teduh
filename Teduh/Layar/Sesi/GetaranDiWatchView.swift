import SwiftUI

struct GetaranDiWatchView: View {
    let tutup: () -> Void
    let pilihLain: () -> Void

    var body: some View {
        LayarSesi(judul: "Getaran tenang", warna: Color(.langitJurnal), tutup: tutup) {
        } isi: {
            Spacer(minLength: 24)
            PanggungTokoh(tokoh: .tokohGetaran, lebar: 210)
            Spacer(minLength: 24)
            VStack(spacing: 8) {
                Text("Rasakan di pergelangan tangan")
                    .font(.title.bold())
                    .foregroundStyle(Color(.teksUtama))
                    .accessibilityAddTraits(.isHeader)
                Text("Buka Teduh di Apple Watch, lalu pilih Getaran tenang. Nggak perlu ikut ritme napas.")
                    .font(.subheadline)
                    .foregroundStyle(Color(.teksKedua))
                HStack(spacing: 16) {
                    Image(.ikonWatch)
                        .resizable()
                        .frame(width: 24, height: 24)
                        .foregroundStyle(Color(.diAtasLavender))
                        .accessibilityHidden(true)
                    Text("Getarannya senyap, jadi cuma kamu yang merasakannya.")
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .kartu()
                .padding(.top, 10)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
        } bawah: {
            Button("Mengerti", action: tutup).buttonStyle(.pilTinta)
            Button("Pilih latihan di iPhone", action: pilihLain).buttonStyle(.pilGaris)
        }
    }
}
