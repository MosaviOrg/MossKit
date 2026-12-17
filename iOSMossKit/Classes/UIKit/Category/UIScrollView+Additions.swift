//
//  UIScrollView+Additions.swift
//  MOSS
//

import UIKit

public extension UIScrollView {
    func scrollToTop(animated: Bool) {
        setOffsetY(0, animated: animated)
    }

    func scrollToBottom(animated: Bool) {
        let viewHeight = self.frame.size.height
        if self.contentSize.height > viewHeight {
            let offsetY = self.contentSize.height - viewHeight
            setOffsetY(offsetY, animated: animated)
        }
    }

    private func setOffsetY(_ offsetY: CGFloat, animated: Bool) {
        let offset = CGPoint(x: self.contentOffset.x, y: offsetY)
        self.setContentOffset(offset, animated: animated)
    }
}
