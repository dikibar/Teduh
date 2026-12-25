import SwiftUI
import TeduhAplikasi
import TeduhCore

struct SambutanView: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let jawab: () -> Void
    let langsung: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { ruang in
                ScrollView {
                    VStack(spacing: 10) {
                        if !ukuranTeks.isAccessibilitySize {
                            GambarGerak(lukisan: Karakter.teman.lukisan)
                                .frame(maxHeight: ruang.size.height * 0.64)
                                .padding(.horizontal, -32)
                        }
                        Spacer(minLength: 0)
                        Text("Teduh")
                            .font(.title3.bold())
                            .foregroundStyle(Color(.diAtasLavender))
                        Text("Teman berlatih saat kamu merasa cemas")
                            .gayaJudul()
                        Text(
                            "Jawab 6 pertanyaan biar latihannya pas buatmu. Mau langsung berlatih juga boleh."
                        )
                        .font(.body)
                        .foregroundStyle(Color(.teksKedua))
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 16)
                    .frame(maxWidth: .infinity, minHeight: ruang.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            VStack(spacing: 10) {
                Button("Jawab 6 pertanyaan", action: jawab).buttonStyle(.pilTinta)
                Button("Langsung berlatih", action: langsung).buttonStyle(.pilGaris)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
        .background { LatarAwan() }
    }
}
