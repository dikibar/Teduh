import SwiftUI
import TeduhCore

/// Tanda yang perlu diperiksa dokter. Teduh tidak menilai; pengguna yang mencocokkan sendiri.
struct CekBadanView: View {
    let kembali: () -> Void
    let telepon: () -> Void
    let orang: () -> Void
    let temani: () -> Void

    var body: some View {
        LayarSesi(judul: "Cek dulu badanmu", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 16) {
                Text("Telepon 119 sekarang kalau kamu merasakan ini").gayaJudul()
                VStack(alignment: .leading, spacing: 0) {
                    tanda("Dada nyeri atau seperti ditekan")
                    tanda("Nyerinya sampai ke lengan, leher, rahang, atau punggung")
                    tanda("Sesak berat, keringat dingin, atau mau pingsan")
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(Color(.mawar), in: .rect(cornerRadius: Ukuran.radiusBesar))
                HStack(alignment: .top, spacing: 12) {
                    Image(.ikonInfo)
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(Color(.diAtasLavender))
                        .accessibilityHidden(true)
                    Text(
                        "Panik dan serangan jantung bisa terasa mirip, dan Teduh nggak bisa membedakannya. Kalau ragu atau ini pertama kali, periksa dulu."
                    )
                    .font(.body)
                    .foregroundStyle(Color(.teksKedua))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            Spacer(minLength: 12)
        } bawah: {
            Button(action: telepon) { LabelPil(judul: "Telepon 119", gambar: .ikonPhone) }
                .buttonStyle(.pilTinta)
            Button("Minta orang dekat menemani", action: orang).buttonStyle(.pilGaris)
            Button("Nggak ada yang cocok, temani aku", action: temani).buttonStyle(.pilTenang)
        }
    }

    private func tanda(_ teks: LocalizedStringResource) -> some View {
        HStack(spacing: 14) {
            Image(.ikonMedic)
                .resizable()
                .frame(width: 22, height: 22)
                .foregroundStyle(Color(.diAtasMawar))
                .accessibilityHidden(true)
            Text(teks)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color(.teksUtama))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
    }
}

struct CariBantuanView: View {
    let orang: OrangTepercaya?
    let kembali: () -> Void
    let healing: () -> Void
    let hubungi: () -> Void
    let darurat: () -> Void
    let peta: () -> Void

    var body: some View {
        LayarSesi(judul: "Cari bantuan", bawahTergulir: true, tutup: kembali) {
        } isi: {
            VStack(alignment: .leading, spacing: 10) {
                Text("Mau bicara dengan siapa?").gayaJudul().padding(.bottom, 10)
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Konselor Healing119")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color(.teksUtama))
                        Text("Layanan Kemenkes. Gratis, 24 jam.")
                            .font(.subheadline)
                            .foregroundStyle(Color(.diAtasLavender))
                    }
                    Button(action: healing) { LabelPil(judul: "Telepon 119 ext. 8", gambar: .ikonPhone) }
                        .buttonStyle(.pilTinta)
                }
                .padding(18)
                .background(Color(.lavender), in: .rect(cornerRadius: Ukuran.radiusBesar))
                pilihan(
                    .ikonHeart, orang.map { "\($0.nama)" } ?? "Orang tepercaya",
                    orang?.keteranganPesan ?? "Pilih dari kontakmu", hubungi)
                pilihan(.ikonMedic, "Darurat medis, 119", "Ambulans dan gawat darurat", darurat)
                pilihan(.ikonPin, "IGD terdekat", "Buka aplikasi Peta", peta)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            Spacer(minLength: 12)
        } bawah: {
            Text("Kalau belum tersambung, coba lagi atau hubungi orang di dekatmu.")
                .gayaKeterangan()
                .multilineTextAlignment(.center)
                .frame(maxWidth: 260)
                .padding(.bottom, 8)
        }
    }

    private func pilihan(
        _ gambar: ImageResource, _ judul: LocalizedStringResource, _ keterangan: LocalizedStringResource,
        _ aksi: @escaping () -> Void
    ) -> some View {
        PilihanBesar(
            gambar: gambar, judul: judul, keterangan: keterangan, warna: Color(.latarTeduh),
            lencana: Color(.lavender), aksi: aksi)
    }
}

struct LembarHealing: View {
    let telepon: () -> Void
    let batal: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            TokohHidup(tokoh: .orang, lebar: 126).accessibilityHidden(true)
            JudulTengah(
                judul: Text("Telepon Healing119?"),
                keterangan: Text("Yang mengangkat konselor, bukan Teduh."))
            VStack(alignment: .leading, spacing: 6) {
                Text("Bingung mulai dari mana? Baca ini saja")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color(.diAtasMentega))
                Text("“Halo, aku lagi panik dan butuh teman bicara.”")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color(.teksUtama))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(Color(.mentega), in: .rect(cornerRadius: Ukuran.radiusBaris))
            VStack(spacing: 12) {
                Button(action: telepon) { LabelPil(judul: "Buka Telepon", gambar: .ikonPhone) }
                    .buttonStyle(.pilTinta)
                Button("Batal", action: batal).buttonStyle(.pilGaris)
            }
            .padding(.top, 24)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
