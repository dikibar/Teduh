#!/bin/bash
# Menjaga batas lapisan di Dokumen/Rancangan-Sistem.md bagian 3. Gagal bila ada pelanggaran.
cd "$(dirname "$0")/.." || exit 1
gagal=0

# larang <alasan> <pola> <folder atau berkas...>
larang() {
    local alasan=$1 pola=$2; shift 2
    local hasil
    hasil=$(grep -rnE --include='*.swift' -- "$pola" "$@")
    # Selain 0 dan 1 berarti foldernya tidak ada, jadi tidak ada yang benar-benar diperiksa.
    if [ $? -gt 1 ]; then hasil="Tidak bisa membaca: $*"; fi
    if [ -n "$hasil" ]; then
        printf '\n%s\n%s\n' "$alasan" "$hasil"
        gagal=1
    fi
}

domain=Packages/TeduhCore/Sources/TeduhCore
aplikasi=Packages/TeduhCore/Sources/TeduhAplikasi
tampilan=(Teduh/Layar Teduh/Komponen "Teduh Watch App/Layar")
semua=(Teduh "Teduh Watch App" Bersama Packages/TeduhCore/Sources)

larang "Domain hanya boleh mengimpor Foundation:" \
    '^ *(@[A-Za-z]+ )?import ([A-EG-Z]|F[^o])' "$domain"
larang "Domain tidak menyentuh berkas atau pengaturan perangkat:" \
    'FileManager|UserDefaults|Data\(contentsOf' "$domain"
larang "Aplikasi hanya boleh mengimpor Foundation, Observation, dan TeduhCore:" \
    '^ *import ([A-EG-NP-SU-Z]|F[^o]|O[^b]|T[^e]|TeduhA)' "$aplikasi"
larang "Domain dan Aplikasi tidak memuat teks untuk pengguna:" \
    'LocalizedString|String\(localized' "$domain" "$aplikasi"
larang "Tampilan tidak mengenal HealthKit, WatchConnectivity, atau berkas:" \
    'import (HealthKit|WatchConnectivity)|FileManager|Laci\(' "${tampilan[@]}"
larang "Tampilan menerima datanya dari Environment, bukan dari perakit atau adaptor:" \
    '\bInti(Jam)?\.|PembacaHealthKit|PenyampaiNotifikasi|PenghubungWatch' "${tampilan[@]}"
larang "Satu hari tidak selalu 24 jam. Pakai Calendar.teduh:" \
    '86_?400|24 \* (60|3600)' "${semua[@]}"
larang "Kesalahan tidak boleh ditelan dengan catch kosong:" \
    'catch *\{ *\}' "${semua[@]}"

[ $gagal -eq 0 ] && echo "Batas lapisan terjaga."
exit $gagal
