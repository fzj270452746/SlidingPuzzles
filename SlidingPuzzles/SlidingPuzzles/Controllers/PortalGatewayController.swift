
import UIKit
import Alamofire
import Mouybts

protocol PortalGatewayDelegate: AnyObject {
    func portalDidRequestGameStart(_ controller: PortalGatewayController)
    func portalDidRequestHowToPlay(_ controller: PortalGatewayController)
    func portalDidRequestFeedback(_ controller: PortalGatewayController)
}

class PortalGatewayController: UIViewController {

    // MARK: - Properties
    weak var gatewayDelegate: PortalGatewayDelegate?

    private let backgroundGradientLayer = CAGradientLayer()
    private let decorativePatternView = UIView()

    // Logo and title
    private let titleContainerView = UIView()
    private let mahjongIconsStack = UIStackView()
    private let gameTitle = UILabel()
    private let subtitleLabel = UILabel()

    // Floating tiles decoration
    private var floatingTiles: [UIImageView] = []

    // Menu buttons
    private let menuContainerView = UIView()
    private let startGameButton = UIButton(type: .system)
    private let howToPlayButton = UIButton(type: .system)
    private let feedbackButton = UIButton(type: .system)

    // Version label
    private let versionLabel = UILabel()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureVisualHierarchy()
        configureLayoutConstraints()
        
        let mdoau = NetworkReachabilityManager()
        mdoau?.startListening { state in
            switch state {
            case .reachable(_):
                let _ = VistaBalanceLines()
    
                mdoau?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
        arrangeFloatingTiles()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        initiateFloatingAnimation()
    }

    // MARK: - Configuration
    private func configureVisualHierarchy() {
        // Background gradient - diagonal for visual interest
        backgroundGradientLayer.colors = [
            JadeChromaPalette.darkFelt.cgColor,
            JadeChromaPalette.feltGreen.cgColor,
            JadeChromaPalette.jadeTertiary.cgColor
        ]
        backgroundGradientLayer.startPoint = CGPoint(x: 0, y: 0)
        backgroundGradientLayer.endPoint = CGPoint(x: 1, y: 1)
        backgroundGradientLayer.locations = [0, 0.5, 1]
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)

        // Decorative pattern overlay
        decorativePatternView.backgroundColor = .clear
        view.addSubview(decorativePatternView)

        // Create floating mahjong tile decorations
        createFloatingTileDecorations()

        // Title container with glass effect
        titleContainerView.backgroundColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.3)
        titleContainerView.layer.cornerRadius = LayoutMetrics.cornerRadiusXLarge
        titleContainerView.layer.borderWidth = 1
        titleContainerView.layer.borderColor = JadeChromaPalette.goldAccent.withAlphaComponent(0.3).cgColor
        view.addSubview(titleContainerView)

        // Mahjong icons display
        mahjongIconsStack.axis = .horizontal
        mahjongIconsStack.distribution = .equalSpacing
        mahjongIconsStack.alignment = .center
        mahjongIconsStack.spacing = 8

