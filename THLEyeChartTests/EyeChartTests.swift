import XCTest
@testable import THLEyeChartFramework

final class EyeChartTests: XCTestCase {
    func testOptotypePhysicalScalingIncreasesWithDistanceAndMatchesStandardTable() {
        let size3m = EyeChartCalibrationEngine.optotypeSizeMm(fivePoint: 5.0, viewingDistanceMeters: 3.0)
        let size5m = EyeChartCalibrationEngine.optotypeSizeMm(fivePoint: 5.0, viewingDistanceMeters: 5.0)
        // 5 米处 5.0 视标应约为 7.27 mm
        XCTAssertEqual(size5m, 7.27, accuracy: 0.15)
        XCTAssertGreaterThan(size5m, size3m)

        // 4.0 (0.1) 视标是 5.0 (1.0) 的 10 倍大小
        let size40 = EyeChartCalibrationEngine.optotypeSizeMm(fivePoint: 4.0, viewingDistanceMeters: 5.0)
        XCTAssertEqual(size40 / size5m, 10.0, accuracy: 0.05)
    }

    func testOptotypePointsDecreaseAsTVSizeIncreases() {
        let pt55 = EyeChartCalibrationEngine.optotypeSizePoints(
            fivePoint: 4.5,
            tvSizeInches: 55,
            viewingDistanceMeters: 3.0
        )
        let pt85 = EyeChartCalibrationEngine.optotypeSizePoints(
            fivePoint: 4.5,
            tvSizeInches: 85,
            viewingDistanceMeters: 3.0
        )
        // 物理毫米相同但大电视每点代表的物理高度更大，因此渲染所需点数值更小
        XCTAssertGreaterThan(pt55, pt85)
    }

    func testEvaluateReportDetectsNormalAndAnisometropiaDifference() {
        let normal = EyeChartCalibrationEngine.evaluateReport(leftFivePoint: 5.0, rightFivePoint: 5.1)
        XCTAssertEqual(normal.levelTitle, "标准正常")
        XCTAssertTrue(normal.binauralBalanceNote.contains("轻微差异"))

        let disparity = EyeChartCalibrationEngine.evaluateReport(leftFivePoint: 5.1, rightFivePoint: 4.7)
        XCTAssertEqual(disparity.levelTitle, "建议关注")
        XCTAssertTrue(disparity.binauralBalanceNote.contains("右眼偏弱"))
    }
}
