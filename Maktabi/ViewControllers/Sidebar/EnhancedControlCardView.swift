//
//  EnhancedControlCardView.swift
//  Maktabi
//
//  Created by Reham Khalil on 26/12/2025.
//

import UIKit

class ControlCardView: UIView {
    
    private let titleLabel = UILabel()
    private let statusLabel = UILabel()
    private let borderView = UIView()
    
    var slider: UISlider?
    var colorButtons: UIStackView?
    var colorButtonViews: [UIView] = []
    var dropdownButton: UIButton?
    
    private var isActive: Bool
    private var isCompactMode: Bool = false
    var currentColor: UIColor = .green
    
    init(title: String, status: String, isActive: Bool, hasSlider: Bool = false, hasColorButtons: Bool = false, hasDropdown: Bool = false) {
        self.isActive = isActive
        super.init(frame: .zero)
        
        titleLabel.text = title
        statusLabel.text = status
        
        setupUI()
        
        if hasSlider {
            addSlider()
        }
        if hasColorButtons {
            addColorButtons()
        }
        if hasDropdown {
            addDropdown()
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 1.0)
        layer.cornerRadius = 12
        
        borderView.backgroundColor = .clear
        borderView.layer.cornerRadius = 12
        borderView.layer.borderWidth = 2
        borderView.layer.borderColor = isActive ?
            UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0).cgColor :
            UIColor(red: 1.0, green: 0.23, blue: 0.19, alpha: 1.0).cgColor
        
        addSubview(borderView)
        borderView.translatesAutoresizingMaskIntoConstraints = false
        
        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 2
        
        statusLabel.font = .systemFont(ofSize: 13, weight: .regular)
        statusLabel.textColor = UIColor(red: 0.56, green: 0.56, blue: 0.58, alpha: 1.0)
        
        NSLayoutConstraint.activate([
            borderView.topAnchor.constraint(equalTo: topAnchor),
            borderView.leadingAnchor.constraint(equalTo: leadingAnchor),
            borderView.trailingAnchor.constraint(equalTo: trailingAnchor),
            borderView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    private func addSlider() {
        slider = UISlider()
        slider?.minimumValue = 0
        slider?.maximumValue = 100
        slider?.value = 100
        slider?.minimumTrackTintColor = UIColor(red: 0.0, green: 0.48, blue: 1.0, alpha: 1.0)
        slider?.maximumTrackTintColor = UIColor(white: 0.3, alpha: 1.0)
        slider?.thumbTintColor = .white
    }
    
    private func addColorButtons() {
        let colors: [UIColor] = [
            .yellow,
            .red,
            UIColor(red: 0.0, green: 0.0, blue: 1.0, alpha: 1.0),
            UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0)
        ]
        
        var buttons: [UIView] = []
        for (index, color) in colors.enumerated() {
            let button = UIView()
            button.backgroundColor = color
            button.layer.cornerRadius = 15
            button.layer.borderWidth = 0
            button.tag = index
            button.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                button.widthAnchor.constraint(equalToConstant: 30),
                button.heightAnchor.constraint(equalToConstant: 30)
            ])
            
            buttons.append(button)
            colorButtonViews.append(button)
        }
        
