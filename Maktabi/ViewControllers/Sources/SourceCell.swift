//
//  SourceCell.swift
//  Maktabi
//
//  Created by Reham Khalil on 26/12/2025.
//

import UIKit

protocol SourceCellDelegate: AnyObject {
    func sourceCell(_ cell: SourceCell, didRequestDragFor source: (name: String, imageName: String))
}

class SourceCell: UICollectionViewCell {
    private let imageView = UIImageView()
    private let nameLabel = UILabel()
    private let labelBackground = UIView()
    let toggleSwitch = UISwitch()
    private let selectionIndicator = UIView()
    weak var delegate: SourceCellDelegate?
    
    private var sourceName: String = ""
    private var sourceImageName: String = ""
    private var dragInteraction: UIDragInteraction?
    private var gradientLayer: CAGradientLayer?
    private var glowLayer: CALayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        updateDragCapability(isEnabled: false)
        removeSelectionGlow()
        delegate = nil
        gradientLayer?.removeFromSuperlayer()
        gradientLayer = nil
        contentView.alpha = 1.0
        contentView.transform = .identity
        contentView.backgroundColor = UIColor(white: 0.25, alpha: 1.0)
        selectionIndicator.isHidden = true
        selectionIndicator.alpha = 0.0
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        imageView.clipsToBounds = true
        
        if let gradientLayer = imageView.layer.sublayers?.first(where: { $0 is CAGradientLayer }) as? CAGradientLayer {
            gradientLayer.frame = imageView.bounds
            gradientLayer.cornerRadius = imageView.layer.cornerRadius
        }
        
        if let gradient = gradientLayer {
            gradient.frame = imageView.bounds
            gradient.cornerRadius = imageView.layer.cornerRadius
        }
        
        if let icon = imageView.subviews.first as? UIImageView {
            let iconSize: CGFloat = min(imageView.bounds.width * 0.5, min(imageView.bounds.height * 0.5, 50))
            icon.frame = CGRect(
                x: (imageView.bounds.width - iconSize) / 2,
                y: (imageView.bounds.height - iconSize) / 2,
                width: iconSize,
                height: iconSize
            )
        }
        
