//
//  CustomButton.swift
//  MOSS
//

import UIKit

/// UIButton with gradient color as background
open class GradientButton: UIButton {
    /// Init GradientView with full parameters
    /// - Parameters:
    ///   - colors: An optional array of UIColor for the gradient.
    ///   - locations: An optional array of Double defining the location of each gradient stop. Animatable.
    ///   - startPoint: The start point of the gradient when drawn in the layer’s coordinate space. Animatable. Default value is (0, 0.5).
    ///   - endPoint: The end point of the gradient when drawn in the layer’s coordinate space. Animatable. Default value is (1, 0.5).
    public init(colors: [UIColor]? = nil,
                locations: [Double]? = nil,
                startPoint: CGPoint? = CGPoint(x: 0, y: 0.5),
                endPoint: CGPoint? = CGPoint(x: 1, y: 0.5)) {
        super.init(frame: .zero)
        gradientLayer.colors = colors?.map { $0.cgColor }
        gradientLayer.locations = locations?.map { NSNumber(value: $0) }
        if let startPoint = startPoint { gradientLayer.startPoint = startPoint }
        if let endPoint = endPoint { gradientLayer.endPoint = endPoint }
    }

    override public class var layerClass: AnyClass { CAGradientLayer.self }

    /// `CAGradientLayer` type cast for the underlying `layer` property
    public var gradientLayer: CAGradientLayer { layer as! CAGradientLayer }
    // swiftlint:disable:previous force_cast

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError() }
}

open class CustomButton: GradientButton {
    // MARK: - Title Style
    public var titleFont: UIFont? {
        didSet {
            titleLabel?.font = titleFont
        }
    }
    public var titleColor: UIColor? {
        didSet {
            setTitleColor(titleColor, for: .normal)
        }
    }
    public var titleAlignment: NSTextAlignment = .center {
        didSet {
            titleLabel?.textAlignment = titleAlignment
        }
    }
    public var titleText: String? {
        didSet {
            setTitle(titleText, for: .normal)
        }
    }

    // MARK: - Image Style
    public var image: UIImage? {
        didSet {
            setImage(image, for: .normal)
            setImage(image, for: .highlighted)
        }
    }
    // MARK: - Button Style
    public var borderColor: UIColor? {
        didSet {
            layer.borderColor = borderColor?.cgColor
        }
    }
    public var borderWidth: CGFloat = 0 {
        didSet {
            layer.borderWidth = borderWidth
        }
    }
    public var cornerRadius: CGFloat = 0 {
        didSet {
            layer.cornerRadius = cornerRadius
            layer.masksToBounds = true
        }
    }

    public init() {
        super.init()
    }

    public init(image: UIImage) {
        super.init()
        setImage(image, for: .normal)
        setImage(image, for: .highlighted)
    }
}
