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
        ZStack(alignment: .topTrailing) {
            // 100% 铺满整张视力表的全屏灯箱画布
            fullScreenWallChartBoard

            // 仅在右上角悬浮轻巧紧凑功能胶囊
            floatingCornerControls
                .padding(.top, 18)
                .padding(.trailing, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(EyeChartTheme.chartPaper.ignoresSafeArea())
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

    // MARK: - 右上角紧凑半透明控制胶囊浮层（不挤占视力表全屏面积）
    private var floatingCornerControls: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Text(EyeChartL10n.format("chart.params_format", Int(store.tvSizeInches), store.viewingDistanceMeters))
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(EyeChartTheme.textPrimary)
                    .fixedSize()
                Text("•")
                    .foregroundStyle(EyeChartTheme.textMuted)
                Text(activeEye.shortOcclusionPrompt)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(EyeChartTheme.primaryHover)
                    .fixedSize()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().fill(EyeChartTheme.surfaceCard.opacity(0.92)))

            Button {
                startGuidedExam()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "eye.trianglebadge.exclamationmark")
                        .font(.caption.weight(.bold))
                    Text(EyeChartL10n.tr("chart.button.guided"))
                        .font(.caption.weight(.bold))
                        .lineLimit(1)
                        .fixedSize()
                }
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
            }
            .buttonStyle(EyeChartPrimaryButtonStyle(cornerRadius: 12))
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
                    HStack(spacing: 4) {
                        Text(side.badgeSymbol)
                            .font(.caption2.weight(.black))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .background(Circle().fill(isActive ? EyeChartTheme.primary : Color.white.opacity(0.18)))
                            .foregroundStyle(.white)
                        Text(recorded.map { String(format: "%.1f", $0) } ?? side.title)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                            .lineLimit(1)
                            .fixedSize()
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                }
                .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 11, isSelected: isActive))
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.test.eyeToggle.\(side.rawValue)")
            }

            if selectedLeftFivePoint != nil || selectedRightFivePoint != nil {
                Button {
                    saveCurrentMeasurement(modeTitle: "mode.wall.title")
                    modalStage = .report
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.caption.weight(.bold))
                        Text(EyeChartL10n.tr("chart.button.report"))
                            .font(.caption.weight(.bold))
                            .lineLimit(1)
                            .fixedSize()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
                .buttonStyle(EyeChartPrimaryButtonStyle(cornerRadius: 11))
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.test.viewReportButton")
            }

            Button {
                chartSeed += 1
            } label: {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(EyeChartTheme.textPrimary)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 8)
            }
            .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 11))
            .focusEffectDisabled()
            .accessibilityIdentifier("eyechart.test.shuffleButton")
        }
        .padding(6)
        .background(
            Capsule()
                .fill(EyeChartTheme.sidebarBackground.opacity(0.86))
                .overlay(Capsule().stroke(EyeChartTheme.borderMedium, lineWidth: 1))
        )
        .shadow(color: Color.black.opacity(0.28), radius: 12, y: 4)
    }

    // MARK: - 100% 全屏无边框双栏标准对数视力表
    private var fullScreenWallChartBoard: some View {
        GeometryReader { geo in
            let usableHeight = max(720, geo.size.height - 96)
            let rowVerticalPadding = max(10, (usableHeight - 620) / 18)

            ScrollView {
                HStack(alignment: .top, spacing: 24) {
                    VStack(spacing: 12) {
                        ForEach(leftColumnRows) { row in
                            fullScreenChartRow(for: row, isLeftEdge: true, extraVerticalPadding: rowVerticalPadding)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    Rectangle()
                        .fill(Color.black.opacity(0.10))
                        .frame(width: 1.5)
                        .padding(.vertical, 8)

                    VStack(spacing: 12) {
                        ForEach(rightColumnRows) { row in
                            fullScreenChartRow(for: row, isLeftEdge: false, extraVerticalPadding: rowVerticalPadding)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.top, 76)
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
                .frame(minHeight: geo.size.height, alignment: .center)
            }
            .scrollClipDisabled()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }

    private func fullScreenChartRow(
        for row: VisualAcuityRow,
        isLeftEdge: Bool,
        extraVerticalPadding: CGFloat
    ) -> some View {
        let rawPt = EyeChartCalibrationEngine.optotypeSizePoints(
            fivePoint: row.fivePoint,
            tvSizeInches: store.tvSizeInches,
            viewingDistanceMeters: store.viewingDistanceMeters
        )
        let displayPt = min(max(rawPt, 6.0), 112.0)
        let optotypeCount = max(2, min(5, Int(370.0 / max(displayPt + 22.0, 26.0))))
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
                        .font(.system(size: 25, weight: .black, design: .rounded))
                        .foregroundStyle(EyeChartTheme.chartInk)
                    Text("\(row.decimalLabel) · \(row.snellenLabel)")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(EyeChartTheme.chartInk.opacity(0.62))
                        .lineLimit(1)
                        .fixedSize()
                }
                .frame(width: 148, alignment: .leading)

                Spacer(minLength: 6)

                HStack(spacing: max(14, displayPt * 0.55)) {
                    ForEach(0..<optotypeCount, id: \.self) { index in
                        let dir = deterministicDirection(rowIndex: Int(round(row.fivePoint * 10)) + index + chartSeed)
                        EChartOptotypeView(direction: dir, sizePoints: displayPt)
                    }
                }
                .frame(minHeight: max(76, displayPt + extraVerticalPadding * 1.4))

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
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        (isLeftSelected || isRightSelected)
                        ? EyeChartTheme.primary.opacity(0.10)
                        : Color.black.opacity(0.032)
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

            Text(EyeChartL10n.tr(side == .left ? "exam.guide.title.left" : "exam.guide.title.right"))
                .font(.largeTitle.weight(.black))
                .foregroundStyle(EyeChartTheme.textPrimary)

            Text(side.occlusionPrompt)
                .font(.title2.weight(.semibold))
                .foregroundStyle(EyeChartTheme.primaryHover)
                .multilineTextAlignment(.center)

            Text(EyeChartL10n.tr("exam.guide.desc"))
                .font(.callout)
                .foregroundStyle(EyeChartTheme.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 720)

            HStack(spacing: 20) {
                Button {
                    beginOptotypeSequence(for: side)
                } label: {
                    Text(EyeChartL10n.format("exam.guide.confirm", side.title))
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
                    Text(EyeChartL10n.tr("exam.guide.back"))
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
        let occludedHint = EyeChartL10n.tr(side == .left ? "exam.prompt.keep_occluded.left" : "exam.prompt.keep_occluded.right")

        return VStack(spacing: 28) {
            HStack {
                HStack(spacing: 10) {
                    Circle().fill(EyeChartTheme.primary).frame(width: 10, height: 10)
                    Text(EyeChartL10n.format("exam.prompt.testing", side.title, occludedHint))
                        .font(.headline.weight(.bold))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                }

                Spacer()

                Text(EyeChartL10n.format("exam.prompt.row_info", row.fivePointLabel, row.decimalLabel))
                    .font(.headline.weight(.bold))
                    .foregroundStyle(EyeChartTheme.primaryHover)

                Button {
                    modalStage = nil
                } label: {
                    Text(EyeChartL10n.tr("exam.prompt.exit"))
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
                Text(EyeChartL10n.tr("exam.prompt.instruction"))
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
                        Text(EyeChartL10n.tr("report.title"))
                            .font(.title2.weight(.bold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                            .accessibilityIdentifier("eyechart.report.title")
                        Text(summary.clinicalHeadline)
                            .font(.callout)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                    }

                    Spacer()
                }

                HStack(spacing: 20) {
                    eyeResultCard(title: EyeChartL10n.tr("report.eye_card.left"), value: selectedLeftFivePoint, accent: EyeChartTheme.primary)
                    eyeResultCard(title: EyeChartL10n.tr("report.eye_card.right"), value: selectedRightFivePoint, accent: EyeChartTheme.accentWarm)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text(EyeChartL10n.tr("report.balance.title"))
                        .font(.headline)
                        .foregroundStyle(EyeChartTheme.textPrimary)
                    Text(summary.binauralBalanceNote)
                        .font(.callout.weight(.medium))
                        .foregroundStyle(EyeChartTheme.primaryHover)
                    Text(EyeChartL10n.format("report.balance.params", Int(store.tvSizeInches), store.viewingDistanceMeters))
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
                    Text(EyeChartL10n.tr("report.tips.title"))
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
                        Text(EyeChartL10n.tr("report.button.retry"))
                            .font(.headline.weight(.bold))
                            .padding(.horizontal, 26)
                            .padding(.vertical, 15)
                    }
                    .buttonStyle(EyeChartPrimaryButtonStyle(cornerRadius: 16))
                    .focusEffectDisabled()

                    Button {
                        modalStage = nil
                    } label: {
                        Text(EyeChartL10n.tr("report.button.back"))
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
        .scrollClipDisabled()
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
                    Text(EyeChartL10n.format("report.eye_card.decimal_snellen", row.decimalLabel, row.snellenLabel))
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(accent)
                }
            } else {
                Text(EyeChartL10n.tr("report.eye_card.untested"))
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
            saveCurrentMeasurement(modeTitle: "mode.guided.title")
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
