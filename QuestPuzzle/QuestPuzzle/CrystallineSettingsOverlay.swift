//
//  CrystallineSettingsOverlay.swift
//  QuestPuzzle
//
//  Mahjong Puzzle Quest - Settings Overlay
//

import SpriteKit

// MARK: - Crystalline Settings Overlay
/// Beautiful settings panel overlay
class CrystallineSettingsOverlay: SKNode {

    // MARK: - Ethereal Properties
    private let overlayBackground: SKShapeNode
    private let containerPanel: SKShapeNode
    private var toggleSwitches: [String: CrystallineToggleSwitch] = [:]

    var onDismiss: (() -> Void)?
    var onNameChange: (() -> Void)?

    private let panelWidth: CGFloat
    private let panelHeight: CGFloat

    // MARK: - Initialization

    init(sceneSize: CGSize) {
        panelWidth = min(sceneSize.width * 0.85, 350)
        // Use larger percentage and ensure minimum height for all settings
        panelHeight = max(sceneSize.height * 0.55, 420)

        // Full screen overlay
        overlayBackground = SKShapeNode(rectOf: CGSize(width: sceneSize.width * 2, height: sceneSize.height * 2))
        overlayBackground.fillColor = UIColor.black.withAlphaComponent(0.75)
        overlayBackground.strokeColor = .clear
        overlayBackground.zPosition = 500

        // Container panel
        containerPanel = SKShapeNode(rectOf: CGSize(width: panelWidth, height: panelHeight), cornerRadius: 24)
        containerPanel.fillColor = NebulaConfigNexus.PrismaticPalette.cosmicIndigo
        containerPanel.strokeColor = NebulaConfigNexus.PrismaticPalette.auroraViolet
        containerPanel.lineWidth = 3
        containerPanel.zPosition = 501

        super.init()

        isUserInteractionEnabled = true
        constructSettingsPanel()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Panel Construction

    private func constructSettingsPanel() {
        addChild(overlayBackground)
        addChild(containerPanel)

        let metrics = NebulaConfigNexus.DimensionalMetrics.self

        // Title
        let titleLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.accentFontFamily)
        titleLabel.text = "SETTINGS"
        titleLabel.fontSize = metrics.headingFontSize
        titleLabel.fontColor = NebulaConfigNexus.PrismaticPalette.emberGold
        titleLabel.position = CGPoint(x: 0, y: panelHeight / 2 - 45)
        titleLabel.verticalAlignmentMode = .center
        titleLabel.zPosition = 502
        addChild(titleLabel)

        // Close button
        let closeButton = RadiantButtonNode(
            title: "×",
            width: 40,
            height: 40,
            style: .ghost
        )
        closeButton.position = CGPoint(x: panelWidth / 2 - 35, y: panelHeight / 2 - 35)
        closeButton.zPosition = 503
        closeButton.onTapAction = { [weak self] in
            self?.dismissWithAnimation()
        }
        addChild(closeButton)

        // Divider
        let divider = SKShapeNode(rectOf: CGSize(width: panelWidth - 40, height: 1))
        divider.fillColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.3)
        divider.strokeColor = .clear
        divider.position = CGPoint(x: 0, y: panelHeight / 2 - 75)
        divider.zPosition = 502
        addChild(divider)

        // Settings items
        let startY = panelHeight / 2 - 120
        let itemSpacing: CGFloat = 70

        // Player Name
        constructNameSetting(y: startY)

        // Haptic toggle
        constructToggleSetting(
            title: "Haptic Feedback",
            key: "haptic",
            initialValue: PlayerPreferencesRepository.sharedVault.isTactileEnabled,
            y: startY - itemSpacing
        )

        // Sound toggle (placeholder for future)
        constructToggleSetting(
            title: "Sound Effects",
            key: "sound",
            initialValue: PlayerPreferencesRepository.sharedVault.isAuralEnabled,
            y: startY - itemSpacing * 2
        )

