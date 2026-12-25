#if DEBUG
    import SwiftUI

    /// Hanya sampel yang terbukti berada di dalam interval tidur (R5).
    struct RingkasanNapasTidur: Equatable {
        let tanggal: Date
        let terendah: Double
        let tertinggi: Double
        let jumlahSampel: Int
    }

    struct TidurView: View {
        let ringkasan: RingkasanNapasTidur?
        @State private var angkaTerbuka = false

        var body: some View {
            List {
                if let ringkasan {
                    Section {
                        if angkaTerbuka {
                            IsiNapasTidur(ringkasan: ringkasan)
                            Button("Sembunyikan angka") { angkaTerbuka = false }
                        } else {
                            Button("Lihat laju napas") { angkaTerbuka = true }
                        }
                    } header: {
                        Text("Tidur terakhir, \(ringkasan.tanggal, format: .dateTime.day().month(.wide))")
                            .foregroundStyle(Color(.teksKedua))
                    } footer: {
                        Text("Diukur Apple Watch saat kamu tidur, bukan saat kamu menandai momen.")
                            .foregroundStyle(Color(.teksKedua))
                    }
                    .listRowBackground(Color(.kartuTeduh))
                }
            }
            .latarTeduh()
            .overlay {
                if ringkasan == nil { TidurKosong() }
            }
            .navigationTitle("Tidur")
        }
    }

    private struct IsiNapasTidur: View {
        let ringkasan: RingkasanNapasTidur

        var body: some View {
            LabeledContent("Laju napas") {
                if ringkasan.jumlahSampel == 1 {
                    Text(
                        "\(ringkasan.terendah, format: .number.precision(.fractionLength(0...1))) kali/menit")
                } else {
                    Text(
                        "\(ringkasan.terendah, format: .number.precision(.fractionLength(0...1)))–\(ringkasan.tertinggi, format: .number.precision(.fractionLength(0...1))) kali/menit"
                    )
                }
            }
            LabeledContent("Jumlah sampel") {
                Text(ringkasan.jumlahSampel, format: .number)
            }
        }
    }

    private struct TidurKosong: View {
        var body: some View {
            ContentUnavailableView {
                Label("Belum ada data tidur", systemImage: "bed.double")
            } description: {
                Text("Laju napas muncul di sini bila Apple Watch mencatatnya saat kamu tidur.")
            }
        }
    }

    #Preview("Kosong") {
        NavigationStack { TidurView(ringkasan: nil) }
    }
#endif
