//
//  LuminescentUIComponents.swift
//  QuestPuzzle
//
//  Mahjong Puzzle Quest - Custom UI Components
//

import SpriteKit

// MARK: - Radiant Button Node
/// A beautifully styled button with gradient and glow effects
class RadiantButtonNode: SKNode {

    private let backgroundShape: SKShapeNode
    private let labelNode: SKLabelNode
    private let glowNode: SKShapeNode
    private let iconNode: SKSpriteNode?

    var onTapAction: (() -> Void)?

    private var buttonWidth: CGFloat
    private var buttonHeight: CGFloat

    init(
        title: String,
        width: CGFloat,
        height: CGFloat,
        style: RadiantButtonStyle = .primary,
        iconName: String? = nil
    ) {
        self.buttonWidth = width
        self.buttonHeight = height

        // Create background shape
        backgroundShape = SKShapeNode(rectOf: CGSize(width: width, height: height), cornerRadius: height / 4)
        backgroundShape.zPosition = 1

        // Create glow effect
        glowNode = SKShapeNode(rectOf: CGSize(width: width + 8, height: height + 8), cornerRadius: height / 4 + 4)
        glowNode.zPosition = 0

        // Create label
        labelNode = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.primaryFontFamily)
        labelNode.text = title
        labelNode.fontSize = NebulaConfigNexus.DimensionalMetrics.bodyFontSize
        labelNode.verticalAlignmentMode = .center
        labelNode.horizontalAlignmentMode = .center
        labelNode.zPosition = 2

        // Create optional icon
        if let iconName = iconName {
            iconNode = SKSpriteNode(imageNamed: iconName)
            iconNode?.size = CGSize(width: height * 0.5, height: height * 0.5)
            iconNode?.zPosition = 2
        } else {
            iconNode = nil
        }

        super.init()

        isUserInteractionEnabled = true
        applyStyle(style)

        addChild(glowNode)
        addChild(backgroundShape)
        addChild(labelNode)

        if let icon = iconNode {
            icon.position = CGPoint(x: -width / 2 + height * 0.5, y: 0)
            labelNode.position = CGPoint(x: height * 0.3, y: 0)
            addChild(icon)
        }

        // Add idle animation
        startIdleAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func applyStyle(_ style: RadiantButtonStyle) {
        switch style {
        case .primary:
            backgroundShape.fillColor = NebulaConfigNexus.PrismaticPalette.emberGold
            backgroundShape.strokeColor = NebulaConfigNexus.PrismaticPalette.radiantAmber
            backgroundShape.lineWidth = 2
            glowNode.fillColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.3)
            glowNode.strokeColor = .clear
            labelNode.fontColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx

        case .secondary:
            backgroundShape.fillColor = NebulaConfigNexus.PrismaticPalette.cosmicIndigo
            backgroundShape.strokeColor = NebulaConfigNexus.PrismaticPalette.auroraViolet
            backgroundShape.lineWidth = 2
            glowNode.fillColor = NebulaConfigNexus.PrismaticPalette.auroraViolet.withAlphaComponent(0.3)
            glowNode.strokeColor = .clear
            labelNode.fontColor = NebulaConfigNexus.PrismaticPalette.pearlWhite

        case .accent:
            backgroundShape.fillColor = NebulaConfigNexus.PrismaticPalette.neonCyan
            backgroundShape.strokeColor = NebulaConfigNexus.PrismaticPalette.electricTeal
            backgroundShape.lineWidth = 2
            glowNode.fillColor = NebulaConfigNexus.PrismaticPalette.neonCyan.withAlphaComponent(0.3)
            glowNode.strokeColor = .clear
            labelNode.fontColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx

        case .danger:
            backgroundShape.fillColor = NebulaConfigNexus.PrismaticPalette.crimsonAlert
            backgroundShape.strokeColor = UIColor.red.withAlphaComponent(0.8)
            backgroundShape.lineWidth = 2
            glowNode.fillColor = NebulaConfigNexus.PrismaticPalette.crimsonAlert.withAlphaComponent(0.3)
            glowNode.strokeColor = .clear
            labelNode.fontColor = NebulaConfigNexus.PrismaticPalette.pearlWhite

        case .ghost:
            backgroundShape.fillColor = .clear
            backgroundShape.strokeColor = NebulaConfigNexus.PrismaticPalette.pearlWhite
            backgroundShape.lineWidth = 2
            glowNode.fillColor = .clear
            glowNode.strokeColor = .clear
            labelNode.fontColor = NebulaConfigNexus.PrismaticPalette.pearlWhite
        }
    }

    private func startIdleAnimation() {
        let fadeOut = SKAction.fadeAlpha(to: 0.5, duration: 1.0)
        let fadeIn = SKAction.fadeAlpha(to: 1.0, duration: 1.0)
        let pulse = SKAction.sequence([fadeOut, fadeIn])
        glowNode.run(SKAction.repeatForever(pulse))
    }

    func isPointInsideButton(_ point: CGPoint) -> Bool {
        let halfWidth = buttonWidth / 2
        let halfHeight = buttonHeight / 2
        return point.x >= -halfWidth && point.x <= halfWidth &&
               point.y >= -halfHeight && point.y <= halfHeight
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        let scaleDown = SKAction.scale(to: 0.95, duration: 0.1)
        backgroundShape.run(scaleDown)
        labelNode.run(scaleDown)
        iconNode?.run(scaleDown)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.1)
        backgroundShape.run(scaleUp)
        labelNode.run(scaleUp)
        iconNode?.run(scaleUp)

        if let touch = touches.first {
            let location = touch.location(in: self)
            if isPointInsideButton(location) {
                onTapAction?()
            } else {
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.1)
        backgroundShape.run(scaleUp)
        labelNode.run(scaleUp)
        iconNode?.run(scaleUp)
    }
}

