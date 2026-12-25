import Foundation
import Testing

@testable import TeduhCore

struct SinkronTests {
    @Test func kirimanUtuhSetelahDikirim() throws {
        let pesan = try #require(PesanDiri(teks: "Pelan-pelan saja.", dibuat: .now))
        let kiriman = KirimanKeJam(pesan: [pesan], saran: [.amatiSekitar], hapusSebelum: .now)
        #expect(try KirimanKeJam(data: kiriman.data()) == kiriman)
    }
}
