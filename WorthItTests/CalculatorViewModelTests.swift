import XCTest
@testable import WorthIt

final class CalculatorViewModelTests: XCTestCase {

    func testBasicConversionToJin() {
        let vm = CalculatorViewModel()
        vm.priceText = "12.8"
        vm.selectWeight(grams: 250)

        XCTAssertEqual(vm.result, 25.6, accuracy: 0.01)
        XCTAssertEqual(vm.currentUnit, .jin)
    }

    func testConversionToGongjin() {
        let vm = CalculatorViewModel()
        vm.currentUnit = .gongjin
        vm.priceText = "12.8"
        vm.selectWeight(grams: 250)

        XCTAssertEqual(vm.result, 51.2, accuracy: 0.01)
    }

    func testConversionToLiang() {
        let vm = CalculatorViewModel()
        vm.currentUnit = .liang
        vm.priceText = "12.8"
        vm.selectWeight(grams: 250)

        XCTAssertEqual(vm.result, 2.56, accuracy: 0.01)
    }

    func testEmptyPriceReturnsNil() {
        let vm = CalculatorViewModel()
        vm.priceText = ""
        vm.selectWeight(grams: 250)

        XCTAssertNil(vm.result)
    }

    func testZeroGramsReturnsNil() {
        let vm = CalculatorViewModel()
        vm.priceText = "10"
        vm.selectWeight(grams: 0)

        XCTAssertNil(vm.result)
    }

    func testAppendDigit() {
        let vm = CalculatorViewModel()
        vm.appendDigit("1")
        vm.appendDigit("2")
        vm.appendDecimal()
        vm.appendDigit("8")

        XCTAssertEqual(vm.priceText, "12.8")
    }

    func testDeleteLastCharacter() {
        let vm = CalculatorViewModel()
        vm.priceText = "12.8"
        vm.deleteLast()

        XCTAssertEqual(vm.priceText, "12.")
    }

    func testClear() {
        let vm = CalculatorViewModel()
        vm.priceText = "12.8"
        vm.selectedGrams = 250
        vm.clear()

        XCTAssertEqual(vm.priceText, "")
        XCTAssertNil(vm.selectedGrams)
        XCTAssertNil(vm.result)
    }
}
