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

    func test01_EyeChartBrowseGuidedExamAndContactFeedback() throws {
        app.launch()

        let guidedBtn = app.buttons["eyechart.test.startGuidedButton"]
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 15), "启动后应显示标准视力表首页及分眼引导测验入口")
        saveScreenshot(name: "eyechart_01_home")

        // 1. 进入分眼引导测验 -> 遮右眼引导页
        moveFocus(to: guidedBtn, directions: [.down, .left, .up])
        XCTAssertTrue(guidedBtn.hasFocus, "焦点应落在开始分眼引导互动测验按钮上")
        remote.press(.select)

        let confirmLeftBtn = app.buttons["eyechart.guided.confirmOcclusion.left"]
        XCTAssertTrue(confirmLeftBtn.waitForExistence(timeout: 8), "应显示左眼测验遮眼引导")
        saveScreenshot(name: "eyechart_02_occlusion_guide")

        // 2. 确认遮挡进入单视标互动页面
        moveFocus(to: confirmLeftBtn, directions: [.left, .down, .up])
        remote.press(.select)
        let answerRightBtn = app.buttons["eyechart.guided.answer.right"]
        XCTAssertTrue(answerRightBtn.waitForExistence(timeout: 8), "应显示互动辨识方向面板")
        saveScreenshot(name: "eyechart_03_interactive_prompt")

        // 退出互动测验返回首页
        remote.press(.menu)
        if !guidedBtn.waitForExistence(timeout: 4) {
            let exitBtn = app.buttons["eyechart.guided.exitButton"]
            if exitBtn.exists {
                moveFocus(to: exitBtn, directions: [.up, .right])
                remote.press(.select)
            }
        }
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 8))

        // 3. 测试整表选排与分析报告：选定 4.1（左眼）和 4.2（右眼）生成报告
        let row41 = app.buttons["eyechart.row.4.1"]
        moveFocus(to: row41, directions: [.down])
        remote.press(.select)
        let row42 = app.buttons["eyechart.row.4.2"]
        moveFocus(to: row42, directions: [.down])
        remote.press(.select)

        let reportBtn = app.buttons["eyechart.test.viewReportButton"]
        XCTAssertTrue(reportBtn.waitForExistence(timeout: 6), "选完双眼排数后应出现生成分析报告按钮")
        // 从 row42 向上回到按钮控制栏，再向右移动到生成报告按钮
        for _ in 0..<6 {
            if reportBtn.hasFocus || app.buttons["eyechart.test.eyeToggle.left"].hasFocus || app.buttons["eyechart.test.eyeToggle.right"].hasFocus || app.buttons["eyechart.test.startGuidedButton"].hasFocus {
                break
            }
            remote.press(.up)
            usleep(280_000)
        }
        moveFocus(to: reportBtn, directions: [.right, .left], maxPerDir: 5)
        XCTAssertTrue(reportBtn.hasFocus, "焦点应落在生成分析报告按钮上")
        remote.press(.select)
        let reportTitle = app.staticTexts["视力检测综合评估报告"]
        XCTAssertTrue(reportTitle.waitForExistence(timeout: 6), "应展示视力检测综合评估报告")
        saveScreenshot(name: "eyechart_04_report")

        // 返回首页再切 Tab
        remote.press(.menu)
        if !guidedBtn.waitForExistence(timeout: 4) {
            let backToChartBtn = app.buttons["eyechart.report.backToChartButton"]
            moveFocus(to: backToChartBtn, directions: [.down, .right])
            remote.press(.select)
        }
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 8))

        // 4. 切到「尺寸与距离」Tab 截图
        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 5))
        for _ in 0..<4 {
            remote.press(.up)
            usleep(250_000)
        }
        remote.press(.right)
        sleep(1)
        let size75Btn = app.buttons["eyechart.calibration.size.75"]
        XCTAssertTrue(size75Btn.waitForExistence(timeout: 6), "应切换到尺寸与距离页面")
        saveScreenshot(name: "eyechart_05_calibration")

        // 5. 切到「设置」-> 联系反馈卡片截图
        remote.press(.right)
        usleep(350_000)
        remote.press(.right)
        sleep(1)

        let contactSection = app.buttons["eyechart.settings.section.contact"]
        XCTAssertTrue(contactSection.waitForExistence(timeout: 8), "应显示设置侧栏联系反馈按钮")
        remote.press(.down)
        usleep(350_000)
        moveFocus(to: contactSection, directions: [.left, .down, .up], maxPerDir: 4)
        XCTAssertTrue(contactSection.hasFocus, "焦点应落在设置侧栏联系反馈按钮上")
        remote.press(.select)

        let telegramCard = app.buttons["eyechart.settings.telegramCard"]
        XCTAssertTrue(telegramCard.waitForExistence(timeout: 6), "应展示官方 Telegram 反馈卡片")
        saveScreenshot(name: "eyechart_06_settings_contact")
    }

    private func moveFocus(to target: XCUIElement, directions: [XCUIRemote.Button], maxPerDir: Int = 5) {
        if target.hasFocus { return }
        for dir in directions {
            for _ in 0..<maxPerDir {
                if target.hasFocus { return }
                remote.press(dir)
                usleep(280_000)
            }
        }
    }

    private func saveScreenshot(name: String) {
        let shot = XCUIScreen.main.screenshot()
        let url = URL(fileURLWithPath: screenshotDir).appendingPathComponent("\(name).png")
        try? shot.pngRepresentation.write(to: url)
    }
}
