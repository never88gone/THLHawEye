import SwiftUI
import THLTVTopShelf
import UIKit

struct EyeChartSettingsView: View {
    var focusTrigger: Int = 0
    var onRequestFocusSidebar: () -> Void = {}

    private enum SettingsSection: String, CaseIterable, Identifiable {
        case desktop = "桌面图标与 Top Shelf"
        case contact = "联系反馈"
        case about = "关于与说明"

        var id: String { rawValue }

        var iconName: String {
            switch self {
            case .desktop: return "app.badge"
            case .contact: return "paperplane.fill"
            case .about: return "info.circle.fill"
            }
        }
    }

    @State private var selectedSection: SettingsSection = .desktop
    @FocusState private var focusedSection: SettingsSection?
    @State private var currentIconName: String? = UIApplication.shared.alternateIconName
    @State private var showingAppIconPicker = false
    @State private var showingTopShelfPicker = false
    @State private var feedbackNotice: String?

    private var config: THLEyeChartConfiguration {
        THLEyeChartSDK.configuration
    }

    private var keychainAccessGroup: String {
        TopShelfKeychainAccessGroupResolver.resolve(sharedSuffix: config.keychainSharedSuffix)
    }

    private var appIconOptions: [THLTVAppIconOption] {
        var options: [THLTVAppIconOption] = [
            THLTVAppIconOption(
                id: "icon.host_default",
                title: "默认主图标",
                subtitle: "应用默认立体视觉图标",
                alternateIconName: nil,
                previewImageName: "IconPreviewDefault"
            ),
            THLTVAppIconOption(
                id: "icon.neon_glass",
                title: "流光幻彩玻璃",
                subtitle: "紫蓝渐变立体流光质感",
                alternateIconName: "AppIconAltNeonGlass",
                previewImageName: "IconPreviewNeonGlass",
                bundledPreviewImageName: "icon_preview_primary.jpg"
            )
        ]
        options.append(
            contentsOf: THLTVAppIconBuiltInCatalog.builtInDemoOptions().filter {
                $0.alternateIconName != nil
            }
        )
        return options
    }

