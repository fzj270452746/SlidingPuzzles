//
//  CeramicTileRenderer.swift
//  SlidingPuzzles
//
//  Custom view for rendering a mahjong tile with visible grid cell
//

import UIKit

class CeramicTileRenderer: UIView {

    // MARK: - Properties
    private let cellBackgroundView = UIView()
    private let tileContainerView = UIView()
    private let tileImageView = UIImageView()
    private let highlightOverlay = UIView()

    private(set) var tileVariant: CeramicTileVariant = .vacant
    var gridPosition: (row: Int, column: Int) = (0, 0)

    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureAppearance()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureAppearance()
    }

    // MARK: - Configuration
    private func configureAppearance() {
        backgroundColor = .clear
        clipsToBounds = false  // Allow tileContainerView to animate outside bounds

        // Cell background - always visible to show grid
        cellBackgroundView.backgroundColor = JadeChromaPalette.lightFelt.withAlphaComponent(0.4)
        cellBackgroundView.layer.cornerRadius = LayoutMetrics.cornerRadiusSmall
        cellBackgroundView.layer.borderWidth = 1
        cellBackgroundView.layer.borderColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.5).cgColor
        addSubview(cellBackgroundView)

        // Tile container with 3D mahjong tile effect
        tileContainerView.backgroundColor = JadeChromaPalette.tileBackground
        tileContainerView.layer.cornerRadius = LayoutMetrics.cornerRadiusSmall
        tileContainerView.layer.borderWidth = 1.5
        tileContainerView.layer.borderColor = JadeChromaPalette.tileShadow.cgColor
        tileContainerView.layer.shadowColor = UIColor.black.cgColor
        tileContainerView.layer.shadowOffset = CGSize(width: 2, height: 3)
        tileContainerView.layer.shadowRadius = 4
        tileContainerView.layer.shadowOpacity = 0.3
        addSubview(tileContainerView)

        // Tile image
        tileImageView.contentMode = .scaleAspectFit
        tileImageView.clipsToBounds = true
        tileContainerView.addSubview(tileImageView)

        // Highlight overlay for animations
        highlightOverlay.backgroundColor = UIColor.white.withAlphaComponent(0.4)
        highlightOverlay.alpha = 0
        highlightOverlay.layer.cornerRadius = LayoutMetrics.cornerRadiusSmall
        tileContainerView.addSubview(highlightOverlay)

        configureLayoutConstraints()
    }

    private func configureLayoutConstraints() {
        cellBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        tileContainerView.translatesAutoresizingMaskIntoConstraints = false
        tileImageView.translatesAutoresizingMaskIntoConstraints = false
        highlightOverlay.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            // Cell background fills the entire cell area with small padding
            cellBackgroundView.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            cellBackgroundView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 2),
            cellBackgroundView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -2),
            cellBackgroundView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2),

            // Tile container sits on top of cell background
            tileContainerView.topAnchor.constraint(equalTo: topAnchor, constant: 3),
            tileContainerView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 3),
            tileContainerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -3),
            tileContainerView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -3),

            // Tile image inside container
            tileImageView.topAnchor.constraint(equalTo: tileContainerView.topAnchor, constant: 4),
            tileImageView.leadingAnchor.constraint(equalTo: tileContainerView.leadingAnchor, constant: 4),
            tileImageView.trailingAnchor.constraint(equalTo: tileContainerView.trailingAnchor, constant: -4),
            tileImageView.bottomAnchor.constraint(equalTo: tileContainerView.bottomAnchor, constant: -4),

            // Highlight overlay covers the tile container
            highlightOverlay.topAnchor.constraint(equalTo: tileContainerView.topAnchor),
            highlightOverlay.leadingAnchor.constraint(equalTo: tileContainerView.leadingAnchor),
            highlightOverlay.trailingAnchor.constraint(equalTo: tileContainerView.trailingAnchor),
            highlightOverlay.bottomAnchor.constraint(equalTo: tileContainerView.bottomAnchor)
        ])
    }

    // MARK: - Public Methods
    func assignTileVariant(_ variant: CeramicTileVariant) {
        tileVariant = variant

        // Cell background is always visible to show the grid
        cellBackgroundView.isHidden = false
        isHidden = false

        if variant.isOccupied {
            tileImageView.image = UIImage(named: variant.iconAssetIdentifier)
            tileContainerView.isHidden = false
            tileContainerView.alpha = 1
        } else {
            tileImageView.image = nil
            tileContainerView.isHidden = true
            tileContainerView.alpha = 0
        }
    }

    func illuminateTemporarily() {
        guard tileVariant.isOccupied else { return }
        highlightOverlay.alpha = 0.6
        UIView.animate(withDuration: LayoutMetrics.animationStandard) {
            self.highlightOverlay.alpha = 0
        }
    }

    func performArrivalAnimation() {
        guard tileVariant.isOccupied else { return }
        let originalTransform = tileContainerView.transform
        tileContainerView.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        tileContainerView.alpha = 0

        UIView.animate(withDuration: LayoutMetrics.animationDeliberate, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.tileContainerView.transform = originalTransform
            self.tileContainerView.alpha = 1
        }
    }

    func performVictoryPulse() {
        guard tileVariant.isOccupied else { return }
        UIView.animate(withDuration: 0.15, animations: {
            self.tileContainerView.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }) { _ in
            UIView.animate(withDuration: 0.15) {
                self.tileContainerView.transform = .identity
            }
        }
    }

    // MARK: - Animation Support
    func animateTileContainerSlide(deltaX: CGFloat, deltaY: CGFloat, duration: TimeInterval, completion: @escaping () -> Void) {
        guard tileVariant.isOccupied else {
            completion()
            return
        }

        UIView.animate(withDuration: duration, delay: 0, options: [.curveEaseInOut]) {
            self.tileContainerView.transform = CGAffineTransform(translationX: deltaX, y: deltaY)
        } completion: { _ in
            CATransaction.begin()
            CATransaction.setDisableActions(true)

            self.tileContainerView.isHidden = true
            self.tileContainerView.transform = .identity
            self.tileVariant = .vacant
            self.tileImageView.image = nil

            CATransaction.commit()
            completion()
        }
    }

    func showTileWithAnimation(variant: CeramicTileVariant) {
        guard variant.isOccupied else { return }

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        tileVariant = variant
        tileImageView.image = UIImage(named: variant.iconAssetIdentifier)
        tileContainerView.isHidden = false
        tileContainerView.alpha = 1
        tileContainerView.transform = .identity

        CATransaction.commit()

        setNeedsLayout()
        layoutIfNeeded()
    }
}
