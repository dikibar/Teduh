import SwiftUI
import TeduhAplikasi
import TeduhCore

struct Avatar: View {
    let orang: OrangTepercaya
    let gaya: Lencana.Gaya
    var ukuran: CGFloat = 48

    var body: some View {
        Text(orang.inisial)
            .font(.system(size: ukuran * 0.36, weight: .semibold))
            .foregroundStyle(gaya.warnaDepan)
            .frame(width: ukuran, height: ukuran)
            .background(gaya.warnaLatar, in: .circle)
            .accessibilityHidden(true)
    }
}

extension RuangTeduh {
    /// Warna mengikuti urutan di daftar, supaya orang yang sama selalu berwarna sama.
    func gaya(_ satu: OrangTepercaya) -> Lencana.Gaya {
        let urutan: [Lencana.Gaya] = [.lavender, .aprikot, .mint, .mawar, .mentega]
        return urutan[(orang.firstIndex { $0.id == satu.id } ?? orang.count) % urutan.count]
    }
}

struct KepalaOrang: View {
    @Environment(RuangTeduh.self) private var ruang
    let orang: OrangTepercaya

    var body: some View {
        VStack(spacing: 8) {
            Avatar(orang: orang, gaya: ruang.gaya(orang), ukuran: 76)
            Text(orang.nama).font(.title3.bold()).foregroundStyle(Color(.teksUtama))
            if !orang.hubungan.isEmpty {
                Text(orang.hubungan).gayaKeterangan()
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

struct KolomPesan: View {
    let judul: LocalizedStringKey
    @Binding var teks: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(judul)
                .gayaKeterangan()
                .padding(.leading, 8)
                .accessibilityHidden(true)
            TextField(
                "Tulis pesanmu", text: $teks,
                prompt: Text("Tulis pesanmu").foregroundStyle(Color(.teksKedua)), axis: .vertical
            )
            .font(.callout)
            .lineLimit(1...6)
            .foregroundStyle(Color(.teksUtama))
            .padding(.horizontal, 21)
            .padding(.vertical, 19)
            .permukaanPilihan(
                terpilih: false, dasar: Color(.kartuTeduh), garis: Color(.violet), radius: 24
            )
            .accessibilityLabel(judul)
        }
    }
}
