import Foundation

public struct EyeChartCalibrationEngine {
    public static let standardRows: [VisualAcuityRow] = [
        VisualAcuityRow(fivePoint: 4.0, decimal: 0.10, snellenDenominator: 200),
        VisualAcuityRow(fivePoint: 4.1, decimal: 0.12, snellenDenominator: 160),
        VisualAcuityRow(fivePoint: 4.2, decimal: 0.15, snellenDenominator: 125),
        VisualAcuityRow(fivePoint: 4.3, decimal: 0.20, snellenDenominator: 100),
        VisualAcuityRow(fivePoint: 4.4, decimal: 0.25, snellenDenominator: 80),
        VisualAcuityRow(fivePoint: 4.5, decimal: 0.30, snellenDenominator: 63),
        VisualAcuityRow(fivePoint: 4.6, decimal: 0.40, snellenDenominator: 50),
        VisualAcuityRow(fivePoint: 4.7, decimal: 0.50, snellenDenominator: 40),
        VisualAcuityRow(fivePoint: 4.8, decimal: 0.60, snellenDenominator: 32),
        VisualAcuityRow(fivePoint: 4.9, decimal: 0.80, snellenDenominator: 25),
        VisualAcuityRow(fivePoint: 5.0, decimal: 1.00, snellenDenominator: 20),
        VisualAcuityRow(fivePoint: 5.1, decimal: 1.20, snellenDenominator: 16),
        VisualAcuityRow(fivePoint: 5.2, decimal: 1.50, snellenDenominator: 13),
        VisualAcuityRow(fivePoint: 5.3, decimal: 2.00, snellenDenominator: 10)
    ]

    public static let commonTVSizesInches: [Double] = [32, 43, 50, 55, 65, 75, 85, 98, 100, 120]
    public static let commonDistancesMeters: [Double] = [1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 5.0]

    /// 计算 16:9 电视的物理高度（毫米）
    public static func physicalScreenHeightMm(diagonalInches: Double) -> Double {
        let clampedInches = max(15.0, min(diagonalInches, 200.0))
        let diagonalMm = clampedInches * 25.4
        let heightRatio = 9.0 / sqrt(16.0 * 16.0 + 9.0 * 9.0)
        return diagonalMm * heightRatio
    }

    /// 每逻辑点 (pt) 对应的物理毫米数，基于 Apple TV 1080pt 标准画布高度
    public static func millimetersPerPoint(
        tvSizeInches: Double,
        canvasHeightPoints: Double = 1080.0
    ) -> Double {
        let heightMm = physicalScreenHeightMm(diagonalInches: tvSizeInches)
        return heightMm / max(360.0, canvasHeightPoints)
    }

    /// 基于 GB/T 11533-2011 对数视力表计算单个视标的物理毫米尺寸
    public static func optotypeSizeMm(fivePoint: Double, viewingDistanceMeters: Double) -> Double {
        let distanceMm = max(0.5, viewingDistanceMeters) * 1000.0
        // 5.0 时整个 E 字对应 5 角分（开口 1 角分），每相差 0.1 对数级视标倍率按 10^(5.0 - L) 缩放
        let visualAngleArcMin = 5.0 * pow(10.0, 5.0 - fivePoint)
        let angleRadians = (visualAngleArcMin / 60.0) * (.pi / 180.0)
        return 2.0 * distanceMm * tan(angleRadians / 2.0)
    }

    /// 计算某个 5 分视力排在 tvOS 界面上的推荐渲染点数 (pt)
    public static func optotypeSizePoints(
        fivePoint: Double,
        tvSizeInches: Double,
        viewingDistanceMeters: Double,
        canvasHeightPoints: Double = 1080.0
    ) -> Double {
        let mm = optotypeSizeMm(fivePoint: fivePoint, viewingDistanceMeters: viewingDistanceMeters)
        let mmPerPt = millimetersPerPoint(tvSizeInches: tvSizeInches, canvasHeightPoints: canvasHeightPoints)
        return mm / mmPerPt
    }

