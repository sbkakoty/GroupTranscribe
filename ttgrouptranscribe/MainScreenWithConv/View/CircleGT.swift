//
//  CircleGT.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 03/12/22.
//

import UIKit
@IBDesignable
class CircleGT: UIView {

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
    }
    
    internal func drawAvatarCircle(rect: CGRect, color: CGColor, text: String) {
        
        if let foundView = viewWithTag(100) {
            foundView.removeFromSuperview()
        }
        let label = UILabel(frame: rect)
        label.tag = 100
        label.textColor = .white
        label.text = text
        label.textAlignment = .center
        label.font = UIFont.preferredFont(forTextStyle: .title3).boldFont()
        addSubview(label)
    }
}
