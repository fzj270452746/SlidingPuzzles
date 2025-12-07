//
//  FeedbackComposeController.swift
//  SlidingPuzzles
//
//  Feedback submission view controller
//

import UIKit

protocol FeedbackComposeDelegate: AnyObject {
    func feedbackDidRequestDismissal(_ controller: FeedbackComposeController)
}

class FeedbackComposeController: UIViewController {

    // MARK: - Properties
    weak var composeDelegate: FeedbackComposeDelegate?

    private let backgroundGradientLayer = CAGradientLayer()
    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let dismissButton = UIButton(type: .system)
    private let contentContainer = UIView()
    private let instructionLabel = UILabel()
    private let feedbackTextView = UITextView()
    private let characterCountLabel = UILabel()
    private let submitButton = UIButton(type: .system)

    private let maximumCharacterCount = 500
    private let placeholderText = "Share your thoughts, suggestions, or report issues..."

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureVisualHierarchy()
        configureLayoutConstraints()
        configureKeyboardHandling()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
    }

    // MARK: - Configuration
    private func configureVisualHierarchy() {
        // Background
        backgroundGradientLayer.colors = JadeChromaPalette.backgroundGradientColors
        backgroundGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        backgroundGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)

        // Header
        headerView.backgroundColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.5)
        view.addSubview(headerView)

        // Title
        titleLabel.text = "Feedback"
        titleLabel.font = OrientalTypography.prominentHeading(ofSize: 24)
        titleLabel.textColor = JadeChromaPalette.goldAccent
        titleLabel.textAlignment = .center
        headerView.addSubview(titleLabel)

        // Dismiss button
        dismissButton.setTitle("✕", for: .normal)
        dismissButton.titleLabel?.font = OrientalTypography.prominentHeading(ofSize: 20)
        dismissButton.setTitleColor(JadeChromaPalette.ivoryText, for: .normal)
        dismissButton.addTarget(self, action: #selector(handleDismissAction), for: .touchUpInside)
        headerView.addSubview(dismissButton)

        // Content container
        contentContainer.backgroundColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.3)
        contentContainer.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium
        view.addSubview(contentContainer)

        // Instruction label
        instructionLabel.text = "We'd love to hear from you! Please share any feedback, suggestions, or issues you've encountered."
        instructionLabel.font = OrientalTypography.standardBody(ofSize: 15)
        instructionLabel.textColor = JadeChromaPalette.ivoryText
        instructionLabel.numberOfLines = 0
        contentContainer.addSubview(instructionLabel)

        // Feedback text view
        feedbackTextView.backgroundColor = JadeChromaPalette.ivoryWhite
        feedbackTextView.layer.cornerRadius = LayoutMetrics.cornerRadiusSmall
        feedbackTextView.font = OrientalTypography.standardBody(ofSize: 16)
        feedbackTextView.textColor = JadeChromaPalette.subtleText
        feedbackTextView.text = placeholderText
        feedbackTextView.delegate = self
        feedbackTextView.textContainerInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        contentContainer.addSubview(feedbackTextView)

        // Character count
        characterCountLabel.text = "0/\(maximumCharacterCount)"
        characterCountLabel.font = OrientalTypography.subtleCaption(ofSize: 12)
        characterCountLabel.textColor = JadeChromaPalette.subtleText
        characterCountLabel.textAlignment = .right
        contentContainer.addSubview(characterCountLabel)

        // Submit button
        submitButton.setTitle("Submit Feedback", for: .normal)
        submitButton.titleLabel?.font = OrientalTypography.prominentHeading(ofSize: 18)
        submitButton.backgroundColor = JadeChromaPalette.goldAccent
        submitButton.setTitleColor(JadeChromaPalette.darkText, for: .normal)
        submitButton.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium
        submitButton.layer.shadowColor = UIColor.black.cgColor
        submitButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        submitButton.layer.shadowRadius = 4
        submitButton.layer.shadowOpacity = 0.2
        submitButton.addTarget(self, action: #selector(handleSubmitAction), for: .touchUpInside)
        view.addSubview(submitButton)

        // Tap to dismiss keyboard
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    private func configureLayoutConstraints() {
        headerView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        dismissButton.translatesAutoresizingMaskIntoConstraints = false
        contentContainer.translatesAutoresizingMaskIntoConstraints = false
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        feedbackTextView.translatesAutoresizingMaskIntoConstraints = false
        characterCountLabel.translatesAutoresizingMaskIntoConstraints = false
        submitButton.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: LayoutMetrics.paddingStandard),
            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -LayoutMetrics.paddingStandard),

            dismissButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            dismissButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -LayoutMetrics.paddingStandard),
            dismissButton.widthAnchor.constraint(equalToConstant: 44),
            dismissButton.heightAnchor.constraint(equalToConstant: 44),

            contentContainer.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: LayoutMetrics.paddingGenerous),
            contentContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            contentContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -LayoutMetrics.paddingStandard),

            instructionLabel.topAnchor.constraint(equalTo: contentContainer.topAnchor, constant: LayoutMetrics.paddingStandard),
            instructionLabel.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            instructionLabel.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor, constant: -LayoutMetrics.paddingStandard),

            feedbackTextView.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: LayoutMetrics.paddingStandard),
            feedbackTextView.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            feedbackTextView.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor, constant: -LayoutMetrics.paddingStandard),
            feedbackTextView.heightAnchor.constraint(equalToConstant: 180),

            characterCountLabel.topAnchor.constraint(equalTo: feedbackTextView.bottomAnchor, constant: LayoutMetrics.paddingCompact),
            characterCountLabel.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor, constant: -LayoutMetrics.paddingStandard),
            characterCountLabel.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor, constant: -LayoutMetrics.paddingStandard),

            submitButton.topAnchor.constraint(equalTo: contentContainer.bottomAnchor, constant: LayoutMetrics.paddingGenerous),
            submitButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: LayoutMetrics.paddingExpansive),
            submitButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -LayoutMetrics.paddingExpansive),
            submitButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private func configureKeyboardHandling() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow(_:)),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    // MARK: - Actions
    @objc private func handleDismissAction() {
        composeDelegate?.feedbackDidRequestDismissal(self)
    }

    @objc private func handleSubmitAction() {
        let feedbackText = feedbackTextView.text ?? ""

        if feedbackText.isEmpty || feedbackText == placeholderText {
            showEmptyFeedbackWarning()
            return
        }

        // Simulate submission
        showSubmissionConfirmation()
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }

        UIView.animate(withDuration: 0.3) {
            self.view.transform = CGAffineTransform(translationX: 0, y: -keyboardFrame.height / 3)
        }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        UIView.animate(withDuration: 0.3) {
            self.view.transform = .identity
        }
    }

    // MARK: - Private Methods
    private func showEmptyFeedbackWarning() {
        OrnateDialogPresenter.presentDialog(
            on: self,
            heading: "Empty Feedback",
            description: "Please enter your feedback before submitting.",
            primaryAction: "OK",
            primaryHandler: {}
        )
    }

    private func showSubmissionConfirmation() {
        OrnateDialogPresenter.presentDialog(
            on: self,
            heading: "Thank You!",
            description: "Your feedback has been submitted successfully. We appreciate your input!",
            primaryAction: "Done",
            primaryHandler: { [weak self] in
                guard let self = self else { return }
                self.composeDelegate?.feedbackDidRequestDismissal(self)
            }
        )
    }

    private func updateCharacterCount() {
        let currentText = feedbackTextView.text ?? ""
        let isPlaceholder = currentText == placeholderText

        if isPlaceholder {
            characterCountLabel.text = "0/\(maximumCharacterCount)"
        } else {
            let count = currentText.count
            characterCountLabel.text = "\(count)/\(maximumCharacterCount)"

            if count > maximumCharacterCount {
                characterCountLabel.textColor = JadeChromaPalette.crimsonAccent
            } else {
                characterCountLabel.textColor = JadeChromaPalette.subtleText
            }
        }
    }
}

// MARK: - UITextViewDelegate
extension FeedbackComposeController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == placeholderText {
            textView.text = ""
            textView.textColor = JadeChromaPalette.darkText
        }
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = placeholderText
            textView.textColor = JadeChromaPalette.subtleText
        }
    }

    func textViewDidChange(_ textView: UITextView) {
        updateCharacterCount()

        // Limit text to maximum characters
        if let text = textView.text, text.count > maximumCharacterCount {
            textView.text = String(text.prefix(maximumCharacterCount))
        }
    }
}
