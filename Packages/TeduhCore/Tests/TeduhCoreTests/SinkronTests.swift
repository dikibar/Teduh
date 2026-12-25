import Foundation
import Testing

@testable import TeduhCore

struct SinkronTests {
    @Test func yangTidakTerbacaDiPonselTidakMenimpaSalinanJam() throws {
        let pesan = try #require(PesanDiri(teks: "Pelan saja.", dibuat: .now))
        let baru = KirimanKeJam(pesan: nil, saran: [.jurnal]).melengkapi(KirimanKeJam(pesan: [pesan]))
        #expect(baru.pesan == [pesan] && baru.saran == [.jurnal])
        #expect(KirimanKeJam().melengkapi(baru).pesan == [])
    }

    @Test func kirimanUtuhSetelahDikirim() throws {
        let pesan = try #require(PesanDiri(teks: "Pelan-pelan saja.", dibuat: .now))
        let kiriman = KirimanKeJam(pesan: [pesan], saran: [.amatiSekitar], hapusSebelum: .now)
        #expect(try KirimanKeJam(data: kiriman.data()) == kiriman)
    }

    @Test func waktuPenghapusanHanyaMaju() {
        let kini = Date.now
        let lama = KirimanKeJam(hapusSebelum: kini)
        #expect(KirimanKeJam(hapusSebelum: nil).melengkapi(lama).hapusSebelum == kini)
        #expect(KirimanKeJam(hapusSebelum: kini - 60).melengkapi(lama).hapusSebelum == kini)
        #expect(KirimanKeJam(hapusSebelum: kini + 60).melengkapi(lama).hapusSebelum == kini + 60)
    }
}
