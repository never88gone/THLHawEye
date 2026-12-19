import XCTest
import UIKit

final class THLHawEyeUITests: XCTestCase {
    private let app = XCUIApplication(bundleIdentifier: "com.never88gone.thlredhaw")
    private let remote = XCUIRemote.shared
    private let screenshotDir = "/Users/never88gone/.gemini/antigravity/brain/de8c8650-5075-4b8e-aa62-3ae5686a938e/screenshots"

    private var repoFastlaneScreenshotsDir: URL {
        URL(fileURLWithPath: #file)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("fastlane/screenshots", isDirectory: true)
    }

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

        openSidebarAndSelect(identifier: "nav.settings", captureSidebarName: "eyechart_v3_zh_narrow_sidebar")
        let desktopBtn = app.buttons["eyechart.settings.openAppIconPicker"]
        XCTAssertTrue(desktopBtn.waitForExistence(timeout: 8))
        saveScreenshot(name: "eyechart_v4_zh_settings_desktop")
        moveFocus(to: desktopBtn, directions: [.right, .down], maxPerDir: 6)
        XCTAssertTrue(desktopBtn.hasFocus, "应聚焦选择桌面图标按钮")
        saveScreenshot(name: "eyechart_v5_desktop_btn_focused")

        let desktopSection = app.buttons["eyechart.settings.section.desktop"]
        let contactSection = app.buttons["eyechart.settings.section.contact"]
        XCTAssertTrue(contactSection.waitForExistence(timeout: 8))
        XCTAssertTrue(collapsedIcon.exists, "进入设置后左上角应切换显示当前选中图标")
        moveFocus(to: desktopSection, directions: [.left], maxPerDir: 2)
        moveFocus(to: contactSection, directions: [.down, .up], maxPerDir: 4)
        remote.press(.select)
        let telegramCard = app.buttons["eyechart.settings.telegramCard"]
        XCTAssertTrue(telegramCard.waitForExistence(timeout: 6))
        saveScreenshot(name: "eyechart_v3_zh_settings")
        moveFocus(to: telegramCard, directions: [.right, .down], maxPerDir: 6)
        XCTAssertTrue(telegramCard.hasFocus, "应聚焦 Telegram 反馈卡片")
        saveScreenshot(name: "eyechart_v5_telegram_focused")

        openSidebarAndSelect(identifier: "nav.calibration")
        let size32 = app.buttons["eyechart.calibration.size.32"]
        XCTAssertTrue(size32.waitForExistence(timeout: 6))
        moveFocus(to: size32, directions: [.right, .left, .down], maxPerDir: 4)
        XCTAssertTrue(size32.hasFocus, "应聚焦最左侧 32\" 尺寸按钮")
        saveScreenshot(name: "eyechart_v5_calibration_focused")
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

    func test03_CaptureAppStoreScreenshots() throws {
        try captureLocaleScreenshots(
            appleLanguages: "(zh-Hans)",
            locale: "zh_CN",
            fastlaneFolder: "zh-Hans"
        )
        try captureLocaleScreenshots(
            appleLanguages: "(en)",
            locale: "en_US",
            fastlaneFolder: "en-US"
        )
    }

    private func captureLocaleScreenshots(
        appleLanguages: String,
        locale: String,
        fastlaneFolder: String
    ) throws {
        let outDir = repoFastlaneScreenshotsDir.appendingPathComponent(fastlaneFolder, isDirectory: true)
        try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

        app.terminate()
        app.launchArguments = ["-AppleLanguages", appleLanguages, "-AppleLocale", locale]
        app.launch()

        let guidedBtn = app.buttons["eyechart.test.startGuidedButton"]
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 15))
        sleep(1)

        // 01: 全屏双栏标准视力表
        saveOpaqueAppStoreScreenshot(to: outDir.appendingPathComponent("01_fullscreen_chart.png"))

