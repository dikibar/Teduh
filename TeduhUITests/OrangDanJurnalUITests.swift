import XCTest

final class OrangDanJurnalUITests: XCTestCase {
    /// Lokasi selalu mulai dari pin, dan satu jam meminta satu persetujuan lagi.
    @MainActor
    func testLokasiSelaluDitanyaUlang() {
        let app = buka("orang")
        XCTAssertTrue(app.buttons["Pesan ke Rani"].waitForExistence(timeout: 10))
        app.buttons["Pesan ke Rani"].tap()
        app.tunggu("Pesannya belum terkirim")
        app.tombol(berawalan: "Lokasi tidak disertakan").tap()
        app.tunggu("Kirim lokasimu ke Rani?")
        XCTAssertTrue(app.tombol(berawalan: "Pin sekali kirim").isSelected)
        app.tombol(berawalan: "Lokasi langsung").tap()
        app.buttons["Lanjut"].tap()
        app.tunggu("Rani bisa mengikuti lokasimu selama 1 jam")
        app.buttons["Pakai pin sekali kirim"].tap()
        app.tunggu("Kirim lokasimu ke Rani?")
        XCTAssertTrue(app.tombol(berawalan: "Pin sekali kirim").isSelected)
    }

    @MainActor
    func testTanpaKoneksiDitawariPesanTanpaLokasi() {
        let app = buka("lokasiLuring")
        XCTAssertTrue(app.buttons["Lanjut ke Pesan"].waitForExistence(timeout: 10))
        app.buttons["Lanjut ke Pesan"].tap()
        app.tunggu("Lokasimu belum ketemu")
        app.buttons["Batal"].tap()
        app.tunggu("Hubungi Rani")
    }