    private var topShelfConfig: THLTVTopShelfConfiguration {
        let accent = UIColor(EyeChartTheme.primary).resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        let bg = UIColor(EyeChartTheme.background).resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        let secondaryBg = UIColor(EyeChartTheme.surfaceElevated).resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        let cardBg = UIColor(EyeChartTheme.surfaceCard).resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        let focusedBg = UIColor(EyeChartTheme.surfaceFocused).resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
        let border = UIColor(EyeChartTheme.borderSubtle).resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))

        let theme = THLTVTopShelfTheme(
            backgroundColor: bg,
            secondaryBackgroundColor: secondaryBg,
            cardBackgroundColor: cardBg,
            cardFocusedBackgroundColor: focusedBg,
            primaryTextColor: .white,
            secondaryTextColor: UIColor.white.withAlphaComponent(0.72),
            accentColor: accent,
            accentTextColor: .white,
            borderColor: border,
            badgeBackgroundColor: accent.withAlphaComponent(0.16),
            badgeTextColor: accent
        )

        return THLTVTopShelfConfiguration(
            keychainAccessGroup: keychainAccessGroup,
            appDisplayName: config.appDisplayName,
            urlScheme: config.urlScheme,
            theme: theme,
            originalTopShelfPreviewImageName: "OriginalTopShelfPreview",
            appIconOptions: appIconOptions,
            onAppIconChanged: { option in
                currentIconName = option.alternateIconName
            }
        )
    }

    var body: some View {
        HStack(alignment: .top, spacing: 28) {
            VStack(alignment: .leading, spacing: 12) {
                Text("应用设置")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(EyeChartTheme.textPrimary)
                    .padding(.top, 52)
                    .padding(.bottom, 8)

                ForEach(SettingsSection.allCases) { section in
                    let isSelected = selectedSection == section
                    Button {
                        selectedSection = section
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: section.iconName)
                                .font(.headline)
                                .foregroundStyle(isSelected ? EyeChartTheme.primary : EyeChartTheme.textSecondary)
                                .frame(width: 24)
                            Text(section.rawValue)
                                .font(.headline)
                                .foregroundStyle(EyeChartTheme.textPrimary)
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                    }
                    .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 16, isSelected: isSelected))
                    .focusEffectDisabled()
                    .focused($focusedSection, equals: section)
                    .accessibilityIdentifier("eyechart.settings.section.\(sectionId(section))")
                    .onMoveCommand { direction in
                        if direction == .left {
                            onRequestFocusSidebar()
                        }
                    }
                }

                Spacer()
            }
            .frame(width: 340)

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    switch selectedSection {
                    case .desktop:
                        desktopPanel
                    case .contact:
                        contactPanel
                    case .about:
                        aboutPanel
                    }
                }
                .padding(.top, 24)
                .padding(.bottom, 32)
            }
        }
        .padding(.horizontal, 44)
        .padding(.vertical, 24)
        .onChange(of: focusTrigger) { _, _ in
            focusedSection = selectedSection
        }
        .fullScreenCover(isPresented: $showingAppIconPicker) {
            THLTVAppIconPickerView(configuration: topShelfConfig)
                .ignoresSafeArea()
        }
        .fullScreenCover(isPresented: $showingTopShelfPicker) {
            THLTVTopShelfPickerView(configuration: topShelfConfig)
                .ignoresSafeArea()
        }
    }

    private func sectionId(_ section: SettingsSection) -> String {
        switch section {
        case .desktop: return "desktop"
        case .contact: return "contact"
        case .about: return "about"
        }
    }

    private var desktopPanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("桌面图标与 Top Shelf 外观")
                .font(.title2.weight(.bold))
                .foregroundStyle(EyeChartTheme.textPrimary)
            Text("支持实时更换 Apple TV 桌面应用图标与主屏幕顶部 Top Shelf 展示封面，配置通过本机安全通道同步到桌面扩展。")
                .font(.callout)
                .foregroundStyle(EyeChartTheme.textSecondary)

            Button {
                showingAppIconPicker = true
            } label: {
                HStack(spacing: 18) {
                    Image(systemName: "square.grid.2x2.fill")
                        .font(.title2)
                        .foregroundStyle(EyeChartTheme.primary)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("选择桌面图标")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text("当前图标：\(currentIconName ?? "默认主图标")")
                            .font(.caption)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(EyeChartTheme.textSecondary)
                }
                .padding(22)
            }
            .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 18))
            .focusEffectDisabled()
            .accessibilityIdentifier("eyechart.settings.openAppIconPicker")

            Button {
                showingTopShelfPicker = true
            } label: {
                HStack(spacing: 18) {
                    Image(systemName: "rectangle.3.group.fill")
                        .font(.title2)
                        .foregroundStyle(EyeChartTheme.accentWarm)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("选择 Top Shelf 展示图")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text("自定义 Apple TV 主屏幕顶部推荐栏卡片样式与封面")
                            .font(.caption)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(EyeChartTheme.textSecondary)
                }
                .padding(22)
            }
            .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 18))
            .focusEffectDisabled()
            .accessibilityIdentifier("eyechart.settings.openTopShelfPicker")
        }
    }

    private var contactPanel: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("联系与支持反馈")
                .font(.title2.weight(.bold))
                .foregroundStyle(EyeChartTheme.textPrimary)
            Text("如果您在使用过程中遇到电视尺寸校准疑问或功能建议，欢迎通过下方官方 Telegram 渠道联系我们。")
                .font(.callout)
                .foregroundStyle(EyeChartTheme.textSecondary)

            HStack(alignment: .top, spacing: 22) {
                Button {
                    feedbackNotice = "请使用手机扫描右侧二维码或在 Telegram 搜索 \(config.telegramHandle)"
                    config.onFeedbackCardTriggered?()
                } label: {
                    HStack(spacing: 18) {
                        if let tgImage = EyeChartResourceBundle.image(named: "telegram_icon") {
                            Image(uiImage: tgImage)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 62, height: 62)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        } else {
                            Image(systemName: "paperplane.circle.fill")
                                .font(.system(size: 52))
                                .foregroundStyle(EyeChartTheme.primary)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text(config.telegramTitle)
                                .font(.headline.weight(.bold))
                                .foregroundStyle(EyeChartTheme.textPrimary)
                            Text("Telegram: \(config.telegramHandle)")
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(EyeChartTheme.primaryHover)
                            Text(config.telegramHint)
                                .font(.caption)
                                .foregroundStyle(EyeChartTheme.textSecondary)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer()
                    }
                    .padding(24)
                }
                .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 20))
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.settings.telegramCard")

                VStack(spacing: 12) {
                    if let qrImage = EyeChartResourceBundle.image(named: "telegram_qr") {
                        Image(uiImage: qrImage)
                            .resizable()
                            .interpolation(.none)
                            .scaledToFit()
                            .frame(width: 170, height: 170)
                            .padding(12)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    Text("手机扫码加入交流反馈")
                        .font(.caption)
                        .foregroundStyle(EyeChartTheme.textSecondary)
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(EyeChartTheme.surfaceElevated)
                )
            }

            if let feedbackNotice {
                Text(feedbackNotice)
                    .font(.caption)
                    .foregroundStyle(EyeChartTheme.primaryHover)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(EyeChartTheme.primary.opacity(0.14))
                    )
            }
        }
    }

    private var aboutPanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("关于 \(config.appDisplayName)")
                .font(.title2.weight(.bold))
                .foregroundStyle(EyeChartTheme.textPrimary)

            VStack(alignment: .leading, spacing: 12) {
                infoRow(title: "应用版本", value: config.versionLabel)
                infoRow(title: "视力表标准", value: "GB/T 11533-2011 对数视力表（5 分记录）")
                infoRow(title: "检测框架", value: "THLEyeChartFramework 0.0.1")
            }
            .padding(22)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(EyeChartTheme.surfaceElevated)
            )

            VStack(alignment: .leading, spacing: 8) {
                Text("健康与使用说明")
                    .font(.headline)
                    .foregroundStyle(EyeChartTheme.textPrimary)
                Text("本应用通过物理屏幕尺寸与人眼视距换算标准 E 字视标尺寸，旨在帮助家庭成员在电视大屏上进行便捷的日常视力自查与变化记录。检测结果受环境照度、屏幕实际缩放比例及坐姿波动影响，仅供健康筛查参考，不能替代专业眼科医疗机构诊断。")
                    .font(.callout)
                    .foregroundStyle(EyeChartTheme.textSecondary)
            }
            .padding(22)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(EyeChartTheme.surfaceElevated)
            )
        }
    }

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.callout)
                .foregroundStyle(EyeChartTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.callout.weight(.semibold))
                .foregroundStyle(EyeChartTheme.textPrimary)
        }
    }
}
