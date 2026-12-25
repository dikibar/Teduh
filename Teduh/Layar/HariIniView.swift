import SwiftUI
import TeduhCore

/// Mulai latihan dan daftar momen hari ini. Data diisi oleh penyimpanan di Langkah 5.
struct HariIniView: View {
    let momen: [Momen]
    let sekarang: Date
    let sinkronTerakhir: Date?
    let tidur: RingkasanNapasTidur?
    let mulai: (Aktivitas) -> Void

    private var momenHariIni: [Momen] {
        let kalender = Calendar.teduh
        return momen.filter { kalender.tanggal($0) == kalender.tanggal(sekarang) }.sorted {
            $0.waktu > $1.waktu
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    JudulLayar(
                        judul: "Hari ini",
                        keterangan: Text(sekarang, format: .dateTime.weekday(.wide).day().month(.wide))
                    )
                    .padding(.leading, 8)
                    .padding(.bottom, 4)
                    DaftarLatihan(mulai: mulai)
                    JudulBagian(judul: "Momenmu")
                        .padding(.top, 6)
                    if momenHariIni.isEmpty {
                        MomenKosong()
                    } else {
                        DaftarMomen(momen: momenHariIni)
                    }
                    if momen.count > momenHariIni.count {
                        NavigationLink("Lihat momen sebelumnya") { RiwayatView(momen: momen) }
                            .font(.callout.weight(.medium))
                            .frame(minHeight: 44)
                            .padding(.leading, 4)
                    }
                    if let sinkronTerakhir {
                        Text("Terakhir sinkron pukul \(sinkronTerakhir, format: .dateTime.hour().minute())")
                            .font(.footnote)
                            .foregroundStyle(Color(.teksKedua))
                            .padding(.leading, 4)
                    }
                    BarisTidur(ringkasan: tidur)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
            }
            .background(Color(.latarTeduh))
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: Momen.self) { satu in
                // Langkah 6 menggantinya dengan pembacaan HealthKit.
                DetailMomenView(momen: satu, detak: .kosong)
            }
        }
    }
}

private struct MomenKosong: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Belum ada momen")
                .font(.headline)
                .foregroundStyle(Color(.teksUtama))
            Text("Momen yang kamu tandai di Apple Watch akan muncul di sini.")
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .kartu()
    }
}

struct DaftarMomen: View {
    let momen: [Momen]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(momen) { satu in
                NavigationLink(value: satu) {
                    BarisMomen(waktu: satu.waktu, zona: satu.zonaWaktu, sesi: satu.sesi)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct BarisMomen: View {
    let waktu: Date
    let zona: TimeZone
    let sesi: Sesi?

    var body: some View {
        HStack(spacing: 14) {
            Lencana(
                gambar: Image(systemName: sesi?.aktivitas.ikon ?? "bookmark"),
                gaya: sesi?.aktivitas.gayaLencana ?? .lembut)
            VStack(alignment: .leading, spacing: 2) {
                Text(waktu.jam(di: zona))
                    .font(.headline)
                    .monospacedDigit()
                    .foregroundStyle(Color(.teksUtama))
                Group {
                    if let sesi {
                        Text(sesi.aktivitas.nama)
                    } else {
                        Text("Ditandai saja")
                    }
                    if sesi?.status == .terputus {
                        Text("Berhenti lebih awal")
                    } else if let respons = sesi?.respons, respons != .dilewati {
                        Text(respons.nama)
                    }
                }
                .font(.subheadline)
                .foregroundStyle(Color(.teksKedua))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            TandaBuka()
        }
        .padding(.leading, 16)
        .padding(.trailing, 10)
        .padding(.vertical, 12)
        .kartu()
        .accessibilityElement(children: .combine)
    }
}

private struct BarisTidur: View {
    let ringkasan: RingkasanNapasTidur?

    var body: some View {
        NavigationLink {
            TidurView(ringkasan: ringkasan)
        } label: {
            HStack(spacing: 14) {
                Lencana(gambar: Image(systemName: "bed.double"), gaya: .lavender)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Tidur")
                        .font(.headline)
                        .foregroundStyle(Color(.teksUtama))
                    Text("Laju napas saat kamu tidur")
                        .font(.subheadline)
                        .foregroundStyle(Color(.teksKedua))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                TandaBuka()
            }
            .padding(.leading, 16)
            .padding(.trailing, 10)
            .padding(.vertical, 12)
            .kartu()
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
    }
}

#Preview("Kosong") {
    HariIniView(momen: [], sekarang: .now, sinkronTerakhir: nil, tidur: nil) { _ in }
}
