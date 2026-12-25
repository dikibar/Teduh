import SwiftUI
import TeduhCore

/// Dibuka dari notifikasi. Angkanya tertutup sampai pengguna memilih melihatnya, lengkap dengan waktu ukur.
struct KenapaDiajakView: View {
    @Environment(\.dynamicTypeSize) private var ukuranTeks
    let ajakan: Ajakan
    var sekarang = Date.now
    let tutup: () -> Void
    let mulai: (Aktivitas) -> Void
    let pilihLain: () -> Void
    let matikan: () -> Void
    @State var angkaTerbuka = false

    var body: some View {
        LayarSesi(judul: "Kenapa diajak?", silang: true, bawahTergulir: true, tutup: tutup) {
        } isi: {
            VStack(alignment: .leading, spacing: 14) {
                if !ukuranTeks.isAccessibilitySize {
                    TokohHidup(tokoh: ajakan.aktivitas.karakter, lebar: 180)
                        .scaleEffect(angkaTerbuka ? 0.73 : 1)
                        .frame(maxWidth: .infinity)
                        .frame(height: angkaTerbuka ? 150 : 210)
                        .background(
                            ajakan.aktivitas.gayaLencana.warnaLatar,
                            in: .rect(cornerRadius: Ukuran.radiusBesar)
                        )
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 6) {
                    judul.gayaJudul().frame(maxWidth: 300, alignment: .leading)
                    penjelasan.font(.body).foregroundStyle(Color(.teksKedua))
                }
                .padding(.horizontal, 8)
                AngkaSaatDiukur(
                    ajakan: ajakan, terdahulu: ajakan.terdahulu(pada: sekarang), terbuka: $angkaTerbuka)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            Spacer(minLength: 0)
        } bawah: {
            Button {
                mulai(ajakan.aktivitas)
            } label: {
                LabelPil(judul: "Mulai \(String(localized: ajakan.aktivitas.nama))", gambar: .ikonPlay)
            }
            .buttonStyle(.pilTinta)
            PasanganPil {
                Button("Pilih yang lain", action: pilihLain)
                Button("Aku baik-baik saja", action: tutup)
            }
            .buttonStyle(.pilGaris)
            Button("Matikan ajakan dari detak", action: matikan).buttonStyle(.pilTenang)
        }
    }

    private var judul: Text {
        ajakan.pola == nil
            ? Text("Teduh masih mengenal polamu") : Text("Detakmu sempat naik saat kamu diam")
    }

    private var penjelasan: Text {
        ajakan.pola == nil
            ? Text("Jadi detakmu belum bisa dibandingkan. Latihannya tetap bisa kamu mulai.")
            : Text("Penyebabnya bisa macam-macam, dan Teduh nggak tahu pastinya. Kamu sendiri gimana?")
    }
}

/// Kartu yang dibuka dengan sengaja. Selama tertutup, VoiceOver juga tidak membaca angkanya.
private struct AngkaSaatDiukur: View {
    @ScaledMetric(relativeTo: .largeTitle) private var ukuranAngka = 36.0
    let ajakan: Ajakan
    let terdahulu: Bool
    @Binding var terbuka: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.geser) { terbuka.toggle() }
            } label: {
                HStack(spacing: 12) {
                    Image(.ikonPulse).resizable().frame(width: 22, height: 22)
                        .foregroundStyle(Color(.diAtasLavender))
                    Text(terbuka ? "Angka saat diukur" : "Lihat angkanya")
                        .font(.body.weight(.semibold))
                        .contentTransition(.opacity)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(.ikonChevronDown).resizable().frame(width: 20, height: 20)
                        .rotationEffect(.degrees(terbuka ? -180 : 0))
                }
                .foregroundStyle(Color(.teksUtama))
                .frame(minHeight: 58)
                .contentShape(.rect)
            }
            .buttonStyle(.tekan)
            .accessibilityValue(terbuka ? Text("Terbuka") : Text("Tertutup"))
            if terbuka { angka.padding(.bottom, 18).transition(.opacity) }
        }
        .padding(.horizontal, 19)
        .clipShape(.rect(cornerRadius: Ukuran.radiusSorotan))
        .kartu(radius: Ukuran.radiusSorotan)
    }

    private var angka: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(ajakan.bpm, format: .number)
                    .font(.system(size: min(ukuranAngka, 72), weight: .bold))
                    .foregroundStyle(terdahulu ? Color(.teksKedua) : Color(.teksUtama))
                Text("bpm, diukur \(ajakan.waktuUkur.jam(di: .current))")
                    .font(.body)
                    .foregroundStyle(Color(.teksKedua))
            }
            .accessibilityElement(children: .combine)
            GarisPola(bpm: ajakan.bpm, pola: ajakan.pola, terdahulu: terdahulu)
            Group {
                if let pola = ajakan.pola {
                    Text("Biasanya saat diam \(pola.rentang) bpm. Ini bukan diagnosis.")
                } else {
                    Text("Pola pribadi belum tersedia.")
                }
            }
            .gayaKeterangan()
            if terdahulu {
                Text("Diukur beberapa waktu lalu, jadi mungkin sudah beda dengan keadaanmu sekarang.")
                    .font(.subheadline)
                    .foregroundStyle(Color(.diAtasMentega))
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Letak angka terhadap pola pribadi. Skala tetap 60–100, melebar hanya bila angkanya di luar itu.
private struct GarisPola: View {
    let bpm: Int
    let pola: PolaPribadi?
    let terdahulu: Bool

    private var skala: ClosedRange<Double> {
        Double(min(60, (pola?.bawah ?? 60) - 4, bpm - 4))...Double(max(100, (pola?.atas ?? 100) + 4, bpm + 4))
    }

    var body: some View {
        GeometryReader { ruang in
            let x = { (nilai: Int) in
                (Double(nilai) - skala.lowerBound) / (skala.upperBound - skala.lowerBound) * ruang.size.width
            }
            ZStack(alignment: .topLeading) {
                Capsule().strokeBorder(Color(.garisGrafik)).frame(height: 14)
                if let pola {
                    Capsule().fill(Color(.batangMembantu))
                        .frame(width: max(14, x(pola.atas) - x(pola.bawah)), height: 14)
                        .offset(x: x(pola.bawah))
                    label(
                        pola.rentang, Color(.diAtasMint),
                        di: (x(pola.bawah) + x(pola.atas)) / 2)
                } else {
                    Capsule().fill(Color(.kosong))
                        .strokeBorder(Color(.garisPutus), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        .frame(width: ruang.size.width * 0.3, height: 14)
                        .offset(x: ruang.size.width * 0.2)
                }
                Circle().fill(terdahulu ? Color(.garisTombol) : Color(.violet))
                    .strokeBorder(Color(.kartuTeduh), lineWidth: 3)
                    .frame(width: 24, height: 24)
                    .position(x: x(bpm), y: 7)
                label("\(bpm)", terdahulu ? Color(.teksKedua) : Color(.diAtasLavender), di: x(bpm))
            }
        }
        .frame(height: 40)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        // Isinya sudah tertulis di atas dan di bawah garis.
        .accessibilityHidden(true)
    }

    private func label(_ teks: String, _ warna: Color, di x: CGFloat) -> some View {
        Text(verbatim: teks).font(.footnote.weight(.semibold)).foregroundStyle(warna).fixedSize().position(
            x: x, y: 32)
    }
}
