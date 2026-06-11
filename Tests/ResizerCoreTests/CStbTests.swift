import CStb
import Testing

@Suite("CStb")
struct CStbTests {
    @Test("C ターゲットをリンクして関数を呼べる")
    func cInteropLinks() {
        #expect(cstb_placeholder() == 1)
    }
}
