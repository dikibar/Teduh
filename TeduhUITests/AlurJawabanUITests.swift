import XCTest

final class AlurJawabanUITests: XCTestCase {
    @MainActor
    private func jawab(_ app: XCUIApplication, _ pilihan: String, nomor: Int) {
        XCTAssertTrue(app.staticTexts["\(nomor) dari 6"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Lanjut"].isEnabled)
        app.tombol(berawalan: pilihan).tap()
        app.buttons["Lanjut"].tap()
    }

    @MainActor
    func testEnamJawabanMenghasilkanSaranTanpaIzin() {
        let app = buka(sambutan: true)
        XCTAssertTrue(app.buttons["Jawab 6 pertanyaan"].waitForExistence(timeout: 10))
        app.buttons["Jawab 6 pertanyaan"].tap()
        jawab(app, "Presentasi", nomor: 1)
        jawab(app, "Jantung berdebar", nomor: 2)
        jawab(app, "Kurang nyaman", nomor: 3)
        jawab(app, "Amati sekitar", nomor: 4)
        jawab(app, "Malam", nomor: 5)
        jawab(app, "Boleh", nomor: 6)
        app.tunggu("Dua izin, semuanya terserah kamu")
        for sakelar in app.switches.allElementsBoundByIndex { XCTAssertEqual(sakelar.value as? String, "0") }
        app.buttons["Nanti saja"].tap()
        app.tunggu("Kita mulai dari")
        app.ketukYangTerlihat("Pilih yang lain")
        app.buttons["Beranda"].firstMatch.tap()
        app.tunggu("Amati sekitar, 3 menit")
    }

    /// Jawaban sebagian tersimpan, tetapi belum menghasilkan saran.
    @MainActor
    func testLangsungBerlatihLaluMelanjutkanPertanyaan() {
        let app = buka(sambutan: true)
        XCTAssertTrue(app.buttons["Langsung berlatih"].waitForExistence(timeout: 10))
        app.buttons["Langsung berlatih"].tap()
        app.tunggu("Pilih yang paling pas buatmu sekarang.")
        app.buttons["Beranda"].firstMatch.tap()
        app.buttons["Mulai"].tap()
        jawab(app, "Presentasi", nomor: 1)
        XCTAssertTrue(app.staticTexts["2 dari 6"].waitForExistence(timeout: 5))
        app.buttons["Kembali"].tap()
        XCTAssertTrue(app.staticTexts["1 dari 6"].waitForExistence(timeout: 5))
        app.buttons["Kembali"].tap()
        app.tunggu("Tinggal 5 pertanyaan lagi")
    }

    @MainActor
    func testJawabanBisaDiubahDariProfil() {
        let app = buka("profil")
        XCTAssertTrue(app.tombol(berawalan: "Jawabanmu").waitForExistence(timeout: 10))
        app.tombol(berawalan: "Jawabanmu").tap()
        app.tunggu("Saran Teduh mengikuti jawabanmu")
        app.tombol(berawalan: "Napas").tap()
        XCTAssertTrue(app.tombol(berawalan: "Nyaman").waitForExistence(timeout: 5))
        app.tombol(berawalan: "Nyaman").tap()
        app.buttons["Simpan"].tap()
        XCTAssertTrue(app.buttons["Napas, Nyaman"].waitForExistence(timeout: 5))
    }

    /// Angka tubuh tidak ada di layar, juga untuk VoiceOver, sampai pengguna memilih melihatnya.
    @MainActor
    func testAngkaAjakanTertutupSampaiDipilih() {
        let app = buka("diajak")
        app.tunggu("Detakmu sempat naik saat kamu diam", 10)
        let angka = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'bpm'"))
        XCTAssertEqual(angka.count, 0)
        app.ketukYangTerlihat("Lihat angkanya")
        app.tunggu("Biasanya saat diam 68–80 bpm.")
        app.tunggu("Ini bukan diagnosis.")
        app.ketukYangTerlihat("Angka saat diukur")
        XCTAssertTrue(angka.firstMatch.waitForNonExistence(timeout: 5))
    }

    @MainActor
    func testAjakanBisaDijedaDariProfil() {
        let app = buka("profil")
        app.ketukYangTerlihat(berawalan: "Jeda ajakan")
        XCTAssertTrue(app.buttons["Jeda selama 3 hari"].waitForExistence(timeout: 5))
        app.buttons["Selama 1 minggu"].tap()
        app.buttons["Jeda selama 1 minggu"].tap()
        XCTAssertTrue(
            app.staticTexts["Nyalakan"].waitForExistence(timeout: 5)
                || app.buttons.matching(
                    NSPredicate(format: "label CONTAINS 'Dijeda sampai'")
                ).firstMatch.exists)
    }

    @MainActor
    func testJamAjakanDipilihLaluDisimpan() {
        let app = buka("profil")
        app.ketukYangTerlihat(berawalan: "Atur ajakan")
        app.tunggu("Kapan Teduh boleh mengajakmu?")
        app.switches.firstMatch.switches.firstMatch.tap()
        app.ketukYangTerlihat("Ubah jam")
        app.tunggu("Jam berapa biasanya kamu butuh jeda?")
        app.ketukYangTerlihat("Sabtu")
        app.ketukYangTerlihat("Pakai jam ini")
        app.tunggu("Sen–Sab, 15.30")
        app.ketukYangTerlihat("Simpan")
        XCTAssertTrue(
            app.buttons.matching(NSPredicate(format: "label CONTAINS 'maksimal sekali sehari'")).firstMatch
                .waitForExistence(timeout: 5))
    }

    /// Ajakan dari detak hanya menyala setelah penjelasannya dibaca.
    @MainActor
    func testAjakanDariDetakDijelaskanDulu() {
        let app = buka("aturAjakan")
        app.ketukYangTerlihat(berawalan: "Dari detak jantung")
        app.tunggu("Ini masih percobaan")
        app.ketukYangTerlihat("Biarkan mati")
        app.tunggu("Kapan Teduh boleh mengajakmu?")
        XCTAssertEqual(app.switches["Dari detak jantung"].firstMatch.value as? String, "0")
    }

    @MainActor
    func testTawaranLebihSeringHilangSetelahDijawab() {
        let app = buka("tinjauan")
        let ya = app.buttons["Ya, boleh"]
        XCTAssertTrue(ya.waitForExistence(timeout: 10))
        for _ in 0..<3 where !ya.isHittable { app.swipeUp() }
        ya.tap()
        XCTAssertTrue(ya.waitForNonExistence(timeout: 5))
    }

    /// Ringkasan tidak memuat angka tubuh sebelum halaman detak dibuka.
    @MainActor
    func testRiwayatDanAngkaTubuhTerpisah() {
        let app = buka("tinjauan")
        XCTAssertTrue(app.tombol(berawalan: "Data detak jantung").waitForExistence(timeout: 10))
        XCTAssertEqual(
            app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'bpm'")).count, 0)
        let riwayat = app.tombol(berawalan: "Riwayat")
        for _ in 0..<4 where !riwayat.isHittable { app.swipeUp() }
        riwayat.tap()
        XCTAssertTrue(app.navigationBars["Riwayat"].waitForExistence(timeout: 5))
    }

    /// Notifikasinya netral, dan mengetuknya membuka alasannya.
    @MainActor
    func testNotifikasiMembukaAlasanAjakan() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-dataBaru", "1", "-lewatiSambutan", "1", "-kirimAjakan", "1"]
        app.launch()
        let papan = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let izin = papan.alerts.firstMatch
        let spanduk = papan.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS 'Mau jeda sebentar?'")
        ).firstMatch
        // Izin hanya ditanyakan sekali per simulator, dan spanduk hilang dalam beberapa detik.
        let batas = Date.now + 10
        while !spanduk.exists, !izin.exists, .now < batas { Thread.sleep(forTimeInterval: 0.2) }
        if izin.exists { izin.buttons.element(boundBy: izin.buttons.count - 1).tap() }
        XCTAssertTrue(spanduk.waitForExistence(timeout: 10))
        XCTAssertFalse(spanduk.label.contains("92"))
        XCTAssertFalse(spanduk.label.contains("bpm"))
        spanduk.tap()
        app.tunggu("Kenapa diajak?", 10)
        app.ketukYangTerlihat("Lihat angkanya")
        app.tunggu("Biasanya saat diam 68–80 bpm.")
    }
}
