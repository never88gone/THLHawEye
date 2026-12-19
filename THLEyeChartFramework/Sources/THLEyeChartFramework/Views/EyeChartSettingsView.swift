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

        var subtitle: String {
            switch self {
            case .desktop: return EyeChartL10n.tr("settings.section.desktop.subtitle")
            case .contact: return EyeChartL10n.tr("settings.section.contact.subtitle")
            case .about: return EyeChartL10n.tr("settings.section.about.subtitle")
            }
        }

        var iconName: String {
            switch self {
            case .desktop: return "app.badge.fill"
            case .contact: return "paperplane.fill"
            case .about: return "info.circle.fill"
            }
        }
    }

    @State private var selectedSection: SettingsSection = .desktop
    @FocusState private var focusedSection: SettingsSection?
    @State private var currentIconName: String? = UIApplication.shared.alternateIconName
    @State private var activeSelection: THLTVTopShelfSelection?
    @State private var showingAppIconPicker = false
    @State private var showingTopShelfPicker = false
    @State private var statusBannerText: String?
    @State private var feedbackNotice: String?

    private var config: THLEyeChartConfiguration {
        THLEyeChartSDK.configuration
    }

    private var keychainAccessGroup: String {
        TopShelfKeychainAccessGroupResolver.resolve(sharedSuffix: config.keychainSharedSuffix)
    }

    private var appIconOptions: [THLTVAppIconOption] {
        [
            THLTVAppIconOption(
                id: "icon.host_default",
                title: EyeChartL10n.tr("settings.desktop.icon.default_name"),
                subtitle: EyeChartL10n.tr("settings.desktop.icon.default_subtitle"),
                alternateIconName: nil,
                previewImageName: "IconPreviewDefault"
            ),
            THLTVAppIconOption(
                id: "icon.ocean_night",
                title: EyeChartL10n.tr("settings.desktop.icon.neon_title"),
                subtitle: EyeChartL10n.tr("settings.desktop.icon.neon_subtitle"),
                alternateIconName: "AppIconAltNeonGlass",
                previewImageName: "IconPreviewNeonGlass"
            )
        ]
    }

    private var customTopShelfItems: [THLTVTopShelfItem] {
        let scheme = config.urlScheme.trimmingCharacters(in: .whitespacesAndNewlines)
        func link(_ action: String, id: String) -> String? {
            scheme.isEmpty ? nil : "\(scheme)://topshelf/\(action)/\(id)"
        }
        return [
            THLTVTopShelfItem(
                id: "eyecare.aurora",
                title: EyeChartL10n.tr("settings.desktop.topshelf.item.aurora_title"),
                subtitle: EyeChartL10n.tr("settings.desktop.topshelf.item.aurora_subtitle"),
                artworkStyle: .auroraCinema,
                symbolName: "eye.fill",
                deepLinkPath: link("item", id: "eyecare.aurora"),
                playActionPath: link("play", id: "eyecare.aurora"),
                isBuiltIn: true
            ),
            THLTVTopShelfItem(
                id: "eyecare.midnight",
                title: EyeChartL10n.tr("settings.desktop.topshelf.item.midnight_title"),
                subtitle: EyeChartL10n.tr("settings.desktop.topshelf.item.midnight_subtitle"),
                artworkStyle: .midnightStar,
                symbolName: "moon.stars.fill",
                deepLinkPath: link("item", id: "eyecare.midnight"),
                playActionPath: link("play", id: "eyecare.midnight"),
                isBuiltIn: true
            ),
            THLTVTopShelfItem(
                id: "eyecare.warm",
                title: EyeChartL10n.tr("settings.desktop.topshelf.item.warm_title"),
                subtitle: EyeChartL10n.tr("settings.desktop.topshelf.item.warm_subtitle"),
                artworkStyle: .goldenStage,
                symbolName: "sun.max.fill",
                deepLinkPath: link("item", id: "eyecare.warm"),
                playActionPath: link("play", id: "eyecare.warm"),
                isBuiltIn: true
            ),
            THLTVTopShelfItem(
                id: "eyecare.minimal",
                title: EyeChartL10n.tr("settings.desktop.topshelf.item.minimal_title"),
                subtitle: EyeChartL10n.tr("settings.desktop.topshelf.item.minimal_subtitle"),
                artworkStyle: .minimalGeo,
                symbolName: "ruler.fill",
                deepLinkPath: link("item", id: "eyecare.minimal"),
                playActionPath: link("play", id: "eyecare.minimal"),
                isBuiltIn: true
            )
        ]
    }

    private var currentIconOption: THLTVAppIconOption {
        if let matched = appIconOptions.first(where: { $0.alternateIconName == currentIconName }) {
            return matched
        }
        return appIconOptions[0]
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
            focusedBorderColor: UIColor.white.withAlphaComponent(0.92),
            badgeBackgroundColor: accent.withAlphaComponent(0.18),
            badgeTextColor: .white,
            buttonBackgroundColor: accent,
            buttonFocusedBackgroundColor: .white,
            buttonTextColor: .white,
            buttonFocusedTextColor: UIColor(red: 0.06, green: 0.08, blue: 0.12, alpha: 1.0),
            secondaryButtonBackgroundColor: focusedBg,
            secondaryButtonFocusedBackgroundColor: .white,
            chipBackgroundColor: cardBg,
            chipSelectedBackgroundColor: accent.withAlphaComponent(0.22),
            chipFocusedBackgroundColor: .white,
            chipFocusedTextColor: UIColor(red: 0.06, green: 0.08, blue: 0.12, alpha: 1.0),
            shadowColor: UIColor.black.withAlphaComponent(0.58),
            previewContainerBackgroundColor: secondaryBg,
            previewScreenBackgroundColor: bg,
            dividerColor: border,
            toastBackgroundColor: UIColor(red: 0.12, green: 0.28, blue: 0.20, alpha: 0.96)
        )

        return THLTVTopShelfConfiguration(
            keychainAccessGroup: keychainAccessGroup,
            appDisplayName: config.appDisplayName,
            urlScheme: config.urlScheme,
            pageTitle: EyeChartL10n.tr("settings.desktop.topshelf.picker_title"),
            pageSubtitle: EyeChartL10n.tr("settings.desktop.topshelf.picker_subtitle"),
            appIconPageTitle: EyeChartL10n.tr("settings.desktop.topshelf.icon_picker_title"),
            appIconPageSubtitle: EyeChartL10n.tr("settings.desktop.topshelf.icon_picker_subtitle"),
            defaultSectionTitle: config.appDisplayName,
            defaultStyle: .carousel,
            theme: theme,
            originalTopShelfPreviewImageName: "OriginalTopShelfPreview",
            customItems: customTopShelfItems,
            includeBuiltInPresets: false,
            appIconOptions: appIconOptions,
            onSelectionSaved: { saved in
                activeSelection = saved
                if saved.style == .appOriginal {
                    statusBannerText = EyeChartL10n.tr("settings.desktop.topshelf.saved_original")
                } else if let title = saved.selectedItems.first?.title {
                    statusBannerText = EyeChartL10n.format("settings.desktop.topshelf.saved_item", title)
                } else {
                    statusBannerText = EyeChartL10n.format("settings.desktop.topshelf.saved_style", saved.style.displayName)
                }
            },
            onAppIconChanged: { option in
                currentIconName = option.alternateIconName
                statusBannerText = EyeChartL10n.format("settings.desktop.icon.saved_notice", option.title)
            }
        )
    }

    var body: some View {
        HStack(alignment: .top, spacing: 32) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(EyeChartL10n.tr("settings.title"))
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                    Text(EyeChartL10n.tr("settings.subtitle"))
                        .font(.caption)
                        .foregroundStyle(EyeChartTheme.textSecondary)
                }
                .padding(.horizontal, 12)
                .padding(.top, 6)

                VStack(spacing: 10) {
                    ForEach(SettingsSection.allCases) { section in
                        let isSelected = (selectedSection == section)
                        let isFocused = (focusedSection == section)
                        SettingsSectionNavButton(
                            title: section.title,
                            subtitle: section.subtitle,
                            iconName: section.iconName,
                            isSelected: isSelected,
                            isFocused: isFocused
                        ) {
                            selectedSection = section
                            focusedSection = section
                        }
                        .focused($focusedSection, equals: section)
                        .accessibilityIdentifier("eyechart.settings.section.\(section.rawValue)")
                    }
                }
                .padding(18)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(EyeChartTheme.surfaceElevated.opacity(0.95))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1.2)
                )
                .shadow(color: Color.black.opacity(0.35), radius: 18, y: 8)
                .focusSection()
                .onMoveCommand { direction in
                    if direction == .left {
                        onRequestFocusSidebar()
                    }
                }

                Spacer(minLength: 0)
            }
            .frame(width: 356)
            .padding(.top, 14)

            ScrollView(.vertical, showsIndicators: false) {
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
                .padding(.horizontal, 28)
                .padding(.bottom, 56)
            }
            .scrollClipDisabled()
            .id(selectedSection)
            .focusSection()
            .onMoveCommand { direction in
                if direction == .left {
                    focusedSection = selectedSection
                }
            }
        }
        .padding(.horizontal, 44)
        .padding(.bottom, 24)
        .onAppear {
            currentIconName = UIApplication.shared.alternateIconName
            activeSelection = THLTVTopShelfManager.currentSelection(keychainAccessGroup: keychainAccessGroup)
            if focusedSection == nil {
                focusedSection = selectedSection
            }
        }
        .onChange(of: focusedSection) { _, newSection in
            if let newSection {
                selectedSection = newSection
            }
        }
        .onChange(of: focusTrigger) { _, _ in
            DispatchQueue.main.async {
                focusedSection = selectedSection
            }
        }
        .onExitCommand {
            if focusedSection == nil {
                focusedSection = selectedSection
            } else {
                onRequestFocusSidebar()
            }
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
        let activeIcon = currentIconOption
        let topShelfModeText: String = {
            guard let sel = activeSelection, sel.style != .appOriginal else {
                return EyeChartL10n.tr("settings.desktop.topshelf.mode_original")
            }
            return sel.style.displayName
        }()
        let topShelfCoverText: String = {
            guard let sel = activeSelection, sel.style != .appOriginal else {
                return EyeChartL10n.tr("settings.desktop.topshelf.cover_original")
            }
            return sel.selectedItems.first?.title ?? EyeChartL10n.tr("settings.desktop.topshelf.cover_custom")
        }()

        return VStack(alignment: .leading, spacing: 20) {
            panelHeader(
                title: EyeChartL10n.tr("settings.desktop.title"),
                subtitle: EyeChartL10n.tr("settings.desktop.subtitle")
            )

            if let banner = statusBannerText {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.headline)
                        .foregroundStyle(Color(red: 0.12, green: 0.85, blue: 0.48))
                    Text(banner)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(red: 0.12, green: 0.85, blue: 0.48).opacity(0.14))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Color(red: 0.12, green: 0.85, blue: 0.48).opacity(0.35), lineWidth: 1)
                )
            }

            // 桌面图标设置卡
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(EyeChartL10n.tr("settings.desktop.icon.title"))
                            .font(.headline.weight(.bold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text(EyeChartL10n.tr("settings.desktop.icon.desc"))
                            .font(.caption)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                    }
                    Spacer()
                    Text(activeIcon.title)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(EyeChartTheme.primaryHover)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(EyeChartTheme.primary.opacity(0.16)))
                }

                HStack(spacing: 20) {
                    currentIconPreviewView(for: activeIcon)
                        .frame(width: 176, height: 106)
                        .background(EyeChartTheme.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                        )

                    VStack(alignment: .leading, spacing: 8) {
                        metricBadge(
                            title: EyeChartL10n.tr("settings.desktop.icon.current_badge_label"),
                            value: activeIcon.title
                        )
                        if !activeIcon.subtitle.isEmpty {
                            Text(activeIcon.subtitle)
                                .font(.caption)
                                .foregroundStyle(EyeChartTheme.textSecondary)
                        }
                    }

                    Spacer()
                }

                Button {
                    showingAppIconPicker = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "square.grid.2x2.fill")
                            .font(.callout.weight(.bold))
                        Text(EyeChartL10n.tr("settings.desktop.icon.button"))
                            .font(.callout.weight(.bold))
                    }
                    .padding(.horizontal, 22)
                    .padding(.vertical, 13)
                }
                .buttonStyle(EyeChartPrimaryButtonStyle(cornerRadius: 14))
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.settings.openAppIconPicker")
            }
            .padding(24)
            .background(cardSurfaceBackground)
            .overlay(cardSurfaceBorder)

            // Top Shelf 设置卡
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(EyeChartL10n.tr("settings.desktop.topshelf.title"))
                            .font(.headline.weight(.bold))
                            .foregroundStyle(EyeChartTheme.textPrimary)
                        Text(EyeChartL10n.tr("settings.desktop.topshelf.desc"))
                            .font(.caption)
                            .foregroundStyle(EyeChartTheme.textSecondary)
                    }
                    Spacer()
                    Text(topShelfModeText)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(EyeChartTheme.accentWarm)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(EyeChartTheme.accentWarm.opacity(0.16)))
                }

                HStack(spacing: 16) {
                    metricBadge(
                        title: EyeChartL10n.tr("settings.desktop.topshelf.mode_label"),
                        value: topShelfModeText
                    )
                    metricBadge(
                        title: EyeChartL10n.tr("settings.desktop.topshelf.cover_label"),
                        value: topShelfCoverText
                    )
                    Spacer()
                }

                HStack(spacing: 16) {
                    Button {
                        showingTopShelfPicker = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "rectangle.3.group.fill")
                                .font(.callout.weight(.bold))
                            Text(EyeChartL10n.tr("settings.desktop.topshelf.button"))
                                .font(.callout.weight(.bold))
                        }
                        .padding(.horizontal, 22)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(EyeChartPrimaryButtonStyle(cornerRadius: 14))
                    .focusEffectDisabled()
                    .accessibilityIdentifier("eyechart.settings.openTopShelfPicker")

                    Button {
                        THLTVTopShelfManager.notifySystemTopShelfChanged()
                        activeSelection = THLTVTopShelfManager.currentSelection(keychainAccessGroup: keychainAccessGroup)
                        statusBannerText = EyeChartL10n.tr("settings.desktop.topshelf.refreshed_notice")
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.clockwise")
                                .font(.callout.weight(.semibold))
                            Text(EyeChartL10n.tr("settings.desktop.topshelf.refresh_button"))
                                .font(.callout.weight(.semibold))
                        }
                        .foregroundStyle(EyeChartTheme.textPrimary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 14))
                    .focusEffectDisabled()
                    .accessibilityIdentifier("eyechart.settings.refreshTopShelf")
                }
            }
            .padding(24)
            .background(cardSurfaceBackground)
            .overlay(cardSurfaceBorder)
        }
    }

    private var contactPanel: some View {
        VStack(alignment: .leading, spacing: 20) {
            panelHeader(
                title: EyeChartL10n.tr("settings.contact.title"),
                subtitle: EyeChartL10n.tr("settings.contact.subtitle")
            )

            HStack(alignment: .top, spacing: 20) {
                Button {
                    feedbackNotice = EyeChartL10n.format("settings.contact.notice", config.telegramHandle)
                    config.onFeedbackCardTriggered?()
                } label: {
                    HStack(spacing: 20) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color(red: 0.14, green: 0.56, blue: 0.94).opacity(0.16))
                                .frame(width: 72, height: 72)

                            Image(systemName: "paperplane.fill")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(Color(red: 0.24, green: 0.68, blue: 1.0))
                        }
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(Color(red: 0.24, green: 0.68, blue: 1.0).opacity(0.32), lineWidth: 1)
                        )

                        VStack(alignment: .leading, spacing: 8) {
                            Text(config.telegramTitle)
                                .font(.headline.weight(.bold))
                                .foregroundStyle(EyeChartTheme.textPrimary)

                            Text("Telegram: \(config.telegramHandle)")
                                .font(.callout.weight(.bold))
                                .foregroundStyle(EyeChartTheme.primaryHover)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(EyeChartTheme.primary.opacity(0.15)))

                            Text(config.telegramHint)
                                .font(.caption)
                                .foregroundStyle(EyeChartTheme.textSecondary)
                                .multilineTextAlignment(.leading)
                        }

                        Spacer(minLength: 8)
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                }
                .buttonStyle(EyeChartCardButtonStyle(cornerRadius: 22, focusedScale: 1.018))
                .padding(.horizontal, 4)
                .padding(.vertical, 4)
                .focusEffectDisabled()
                .accessibilityIdentifier("eyechart.settings.telegramCard")

                VStack(spacing: 12) {
                    if let qrImage = EyeChartResourceBundle.image(named: "telegram_qr") {
                        Image(uiImage: qrImage)
                            .resizable()
                            .interpolation(.none)
                            .scaledToFit()
                            .frame(width: 156, height: 156)
                            .padding(12)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    Text(EyeChartL10n.tr("settings.contact.qr_caption"))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(EyeChartTheme.textSecondary)
                }
                .padding(22)
                .background(cardSurfaceBackground)
                .overlay(cardSurfaceBorder)
            }

            if let feedbackNotice {
                HStack(spacing: 10) {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(EyeChartTheme.primaryHover)
                    Text(feedbackNotice)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(EyeChartTheme.primaryHover)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(EyeChartTheme.primary.opacity(0.14))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(EyeChartTheme.primary.opacity(0.32), lineWidth: 1)
                )
            }
        }
    }

    private var aboutPanel: some View {
        VStack(alignment: .leading, spacing: 20) {
            panelHeader(
                title: EyeChartL10n.format("settings.about.title", config.appDisplayName),
                subtitle: EyeChartL10n.tr("settings.about.subtitle")
            )

            VStack(alignment: .leading, spacing: 0) {
                infoRow(title: EyeChartL10n.tr("settings.about.version"), value: config.versionLabel)
                rowDivider
                infoRow(title: EyeChartL10n.tr("settings.about.standard"), value: EyeChartL10n.tr("settings.about.standard_value"))
                rowDivider
                infoRow(title: EyeChartL10n.tr("settings.about.framework"), value: "THLEyeChartFramework 0.0.1")
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .background(cardSurfaceBackground)
            .overlay(cardSurfaceBorder)

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.title3)
                        .foregroundStyle(EyeChartTheme.accentWarm)
                    Text(EyeChartL10n.tr("settings.about.disclaimer_title"))
                        .font(.headline.weight(.bold))
                        .foregroundStyle(EyeChartTheme.textPrimary)
                }

                Text(EyeChartL10n.tr("settings.about.disclaimer_body"))
                    .font(.callout)
                    .foregroundStyle(EyeChartTheme.textSecondary)
                    .lineSpacing(5)
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(cardSurfaceBackground)
            .overlay(cardSurfaceBorder)
        }
    }

    private func panelHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(EyeChartTheme.textPrimary)
            Text(subtitle)
                .font(.callout)
                .foregroundStyle(EyeChartTheme.textSecondary)
        }
        .padding(.bottom, 2)
    }

    private var cardSurfaceBackground: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(EyeChartTheme.surfaceElevated.opacity(0.95))
    }

    private var cardSurfaceBorder: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .strokeBorder(Color.white.opacity(0.09), lineWidth: 1.2)
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(Color.white.opacity(0.07))
            .frame(height: 1)
    }

    private func metricBadge(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(EyeChartTheme.textSecondary)
            Text(value)
                .font(.callout.weight(.bold))
                .foregroundStyle(EyeChartTheme.textPrimary)
                .lineLimit(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(EyeChartTheme.surfaceCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func currentIconPreviewView(for option: THLTVAppIconOption) -> some View {
        if let localName = option.previewImageName, !localName.isEmpty,
           let localImg = UIImage(named: localName, in: .main, with: nil) ?? EyeChartResourceBundle.image(named: localName) {
            Image(uiImage: localImg)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .clipped()
        } else if let bundledName = option.bundledPreviewImageName,
                  !bundledName.isEmpty,
                  let bundledImg = THLTVTopShelfResourceBundle.shared.image(named: bundledName) {
            Image(uiImage: bundledImg)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .clipped()
        } else {
            Image(systemName: "app.badge.fill")
                .font(.system(size: 36))
                .foregroundStyle(EyeChartTheme.primary)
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
        .padding(.vertical, 14)
    }
}

private struct SettingsSectionNavButton: View {
    let title: String
    let subtitle: String
    let iconName: String
    let isSelected: Bool
    let isFocused: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(isFocused ? Color.white : (isSelected ? EyeChartTheme.primary : Color.clear))
                    .frame(width: 4, height: isFocused ? 28 : 22)

                Image(systemName: iconName)
                    .font(.system(size: 20, weight: isFocused || isSelected ? .bold : .semibold))
                    .foregroundStyle(isFocused ? .white : (isSelected ? EyeChartTheme.primaryHover : EyeChartTheme.textSecondary))
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 19, weight: isFocused ? .heavy : (isSelected ? .bold : .semibold), design: .rounded))
                        .foregroundStyle(isFocused ? .white : EyeChartTheme.textPrimary)
                        .lineLimit(1)

                    Text(subtitle)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(isFocused ? Color.white.opacity(0.88) : EyeChartTheme.textSecondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 6)

                if isFocused {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                } else if isSelected {
                    Circle()
                        .fill(EyeChartTheme.primary)
                        .frame(width: 7, height: 7)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
        .buttonStyle(SettingsSectionNavButtonStyle(isSelected: isSelected, isFocused: isFocused))
        .focusEffectDisabled()
    }
}

private struct SettingsSectionNavButtonStyle: ButtonStyle {
    let isSelected: Bool
    let isFocused: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        isFocused
                        ? AnyShapeStyle(EyeChartTheme.prominentGradient)
                        : AnyShapeStyle(isSelected ? EyeChartTheme.primary.opacity(0.14) : Color.white.opacity(0.04))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(
                        isFocused
                        ? Color.white.opacity(0.86)
                        : (isSelected ? EyeChartTheme.primary.opacity(0.45) : Color.white.opacity(0.07)),
                        lineWidth: isFocused ? 2.5 : 1.0
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.97 : (isFocused ? 1.03 : 1.0))
            .shadow(
                color: isFocused ? EyeChartTheme.focusedShadowColor : .clear,
                radius: 14,
                y: 5
            )
            .animation(.spring(response: 0.24, dampingFraction: 0.8), value: isFocused)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}
