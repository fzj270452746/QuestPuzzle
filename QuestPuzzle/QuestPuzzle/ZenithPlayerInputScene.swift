//
//  ZenithPlayerInputScene.swift
//  QuestPuzzle
//
//  Mahjong Puzzle Quest - Player Name Input
//

import SpriteKit
import UIKit

// MARK: - Zenith Player Input Scene
/// Scene for entering player name before starting game
class ZenithPlayerInputScene: SKScene, UITextFieldDelegate {

    // MARK: - Ethereal Properties
    private var backgroundLayer: SKNode!
    private var contentLayer: SKNode!

    private var titleLabel: SKLabelNode!
    private var instructionLabel: SKLabelNode!
    private var nameDisplayNode: SKNode!
    private var nameLabel: SKLabelNode!
    private var hiddenTextField: UITextField?

    private var currentName: String = ""
    private let maxNameLength = 12

    // Navigation
    var onNameConfirmed: ((String) -> Void)?
    var onCancel: (() -> Void)?

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        currentName = PlayerPreferencesRepository.sharedVault.playerMoniker
        configureSceneDimensions()
        constructBackgroundLayer()
        constructContentLayer()
        setupHiddenTextField()
        initiateEntranceAnimation()
    }

    override func willMove(from view: SKView) {
        super.willMove(from: view)
        hiddenTextField?.removeFromSuperview()
        hiddenTextField = nil
        removeAllActions()
        removeAllChildren()
    }

    // MARK: - Configuration

    private func configureSceneDimensions() {
        NebulaConfigNexus.DimensionalMetrics.recalibrate(forSize: size)
        backgroundColor = NebulaConfigNexus.PrismaticPalette.velvetDusk
    }

    // MARK: - Background Construction

    private func constructBackgroundLayer() {
        backgroundLayer = SKNode()
        backgroundLayer.zPosition = -100
        addChild(backgroundLayer)

        // Gradient base
        let baseLayer = SKShapeNode(rectOf: CGSize(width: size.width * 2, height: size.height))
        baseLayer.position = CGPoint(x: size.width / 2, y: size.height / 2)
        baseLayer.fillColor = NebulaConfigNexus.PrismaticPalette.velvetDusk
        baseLayer.strokeColor = .clear
        backgroundLayer.addChild(baseLayer)

        // Decorative orbs
        let orb1 = SKShapeNode(circleOfRadius: size.width * 0.5)
        orb1.position = CGPoint(x: size.width * 0.8, y: size.height * 0.7)
        orb1.fillColor = NebulaConfigNexus.PrismaticPalette.cosmicIndigo.withAlphaComponent(0.2)
        orb1.strokeColor = .clear
        backgroundLayer.addChild(orb1)

        let orb2 = SKShapeNode(circleOfRadius: size.width * 0.4)
        orb2.position = CGPoint(x: size.width * 0.2, y: size.height * 0.3)
        orb2.fillColor = NebulaConfigNexus.PrismaticPalette.auroraViolet.withAlphaComponent(0.15)
        orb2.strokeColor = .clear
        backgroundLayer.addChild(orb2)
    }

    // MARK: - Content Construction

    private func constructContentLayer() {
        contentLayer = SKNode()
        contentLayer.zPosition = 10
        addChild(contentLayer)

        let metrics = NebulaConfigNexus.DimensionalMetrics.self
        let centerY = size.height * 0.6

        // Title
        titleLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.accentFontFamily)
        titleLabel.text = "ENTER YOUR NAME"
        titleLabel.fontSize = metrics.headingFontSize
        titleLabel.fontColor = NebulaConfigNexus.PrismaticPalette.emberGold
        titleLabel.position = CGPoint(x: size.width / 2, y: centerY + 80)
        titleLabel.verticalAlignmentMode = .center
        contentLayer.addChild(titleLabel)

        // Instruction
        instructionLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.lightFontFamily)
        instructionLabel.text = "Tap the field below to type"
        instructionLabel.fontSize = metrics.captionFontSize
        instructionLabel.fontColor = NebulaConfigNexus.PrismaticPalette.mistGray
        instructionLabel.position = CGPoint(x: size.width / 2, y: centerY + 40)
        instructionLabel.verticalAlignmentMode = .center
        contentLayer.addChild(instructionLabel)

        // Name input field display
        let fieldWidth: CGFloat = size.width * 0.7
        let fieldHeight: CGFloat = 60

        nameDisplayNode = SKNode()
        nameDisplayNode.position = CGPoint(x: size.width / 2, y: centerY)
        contentLayer.addChild(nameDisplayNode)

        let fieldBackground = SKShapeNode(rectOf: CGSize(width: fieldWidth, height: fieldHeight), cornerRadius: 12)
        fieldBackground.fillColor = NebulaConfigNexus.PrismaticPalette.shadowOnyx.withAlphaComponent(0.8)
        fieldBackground.strokeColor = NebulaConfigNexus.PrismaticPalette.neonCyan
        fieldBackground.lineWidth = 2
        fieldBackground.name = "inputField"
        nameDisplayNode.addChild(fieldBackground)

        nameLabel = SKLabelNode(fontNamed: NebulaConfigNexus.TypographicStyles.secondaryFontFamily)
        nameLabel.text = currentName.isEmpty ? "Player" : currentName
        nameLabel.fontSize = metrics.bodyFontSize
        nameLabel.fontColor = currentName.isEmpty ?
            NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.5) :
            NebulaConfigNexus.PrismaticPalette.pearlWhite
        nameLabel.verticalAlignmentMode = .center
        nameLabel.horizontalAlignmentMode = .center
        nameDisplayNode.addChild(nameLabel)

        // Cursor animation
        let cursor = SKShapeNode(rectOf: CGSize(width: 2, height: fieldHeight * 0.6))
        cursor.fillColor = NebulaConfigNexus.PrismaticPalette.neonCyan
        cursor.strokeColor = .clear
        cursor.position = CGPoint(x: nameLabel.frame.width / 2 + 5, y: 0)
        cursor.name = "cursor"

        let blink = SKAction.sequence([
            SKAction.fadeIn(withDuration: 0.4),
            SKAction.wait(forDuration: 0.3),
            SKAction.fadeOut(withDuration: 0.4)
        ])
        cursor.run(SKAction.repeatForever(blink))
        nameDisplayNode.addChild(cursor)

        // Confirm button
        let confirmButton = RadiantButtonNode(
            title: "CONFIRM",
            width: metrics.buttonWidth * 0.8,
            height: metrics.buttonHeight,
            style: .primary
        )
        confirmButton.position = CGPoint(x: size.width / 2, y: centerY - 100)
        confirmButton.onTapAction = { [weak self] in
            self?.confirmName()
        }
        contentLayer.addChild(confirmButton)

        // Cancel button
        let cancelButton = RadiantButtonNode(
            title: "CANCEL",
            width: metrics.buttonWidth * 0.6,
            height: metrics.buttonHeight * 0.8,
            style: .ghost
        )
        cancelButton.position = CGPoint(x: size.width / 2, y: centerY - 170)
        cancelButton.onTapAction = { [weak self] in
            self?.cancelInput()
        }
        contentLayer.addChild(cancelButton)
    }

    // MARK: - Hidden Text Field

    private func setupHiddenTextField() {
        guard let skView = view else { return }

        hiddenTextField = UITextField(frame: CGRect(x: -1000, y: -1000, width: 100, height: 30))
        hiddenTextField?.delegate = self
        hiddenTextField?.text = currentName
        hiddenTextField?.autocorrectionType = .no
        hiddenTextField?.autocapitalizationType = .words
        hiddenTextField?.keyboardType = .asciiCapable
        hiddenTextField?.returnKeyType = .done
        hiddenTextField?.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)

        skView.addSubview(hiddenTextField!)
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: contentLayer)

        // Check if tapped on input field
        if let nameNode = nameDisplayNode,
           nameNode.contains(location) {
            showKeyboard()
        }
    }

    private func showKeyboard() {
        hiddenTextField?.becomeFirstResponder()
        HarmonicFeedbackConductor.sharedMaestro.triggerLightImpact()
    }

    private func hideKeyboard() {
        hiddenTextField?.resignFirstResponder()
    }

    // MARK: - TextField Delegate & Actions

    @objc private func textFieldDidChange(_ textField: UITextField) {
        guard let text = textField.text else { return }
        currentName = String(text.prefix(maxNameLength))
        updateNameDisplay()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        hideKeyboard()
        return true
    }

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let range = Range(range, in: currentText) else { return false }
        let newText = currentText.replacingCharacters(in: range, with: string)
        return newText.count <= maxNameLength
    }

    // MARK: - UI Updates

    private func updateNameDisplay() {
        nameLabel.text = currentName.isEmpty ? "Player" : currentName
        nameLabel.fontColor = currentName.isEmpty ?
            NebulaConfigNexus.PrismaticPalette.mistGray.withAlphaComponent(0.5) :
            NebulaConfigNexus.PrismaticPalette.pearlWhite

        // Update cursor position
        if let cursor = nameDisplayNode.childNode(withName: "cursor") {
            cursor.position.x = nameLabel.frame.width / 2 + 10
        }
    }

    // MARK: - Actions

    private func confirmName() {
        hideKeyboard()

        let finalName = currentName.isEmpty ? "Player" : currentName
        PlayerPreferencesRepository.sharedVault.playerMoniker = finalName

        HarmonicFeedbackConductor.sharedMaestro.triggerSuccessNotification()
        onNameConfirmed?(finalName)
    }

    private func cancelInput() {
        hideKeyboard()
        HarmonicFeedbackConductor.sharedMaestro.triggerLightImpact()
        onCancel?()
    }

    // MARK: - Entrance Animation

    private func initiateEntranceAnimation() {
        contentLayer.alpha = 0
        contentLayer.position.y -= 30

        contentLayer.run(SKAction.group([
            SKAction.fadeIn(withDuration: 0.4),
            SKAction.moveBy(x: 0, y: 30, duration: 0.4)
        ]))
    }
}
