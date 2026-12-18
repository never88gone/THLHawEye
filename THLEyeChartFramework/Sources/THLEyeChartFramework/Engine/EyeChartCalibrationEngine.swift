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

    public static func physicalScreenHeightMm(diagonalInches: Double) -> Double {
        let clampedInches = max(15.0, min(diagonalInches, 200.0))
        let diagonalMm = clampedInches * 25.4
        let heightRatio = 9.0 / sqrt(16.0 * 16.0 + 9.0 * 9.0)
        return diagonalMm * heightRatio
    }

    public static func millimetersPerPoint(
        tvSizeInches: Double,
        canvasHeightPoints: Double = 1080.0
    ) -> Double {
        let heightMm = physicalScreenHeightMm(diagonalInches: tvSizeInches)
        return heightMm / max(360.0, canvasHeightPoints)
    }

    public static func optotypeSizeMm(fivePoint: Double, viewingDistanceMeters: Double) -> Double {
        let distanceMm = max(0.5, viewingDistanceMeters) * 1000.0
        let visualAngleArcMin = 5.0 * pow(10.0, 5.0 - fivePoint)
        let angleRadians = (visualAngleArcMin / 60.0) * (.pi / 180.0)
        return 2.0 * distanceMm * tan(angleRadians / 2.0)
    }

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
            return EyeChartL10n.tr("calibration.advisory.too_close")
        }
        let pt40 = optotypeSizePoints(
            fivePoint: 4.0,
            tvSizeInches: tvSizeInches,
            viewingDistanceMeters: viewingDistanceMeters
        )
        if pt40 > 520 {
            return EyeChartL10n.tr("calibration.advisory.too_far")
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
            EyeChartL10n.tr("report.tip.base_1"),
            EyeChartL10n.tr("report.tip.base_2")
        ]

        if baseline >= 5.1 {
            levelTitle = EyeChartL10n.tr("report.level.excellent")
            badgeColor = "emerald"
            headline = EyeChartL10n.tr("report.headline.excellent")
            tips.append(EyeChartL10n.tr("report.tip.excellent"))
        } else if baseline >= 5.0 {
            levelTitle = EyeChartL10n.tr("report.level.normal")
            badgeColor = "teal"
            headline = EyeChartL10n.tr("report.headline.normal")
            tips.append(EyeChartL10n.tr("report.tip.normal"))
        } else if baseline >= 4.8 {
            levelTitle = EyeChartL10n.tr("report.level.mild")
            badgeColor = "amber"
            headline = EyeChartL10n.tr("report.headline.mild")
            tips.append(EyeChartL10n.tr("report.tip.mild"))
        } else if baseline >= 4.5 {
            levelTitle = EyeChartL10n.tr("report.level.attention")
            badgeColor = "orange"
            headline = EyeChartL10n.tr("report.headline.attention")
            tips.append(EyeChartL10n.tr("report.tip.attention"))
        } else {
            levelTitle = EyeChartL10n.tr("report.level.checkup")
            badgeColor = "crimson"
            headline = EyeChartL10n.tr("report.headline.checkup")
            tips.append(EyeChartL10n.tr("report.tip.checkup"))
        }

        let balanceNote: String
        if let left = leftFivePoint, let right = rightFivePoint {
            let diff = abs(left - right)
            if diff < 0.05 {
                balanceNote = EyeChartL10n.format("report.balance.even", left, right)
            } else if diff <= 0.15 {
                balanceNote = EyeChartL10n.format("report.balance.slight", left, right)
            } else {
                let weakerSide = left < right ? EyeChartL10n.tr("eye.left") : EyeChartL10n.tr("eye.right")
                balanceNote = EyeChartL10n.format("report.balance.weaker", left, right, weakerSide)
            }
        } else if let left = leftFivePoint {
            balanceNote = EyeChartL10n.format("report.balance.only_left", left)
        } else if let right = rightFivePoint {
            balanceNote = EyeChartL10n.format("report.balance.only_right", right)
        } else {
            balanceNote = EyeChartL10n.tr("report.balance.none")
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
