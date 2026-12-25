import SwiftUI
import TeduhCore

struct TulisTitipanView: View {
    @Binding var isi: String
    let kembali: () -> Void
    let lanjut: () -> Void
    @FocusState private var fokus: Bool

    var body: some View {
        LayarSesi(judul: "Titip khawatir", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Apa yang lagi kepikiran?").gayaJudul().frame(maxWidth: 220, alignment: .leading)
                    Text("Satu kalimat juga cukup.").font(.body).foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 4)
                KolomTulis(
                    judul: "Apa yang lagi kepikiran?", contoh: "Takut lupa bahan presentasi besok",
                    teks: $isi,
                    batas: Titipan.panjangMaksimum, baris: 3...5, tinggi: 120
                )
                .focused($fokus)
                BarisInfo(
                    gambar: .ikonLock,
                    teks: Text("Disimpan di iPhone ini sampai kamu membukanya. AI nggak ikut membaca.")
                )
                .padding(.horizontal, 8)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            Spacer(minLength: 12)
        } bawah: {
            Button("Lanjut pilih jam", action: lanjut)
                .buttonStyle(.pilTinta)
                .disabled(isi.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .onAppear { fokus = true }
    }
}

struct PilihJamView: View {
    @Binding var draf: DrafTitipan
    let kembali: () -> Void
    let lanjut: () -> Void

    var body: some View {
        LayarSesi(judul: "Titip khawatir", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 10) {
                Text("Mau dibuka jam berapa?")
                    .gayaJudul()
                    .frame(maxWidth: 200, alignment: .leading)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 2)
                ForEach(WaktuBuka.allCases, id: \.self) { waktu in
                    if let tanggal = waktu.tanggal(dari: .now) {
                        BarisPilihan(
                            judul: waktu.nama(pada: tanggal), keterangan: "\(tanggal.hariDanJam(dari: .now))",
                            terpilih: draf.jam == .usulan(waktu)
                        ) { pilih(.usulan(waktu)) }
                    }
                }
                BarisPilihan(judul: "Pilih jam sendiri", terpilih: draf.jam == .sendiri) { pilih(.sendiri) }
                if draf.jam == .sendiri {
                    DatePicker("Dibuka", selection: $draf.jamSendiri, in: Date.now...)
                        .font(.body)
                        .foregroundStyle(Color(.teksKedua))
                        .tint(Color(.violet))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .kartu()
                        .transition(.opacity)
                }
                JudulBagian(judul: "Berapa lama?").padding(.top, 10)
                SusunanAlir {
                    ForEach(Titipan.pilihanMenit, id: \.self) { menit in
                        Kepingan(judul: "\(menit) menit", terpilih: draf.menit == menit) {
                            draf.menit = menit
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            Spacer(minLength: 12)
            BarisInfo(
                gambar: .ikonMoon,
                teks: Text("Jam dekat waktu tidur biasanya bikin kepikiran lagi. Sore lebih enak.")
            )
            .padding(.horizontal, 28)
        } bawah: {
            Button("Lanjut", action: lanjut)
                .buttonStyle(.pilTinta)
                .disabled(draf.buka(pada: .now) <= .now)
        }
        .sensoryFeedback(.selection, trigger: draf)
    }

    private func pilih(_ jam: DrafTitipan.Jam) { withAnimation(.pilih) { draf.jam = jam } }
}

struct SaatMunculView: View {
    @Binding var draf: DrafTitipan
    let kembali: () -> Void
    let masukkan: () -> Void
    @FocusState private var fokus: Bool

    var body: some View {
        let buka = draf.buka(pada: .now)
        LayarSesi(judul: "Titip khawatir", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Kalau dia muncul lagi sebelum \(buka.jam(di: .current))?")
                        .gayaJudul()
                        .frame(maxWidth: 270, alignment: .leading)
                    Text("Pilih satu yang gampang dilakukan.")
                        .font(.body)
                        .foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 4)
                pilihan(.bilangNanti, "\(Titipan.SaatMuncul.bilangNanti.nama(buka: buka))")
                pilihan(.halKecil, "\(Titipan.SaatMuncul.halKecil.nama(buka: buka))")
                pilihan(.sebutLima, "\(Titipan.SaatMuncul.sebutLima.nama(buka: buka))")
                pilihan(.sendiri, "Tulis sendiri")
                if draf.muncul == .sendiri {
                    KolomTulis(
                        judul: "Tulis sendiri", contoh: "Contoh: taruh HP dan lihat ke luar",
                        teks: $draf.tulisanMuncul, batas: Bekal.panjangMaksimum, baris: 1...3
                    )
                    .focused($fokus)
                    .transition(.opacity)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            Spacer(minLength: 12)
        } bawah: {
            SusunBekal(
                kalau: String(localized: "pikiran ini muncul lagi,"),
                aku: draf.saatMuncul.map { $0.sambungan(buka: buka) })
            Button(action: masukkan) { LabelPil(judul: "Masukkan ke stoples", gambar: .ikonJar) }
                .buttonStyle(.pilTinta)
                .disabled(draf.saatMuncul == nil)
        }
        .sensoryFeedback(.selection, trigger: draf.muncul)
    }

    private func pilihan(_ satu: DrafTitipan.Muncul, _ judul: LocalizedStringResource) -> some View {
        BarisPilihan(judul: judul, terpilih: draf.muncul == satu) {
            withAnimation(.pilih) { draf.muncul = satu }
            fokus = satu == .sendiri
        }
    }
}
