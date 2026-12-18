import XCTest
import THLTVTopShelf
@testable import THLEyeChartFramework

final class EyeChartTests: XCTestCase {
    func testOptotypePhysicalScalingIncreasesWithDistanceAndMatchesStandardTable() {
        let size3m = EyeChartCalibrationEngine.optotypeSizeMm(fivePoint: 5.0, viewingDistanceMeters: 3.0)
        let size5m = EyeChartCalibrationEngine.optotypeSizeMm(fivePoint: 5.0, viewingDistanceMeters: 5.0)
        XCTAssertEqual(size5m, 7.27, accuracy: 0.15)
        XCTAssertGreaterThan(size5m, size3m)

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
        XCTAssertGreaterThan(pt55, pt85)
    }

    func testEvaluateReportDetectsNormalAndAnisometropiaDifference() {
        let normal = EyeChartCalibrationEngine.evaluateReport(leftFivePoint: 5.0, rightFivePoint: 5.1)
        XCTAssertEqual(normal.levelTitle, EyeChartL10n.tr("report.level.normal"))

        let disparity = EyeChartCalibrationEngine.evaluateReport(leftFivePoint: 5.1, rightFivePoint: 4.7)
        XCTAssertEqual(disparity.levelTitle, EyeChartL10n.tr("report.level.attention"))
    }

    func testLocalizationStringsCompletenessBetweenChineseAndEnglish() throws {
        let bundle = EyeChartResourceBundle.bundle
        let zhURL = try XCTUnwrap(bundle.url(forResource: "Localizable", withExtension: "strings", subdirectory: "zh-Hans.lproj"))
        let enURL = try XCTUnwrap(bundle.url(forResource: "Localizable", withExtension: "strings", subdirectory: "en.lproj"))

        let zhDict = try XCTUnwrap(NSDictionary(contentsOf: zhURL) as? [String: String])
        let enDict = try XCTUnwrap(NSDictionary(contentsOf: enURL) as? [String: String])

        XCTAssertFalse(zhDict.isEmpty)
        XCTAssertEqual(Set(zhDict.keys), Set(enDict.keys), "中英文 Localizable.strings 键值必须完全一致")

        for (key, value) in zhDict {
            XCTAssertFalse(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "中文翻译为空: \(key)")
        }
        for (key, value) in enDict {
            XCTAssertFalse(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "英文翻译为空: \(key)")
        }
    }

    func testTopShelfSelectionPersistenceWithResolvedKeychainGroup() throws {
        let accessGroup = TopShelfKeychainAccessGroupResolver.resolve(sharedSuffix: THLEyeChartSDK.configuration.keychainSharedSuffix)
        XCTAssertFalse(accessGroup.isEmpty)

        let testKey = "com.thl.tvtopshelf.test.\(UUID().uuidString)"
        let storage = THLTVTopShelfStorage(keychainAccessGroup: accessGroup, storageKey: testKey)
        defer { storage.clearSelection(notifySystem: false) }

        let item = THLTVTopShelfItem(
            id: "test_item_1",
            title: "Test Banner",
            subtitle: "Top Shelf",
            bundledImageName: "ts_thlredguo.jpg",
            deepLinkPath: "item/test_item_1"
        )
        let selection = THLTVTopShelfSelection(
            style: .carousel,
            imageShape: .hdtv,
            sectionTitle: "THLHawEye",
            selectedItemIDs: [item.id],
            selectedItems: [item],
            selectedPresetID: nil,
            updatedAt: Date()
        )
        _ = storage.saveSelection(selection, notifySystem: false)

        let loaded = THLTVTopShelfManager.currentSelection(keychainAccessGroup: accessGroup, storageKey: testKey)
        XCTAssertNotNil(loaded)
        XCTAssertEqual(loaded?.style, .carousel)
        XCTAssertEqual(loaded?.selectedItemIDs, ["test_item_1"])
    }
}