enum RadiantButtonStyle {
    case primary
    case secondary
    case accent
    case danger
    case ghost
}

// MARK: - Ethereal Dialog Node
/// A custom modal dialog with beautiful design
class EtherealDialogNode: SKNode {

    private let overlayNode: SKShapeNode
    private let containerNode: SKShapeNode
    private let titleLabel: SKLabelNode
    private let messageLabel: SKLabelNode
    private var actionButtons: [RadiantButtonNode] = []
    private var dialogHeight: CGFloat = 0

    var onDismissAction: (() -> Void)?

    init(
        title: String,
        message: String,
        dialogWidth: CGFloat,
        dialogHeight: CGFloat
    ) {
        self.dialogHeight = dialogHeight

        // Full screen overlay
        overlayNode = SKShapeNode(rectOf: CGSize(width: 2000, height: 2000))
        overlayNode.fillColor = UIColor.black.withAlphaComponent(0.7)
        overlayNode.strokeColor = .clear
        overlayNode.zPosition = 100
        overlayNode.isUserInteractionEnabled = false

        // Dialog container
        containerNode = SKShapeNode(rectOf: CGSize(width: dialogWidth, height: dialogHeight), cornerRadius: 20)
        containerNode.zPosition = 101
        containerNode.isUserInteractionEnabled = false

        // Title
        titleLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.accentFontFamily)
        titleLabel.text = title
        titleLabel.fontSize = NebulaConfigNexus.DimensionalMetrics.headingFontSize
        titleLabel.zPosition = 102

        // Message
        messageLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        messageLabel.text = message
        messageLabel.fontSize = NebulaConfigNexus.DimensionalMetrics.bodyFontSize
        messageLabel.numberOfLines = 0
        messageLabel.preferredMaxLayoutWidth = dialogWidth - 40
        messageLabel.zPosition = 102

        super.init()

