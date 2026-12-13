import XCTest
@testable import CodexLimitsCore

final class CodexAuthCompatibilityTests: XCTestCase {
    func testCustomHomesSeparateAuthAndCache() throws {
        let home = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let standard = CodexProfile(override: nil, home: home)
        let custom = CodexProfile(override: home.appendingPathComponent("work").path, home: home)
        XCTAssertEqual(standard.providers.count, 2)
        XCTAssertEqual(standard.cacheDirectory.lastPathComponent, "Codex Limits")
        XCTAssertEqual(CodexProfile(override: standard.directory.path, home: home).cacheDirectory, standard.cacheDirectory)
        XCTAssertEqual(custom.providers.count, 1)
        let live = try XCTUnwrap(custom.providers.first as? CodexStructuredProvider)
        XCTAssertEqual(live.codexHome.lastPathComponent, "work")
        XCTAssertNotEqual(custom.cacheDirectory, standard.cacheDirectory)
        XCTAssertNotEqual(custom.cacheDirectory, CodexProfile(override: "/other", home: home).cacheDirectory)
    }

    func testMissingAuthDoesNotExposeFilePath() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        XCTAssertThrowsError(try CodexAuth.loadFromFile(url)) {
            XCTAssertFalse($0.localizedDescription.contains(url.lastPathComponent))
        }
    }

    func testDecodesAuthWithoutLegacyModeLabel() throws {
        let data = Data("""
        {
          "tokens": {
            "access_token": "token-for-test-only",
            "account_id": "account-for-test-only"
          }
        }
        """.utf8)

        let auth = try JSONDecoder().decode(CodexAuth.self, from: data)

        XCTAssertNil(auth.authMode)
        XCTAssertEqual(auth.tokens?.accessToken, "token-for-test-only")
        XCTAssertEqual(auth.tokens?.accountID, "account-for-test-only")
    }
}
