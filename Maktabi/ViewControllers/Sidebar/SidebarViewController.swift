//
//  SidebarViewController.swift
//  Maktabi
//
//  Created by Reham Khalil on 26/12/2025.
//

import UIKit
import AVFoundation
import AudioToolbox

protocol SidebarViewControllerDelegate: AnyObject {
    func lightsChanged(brightness: Float, color: String)
    func audioVolumeChanged(volume: Float)
    func microphoneStateChanged(isOn: Bool)
    func privacyGlassStateChanged(isOn: Bool)
}

class SidebarViewController: UIViewController {
    
    weak var delegate: SidebarViewControllerDelegate?
    
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    
    private let logoImageView = UIImageView()
    
    private var lightsCard: ControlCardView!
    private var audioCard: ControlCardView!
    private var microphoneCard: ControlCardView!
    private var privacyCard: ControlCardView!
    
    private var lightsIconView: UIView!
    private var audioIconView: UIView!
    private var micIconView: UIView!
    private var privacyIconView: UIView!
    
    private var lightsBrightness: Float = 100
    private var lightsColor: String = "Green"
    private var audioVolume: Float = 0
    private var audioSource: String = "No Active Window"
    private var microphoneOn: Bool = false
    private var privacyGlassOn: Bool = false
    
    private let audioSources = ["No Active Window", "HDMI Cable", "Clickshare", "Apple TV", "MTR"]
    
    private var audioPlayer: AVAudioPlayer?
    private var audioTimer: Timer?
    private var fadeTimer: Timer?
    private var audioIsPlaying: Bool = false
    
