import SwiftUI
import TeduhCore

/// Stoples yang sedang dibuka. Satu titipan ditanyakan setiap kali.
struct BukaTitipanView: View {
    let sesi: SesiStoples
    let tutup: () -> Void
    let masih: (Titipan) -> Void
    let sudahNggak: (Titipan) -> Void

    var body: some View {
        LayarSesi(
            judul: "\(sesi.jamBuka.jam(di: .current))", silang: true, bawahTergulir: true, tutup: tutup
        ) {
        } isi: {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Waktunya buka titipan").gayaJudul()
                    Text("Kita lihat satu per satu. Berhenti lebih cepat juga boleh.")
                        .font(.body)
                        .foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                ForEach(sesi.titipan) { satu in
                    if satu.id == sesi.kini?.id {
                        pertanyaan(satu)
                    } else {
                        ringkas(satu)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            Spacer(minLength: 12)
            TimelineView(.periodic(from: .now, by: 10)) { konteks in
                BarisInfo(
                    gambar: .ikonClock,
                    teks: Text(
                        "Sisa \(sesi.sisaMenit(pada: konteks.date)) menit. Setelah itu stoplesnya ditutup lagi."
                    ))
            }
            .padding(.horizontal, 28)
        } bawah: {
            Button("Tutup dulu", action: tutup).buttonStyle(.pilGaris)
        }
    }

    private func pertanyaan(_ satu: Titipan) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(satu.isi).font(.title2.weight(.medium)).foregroundStyle(Color(.teksUtama))
            Text("Masih kepikiran?").font(.body.weight(.medium)).foregroundStyle(Color(.diAtasMentega))
            PasanganPil {
                Button("Masih") { masih(satu) }.buttonStyle(.pilTinta)
                Button("Sudah nggak") { sudahNggak(satu) }.buttonStyle(.pilTerang)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(.mentega), in: .rect(cornerRadius: Ukuran.radiusBesar))
        .transition(.opacity)
    }

    private func ringkas(_ satu: Titipan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(satu.isi).font(.body.weight(.semibold)).foregroundStyle(Color(.teksUtama))
            if let hasil = sesi.hasil[satu.id] {
                Text(hasil.nama).font(.body.weight(.medium)).foregroundStyle(Color(.diAtasMint))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .kartu(radius: Ukuran.radiusBesar)
        .accessibilityElement(children: .combine)
        .transition(.opacity)
    }
}

struct PilahTitipanView: View {
    let titipan: Titipan
    let sesi: SesiStoples
    let kembali: () -> Void
    let langkahKecil: () -> Void
    let dibiarkan: () -> Void
    let besok: () -> Void
    let cerita: () -> Void

    var body: some View {
        LayarSesi(judul: "\(sesi.jamBuka.jam(di: .current))", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 12) {
                TimelineView(.periodic(from: .now, by: 10)) { konteks in
                    KertasTitipan(
                        isi: titipan.isi,
                        waktu: String(localized: "Sisa \(sesi.sisaMenit(pada: konteks.date)) menit"))
                }
                Text("Ada yang bisa kamu kerjakan soal ini?")
                    .gayaJudul()
                    .frame(maxWidth: 290, alignment: .leading)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 4)
                PilihanBesar(
                    gambar: .ikonCheck, judul: "Ada, satu langkah kecil",
                    keterangan: "Tulis dan pilih waktunya",
                    warna: Color(.mintLembut), aksi: langkahKecil)
                PilihanBesar(
                    gambar: .ikonCloud, judul: "Di luar kendaliku", keterangan: "Boleh dibiarkan dulu",
                    warna: Color(.langitJurnal), aksi: dibiarkan)
                PilihanBesar(
                    gambar: .ikonJar, judul: "Belum tahu", keterangan: "Titip lagi ke besok", aksi: besok)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            Spacer(minLength: 12)
        } bawah: {
            Button("Cerita ke orang tepercaya", action: cerita).buttonStyle(.pilTenang)
        }
    }
}

struct LangkahKecilTitipanView: View {
    let soal: String
    let kembali: () -> Void
    let selesai: (LangkahKecil) -> Void
    @State private var isi = ""
    @State private var kapan = LangkahKecil.Kapan.malamIni

    var body: some View {
        LayarSesi(judul: "Langkah kecil", bawahTergulir: true, tutup: kembali) {
        } isi: {
            IsianLangkahKecil(soal: soal, isi: $isi, kapan: $kapan)
                .padding(.horizontal, 20)
                .padding(.top, 18)
            Spacer(minLength: 12)
        } bawah: {
            Button("Pakai langkah ini") { LangkahKecil(isi: isi, kapan: kapan).map(selesai) }
                .buttonStyle(.pilTinta)
                .disabled(LangkahKecil(isi: isi, kapan: kapan) == nil)
        }
    }
}
