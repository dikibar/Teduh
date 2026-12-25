#if DEBUG
    import SwiftUI

    /// Semua karakter dan suasana sekaligus, untuk dibandingkan dengan Figma.
    struct GaleriGerak: View {
        var diam = false

        var body: some View {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], spacing: 24) {
                    ForEach(Karakter.allCases.filter { $0 != .teman }, id: \.self) {
                        TokohHidup(tokoh: $0, cara: diam ? .diam : .hidup, lebar: 100)
                    }
                }
                TokohHidup(tokoh: .teman, cara: diam ? .diam : .hidup, lebar: 360)
                ForEach(Suasana.allCases, id: \.self) { satu in
                    GambarGerak(lukisan: satu.lukisan)
                        .frame(width: 300)
                        .background(.black)
                }
            }
            .background(Color(.latarTeduh))
        }
    }
#endif