        glowLayer?.frame = contentView.bounds
    }
    
    private func setupUI() {
        contentView.backgroundColor = UIColor(white: 0.25, alpha: 1.0)
        contentView.layer.cornerRadius = 18
        contentView.layer.masksToBounds = false
        
        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowOffset = CGSize(width: 0, height: 4)
        contentView.layer.shadowRadius = 10
        contentView.layer.shadowOpacity = 0.6
        
        contentView.layer.borderWidth = 1.5
        contentView.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
        
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 14
        imageView.layer.masksToBounds = true
        imageView.backgroundColor = .clear
        imageView.backgroundColor = .clear
        
        labelBackground.backgroundColor = UIColor(white: 0.25, alpha: 1.0)
        labelBackground.layer.cornerRadius = 8
        labelBackground.layer.masksToBounds = true
        
        nameLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        nameLabel.textColor = .white
        nameLabel.textAlignment = .center
        nameLabel.numberOfLines = 1
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.8
        nameLabel.layer.shadowColor = UIColor.black.cgColor
        nameLabel.layer.shadowRadius = 2
        nameLabel.layer.shadowOpacity = 0.5
        nameLabel.layer.shadowOffset = .zero
        
        labelBackground.addSubview(nameLabel)
        
        toggleSwitch.isOn = false
        toggleSwitch.onTintColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0)
        toggleSwitch.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        toggleSwitch.layer.shadowColor = UIColor.black.cgColor
        toggleSwitch.layer.shadowRadius = 3
        toggleSwitch.layer.shadowOpacity = 0.3
        toggleSwitch.layer.shadowOffset = .zero
        
        selectionIndicator.backgroundColor = .white
        selectionIndicator.isHidden = true
        selectionIndicator.layer.cornerRadius = 1
        
        contentView.addSubview(imageView)
        contentView.addSubview(labelBackground)
        contentView.addSubview(toggleSwitch)
        contentView.addSubview(selectionIndicator)
        
        imageView.translatesAutoresizingMaskIntoConstraints = false
        labelBackground.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        toggleSwitch.translatesAutoresizingMaskIntoConstraints = false
        selectionIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            imageView.bottomAnchor.constraint(equalTo: labelBackground.topAnchor, constant: -8),
            
            labelBackground.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            labelBackground.trailingAnchor.constraint(lessThanOrEqualTo: toggleSwitch.leadingAnchor, constant: -8),
            labelBackground.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            labelBackground.heightAnchor.constraint(equalToConstant: 36),
            
            nameLabel.topAnchor.constraint(equalTo: labelBackground.topAnchor, constant: 6),
            nameLabel.leadingAnchor.constraint(equalTo: labelBackground.leadingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: labelBackground.trailingAnchor, constant: -12),
            nameLabel.bottomAnchor.constraint(equalTo: labelBackground.bottomAnchor, constant: -6),
            
            toggleSwitch.centerYAnchor.constraint(equalTo: labelBackground.centerYAnchor),
            toggleSwitch.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            toggleSwitch.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -14),
            
            selectionIndicator.topAnchor.constraint(equalTo: labelBackground.bottomAnchor, constant: 4),
            selectionIndicator.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            selectionIndicator.widthAnchor.constraint(equalToConstant: 40),
            selectionIndicator.heightAnchor.constraint(equalToConstant: 2)
        ])
    }
    
    func configure(name: String, imageName: String, isOn: Bool = false) {
        sourceName = name
        sourceImageName = imageName
        nameLabel.text = name
        toggleSwitch.isOn = isOn
        
        contentView.backgroundColor = UIColor(white: 0.25, alpha: 1.0)
        contentView.alpha = 1.0
        contentView.transform = .identity
        
        imageView.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
        gradientLayer?.removeFromSuperlayer()
        
        let gradient = CAGradientLayer()
        gradient.frame = imageView.bounds
        gradient.cornerRadius = 14
        
        switch name {
        case "HDMI Cable":
            gradient.colors = [
                UIColor(red: 0.25, green: 0.35, blue: 0.85, alpha: 1.0).cgColor,
                UIColor(red: 0.12, green: 0.18, blue: 0.55, alpha: 1.0).cgColor
            ]
            addIcon(systemName: imageName.isEmpty ? "cable.connector" : imageName, pointSize: 65)
        case "Clickshare":
            gradient.colors = [
                UIColor(red: 0.28, green: 0.65, blue: 0.48, alpha: 1.0).cgColor,
                UIColor(red: 0.14, green: 0.45, blue: 0.28, alpha: 1.0).cgColor
            ]
            addIcon(systemName: imageName.isEmpty ? "rectangle.on.rectangle" : imageName, pointSize: 65)
        case "Apple TV":
            gradient.colors = [
                UIColor(red: 0.58, green: 0.48, blue: 0.38, alpha: 1.0).cgColor,
                UIColor(red: 0.38, green: 0.32, blue: 0.25, alpha: 1.0).cgColor
            ]
            addIcon(systemName: imageName.isEmpty ? "applelogo" : imageName, pointSize: 65)
        case "MTR":
            gradient.colors = [
                UIColor(red: 0.75, green: 0.42, blue: 0.28, alpha: 1.0).cgColor,
                UIColor(red: 0.55, green: 0.28, blue: 0.18, alpha: 1.0).cgColor
            ]
            addIcon(systemName: imageName.isEmpty ? "video.fill" : imageName, pointSize: 65)
        default:
            gradient.colors = [UIColor.darkGray.cgColor, UIColor.black.cgColor]
            addIcon(systemName: imageName.isEmpty ? "display" : imageName, pointSize: 65)
        }
        
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        
        imageView.layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient
        imageView.backgroundColor = .clear
        
        updateToggleGlow(isOn: isOn)
        updateDragCapability(isEnabled: isOn)
        
        contentView.layer.borderWidth = 1.5
        contentView.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowOffset = CGSize(width: 0, height: 4)
        contentView.layer.shadowRadius = 10
        contentView.layer.shadowOpacity = 0.6
    }
    
    private func addGradient(to view: UIView, colors: [UIColor]) {
        imageView.layer.sublayers?.forEach { layer in
            if layer is CAGradientLayer {
                layer.removeFromSuperlayer()
            }
        }
        
        gradientLayer?.removeFromSuperlayer()
        
        let gradient = CAGradientLayer()
        gradient.colors = colors.map { $0.cgColor }
        gradient.locations = [0.0, 1.0]
        gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        gradient.frame = view.bounds
        gradient.cornerRadius = 14
        
        view.layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient
    }
    
    private func addIcon(systemName: String, pointSize: CGFloat) {
        imageView.subviews.forEach { $0.removeFromSuperview() }
        
        let config = UIImage.SymbolConfiguration(pointSize: pointSize, weight: .light)
        let icon = UIImageView(image: UIImage(systemName: systemName, withConfiguration: config))
        icon.tintColor = .white
        icon.contentMode = .scaleAspectFit
        icon.alpha = 1.0
        
        icon.layer.shadowColor = UIColor.white.cgColor
        icon.layer.shadowRadius = 12
        icon.layer.shadowOpacity = 0.9
        icon.layer.shadowOffset = .zero
        
        imageView.addSubview(icon)
        icon.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 45),
            icon.heightAnchor.constraint(equalToConstant: 45)
        ])
        
        setNeedsLayout()
    }
    
    func updateDragCapability(isEnabled: Bool) {
        if let existingInteraction = dragInteraction {
            removeInteraction(existingInteraction)
            dragInteraction = nil
        }
        
        if isEnabled {
            let interaction = UIDragInteraction(delegate: self)
            interaction.isEnabled = true
            isUserInteractionEnabled = true
            addInteraction(interaction)
            dragInteraction = interaction
            
            addGlowEffect()
            
            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: [], animations: {
                self.contentView.transform = CGAffineTransform(scaleX: 1.02, y: 1.02)
            })
        } else {
            removeGlowEffect()
            
            UIView.animate(withDuration: 0.3) {
                self.contentView.transform = .identity
            }
        }
    }
    
    private func addGlowEffect() {
        glowLayer?.removeFromSuperlayer()
        
        let glow = CALayer()
        glow.frame = contentView.bounds
        glow.cornerRadius = contentView.layer.cornerRadius
        glow.borderWidth = 2.5
        glow.borderColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 0.8).cgColor
        glow.shadowColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 0.6).cgColor
        glow.shadowOffset = .zero
        glow.shadowRadius = 8
        glow.shadowOpacity = 1.0
        
        contentView.layer.insertSublayer(glow, at: 0)
        glowLayer = glow
        
        let animation = CABasicAnimation(keyPath: "shadowOpacity")
        animation.fromValue = 0.6
        animation.toValue = 1.0
        animation.duration = 1.0
        animation.repeatCount = .infinity
        animation.autoreverses = true
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        glow.add(animation, forKey: "glowPulse")
    }
    
    private func removeGlowEffect() {
        glowLayer?.removeFromSuperlayer()
        glowLayer = nil
    }
    
    func updateToggleGlow(isOn: Bool) {
        if isOn {
            toggleSwitch.layer.shadowColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0).cgColor
            toggleSwitch.layer.shadowOffset = .zero
            toggleSwitch.layer.shadowRadius = 8
            toggleSwitch.layer.shadowOpacity = 0.8
        } else {
            toggleSwitch.layer.shadowOpacity = 0
        }
    }
    
    func addSelectionGlow() {
        contentView.layer.masksToBounds = false
        
        selectionIndicator.isHidden = false
        
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
            self.contentView.layer.borderWidth = 3
            self.contentView.layer.borderColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0).cgColor
            self.contentView.layer.shadowColor = UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0).cgColor
            self.contentView.layer.shadowOffset = .zero
            self.contentView.layer.shadowRadius = 16
            self.contentView.layer.shadowOpacity = 0.8
            self.contentView.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
            self.contentView.alpha = 1.0
            self.selectionIndicator.alpha = 1.0
        })
        
        let pulseAnimation = CABasicAnimation(keyPath: "shadowRadius")
        pulseAnimation.fromValue = 12
        pulseAnimation.toValue = 20
        pulseAnimation.duration = 1.0
        pulseAnimation.repeatCount = .infinity
        pulseAnimation.autoreverses = true
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        contentView.layer.add(pulseAnimation, forKey: "selectionGlowPulse")
        
        let opacityPulse = CABasicAnimation(keyPath: "shadowOpacity")
        opacityPulse.fromValue = 0.7
        opacityPulse.toValue = 1.0
        opacityPulse.duration = 1.0
        opacityPulse.repeatCount = .infinity
        opacityPulse.autoreverses = true
        opacityPulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        contentView.layer.add(opacityPulse, forKey: "selectionOpacityPulse")
    }
    
    func removeSelectionGlow() {
        contentView.layer.removeAnimation(forKey: "selectionGlowPulse")
        contentView.layer.removeAnimation(forKey: "selectionOpacityPulse")
        
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
            self.contentView.layer.borderWidth = 1.5
            self.contentView.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
            self.contentView.layer.shadowColor = UIColor.black.cgColor
            self.contentView.layer.shadowOffset = CGSize(width: 0, height: 4)
            self.contentView.layer.shadowRadius = 12
            self.contentView.layer.shadowOpacity = 0.5
            self.contentView.transform = .identity
            self.contentView.alpha = 1.0
            self.selectionIndicator.alpha = 0.0
        }) { _ in
            self.selectionIndicator.isHidden = true
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseOut, animations: {
            self.contentView.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        })
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseOut, animations: {
            if self.toggleSwitch.isOn {
                self.contentView.transform = CGAffineTransform(scaleX: 1.02, y: 1.02)
            } else {
                self.contentView.transform = .identity
            }
        })
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseOut, animations: {
            if self.toggleSwitch.isOn {
                self.contentView.transform = CGAffineTransform(scaleX: 1.02, y: 1.02)
            } else {
                self.contentView.transform = .identity
            }
        })
    }
}

