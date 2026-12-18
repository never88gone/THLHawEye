import SwiftUI
import THLTVTopShelf
import UIKit

struct EyeChartSettingsView: View {
    var focusTrigger: Int = 0
    var onRequestFocusSidebar: () -> Void = {}

    private enum SettingsSection: String, CaseIterable, Identifiable {
        case desktop
        case contact
        case about

        var id: String { rawValue }

        var title: String {
            switch self {
            case .desktop: return EyeChartL10n.tr("settings.section.desktop")
            case .contact: return EyeChartL10n.tr("settings.section.contact")
            case .about: return EyeChartL10n.tr("settings.section.about")
            }
        }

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
                title: EyeChartL10n.tr("settings.desktop.icon.default_name"),
                subtitle: EyeChartL10n.tr("settings.desktop.icon.default_subtitle"),
                alternateIconName: nil,
                previewImageName: "IconPreviewDefault"
            ),
            THLTVAppIconOption(
                id: "icon.neon_glass",
                title: EyeChartL10n.tr("settings.desktop.icon.neon_title"),
                subtitle: EyeChartL10n.tr("settings.desktop.icon.neon_subtitle"),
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
                Text(EyeChartL10n.tr("settings.title"))
                    .font(.title2.weight(.bold))
                    .foregroundStyle(EyeChartTheme.textPrimary)
                    .padding(.top, 56)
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
                            Text(section.title)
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
                    .accessibilityIdentifier("eyechart.settings.section.\(section.rawValue)")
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
                .padding(.top, 56)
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

    private var desktopPanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(EyeChartL10n.tr("settings.desktop.title"))
                .font(.title2.weight(.bold))
                .foregroundStyle(EyeChartTheme.textPrimary)
            Text(EyeChartL10n.tr("settings.desktop.subtitle"))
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
                        Text(EyeChartL10n.tr("settings.desktop.icon.title"))
                            .font(.headline.weight(.bold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text(EyeChartL10n.format("settings.desktop.icon.current", currentIconName ?? EyeChartL10n.tr("settings.desktop.icon.default_name")))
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
                        Text(EyeChartL10n.tr("settings.desktop.topshelf.title"))
                            .font(.headline.weight(.bold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text(EyeChartL10n.tr("settings.desktop.topshelf.subtitle"))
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
            Text(EyeChartL10n.tr("settings.contact.title"))
                .font(.title2.weight(.bold))
                .foregroundStyle(EyeChartTheme.textPrimary)
            Text(EyeChartL10n.tr("settings.contact.subtitle"))
                .font(.callout)
                .foregroundStyle(EyeChartTheme.textSecondary)

            HStack(alignment: .top, spacing: 22) {
                Button {
                    feedbackNotice = EyeChartL10n.format("settings.contact.notice", config.telegramHandle)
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
                    Text(EyeChartL10n.tr("settings.contact.qr_caption"))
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
            Text(EyeChartL10n.format("settings.about.title", config.appDisplayName))
                .font(.title2.weight(.bold))
                .foregroundStyle(EyeChartTheme.textPrimary)

            VStack(alignment: .leading, spacing: 12) {
                infoRow(title: EyeChartL10n.tr("settings.about.version"), value: config.versionLabel)
                infoRow(title: EyeChartL10n.tr("settings.about.standard"), value: EyeChartL10n.tr("settings.about.standard_value"))
                infoRow(title: EyeChartL10n.tr("settings.about.framework"), value: "THLEyeChartFramework 0.0.1")
            }
            .padding(22)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(EyeChartTheme.surfaceElevated)
            )

            VStack(alignment: .leading, spacing: 8) {
                Text(EyeChartL10n.tr("settings.about.disclaimer_title"))
                    .font(.headline)
                    .foregroundStyle(EyeChartTheme.textPrimary)
                Text(EyeChartL10n.tr("settings.about.disclaimer_body"))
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