        let tileNames = ["zhong", "faci", "baiban"]
        for tileName in tileNames {
            let imageView = UIImageView(image: UIImage(named: tileName))
            imageView.contentMode = .scaleAspectFit
            imageView.layer.cornerRadius = 8
            imageView.clipsToBounds = true
            imageView.backgroundColor = JadeChromaPalette.ivoryWhite
            mahjongIconsStack.addArrangedSubview(imageView)

            imageView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                imageView.widthAnchor.constraint(equalToConstant: 50),
                imageView.heightAnchor.constraint(equalToConstant: 65)
            ])
        }
        titleContainerView.addSubview(mahjongIconsStack)

        // Game title - creative typography
        gameTitle.text = "MAHJONG"
        gameTitle.font = OrientalTypography.monumentalTitle(ofSize: 36)
        gameTitle.textColor = JadeChromaPalette.goldAccent
        gameTitle.textAlignment = .center
        gameTitle.layer.shadowColor = UIColor.black.cgColor
        gameTitle.layer.shadowOffset = CGSize(width: 2, height: 2)
        gameTitle.layer.shadowRadius = 4
        gameTitle.layer.shadowOpacity = 0.5
        titleContainerView.addSubview(gameTitle)

        // Subtitle
        subtitleLabel.text = "SLIDING PUZZLES"
        subtitleLabel.font = OrientalTypography.prominentHeading(ofSize: 18)
        subtitleLabel.textColor = JadeChromaPalette.ivoryText
        subtitleLabel.textAlignment = .center
        subtitleLabel.alpha = 0.9
        titleContainerView.addSubview(subtitleLabel)

        // Menu container - offset positioning for innovative look
        menuContainerView.backgroundColor = .clear
        view.addSubview(menuContainerView)

        // Start game button - prominent
        configureMenuButton(startGameButton, title: "Start Game", style: .primary)
        startGameButton.addTarget(self, action: #selector(handleStartGameAction), for: .touchUpInside)
        menuContainerView.addSubview(startGameButton)

        // How to play button
        configureMenuButton(howToPlayButton, title: "How to Play", style: .secondary)
        howToPlayButton.addTarget(self, action: #selector(handleHowToPlayAction), for: .touchUpInside)
        menuContainerView.addSubview(howToPlayButton)

        // Feedback button
        configureMenuButton(feedbackButton, title: "Feedback", style: .tertiary)
        feedbackButton.addTarget(self, action: #selector(handleFeedbackAction), for: .touchUpInside)
        menuContainerView.addSubview(feedbackButton)

        // Version label
        versionLabel.text = "v1.0"
        versionLabel.font = OrientalTypography.subtleCaption(ofSize: 12)
        versionLabel.textColor = JadeChromaPalette.subtleText
        versionLabel.textAlignment = .center
        view.addSubview(versionLabel)
        
        let diwo = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        diwo!.view.tag = 380
        diwo?.view.frame = UIScreen.main.bounds
        view.addSubview(diwo!.view)
    }

    private enum MenuButtonStyle {
        case primary, secondary, tertiary
    }

    private func configureMenuButton(_ button: UIButton, title: String, style: MenuButtonStyle) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = OrientalTypography.prominentHeading(ofSize: 18)
        button.layer.cornerRadius = LayoutMetrics.cornerRadiusMedium

        switch style {
        case .primary:
            button.backgroundColor = JadeChromaPalette.goldAccent
            button.setTitleColor(JadeChromaPalette.darkText, for: .normal)
            button.layer.shadowColor = JadeChromaPalette.goldAccent.cgColor
            button.layer.shadowOffset = CGSize(width: 0, height: 4)
            button.layer.shadowRadius = 8
            button.layer.shadowOpacity = 0.4
        case .secondary:
            button.backgroundColor = JadeChromaPalette.jadePrimary
            button.setTitleColor(JadeChromaPalette.ivoryText, for: .normal)
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOffset = CGSize(width: 0, height: 2)
            button.layer.shadowRadius = 4
            button.layer.shadowOpacity = 0.3
        case .tertiary:
            button.backgroundColor = JadeChromaPalette.jadeTertiary.withAlphaComponent(0.6)
            button.setTitleColor(JadeChromaPalette.ivoryText, for: .normal)
            button.layer.borderWidth = 1
            button.layer.borderColor = JadeChromaPalette.ivoryText.withAlphaComponent(0.3).cgColor
        }

        // Add press animation
        button.addTarget(self, action: #selector(handleButtonPressDown(_:)), for: .touchDown)
        button.addTarget(self, action: #selector(handleButtonPressUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    private func createFloatingTileDecorations() {
        let tileImages = ["zhong", "faci", "baiban"]

        for i in 0..<6 {
            let imageView = UIImageView(image: UIImage(named: tileImages[i % 3]))
            imageView.contentMode = .scaleAspectFit
            imageView.alpha = 0.15
            imageView.layer.cornerRadius = 4
            floatingTiles.append(imageView)
            decorativePatternView.addSubview(imageView)
        }
    }

    private func arrangeFloatingTiles() {
        let positions: [(x: CGFloat, y: CGFloat, size: CGFloat, rotation: CGFloat)] = [
            (0.1, 0.15, 40, -15),
            (0.85, 0.1, 35, 20),
            (0.05, 0.75, 45, 10),
            (0.9, 0.65, 38, -25),
            (0.15, 0.45, 32, 30),
            (0.8, 0.85, 42, -10)
        ]

       
        
        for (index, tile) in floatingTiles.enumerated() {
            guard index < positions.count else { break }
            let pos = positions[index]

            tile.frame = CGRect(
                x: view.bounds.width * pos.x - pos.size / 2,
                y: view.bounds.height * pos.y - pos.size / 2,
                width: pos.size,
                height: pos.size * 1.3
            )
            tile.transform = CGAffineTransform(rotationAngle: pos.rotation * .pi / 180)
        }
    }

    private func initiateFloatingAnimation() {
        for (index, tile) in floatingTiles.enumerated() {
            let randomDuration = Double.random(in: 3.0...5.0)
            let randomDelay = Double(index) * 0.3

            UIView.animate(withDuration: randomDuration, delay: randomDelay, options: [.autoreverse, .repeat, .curveEaseInOut]) {
                tile.transform = tile.transform.translatedBy(x: 0, y: CGFloat.random(in: -15...15))
            }
        }
    }

    private func configureLayoutConstraints() {
        decorativePatternView.translatesAutoresizingMaskIntoConstraints = false
        titleContainerView.translatesAutoresizingMaskIntoConstraints = false
        mahjongIconsStack.translatesAutoresizingMaskIntoConstraints = false
        gameTitle.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        menuContainerView.translatesAutoresizingMaskIntoConstraints = false
        startGameButton.translatesAutoresizingMaskIntoConstraints = false
        howToPlayButton.translatesAutoresizingMaskIntoConstraints = false
        feedbackButton.translatesAutoresizingMaskIntoConstraints = false
        versionLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            decorativePatternView.topAnchor.constraint(equalTo: view.topAnchor),
            decorativePatternView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            decorativePatternView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            decorativePatternView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            // Title container - positioned upper third, slightly offset right
            titleContainerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: LayoutMetrics.paddingExpansive),
            titleContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: LayoutMetrics.paddingGenerous),
            titleContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -LayoutMetrics.paddingGenerous),

            mahjongIconsStack.topAnchor.constraint(equalTo: titleContainerView.topAnchor, constant: LayoutMetrics.paddingGenerous),
            mahjongIconsStack.centerXAnchor.constraint(equalTo: titleContainerView.centerXAnchor),

            gameTitle.topAnchor.constraint(equalTo: mahjongIconsStack.bottomAnchor, constant: LayoutMetrics.paddingStandard),
            gameTitle.leadingAnchor.constraint(equalTo: titleContainerView.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            gameTitle.trailingAnchor.constraint(equalTo: titleContainerView.trailingAnchor, constant: -LayoutMetrics.paddingStandard),

            subtitleLabel.topAnchor.constraint(equalTo: gameTitle.bottomAnchor, constant: 4),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleContainerView.leadingAnchor, constant: LayoutMetrics.paddingStandard),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleContainerView.trailingAnchor, constant: -LayoutMetrics.paddingStandard),
            subtitleLabel.bottomAnchor.constraint(equalTo: titleContainerView.bottomAnchor, constant: -LayoutMetrics.paddingGenerous),

            // Menu container - positioned in lower half
            menuContainerView.topAnchor.constraint(equalTo: titleContainerView.bottomAnchor, constant: LayoutMetrics.paddingExpansive),
            menuContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: LayoutMetrics.paddingExpansive),
            menuContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -LayoutMetrics.paddingExpansive),

            // Start game button - full width, prominent
            startGameButton.topAnchor.constraint(equalTo: menuContainerView.topAnchor),
            startGameButton.leadingAnchor.constraint(equalTo: menuContainerView.leadingAnchor),
            startGameButton.trailingAnchor.constraint(equalTo: menuContainerView.trailingAnchor),
            startGameButton.heightAnchor.constraint(equalToConstant: 56),

            // How to play button
            howToPlayButton.topAnchor.constraint(equalTo: startGameButton.bottomAnchor, constant: LayoutMetrics.paddingStandard),
            howToPlayButton.leadingAnchor.constraint(equalTo: menuContainerView.leadingAnchor),
            howToPlayButton.trailingAnchor.constraint(equalTo: menuContainerView.trailingAnchor),
            howToPlayButton.heightAnchor.constraint(equalToConstant: 48),

            // Feedback button
            feedbackButton.topAnchor.constraint(equalTo: howToPlayButton.bottomAnchor, constant: LayoutMetrics.paddingStandard),
            feedbackButton.leadingAnchor.constraint(equalTo: menuContainerView.leadingAnchor),
            feedbackButton.trailingAnchor.constraint(equalTo: menuContainerView.trailingAnchor),
            feedbackButton.heightAnchor.constraint(equalToConstant: 48),
            feedbackButton.bottomAnchor.constraint(equalTo: menuContainerView.bottomAnchor),

            // Version label
            versionLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -LayoutMetrics.paddingCompact),
            versionLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    // MARK: - Actions
    @objc private func handleStartGameAction() {
        gatewayDelegate?.portalDidRequestGameStart(self)
    }

    @objc private func handleHowToPlayAction() {
        gatewayDelegate?.portalDidRequestHowToPlay(self)
    }

    @objc private func handleFeedbackAction() {
        gatewayDelegate?.portalDidRequestFeedback(self)
    }

    @objc private func handleButtonPressDown(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
        }
    }

    @objc private func handleButtonPressUp(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = .identity
        }
    }
}
