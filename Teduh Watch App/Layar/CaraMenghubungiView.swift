import SwiftUI
import TeduhCore
import WatchKit

struct CaraMenghubungiView: View {
    let orang: OrangTepercaya
    @State private var pesanDibuka = false

    var body: some View {
        if pesanDibuka {
            CekPesanView(orang: orang)
        } else {
            ScrollView {
                VStack(spacing: 6) {
                    Text("Mau lewat apa?").font(.headline).padding(.bottom, 4)
                    NavigationLink(value: Tujuan.telepon(orang)) {
                        LabelIkon(judul: "Telepon", gambar: .ikonPhone)
                    }
                    .buttonStyle(.krem)
                    Button {
                        if let alamat = orang.alamatPesan() {
                            WKApplication.shared().openSystemURL(alamat)
                            pesanDibuka = true
                        }
                    } label: {
                        LabelIkon(judul: "Kirim pesan", gambar: .ikonMessage)
                    }
                    .buttonStyle(.gelap)
                    NavigationLink(value: Tujuan.lokasi(orang)) {
                        LabelIkon(judul: "Bagikan lokasi", gambar: .ikonPin)
                    }
                    .buttonStyle(.gelap)
                    // watchOS tidak memberi tahu aplikasi biasa ada tidaknya jaringan, jadi pengguna yang memilih.
                    NavigationLink("Lagi nggak ada sinyal?", value: Tujuan.belumTerhubung)
                        .buttonStyle(.plain)
                        .font(.footnote)
                        .foregroundStyle(Color(.teksLembut))
                        .frame(maxWidth: .infinity, minHeight: 40)
                }
            }
            .judulJam("\(orang.nama)")
        }
    }
}
