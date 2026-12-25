import SwiftUI
import TeduhCore

struct AwalPanikView: View {
    let orang: OrangTepercaya?
    let tutup: () -> Void
    let temani: () -> Void
    let hubungi: () -> Void
    let bantuan: () -> Void
    let cekBadan: () -> Void

    var body: some View {
        LayarAdegan(
            judul: Text("Aku temani, ya"), keterangan: Text("Nggak perlu ngapa-ngapain dulu."), tutup: tutup
        ) {
        } bawah: {
            Button("Temani aku di sini", action: temani).buttonStyle(.pilTinta)
            PasanganPil(jarak: 10) {
                Button(action: hubungi) {
                    LabelPil(judul: orang.map { "Hubungi \($0.nama)" } ?? "Hubungi orang", gambar: .ikonPhone)
                }
                Button(action: bantuan) { LabelPil(judul: "Cari bantuan", gambar: .ikonUsers) }
            }
            .buttonStyle(.pilTerang)
            Button(action: cekBadan) {
                LabelPil(judul: "Dada sakit atau baru pertama kali?", gambar: .ikonMedic)
            }
            .buttonStyle(.pilTerang)
        }
    }
}

struct TemaniView: View {
    let cara: SesiTemani.Cara
    let tutup: () -> Void
    let lanjut: () -> Void
    let ganti: () -> Void
    let cukup: () -> Void

    var body: some View {
        LayarAdegan(judul: Text(judul), keterangan: keterangan.map { Text($0) }, tutup: tutup) {
        } bawah: {
            if case .bekal(let bekal) = cara {
                SusunBekal(bekal: bekal)
                Button("Coba ini", action: lanjut).buttonStyle(.pilTinta)
                Button("Lewati", action: ganti).buttonStyle(.pilTerang)
            } else {
                Button("Lanjut", action: lanjut).buttonStyle(.pilTinta)
                PasanganPil(jarak: 10) {
                    Button("Ganti cara", action: ganti)
                    Button("Sudah cukup", action: cukup)
                }
                .buttonStyle(.pilTerang)
            }
        }
    }

    private var judul: LocalizedStringResource {
        switch cara {
        case .lihat: "Lihat satu benda di dekatmu"
        case .lantai: "Tempelkan kakimu ke lantai"
        case .bekal: "Kamu pernah menyiapkan ini"
        }
    }

    private var keterangan: LocalizedStringResource? {
        switch cara {
        case .lihat: "Apa warnanya? Nggak perlu dijawab."
        case .lantai: "Rasakan lantainya menahan kamu."
        case .bekal: nil
        }
    }
}

struct RasanyaView: View {
    let tutup: () -> Void
    let mendingan: () -> Void
    let sama: () -> Void
    let berat: () -> Void

    var body: some View {
        LayarAdegan(
            judul: Text("Gimana rasanya sekarang?"), keterangan: Text("Apa pun jawabannya, nggak apa-apa."),
            tutup: tutup
        ) {
        } bawah: {
            Group {
                Button("Mulai mendingan", action: mendingan)
                Button("Masih sama", action: sama)
                Button("Makin berat", action: berat)
            }
            .buttonStyle(.pilTerang)
        }
    }
}

struct MendinganView: View {
    let dicoba: SesiTemani.Cara?
    let tutup: () -> Void
    /// `nil` bila tidak ada yang bisa dijadikan bekal baru.
    let simpan: (() -> Void)?

    var body: some View {
        LayarAdegan(
            judul: Text("Boleh duduk sebentar"), keterangan: Text("Nggak perlu buru-buru lanjut."),
            tutup: tutup
        ) {
        } bawah: {
            if let dicoba {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tadi kamu mencoba").gayaKeterangan()
                    Text(dicoba.nama).font(.body.weight(.semibold)).foregroundStyle(Color(.teksUtama))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.vertical, 18)
                .background(Color(.latarTeduh), in: .rect(cornerRadius: Ukuran.radiusSorotan))
                .accessibilityElement(children: .combine)
            }
            if let simpan {
                Button(action: simpan) { LabelPil(judul: "Simpan jadi bekal", gambar: .ikonRantang) }
                    .buttonStyle(.pilTinta)
            }
            Button("Selesai", action: tutup).buttonStyle(.pilTerang)
        }
    }
}

struct BeratView: View {
    let orang: OrangTepercaya?
    let tutup: () -> Void
    let telepon: () -> Void
    let hubungi: () -> Void
    let cekBadan: () -> Void

    var body: some View {
        LayarAdegan(
            judul: Text("Kamu nggak harus sendirian"),
            keterangan: Text("Mau aku bantu hubungi seseorang?"), tutup: tutup
        ) {
        } bawah: {
            PilihanBesar(
                gambar: .ikonPhone, judul: "Telepon Healing119", keterangan: "119 ext. 8, gratis 24 jam",
                warna: Color(.latarTeduh), lencana: Color(.lavender), aksi: telepon)
            PilihanBesar(
                gambar: .ikonHeart, judul: orang.map { "Hubungi \($0.nama)" } ?? "Hubungi orang dekat",
                keterangan: orang?.keteranganPesan ?? "Pilih dari kontakmu", warna: Color(.latarTeduh),
                lencana: Color(.lavender), aksi: hubungi)
            Button(action: cekBadan) {
                LabelPil(judul: "Badanku terasa nggak beres", gambar: .ikonMedic)
            }
            .buttonStyle(.pilTerang)
        }
    }
}

extension SesiTemani.Cara {
    var nama: String {
        switch self {
        case .lihat: Bekal.Tindakan.lihatBenda.nama
        case .lantai: Bekal.Tindakan.rasakanLantai.nama
        case .bekal(let bekal): bekal.aku.nama
        }
    }
}

extension OrangTepercaya {
    /// Contoh: "Kakak. Pesannya sudah siap."
    var keteranganPesan: LocalizedStringResource {
        switch (hubungan.isEmpty, pesan.isEmpty) {
        case (false, false): "\(hubungan). Pesannya sudah siap."
        case (true, false): "Pesannya sudah siap"
        case (false, true): "\(hubungan)"
        case (true, true): "Kirim pesan atau telepon"
        }
    }
}
