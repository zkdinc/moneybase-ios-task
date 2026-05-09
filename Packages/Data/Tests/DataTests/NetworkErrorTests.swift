import XCTest
import Core

final class NetworkErrorTests: XCTestCase {

    func test_invalidURL_errorDescription() {
        // Given
        let error = NetworkError.invalidURL

        // When
        let description = error.errorDescription

        // Then
        XCTAssertEqual(description, "Invalid URL")
    }

    func test_httpError_errorDescription() {
        // Given
        let error404 = NetworkError.httpError(404)
        let error500 = NetworkError.httpError(500)

        // When
        let desc404 = error404.errorDescription
        let desc500 = error500.errorDescription

        // Then
        XCTAssertEqual(desc404, "Server returned error 404")
        XCTAssertEqual(desc500, "Server returned error 500")
    }

    func test_decodingFailed_errorDescription_containsUnderlyingMessage() {
        // Given
        let underlying = NSError(domain: "test", code: 1,
                                 userInfo: [NSLocalizedDescriptionKey: "parse failed"])
        let error = NetworkError.decodingFailed(underlying)

        // When
        let description = error.errorDescription

        // Then
        XCTAssertTrue(description?.contains("parse failed") == true)
    }

    func test_underlying_errorDescription_forwardsMessage() {
        // Given
        let underlying = NSError(domain: "test", code: 1,
                                 userInfo: [NSLocalizedDescriptionKey: "something went wrong"])
        let error = NetworkError.underlying(underlying)

        // When
        let description = error.errorDescription

        // Then
        XCTAssertEqual(description, "something went wrong")
    }
}
