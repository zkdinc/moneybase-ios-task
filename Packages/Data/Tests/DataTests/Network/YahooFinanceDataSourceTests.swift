import XCTest
import Foundation
@testable import Data
import Core

final class YahooFinanceDataSourceTests: XCTestCase {
    private var session: URLSession!
    private var sut: YahooFinanceDataSource!

    override func setUp() {
        super.setUp()
        APIConfig.configure(apiKey: "test-key", apiHost: "test-host.com")
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        session = URLSession(configuration: config)
        sut = YahooFinanceDataSource(session: session)
    }

    override func tearDown() {
        MockURLProtocol.requestHandler = nil
        sut = nil
        session = nil
        super.tearDown()
    }

    // MARK: - fetchMarketSummary

    func test_fetchMarketSummary_returnsParsedDTO() async throws {
        // Given
        stub(statusCode: 200, json: marketSummaryJSON)

        // When
        let dto = try await sut.fetchMarketSummary()

        // Then
        XCTAssertEqual(dto.marketSummaryAndSparkResponse.result?.first?.symbol, "AAPL")
    }

    func test_fetchMarketSummary_throwsHttpError_on4xx() async {
        // Given
        stub(statusCode: 429, json: "{}")

        // When / Then
        do {
            _ = try await sut.fetchMarketSummary()
            XCTFail("Expected error")
        } catch let error as NetworkError {
            guard case .httpError(let code) = error else { return XCTFail("Wrong error case") }
            XCTAssertEqual(code, 429)
        } catch {
            XCTFail("Expected NetworkError, got \(error)")
        }
    }

    func test_fetchMarketSummary_throwsDecodingFailed_onInvalidJSON() async {
        // Given
        stub(statusCode: 200, json: "not-json")

        // When / Then
        do {
            _ = try await sut.fetchMarketSummary()
            XCTFail("Expected error")
        } catch let error as NetworkError {
            guard case .decodingFailed = error else { return XCTFail("Expected decodingFailed") }
        } catch {
            XCTFail("Expected NetworkError, got \(error)")
        }
    }

    func test_fetchMarketSummary_setsCorrectHeaders() async throws {
        // Given
        var captured: URLRequest?
        MockURLProtocol.requestHandler = { request in
            captured = request
            return (self.response(200), self.marketSummaryJSON.data(using: .utf8)!)
        }

        // When
        _ = try await sut.fetchMarketSummary()

        // Then
        XCTAssertEqual(captured?.value(forHTTPHeaderField: "x-rapidapi-key"), "test-key")
        XCTAssertEqual(captured?.value(forHTTPHeaderField: "x-rapidapi-host"), "test-host.com")
        XCTAssertEqual(captured?.httpMethod, "GET")
    }

    // MARK: - fetchStockDetail

    func test_fetchStockDetail_returnsParsedDTO() async throws {
        // Given
        stub(statusCode: 200, json: stockDetailJSON)

        // When
        let dto = try await sut.fetchStockDetail(symbol: "AAPL")

        // Then
        XCTAssertEqual(dto.quoteResponse.result?.first?.symbol, "AAPL")
        XCTAssertEqual(dto.quoteResponse.result?.first?.regularMarketPrice, 189.84)
    }

    func test_fetchStockDetail_throwsHttpError_on5xx() async {
        // Given
        stub(statusCode: 500, json: "{}")

        // When / Then
        do {
            _ = try await sut.fetchStockDetail(symbol: "AAPL")
            XCTFail("Expected error")
        } catch let error as NetworkError {
            guard case .httpError(let code) = error else { return XCTFail("Wrong error case") }
            XCTAssertEqual(code, 500)
        } catch {
            XCTFail("Expected NetworkError, got \(error)")
        }
    }

    func test_fetchStockDetail_throwsDecodingFailed_onInvalidJSON() async {
        // Given
        stub(statusCode: 200, json: "bad")

        // When / Then
        do {
            _ = try await sut.fetchStockDetail(symbol: "AAPL")
            XCTFail("Expected error")
        } catch let error as NetworkError {
            guard case .decodingFailed = error else { return XCTFail("Expected decodingFailed") }
        } catch {
            XCTFail("Expected NetworkError, got \(error)")
        }
    }

    // MARK: - Helpers

    private var marketSummaryJSON: String {
        """
        {"marketSummaryAndSparkResponse":{"result":[{"symbol":"AAPL","regularMarketPrice":{"raw":150.0,"fmt":"150.00"},"regularMarketChange":{"raw":1.0,"fmt":"+1.00"},"regularMarketChangePercent":{"raw":0.67,"fmt":"+0.67%"}}],"error":null}}
        """
    }

    private var stockDetailJSON: String {
        """
        {"quoteResponse":{"result":[{"symbol":"AAPL","regularMarketPrice":189.84}]}}
        """
    }

    private func response(_ code: Int) -> HTTPURLResponse {
        HTTPURLResponse(url: URL(string: "https://test-host.com")!,
                        statusCode: code, httpVersion: nil, headerFields: nil)!
    }

    private func stub(statusCode: Int, json: String) {
        MockURLProtocol.requestHandler = { _ in
            (self.response(statusCode), json.data(using: .utf8)!)
        }
    }
}