    /// 判断当前电视尺寸与距离组合下，5.0/5.3 排是否受屏幕点密度限制
    public static func calibrationAdvisory(
        tvSizeInches: Double,
        viewingDistanceMeters: Double
    ) -> String? {
        let pt50 = optotypeSizePoints(
            fivePoint: 5.0,
            tvSizeInches: tvSizeInches,
            viewingDistanceMeters: viewingDistanceMeters
        )
        if pt50 < 4.5 {
            return "当前观看距离过近，5.0 视标像素不足 5 pt，建议退后至 2.5m 以上或使用全表缩放参考。"
        }
        let pt40 = optotypeSizePoints(
            fivePoint: 4.0,
            tvSizeInches: tvSizeInches,
            viewingDistanceMeters: viewingDistanceMeters
        )
        if pt40 > 520 {
            return "当前屏幕较小或观看距离过远，大号视标接近画布高度极限，已启用自适应排版。"
        }
        return nil
    }

    public static func row(forFivePoint value: Double) -> VisualAcuityRow {
        standardRows.min(by: { abs($0.fivePoint - value) < abs($1.fivePoint - value) }) ?? standardRows[10]
    }

    public static func evaluateReport(
        leftFivePoint: Double?,
        rightFivePoint: Double?
    ) -> VisionAssessmentSummary {
        let validValues = [leftFivePoint, rightFivePoint].compactMap { $0 }
        let baseline = validValues.min() ?? 5.0

        let levelTitle: String
        let badgeColor: String
        let headline: String
        var tips: [String] = [
            "保持室内柔和均匀照明，避免屏幕反光与暗室眩光对比过强。",
            "连续近距离用眼 40 分钟后远眺 20 秒，让睫状肌充分放松。"
        ]

        if baseline >= 5.1 {
            levelTitle = "视力优秀"
            badgeColor = "emerald"
            headline = "双眼/单眼辨识清晰度超越标准线（5.0），远视力表现出色。"
            tips.append("维持良好用眼距离与户外日照习惯，建议每半年复测一次档案。")
        } else if baseline >= 5.0 {
            levelTitle = "标准正常"
            badgeColor = "teal"
            headline = "达到国家标准对数视力 5.0（1.0），中心视敏度处于健康区间。"
            tips.append("日常观影保持屏幕对角线 2.5 倍左右视距即可有效减缓视疲劳。")
        } else if baseline >= 4.8 {
            levelTitle = "轻度波动"
            badgeColor = "amber"
            headline = "视力位于 4.8~4.9 区间，可能伴随轻微视疲劳或低度屈光变化。"
            tips.append("可让双眼充分休息一晚后于光线明亮环境下复测对比。")
        } else if baseline >= 4.5 {
            levelTitle = "建议关注"
            badgeColor = "orange"
            headline = "低于 4.8 正常区间，建议近期前往正规视光机构做综合验光检查。"
            tips.append("如平时佩戴眼镜，建议同时完成戴镜与裸眼对比检测。")
        } else {
            levelTitle = "建议验光复查"
            badgeColor = "crimson"
            headline = "当前最低辨识排低于 4.5，存在较明显远视力模糊，建议及时专业验光。"
            tips.append("本应用为居家自测筛选辅助，精准度数需以眼科散瞳或综合验光仪为准。")
        }

        let balanceNote: String
        if let left = leftFivePoint, let right = rightFivePoint {
            let diff = abs(left - right)
            if diff < 0.05 {
                balanceNote = String(format: "双眼视力基本均衡（左眼 %.1f / 右眼 %.1f），无明显参差。", left, right)
            } else if diff <= 0.15 {
                balanceNote = String(format: "双眼存在轻微差异（左眼 %.1f / 右眼 %.1f），属常见波动范围。", left, right)
            } else {
                let weakerSide = left < right ? "左眼" : "右眼"
                balanceNote = String(format: "双眼差异较明显（左眼 %.1f / 右眼 %.1f，%@偏弱），注意避免侧卧用眼或单眼过度疲劳。", left, right, weakerSide)
            }
        } else if let left = leftFivePoint {
            balanceNote = String(format: "本次仅完成左眼记录（%.1f），建议补充右眼检测以评估双眼平衡。", left)
        } else if let right = rightFivePoint {
            balanceNote = String(format: "本次仅完成右眼记录（%.1f），建议补充左眼检测以评估双眼平衡。", right)
        } else {
            balanceNote = "尚未录入单眼或双眼测量结果。"
        }

        return VisionAssessmentSummary(
            levelTitle: levelTitle,
            levelBadgeColorName: badgeColor,
            clinicalHeadline: headline,
            binauralBalanceNote: balanceNote,
            recommendations: tips
        )
    }
}
