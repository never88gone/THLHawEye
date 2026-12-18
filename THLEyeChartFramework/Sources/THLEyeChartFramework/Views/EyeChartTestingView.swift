import SwiftUI

struct EyeChartTestingView: View {
    @ObservedObject var store: EyeChartStore

    private enum ExamModalStage: Identifiable, Equatable {
        case occlusionGuide(EyeSide)
        case optotypePrompt(EyeSide)
        case report

        var id: String {
            switch self {
            case .occlusionGuide(let side): return "occlusion_\(side.rawValue)"
            case .optotypePrompt(let side): return "prompt_\(side.rawValue)"
            case .report: return "report"
            }
        }
    }

    @State private var interactionMode: EyeChartInteractionMode = .fullWallChart
    @State private var activeEye: EyeSide = .left
    @State private var selectedLeftFivePoint: Double?
    @State private var selectedRightFivePoint: Double?
    @State private var modalStage: ExamModalStage?
    @State private var chartSeed: Int = 1

    // 分眼互动状态机
    @State private var currentRowIndex: Int = 6 // 4.6 起步
    @State private var currentDirection: OptotypeDirection = .right
    @State private var correctInRow: Int = 0
    @State private var wrongInRow: Int = 0
    @State private var highestPassedFivePoint: Double?
    @State private var lastSavedSignature: String?

    private let rows = EyeChartCalibrationEngine.standardRows

    var body: some View {
        ZStack {
            EyeChartTheme.background.ignoresSafeArea()
            overviewContent
        }
        .fullScreenCover(item: $modalStage) { stage in
            ZStack {
                EyeChartTheme.background.ignoresSafeArea()
                switch stage {
                case .occlusionGuide(let side):
                    occlusionGuideView(for: side)
                case .optotypePrompt(let side):
                    interactivePromptView(for: side)
                case .report:
                    reportSummaryView
                }
            }
        }
    }

