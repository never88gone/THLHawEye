import SwiftUI

struct EyeChartTestingView: View {
    @ObservedObject var store: EyeChartStore
    var focusTrigger: Int = 0
    var onRequestFocusSidebar: () -> Void = {}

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

    private enum TestingFocusTarget: Hashable {
        case startGuided
    }

    @State private var activeEye: EyeSide = .left
    @State private var selectedLeftFivePoint: Double?
    @State private var selectedRightFivePoint: Double?
    @State private var modalStage: ExamModalStage?
    @State private var chartSeed: Int = 1
    @FocusState private var focusedTarget: TestingFocusTarget?

    @State private var currentRowIndex: Int = 6
    @State private var currentDirection: OptotypeDirection = .right
    @State private var correctInRow: Int = 0
    @State private var wrongInRow: Int = 0
    @State private var highestPassedFivePoint: Double?
    @State private var lastSavedSignature: String?

    private let rows = EyeChartCalibrationEngine.standardRows
    private var leftColumnRows: [VisualAcuityRow] { Array(rows.prefix(7)) }   // 4.0 ~ 4.6
    private var rightColumnRows: [VisualAcuityRow] { Array(rows.suffix(7)) }  // 4.7 ~ 5.3

    var body: some View {
        VStack(spacing: 12) {
            compactTopBar

            fullScreenWallChartBoard
        }
        .padding(.top, 10)
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onChange(of: focusTrigger) { _, _ in
            focusedTarget = .startGuided
        }
        .fullScreenCover(item: $modalStage) { stage in
            ZStack {
                EyeChartTheme.backgroundGradient.ignoresSafeArea()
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

    // MARK: - 紧凑全屏顶部工具条（左侧留空给折叠导航指示胶囊）
    private var compactTopBar: some View {
        HStack(spacing: 12) {
            Spacer().frame(width: 200)

            HStack(spacing: 8) {
                Text("\(Int(store.tvSizeInches))\" · \(String(format: "%.1fm", store.viewingDistanceMeters))")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(EyeChartTheme.textPrimary)
                    .fixedSize()
                Text("•")
                    .foregroundStyle(EyeChartTheme.textMuted)
                Text(activeEye == .left ? "测左眼（遮右眼）" : "测右眼（遮左眼）")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(EyeChartTheme.primaryHover)
                    .fixedSize()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(EyeChartTheme.surfaceCard)
                    .overlay(Capsule().stroke(EyeChartTheme.borderSubtle, lineWidth: 1))
            )

            Spacer(minLength: 8)

            HStack(spacing: 10) {
                Button {
                    startGuidedExam()
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "eye.trianglebadge.exclamationmark")
                            .font(.callout.weight(.bold))
                        Text("分眼引导测验")
                            .font(.callout.weight(.bold))
                            .lineLimit(1)
                            .fixedSize()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .buttonStyle(EyeChartPrimaryButtonStyle(cornerRadius: 14))
                .focusEffectDisabled()
                .focused($focusedTarget, equals: .startGuided)
                .accessibilityIdentifier("eyechart.test.startGuidedButton")
                .onMoveCommand { direction in
                    if direction == .left {
                        onRequestFocusSidebar()
                    }
                }

                ForEach(EyeSide.allCases) { side in
                    let isActive = activeEye == side
                    let recorded = side == .left ? selectedLeftFivePoint : selectedRightFivePoint
                    Button {
                        activeEye = side
                    } label: {
                        HStack(spacing: 6) {
                            Text(side.badgeSymbol)
                                .font(.caption2.weight(.black))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Circle().fill(isActive ? EyeChartTheme.primary : Color.white.opacity(0.16)))
                                .foregroundStyle(.white)
                            Text(recorded.map { "\(side.title) \(String(format: "%.1f", $0))" } ?? side.title)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(EyeChartTheme.textPrimary)
                                .lineLimit(1)
                                .fixedSize()
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                    }
                    .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 12, isSelected: isActive))
                    .focusEffectDisabled()
                    .accessibilityIdentifier("eyechart.test.eyeToggle.\(side.rawValue)")
                }

                if selectedLeftFivePoint != nil || selectedRightFivePoint != nil {
                    Button {
                        saveCurrentMeasurement(modeTitle: "全屏标准表自测")
                        modalStage = .report
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "doc.text.magnifyingglass")
                            Text("查看报告")
                                .font(.callout.weight(.bold))
                                .lineLimit(1)
                                .fixedSize()
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                    }
                    .buttonStyle(EyeChartPrimaryButtonStyle(cornerRadius: 12))
                    .focusEffectDisabled()
                    .accessibilityIdentifier("eyechart.test.viewReportButton")
                }

                Button {
                    chartSeed += 1
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                }
                .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 12))
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.test.shuffleButton")
            }
        }
    }

    // MARK: - 全屏双栏标准对数视力表灯箱
    private var fullScreenWallChartBoard: some View {
        ScrollView {
            HStack(alignment: .top, spacing: 20) {
                VStack(spacing: 12) {
                    ForEach(leftColumnRows) { row in
                        fullScreenChartRow(for: row, isLeftEdge: true)
                    }
                }
                .frame(maxWidth: .infinity)

                Rectangle()
                    .fill(Color.black.opacity(0.09))
                    .frame(width: 1.5)
                    .padding(.vertical, 6)

                VStack(spacing: 12) {
                    ForEach(rightColumnRows) { row in
                        fullScreenChartRow(for: row, isLeftEdge: false)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(EyeChartTheme.chartPaper)
                .shadow(color: Color.black.opacity(0.45), radius: 22, y: 8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(EyeChartTheme.borderSubtle, lineWidth: 1.2)
        )
    }

    private func fullScreenChartRow(for row: VisualAcuityRow, isLeftEdge: Bool) -> some View {
        let rawPt = EyeChartCalibrationEngine.optotypeSizePoints(
            fivePoint: row.fivePoint,
            tvSizeInches: store.tvSizeInches,
            viewingDistanceMeters: store.viewingDistanceMeters
        )
        // 在双栏全屏灯箱中保留精确物理相对比例，同时保证极大排与极小排都稳妥可辨识
        let displayPt = min(max(rawPt, 6.0), 116.0)
        let optotypeCount = max(2, min(5, Int(370.0 / max(displayPt + 20.0, 26.0))))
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
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(row.fivePointLabel)
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(EyeChartTheme.chartInk)
                    Text("\(row.decimalLabel) · \(row.snellenLabel)")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(EyeChartTheme.chartInk.opacity(0.62))
                        .lineLimit(1)
                        .fixedSize()
                }
                .frame(width: 150, alignment: .leading)

                Spacer(minLength: 6)

                HStack(spacing: max(14, displayPt * 0.55)) {
                    ForEach(0..<optotypeCount, id: \.self) { index in
                        let dir = deterministicDirection(rowIndex: Int(round(row.fivePoint * 10)) + index + chartSeed)
                        EChartOptotypeView(direction: dir, sizePoints: displayPt)
                    }
                }
                .frame(minHeight: max(64, displayPt + 18))

                Spacer(minLength: 6)

                HStack(spacing: 6) {
                    if isLeftSelected {
                        eyeBadgeTag("L", color: EyeChartTheme.primary, textColor: .white)
                    }
                    if isRightSelected {
                        eyeBadgeTag("R", color: EyeChartTheme.accentWarm, textColor: .black)
                    }
                    Text(String(format: "%.1fmm", EyeChartCalibrationEngine.optotypeSizeMm(fivePoint: row.fivePoint, viewingDistanceMeters: store.viewingDistanceMeters)))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(EyeChartTheme.chartInk.opacity(0.50))
                }
                .frame(minWidth: 86, alignment: .trailing)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        (isLeftSelected || isRightSelected)
                        ? EyeChartTheme.primary.opacity(0.10)
                        : Color.black.opacity(0.035)
                    )
            )
        }
        .buttonStyle(WallRowButtonStyle(isSelected: isLeftSelected || isRightSelected))
        .focusEffectDisabled()
        .accessibilityIdentifier("eyechart.row.\(row.fivePointLabel)")
        .onMoveCommand { direction in
            if direction == .left && isLeftEdge {
                onRequestFocusSidebar()
            }
        }
    }

    private func eyeBadgeTag(_ title: String, color: Color, textColor: Color) -> some View {
        Text(title)
            .font(.caption2.weight(.black))
            .foregroundStyle(textColor)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Capsule().fill(color))
    }

    // MARK: - 全屏分眼遮眼引导页
    private func occlusionGuideView(for side: EyeSide) -> some View {
        VStack(spacing: 28) {
            ZStack {
                Circle()
                    .fill(EyeChartTheme.primary.opacity(0.16))
                    .frame(width: 112, height: 112)
                Image(systemName: side == .left ? "eye.fill" : "eye.circle.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(EyeChartTheme.primary)
            }

            Text(side == .left ? "第一步：检测左眼" : "第二步：检测右眼")
                .font(.largeTitle.weight(.black))
                .foregroundStyle(EyeChartTheme.textPrimary)

            Text(side.occlusionPrompt)
                .font(.title2.weight(.semibold))
                .foregroundStyle(EyeChartTheme.primaryHover)
                .multilineTextAlignment(.center)

            Text("请轻遮非检测侧眼睛（避免用力按压眼球），保持自然睁眼注视屏幕。")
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
                    Text("返回全屏视力表")
                        .font(.headline)
                        .foregroundStyle(EyeChartTheme.textPrimary)
                        .padding(.horizontal, 26)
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
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(EyeChartTheme.borderSubtle, lineWidth: 1.5)
                )
        )
    }

    // MARK: - 全屏分眼互动辨识页
    private func interactivePromptView(for side: EyeSide) -> some View {
        let row = rows[currentRowIndex]
        let rawPt = EyeChartCalibrationEngine.optotypeSizePoints(
            fivePoint: row.fivePoint,
            tvSizeInches: store.tvSizeInches,
            viewingDistanceMeters: store.viewingDistanceMeters
        )
        let displayPt = min(max(rawPt, 8.0), 260.0)

        return VStack(spacing: 28) {
            HStack {
                HStack(spacing: 10) {
                    Circle().fill(EyeChartTheme.primary).frame(width: 10, height: 10)
                    Text("正在检测：\(side.title)（\(side == .left ? "请保持遮挡右眼" : "请保持遮挡左眼")）")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                }

                Spacer()

                Text("当前视标排：\(row.fivePointLabel)（小数 \(row.decimalLabel)）")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(EyeChartTheme.primaryHover)

                Button {
                    modalStage = nil
                } label: {
                    Text("退出测验")
                        .font(.callout.weight(.semibold))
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
                    .frame(width: 620, height: 390)
                    .shadow(color: .black.opacity(0.42), radius: 26, y: 12)

                EChartOptotypeView(direction: currentDirection, sizePoints: displayPt)
            }

            VStack(spacing: 14) {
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
                            .padding(.horizontal, 24)
                            .padding(.vertical, 15)
                        }
                        .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 16))
                        .focusEffectDisabled()
                        .accessibilityIdentifier("eyechart.guided.answer.\(dir.rawValue)")
                    }
                }
            }
        }
    }

    // MARK: - 综合评估报告页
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
                        .foregroundStyle(.white)
                        .padding(.horizontal, 22)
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
                    eyeResultCard(title: "左眼（L）视力", value: selectedLeftFivePoint, accent: EyeChartTheme.primary)
                    eyeResultCard(title: "右眼（R）视力", value: selectedRightFivePoint, accent: EyeChartTheme.accentWarm)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("双眼平衡与视距参考")
                        .font(.headline)
                        .foregroundStyle(EyeChartTheme.textPrimary)
                    Text(summary.binauralBalanceNote)
                        .font(.callout.weight(.medium))
                        .foregroundStyle(EyeChartTheme.primaryHover)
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
                                .foregroundStyle(EyeChartTheme.primary)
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
                        Text("返回全屏视力表")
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
            .padding(44)
        }
    }

    private func eyeResultCard(title: String, value: Double?, accent: Color) -> some View {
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
                        .foregroundStyle(accent)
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
        currentRowIndex = 6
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
                            isFocused
                            ? EyeChartTheme.focusedBorderColor
                            : (isSelected ? EyeChartTheme.primary.opacity(0.65) : Color.black.opacity(0.06)),
                            lineWidth: isFocused ? 4 : (isSelected ? 2 : 1)
                        )
                )
                .scaleEffect(configuration.isPressed ? 0.99 : (isFocused ? 1.018 : 1.0))
                .shadow(color: isFocused ? EyeChartTheme.focusedShadowColor : .clear, radius: 10, y: 4)
                .animation(.spring(response: 0.22, dampingFraction: 0.8), value: isFocused)
        }
    }
}