        isUserInteractionEnabled = true
        setupAppearance(dialogWidth: dialogWidth, dialogHeight: dialogHeight)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }

        // Forward touch to buttons if touch is inside any button
        for button in actionButtons {
            let buttonLocation = touch.location(in: button)
            if button.isPointInsideButton(buttonLocation) {
                button.touchesBegan(touches, with: event)
                return
            }
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }

        // Forward touch to buttons
        for button in actionButtons {
            let buttonLocation = touch.location(in: button)
            if button.isPointInsideButton(buttonLocation) {
                button.touchesEnded(touches, with: event)
                return
            }
        }

        // Also forward touchesEnded to any button that had touchesBegan
        for button in actionButtons {
            button.touchesEnded(touches, with: event)
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        for button in actionButtons {
            button.touchesCancelled(touches, with: event)
        }
    }

    private func setupAppearance(dialogWidth: CGFloat, dialogHeight: CGFloat) {
        // Container styling - gradient effect simulation
        containerNode.fillColor = NebulaConfigNexus.PrismaticPalette.cosmicIndigo
        containerNode.strokeColor = NebulaConfigNexus.PrismaticPalette.auroraViolet
        containerNode.lineWidth = 3

        // Add inner glow
        let innerGlow = SKShapeNode(rectOf: CGSize(width: dialogWidth - 10, height: dialogHeight - 10), cornerRadius: 18)
        innerGlow.fillColor = .clear
        innerGlow.strokeColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.3)
        innerGlow.lineWidth = 2
        innerGlow.zPosition = 101.5
        containerNode.addChild(innerGlow)

        // Title styling
        titleLabel.fontColor = NebulaConfigNexus.PrismaticPalette.emberGold
        titleLabel.verticalAlignmentMode = .center
        titleLabel.position = CGPoint(x: 0, y: dialogHeight / 2 - 40)

        // Message styling - position from top, below title
        // Use slightly smaller font for message to fit within dialog
        messageLabel.fontSize = NebulaConfigNexus.DimensionalMetrics.bodyFontSize * 0.9
        messageLabel.fontColor = NebulaConfigNexus.PrismaticPalette.pearlWhite
        messageLabel.verticalAlignmentMode = .top
        messageLabel.horizontalAlignmentMode = .center
        // Position message below title with proper spacing
        messageLabel.position = CGPoint(x: 0, y: dialogHeight / 2 - 75)

        addChild(overlayNode)
        addChild(containerNode)
        addChild(titleLabel)
        addChild(messageLabel)
    }

    func addActionButton(title: String, style: RadiantButtonStyle, action: @escaping () -> Void) {
        let buttonWidth: CGFloat = 120 * NebulaConfigNexus.DimensionalMetrics.scaleFactor
        let buttonHeight: CGFloat = 44 * NebulaConfigNexus.DimensionalMetrics.scaleFactor
        let button = RadiantButtonNode(title: title, width: buttonWidth, height: buttonHeight, style: style)
        button.zPosition = 200

        // Position buttons at bottom of dialog
        let yPosition: CGFloat = -dialogHeight / 2 + 40
        let spacing: CGFloat = 10

        if actionButtons.isEmpty {
            button.position = CGPoint(x: 0, y: yPosition)
        } else {
            // Reposition first button and add second side by side
            actionButtons[0].position = CGPoint(x: -buttonWidth / 2 - spacing, y: yPosition)
            button.position = CGPoint(x: buttonWidth / 2 + spacing, y: yPosition)
        }

        button.onTapAction = { [weak self] in
            action()
            self?.dismissWithAnimation()
        }

        actionButtons.append(button)
        addChild(button)
    }

    func addSingleCenteredButton(title: String, style: RadiantButtonStyle, action: @escaping () -> Void) {
        let buttonWidth = NebulaConfigNexus.DimensionalMetrics.buttonWidth * 0.9
        let buttonHeight = NebulaConfigNexus.DimensionalMetrics.buttonHeight * 0.85
        let button = RadiantButtonNode(title: title, width: buttonWidth, height: buttonHeight, style: style)
        button.zPosition = 200
        // Position button at bottom of dialog with proper margin
        button.position = CGPoint(x: 0, y: -dialogHeight / 2 + 50)

        button.onTapAction = { [weak self] in
            action()
            self?.dismissWithAnimation()
        }

        actionButtons.append(button)
        addChild(button)
    }

    func presentWithAnimation() {
        alpha = 0
        containerNode.setScale(0.8)

        let fadeIn = SKAction.fadeIn(withDuration: 0.3)
        let scaleUp = SKAction.scale(to: 1.0, duration: 0.3)
        scaleUp.timingMode = .easeOut

        run(fadeIn)
        containerNode.run(scaleUp)
    }

    func dismissWithAnimation() {
        let fadeOut = SKAction.fadeOut(withDuration: 0.2)
        let scaleDown = SKAction.scale(to: 0.8, duration: 0.2)

        containerNode.run(scaleDown)
        run(fadeOut) { [weak self] in
            self?.onDismissAction?()
            self?.removeFromParent()
        }
    }
}

