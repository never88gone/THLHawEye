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
            VStack(alignment: .leading, spacing: 26) {
                headerCard
                    .padding(.top, 64)

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("选择电视屏幕尺寸")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Spacer()
                        Text("当前：\(Int(store.tvSizeInches)) 英寸 (16:9)")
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
                                    Text(String(format: "高 %.0f cm", EyeChartCalibrationEngine.physicalScreenHeightMm(diagonalInches: size) / 10.0))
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
                        Text("选择人眼与电视之间的观看距离")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Spacer()
                        Text(String(format: "当前：%.1f 米", store.viewingDistanceMeters))
                            .font(.headline)
                            .foregroundStyle(EyeChartTheme.primaryHover)
                    }

                    HStack(spacing: 14) {
                        ForEach(EyeChartCalibrationEngine.commonDistancesMeters, id: \.self) { distance in
                            let selected = abs(store.viewingDistanceMeters - distance) < 0.05
                            let isFirst = EyeChartCalibrationEngine.commonDistancesMeters.first == distance
                            Button {
                                store.viewingDistanceMeters = distance
                            } label: {
                                VStack(spacing: 4) {
                                    Text(String(format: "%.1f m", distance))
                                        .font(.title3.weight(.bold))
                                        .foregroundStyle(EyeChartTheme.textPrimary)
                                    Text(distance == 3.0 ? "客厅推荐" : (distance >= 5.0 ? "标准距离" : "近距自测"))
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
                Text("屏幕尺寸与视距物理校准")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(EyeChartTheme.textPrimary)
                Text("根据 GB/T 11533-2011 对数视力表视角公式（5.0 排对应 1 分视角），结合电视实际物理高度与观看距离动态换算视标真实尺寸。")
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
            Text("物理比例校准参考（可用标准银行卡短边 54mm 贴屏比对）")
                .font(.headline)
                .foregroundStyle(EyeChartTheme.textPrimary)

            HStack(spacing: 28) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("50 mm 屏幕实体参考线段")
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

                    Text(String(format: "对应逻辑像素约 %.1f pt", ruler50MmPoints))
                        .font(.caption2)
                        .foregroundStyle(EyeChartTheme.textSecondary)
                }

                Spacer()

                HStack(spacing: 24) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("4.0 (0.1) E 字大小")
                            .font(.caption)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                        Text(String(format: "%.1f mm (%.1f pt)", mm40, pt40))
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("5.0 (1.0) E 字大小")
                            .font(.caption)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                        Text(String(format: "%.1f mm (%.1f pt)", mm50, pt50))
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
