import Charts
import SwiftUI

struct TandaWarna: View {
    let warna: Color
    let judul: Text

    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(warna).frame(width: 12, height: 12)
            judul.font(.footnote.weight(.medium)).foregroundStyle(Color(.teksKedua))
        }
    }
}
