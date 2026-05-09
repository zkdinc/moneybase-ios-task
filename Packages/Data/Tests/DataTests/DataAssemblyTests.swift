import XCTest
import SwiftData
@testable import Data

@available(macOS 14, iOS 17, *)
final class DataAssemblyTests: XCTestCase {

    func test_makeModelContainer_succeeds() throws {
        // When
        let container = try DataAssembly.makeModelContainer()

        // Then
        XCTAssertNotNil(container)
    }

    func test_makeStockRepository_returnsNonNilRepository() throws {
        // Given
        let container = try DataAssembly.makeModelContainer()

        // When
        let repo = DataAssembly.makeStockRepository(modelContainer: container)

        // Then
        XCTAssertNotNil(repo)
    }
}