        // 02: 从 4.0 右移到右栏 4.7，再上移直接聚焦右上角浮丸中的「分眼测验」按钮
        remote.press(.right)
        usleep(260_000)
        remote.press(.up)
        usleep(260_000)
        moveFocus(to: guidedBtn, directions: [.up, .right, .left], maxPerDir: 3)
        XCTAssertTrue(guidedBtn.hasFocus, "应聚焦分眼测验按钮")
        remote.press(.select)
        let confirmLeft = app.buttons["eyechart.guided.confirmOcclusion.left"]
        XCTAssertTrue(confirmLeft.waitForExistence(timeout: 8))
        sleep(1)
        saveOpaqueAppStoreScreenshot(to: outDir.appendingPathComponent("02_guided_occlusion.png"))

        // 03: 分眼互动辨识页
        moveFocus(to: confirmLeft, directions: [.left, .down, .up])
        remote.press(.select)
        let answerRight = app.buttons["eyechart.guided.answer.right"]
        XCTAssertTrue(answerRight.waitForExistence(timeout: 8))
        sleep(1)
        saveOpaqueAppStoreScreenshot(to: outDir.appendingPathComponent("03_interactive_test.png"))

        // 返回首页选 5.0 (左眼) + 5.1 (右眼) 生成专业报告截图
        remote.press(.menu)
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 8))

        let row50 = app.buttons["eyechart.row.5.0"]
        moveFocus(to: row50, directions: [.down, .right], maxPerDir: 6)
        XCTAssertTrue(row50.hasFocus, "应聚焦 5.0 排")
        remote.press(.select)
        let row51 = app.buttons["eyechart.row.5.1"]
        moveFocus(to: row51, directions: [.down], maxPerDir: 3)
        XCTAssertTrue(row51.hasFocus, "应聚焦 5.1 排")
        remote.press(.select)

        let reportBtn = app.buttons["eyechart.test.viewReportButton"]
        XCTAssertTrue(reportBtn.waitForExistence(timeout: 6))
        for _ in 0..<8 {
            if reportBtn.hasFocus || guidedBtn.hasFocus || app.buttons["eyechart.test.eyeToggle.left"].hasFocus || app.buttons["eyechart.test.eyeToggle.right"].hasFocus {
                break
            }
            remote.press(.up)
            usleep(250_000)
        }
        moveFocus(to: reportBtn, directions: [.right, .left], maxPerDir: 5)
        XCTAssertTrue(reportBtn.hasFocus, "应聚焦查看报告按钮")
        remote.press(.select)
        let reportTitle = app.staticTexts["eyechart.report.title"]
        XCTAssertTrue(reportTitle.waitForExistence(timeout: 6))
        sleep(1)
        saveOpaqueAppStoreScreenshot(to: outDir.appendingPathComponent("04_vision_report.png"))

        // 返回首页切到校准页
        remote.press(.menu)
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 8))
        openSidebarAndSelect(identifier: "nav.calibration")
        let size65Btn = app.buttons["eyechart.calibration.size.65"]
        XCTAssertTrue(size65Btn.waitForExistence(timeout: 6))
        sleep(1)
        saveOpaqueAppStoreScreenshot(to: outDir.appendingPathComponent("05_calibration.png"))
    }

    private func openSidebarAndSelect(identifier: String, captureSidebarName: String? = nil) {
        let targetNav = app.buttons[identifier]
        for _ in 0..<2 where !targetNav.isHittable {
            remote.press(.menu)
            sleep(1)
        }
        XCTAssertTrue(targetNav.waitForExistence(timeout: 6), "应展开左侧边栏显示 \(identifier)")
        if let captureSidebarName {
            saveScreenshot(name: captureSidebarName)
        }
        moveFocus(to: targetNav, directions: [.down, .up], maxPerDir: 6)
        XCTAssertTrue(targetNav.hasFocus, "应聚焦左侧导航项 \(identifier)")
        if identifier == "nav.settings", captureSidebarName != nil {
            usleep(350_000)
            saveScreenshot(name: "eyechart_v4_zh_sidebar_on_settings")
        }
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

    private func saveOpaqueAppStoreScreenshot(to url: URL) {
        let shot = XCUIScreen.main.screenshot()
        let image = shot.image
        let targetSize = CGSize(width: 3840, height: 2160)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        let rendered = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
        if let data = rendered.pngData() {
            try? data.write(to: url)
        }
    }
}
