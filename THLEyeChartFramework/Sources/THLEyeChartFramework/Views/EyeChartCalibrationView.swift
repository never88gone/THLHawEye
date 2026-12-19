import SwiftUI

struct EyeChartCalibrationView: View {
    @ObservedObject var store: EyeChartStore
    var focusTrigger: Int = 0
    var onRequestFocusSidebar: () -> Void = {}

    @FocusState private var focusedSize: Double?

    private var ruler50MmPoints: CGFloat {
        let mmPerPt = EyeChartCalibrationEngine.millimetersPerPoint(tvSizeInches: store.tvSizeInches)
        return CGFloat(50.0 / mmPerPt)
    }

    private var advisoryText: String? {
        EyeChartCalibrationEngine.calibrationAdvisory(
            tvSizeInches: store.tvSizeInches,
            viewingDistanceMeters: store.viewingDistanceMeters
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerCard
                    .padding(.top, 20)

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text(EyeChartL10n.tr("calibration.size.title"))
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Spacer()
                        Text(EyeChartL10n.format("calibration.size.current", Int(store.tvSizeInches)))
                            .font(.headline)
                            .foregroundStyle(EyeChartTheme.primaryHover)
                    }

                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 5),
                        spacing: 14
                    ) {
                        ForEach(EyeChartCalibrationEngine.commonTVSizesInches, id: \.self) { size in
                            let selected = abs(store.tvSizeInches - size) < 0.1
                            let isFirstCol = EyeChartCalibrationEngine.commonTVSizesInches.firstIndex(of: size).map { $0 % 5 == 0 } ?? false
                            Button {
                                store.tvSizeInches = size
                            } label: {
                                VStack(spacing: 4) {
                                    Text("\(Int(size))\"")
                                        .font(.title3.weight(.bold))
                                        .foregroundStyle(EyeChartTheme.textPrimary)
                                    Text(EyeChartL10n.format("calibration.size.height", EyeChartCalibrationEngine.physicalScreenHeightMm(diagonalInches: size) / 10.0))
                                        .font(.caption)
                                        .foregroundStyle(EyeChartTheme.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                            }
                            .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 14, isSelected: selected))
                            .focusEffectDisabled()
                            .focused($focusedSize, equals: size)
                            .accessibilityIdentifier("eyechart.calibration.size.\(Int(size))")
                            .onMoveCommand { direction in
                                if direction == .left && isFirstCol {
                                    onRequestFocusSidebar()
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text(EyeChartL10n.tr("calibration.distance.title"))
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Spacer()
                        Text(EyeChartL10n.format("calibration.distance.current", store.viewingDistanceMeters))
                            .font(.headline)
                            .foregroundStyle(EyeChartTheme.primaryHover)
                    }

                    HStack(spacing: 14) {
                        ForEach(EyeChartCalibrationEngine.commonDistancesMeters, id: \.self) { distance in
                            let selected = abs(store.viewingDistanceMeters - distance) < 0.05
                            let isFirst = EyeChartCalibrationEngine.commonDistancesMeters.first == distance
                            let tagKey = distance == 3.0
                                ? "calibration.distance.tag.living_room"
                                : (distance >= 5.0 ? "calibration.distance.tag.standard" : "calibration.distance.tag.close")
                            Button {
                                store.viewingDistanceMeters = distance
                            } label: {
                                VStack(spacing: 4) {
                                    Text(String(format: "%.1f m", distance))
                                        .font(.title3.weight(.bold))
                                        .foregroundStyle(EyeChartTheme.textPrimary)
                                    Text(EyeChartL10n.tr(tagKey))
                                        .font(.caption2)
                                        .foregroundStyle(EyeChartTheme.textSecondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                            }
                            .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 14, isSelected: selected))
                            .focusEffectDisabled()
                            .accessibilityIdentifier(String(format: "eyechart.calibration.distance.%.1f", distance))
                            .onMoveCommand { direction in
                                if direction == .left && isFirst {
                                    onRequestFocusSidebar()
                                }
                            }
                        }
                    }
                }

                if let advisoryText {
                    HStack(spacing: 14) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(EyeChartTheme.accentWarm)
                            .font(.title3)
                        Text(advisoryText)
                            .font(.callout)
                            .foregroundStyle(EyeChartTheme.textPrimary)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(EyeChartTheme.accentWarm.opacity(0.14))
                    )
                }

                physicalScalePreviewCard
            }
            .padding(.horizontal, 44)
            .padding(.bottom, 36)
        }
        .scrollClipDisabled()
        .onChange(of: focusTrigger) { _, _ in
            focusedSize = EyeChartCalibrationEngine.commonTVSizesInches.first
        }
    }

    private var headerCard: some View {
        HStack(spacing: 20) {
            Image(systemName: "ruler.fill")
                .font(.system(size: 32))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(EyeChartTheme.prominentGradient)
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(EyeChartL10n.tr("calibration.header.title"))
                    .font(.title2.weight(.bold))
                    .foregroundStyle(EyeChartTheme.textPrimary)
                Text(EyeChartL10n.tr("calibration.header.subtitle"))
                    .font(.callout)
                    .foregroundStyle(EyeChartTheme.textSecondary)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(EyeChartTheme.surfaceElevated)
        )
    }

    private var physicalScalePreviewCard: some View {
        let pt50 = EyeChartCalibrationEngine.optotypeSizePoints(
            fivePoint: 5.0,
            tvSizeInches: store.tvSizeInches,
            viewingDistanceMeters: store.viewingDistanceMeters
        )
        let mm50 = EyeChartCalibrationEngine.optotypeSizeMm(
            fivePoint: 5.0,
            viewingDistanceMeters: store.viewingDistanceMeters
        )
        let pt40 = EyeChartCalibrationEngine.optotypeSizePoints(
            fivePoint: 4.0,
            tvSizeInches: store.tvSizeInches,
            viewingDistanceMeters: store.viewingDistanceMeters
        )
        let mm40 = EyeChartCalibrationEngine.optotypeSizeMm(
            fivePoint: 4.0,
            viewingDistanceMeters: store.viewingDistanceMeters
        )

        return VStack(alignment: .leading, spacing: 18) {
            Text(EyeChartL10n.tr("calibration.ruler.title"))
                .font(.headline)
                .foregroundStyle(EyeChartTheme.textPrimary)

            HStack(spacing: 28) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(EyeChartL10n.tr("calibration.ruler.caption"))
                        .font(.caption)
                        .foregroundStyle(EyeChartTheme.textSecondary)

                    HStack(spacing: 0) {
                        Rectangle()
                            .fill(EyeChartTheme.primary)
                            .frame(width: 3, height: 22)
                        Rectangle()
                            .fill(EyeChartTheme.primary)
                            .frame(width: min(max(ruler50MmPoints, 20), 620), height: 4)
                        Rectangle()
                            .fill(EyeChartTheme.primary)
                            .frame(width: 3, height: 22)
                    }

                    Text(EyeChartL10n.format("calibration.ruler.points", ruler50MmPoints))
                        .font(.caption2)
                        .foregroundStyle(EyeChartTheme.textSecondary)
                }

                Spacer()

                HStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(EyeChartL10n.tr("calibration.sample.40"))
                            .font(.caption)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                        Text(EyeChartL10n.format("calibration.sample.value", mm40, pt40))
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(EyeChartL10n.tr("calibration.sample.50"))
                            .font(.caption)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                        Text(EyeChartL10n.format("calibration.sample.value", mm50, pt50))
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.primaryHover)
                    }
                }
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(EyeChartTheme.surfaceElevated)
        )
    }
}
