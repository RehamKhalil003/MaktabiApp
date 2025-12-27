//
//  VideoWallViewController.swift
//  Maktabi
//
//  Created by Reham Khalil on 26/12/2025.
//

import UIKit

class VideoWallViewController: UIViewController {
    private let topBar = UIView()
    private let scenesButton = UIButton(type: .system)
    private let refreshButton = UIButton(type: .system)
    private let videoWallHeader = UIView()
    private let videoWallLabel = UILabel()
    private let powerButton = UIButton(type: .system)
    private let dropZone = UIView()
    private let dropZoneBlurView = UIVisualEffectView()
    private let dropZoneDashedBorder = CAShapeLayer()
    private let iconContainer = UIView()
    private let monitorIcon = UIImageView()
    private let instructionLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let sourceCard = UIView()
    private let sourceImageView = UIImageView()
    private let sourceNameLabel = UILabel()
    private let clearButton = UIButton(type: .system)
    private let micIndicatorContainer = UIView()
    private let micIndicatorBlurView = UIVisualEffectView()
    private let micIndicatorIcon = UIImageView()
    private let liveLabel = UILabel()
    private let lightsOverlay = UIView()
    private let volumeMeterContainer = UIView()
    private let volumeMeterBackground = UIView()
    private let volumeMeterProgress = UIView()
    private let volumeMeterLabel = UILabel()
    private let speakerIcon = UIImageView()
    private var volumeMeterWidthConstraint: NSLayoutConstraint?
    private var volumeMeterGradient: CAGradientLayer?
    
