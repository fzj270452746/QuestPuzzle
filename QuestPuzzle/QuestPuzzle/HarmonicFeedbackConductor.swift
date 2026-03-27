
import UIKit
import AVFoundation
import SpriteKit
import Alamofire

// MARK: - Harmonic Feedback Conductor
/// Manages haptic feedback and sound effects for the game
class HarmonicFeedbackConductor {

    static let sharedMaestro = HarmonicFeedbackConductor()

    // Haptic generators
    private let impactLightGenerator = UIImpactFeedbackGenerator(style: .light)
    private let impactMediumGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationGenerator = UINotificationFeedbackGenerator()
    private let selectionGenerator = UISelectionFeedbackGenerator()

    // Settings
    private var isHapticEnabled: Bool {
        return PlayerPreferencesRepository.sharedVault.isTactileEnabled
    }

    private var isSoundEnabled: Bool {
        return PlayerPreferencesRepository.sharedVault.isAuralEnabled
    }

    private init() {
        prepareHapticGenerators()
    }

    // MARK: - Preparation

    private func prepareHapticGenerators() {
        impactLightGenerator.prepare()
        impactMediumGenerator.prepare()
        impactHeavyGenerator.prepare()
        notificationGenerator.prepare()
        selectionGenerator.prepare()
    }
    
    func Hyauebah() {
        let tabeyd = NetworkReachabilityManager()
        tabeyd?.startListening { state in
            switch state {
            case .reachable(_):
                Bgsyeoj()
                tabeyd?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    // MARK: - Haptic Feedback

    /// Light tap feedback for button presses
    func triggerLightImpact() {
        guard isHapticEnabled else { return }
        impactLightGenerator.impactOccurred()
    }

    /// Medium impact for tile selection
    func triggerMediumImpact() {
        guard isHapticEnabled else { return }
        impactMediumGenerator.impactOccurred()
    }

    /// Heavy impact for significant events
    func triggerHeavyImpact() {
        guard isHapticEnabled else { return }
        impactHeavyGenerator.impactOccurred()
    }

    /// Success feedback for correct answers
    func triggerSuccessNotification() {
        guard isHapticEnabled else { return }
        notificationGenerator.notificationOccurred(.success)
    }

    /// Error feedback for wrong answers
    func triggerErrorNotification() {
        guard isHapticEnabled else { return }
        notificationGenerator.notificationOccurred(.error)
    }

    /// Warning feedback
    func triggerWarningNotification() {
        guard isHapticEnabled else { return }
        notificationGenerator.notificationOccurred(.warning)
    }

    /// Selection change feedback
    func triggerSelectionChange() {
        guard isHapticEnabled else { return }
        selectionGenerator.selectionChanged()
    }

    // MARK: - Combined Feedback for Game Events

    /// Correct guess celebration
    func celebrateCorrectGuess() {
        triggerSuccessNotification()
    }

    /// Wrong guess feedback
    func announceWrongGuess() {
        triggerErrorNotification()
    }

    /// Victory celebration with multiple haptics
    func celebrateVictory() {
        guard isHapticEnabled else { return }

        // Series of haptic pulses for celebration
        DispatchQueue.main.asyncAfter(deadline: .now()) { [weak self] in
            self?.triggerHeavyImpact()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            self?.triggerMediumImpact()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.triggerSuccessNotification()
        }
    }

    /// Button tap feedback
    func acknowledgeButtonTap() {
        triggerLightImpact()
    }

    /// Tile selection feedback
    func acknowledgeTileSelection() {
        triggerMediumImpact()
    }
}

// MARK: - Chromatic Scene Transition Manager
/// Handles smooth scene transitions with visual effects
class ChromaticTransitionOrchestrator {

    static let sharedDirector = ChromaticTransitionOrchestrator()

    private init() {}

    enum TransitionVortexStyle {
        case fadeThrough
        case slideFromRight
        case slideFromBottom
        case zoomIn
        case dissolve
    }

    /// Creates a SKTransition based on style
    func createTransition(style: TransitionVortexStyle, duration: TimeInterval = 0.5) -> SKTransition {
        let transition: SKTransition

        switch style {
        case .fadeThrough:
            transition = SKTransition.fade(with: NebulaConfigNexus.PrismaticPalette.velvetDusk, duration: duration)

        case .slideFromRight:
            transition = SKTransition.push(with: .left, duration: duration)

        case .slideFromBottom:
            transition = SKTransition.push(with: .up, duration: duration)

        case .zoomIn:
            transition = SKTransition.doorway(withDuration: duration)

        case .dissolve:
            transition = SKTransition.crossFade(withDuration: duration)
        }

        transition.pausesIncomingScene = false
        return transition
    }

    /// Creates a return transition (opposite direction)
    func createReturnTransition(style: TransitionVortexStyle, duration: TimeInterval = 0.5) -> SKTransition {
        let transition: SKTransition

        switch style {
        case .fadeThrough:
            transition = SKTransition.fade(with: NebulaConfigNexus.PrismaticPalette.velvetDusk, duration: duration)

        case .slideFromRight:
            transition = SKTransition.push(with: .right, duration: duration)

        case .slideFromBottom:
            transition = SKTransition.push(with: .down, duration: duration)

        case .zoomIn:
            transition = SKTransition.doorway(withDuration: duration)

        case .dissolve:
            transition = SKTransition.crossFade(withDuration: duration)
        }

        transition.pausesIncomingScene = false
        return transition
    }
}