    private var audioSourceMenu: UIView?
    private var dimView: UIView?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupAudioSession()
        setupAudioPlayer()
        setupNotifications()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        setupCardInteractions()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        stopAudioPlayback()
        audioTimer?.invalidate()
        fadeTimer?.invalidate()
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(sourceToggled(_:)),
            name: NSNotification.Name("DidToggleSource"),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(videoWallTurnedOff(_:)),
            name: NSNotification.Name("VideoWallTurnedOff"),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(videoWallTurnedOn(_:)),
            name: NSNotification.Name("VideoWallTurnedOn"),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(microphoneToggledFromVideoWall(_:)),
            name: NSNotification.Name("DidToggleMicrophone"),
            object: nil
        )
    }
    
    @objc private func videoWallTurnedOff(_ notification: Notification) {
        stopAudioPlayback()
    }
    
    @objc private func videoWallTurnedOn(_ notification: Notification) {
        if audioVolume > 0 {
            startAudioPlayback()
        }
    }
    
    @objc private func microphoneToggledFromVideoWall(_ notification: Notification) {
        guard let isOn = notification.userInfo?["isOn"] as? Bool else { return }
        microphoneOn = isOn
        updateMicrophoneState()
        delegate?.microphoneStateChanged(isOn: microphoneOn)
    }
    
    @objc private func sourceToggled(_ notification: Notification) {
        guard let sourceName = notification.userInfo?["sourceName"] as? String,
              let isOn = notification.userInfo?["isOn"] as? Bool else { return }
        
        if isOn {
            let sourceMapping: [String: String] = [
                "HDMI Cable": "HDMI Cable",
                "Clickshare": "Clickshare",
                "Apple TV": "Apple TV",
                "MTR": "MTR"
            ]
            
            if let audioSourceName = sourceMapping[sourceName] {
                audioSource = audioSourceName
                audioCard.dropdownButton?.setTitle(audioSourceName, for: .normal)
            }
        }
    }
    
    
    private func setupUI() {
        view.backgroundColor = .black
        
        setupScrollView()
        setupLogo()
        setupContentStack()
        setupControlCards()
    }
    
    private func setupScrollView() {
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private var logoContainer: UIView?
    
    private func setupLogo() {
        let logoContainer = UIView()
        logoContainer.translatesAutoresizingMaskIntoConstraints = false
        self.logoContainer = logoContainer
        
        let logoLabel = UILabel()
        logoLabel.text = "Maktabi"
        logoLabel.font = .systemFont(ofSize: 24, weight: .bold)
        logoLabel.textColor = .white
        
        let techLabel = UILabel()
        techLabel.text = "Tech"
        techLabel.font = .systemFont(ofSize: 14, weight: .medium)
        techLabel.textColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0)
        
        let arrowLabel = UILabel()
        arrowLabel.text = "▶"
        arrowLabel.font = .systemFont(ofSize: 18, weight: .bold)
        arrowLabel.textColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0)
        
        let logoStack = UIStackView(arrangedSubviews: [logoLabel, arrowLabel])
        logoStack.axis = .horizontal
        logoStack.spacing = 8
        logoStack.alignment = .center
        
        let mainStack = UIStackView(arrangedSubviews: [logoStack, techLabel])
        mainStack.axis = .vertical
        mainStack.spacing = 0
        mainStack.alignment = .leading
        
        logoContainer.addSubview(mainStack)
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: logoContainer.topAnchor, constant: 20),
            mainStack.leadingAnchor.constraint(equalTo: logoContainer.leadingAnchor, constant: 20),
            mainStack.trailingAnchor.constraint(lessThanOrEqualTo: logoContainer.trailingAnchor, constant: -20),
            mainStack.bottomAnchor.constraint(equalTo: logoContainer.bottomAnchor, constant: -20)
        ])
        
        scrollView.addSubview(logoContainer)
        logoContainer.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            logoContainer.topAnchor.constraint(equalTo: scrollView.topAnchor),
            logoContainer.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            logoContainer.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
    }
    
    private var contentStackConstraints: [NSLayoutConstraint] = []
    
    private func setupContentStack() {
        contentStack.axis = .vertical
        contentStack.spacing = 20
        contentStack.alignment = .fill
        contentStack.distribution = .equalSpacing
        
        scrollView.addSubview(contentStack)
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        
        if let logoContainer = scrollView.subviews.first {
            contentStackConstraints = [
                contentStack.topAnchor.constraint(equalTo: logoContainer.bottomAnchor, constant: 20),
                contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
                contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
                contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32),
                contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20)
            ]
            NSLayoutConstraint.activate(contentStackConstraints)
        }
    }
    
    private func setupControlCards() {
        lightsIconView = createIconView(systemName: "lightbulb.fill", isActive: true)
        lightsCard = createLightsCard()
        let lightsContainer = createCardWithIcon(iconView: lightsIconView, card: lightsCard)
        contentStack.addArrangedSubview(lightsContainer)
        
        audioIconView = createIconView(systemName: "speaker.wave.3.fill", isActive: false)
        audioCard = createAudioCard()
        let audioContainer = createCardWithIcon(iconView: audioIconView, card: audioCard)
        contentStack.addArrangedSubview(audioContainer)
        
        micIconView = createIconView(systemName: "mic.fill", isActive: false)
        microphoneCard = createMicrophoneCard()
        let micContainer = createCardWithIcon(iconView: micIconView, card: microphoneCard)
        contentStack.addArrangedSubview(micContainer)
        
        privacyIconView = createIconView(systemName: "eye.fill", isActive: false)
        privacyCard = createPrivacyCard()
        let privacyContainer = createCardWithIcon(iconView: privacyIconView, card: privacyCard)
        contentStack.addArrangedSubview(privacyContainer)
    }

    private func setupCardInteractions() {
        setupLightsCard()
        setupAudioCard()
        setupMicrophoneCard()
        setupPrivacyCard()
    }

    private func createIconView(systemName: String, isActive: Bool) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = .clear
        
        let circle = UIView()
        circle.backgroundColor = .black
        circle.layer.cornerRadius = 30
        circle.layer.borderWidth = 3
        circle.layer.borderColor = isActive ?
            UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0).cgColor :
            UIColor(red: 1.0, green: 0.23, blue: 0.19, alpha: 1.0).cgColor
        
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        let icon = UIImageView(image: UIImage(systemName: systemName, withConfiguration: iconConfig))
        icon.tintColor = .white
        icon.contentMode = .scaleAspectFit
        
        container.addSubview(circle)
        circle.addSubview(icon)
        
        circle.translatesAutoresizingMaskIntoConstraints = false
        icon.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            circle.topAnchor.constraint(equalTo: container.topAnchor),
            circle.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            circle.widthAnchor.constraint(equalToConstant: 60),
            circle.heightAnchor.constraint(equalToConstant: 60),
            circle.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            
            icon.centerXAnchor.constraint(equalTo: circle.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: circle.centerYAnchor),
            
            container.widthAnchor.constraint(equalToConstant: 60)
        ])
        
        return container
    }

    private func createCardWithIcon(iconView: UIView, card: UIView) -> UIView {
        let container = UIView()
        container.tag = 999
        
        container.addSubview(iconView)
        container.addSubview(card)
        
        iconView.translatesAutoresizingMaskIntoConstraints = false
        card.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            iconView.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            
            card.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            card.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            card.topAnchor.constraint(equalTo: container.topAnchor),
            card.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        
        return container
    }

    private func createLightsCard() -> ControlCardView {
        let card = ControlCardView(
            title: "Board Room\nLights",
            status: "100% - Green",
            isActive: true,
            hasSlider: true,
            hasColorButtons: true
        )
        return card
    }

    private func createAudioCard() -> ControlCardView {
        let card = ControlCardView(
            title: "Board Room\nAudio",
            status: "0%",
            isActive: false,
            hasSlider: true,
            hasDropdown: true
        )
        return card
    }

    private func createMicrophoneCard() -> ControlCardView {
        let card = ControlCardView(
            title: "Board Room\nMicrophone",
            status: "OFF",
            isActive: false,
            hasSlider: false
        )
        return card
    }

    private func createPrivacyCard() -> ControlCardView {
        let card = ControlCardView(
            title: "Board Room\nPrivacy Glass",
            status: "Off",
            isActive: false,
            hasSlider: false
        )
        return card
    }
        
    private func setupLightsCard() {
        
        lightsCard.layoutIfNeeded()
        
        guard lightsCard.colorButtonViews.count > 0 else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.setupLightsCard()
            }
            return
        }
        
        for (index, button) in lightsCard.colorButtonViews.enumerated() {
            button.gestureRecognizers?.forEach { button.removeGestureRecognizer($0) }
            
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(lightsColorTapped(_:)))
            button.addGestureRecognizer(tapGesture)
            button.isUserInteractionEnabled = true
        }
        
        if let slider = lightsCard.slider {
            slider.removeTarget(nil, action: nil, for: .allEvents)
            slider.addTarget(self, action: #selector(lightsBrightnessChanged(_:)), for: .valueChanged)
            slider.value = lightsBrightness
        }
        
        lightsCard.selectColorButton(at: 3)
    }
    
    private func setupAudioCard() {
        audioCard.layoutIfNeeded()
        
        if let slider = audioCard.slider {
            slider.removeTarget(nil, action: nil, for: .allEvents)
            slider.addTarget(self, action: #selector(audioVolumeChanged(_:)), for: .valueChanged)
            slider.value = audioVolume
        }
        
        audioCard.updateStatus("\(Int(audioVolume))%")
        audioCard.updateActiveState(audioVolume > 0)
        updateIconBorder(iconView: audioIconView, isActive: audioVolume > 0)
        
        if let dropdown = audioCard.dropdownButton {
            dropdown.removeTarget(nil, action: nil, for: .allEvents)
            dropdown.addTarget(self, action: #selector(audioDropdownTapped), for: .touchUpInside)
        }
    }
    
    private func setupMicrophoneCard() {
        microphoneCard.gestureRecognizers?.forEach { microphoneCard.removeGestureRecognizer($0) }
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(microphoneTapped))
        microphoneCard.addGestureRecognizer(tapGesture)
        microphoneCard.isUserInteractionEnabled = true
        
        updateMicrophoneState()
    }
    
    private func setupPrivacyCard() {
        privacyCard.gestureRecognizers?.forEach { privacyCard.removeGestureRecognizer($0) }
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(privacyGlassTapped))
        privacyCard.addGestureRecognizer(tapGesture)
        privacyCard.isUserInteractionEnabled = true
        
        updatePrivacyGlassState()
    }
        
    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try audioSession.setActive(true)
            print("Audio session configured")
        } catch {
            print(" errooorrr\(error)")
        }
    }
    
    private func setupAudioPlayer() {
        createToneAudioFile { [weak self] url in
            guard let self = self, let url = url else {
                return
            }
            
            do {
                self.audioPlayer = try AVAudioPlayer(contentsOf: url)
                self.audioPlayer?.numberOfLoops = -1
                self.audioPlayer?.volume = 0.0
                self.audioPlayer?.prepareToPlay()
                print("Audio started: NO")
            } catch {
                print("eroroororor \(error)")
            }
        }
    }
    
    private func createToneAudioFile(completion: @escaping (URL?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let sampleRate: Double = 44100
            let duration: Double = 2.0
            let frequency: Double = 261.63
            let frameCount = Int(sampleRate * duration)
            
            var audioData = [Float](repeating: 0, count: frameCount)
            for i in 0..<frameCount {
                let time = Double(i) / sampleRate
                
                let fundamental = sin(2.0 * Double.pi * frequency * time)
                let harmonic1 = 0.5 * sin(2.0 * Double.pi * frequency * 2.0 * time)
                let harmonic2 = 0.25 * sin(2.0 * Double.pi * frequency * 3.0 * time)
                let harmonic3 = 0.125 * sin(2.0 * Double.pi * frequency * 4.0 * time)
                
                let envelope = exp(-2.0 * time)
                
                let sample = (fundamental + harmonic1 + harmonic2 + harmonic3) * envelope
                audioData[i] = Float(sample * 0.25)
            }
            
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("piano_tone_c4.wav")
            
            do {
                try? FileManager.default.removeItem(at: tempURL)
                
                let wavData = self.createWAVFile(samples: audioData, sampleRate: sampleRate)
                try wavData.write(to: tempURL)
                
                DispatchQueue.main.async {
                    completion(tempURL)
                }
            } catch {
                print("errrrorororor \(error)")
                DispatchQueue.main.async {
                    completion(nil)
                }
            }
        }
    }
    
    private func createWAVFile(samples: [Float], sampleRate: Double) -> Data {
        var wavData = Data()
        
        let numChannels: UInt16 = 1
        let bitsPerSample: UInt16 = 32
        let bytesPerSample = bitsPerSample / 8
        let byteRate = UInt32(sampleRate) * UInt32(numChannels) * UInt32(bytesPerSample)
        let blockAlign = numChannels * bytesPerSample
        let dataSize = UInt32(samples.count * MemoryLayout<Float>.size)
        let fileSize = UInt32(36 + dataSize)
        
        wavData.append("RIFF".data(using: .ascii)!)
        wavData.append(contentsOf: withUnsafeBytes(of: fileSize.littleEndian) { Data($0) })
        wavData.append("WAVE".data(using: .ascii)!)
        
        wavData.append("fmt ".data(using: .ascii)!)
        wavData.append(contentsOf: withUnsafeBytes(of: UInt32(18).littleEndian) { Data($0) })
        wavData.append(contentsOf: withUnsafeBytes(of: UInt16(3).littleEndian) { Data($0) })
        wavData.append(contentsOf: withUnsafeBytes(of: numChannels.littleEndian) { Data($0) })
        wavData.append(contentsOf: withUnsafeBytes(of: UInt32(UInt32(sampleRate)).littleEndian) { Data($0) })
        wavData.append(contentsOf: withUnsafeBytes(of: byteRate.littleEndian) { Data($0) })
        wavData.append(contentsOf: withUnsafeBytes(of: blockAlign.littleEndian) { Data($0) })
        wavData.append(contentsOf: withUnsafeBytes(of: bitsPerSample.littleEndian) { Data($0) })
        wavData.append(contentsOf: withUnsafeBytes(of: UInt16(0).littleEndian) { Data($0) })
        
        wavData.append("data".data(using: .ascii)!)
        wavData.append(contentsOf: withUnsafeBytes(of: dataSize.littleEndian) { Data($0) })
        
        samples.withUnsafeBufferPointer { buffer in
            wavData.append(Data(buffer: buffer))
        }
        
        return wavData
    }
    
    private func startAudioPlayback() {
        if audioIsPlaying {
            print("Playing: YES")
            return
        }
        
        guard let player = audioPlayer else {
            return
        }
        
        audioIsPlaying = true

        player.play()
        
        player.volume = 0.0
        let targetVolume = audioVolume / 100.0
        let fadeDuration: TimeInterval = 0.3
        let timerInterval: TimeInterval = 0.05
        
        fadeTimer?.invalidate()
        fadeTimer = Timer.scheduledTimer(withTimeInterval: timerInterval, repeats: true) { [weak self] timer in
            guard let self = self, let player = self.audioPlayer, self.audioIsPlaying else {
                timer.invalidate()
                return
            }
            
            let currentVolume = player.volume
            let step = Float(Double(targetVolume) / (fadeDuration / timerInterval))
            
            if currentVolume < targetVolume {
                player.volume = min(currentVolume + step, targetVolume)
            } else {
                timer.invalidate()
                self.fadeTimer = nil
            }
        }
        if let fadeTimer = fadeTimer {
            RunLoop.current.add(fadeTimer, forMode: .common)
        }
    }
    
    private func stopAudioPlayback() {
        if !audioIsPlaying {
            return
        }
        
        guard let player = audioPlayer else {
            audioIsPlaying = false
            return
        }
        
        let fadeDuration: TimeInterval = 0.3
        let timerInterval: TimeInterval = 0.05
        let initialVolume = player.volume
        
        fadeTimer?.invalidate()
        fadeTimer = Timer.scheduledTimer(withTimeInterval: timerInterval, repeats: true) { [weak self] timer in
            guard let self = self, let player = self.audioPlayer else {
                timer.invalidate()
                return
            }
            
            let step = Float(Double(initialVolume) / (fadeDuration / timerInterval))
            player.volume = max(player.volume - step, 0.0)
            
            if player.volume <= 0 {
                player.stop()
                player.currentTime = 0
                self.audioIsPlaying = false
                timer.invalidate()
                self.fadeTimer = nil
            }
        }
        if let fadeTimer = fadeTimer {
            RunLoop.current.add(fadeTimer, forMode: .common)
        }
    }
    
    private func updateAudioVolume(_ volume: Float) {
        guard let player = audioPlayer, audioIsPlaying else {
            return
        }
        
        let normalizedVolume = volume / 100.0
        UIView.animate(withDuration: 0.1) {
            player.volume = normalizedVolume
        }
    }
        
    @objc private func lightsColorTapped(_ gesture: UITapGestureRecognizer) {
        guard let button = gesture.view else {
            return
        }
        let index = button.tag
        
        let colorNames = ["Yellow", "Red", "Blue", "Green"]
        guard index >= 0 && index < colorNames.count else {
            return
        }
        
        lightsColor = colorNames[index]
        
        lightsCard.selectColorButton(at: index)
        updateLightsStatus()
        
        delegate?.lightsChanged(brightness: lightsBrightness, color: lightsColor)
        
        HapticManager.shared.medium()
        SoundManager.shared.play(.tap)
        
        UIView.animate(withDuration: 0.2, animations: {
            button.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                button.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
            }
        }
    }
    
    @objc private func lightsBrightnessChanged(_ slider: UISlider) {
        lightsBrightness = slider.value
        updateLightsStatus()
        
        delegate?.lightsChanged(brightness: lightsBrightness, color: lightsColor)
        
        HapticManager.shared.selection()
    }
    
    private func updateLightsStatus() {
        let percentage = Int(lightsBrightness)
        let statusText = "\(percentage)% - \(lightsColor)"
        lightsCard.updateStatus(statusText)
    }
    
    @objc private func audioVolumeChanged(_ slider: UISlider) {
        audioVolume = slider.value
        let percentage = Int(audioVolume)
        audioCard.updateStatus("\(percentage)%")
        
        if audioVolume > 0 {
            if !audioIsPlaying {
                startAudioPlayback()
            }
            
            updateAudioVolume(audioVolume)
            audioCard.updateActiveState(true)
            updateIconBorder(iconView: audioIconView, isActive: true)
        } else {
            stopAudioPlayback()
            updateAudioVolume(0)
            audioCard.updateActiveState(false)
            updateIconBorder(iconView: audioIconView, isActive: false)
        }
        
        delegate?.audioVolumeChanged(volume: audioVolume)
        
        HapticManager.shared.selection()
    }
    
    @objc private func audioDropdownTapped() {
        if audioSourceMenu != nil {
            dismissAudioSourceMenu()
            return
        }
        
        showAudioSourceMenu()
    }
    
    private func showAudioSourceMenu() {
        guard let sourceButton = audioCard.dropdownButton else { return }
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        let menu = createGlassmorphismMenu()
        menu.tag = 9999
        audioSourceMenu = menu
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        
        for (index, source) in audioSources.enumerated() {
            let button = createMenuItem(title: source, isSelected: source == audioSource)
            button.tag = index
            button.addTarget(self, action: #selector(audioMenuItemTapped(_:)), for: .touchUpInside)
            setupMenuItem(button)
            stackView.addArrangedSubview(button)
        }
        
        let cancelButton = createMenuItem(title: "Cancel", isSelected: false)
        cancelButton.tag = -1
        cancelButton.addTarget(self, action: #selector(cancelAudioMenu), for: .touchUpInside)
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
        
        let buttonFrame = view.convert(sourceButton.bounds, from: sourceButton)
        
        NSLayoutConstraint.activate([
            menu.widthAnchor.constraint(equalToConstant: 280),
            menu.topAnchor.constraint(equalTo: view.topAnchor, constant: buttonFrame.maxY + 8),
            menu.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: buttonFrame.minX),
            menu.heightAnchor.constraint(equalToConstant: CGFloat(audioSources.count + 1) * 44 + 16)
        ])
        
        addDimView()
        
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
            self.dimView?.alpha = 1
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
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .regular)
        button.contentHorizontalAlignment = .left
        if #available(iOS 15.0, *) {
            var config = UIButton.Configuration.plain()
            config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 40)
            button.configuration = config
        } else {
            button.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 40)
        }
        button.backgroundColor = .clear
        button.heightAnchor.constraint(equalToConstant: 44).isActive = true
        
        if isSelected {
            let checkmark = UIImageView(image: UIImage(systemName: "checkmark"))
            checkmark.tintColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0)
            checkmark.translatesAutoresizingMaskIntoConstraints = false
            button.addSubview(checkmark)
            NSLayoutConstraint.activate([
                checkmark.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -16),
                checkmark.centerYAnchor.constraint(equalTo: button.centerYAnchor),
                checkmark.widthAnchor.constraint(equalToConstant: 16),
                checkmark.heightAnchor.constraint(equalToConstant: 16)
            ])
        }
        
        return button
    }
    
    private func setupMenuItem(_ button: UIButton) {
        button.addTarget(self, action: #selector(menuItemTouchDown(_:)), for: .touchDown)
        button.addTarget(self, action: #selector(menuItemTouchUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }
    
    @objc private func menuItemTouchDown(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseOut) {
            sender.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
            sender.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        }
    }
    
    @objc private func menuItemTouchUp(_ sender: UIButton) {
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
    
    @objc private func audioMenuItemTapped(_ sender: UIButton) {
        guard sender.tag >= 0 && sender.tag < audioSources.count else { return }
        
        let source = audioSources[sender.tag]
        audioSource = source
        audioCard.dropdownButton?.setTitle(source, for: .normal)
        
        NotificationCenter.default.post(
            name: NSNotification.Name("DidSelectAudioSource"),
            object: nil,
            userInfo: ["sourceName": source]
        )
        
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.08
        pulseAnimation.duration = 0.15
        pulseAnimation.autoreverses = true
        sender.layer.add(pulseAnimation, forKey: "pulse")
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.dismissAudioSourceMenu()
        }
    }
    
    @objc private func cancelAudioMenu() {
        dismissAudioSourceMenu()
    }
    
    private func dismissAudioSourceMenu() {
        guard let menu = audioSourceMenu else { return }
        
        UIView.animate(
            withDuration: 0.25,
            delay: 0,
            options: .curveEaseIn
        ) {
            menu.alpha = 0
            menu.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                .concatenating(CGAffineTransform(translationX: 0, y: -10))
            self.dimView?.alpha = 0
        } completion: { _ in
            menu.removeFromSuperview()
            self.dimView?.removeFromSuperview()
            self.audioSourceMenu = nil
            self.dimView = nil
        }
    }
    
    private func addDimView() {
        let dim = UIView()
        dim.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        dim.alpha = 0
        dim.frame = view.bounds
        dim.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cancelAudioMenu))
        dim.addGestureRecognizer(tapGesture)
        
        view.insertSubview(dim, belowSubview: audioSourceMenu!)
        dimView = dim
    }
    
    @objc private func microphoneTapped() {
        microphoneOn.toggle()
        updateMicrophoneState()
        
        delegate?.microphoneStateChanged(isOn: microphoneOn)
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        UIView.animate(withDuration: 0.3, animations: {
            self.microphoneCard.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.3) {
                self.microphoneCard.transform = .identity
            }
        }
    }
    
    private func updateMicrophoneState() {
        microphoneCard.updateActiveState(microphoneOn)
        microphoneCard.updateStatus(microphoneOn ? "ON" : "OFF")
        updateIconBorder(iconView: micIconView, isActive: microphoneOn)
        updateMicrophoneIcon()
    }
    
    private func updateMicrophoneIcon() {
        if let circle = micIconView.subviews.first,
           let icon = circle.subviews.first as? UIImageView {
            let iconConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
            icon.image = UIImage(systemName: microphoneOn ? "mic.fill" : "mic.slash.fill", withConfiguration: iconConfig)
        }
    }
    
    @objc private func privacyGlassTapped() {
        privacyGlassOn.toggle()
        updatePrivacyGlassState()
        
        delegate?.privacyGlassStateChanged(isOn: privacyGlassOn)
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        UIView.animate(withDuration: 0.3, animations: {
            self.privacyCard.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.3) {
                self.privacyCard.transform = .identity
            }
        }
    }
    
    private func updatePrivacyGlassState() {
        privacyCard.updateActiveState(privacyGlassOn)
        privacyCard.updateStatus(privacyGlassOn ? "ON" : "OFF")
        updateIconBorder(iconView: privacyIconView, isActive: privacyGlassOn)
        updatePrivacyGlassIcon()
    }
    
    private func updatePrivacyGlassIcon() {
        if let circle = privacyIconView.subviews.first,
           let icon = circle.subviews.first as? UIImageView {
            let iconConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
            icon.image = UIImage(systemName: privacyGlassOn ? "eye.fill" : "eye.slash.fill", withConfiguration: iconConfig)
        }
    }
    
    private func updateIconBorder(iconView: UIView, isActive: Bool) {
        if let circle = iconView.subviews.first {
            UIView.animate(withDuration: 0.3) {
                circle.layer.borderColor = isActive ?
                    UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0).cgColor :
                    UIColor(red: 1.0, green: 0.23, blue: 0.19, alpha: 1.0).cgColor
            }
        }
    }
    
    
    func getLightsState() -> (brightness: Float, color: String) {
        return (lightsBrightness, lightsColor)
    }
    
    func setLightsState(brightness: Float, color: String) {
        lightsBrightness = brightness
        lightsColor = color
        lightsCard.slider?.value = brightness
        
        let colorNames = ["Yellow", "Red", "Blue", "Green"]
        if let index = colorNames.firstIndex(of: color) {
            lightsCard.selectColorButton(at: index)
        }
        updateLightsStatus()
        
        delegate?.lightsChanged(brightness: lightsBrightness, color: lightsColor)
    }
    
    func getAudioState() -> (volume: Float, source: String) {
        return (audioVolume, audioSource)
    }
    
    func setAudioState(volume: Float, source: String) {
        audioVolume = volume
        audioSource = source
        audioCard.slider?.value = volume
        audioCard.dropdownButton?.setTitle(source, for: .normal)
        let percentage = Int(volume)
        audioCard.updateStatus("\(percentage)%")
        
        NotificationCenter.default.post(
            name: NSNotification.Name("DidSelectAudioSource"),
            object: nil,
            userInfo: ["sourceName": source]
        )
        
        if volume > 0 {
            startAudioPlayback()
            updateAudioVolume(volume)
            audioCard.updateActiveState(true)
            updateIconBorder(iconView: audioIconView, isActive: true)
        } else {
            stopAudioPlayback()
            audioCard.updateActiveState(false)
            updateIconBorder(iconView: audioIconView, isActive: false)
        }
        
        delegate?.audioVolumeChanged(volume: audioVolume)
    }
    
    func getMicrophoneState() -> Bool {
        return microphoneOn
    }
    
    func setMicrophoneState(_ on: Bool) {
        microphoneOn = on
        updateMicrophoneState()
        
        delegate?.microphoneStateChanged(isOn: microphoneOn)
    }
    
    func getPrivacyGlassState() -> Bool {
        return privacyGlassOn
    }
    
    func setPrivacyGlassState(_ on: Bool) {
        privacyGlassOn = on
        updatePrivacyGlassState()
        
        delegate?.privacyGlassStateChanged(isOn: privacyGlassOn)
    }
    
    func switchToHorizontalLayout() {
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = true
        
        NSLayoutConstraint.deactivate(contentStackConstraints)
        contentStackConstraints.removeAll()
        
        contentStack.axis = .horizontal
        contentStack.spacing = 16
        contentStack.alignment = .fill
        contentStack.distribution = .fill
        
        logoContainer?.isHidden = true
        
        if let logoContainer = logoContainer {
            contentStackConstraints = [
                contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 16),
                contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
                contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
                contentStack.heightAnchor.constraint(equalToConstant: 180),
                contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -16)
            ]
        } else {
            contentStackConstraints = [
                contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 16),
                contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
                contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
                contentStack.heightAnchor.constraint(equalToConstant: 180),
                contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -16)
            ]
        }
        
        NSLayoutConstraint.activate(contentStackConstraints)
        
        for subview in contentStack.arrangedSubviews {
            if let container = subview as? UIView, container.tag == 999 {
                container.constraints.filter { 
                    $0.firstAttribute == .width || $0.firstAttribute == .height 
                }.forEach { $0.isActive = false }
                
                NSLayoutConstraint.activate([
                    container.widthAnchor.constraint(equalToConstant: 372),
                    container.heightAnchor.constraint(equalToConstant: 180)
                ])
            }
        }
        
        view.layoutIfNeeded()
    }
    
    func switchToVerticalLayout() {
        scrollView.showsVerticalScrollIndicator = true
        scrollView.showsHorizontalScrollIndicator = false
        
        NSLayoutConstraint.deactivate(contentStackConstraints)
        contentStackConstraints.removeAll()
        
        logoContainer?.isHidden = false
        
        contentStack.axis = .vertical
        contentStack.spacing = 20
        contentStack.alignment = .fill
        contentStack.distribution = .equalSpacing
        
        if let logoContainer = logoContainer {
            contentStackConstraints = [
                contentStack.topAnchor.constraint(equalTo: logoContainer.bottomAnchor, constant: 20),
                contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
                contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
                contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32),
                contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20)
            ]
        } else {
            contentStackConstraints = [
                contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
                contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
                contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
                contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32),
                contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20)
            ]
        }
        
        NSLayoutConstraint.activate(contentStackConstraints)
        
        for subview in contentStack.arrangedSubviews {
            if let container = subview as? UIView {
                container.constraints.filter { 
                    $0.firstAttribute == .width || $0.firstAttribute == .height 
                }.forEach { $0.isActive = false }
            }
        }
        
        view.layoutIfNeeded()
    }
}