// MARK: - Luminescent Score Display
/// Animated score display with particle effects
class LuminescentScoreDisplay: SKNode {

    private let scoreLabel: SKLabelNode
    private let titleLabel: SKLabelNode
    private let containerShape: SKShapeNode

    private(set) var currentScore: Int = 0

    init(title: String, width: CGFloat) {
        // Container
        containerShape = SKShapeNode(rectOf: CGSize(width: width, height: 70), cornerRadius: 12)
        containerShape.fillColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx.withAlphaComponent(0.6)
        containerShape.strokeColor = NebulaConfigNexus.PrismaticPalette.emberGold.withAlphaComponent(0.5)
        containerShape.lineWidth = 2
        containerShape.zPosition = 0

        // Title
        titleLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        titleLabel.text = title
        titleLabel.fontSize = NebulaConfigNexus.DimensionalMetrics.captionFontSize
        titleLabel.fontColor = NebulaConfigNexus.PrismaticPalette.mistGray
        titleLabel.verticalAlignmentMode = .center
        titleLabel.position = CGPoint(x: 0, y: 15)
        titleLabel.zPosition = 1

        // Score
        scoreLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.accentFontFamily)
        scoreLabel.text = "0"
        scoreLabel.fontSize = NebulaConfigNexus.DimensionalMetrics.headingFontSize
        scoreLabel.fontColor = NebulaConfigNexus.PrismaticPalette.emberGold
        scoreLabel.verticalAlignmentMode = .center
        scoreLabel.position = CGPoint(x: 0, y: -12)
        scoreLabel.zPosition = 1

        super.init()

        addChild(containerShape)
        addChild(titleLabel)
        addChild(scoreLabel)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateScore(to newScore: Int, animated: Bool = true) {
        let oldScore = currentScore
        currentScore = newScore

        if animated && newScore > oldScore {
            // Animate score change
            let duration = 0.5
            let steps = 20
            let increment = (newScore - oldScore) / steps

            for i in 0..<steps {
                let delay = Double(i) * (duration / Double(steps))
                let targetScore = oldScore + increment * (i + 1)

                run(SKAction.sequence([
                    SKAction.wait(forDuration: delay),
                    SKAction.run { [weak self] in
                        self?.scoreLabel.text = "\(targetScore)"
                    }
                ]))
            }

            // Ensure final value
            run(SKAction.sequence([
                SKAction.wait(forDuration: duration),
                SKAction.run { [weak self] in
                    self?.scoreLabel.text = "\(newScore)"
                }
            ]))

            // Pulse animation
            let scaleUp = SKAction.scale(to: 1.2, duration: 0.1)
            let scaleDown = SKAction.scale(to: 1.0, duration: 0.1)
            scoreLabel.run(SKAction.sequence([scaleUp, scaleDown]))
        } else {
            scoreLabel.text = "\(newScore)"
        }
    }

    func resetScore() {
        currentScore = 0
        scoreLabel.text = "0"
    }
}

// MARK: - Cascade Progress Indicator
/// Visual progress indicator for game progression
class CascadeProgressIndicator: SKNode {

    private var progressDots: [SKShapeNode] = []
    private let dotSize: CGFloat
    private let totalSteps: Int