    @MainActor
    func testPesanOrangBisaDiubahDanDihapus() {
        let app = buka("orang")
        XCTAssertTrue(app.buttons["Ubah pesan untuk Dimas"].waitForExistence(timeout: 10))
        app.buttons["Ubah pesan untuk Dimas"].tap()
        app.buttons["Aku mau cerita"].tap()
        app.buttons["Simpan pesan"].tap()
        XCTAssertEqual(
            app.buttons["Ubah pesan untuk Dimas"].value as? String,
            "Aku mau cerita. Kabari aku kalau kamu lagi longgar, ya.")
        app.buttons["Ubah pesan untuk Dimas"].tap()
        app.buttons["Hapus dari daftar"].tap()
        XCTAssertTrue(app.buttons["Hapus"].firstMatch.waitForExistence(timeout: 5))
        app.buttons["Hapus"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Pesan ke Rani"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Pesan ke Dimas"].exists)
    }

    /// Pemilih kontak milik sistem terbuka tanpa meminta izin.
    @MainActor
    func testPemilihKontakTerbuka() {
        let app = buka("orangKosong")
        XCTAssertTrue(app.buttons["Pilih dari Kontak"].waitForExistence(timeout: 10))
        app.buttons["Pilih dari Kontak"].tap()
        // Isi pemilih berjalan di proses lain, jadi cukup dipastikan tombol Teduh tertutup.
        let tertutup = expectation(
            for: NSPredicate(format: "isHittable == false"), evaluatedWith: app.buttons["Pilih dari Kontak"])
        wait(for: [tertutup], timeout: 8)
    }

    @MainActor
    private func tulis(_ app: XCUIApplication, _ teks: String) {
        let kolom = app.descendants(matching: .any).matching(
            NSPredicate(
                format: "elementType IN %@", [XCUIElement.ElementType.textView, .textField].map(\.rawValue))
        ).firstMatch
        XCTAssertTrue(kolom.waitForExistence(timeout: 5))
        kolom.tap()
        kolom.typeText(teks)
    }

    @MainActor
    func testJurnalDisimpanDibacaLaluDihapus() {
        let app = buka()
        app.buttons["Latihan"].firstMatch.tap()
        let kartu = app.tombol(berawalan: "Jurnal terpandu")
        XCTAssertTrue(kartu.waitForExistence(timeout: 10))
        for _ in 0..<4 where !kartu.isHittable { app.swipeUp() }
        kartu.tap()
        app.ketukYangTerlihat(berawalan: "Tulis bebas")
        app.ketukYangTerlihat("Mulai menulis")
        XCTAssertFalse(app.buttons["Lihat jurnal tersimpan"].exists)
        tulis(app, "Rapat besok")
        app.buttons["Lanjut"].tap()
        app.tunggu("Bagian mana yang paling membuatmu khawatir?")
        app.buttons["Lewati pertanyaan"].tap()
        tulis(app, "Tiga poin")
        app.buttons["Selesai dulu"].tap()
        app.tunggu("Tulisannya mau disimpan?")
        app.tunggu("Tiga poin")
        app.buttons["Simpan di iPhone"].tap()
        app.tunggu("Tersimpan di iPhone ini")
        app.ketukYangTerlihat("Kembali")
        app.ketukYangTerlihat("Profil")
        app.tombol(berawalan: "Jurnal tersimpan").tap()
        let baris = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Rapat besok'")).firstMatch
        XCTAssertTrue(baris.waitForExistence(timeout: 5))
        baris.tap()
        app.tunggu("Tiga poin")
        app.buttons["Hapus jurnal"].firstMatch.tap()
        app.tunggu("tidak bisa dikembalikan")
        app.ketukYangTerlihat("Hapus jurnal")
        app.tunggu("Belum ada jurnal yang kamu simpan.")
    }

    @MainActor
    func testJurnalTanpaMenyimpanTidakTertinggal() {
        let app = buka()
        app.buttons["Latihan"].firstMatch.tap()
        let kartu = app.tombol(berawalan: "Jurnal terpandu")
        XCTAssertTrue(kartu.waitForExistence(timeout: 10))
        for _ in 0..<4 where !kartu.isHittable { app.swipeUp() }
        kartu.tap()
        app.ketukYangTerlihat(berawalan: "Tulis bebas")
        app.ketukYangTerlihat("Mulai menulis")
        tulis(app, "Tidak untuk disimpan")
        app.buttons["Selesai dulu"].tap()
        XCTAssertTrue(app.buttons["Selesai tanpa menyimpan"].waitForExistence(timeout: 5))
        app.buttons["Selesai tanpa menyimpan"].tap()
        app.ketukYangTerlihat("Profil")
        app.tombol(berawalan: "Jurnal tersimpan").tap()
        app.tunggu("Belum ada jurnal yang kamu simpan.")
    }

    @MainActor
    func testMenutupJurnalMemberiTahuTulisanHilang() {
        let app = buka("jurnalSimpan")
        XCTAssertTrue(app.buttons["Selesai tanpa menyimpan"].waitForExistence(timeout: 10))
        app.ketukYangTerlihat("Kembali")
        app.ketukYangTerlihat("Tutup")
        XCTAssertTrue(app.buttons["Keluar"].firstMatch.waitForExistence(timeout: 5))
        app.tunggu("Tulisan di sesi ini akan hilang.")
    }

    /// Tanpa internet, telepon dan SMS sering tetap jalan.
    @MainActor
    func testOrangTepercayaTetapTerbukaTanpaInternet() {
        let app = buka("berandaLuring")
        XCTAssertTrue(app.buttons["Latihan"].firstMatch.waitForExistence(timeout: 10))
        app.buttons["Latihan"].firstMatch.tap()
        let orang = app.tombol(berawalan: "Orang tepercaya")
        XCTAssertTrue(orang.waitForExistence(timeout: 10))
        for _ in 0..<4 where !orang.isHittable { app.swipeUp() }
        orang.tap()
        app.tunggu("Mau ngobrol sama siapa?")
    }

    /// Kembali menulis dari layar simpan tidak boleh membuang tulisan baru.
    @MainActor
    func testTulisanTambahanSetelahKembaliTidakHilang() {
        let app = buka("jurnalSimpan")
        app.tunggu("Tulisannya mau disimpan?")
        app.ketukYangTerlihat("Kembali")
        let kolom = app.descendants(matching: .any).matching(
            NSPredicate(
                format: "elementType IN %@", [XCUIElement.ElementType.textView, .textField].map(\.rawValue))
        ).firstMatch
        XCTAssertTrue(kolom.waitForExistence(timeout: 5))
        kolom.tap()
        kolom.typeText("Tambahan baru")
        app.ketukYangTerlihat("Selesai dulu")
        app.tunggu("Tulisannya mau disimpan?")
        XCTAssertTrue(
            app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Tambahan baru'")).firstMatch
                .waitForExistence(timeout: 5))
    }

    /// Dari khawatir ke satu hal kecil, lalu sisanya dititipkan tanpa kehilangan hasil jurnalnya.
    @MainActor
    func testJurnalTerarahSampaiHasilLaluDititipkan() {
        let app = buka("jurnalPilih")
        XCTAssertTrue(app.tombol(berawalan: "Dipandu tiga langkah").waitForExistence(timeout: 10))
        app.tombol(berawalan: "Dipandu tiga langkah").tap()
        app.tunggu("Apa yang lagi kamu khawatirkan?")
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        app.typeText("Takut lupa. Takut bosan")
        app.ketukYangTerlihat("Lanjut")
        app.ketukYangTerlihat("Takut bosan")
        app.ketukYangTerlihat("Lanjut")
        app.tunggu("Buat “takut lupa”.")
        tulis(app, "Tulis poin")
        app.ketukYangTerlihat("Lihat hasilnya")
        app.tunggu("Boleh dibiarkan dulu")
        app.tunggu("Tulis poin")
        app.ketukYangTerlihat("Titip sisanya")
        XCTAssertTrue(app.buttons["Lanjut pilih jam"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.kolomTulis.value as? String, "Takut bosan")
        app.ketukYangTerlihat("Kembali")
        app.ketukYangTerlihat("Simpan di iPhone")
        app.tunggu("Tersimpan di iPhone ini")
        XCTAssertTrue(
            app.buttons.matching(NSPredicate(format: "label CONTAINS 'Takut lupa'")).firstMatch
                .waitForExistence(timeout: 5))
    }
}