    // MARK: - 整表总览模式
    private var overviewContent: some View {
        VStack(spacing: 18) {
            topControlBanner

            HStack(spacing: 18) {
                Button {
                    startGuidedExam()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "eye.trianglebadge.exclamationmark")
                            .font(.title3)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("开始分眼引导互动测验")
                                .font(.headline.weight(.bold))
                            Text("遮右眼测左眼 → 遮左眼测右眼 → 生成视力报告")
                                .font(.caption)
                                .foregroundStyle(EyeChartTheme.textSecondary)
                        }
                    }
                    .foregroundStyle(EyeChartTheme.textPrimary)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 14)
                }
                .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 16, isSelected: true))
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.test.startGuidedButton")

                eyeSwitchToggleCard

                if selectedLeftFivePoint != nil || selectedRightFivePoint != nil {
                    Button {
                        saveCurrentMeasurement(modeTitle: "标准整表自测")
                        modalStage = .report
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "doc.text.magnifyingglass")
                            Text("生成分析报告")
                                .font(.headline.weight(.semibold))
                        }
                        .padding(.horizontal, 22)
                        .padding(.vertical, 16)
                    }
                    .buttonStyle(EyeChartPrimaryButtonStyle(cornerRadius: 16))
                    .focusEffectDisabled()
                    .accessibilityIdentifier("eyechart.test.viewReportButton")
                }

                Spacer()

                Button {
                    chartSeed += 1
                } label: {
                    Label("刷新视标朝向", systemImage: "arrow.triangle.2.circlepath")
                        .font(.callout.weight(.medium))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                }
                .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 14))
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.test.shuffleButton")
            }

            if let advisory = EyeChartCalibrationEngine.calibrationAdvisory(
                tvSizeInches: store.tvSizeInches,
                viewingDistanceMeters: store.viewingDistanceMeters
            ) {
                HStack(spacing: 10) {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(EyeChartTheme.accentWarm)
                    Text(advisory)
                        .font(.caption)
                        .foregroundStyle(EyeChartTheme.textPrimary)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(EyeChartTheme.accentWarm.opacity(0.14))
                )
            }

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(rows) { row in
                        wallChartRowCard(for: row)
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(EyeChartTheme.chartPaper)
                )
                .padding(.bottom, 12)
            }
        }
        .padding(.horizontal, 36)
        .padding(.top, 20)
        .padding(.bottom, 16)
    }

    private var topControlBanner: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("国家标准对数视力表（GB/T 11533）")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(EyeChartTheme.textPrimary)
                Text(activeEye.occlusionPrompt + "，选择能看清开口方向的最小一排")
                    .font(.callout)
                    .foregroundStyle(EyeChartTheme.accent)
            }

            Spacer()

            HStack(spacing: 16) {
                statPill(title: "屏幕", value: "\(Int(store.tvSizeInches)) 英寸")
                statPill(title: "视距", value: String(format: "%.1f 米", store.viewingDistanceMeters))
                statPill(
                    title: "左眼",
                    value: selectedLeftFivePoint.map { String(format: "%.1f", $0) } ?? "待测"
                )
                statPill(
                    title: "右眼",
                    value: selectedRightFivePoint.map { String(format: "%.1f", $0) } ?? "待测"
                )
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(EyeChartTheme.surfaceElevated)
        )
    }

    private func statPill(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(EyeChartTheme.textSecondary)
            Text(value)
                .font(.callout.weight(.bold))
                .foregroundStyle(EyeChartTheme.textPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(EyeChartTheme.surfaceCard)
        )
    }

    private var eyeSwitchToggleCard: some View {
        HStack(spacing: 10) {
            ForEach(EyeSide.allCases) { side in
                let isActive = activeEye == side
                Button {
                    activeEye = side
                } label: {
                    HStack(spacing: 6) {
                        Text(side.badgeSymbol)
                            .font(.caption.weight(.black))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Circle().fill(isActive ? EyeChartTheme.accent : Color.white.opacity(0.2)))
                            .foregroundStyle(isActive ? .black : .white)
                        Text("记录\(side.title)")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                }
                .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 14, isSelected: isActive))
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.test.eyeToggle.\(side.rawValue)")
            }
        }
    }

    private func wallChartRowCard(for row: VisualAcuityRow) -> some View {
        let rawPt = EyeChartCalibrationEngine.optotypeSizePoints(
            fivePoint: row.fivePoint,
            tvSizeInches: store.tvSizeInches,
            viewingDistanceMeters: store.viewingDistanceMeters
        )
        let displayPt = min(max(rawPt, 6.0), 170.0)
        let optotypeCount = max(1, min(5, Int(560.0 / max(displayPt + 24.0, 28.0))))
        let isLeftSelected = selectedLeftFivePoint == row.fivePoint
        let isRightSelected = selectedRightFivePoint == row.fivePoint

        return Button {
            if activeEye == .left {
                selectedLeftFivePoint = row.fivePoint
                if selectedRightFivePoint == nil {
                    activeEye = .right
                }
            } else {
                selectedRightFivePoint = row.fivePoint
            }
        } label: {
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(row.fivePointLabel)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(EyeChartTheme.chartInk)
                    Text("\(row.decimalLabel) · \(row.snellenLabel)")
                        .font(.caption)
                        .foregroundStyle(EyeChartTheme.chartInk.opacity(0.65))
                        .lineLimit(1)
                }
                .frame(width: 175, alignment: .leading)

                Spacer()

                HStack(spacing: max(14, displayPt * 0.65)) {
                    ForEach(0..<optotypeCount, id: \.self) { index in
                        let dir = deterministicDirection(rowIndex: Int(round(row.fivePoint * 10)) + index + chartSeed)
                        EChartOptotypeView(direction: dir, sizePoints: displayPt)
                    }
                }
                .frame(minHeight: max(36, displayPt + 12))

                Spacer()

                HStack(spacing: 8) {
                    if isLeftSelected {
                        eyeBadgeTag("左眼", color: EyeChartTheme.accent)
                    }
                    if isRightSelected {
                        eyeBadgeTag("右眼", color: EyeChartTheme.accentWarm)
                    }
                    Text(
                        (activeEye == .left && isLeftSelected) || (activeEye == .right && isRightSelected)
                        ? "已设为\(activeEye.title)"
                        : String(format: "物理 %.1fmm · 设为%@", EyeChartCalibrationEngine.optotypeSizeMm(fivePoint: row.fivePoint, viewingDistanceMeters: store.viewingDistanceMeters), activeEye.title)
                    )
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(EyeChartTheme.chartInk.opacity(0.75))
                }
                .frame(minWidth: 220, alignment: .trailing)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        (isLeftSelected || isRightSelected)
                        ? Color(red: 0.86, green: 0.96, blue: 0.95)
                        : Color.black.opacity(0.03)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(
                        (isLeftSelected || isRightSelected)
                        ? EyeChartTheme.accent
                        : Color.black.opacity(0.08),
                        lineWidth: 2
                    )
            )
        }
        .buttonStyle(WallRowButtonStyle(isSelected: isLeftSelected || isRightSelected))
        .focusEffectDisabled()
        .accessibilityIdentifier("eyechart.row.\(row.fivePointLabel)")
    }

    private func eyeBadgeTag(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.caption2.weight(.bold))
            .foregroundStyle(.black)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(color))
    }

    // MARK: - 分眼引导过渡画面
    private func occlusionGuideView(for side: EyeSide) -> some View {
        VStack(spacing: 28) {
            Image(systemName: side == .left ? "eye.fill" : "eye.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(EyeChartTheme.accent)

            Text(side == .left ? "第一步：检测左眼" : "第二步：检测右眼")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(EyeChartTheme.textPrimary)

            Text(side.occlusionPrompt)
                .font(.title2.weight(.medium))
                .foregroundStyle(EyeChartTheme.accent)
                .multilineTextAlignment(.center)

            Text("请勿用力按压眼球，保持自然睁眼状态；确认遮挡好另一侧眼睛后按下确定开始。")
                .font(.callout)
                .foregroundStyle(EyeChartTheme.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 720)

            HStack(spacing: 20) {
                Button {
                    beginOptotypeSequence(for: side)
                } label: {
                    Text("我已遮好，开始\(side.title)检测")
                        .font(.headline.weight(.bold))
                        .padding(.horizontal, 34)
                        .padding(.vertical, 16)
                }
                .buttonStyle(EyeChartPrimaryButtonStyle(cornerRadius: 16))
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.guided.confirmOcclusion.\(side.rawValue)")

                Button {
                    modalStage = nil
                } label: {
                    Text("返回整表自测")
                        .font(.headline)
                        .foregroundStyle(EyeChartTheme.textPrimary)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 16)
                }
                .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 16))
                .focusEffectDisabled()
            }
        }
        .padding(48)
        .frame(maxWidth: 920)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(EyeChartTheme.surfaceElevated)
        )
    }

    // MARK: - 分眼互动辨识画面
    private func interactivePromptView(for side: EyeSide) -> some View {
        let row = rows[currentRowIndex]
        let rawPt = EyeChartCalibrationEngine.optotypeSizePoints(
            fivePoint: row.fivePoint,
            tvSizeInches: store.tvSizeInches,
            viewingDistanceMeters: store.viewingDistanceMeters
        )
        let displayPt = min(max(rawPt, 8.0), 260.0)

        return VStack(spacing: 26) {
            HStack {
                Text("正在检测：\(side.title)（\(side == .left ? "请保持遮挡右眼" : "请保持遮挡左眼")）")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(EyeChartTheme.accent)

                Spacer()

                Text("当前视标排：\(row.fivePointLabel)（小数 \(row.decimalLabel)）")
                    .font(.headline)
                    .foregroundStyle(EyeChartTheme.textPrimary)

                Button {
                    modalStage = nil
                } label: {
                    Text("退出测验")
                        .font(.callout)
                        .foregroundStyle(EyeChartTheme.textSecondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                }
                .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 12))
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.guided.exitButton")
            }
            .padding(.horizontal, 48)

            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(EyeChartTheme.chartPaper)
                    .frame(width: 520, height: 340)
                    .shadow(color: .black.opacity(0.28), radius: 24, y: 10)

                EChartOptotypeView(direction: currentDirection, sizePoints: displayPt)
            }

            VStack(spacing: 12) {
                Text("请选择上方 E 字视标的开口方向（同排答对 2 次自动升级）")
                    .font(.callout)
                    .foregroundStyle(EyeChartTheme.textSecondary)

                HStack(spacing: 18) {
                    ForEach(OptotypeDirection.allCases, id: \.self) { dir in
                        Button {
                            submitInteractiveAnswer(dir, for: side)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: dir.symbolName)
                                    .font(.headline.weight(.bold))
                                Text(dir.title)
                                    .font(.headline.weight(.semibold))
                            }
                            .foregroundStyle(EyeChartTheme.textPrimary)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 14)
                        }
                        .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 16))
                        .focusEffectDisabled()
                        .accessibilityIdentifier("eyechart.guided.answer.\(dir.rawValue)")
                    }
                }
            }
        }
    }

    // MARK: - 分析报告页面
    private var reportSummaryView: some View {
        let summary = EyeChartCalibrationEngine.evaluateReport(
            leftFivePoint: selectedLeftFivePoint,
            rightFivePoint: selectedRightFivePoint
        )

        return ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack(spacing: 18) {
                    Text(summary.levelTitle)
                        .font(.title2.weight(.black))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            Capsule().fill(EyeChartTheme.badgeColor(named: summary.levelBadgeColorName))
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text("视力检测综合评估报告")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text(summary.clinicalHeadline)
                            .font(.callout)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                    }

                    Spacer()
                }

                HStack(spacing: 20) {
                    eyeResultCard(title: "左眼（L）视力", value: selectedLeftFivePoint)
                    eyeResultCard(title: "右眼（R）视力", value: selectedRightFivePoint)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("双眼平衡与视距参考")
                        .font(.headline)
                        .foregroundStyle(EyeChartTheme.textPrimary)
                    Text(summary.binauralBalanceNote)
                        .font(.callout)
                        .foregroundStyle(EyeChartTheme.accent)
                    Text("校准参数：\(Int(store.tvSizeInches)) 英寸电视 · 观看距离 \(String(format: "%.1f", store.viewingDistanceMeters)) 米")
                        .font(.caption)
                        .foregroundStyle(EyeChartTheme.textSecondary)
                }
                .padding(22)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(EyeChartTheme.surfaceElevated)
                )

                VStack(alignment: .leading, spacing: 10) {
                    Text("护眼与复查建议")
                        .font(.headline)
                        .foregroundStyle(EyeChartTheme.textPrimary)
                    ForEach(summary.recommendations, id: \.self) { tip in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(EyeChartTheme.accent)
                            Text(tip)
                                .font(.callout)
                                .foregroundStyle(EyeChartTheme.textSecondary)
                        }
                    }
                }
                .padding(22)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(EyeChartTheme.surfaceElevated)
                )

                HStack(spacing: 18) {
                    Button {
                        startGuidedExam()
                    } label: {
                        Text("重新分眼测验")
                            .font(.headline.weight(.bold))
                            .padding(.horizontal, 26)
                            .padding(.vertical, 15)
                    }
                    .buttonStyle(EyeChartPrimaryButtonStyle(cornerRadius: 16))
                    .focusEffectDisabled()

                    Button {
                        modalStage = nil
                    } label: {
                        Text("返回标准视力表")
                            .font(.headline)
                            .foregroundStyle(EyeChartTheme.textPrimary)
                            .padding(.horizontal, 26)
                            .padding(.vertical, 15)
                    }
                    .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 16))
                    .focusEffectDisabled()
                    .accessibilityIdentifier("eyechart.report.backToChartButton")
                }
            }
            .padding(36)
        }
    }

    private func eyeResultCard(title: String, value: Double?) -> some View {
        let row = value.map { EyeChartCalibrationEngine.row(forFivePoint: $0) }
        return VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(EyeChartTheme.textSecondary)

            if let row {
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    Text(row.fivePointLabel)
                        .font(.system(size: 52, weight: .black, design: .rounded))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                    Text("小数 \(row.decimalLabel) · \(row.snellenLabel)")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(EyeChartTheme.accent)
                }
            } else {
                Text("未检测")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(EyeChartTheme.textSecondary)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(EyeChartTheme.surfaceElevated)
        )
    }

    // MARK: - 逻辑辅助方法
    private func startGuidedExam() {
        selectedLeftFivePoint = nil
        selectedRightFivePoint = nil
        lastSavedSignature = nil
        modalStage = .occlusionGuide(.left)
    }

    private func beginOptotypeSequence(for side: EyeSide) {
        currentRowIndex = 6 // 从 4.6 起测
        correctInRow = 0
        wrongInRow = 0
        highestPassedFivePoint = nil
        currentDirection = OptotypeDirection.allCases.randomElement() ?? .right
        modalStage = .optotypePrompt(side)
    }

    private func submitInteractiveAnswer(_ direction: OptotypeDirection, for side: EyeSide) {
        let row = rows[currentRowIndex]
        if direction == currentDirection {
            correctInRow += 1
            if correctInRow >= 2 || currentRowIndex < 6 {
                highestPassedFivePoint = row.fivePoint
                if currentRowIndex >= rows.count - 1 {
                    finishEyeExam(side: side, finalScore: row.fivePoint)
                    return
                }
                currentRowIndex += 1
                correctInRow = 0
                wrongInRow = 0
            }
        } else {
            wrongInRow += 1
            if wrongInRow >= 2 {
                if let passed = highestPassedFivePoint {
                    finishEyeExam(side: side, finalScore: passed)
                } else if currentRowIndex > 0 {
                    currentRowIndex -= 1
                    correctInRow = 0
                    wrongInRow = 0
                } else {
                    finishEyeExam(side: side, finalScore: rows[0].fivePoint)
                }
                return
            }
        }
        // 生成与上次尽量不同的新方向
        let others = OptotypeDirection.allCases.filter { $0 != currentDirection }
        currentDirection = others.randomElement() ?? .right
    }

    private func finishEyeExam(side: EyeSide, finalScore: Double) {
        if side == .left {
            selectedLeftFivePoint = finalScore
            modalStage = .occlusionGuide(.right)
        } else {
            selectedRightFivePoint = finalScore
            saveCurrentMeasurement(modeTitle: "分眼引导互动测验")
            modalStage = .report
        }
    }

    private func saveCurrentMeasurement(modeTitle: String) {
        let signature = "\(modeTitle)-\(selectedLeftFivePoint ?? -1)-\(selectedRightFivePoint ?? -1)-\(Int(store.tvSizeInches))-\(store.viewingDistanceMeters)"
        guard signature != lastSavedSignature else { return }
        lastSavedSignature = signature
        store.addRecord(
            VisionMeasurementRecord(
                tvSizeInches: store.tvSizeInches,
                viewingDistanceMeters: store.viewingDistanceMeters,
                leftEyeFivePoint: selectedLeftFivePoint,
                rightEyeFivePoint: selectedRightFivePoint,
                modeTitle: modeTitle
            )
        )
    }

    private func deterministicDirection(rowIndex: Int) -> OptotypeDirection {
        let all = OptotypeDirection.allCases
        return all[abs(rowIndex * 7 + 3) % all.count]
    }
}

private struct WallRowButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        WallRowBody(configuration: configuration, isSelected: isSelected)
    }

    private struct WallRowBody: View {
        @Environment(\.isFocused) private var isFocused
        let configuration: Configuration
        let isSelected: Bool

        var body: some View {
            configuration.label
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(
                            isFocused ? EyeChartTheme.accent : (isSelected ? EyeChartTheme.accent.opacity(0.75) : .clear),
                            lineWidth: isFocused ? 4 : 2
                        )
                )
                .scaleEffect(configuration.isPressed ? 0.99 : (isFocused ? 1.015 : 1.0))
                .animation(.easeOut(duration: 0.14), value: isFocused)
        }
    }
}