        colorButtons = UIStackView(arrangedSubviews: buttons)
        colorButtons?.axis = .horizontal
        colorButtons?.spacing = 12
        colorButtons?.distribution = .fillEqually
    }
    
    private func addDropdown() {
        dropdownButton = UIButton(type: .system)
        dropdownButton?.setTitle("No Active Window", for: .normal)
        dropdownButton?.titleLabel?.textColor = UIColor(red: 0.56, green: 0.56, blue: 0.58, alpha: 1.0)
        dropdownButton?.titleLabel?.font = .systemFont(ofSize: 14)
        dropdownButton?.contentHorizontalAlignment = .left
        dropdownButton?.backgroundColor = UIColor(white: 0.15, alpha: 1.0)
        dropdownButton?.layer.cornerRadius = 8
        dropdownButton?.layer.borderWidth = 1
        dropdownButton?.layer.borderColor = UIColor(white: 0.25, alpha: 1.0).cgColor
        if #available(iOS 15.0, *) {
            var config = UIButton.Configuration.plain()
            config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12)
            dropdownButton?.configuration = config
        } else {
            dropdownButton?.contentEdgeInsets = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        }
        
        let arrow = UIImageView(image: UIImage(systemName: "chevron.down"))
        arrow.tintColor = UIColor(red: 0.56, green: 0.56, blue: 0.58, alpha: 1.0)
        dropdownButton?.addSubview(arrow)
        arrow.translatesAutoresizingMaskIntoConstraints = false
        
        if let btn = dropdownButton {
            NSLayoutConstraint.activate([
                arrow.trailingAnchor.constraint(equalTo: btn.trailingAnchor, constant: -12),
                arrow.centerYAnchor.constraint(equalTo: btn.centerYAnchor)
            ])
        }
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        var yOffset: CGFloat = 8
        
        if titleLabel.superview == nil {
            addSubview(titleLabel)
        }
        
        if isCompactMode {
            titleLabel.frame = CGRect(x: 8, y: yOffset, width: bounds.width - 16, height: 32)
            yOffset += 36
            
            if statusLabel.superview == nil {
                addSubview(statusLabel)
            }
            statusLabel.frame = CGRect(x: 8, y: yOffset, width: bounds.width - 16, height: 16)
            yOffset += 20
        } else {
            titleLabel.frame = CGRect(x: 16, y: yOffset, width: bounds.width - 32, height: 40)
            yOffset += 45
            
            if statusLabel.superview == nil {
                addSubview(statusLabel)
            }
            statusLabel.frame = CGRect(x: 16, y: yOffset, width: bounds.width - 32, height: 20)
            yOffset += 30
        }
        
        if let colorButtons = colorButtons, colorButtons.superview == nil {
            addSubview(colorButtons)
            colorButtons.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                colorButtons.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 12),
                colorButtons.centerXAnchor.constraint(equalTo: centerXAnchor),
                colorButtons.heightAnchor.constraint(equalToConstant: 30)
            ])
        }
        
        if colorButtons != nil {
            yOffset += 50
        }
        
        if let slider = slider, slider.superview == nil {
            addSubview(slider)
            slider.translatesAutoresizingMaskIntoConstraints = false
            
            let topConstraint = colorButtons != nil ?
                slider.topAnchor.constraint(equalTo: colorButtons!.bottomAnchor, constant: 12) :
                slider.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 12)
            
            NSLayoutConstraint.activate([
                topConstraint,
                slider.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
                slider.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
                slider.heightAnchor.constraint(equalToConstant: 30)
            ])
        }
        
        if slider != nil {
            yOffset += 42
        }
        
        if let dropdown = dropdownButton, dropdown.superview == nil {
            addSubview(dropdown)
            dropdown.translatesAutoresizingMaskIntoConstraints = false
            
            let topConstraint = slider != nil ?
                dropdown.topAnchor.constraint(equalTo: slider!.bottomAnchor, constant: 12) :
                dropdown.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 12)
            
            NSLayoutConstraint.activate([
                topConstraint,
                dropdown.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
                dropdown.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
                dropdown.heightAnchor.constraint(equalToConstant: 44)
            ])
        }
        
        if dropdownButton != nil {
            yOffset += 56
        }

        let minHeight = yOffset + 16
        if let existingHeightConstraint = constraints.first(where: { $0.firstAttribute == .height && $0.firstItem === self }) {
            existingHeightConstraint.constant = minHeight
        } else {
            NSLayoutConstraint.activate([
                heightAnchor.constraint(greaterThanOrEqualToConstant: minHeight)
            ])
        }
    }
    
    func updateStatus(_ text: String) {
        statusLabel.text = text
    }
    
    func updateStatus(_ text: String, compact: Bool) {
        if compact {
            let simplified = simplifyStatus(text)
            statusLabel.text = simplified
        } else {
            statusLabel.text = text
        }
    }
    
    private func simplifyStatus(_ text: String) -> String {
        if text.contains("ON") {
            return "ON"
        } else if text.contains("OFF") {
            return "OFF"
        } else if text.contains("%") {
            let components = text.components(separatedBy: " - ")
            if let percentage = components.first {
                return percentage
            }
        }
        return text
    }
    
    func updateActiveState(_ active: Bool) {
        isActive = active
        borderView.layer.borderColor = active ?
            UIColor(red: 0.0, green: 1.0, blue: 0.0, alpha: 1.0).cgColor :
            UIColor(red: 1.0, green: 0.23, blue: 0.19, alpha: 1.0).cgColor
    }
    
    func selectColorButton(at index: Int) {
        for button in colorButtonViews {
            button.layer.borderWidth = 0
            button.transform = .identity
        }
        
        if index >= 0 && index < colorButtonViews.count {
            let selectedButton = colorButtonViews[index]
            selectedButton.layer.borderWidth = 3
            selectedButton.layer.borderColor = UIColor.white.cgColor
            selectedButton.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
            
            currentColor = selectedButton.backgroundColor ?? .green
        }
    }
    
    func getSelectedColorIndex() -> Int? {
        for (index, button) in colorButtonViews.enumerated() {
            if button.layer.borderWidth > 0 {
                return index
            }
        }
        return nil
    }
    
    func setCompactMode(_ compact: Bool) {
        isCompactMode = compact
        
        if compact {
            titleLabel.font = .systemFont(ofSize: 11, weight: .semibold)
            titleLabel.numberOfLines = 2
            titleLabel.textAlignment = .center
            
            statusLabel.isHidden = false
            statusLabel.font = .systemFont(ofSize: 10, weight: .regular)
            statusLabel.textAlignment = .center
            
            slider?.isHidden = true
            colorButtons?.isHidden = true
            dropdownButton?.isHidden = true
        } else {
            titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
            titleLabel.numberOfLines = 2
            titleLabel.textAlignment = .left
            
            statusLabel.isHidden = false
            statusLabel.font = .systemFont(ofSize: 13, weight: .regular)
            statusLabel.textAlignment = .left
            
            slider?.isHidden = false
            colorButtons?.isHidden = false
            dropdownButton?.isHidden = false
        }
        
        setNeedsLayout()
        layoutIfNeeded()
    }
}
