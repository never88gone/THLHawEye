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

    func test01_FullScreenEyeChartThemeAndNavigation() throws {
        app.launch()

        let guidedBtn = app.buttons["eyechart.test.startGuidedButton"]
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 15), "启动后应显示全屏视力表主页及分眼引导测验入口")
        saveScreenshot(name: "eyechart_v2_01_fullscreen_home")

        // 1. 进入分眼引导测验 -> 遮右眼引导页
        moveFocus(to: guidedBtn, directions: [.up, .left, .down])
        XCTAssertTrue(guidedBtn.hasFocus, "焦点应落在分眼引导测验按钮上")
        remote.press(.select)

        let confirmLeftBtn = app.buttons["eyechart.guided.confirmOcclusion.left"]
        XCTAssertTrue(confirmLeftBtn.waitForExistence(timeout: 8), "应显示左眼测验遮眼引导")
        saveScreenshot(name: "eyechart_v2_02_occlusion_guide")

        // 2. 确认遮挡进入单视标互动页面
        moveFocus(to: confirmLeftBtn, directions: [.left, .down, .up])
        remote.press(.select)
        let answerRightBtn = app.buttons["eyechart.guided.answer.right"]
        XCTAssertTrue(answerRightBtn.waitForExistence(timeout: 8), "应显示互动辨识方向面板")
        saveScreenshot(name: "eyechart_v2_03_interactive_prompt")

        // 退出互动测验返回全屏视力表
        remote.press(.menu)
        if !guidedBtn.waitForExistence(timeout: 4) {
            let exitBtn = app.buttons["eyechart.guided.exitButton"]
            if exitBtn.exists {
                moveFocus(to: exitBtn, directions: [.up, .right])
                remote.press(.select)
            }
        }
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 8))

        // 3. 选定 4.1（左眼）和 4.2（右眼）并查看综合评估报告
        let row41 = app.buttons["eyechart.row.4.1"]
        moveFocus(to: row41, directions: [.down, .left])
        remote.press(.select)
        let row42 = app.buttons["eyechart.row.4.2"]
        moveFocus(to: row42, directions: [.down])
        remote.press(.select)

        let reportBtn = app.buttons["eyechart.test.viewReportButton"]
        XCTAssertTrue(reportBtn.waitForExistence(timeout: 6), "选完双眼排数后应出现查看报告按钮")
        for _ in 0..<6 {
            if reportBtn.hasFocus || guidedBtn.hasFocus || app.buttons["eyechart.test.eyeToggle.left"].hasFocus {
                break
            }
            remote.press(.up)
            usleep(260_000)
        }
        moveFocus(to: reportBtn, directions: [.right, .left], maxPerDir: 6)
        XCTAssertTrue(reportBtn.hasFocus, "焦点应落在查看报告按钮上")
        remote.press(.select)

        let reportTitle = app.staticTexts["视力检测综合评估报告"]
        XCTAssertTrue(reportTitle.waitForExistence(timeout: 6), "应展示视力检测综合评估报告")
        saveScreenshot(name: "eyechart_v2_04_report")

        // 返回全屏视力表
        remote.press(.menu)
        XCTAssertTrue(guidedBtn.waitForExistence(timeout: 8))

        // 4. 按左 / Menu 唤出侧栏切到「尺寸与距离」并截图
        openSidebarAndSelect(identifier: "nav.calibration", captureSidebarName: "eyechart_v2_05_sidebar")
        let size75Btn = app.buttons["eyechart.calibration.size.75"]
        XCTAssertTrue(size75Btn.waitForExistence(timeout: 6), "应切换到尺寸与距离页面")
        saveScreenshot(name: "eyechart_v2_06_calibration")

        // 5. 唤出侧栏切到「设置」-> 联系反馈卡片截图
        openSidebarAndSelect(identifier: "nav.settings")
        let contactSection = app.buttons["eyechart.settings.section.contact"]
        XCTAssertTrue(contactSection.waitForExistence(timeout: 8), "应显示设置侧栏联系反馈按钮")
        moveFocus(to: contactSection, directions: [.down, .left], maxPerDir: 4)
        XCTAssertTrue(contactSection.hasFocus, "焦点应落在联系反馈按钮上")
        remote.press(.select)

        let telegramCard = app.buttons["eyechart.settings.telegramCard"]
        XCTAssertTrue(telegramCard.waitForExistence(timeout: 6), "应展示官方 Telegram 反馈卡片")
        saveScreenshot(name: "eyechart_v2_07_settings_contact")
    }

    private func openSidebarAndSelect(identifier: String, captureSidebarName: String? = nil) {
        let targetNav = app.buttons[identifier]
        let testingNav = app.buttons["nav.testing"]
        // 在 detailOnly 收起模式下，Sidebar 元素可能存在于层级树但不可命中或未展开，直接按 Menu 唤出侧栏
        if !testingNav.isHittable || testingNav.frame.minX < 0 {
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

    private func moveFocus(to target: XCUIElement, directions: [XCUIRemote.Button], maxPerDir: Int = 6) {
        if target.hasFocus { return }
        for dir in directions {
            for _ in 0..<maxPerDir {
                if target.hasFocus { return }
                remote.press(dir)
                usleep(260_000)
            }
        }
    }

    private func saveScreenshot(name: String) {
        let shot = XCUIScreen.main.screenshot()
        let url = URL(fileURLWithPath: screenshotDir).appendingPathComponent("\(name).png")
        try? shot.pngRepresentation.write(to: url)
    }
}
