import SwiftUI

struct EyeChartHistoryView: View {
    @ObservedObject var store: EyeChartStore
    var onRequestFocusSidebar: () -> Void = {}

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f
    }()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(EyeChartL10n.tr("history.title"))
                            .font(.title2.weight(.bold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text(EyeChartL10n.tr("history.subtitle"))
                            .font(.callout)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                    }

                    Spacer()

                    if !store.records.isEmpty {
                        Button {
                            store.clearRecords()
                        } label: {
                            Label(EyeChartL10n.tr("history.clear"), systemImage: "trash")
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(EyeChartTheme.primaryHover)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 14))
                        .focusEffectDisabled()
                        .onMoveCommand { direction in
                            if direction == .left {
                                onRequestFocusSidebar()
                            }
                        }
                    }
                }
                .padding(.top, 20)

                if store.records.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "waveform.path.ecg.rectangle")
                            .font(.system(size: 54))
                            .foregroundStyle(EyeChartTheme.textSecondary)
                        Text(EyeChartL10n.tr("history.empty.title"))
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text(EyeChartL10n.tr("history.empty.desc"))
                            .font(.callout)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(64)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(EyeChartTheme.surfaceElevated)
                    )
                } else {
                    VStack(spacing: 14) {
                        ForEach(store.records) { record in
                            recordRow(record)
                        }
                    }
                }
            }
            .padding(.horizontal, 44)
            .padding(.bottom, 36)
        }
        .scrollClipDisabled()
        .onExitCommand {
            onRequestFocusSidebar()
        }
    }

    private func recordRow(_ record: VisionMeasurementRecord) -> some View {
        let summary = EyeChartCalibrationEngine.evaluateReport(
            leftFivePoint: record.leftEyeFivePoint,
            rightFivePoint: record.rightEyeFivePoint
        )

        return HStack(spacing: 22) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    Text(summary.levelTitle)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(EyeChartTheme.badgeColor(named: summary.levelBadgeColorName)))

                    Text(record.localizedModeTitle)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                }

                Text(
                    EyeChartL10n.format(
                        "history.meta_format",
                        Self.dateFormatter.string(from: record.measuredAt),
                        Int(record.tvSizeInches),
                        record.viewingDistanceMeters
                    )
                )
                .font(.caption)
                .foregroundStyle(EyeChartTheme.textSecondary)
            }

            Spacer()

            HStack(spacing: 22) {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(EyeChartL10n.tr("eye.left"))
                        .font(.caption2)
                        .foregroundStyle(EyeChartTheme.textSecondary)
                    Text(record.leftEyeFivePoint.map { String(format: "%.1f", $0) } ?? "--")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(EyeChartTheme.primaryHover)
                }

                VStack(alignment: .trailing, spacing: 2) {
                    Text(EyeChartL10n.tr("eye.right"))
                        .font(.caption2)
                        .foregroundStyle(EyeChartTheme.textSecondary)
                    Text(record.rightEyeFivePoint.map { String(format: "%.1f", $0) } ?? "--")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(EyeChartTheme.accentWarm)
                }
            }
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(EyeChartTheme.surfaceElevated)
        )
    }
}
