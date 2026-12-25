import XCTest

final class PanikTitipBekalUITests: XCTestCase {
    /// Bantuan orang harus terjangkau dari layar pertama, dan kembali ke tempat semula.
    @MainActor
    func testDitemaniSampaiMendinganLaluJadiBekal() {
        let app = buka("beranda")
        XCTAssertTrue(app.tombol(berawalan: "Aku lagi panik").waitForExistence(timeout: 10))
        app.tombol(berawalan: "Aku lagi panik").tap()
        app.tunggu("Aku temani, ya")
        app.buttons["Cari bantuan"].tap()
        app.tunggu("Mau bicara dengan siapa?")
        app.buttons["Kembali"].tap()
        app.tunggu("Aku temani, ya")
        app.buttons["Temani aku di sini"].tap()
        app.tunggu("Lihat satu benda di dekatmu")
        app.buttons["Ganti cara"].tap()
        app.tunggu("Tempelkan kakimu ke lantai")
        app.buttons["Sudah cukup"].tap()
        app.tunggu("Gimana rasanya sekarang?")
        app.buttons["Mulai mendingan"].tap()
        app.tunggu("Tempelkan telapak kaki ke lantai")
        app.buttons["Simpan jadi bekal"].tap()
        app.tunggu("Bekalmu siap")
        app.buttons["Simpan bekal"].tap()
        XCTAssertTrue(app.tombol(berawalan: "Aku lagi panik").waitForExistence(timeout: 5))
    }

    @MainActor
    func testMakinBeratMenawarkanOrangDanKonselor() {
        let app = buka("panikRasanya")
        XCTAssertTrue(app.buttons["Makin berat"].waitForExistence(timeout: 10))
        app.buttons["Makin berat"].tap()
        XCTAssertTrue(app.tombol(berawalan: "Hubungi Rani").waitForExistence(timeout: 5))
        app.tombol(berawalan: "Telepon Healing119").tap()
        XCTAssertTrue(app.buttons["Buka Telepon"].waitForExistence(timeout: 5))
        app.buttons["Batal"].tap()
        XCTAssertTrue(app.tombol(berawalan: "Badanku terasa").waitForExistence(timeout: 5))
        app.tombol(berawalan: "Badanku terasa").tap()
        app.tunggu("Telepon 119 sekarang")
    }

    @MainActor
    func testKhawatirDititipDiambilLaluDihapus() {
        let app = buka("latihan")
        XCTAssertTrue(app.tombol(berawalan: "Titip khawatir").waitForExistence(timeout: 10))
        app.tombol(berawalan: "Titip khawatir").tap()
        app.buttons["Titip satu khawatir"].tap()
        XCTAssertTrue(app.buttons["Lanjut pilih jam"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Lanjut pilih jam"].isEnabled)
        app.typeText("Takut telat")
        app.buttons["Lanjut pilih jam"].tap()
        app.ketukYangTerlihat("20 menit")
        app.ketukYangTerlihat("Lanjut")
        app.buttons["Masukkan ke stoples"].tap()
        app.tunggu("selama 20 menit")
        app.buttons["Ambil lagi"].tap()
        XCTAssertTrue(app.buttons["Lanjut pilih jam"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Lanjut pilih jam"].isEnabled)
        app.buttons["Lanjut pilih jam"].tap()
        app.ketukYangTerlihat("Lanjut")
        app.ketukYangTerlihat("Masukkan ke stoples")
        app.ketukYangTerlihat("Selesai")
        app.ketukYangTerlihat(berawalan: "Titip khawatir")
        app.ketukYangTerlihat("Lihat titipan")
        app.ketukYangTerlihat(berawalan: "Takut telat")
        app.ketukYangTerlihat("Hapus titipan")
        XCTAssertTrue(app.buttons["Titip satu khawatir"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Lihat titipan"].exists)
    }

    @MainActor
    func testTitipanDibahasSatuPerSatu() {
        let app = buka("titipBuka")
        XCTAssertTrue(app.buttons["Sudah nggak"].waitForExistence(timeout: 10))
        app.buttons["Sudah nggak"].tap()
        app.tunggu("Sudah nggak kepikiran")
        app.buttons["Masih"].tap()
        XCTAssertTrue(app.tombol(berawalan: "Ada, satu langkah kecil").waitForExistence(timeout: 5))
        app.tombol(berawalan: "Ada, satu langkah kecil").tap()
        XCTAssertTrue(app.buttons["Pakai langkah ini"].waitForExistence(timeout: 5))
        app.kolomTulis.tap()
        app.typeText("Balas malam nanti")
        app.buttons["Pakai langkah ini"].tap()
        app.tunggu("Waktunya tutup stoples")
        app.tunggu("Balas malam nanti")
        XCTAssertFalse(app.buttons["Titip sisanya ke besok"].exists)
    }

    /// Rencana yang menahan perasaan diberi saran, tetapi pengguna tetap yang memutuskan.
    @MainActor
    func testBekalDitulisDisimpanLaluDihapus() {
        let app = buka("bekalKosong")
        XCTAssertTrue(app.buttons["Isi yang pertama"].waitForExistence(timeout: 10))
        app.buttons["Isi yang pertama"].tap()
        app.ketukYangTerlihat("Mau presentasi")
        app.ketukYangTerlihat("Lanjut")
        app.ketukYangTerlihat("Tulis sendiri")
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        app.typeText("aku nggak boleh cemas")
        app.ketukYangTerlihat("Lanjut")
        app.tunggu("Ini susah dilakukan waktu cemas")
        app.buttons["Minum air"].tap()
        app.ketukYangTerlihat("Lanjut")
        app.tunggu("Bekalmu siap")
        app.buttons["Simpan bekal"].tap()
        app.tunggu("Disiapkan waktu tenang")
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "minum air")).firstMatch.tap()
        XCTAssertTrue(app.buttons["Hapus dari rantang"].waitForExistence(timeout: 5))
        app.buttons["Hapus dari rantang"].tap()
        app.buttons["Hapus bekal"].tap()
        XCTAssertTrue(app.buttons["Isi yang pertama"].waitForExistence(timeout: 5))
    }
}