    init(steps: Int, dotSize: CGFloat = 16) {
        self.totalSteps = steps
        self.dotSize = dotSize

        super.init()

        setupProgressDots()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupProgressDots() {
        let spacing = dotSize * 2
        let totalWidth = CGFloat(totalSteps - 1) * spacing
        let startX = -totalWidth / 2

        for i in 0..<totalSteps {
            let dot = SKShapeNode(circleOfRadius: dotSize / 2)
            dot.fillColor = NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.3)
            dot.strokeColor = NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.6)
            dot.lineWidth = 2
            dot.position = CGPoint(x: startX + CGFloat(i) * spacing, y: 0)

            progressDots.append(dot)
            addChild(dot)
        }
    }

    func updateProgress(currentStep: Int) {
        for (index, dot) in progressDots.enumerated() {
            if index < currentStep {
                // Completed
                dot.fillColor = NebulaConfigNexus.PrismaticPalette.verdantSuccess
                dot.strokeColor = NebulaConfigNexus.PrismaticPalette.verdantSuccess
            } else if index == currentStep {
                // Current
                dot.fillColor = NebulaConfigNexus.PrismaticPalette.emberGold
                dot.strokeColor = NebulaConfigNexus.PrismaticPalette.emberGold

                // Pulse animation for current
                let scaleUp = SKAction.scale(to: 1.3, duration: 0.3)
                let scaleDown = SKAction.scale(to: 1.0, duration: 0.3)
                dot.run(SKAction.repeatForever(SKAction.sequence([scaleUp, scaleDown])))
            } else {
                // Pending
                dot.fillColor = NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.3)
                dot.strokeColor = NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.6)
                dot.removeAllActions()
                dot.setScale(1.0)
            }
        }
    }

    func reset() {
        for dot in progressDots {
            dot.fillColor = NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.3)
            dot.strokeColor = NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.6)
            dot.removeAllActions()
            dot.setScale(1.0)
        }
    }
}

// MARK: - Prismatic Text Input Field
/// Custom text input display for player name
class PrismaticTextInputNode: SKNode {

    private let backgroundShape: SKShapeNode
    private let textLabel: SKLabelNode
    private let placeholderLabel: SKLabelNode
    private let cursorNode: SKShapeNode

    var currentText: String = ""
    var placeholderText: String
    var maxLength: Int = 12

    var onTextChanged: ((String) -> Void)?

    init(width: CGFloat, height: CGFloat, placeholder: String) {
        self.placeholderText = placeholder

        // Background
        backgroundShape = SKShapeNode(rectOf: CGSize(width: width, height: height), cornerRadius: height / 4)
        backgroundShape.fillColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx.withAlphaComponent(0.8)
        backgroundShape.strokeColor = NebulaConfigNexus.PrismaticPalette.auroraViolet
        backgroundShape.lineWidth = 2
        backgroundShape.zPosition = 0

        // Text label
        textLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        textLabel.fontSize = NebulaConfigNexus.DimensionalMetrics.bodyFontSize
        textLabel.fontColor = NebulaConfigNexus.PrismaticPalette.pearlWhite
        textLabel.verticalAlignmentMode = .center
        textLabel.horizontalAlignmentMode = .center
        textLabel.zPosition = 1

        // Placeholder
        placeholderLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.lightFontFamily)
        placeholderLabel.text = placeholder
        placeholderLabel.fontSize = NebulaConfigNexus.DimensionalMetrics.bodyFontSize
        placeholderLabel.fontColor = NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.6)
        placeholderLabel.verticalAlignmentMode = .center
        placeholderLabel.horizontalAlignmentMode = .center
        placeholderLabel.zPosition = 1

        // Cursor
        cursorNode = SKShapeNode(rectOf: CGSize(width: 2, height: height * 0.6))
        cursorNode.fillColor = NebulaConfigNexus.PrismaticPalette.neonCyan
        cursorNode.strokeColor = .clear
        cursorNode.zPosition = 2
        cursorNode.alpha = 0

        super.init()

        addChild(backgroundShape)
        addChild(textLabel)
        addChild(placeholderLabel)
        addChild(cursorNode)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateText(_ text: String) {
        currentText = String(text.prefix(maxLength))
        textLabel.text = currentText
        placeholderLabel.alpha = currentText.isEmpty ? 1.0 : 0.0
        onTextChanged?(currentText)
    }

    func showCursor() {
        let blink = SKAction.sequence([
            SKAction.fadeIn(withDuration: 0.3),
            SKAction.wait(forDuration: 0.5),
            SKAction.fadeOut(withDuration: 0.3)
        ])
        cursorNode.run(SKAction.repeatForever(blink))
    }

    func hideCursor() {
        cursorNode.removeAllActions()
        cursorNode.alpha = 0
    }
}
