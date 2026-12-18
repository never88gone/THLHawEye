import XCTest

final class THLHawEyeUITests: XCTestCase {
    private let app = XCUIApplication(bundleIdentifier: "com.never88gone.thlredhaw")
    private let remote = XCUIRemote.shared
    private let screenshotDir = "/Users/never88gone/.gemini/antigravity/brain/de8c8650-5075-4b8e-aa62-3ae5686a938e/screenshots"

    override func setUpWithError() throws {
        continueAfterFailure = false
        try FileManager.default.createDirectory(
            atPath: screenshotDir,
            withIntermediateDirectories: true
        )
    }

    func test01_FullScreenChineseChartAndNarrowSidebar() throws {
        app.launchArguments = ["-AppleLanguages", "(zh-Hans)", "-AppleLocale", "zh_CN"]
        app.launch()

        let guidedBtn = app.buttons["eyechart.test.startGuidedButton"]
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 15), "启动后应显示全屏视力表")

        let collapsedIcon = app.otherElements["nav.collapsedIndicator"]
        XCTAssertTrue(collapsedIcon.waitForExistence(timeout: 5), "收起侧栏后应在左上角显示当前图标指示器")
        XCTAssertLessThan(collapsedIcon.frame.minX, 80, "图标指示器应在左上角")
        XCTAssertLessThan(collapsedIcon.frame.minY, 80, "图标指示器应在左上角")
        saveScreenshot(name: "eyechart_v3_zh_fullscreen")

        // 1. 测试选排生成报告
        let row52 = app.buttons["eyechart.row.5.2"]
        moveFocus(to: row52, directions: [.down, .right])
        remote.press(.select)

        let reportBtn = app.buttons["eyechart.test.viewReportButton"]
        XCTAssertTrue(reportBtn.waitForExistence(timeout: 6))
        for _ in 0..<8 {
            if reportBtn.hasFocus || guidedBtn.hasFocus || app.buttons["eyechart.test.eyeToggle.left"].hasFocus {
                break
            }
            remote.press(.up)
            usleep(250_000)
        }
        moveFocus(to: reportBtn, directions: [.right, .left], maxPerDir: 6)
        remote.press(.select)
        let reportTitle = app.staticTexts["eyechart.report.title"]
        XCTAssertTrue(reportTitle.waitForExistence(timeout: 6))
        remote.press(.menu)
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 6))

        // 2. 唤出窄侧栏截屏并切到设置
        openSidebarAndSelect(identifier: "nav.settings", captureSidebarName: "eyechart_v3_zh_narrow_sidebar")
        let contactSection = app.buttons["eyechart.settings.section.contact"]
        XCTAssertTrue(contactSection.waitForExistence(timeout: 8))
        XCTAssertTrue(collapsedIcon.exists, "进入设置后左上角应切换显示当前选中图标")
        moveFocus(to: contactSection, directions: [.down, .left], maxPerDir: 4)
        remote.press(.select)
        XCTAssertTrue(app.buttons["eyechart.settings.telegramCard"].waitForExistence(timeout: 6))
        saveScreenshot(name: "eyechart_v3_zh_settings")
    }

    func test02_EnglishLocalizationMode() throws {
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()

        let guidedBtn = app.buttons["eyechart.test.startGuidedButton"]
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 15), "English launch should show fullscreen chart")
        XCTAssertTrue(app.buttons["Guided Exam"].exists || guidedBtn.label.contains("Guided Exam"))
        saveScreenshot(name: "eyechart_v3_en_fullscreen")

        openSidebarAndSelect(identifier: "nav.settings", captureSidebarName: "eyechart_v3_en_sidebar")
        let contactSection = app.buttons["eyechart.settings.section.contact"]
        XCTAssertTrue(contactSection.waitForExistence(timeout: 8))
        XCTAssertTrue(contactSection.label.contains("Contact") || app.staticTexts["Settings"].exists)
        moveFocus(to: contactSection, directions: [.down, .left], maxPerDir: 4)
        remote.press(.select)
        XCTAssertTrue(app.buttons["eyechart.settings.telegramCard"].waitForExistence(timeout: 6))
        saveScreenshot(name: "eyechart_v3_en_settings")
    }

    private func openSidebarAndSelect(identifier: String, captureSidebarName: String? = nil) {
        let targetNav = app.buttons[identifier]
        if !targetNav.isHittable {
            remote.press(.menu)
            sleep(1)
        }
        XCTAssertTrue(targetNav.waitForExistence(timeout: 6), "应展开左侧边栏显示 \(identifier)")
        if let captureSidebarName {
            saveScreenshot(name: captureSidebarName)
        }
        moveFocus(to: targetNav, directions: [.down, .up], maxPerDir: 6)
        XCTAssertTrue(targetNav.hasFocus, "应聚焦左侧导航项 \(identifier)")
        remote.press(.right)
        usleep(450_000)
    }

    private func moveFocus(to target: XCUIElement, directions: [XCUIRemote.Button], maxPerDir: Int = 7) {
        if target.hasFocus { return }
        for dir in directions {
            for _ in 0..<maxPerDir {
                if target.hasFocus { return }
                remote.press(dir)
                usleep(250_000)
            }
        }
    }

    private func saveScreenshot(name: String) {
        let shot = XCUIScreen.main.screenshot()
        let url = URL(fileURLWithPath: screenshotDir).appendingPathComponent("\(name).png")
        try? shot.pngRepresentation.write(to: url)
    }
}
