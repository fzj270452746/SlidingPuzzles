//
//  DirectionalArrowControl.swift
//  SlidingPuzzles
//
//  Custom button for directional control arrows
//

import UIKit

protocol DirectionalArrowDelegate: AnyObject {
    func arrowControlActivated(_ control: DirectionalArrowControl)
}

class DirectionalArrowControl: UIButton {

    // MARK: - Properties
    let slidingVector: SlidingVector
    let lineIndex: Int  // Row index for horizontal slides, column index for vertical slides
    weak var arrowDelegate: DirectionalArrowDelegate?

    private let arrowImageView = UIImageView()
    private let pressedOverlay = UIView()

    // MARK: - Initialization
    init(vector: SlidingVector, lineIndex: Int) {
        self.slidingVector = vector
        self.lineIndex = lineIndex
        super.init(frame: .zero)
        configureAppearance()
    }

    required init?(coder: NSCoder) {
        self.slidingVector = .ascend
        self.lineIndex = 0
        super.init(coder: coder)
        configureAppearance()
    }

    // MARK: - Configuration
    private func configureAppearance() {
        backgroundColor = JadeChromaPalette.jadePrimary
        layer.cornerRadius = LayoutMetrics.cornerRadiusSmall

        // Shadow for depth
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 1, height: 2)
        layer.shadowRadius = 3
        layer.shadowOpacity = 0.3

        // Arrow image
        arrowImageView.contentMode = .scaleAspectFit
        arrowImageView.tintColor = JadeChromaPalette.ivoryWhite
        arrowImageView.isUserInteractionEnabled = false
        addSubview(arrowImageView)

        // Pressed overlay
        pressedOverlay.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        pressedOverlay.alpha = 0
        pressedOverlay.layer.cornerRadius = LayoutMetrics.cornerRadiusSmall
        pressedOverlay.isUserInteractionEnabled = false
        addSubview(pressedOverlay)

        configureLayoutConstraints()
        configureArrowAsset()
        configureInteractions()
    }

    private func configureLayoutConstraints() {
        arrowImageView.translatesAutoresizingMaskIntoConstraints = false
        pressedOverlay.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            arrowImageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            arrowImageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            arrowImageView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.6),
            arrowImageView.heightAnchor.constraint(equalTo: heightAnchor, multiplier: 0.6),

            pressedOverlay.topAnchor.constraint(equalTo: topAnchor),
            pressedOverlay.leadingAnchor.constraint(equalTo: leadingAnchor),
            pressedOverlay.trailingAnchor.constraint(equalTo: trailingAnchor),
            pressedOverlay.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func configureArrowAsset() {
        var assetName: String
        switch slidingVector {
        case .ascend:
            assetName = "top"
        case .descend:
            assetName = "bottom"
        case .portside:
            assetName = "left"
        case .starboard:
            assetName = "right"
        }
        arrowImageView.image = UIImage(named: assetName)?.withRenderingMode(.alwaysOriginal)
    }

    private func configureInteractions() {
        addTarget(self, action: #selector(handleTouchDown), for: .touchDown)
        addTarget(self, action: #selector(handleTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        addTarget(self, action: #selector(handleTouchActivation), for: .touchUpInside)
    }

    // MARK: - Interaction Handlers
    @objc private func handleTouchDown() {
        UIView.animate(withDuration: 0.1) {
            self.pressedOverlay.alpha = 1
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }
    }

    @objc private func handleTouchUp() {
        UIView.animate(withDuration: 0.1) {
            self.pressedOverlay.alpha = 0
            self.transform = .identity
        }
    }

    @objc private func handleTouchActivation() {
        arrowDelegate?.arrowControlActivated(self)
        performActivationFeedback()
    }

    private func performActivationFeedback() {
        let feedbackGenerator = UIImpactFeedbackGenerator(style: .medium)
        feedbackGenerator.impactOccurred()
    }

    // MARK: - Public Methods
    func temporarilyDisable() {
        isUserInteractionEnabled = false
        alpha = 0.5
    }

    func reenableInteraction() {
        isUserInteractionEnabled = true
        alpha = 1.0
    }
}