extension SourceCell: UIDragInteractionDelegate {
    func dragInteraction(_ interaction: UIDragInteraction, itemsForBeginning session: UIDragSession) -> [UIDragItem] {
        let sourceData = SourceData(name: sourceName, imageName: sourceImageName)
        guard let data = try? JSONEncoder().encode(sourceData),
              let jsonString = String(data: data, encoding: .utf8) else {
            return []
        }
        
        let itemProvider = NSItemProvider(object: jsonString as NSString)
        let dragItem = UIDragItem(itemProvider: itemProvider)
        
        let preview = UIDragPreview(view: self, parameters: UIDragPreviewParameters())
        dragItem.previewProvider = { preview }
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        UIView.animate(withDuration: 0.2) {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.alpha = 0.8
        }
        
        return [dragItem]
    }
    
    func dragInteraction(_ interaction: UIDragInteraction, session: UIDragSession, didEndWith operation: UIDropOperation) {
        UIView.animate(withDuration: 0.2) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }
    
    func dragInteraction(_ interaction: UIDragInteraction, previewForLifting item: UIDragItem, session: UIDropSession) -> UITargetedDragPreview? {
        let parameters = UIDragPreviewParameters()
        parameters.visiblePath = UIBezierPath(roundedRect: bounds, cornerRadius: contentView.layer.cornerRadius)
        parameters.backgroundColor = .clear
        
        let target = UIDragPreviewTarget(container: self, center: center)
        return UITargetedDragPreview(view: self, parameters: parameters, target: target)
    }
}

struct SourceData: Codable {
    let name: String
    let imageName: String
}