        // Clear leaderboard button - position with proper margin from bottom
        let clearButton = RadiantButtonNode(
            title: "Clear Leaderboard",
            width: panelWidth * 0.7,
            height: 44,
            style: .danger
        )
        clearButton.position = CGPoint(x: 0, y: -panelHeight / 2 + 50)
        clearButton.zPosition = 502
        clearButton.onTapAction = { [weak self] in
            self?.confirmClearLeaderboard()
        }
        addChild(clearButton)
    }

    private func constructNameSetting(y: CGFloat) {
        let metrics = NebulaConfigNexus.DimensionalMetrics.self

        // Label
        let label = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        label.text = "Player Name"
        label.fontSize = metrics.bodyFontSize
        label.fontColor = NebulaConfigNexus.PrismaticPalette.pearlWhite
        label.position = CGPoint(x: -panelWidth / 2 + 30, y: y)
        label.horizontalAlignmentMode = .left
        label.verticalAlignmentMode = .center
        label.zPosition = 502
        addChild(label)

        // Name display button
        let currentName = PlayerPreferencesRepository.sharedVault.playerMoniker
        let nameButton = RadiantButtonNode(
            title: currentName,
            width: 140,
            height: 36,
            style: .secondary
        )
        nameButton.position = CGPoint(x: panelWidth / 2 - 100, y: y)
        nameButton.zPosition = 502
        nameButton.name = "nameButton"
        nameButton.onTapAction = { [weak self] in
            self?.onNameChange?()
        }
        addChild(nameButton)
    }

    private func constructToggleSetting(title: String, key: String, initialValue: Bool, y: CGFloat) {
        let metrics = NebulaConfigNexus.DimensionalMetrics.self

        // Label
        let label = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        label.text = title
        label.fontSize = metrics.bodyFontSize
        label.fontColor = NebulaConfigNexus.PrismaticPalette.pearlWhite
        label.position = CGPoint(x: -panelWidth / 2 + 30, y: y)
        label.horizontalAlignmentMode = .left
        label.verticalAlignmentMode = .center
        label.zPosition = 502
        addChild(label)

        // Toggle switch
        let toggle = CrystallineToggleSwitch(isOn: initialValue)
        toggle.position = CGPoint(x: panelWidth / 2 - 50, y: y)
        toggle.zPosition = 502
        toggle.onValueChanged = { [weak self] isOn in
            self?.handleToggleChange(key: key, value: isOn)
        }
        addChild(toggle)
        toggleSwitches[key] = toggle
    }

    private func handleToggleChange(key: String, value: Bool) {
        switch key {
        case "haptic":
            PlayerPreferencesRepository.sharedVault.isTactileEnabled = value
            if value {
                HarmonicFeedbackConductor.sharedMaestro.triggerLightImpact()
            }
        case "sound":
            PlayerPreferencesRepository.sharedVault.isAuralEnabled = value
        default:
            break
        }
    }

    private func confirmClearLeaderboard() {
        // Simple confirmation - clear immediately for now
        LeaderboardRepository.sharedVault.obliterateCitations()
        HarmonicFeedbackConductor.sharedMaestro.triggerWarningNotification()

        // Show brief confirmation
        let confirmLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        confirmLabel.text = "Leaderboard Cleared!"
        confirmLabel.fontSize = NebulaConfigNexus.DimensionalMetrics.captionFontSize
        confirmLabel.fontColor = NebulaConfigNexus.PrismaticPalette.verdantSuccess
        confirmLabel.position = CGPoint(x: 0, y: -panelHeight / 2 + 100)
        confirmLabel.zPosition = 503
        addChild(confirmLabel)

        confirmLabel.run(SKAction.sequence([
            SKAction.wait(forDuration: 1.5),
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.removeFromParent()
        ]))
    }

    // MARK: - Animation

    func presentWithAnimation() {
        alpha = 0
        containerPanel.setScale(0.85)

        let fadeIn = SKAction.fadeIn(withDuration: 0.25)
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.25)
        scaleUp.timingMode = .easeOut

        run(fadeIn)
        containerPanel.run(scaleUp)
    }

    func dismissWithAnimation() {
        let fadeOut = SKAction.fadeOut(withDuration: 0.2)
        let scaleDown = SKAction.scale(to: 0.85, duration: 0.2)

        containerPanel.run(scaleDown)
        run(fadeOut) { [weak self] in
            self?.onDismiss?()
            self?.removeFromParent()
        }
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        // Dismiss if tapped outside panel
        if !containerPanel.contains(location) {
            dismissWithAnimation()
        }
    }
}

// MARK: - Crystalline Toggle Switch
/// Custom toggle switch with beautiful design
class CrystallineToggleSwitch: SKNode {

    private let trackNode: SKShapeNode
    private let thumbNode: SKShapeNode
    private(set) var isOn: Bool

    var onValueChanged: ((Bool) -> Void)?

    private let trackWidth: CGFloat = 50
    private let trackHeight: CGFloat = 28

    init(isOn: Bool) {
        self.isOn = isOn

        // Track
        trackNode = SKShapeNode(rectOf: CGSize(width: trackWidth, height: trackHeight), cornerRadius: trackHeight / 2)
        trackNode.lineWidth = 0
        trackNode.zPosition = 0

        // Thumb
        thumbNode = SKShapeNode(circleOfRadius: trackHeight / 2 - 3)
        thumbNode.fillColor = NebulaConfigNexus.PrismaticPalette.pearlWhite
        thumbNode.strokeColor = .clear
        thumbNode.zPosition = 1

        super.init()

        isUserInteractionEnabled = true

        addChild(trackNode)
        addChild(thumbNode)

        updateAppearance(animated: false)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateAppearance(animated: Bool) {
        let thumbX: CGFloat = isOn ? trackWidth / 2 - trackHeight / 2 : -trackWidth / 2 + trackHeight / 2

        if animated {
            let move = SKAction.moveTo(x: thumbX, duration: 0.2)
            move.timingMode = .easeInEaseOut
            thumbNode.run(move)
        } else {
            thumbNode.position.x = thumbX
        }

        trackNode.fillColor = isOn ?
            NebulaConfigNexus.PrismaticPalette.verdantSuccess :
            NebulaConfigNexus.PrismaticPalette.shadowOnyx.withAlphaComponent(0.8)
    }

    func toggle() {
        isOn.toggle()
        updateAppearance(animated: true)
        onValueChanged?(isOn)
        HarmonicFeedbackConductor.sharedMaestro.triggerSelectionChange()
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        toggle()
    }
}
