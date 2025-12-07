//
//  OrnateDialogPresenter.swift
//  SlidingPuzzles
//
//  Custom dialog/alert component with mahjong-themed design
//

import UIKit

class OrnateDialogPresenter: UIView {

    // MARK: - Subviews
    private let obscuringBackdrop = UIView()
    private let dialogContainer = UIView()
    private let headingLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let actionButtonStack = UIStackView()
    private let decorativeTopBorder = UIView()
    private let decorativeBottomBorder = UIView()

    // MARK: - Properties
    private var dismissalHandler: (() -> Void)?

    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureVisualHierarchy()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureVisualHierarchy()
    }

    // MARK: - Configuration
    private func configureVisualHierarchy() {
        // Backdrop setup
        obscuringBackdrop.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        obscuringBackdrop.alpha = 0
        addSubview(obscuringBackdrop)

        // Dialog container
        dialogContainer.backgroundColor = JadeChromaPalette.ivoryWhite
        dialogContainer.layer.cornerRadius = LayoutMetrics.cornerRadiusLarge
        dialogContainer.layer.shadowColor = UIColor.black.cgColor
        dialogContainer.layer.shadowOffset = CGSize(width: 0, height: 8)
        dialogContainer.layer.shadowRadius = LayoutMetrics.shadowRadiusPronounced
        dialogContainer.layer.shadowOpacity = 0.3
        dialogContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        dialogContainer.alpha = 0
        addSubview(dialogContainer)

        // Decorative borders
        decorativeTopBorder.backgroundColor = JadeChromaPalette.jadePrimary
        decorativeBottomBorder.backgroundColor = JadeChromaPalette.goldAccent
        dialogContainer.addSubview(decorativeTopBorder)
        dialogContainer.addSubview(decorativeBottomBorder)

        // Heading label
        headingLabel.font = OrientalTypography.prominentHeading(ofSize: 22)
        headingLabel.textColor = JadeChromaPalette.darkText
        headingLabel.textAlignment = .center
        headingLabel.numberOfLines = 0
        dialogContainer.addSubview(headingLabel)

        // Description label
        descriptionLabel.font = OrientalTypography.standardBody(ofSize: 16)
        descriptionLabel.textColor = JadeChromaPalette.darkText.withAlphaComponent(0.8)
        descriptionLabel.textAlignment = .center
        descriptionLabel.numberOfLines = 0
        dialogContainer.addSubview(descriptionLabel)

        // Action button stack
        actionButtonStack.axis = .horizontal
        actionButtonStack.distribution = .fillEqually
        actionButtonStack.spacing = 12
        dialogContainer.addSubview(actionButtonStack)

        configureLayoutConstraints()
    }

    private func configureLayoutConstraints() {
        obscuringBackdrop.translatesAutoresizingMaskIntoConstraints = false
        dialogContainer.translatesAutoresizingMaskIntoConstraints = false
        decorativeTopBorder.translatesAutoresizingMaskIntoConstraints = false
        decorativeBottomBorder.translatesAutoresizingMaskIntoConstraints = false
        headingLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        actionButtonStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            obscuringBackdrop.topAnchor.constraint(equalTo: topAnchor),
            obscuringBackdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            obscuringBackdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            obscuringBackdrop.bottomAnchor.constraint(equalTo: bottomAnchor),

            dialogContainer.centerXAnchor.constraint(equalTo: centerXAnchor),
            dialogContainer.centerYAnchor.constraint(equalTo: centerYAnchor),
            dialogContainer.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.85),

            decorativeTopBorder.topAnchor.constraint(equalTo: dialogContainer.topAnchor),
            decorativeTopBorder.leadingAnchor.constraint(equalTo: dialogContainer.leadingAnchor),
            decorativeTopBorder.trailingAnchor.constraint(equalTo: dialogContainer.trailingAnchor),
            decorativeTopBorder.heightAnchor.constraint(equalToConstant: 6),

            decorativeBottomBorder.bottomAnchor.constraint(equalTo: dialogContainer.bottomAnchor),
            decorativeBottomBorder.leadingAnchor.constraint(equalTo: dialogContainer.leadingAnchor),
            decorativeBottomBorder.trailingAnchor.constraint(equalTo: dialogContainer.trailingAnchor),
            decorativeBottomBorder.heightAnchor.constraint(equalToConstant: 4),

            headingLabel.topAnchor.constraint(equalTo: decorativeTopBorder.bottomAnchor, constant: LayoutMetrics.paddingGenerous),
            headingLabel.leadingAnchor.constraint(equalTo: dialogContainer.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            headingLabel.trailingAnchor.constraint(equalTo: dialogContainer.trailingAnchor, constant: -LayoutMetrics.paddingStandard),

            descriptionLabel.topAnchor.constraint(equalTo: headingLabel.bottomAnchor, constant: LayoutMetrics.paddingCompact),
            descriptionLabel.leadingAnchor.constraint(equalTo: dialogContainer.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            descriptionLabel.trailingAnchor.constraint(equalTo: dialogContainer.trailingAnchor, constant: -LayoutMetrics.paddingStandard),

            actionButtonStack.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: LayoutMetrics.paddingGenerous),
            actionButtonStack.leadingAnchor.constraint(equalTo: dialogContainer.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            actionButtonStack.trailingAnchor.constraint(equalTo: dialogContainer.trailingAnchor, constant: -LayoutMetrics.paddingStandard),
            actionButtonStack.bottomAnchor.constraint(equalTo: decorativeBottomBorder.topAnchor, constant: -LayoutMetrics.paddingGenerous),
            actionButtonStack.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    // MARK: - Public Methods
    func configureContent(heading: String, description: String) {
        headingLabel.text = heading
        descriptionLabel.text = description
    }

    func appendPrimaryAction(title: String, handler: @escaping () -> Void) {
        let button = fabricateStyledButton(title: title, isPrimary: true)
        button.addAction(UIAction { [weak self] _ in
            self?.concealWithAnimation {
                handler()
            }
        }, for: .touchUpInside)
        actionButtonStack.addArrangedSubview(button)
    }

    func appendSecondaryAction(title: String, handler: @escaping () -> Void) {
        let button = fabricateStyledButton(title: title, isPrimary: false)
        button.addAction(UIAction { [weak self] _ in
            self?.concealWithAnimation {
                handler()
            }
        }, for: .touchUpInside)
        actionButtonStack.addArrangedSubview(button)
    }

    func revealWithAnimation(onDismissal: (() -> Void)? = nil) {
        self.dismissalHandler = onDismissal

        UIView.animate(withDuration: LayoutMetrics.animationStandard, delay: 0, options: .curveEaseOut) {
            self.obscuringBackdrop.alpha = 1
        }

        UIView.animate(withDuration: LayoutMetrics.animationDeliberate, delay: 0.05, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.dialogContainer.transform = .identity
            self.dialogContainer.alpha = 1
        }
    }

    func concealWithAnimation(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: LayoutMetrics.animationSwift, animations: {
            self.obscuringBackdrop.alpha = 0
            self.dialogContainer.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            self.dialogContainer.alpha = 0
        }) { _ in
            self.removeFromSuperview()
            completion?()
            self.dismissalHandler?()
        }
    }

    // MARK: - Private Helpers
    private func fabricateStyledButton(title: String, isPrimary: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = OrientalTypography.prominentHeading(ofSize: 16)
        button.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium

        if isPrimary {
            button.backgroundColor = JadeChromaPalette.goldAccent
            button.setTitleColor(JadeChromaPalette.darkText, for: .normal)
        } else {
            button.backgroundColor = JadeChromaPalette.jadePrimary
            button.setTitleColor(JadeChromaPalette.ivoryText, for: .normal)
        }

        return button
    }

    // MARK: - Static Convenience Methods
    static func presentDialog(on viewController: UIViewController, heading: String, description: String, primaryAction: String, primaryHandler: @escaping () -> Void, secondaryAction: String? = nil, secondaryHandler: (() -> Void)? = nil) {

        guard let window = viewController.view.window else { return }

        let dialog = OrnateDialogPresenter(frame: window.bounds)
        dialog.configureContent(heading: heading, description: description)
        dialog.appendPrimaryAction(title: primaryAction, handler: primaryHandler)

        if let secondary = secondaryAction, let handler = secondaryHandler {
            dialog.appendSecondaryAction(title: secondary, handler: handler)
        }

        window.addSubview(dialog)
        dialog.revealWithAnimation()
    }
}
