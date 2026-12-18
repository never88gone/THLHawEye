import SwiftUI

struct EyeChartHistoryView: View {
    @ObservedObject var store: EyeChartStore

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
                        Text("视力检测历史档案")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text("记录保存在本机，便于追踪不同时期双眼视力变化与屏幕环境")
                            .font(.callout)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                    }

                    Spacer()

                    if !store.records.isEmpty {
                        Button {
                            store.clearRecords()
                        } label: {
                            Label("清空记录", systemImage: "trash")
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(Color(red: 0.96, green: 0.42, blue: 0.46))
                                .padding(.horizontal, 18)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 14))
                        .focusEffectDisabled()
                    }
                }

                if store.records.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "waveform.path.ecg.rectangle")
                            .font(.system(size: 54))
                            .foregroundStyle(EyeChartTheme.textSecondary)
                        Text("暂无视力检测记录")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text("在「视力检测」中完成整表选择或分眼互动测验后，评估档案将自动保存至此。")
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
            .padding(36)
        }
        .background(EyeChartTheme.background)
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
                        .foregroundStyle(.black)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(EyeChartTheme.badgeColor(named: summary.levelBadgeColorName)))

                    Text(record.modeTitle)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                }

                Text(
                    "\(Self.dateFormatter.string(from: record.measuredAt)) · \(Int(record.tvSizeInches))\" 电视 · 视距 \(String(format: "%.1f", record.viewingDistanceMeters))m"
                )
                .font(.caption)
                .foregroundStyle(EyeChartTheme.textSecondary)
            }

            Spacer()

            HStack(spacing: 22) {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("左眼")
                        .font(.caption2)
                        .foregroundStyle(EyeChartTheme.textSecondary)
                    Text(record.leftEyeFivePoint.map { String(format: "%.1f", $0) } ?? "--")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(EyeChartTheme.accent)
                }

                VStack(alignment: .trailing, spacing: 2) {
                    Text("右眼")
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