    private var scenesMenu: UIView?
    private var scenesDimView: UIView?
    private let micIcon = UIImageView()
    private let blurEffectView = UIVisualEffectView()
    private var isVideoWallOn: Bool = true
    private var currentSource: (name: String, imageName: String)?
    private var currentLightsColor: String = "Green"
    private var currentLightsBrightness: Float = 100
    private var currentAudioVolume: Float = 0
    private var isMicrophoneOn: Bool = false
    private var isPrivacyGlassOn: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNotifications()
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(sceneApplied(_:)),
            name: NSNotification.Name("SceneApplied"),
            object: nil
        )
    }
    
    @objc private func sceneApplied(_ notification: Notification) {
        guard let scene = notification.object as? Scene else { return }
        applySceneToUI(scene)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        setupInteractions()
        setupVisualEffects()
        loadState()
        updateLightsEffect()
        updateAudioEffect()
        updateMicrophoneEffect()
        updatePrivacyGlassEffect()
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        
        setupTopBar()
        setupVideoWallHeader()
        setupDropZone()
    }
    
    private func setupTopBar() {
        view.addSubview(topBar)
        topBar.translatesAutoresizingMaskIntoConstraints = false
        
        if #available(iOS 15.0, *) {
            var scenesConfig = UIButton.Configuration.plain()
            scenesConfig.image = UIImage(systemName: "sparkles")
            scenesConfig.imagePlacement = .leading
            scenesConfig.imagePadding = 8
            scenesConfig.title = "Scenes"
            scenesConfig.attributedTitle = AttributedString("Scenes", attributes: AttributeContainer([.font: UIFont.systemFont(ofSize: 16, weight: .semibold)]))
            scenesConfig.subtitle = "Save/Recall"
            scenesConfig.attributedSubtitle = AttributedString("Save/Recall", attributes: AttributeContainer([.font: UIFont.systemFont(ofSize: 12, weight: .regular)]))
            scenesConfig.baseForegroundColor = .white
            scenesConfig.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 40)
            scenesButton.configuration = scenesConfig
            
            let arrowIcon = UIImageView(image: UIImage(systemName: "chevron.right"))
            arrowIcon.tintColor = .white
            arrowIcon.contentMode = .scaleAspectFit
            arrowIcon.translatesAutoresizingMaskIntoConstraints = false
            scenesButton.addSubview(arrowIcon)
            
            NSLayoutConstraint.activate([
                arrowIcon.trailingAnchor.constraint(equalTo: scenesButton.trailingAnchor, constant: -12),
                arrowIcon.centerYAnchor.constraint(equalTo: scenesButton.centerYAnchor),
                arrowIcon.widthAnchor.constraint(equalToConstant: 16),
                arrowIcon.heightAnchor.constraint(equalToConstant: 16)
            ])
        } else {
            scenesButton.setTitle("Scenes", for: .normal)
            scenesButton.setTitleColor(.white, for: .normal)
            scenesButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
            scenesButton.setImage(UIImage(systemName: "sparkles"), for: .normal)
            scenesButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 8)
            scenesButton.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 40)
            
            let arrowIcon = UIImageView(image: UIImage(systemName: "chevron.right"))
            arrowIcon.tintColor = .white
            arrowIcon.contentMode = .scaleAspectFit
            arrowIcon.translatesAutoresizingMaskIntoConstraints = false
            scenesButton.addSubview(arrowIcon)
        
        NSLayoutConstraint.activate([
                arrowIcon.trailingAnchor.constraint(equalTo: scenesButton.trailingAnchor, constant: -12),
                arrowIcon.centerYAnchor.constraint(equalTo: scenesButton.centerYAnchor),
                arrowIcon.widthAnchor.constraint(equalToConstant: 16),
                arrowIcon.heightAnchor.constraint(equalToConstant: 16)
            ])
        }
        
        scenesButton.backgroundColor = UIColor(white: 0.2, alpha: 1.0)
        scenesButton.layer.cornerRadius = 20
        scenesButton.layer.borderWidth = 2.5
        scenesButton.layer.borderColor = UIColor.white.withAlphaComponent(0.4).cgColor
        scenesButton.layer.shadowColor = UIColor.white.withAlphaComponent(0.3).cgColor
        scenesButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        scenesButton.layer.shadowRadius = 8
        scenesButton.layer.shadowOpacity = 0.6
        
        scenesButton.addTarget(self, action: #selector(scenesButtonTouchDown), for: .touchDown)
        scenesButton.addTarget(self, action: #selector(scenesButtonTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        
        let refreshConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .semibold)
        refreshButton.setImage(UIImage(systemName: "arrow.clockwise", withConfiguration: refreshConfig), for: .normal)
        refreshButton.tintColor = .white
        refreshButton.backgroundColor = UIColor(white: 0.15, alpha: 0.95)
        refreshButton.layer.cornerRadius = 30
        refreshButton.layer.borderWidth = 2
        refreshButton.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
        refreshButton.layer.shadowColor = UIColor.black.cgColor
        refreshButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        refreshButton.layer.shadowRadius = 12
        refreshButton.layer.shadowOpacity = 0.4
        
        topBar.addSubview(scenesButton)
        topBar.addSubview(refreshButton)
        
        scenesButton.translatesAutoresizingMaskIntoConstraints = false
        refreshButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            topBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topBar.heightAnchor.constraint(equalToConstant: 80),
            
            scenesButton.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 16),
            scenesButton.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            scenesButton.widthAnchor.constraint(equalToConstant: 180),
            scenesButton.heightAnchor.constraint(equalToConstant: 60),
            
            refreshButton.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -16),
            refreshButton.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            refreshButton.widthAnchor.constraint(equalToConstant: 60),
            refreshButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    private func setupVideoWallHeader() {
        view.addSubview(videoWallHeader)
        videoWallHeader.translatesAutoresizingMaskIntoConstraints = false
        
        videoWallHeader.backgroundColor = UIColor(white: 0.3, alpha: 0.8)
        videoWallHeader.layer.cornerRadius = 25
        videoWallHeader.layer.shadowColor = UIColor.black.cgColor
        videoWallHeader.layer.shadowOffset = CGSize(width: 0, height: 2)
        videoWallHeader.layer.shadowRadius = 8
        videoWallHeader.layer.shadowOpacity = 0.3
        
        videoWallLabel.text = "Video Wall"
        videoWallLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        videoWallLabel.textColor = .white
        videoWallLabel.textAlignment = .left
        
        powerButton.layer.cornerRadius = 20
        powerButton.layer.borderWidth = 2
        powerButton.layer.shadowColor = UIColor.black.cgColor
        powerButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        powerButton.layer.shadowRadius = 6
        powerButton.layer.shadowOpacity = 0.4
        
        let powerConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        powerButton.setImage(UIImage(systemName: "power", withConfiguration: powerConfig), for: .normal)
        powerButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 8)
        
        let statusLabel = UILabel()
        statusLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        statusLabel.textAlignment = .center
        statusLabel.tag = 9999
        powerButton.addSubview(statusLabel)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        
        videoWallHeader.addSubview(videoWallLabel)
        videoWallHeader.addSubview(powerButton)
        
        videoWallLabel.translatesAutoresizingMaskIntoConstraints = false
        powerButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            videoWallHeader.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 20),
            videoWallHeader.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            videoWallHeader.widthAnchor.constraint(equalToConstant: 240),
            videoWallHeader.heightAnchor.constraint(equalToConstant: 50),
            
            videoWallLabel.leadingAnchor.constraint(equalTo: videoWallHeader.leadingAnchor, constant: 16),
            videoWallLabel.centerYAnchor.constraint(equalTo: videoWallHeader.centerYAnchor),
            
            powerButton.trailingAnchor.constraint(equalTo: videoWallHeader.trailingAnchor, constant: -12),
            powerButton.centerYAnchor.constraint(equalTo: videoWallHeader.centerYAnchor),
            powerButton.widthAnchor.constraint(equalToConstant: 100),
            powerButton.heightAnchor.constraint(equalToConstant: 40),
            
            statusLabel.leadingAnchor.constraint(equalTo: powerButton.leadingAnchor, constant: 8),
            statusLabel.trailingAnchor.constraint(equalTo: powerButton.trailingAnchor, constant: -8),
            statusLabel.centerYAnchor.constraint(equalTo: powerButton.centerYAnchor)
        ])
    }
    
    private func setupDropZone() {
        view.addSubview(dropZone)
        dropZone.translatesAutoresizingMaskIntoConstraints = false
        dropZone.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        dropZone.layer.cornerRadius = 24
        dropZone.layer.masksToBounds = false
        
        let blurEffect = UIBlurEffect(style: .dark)
        dropZoneBlurView.effect = blurEffect
        dropZoneBlurView.layer.cornerRadius = 24
        dropZoneBlurView.clipsToBounds = true
        dropZone.insertSubview(dropZoneBlurView, at: 0)
        dropZoneBlurView.translatesAutoresizingMaskIntoConstraints = false
        
        dropZoneDashedBorder.strokeColor = UIColor.white.withAlphaComponent(0.4).cgColor
        dropZoneDashedBorder.lineDashPattern = [8, 4]
        dropZoneDashedBorder.lineWidth = 2
        dropZoneDashedBorder.fillColor = nil
        dropZone.layer.addSublayer(dropZoneDashedBorder)
        
        iconContainer.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        iconContainer.layer.cornerRadius = 30
        dropZone.addSubview(iconContainer)
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let monitorConfig = UIImage.SymbolConfiguration(pointSize: 30, weight: .medium)
        monitorIcon.image = UIImage(systemName: "display", withConfiguration: monitorConfig)
        monitorIcon.tintColor = .white
        monitorIcon.contentMode = .scaleAspectFit
        iconContainer.addSubview(monitorIcon)
        monitorIcon.translatesAutoresizingMaskIntoConstraints = false
        
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.1
        pulseAnimation.duration = 1.5
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        iconContainer.layer.add(pulseAnimation, forKey: "pulse")
        
        instructionLabel.text = "Drop Source Here"
        instructionLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        instructionLabel.textColor = .white
        instructionLabel.textAlignment = .center
        dropZone.addSubview(instructionLabel)
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        subtitleLabel.text = "or tap a source below to display"
        subtitleLabel.font = .systemFont(ofSize: 14, weight: .regular)
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        subtitleLabel.textAlignment = .center
        dropZone.addSubview(subtitleLabel)
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        sourceCard.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        sourceCard.layer.cornerRadius = 20
        sourceCard.isHidden = true
        dropZone.addSubview(sourceCard)
        sourceCard.translatesAutoresizingMaskIntoConstraints = false
        
        sourceImageView.contentMode = .scaleAspectFit
        sourceCard.addSubview(sourceImageView)
        sourceImageView.translatesAutoresizingMaskIntoConstraints = false
        
        sourceNameLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        sourceNameLabel.textColor = .white
        sourceNameLabel.textAlignment = .center
        sourceCard.addSubview(sourceNameLabel)
        sourceNameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let clearConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        clearButton.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: clearConfig), for: .normal)
        clearButton.tintColor = .white
        clearButton.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        clearButton.layer.cornerRadius = 20
        clearButton.addTarget(self, action: #selector(clearSource), for: .touchUpInside)
        sourceCard.addSubview(clearButton)
        clearButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            dropZone.topAnchor.constraint(equalTo: videoWallHeader.bottomAnchor, constant: 20),
            dropZone.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            dropZone.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            dropZone.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -24),
            
            dropZoneBlurView.topAnchor.constraint(equalTo: dropZone.topAnchor),
            dropZoneBlurView.leadingAnchor.constraint(equalTo: dropZone.leadingAnchor),
            dropZoneBlurView.trailingAnchor.constraint(equalTo: dropZone.trailingAnchor),
            dropZoneBlurView.bottomAnchor.constraint(equalTo: dropZone.bottomAnchor),
            
            iconContainer.centerXAnchor.constraint(equalTo: dropZone.centerXAnchor),
            iconContainer.centerYAnchor.constraint(equalTo: dropZone.centerYAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 60),
            iconContainer.heightAnchor.constraint(equalToConstant: 60),
            
            monitorIcon.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            monitorIcon.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            monitorIcon.widthAnchor.constraint(equalToConstant: 30),
            monitorIcon.heightAnchor.constraint(equalToConstant: 30),
            
            instructionLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: 20),
            instructionLabel.centerXAnchor.constraint(equalTo: dropZone.centerXAnchor),
            instructionLabel.leadingAnchor.constraint(greaterThanOrEqualTo: dropZone.leadingAnchor, constant: 40),
            instructionLabel.trailingAnchor.constraint(lessThanOrEqualTo: dropZone.trailingAnchor, constant: -40),
            
            subtitleLabel.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: 8),
            subtitleLabel.centerXAnchor.constraint(equalTo: dropZone.centerXAnchor),
            subtitleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: dropZone.leadingAnchor, constant: 40),
            subtitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: dropZone.trailingAnchor, constant: -40),
            
            sourceCard.centerXAnchor.constraint(equalTo: dropZone.centerXAnchor),
            sourceCard.centerYAnchor.constraint(equalTo: dropZone.centerYAnchor),
            sourceCard.widthAnchor.constraint(equalToConstant: 200),
            sourceCard.heightAnchor.constraint(equalToConstant: 200),
            
            sourceImageView.centerXAnchor.constraint(equalTo: sourceCard.centerXAnchor),
            sourceImageView.centerYAnchor.constraint(equalTo: sourceCard.centerYAnchor, constant: -20),
            sourceImageView.widthAnchor.constraint(equalToConstant: 60),
            sourceImageView.heightAnchor.constraint(equalToConstant: 60),
            
            sourceNameLabel.topAnchor.constraint(equalTo: sourceImageView.bottomAnchor, constant: 16),
            sourceNameLabel.centerXAnchor.constraint(equalTo: sourceCard.centerXAnchor),
            sourceNameLabel.leadingAnchor.constraint(greaterThanOrEqualTo: sourceCard.leadingAnchor, constant: 16),
            sourceNameLabel.trailingAnchor.constraint(lessThanOrEqualTo: sourceCard.trailingAnchor, constant: -16),
            
            clearButton.topAnchor.constraint(equalTo: sourceCard.topAnchor, constant: 12),
            clearButton.trailingAnchor.constraint(equalTo: sourceCard.trailingAnchor, constant: -12),
            clearButton.widthAnchor.constraint(equalToConstant: 40),
            clearButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    private func setupVisualEffects() {
        lightsOverlay.frame = dropZone.bounds
        lightsOverlay.backgroundColor = .clear
        lightsOverlay.isUserInteractionEnabled = false
        dropZone.insertSubview(lightsOverlay, at: 0)
        lightsOverlay.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            lightsOverlay.topAnchor.constraint(equalTo: dropZone.topAnchor),
            lightsOverlay.leadingAnchor.constraint(equalTo: dropZone.leadingAnchor),
            lightsOverlay.trailingAnchor.constraint(equalTo: dropZone.trailingAnchor),
            lightsOverlay.bottomAnchor.constraint(equalTo: dropZone.bottomAnchor)
        ])
        
        setupVolumeMeter()
        
        setupMicrophoneIndicator()
        
        blurEffectView.effect = nil
        blurEffectView.isUserInteractionEnabled = false
        dropZone.addSubview(blurEffectView)
        blurEffectView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            blurEffectView.topAnchor.constraint(equalTo: dropZone.topAnchor),
            blurEffectView.leadingAnchor.constraint(equalTo: dropZone.leadingAnchor),
            blurEffectView.trailingAnchor.constraint(equalTo: dropZone.trailingAnchor),
            blurEffectView.bottomAnchor.constraint(equalTo: dropZone.bottomAnchor)
        ])
    }
    
    private func setupVolumeMeter() {
        volumeMeterContainer.isUserInteractionEnabled = false
        view.addSubview(volumeMeterContainer)
        volumeMeterContainer.translatesAutoresizingMaskIntoConstraints = false
        
        volumeMeterContainer.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        volumeMeterContainer.layer.cornerRadius = 20
        volumeMeterContainer.layer.borderWidth = 1
        volumeMeterContainer.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        
        let blur = UIBlurEffect(style: .dark)
        let blurView = UIVisualEffectView(effect: blur)
        blurView.layer.cornerRadius = 20
        blurView.clipsToBounds = true
        volumeMeterContainer.insertSubview(blurView, at: 0)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        speakerIcon.image = UIImage(systemName: "speaker.wave.3.fill", withConfiguration: iconConfig)
        speakerIcon.tintColor = .white
        speakerIcon.contentMode = .scaleAspectFit
        
        volumeMeterLabel.text = "0%"
        volumeMeterLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        volumeMeterLabel.textColor = .white
        volumeMeterLabel.textAlignment = .center
        
        volumeMeterBackground.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        volumeMeterBackground.layer.cornerRadius = 8
        
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0).cgColor,
            UIColor(red: 0.0, green: 0.8, blue: 0.0, alpha: 1.0).cgColor
        ]
        gradient.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1.0, y: 0.5)
        gradient.cornerRadius = 8
        volumeMeterProgress.layer.insertSublayer(gradient, at: 0)
        volumeMeterGradient = gradient
        
        volumeMeterProgress.layer.cornerRadius = 8
        volumeMeterProgress.layer.masksToBounds = true
        
        volumeMeterContainer.addSubview(speakerIcon)
        volumeMeterContainer.addSubview(volumeMeterLabel)
        volumeMeterContainer.addSubview(volumeMeterBackground)
        volumeMeterContainer.addSubview(volumeMeterProgress)
        
        speakerIcon.translatesAutoresizingMaskIntoConstraints = false
        volumeMeterLabel.translatesAutoresizingMaskIntoConstraints = false
        volumeMeterBackground.translatesAutoresizingMaskIntoConstraints = false
        volumeMeterProgress.translatesAutoresizingMaskIntoConstraints = false
        
        let widthConstraint = volumeMeterProgress.widthAnchor.constraint(equalToConstant: 0)
        volumeMeterWidthConstraint = widthConstraint
        
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: volumeMeterContainer.topAnchor),
            blurView.leadingAnchor.constraint(equalTo: volumeMeterContainer.leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: volumeMeterContainer.trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: volumeMeterContainer.bottomAnchor),
            
            volumeMeterContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            volumeMeterContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            volumeMeterContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -24),
            volumeMeterContainer.heightAnchor.constraint(equalToConstant: 60),
            
            speakerIcon.leadingAnchor.constraint(equalTo: volumeMeterContainer.leadingAnchor, constant: 16),
            speakerIcon.centerYAnchor.constraint(equalTo: volumeMeterContainer.centerYAnchor),
            speakerIcon.widthAnchor.constraint(equalToConstant: 24),
            speakerIcon.heightAnchor.constraint(equalToConstant: 24),
            
            volumeMeterLabel.leadingAnchor.constraint(equalTo: speakerIcon.trailingAnchor, constant: 12),
            volumeMeterLabel.centerYAnchor.constraint(equalTo: volumeMeterContainer.centerYAnchor),
            volumeMeterLabel.widthAnchor.constraint(equalToConstant: 50),
            
            volumeMeterBackground.leadingAnchor.constraint(equalTo: volumeMeterLabel.trailingAnchor, constant: 16),
            volumeMeterBackground.trailingAnchor.constraint(equalTo: volumeMeterContainer.trailingAnchor, constant: -16),
            volumeMeterBackground.centerYAnchor.constraint(equalTo: volumeMeterContainer.centerYAnchor),
            volumeMeterBackground.heightAnchor.constraint(equalToConstant: 12),
            
            volumeMeterProgress.leadingAnchor.constraint(equalTo: volumeMeterBackground.leadingAnchor),
            volumeMeterProgress.topAnchor.constraint(equalTo: volumeMeterBackground.topAnchor),
            volumeMeterProgress.bottomAnchor.constraint(equalTo: volumeMeterBackground.bottomAnchor),
            widthConstraint
        ])
        
        updateVolumeMeter(volume: currentAudioVolume)
    }
    
    private func setupMicrophoneIndicator() {
        view.addSubview(micIndicatorContainer)
        micIndicatorContainer.translatesAutoresizingMaskIntoConstraints = false
        
        micIndicatorContainer.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        micIndicatorContainer.layer.cornerRadius = 25
        
        let blur = UIBlurEffect(style: .dark)
        micIndicatorBlurView.effect = blur
        micIndicatorBlurView.layer.cornerRadius = 25
        micIndicatorBlurView.clipsToBounds = true
        micIndicatorContainer.insertSubview(micIndicatorBlurView, at: 0)
        micIndicatorBlurView.translatesAutoresizingMaskIntoConstraints = false
        
        let micConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        micIndicatorIcon.image = UIImage(systemName: "mic.fill", withConfiguration: micConfig)
        micIndicatorIcon.tintColor = .white
        micIndicatorIcon.contentMode = .scaleAspectFit
        
        liveLabel.text = "LIVE"
        liveLabel.font = .systemFont(ofSize: 12, weight: .bold)
        liveLabel.textColor = UIColor(red: 1, green: 0.3, blue: 0.3, alpha: 1)
        
        micIndicatorContainer.addSubview(micIndicatorIcon)
        micIndicatorContainer.addSubview(liveLabel)
        
        micIndicatorIcon.translatesAutoresizingMaskIntoConstraints = false
        liveLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            micIndicatorBlurView.topAnchor.constraint(equalTo: micIndicatorContainer.topAnchor),
            micIndicatorBlurView.leadingAnchor.constraint(equalTo: micIndicatorContainer.leadingAnchor),
            micIndicatorBlurView.trailingAnchor.constraint(equalTo: micIndicatorContainer.trailingAnchor),
            micIndicatorBlurView.bottomAnchor.constraint(equalTo: micIndicatorContainer.bottomAnchor),
            
            micIndicatorContainer.topAnchor.constraint(equalTo: dropZone.topAnchor, constant: 20),
            micIndicatorContainer.trailingAnchor.constraint(equalTo: dropZone.trailingAnchor, constant: -20),
            micIndicatorContainer.widthAnchor.constraint(equalToConstant: 100),
            micIndicatorContainer.heightAnchor.constraint(equalToConstant: 50),
            
            micIndicatorIcon.leadingAnchor.constraint(equalTo: micIndicatorContainer.leadingAnchor, constant: 12),
            micIndicatorIcon.centerYAnchor.constraint(equalTo: micIndicatorContainer.centerYAnchor),
            micIndicatorIcon.widthAnchor.constraint(equalToConstant: 20),
            micIndicatorIcon.heightAnchor.constraint(equalToConstant: 20),
            
            liveLabel.leadingAnchor.constraint(equalTo: micIndicatorIcon.trailingAnchor, constant: 8),
            liveLabel.centerYAnchor.constraint(equalTo: micIndicatorContainer.centerYAnchor),
            liveLabel.trailingAnchor.constraint(lessThanOrEqualTo: micIndicatorContainer.trailingAnchor, constant: -12)
        ])
        
        micIndicatorContainer.isUserInteractionEnabled = true
        micIndicatorContainer.isHidden = true
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(micIndicatorTapped))
        micIndicatorContainer.addGestureRecognizer(tapGesture)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        if let gradient = volumeMeterGradient {
            gradient.frame = volumeMeterProgress.bounds
        }
        
        let borderInset: CGFloat = 1.0
        let borderRect = dropZone.bounds.insetBy(dx: borderInset, dy: borderInset)
        dropZoneDashedBorder.path = UIBezierPath(roundedRect: borderRect, cornerRadius: 24 - borderInset).cgPath
    }
    
    private func updateLightsEffect() {
        guard isVideoWallOn else {
            lightsOverlay.backgroundColor = .clear
            return
        }
        
        let color: UIColor
        switch currentLightsColor {
        case "Yellow":
            color = .yellow
        case "Red":
            color = .red
        case "Blue":
            color = .blue
        case "Green":
            color = .green
        default:
            color = .green
        }
        
        let alpha = CGFloat(currentLightsBrightness / 100.0) * 0.3
        
        UIView.animate(withDuration: 0.3) {
            self.lightsOverlay.backgroundColor = color.withAlphaComponent(alpha)
        }
    }
    
    private func updateAudioEffect() {
        guard isVideoWallOn else {
            volumeMeterContainer.isHidden = true
            return
        }
        
        if currentAudioVolume > 0 {
            volumeMeterContainer.isHidden = false
            volumeMeterContainer.alpha = 1.0
            updateVolumeMeter(volume: currentAudioVolume)
        } else {
            volumeMeterContainer.isHidden = false
            volumeMeterContainer.alpha = 1.0
            updateVolumeMeter(volume: 0)
        }
    }
    
    private func updateVolumeMeter(volume: Float) {
        let percentage = CGFloat(volume / 100.0)
        
        updateSpeakerIcon(volume: volume)
        
        view.layoutIfNeeded()
        
        let backgroundWidth = volumeMeterBackground.bounds.width
        let progressWidth = backgroundWidth > 0 ? backgroundWidth * percentage : 0
        
        UIView.animate(withDuration: 0.2, delay: 0, options: .curveEaseOut, animations: {
            self.volumeMeterWidthConstraint?.constant = progressWidth
            self.volumeMeterLabel.text = "\(Int(volume))%"
            self.view.layoutIfNeeded()
        }) { _ in
            self.volumeMeterGradient?.frame = self.volumeMeterProgress.bounds
        }
    }
    
    private func updateSpeakerIcon(volume: Float) {
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        let iconName: String
        
        if volume == 0 {
            iconName = "speaker.slash.fill"
        } else if volume < 33 {
            iconName = "speaker.wave.1.fill"
        } else if volume < 67 {
            iconName = "speaker.wave.2.fill"
        } else {
            iconName = "speaker.wave.3.fill"
        }
        
        UIView.animate(withDuration: 0.15, animations: {
            self.speakerIcon.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
            self.speakerIcon.alpha = 0.7
        }) { _ in
            self.speakerIcon.image = UIImage(systemName: iconName, withConfiguration: iconConfig)
            
            UIView.animate(withDuration: 0.15, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5, options: [], animations: {
                self.speakerIcon.transform = .identity
                self.speakerIcon.alpha = 1.0
            })
        }
    }
    
    private func updateMicrophoneEffect() {
        guard isVideoWallOn else {
            micIndicatorContainer.isHidden = true
            stopMicPulseAnimation()
            return
        }
        
        micIndicatorContainer.isHidden = false
        micIndicatorContainer.alpha = 1.0
        
        if isMicrophoneOn {
            let micConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
            micIndicatorIcon.image = UIImage(systemName: "mic.fill", withConfiguration: micConfig)
            micIndicatorIcon.tintColor = .white
            micIndicatorIcon.alpha = 1.0
            liveLabel.text = "LIVE"
            liveLabel.textColor = UIColor(red: 1, green: 0.3, blue: 0.3, alpha: 1)
            liveLabel.alpha = 1.0
            liveLabel.isHidden = false
            startMicPulseAnimation()
        } else {
            let micConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
            micIndicatorIcon.image = UIImage(systemName: "mic.slash.fill", withConfiguration: micConfig)
            micIndicatorIcon.tintColor = .white
            micIndicatorIcon.alpha = 1.0
            liveLabel.text = "MUTED"
            liveLabel.textColor = .white
            liveLabel.alpha = 1.0
            liveLabel.isHidden = false
            stopMicPulseAnimation()
        }
    }
    
    private func startMicPulseAnimation() {
        stopMicPulseAnimation()
        
        let pulseAnimation = CABasicAnimation(keyPath: "opacity")
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 0.6
        pulseAnimation.duration = 1.0
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        micIndicatorIcon.layer.add(pulseAnimation, forKey: "micPulse")
        
        let scaleAnimation = CABasicAnimation(keyPath: "transform.scale")
        scaleAnimation.fromValue = 1.0
        scaleAnimation.toValue = 1.2
        scaleAnimation.duration = 1.0
        scaleAnimation.autoreverses = true
        scaleAnimation.repeatCount = .infinity
        scaleAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        micIndicatorIcon.layer.add(scaleAnimation, forKey: "micScale")
    }
    
    private func stopMicPulseAnimation() {
        micIndicatorIcon.layer.removeAnimation(forKey: "micPulse")
        micIndicatorIcon.layer.removeAnimation(forKey: "micScale")
        micIndicatorIcon.layer.transform = CATransform3DIdentity
        micIndicatorIcon.alpha = 1.0
    }
    
    private func updatePrivacyGlassEffect() {
        guard isVideoWallOn else {
            blurEffectView.effect = nil
            return
        }
        
        if isPrivacyGlassOn {
            let blurEffect = UIBlurEffect(style: .light)
            UIView.animate(withDuration: 0.5) {
                self.blurEffectView.effect = blurEffect
            }
        } else {
            UIView.animate(withDuration: 0.5) {
                self.blurEffectView.effect = nil
            }
        }
    }
    
    private func setupInteractions() {
        powerButton.removeTarget(nil, action: nil, for: .allEvents)
        powerButton.addTarget(self, action: #selector(powerButtonTapped), for: .touchUpInside)
        
        refreshButton.removeTarget(nil, action: nil, for: .allEvents)
        refreshButton.addTarget(self, action: #selector(refreshButtonTapped), for: .touchUpInside)
        
        scenesButton.removeTarget(nil, action: nil, for: .allEvents)
        scenesButton.addTarget(self, action: #selector(scenesButtonTouchDown), for: .touchDown)
        scenesButton.addTarget(self, action: #selector(scenesButtonTouchUp), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        scenesButton.addTarget(self, action: #selector(scenesButtonTapped), for: .touchUpInside)
        
        
        dropZone.interactions.forEach { dropZone.removeInteraction($0) }
        let dropInteraction = UIDropInteraction(delegate: self)
        dropZone.addInteraction(dropInteraction)
    }
    
    @objc private func powerButtonTapped() {
        isVideoWallOn.toggle()
        updateVideoWallState()
        
        if !isVideoWallOn {
            NotificationCenter.default.post(
                name: NSNotification.Name("VideoWallTurnedOff"),
                object: nil
            )
        } else {
            NotificationCenter.default.post(
                name: NSNotification.Name("VideoWallTurnedOn"),
                object: nil
            )
        }
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        UIView.animate(withDuration: 0.2, animations: {
            self.powerButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.powerButton.transform = .identity
            }
        }
    }
    
    private func updateVideoWallState() {
        if let statusLabel = powerButton.subviews.first(where: { $0.tag == 9999 }) as? UILabel {
        if isVideoWallOn {
            powerButton.backgroundColor = .systemGreen
            powerButton.tintColor = .white
            powerButton.layer.borderColor = UIColor(red: 0.0, green: 0.8, blue: 0.0, alpha: 1.0).cgColor
            powerButton.layer.shadowColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 0.6).cgColor
            
            if let statusLabel = powerButton.subviews.first(where: { $0.tag == 9999 }) as? UILabel {
//                statusLabel.text = "ON"
                statusLabel.textColor = .white
            }
            
            dropZone.alpha = 1.0
            
            if currentSource == nil {
                instructionLabel.text = "Drop Source Here"
                instructionLabel.isHidden = false
                subtitleLabel.text = "or tap a source below to display"
                subtitleLabel.isHidden = false
                iconContainer.isHidden = false
                sourceCard.isHidden = true
            } else {
                instructionLabel.isHidden = true
                subtitleLabel.isHidden = true
                iconContainer.isHidden = true
                sourceCard.isHidden = false
            }
            
            updateLightsEffect()
            updateAudioEffect()
            updateMicrophoneEffect()
            updatePrivacyGlassEffect()
        } else {
            powerButton.backgroundColor = UIColor(red: 1.0, green: 0.23, blue: 0.19, alpha: 1.0)
            powerButton.tintColor = .white
            powerButton.layer.borderColor = UIColor(red: 0.8, green: 0.2, blue: 0.15, alpha: 1.0).cgColor
            powerButton.layer.shadowColor = UIColor(red: 1.0, green: 0.23, blue: 0.19, alpha: 0.6).cgColor
            
            if let statusLabel = powerButton.subviews.first(where: { $0.tag == 9999 }) as? UILabel {
//                statusLabel.text = "OFF"
                statusLabel.textColor = .white
            }
            
            dropZone.alpha = 0.5
            showOffMessage()
            
            lightsOverlay.backgroundColor = .clear
            volumeMeterContainer.isHidden = true
            micIndicatorContainer.isHidden = true
            stopMicPulseAnimation()
            blurEffectView.effect = nil
        }
        }
        saveState()
    }
    
    private func showOffMessage() {
        instructionLabel.text = "Video Wall is Off"
        instructionLabel.isHidden = false
        subtitleLabel.isHidden = true
        iconContainer.isHidden = false
        sourceCard.isHidden = true
    }
    
    @objc private func refreshButtonTapped() {
        HapticManager.shared.medium()
        SoundManager.shared.play(.tap)
        
        var currentMicState = "OFF"
        if let sidebarVC = parent?.children.first(where: { $0 is SidebarViewController }) as? SidebarViewController {
            currentMicState = sidebarVC.getMicrophoneState() ? "ON" : "OFF"
        } else {
            currentMicState = isMicrophoneOn ? "ON" : "OFF"
        }
        
        let alert = UIAlertController(
            title: "Reset All Settings",
            message: "This will reset all controls to their default values:\n\n• Lights: 100% - Green\n• Audio: 0%\n• Microphone: \(currentMicState) (will reset to OFF)\n• Privacy Glass: OFF\n• Video Wall: ON\n• All sources cleared",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
            HapticManager.shared.light()
        })
        
        alert.addAction(UIAlertAction(title: "Reset All", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            
            HapticManager.shared.success()
            SoundManager.shared.play(.success)
            
            self.resetAllSettings()
        })
        
        present(alert, animated: true)
    }
    
    private func resetAllSettings() {
        isVideoWallOn = true
        currentSource = nil
        isMicrophoneOn = false
        isPrivacyGlassOn = false
        currentLightsBrightness = 100
        currentLightsColor = "Green"
        currentAudioVolume = 0
        
        updateVideoWallState()
        clearSource()
        
        if let sidebarVC = parent?.children.first(where: { $0 is SidebarViewController }) as? SidebarViewController {
            sidebarVC.setLightsState(brightness: 100, color: "Green")
            sidebarVC.setAudioState(volume: 0, source: "No Active Window")
            sidebarVC.setMicrophoneState(false)
            sidebarVC.setPrivacyGlassState(false)
        }
        
        updateMicrophoneEffect()
        updatePrivacyGlassEffect()
        updateLightsEffect()
        updateAudioEffect()
        
        UIView.animate(withDuration: 0.6, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, options: .curveEaseOut, animations: {
            self.refreshButton.transform = CGAffineTransform(rotationAngle: .pi * 2)
            self.refreshButton.transform = self.refreshButton.transform.scaledBy(x: 1.2, y: 1.2)
        }) { _ in
            UIView.animate(withDuration: 0.3) {
                self.refreshButton.transform = .identity
            }
        }
    }
    
    @objc private func scenesButtonTouchDown() {
        UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseOut, animations: {
            self.scenesButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.scenesButton.backgroundColor = UIColor(white: 0.25, alpha: 1.0)
            self.scenesButton.layer.borderColor = UIColor.white.withAlphaComponent(0.6).cgColor
            self.scenesButton.layer.shadowOpacity = 0.8
        })
    }
    
    @objc private func scenesButtonTouchUp() {
        UIView.animate(withDuration: 0.2, delay: 0, options: .curveEaseOut, animations: {
            self.scenesButton.transform = .identity
            self.scenesButton.backgroundColor = UIColor(white: 0.2, alpha: 1.0)
            self.scenesButton.layer.borderColor = UIColor.white.withAlphaComponent(0.4).cgColor
            self.scenesButton.layer.shadowOpacity = 0.6
        })
    }
    
    @objc private func scenesButtonTapped() {
        if scenesMenu != nil {
            dismissScenesMenu()
            return
        }
        
        showScenesMenu()
    }
    
    private func showScenesMenu() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        let menu = createGlassmorphismMenu()
        menu.tag = 9999
        scenesMenu = menu
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        
        let saveButton = createMenuItem(title: "💾 Save Current Scene", isSelected: false)
        saveButton.tag = -2
        saveButton.addTarget(self, action: #selector(saveCurrentSceneTapped), for: .touchUpInside)
        setupMenuItem(saveButton)
        stackView.addArrangedSubview(saveButton)
        
        let savedScenes = SceneManager.shared.getSavedScenes()
        
        if savedScenes.isEmpty {
            let emptyLabel = UILabel()
            emptyLabel.text = "No saved scenes"
            emptyLabel.textColor = UIColor.white.withAlphaComponent(0.5)
            emptyLabel.font = .systemFont(ofSize: 14, weight: .regular)
            emptyLabel.textAlignment = .center
            emptyLabel.heightAnchor.constraint(equalToConstant: 44).isActive = true
            stackView.addArrangedSubview(emptyLabel)
        } else {
            for scene in savedScenes {
                let button = createMenuItem(title: "▶️ \(scene.name)", isSelected: false)
                button.tag = savedScenes.firstIndex(where: { $0.id == scene.id }) ?? -1
                button.accessibilityIdentifier = scene.id
                button.addTarget(self, action: #selector(recallSceneTapped(_:)), for: .touchUpInside)
                setupMenuItem(button)
                stackView.addArrangedSubview(button)
            }
            
            let manageButton = createMenuItem(title: "🗑️ Manage Scenes", isSelected: false)
            manageButton.tag = -3
            manageButton.addTarget(self, action: #selector(manageScenesTapped), for: .touchUpInside)
            setupMenuItem(manageButton)
            stackView.addArrangedSubview(manageButton)
        }
        
        let cancelButton = createMenuItem(title: "Cancel", isSelected: false)
        cancelButton.tag = -1
        cancelButton.addTarget(self, action: #selector(cancelScenesMenu), for: .touchUpInside)
        setupMenuItem(cancelButton)
        stackView.addArrangedSubview(cancelButton)
        
        menu.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: menu.topAnchor, constant: 8),
            stackView.leadingAnchor.constraint(equalTo: menu.leadingAnchor, constant: 0),
            stackView.trailingAnchor.constraint(equalTo: menu.trailingAnchor, constant: 0),
            stackView.bottomAnchor.constraint(equalTo: menu.bottomAnchor, constant: -8)
        ])
        
        view.addSubview(menu)
        menu.translatesAutoresizingMaskIntoConstraints = false
        
        let buttonFrame = view.convert(scenesButton.bounds, from: scenesButton)
        let itemCount = savedScenes.isEmpty ? 3 : savedScenes.count + 3
        
        NSLayoutConstraint.activate([
            menu.widthAnchor.constraint(equalToConstant: 280),
            menu.topAnchor.constraint(equalTo: view.topAnchor, constant: buttonFrame.maxY + 8),
            menu.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: buttonFrame.minX),
            menu.heightAnchor.constraint(equalToConstant: CGFloat(itemCount) * 44 + 16)
        ])
        
        addScenesDimView()
        
        menu.alpha = 0
        menu.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            .concatenating(CGAffineTransform(translationX: 0, y: -20))
        
        UIView.animate(
            withDuration: 0.4,
            delay: 0,
            usingSpringWithDamping: 0.75,
            initialSpringVelocity: 0.5,
            options: [.curveEaseOut, .allowUserInteraction]
        ) {
            menu.alpha = 1
            menu.transform = .identity
            self.scenesDimView?.alpha = 1
        }
        
        animateMenuItems(stackView)
    }
    
    private func createGlassmorphismMenu() -> UIView {
        let menu = UIView()
        menu.backgroundColor = UIColor(white: 0.2, alpha: 1.0)
        menu.layer.cornerRadius = 12
        menu.layer.borderWidth = 1
        menu.layer.borderColor = UIColor(white: 0.3, alpha: 1.0).cgColor
        menu.layer.shadowColor = UIColor.black.cgColor
        menu.layer.shadowOffset = CGSize(width: 0, height: 4)
        menu.layer.shadowRadius = 12
        menu.layer.shadowOpacity = 0.5
        menu.clipsToBounds = false
        
        return menu
    }
    
    private func createMenuItem(title: String, isSelected: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        button.contentHorizontalAlignment = .left
        if #available(iOS 15.0, *) {
            var config = UIButton.Configuration.plain()
            config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16)
            button.configuration = config
        } else {
            button.contentEdgeInsets = UIEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)
        }
        button.backgroundColor = .clear
        button.layer.cornerRadius = 10
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true
        
        return button
    }
    
    private func setupMenuItem(_ button: UIButton) {
        button.addTarget(self, action: #selector(sceneMenuItemTouchDown(_:)), for: .touchDown)
        button.addTarget(self, action: #selector(sceneMenuItemTouchUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }
    
    @objc private func sceneMenuItemTouchDown(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseOut) {
            sender.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
            sender.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        }
    }
    
    @objc private func sceneMenuItemTouchUp(_ sender: UIButton) {
        UIView.animate(withDuration: 0.15, delay: 0, options: .curveEaseOut) {
            sender.transform = .identity
            sender.backgroundColor = .clear
        }
    }
    
    private func animateMenuItems(_ stackView: UIStackView) {
        let items = stackView.arrangedSubviews
        
        for (index, item) in items.enumerated() {
            item.alpha = 0
            item.transform = CGAffineTransform(translationX: -20, y: 0)
            
            let delay = Double(index) * 0.05
            
            UIView.animate(
                withDuration: 0.3,
                delay: delay,
                usingSpringWithDamping: 0.8,
                initialSpringVelocity: 0.3,
                options: .curveEaseOut
            ) {
                item.alpha = 1
                item.transform = .identity
            }
        }
    }
    
    @objc private func saveCurrentSceneTapped() {
        dismissScenesMenu()
        
        let alert = UIAlertController(title: "Save Scene", message: "Enter a name for this scene", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "e.g., Morning Meeting"
        }
        
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let self = self,
                  let name = alert.textFields?.first?.text, !name.isEmpty else { return }
            
            let currentState = self.getCurrentState()
            SceneManager.shared.saveCurrentScene(name: name, state: currentState)
            
            self.showSuccessMessage("Scene '\(name)' saved!")
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    @objc private func recallSceneTapped(_ sender: UIButton) {
        guard let sceneId = sender.accessibilityIdentifier else { return }
        let savedScenes = SceneManager.shared.getSavedScenes()
        guard let scene = savedScenes.first(where: { $0.id == sceneId }) else { return }
        
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.08
        pulseAnimation.duration = 0.15
        pulseAnimation.autoreverses = true
        sender.layer.add(pulseAnimation, forKey: "pulse")
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        StateManager.shared.applyScene(scene)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.dismissScenesMenu()
        }
    }
    
    @objc private func manageScenesTapped() {
        dismissScenesMenu()
        
        let savedScenes = SceneManager.shared.getSavedScenes()
        let alert = UIAlertController(title: "Manage Scenes", message: "Select a scene to delete", preferredStyle: .actionSheet)
        
        for scene in savedScenes {
            alert.addAction(UIAlertAction(title: "🗑️ \(scene.name)", style: .destructive) { _ in
                SceneManager.shared.deleteScene(id: scene.id)
                self.showSuccessMessage("Scene '\(scene.name)' deleted")
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let popover = alert.popoverPresentationController {
            popover.sourceView = scenesButton
            popover.sourceRect = scenesButton.bounds
        }
        
        present(alert, animated: true)
    }
    
    private func getCurrentState() -> AppState {
        var state = AppState()
        
        if let sidebarVC = parent?.children.first(where: { $0 is SidebarViewController }) as? SidebarViewController {
            let lightsState = sidebarVC.getLightsState()
            let audioState = sidebarVC.getAudioState()
            let micState = sidebarVC.getMicrophoneState()
            let privacyState = sidebarVC.getPrivacyGlassState()
            
            state.lightsOn = lightsState.brightness > 0
            state.lightColor = lightsState.color
            state.lightBrightness = lightsState.brightness
            state.audioVolume = audioState.volume
            state.audioSource = audioState.source
            state.microphoneOn = micState
            state.privacyGlassOn = privacyState
        }
        
        state.videoWallOn = isVideoWallOn
        
        return state
    }
    
    private func applySceneToUI(_ scene: Scene) {
        if let sidebarVC = parent?.children.first(where: { $0 is SidebarViewController }) as? SidebarViewController {
            sidebarVC.setLightsState(brightness: scene.lightBrightness, color: scene.lightColor)
            sidebarVC.setAudioState(volume: scene.audioVolume, source: scene.audioSource)
            sidebarVC.setMicrophoneState(scene.microphoneOn)
            sidebarVC.setPrivacyGlassState(scene.privacyGlassOn)
        }
        
        isVideoWallOn = scene.videoWallOn
        updateVideoWallState()
        
        showSuccessMessage("Scene '\(scene.name)' applied!")
    }
    
    private func showSuccessMessage(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            alert.dismiss(animated: true)
        }
    }
    
    @objc private func cancelScenesMenu() {
        dismissScenesMenu()
    }
    
    private func dismissScenesMenu() {
        guard let menu = scenesMenu else { return }
        
        UIView.animate(
            withDuration: 0.25,
            delay: 0,
            options: .curveEaseIn
        ) {
            menu.alpha = 0
            menu.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                .concatenating(CGAffineTransform(translationX: 0, y: -10))
            self.scenesDimView?.alpha = 0
        } completion: { _ in
            menu.removeFromSuperview()
            self.scenesDimView?.removeFromSuperview()
            self.scenesMenu = nil
            self.scenesDimView = nil
        }
    }
    
    private func addScenesDimView() {
        let dim = UIView()
        dim.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        dim.alpha = 0
        dim.frame = view.bounds
        dim.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cancelScenesMenu))
        dim.addGestureRecognizer(tapGesture)
        
        view.insertSubview(dim, belowSubview: scenesMenu!)
        scenesDimView = dim
    }
    
    enum SceneType {
        case presentationMode
        case videoCall
        case meetingEnd
    }
    
    private func applyScene(_ scene: SceneType) {
        guard let sidebarVC = parent?.children.first(where: { $0 is SidebarViewController }) as? SidebarViewController else { return }
        
        switch scene {
        case .presentationMode:
            sidebarVC.setLightsState(brightness: 50, color: "Green")
            sidebarVC.setAudioState(volume: 80, source: "HDMI Cable")
            sidebarVC.setMicrophoneState(false)
            sidebarVC.setPrivacyGlassState(false)
            isVideoWallOn = true
            updateVideoWallState()
            
        case .videoCall:
            sidebarVC.setLightsState(brightness: 100, color: "Green")
            sidebarVC.setAudioState(volume: 80, source: "MTR")
            sidebarVC.setMicrophoneState(true)
            sidebarVC.setPrivacyGlassState(false)
            isVideoWallOn = true
            updateVideoWallState()
            
        case .meetingEnd:
            sidebarVC.setLightsState(brightness: 0, color: "Green")
            sidebarVC.setAudioState(volume: 0, source: "No Active Window")
            sidebarVC.setMicrophoneState(false)
            sidebarVC.setPrivacyGlassState(true)
            isVideoWallOn = false
            updateVideoWallState()
        }
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    private func saveCurrentScene() {
        guard let sidebarVC = parent?.children.first(where: { $0 is SidebarViewController }) as? SidebarViewController else { return }
        
        let lights = sidebarVC.getLightsState()
        let audio = sidebarVC.getAudioState()
        let mic = sidebarVC.getMicrophoneState()
        let privacy = sidebarVC.getPrivacyGlassState()
        
        let scene: [String: Any] = [
            "lightsBrightness": lights.brightness,
            "lightsColor": lights.color,
            "audioVolume": audio.volume,
            "audioSource": audio.source,
            "microphoneOn": mic,
            "privacyGlassOn": privacy,
            "videoWallOn": isVideoWallOn
        ]
        
        UserDefaults.standard.set(scene, forKey: "savedScene")
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        let alert = UIAlertController(title: "Scene Saved", message: "Current settings have been saved.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func recallSavedScene() {
        guard let scene = UserDefaults.standard.dictionary(forKey: "savedScene"),
              let sidebarVC = parent?.children.first(where: { $0 is SidebarViewController }) as? SidebarViewController else {
            let alert = UIAlertController(title: "No Saved Scene", message: "Please save a scene first.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        
        if let brightness = scene["lightsBrightness"] as? Float,
           let color = scene["lightsColor"] as? String {
            sidebarVC.setLightsState(brightness: brightness, color: color)
        }
        
        if let volume = scene["audioVolume"] as? Float,
           let source = scene["audioSource"] as? String {
            sidebarVC.setAudioState(volume: volume, source: source)
        }
        
        if let mic = scene["microphoneOn"] as? Bool {
            sidebarVC.setMicrophoneState(mic)
        }
        
        if let privacy = scene["privacyGlassOn"] as? Bool {
            sidebarVC.setPrivacyGlassState(privacy)
        }
        
        if let videoWall = scene["videoWallOn"] as? Bool {
            isVideoWallOn = videoWall
            updateVideoWallState()
        }
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    @objc private func clearSource() {
        currentSource = nil
        
        UIView.animate(withDuration: 0.3, animations: {
            self.sourceCard.alpha = 0
            self.sourceCard.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            self.sourceCard.isHidden = true
            self.iconContainer.isHidden = false
            self.instructionLabel.isHidden = false
            self.subtitleLabel.isHidden = false
        }
        
        HapticManager.shared.light()
        SoundManager.shared.play(.tap)
    }
    
    func displaySource(name: String, imageName: String) {
        guard isVideoWallOn else {
            return
        }
        
        currentSource = (name, imageName)
        
        sourceNameLabel.text = name
        
        switch imageName {
        case "cable.connector":
            sourceImageView.image = UIImage(systemName: "cable.connector")
        case "rectangle.on.rectangle":
            sourceImageView.image = UIImage(systemName: "rectangle.on.rectangle")
        case "applelogo":
            sourceImageView.image = UIImage(systemName: "applelogo")
        case "video.fill":
            sourceImageView.image = UIImage(systemName: "video.fill")
        case "antenna.radiowaves.left.and.right":
            sourceImageView.image = UIImage(systemName: "antenna.radiowaves.left.and.right")
        default:
            sourceImageView.image = UIImage(systemName: "display")
        }
        sourceImageView.tintColor = .white
        
        iconContainer.isHidden = true
        instructionLabel.isHidden = true
        subtitleLabel.isHidden = true
        
        sourceCard.isHidden = false
        sourceCard.alpha = 0
        sourceCard.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut, animations: {
            self.sourceCard.alpha = 1.0
            self.sourceCard.transform = .identity
        })
        
        HapticManager.shared.medium()
        SoundManager.shared.play(.drop)
    }
    
    private func saveState() {
        UserDefaults.standard.set(isVideoWallOn, forKey: "videoWallOn")
        if let source = currentSource {
            UserDefaults.standard.set(source.name, forKey: "currentSourceName")
            UserDefaults.standard.set(source.imageName, forKey: "currentSourceImageName")
        }
    }
    
    private func loadState() {
        if UserDefaults.standard.object(forKey: "videoWallOn") != nil {
            isVideoWallOn = UserDefaults.standard.bool(forKey: "videoWallOn")
        } else {
            isVideoWallOn = true
        }
        
        if let name = UserDefaults.standard.string(forKey: "currentSourceName"),
           let imageName = UserDefaults.standard.string(forKey: "currentSourceImageName") {
            currentSource = (name, imageName)
        }
        
        updateVideoWallState()
        
        if let source = currentSource {
            displaySource(name: source.name, imageName: source.imageName)
        }
    }
}

extension VideoWallViewController: UIDropInteractionDelegate {
    func dropInteraction(_ interaction: UIDropInteraction, canHandle session: UIDropSession) -> Bool {
        let canHandle = session.canLoadObjects(ofClass: NSString.self)
        return canHandle
    }
    
    func dropInteraction(_ interaction: UIDropInteraction, sessionDidUpdate session: UIDropSession) -> UIDropProposal {
        return UIDropProposal(operation: .copy)
    }
    
    func dropInteraction(_ interaction: UIDropInteraction, performDrop session: UIDropSession) {
        session.loadObjects(ofClass: NSString.self) { [weak self] items in
            guard let self = self,
                  let sourceData = items.first as? String,
                  let data = sourceData.data(using: .utf8),
                  let source = try? JSONDecoder().decode(SourceData.self, from: data) else {
                return
            }
            
            DispatchQueue.main.async {
                self.displaySource(name: source.name, imageName: source.imageName)
                
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }
        }
    }
}

extension VideoWallViewController: SidebarViewControllerDelegate {
    func lightsChanged(brightness: Float, color: String) {
        currentLightsBrightness = brightness
        currentLightsColor = color
        updateLightsEffect()
    }
    
    func audioVolumeChanged(volume: Float) {
        currentAudioVolume = volume
        updateAudioEffect()
    }
    
    func microphoneStateChanged(isOn: Bool) {
        isMicrophoneOn = isOn
        updateMicrophoneEffect()
    }
    
    func privacyGlassStateChanged(isOn: Bool) {
        isPrivacyGlassOn = isOn
        updatePrivacyGlassEffect()
    }
    
    @objc private func micIndicatorTapped() {
        isMicrophoneOn.toggle()
        updateMicrophoneEffect()
        
        NotificationCenter.default.post(
            name: NSNotification.Name("DidToggleMicrophone"),
            object: nil,
            userInfo: ["isOn": isMicrophoneOn]
        )
        
        HapticManager.shared.medium()
        SoundManager.shared.play(.tap)
        
        UIView.animate(withDuration: 0.2, animations: {
            self.micIndicatorContainer.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.micIndicatorContainer.transform = .identity
            }
        }
    }
}
