import SwiftUI
import TeduhCore

struct JamAjakanView: View {
    let tenang: WaktuTenang?
    let kembali: () -> Void
    let pakai: (JamPilihan) -> Void
    @State private var jam: JamPilihan

    init(
        awal: JamPilihan, tenang: WaktuTenang?, kembali: @escaping () -> Void,
        pakai: @escaping (JamPilihan) -> Void
    ) {
        _jam = State(initialValue: awal)
        self.tenang = tenang
        self.kembali = kembali
        self.pakai = pakai
    }

    private var terhalang: Bool { jam.terhalang(tenang) }

    var body: some View {
        LayarSesi(judul: "Jam pilihanku", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(spacing: 16) {
                KepalaAjakan(
                    judul: "Jam berapa biasanya kamu butuh jeda?",
                    keterangan: "Contohnya setelah rapat atau sebelum pulang.")
                HStack(spacing: 0) {
                    ForEach(JamPilihan.Hari.allCases) { satu in
                        tombol(satu)
                        if satu != JamPilihan.Hari.allCases.last { Spacer(minLength: 0) }
                    }
                }
                HStack(spacing: 6) {
                    RodaAngka(judul: "Jam", pilihan: Array(0..<24), nilai: $jam.jam).frame(width: 64)
                    RodaAngka(judul: "Menit", pilihan: JamPilihan.pilihanMenit, nilai: $jam.menit)
                        .frame(width: 64)
                }
                .frame(maxWidth: .infinity)
                .background {
                    RoundedRectangle(cornerRadius: 18).fill(Color(.lavender)).frame(height: 56)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
                .kartu(radius: Ukuran.radiusBesar)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            BarisInfo(
                gambar: terhalang ? .ikonMoon : .ikonBell,
                teks: terhalang
                    ? Text(
                        "Jam ini masuk waktu tenangmu, jadi Teduh nggak akan mengajak. Pilih jam lain, ya.")
                    : Text("Kalau lagi sibuk, lewati saja. Teduh nggak mengulang di hari itu.")
            )
            .contentTransition(.opacity)
            .animation(.pilih, value: terhalang)
            .padding(.horizontal, 8)
            Button("Pakai jam ini") { pakai(jam) }
                .buttonStyle(.pilTinta)
                .disabled(terhalang || jam.hari.isEmpty)
        }
        .sensoryFeedback(.selection, trigger: jam.hari)
    }

    private func tombol(_ satu: JamPilihan.Hari) -> some View {
        let dipilih = jam.hari.contains(satu)
        return Button {
            withAnimation(.pilih) { jam.hari.formSymmetricDifference([satu]) }
        } label: {
            Text(verbatim: satu.huruf)
                .font(.body.weight(.semibold))
                .foregroundStyle(dipilih ? Color(.diAtasTinta) : Color(.teksKedua))
                .frame(width: 44, height: 44)
                .background(dipilih ? Color(.tinta) : Color(.lembut), in: .circle)
        }
        .buttonStyle(.tekan)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel(Text(satu.nama))
        .accessibilityAddTraits(dipilih ? .isSelected : [])
    }
}
