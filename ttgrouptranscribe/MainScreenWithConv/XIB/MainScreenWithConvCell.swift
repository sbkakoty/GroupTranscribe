//
//  MainScreenWithConvCell.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 04/12/22.
//

import UIKit

class MainScreenWithConvCell: UICollectionViewCell {
    @IBOutlet weak var cellView: UIView!
    
    let dateLabel: UILabel = {
        let label = UILabel()
        label.tag = 11
        label.numberOfLines = 2
        label.lineBreakMode = .byWordWrapping
        label.sizeToFit()
        label.textColor = UIColor(hex: "#999999", alpha: 0.7)
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let userNameLabel: UILabel = {
        let label:UILabel = UILabel()
        label.tag = 12
        label.numberOfLines = 5
        label.lineBreakMode = .byWordWrapping
        label.sizeToFit()
        label.textColor = UIColor(hex: "#000000")
        label.font = UIFont.preferredFont(forTextStyle: .title3)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    override func prepareForReuse() {
        
        dateLabel.text = ""
        userNameLabel.text = ""
        clearSubviews()
        
        super.prepareForReuse()
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        cellView.backgroundColor = UIColor(hex: "#FFFFFF")!
        cellView.translatesAutoresizingMaskIntoConstraints = false
        cellView.layer.borderColor = UIColor(hex: "#F8EEFF")?.cgColor
        cellView.layer.cornerRadius = 20.0
        cellView.layer.shadowColor = UIColor.gray.cgColor
        cellView.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
        cellView.layer.shadowRadius = 10.0
        cellView.layer.shadowOpacity = 0.1
    }
    
    func setUpViewsMainScreenVCCell() {
        
        cellView.addSubview(dateLabel)
        cellView.addSubview(userNameLabel)
        
        dateLabel.topAnchor.constraint(equalTo: self.topAnchor, constant: 80).isActive = true
        dateLabel.leftAnchor.constraint(equalTo: self.leftAnchor, constant: 20.0).isActive = true
        dateLabel.widthAnchor.constraint(equalToConstant: self.bounds.width-35).isActive = true
        userNameLabel.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 15).isActive = true
        userNameLabel.leftAnchor.constraint(equalTo: self.leftAnchor, constant: 20.0).isActive = true
        userNameLabel.widthAnchor.constraint(equalToConstant: self.bounds.width-35).isActive = true
    }
    
    func setDataMainscreenVC(dateText: String?, userNameText: String?) {
        
        dateLabel.text = dateText!
        userNameLabel.text = userNameText!
    }
    
    func drawCircleMainScreen(circleColor: [String], circleText: [String]) {
        
        var xPos: CGFloat = 10
        
        for i in 0..<circleText.count {
            
            let circle1 = CircleGT(frame: CGRect(x: xPos, y: 10, width: 43, height: 43))
            circle1.layer.cornerRadius = 43/2
            circle1.layer.backgroundColor = UIColor(hex: circleColor[i])!.cgColor
            circle1.drawAvatarCircle(rect: CGRect(origin: CGPoint.zero, size: CGSize(width: 43, height: 43)), color: UIColor(hex: circleColor[i])!.cgColor, text: circleText[i])
            cellView.addSubview(circle1)
            xPos += 33
        }
    }
    
    func clearSubviews()
    {
        for subview in cellView.subviews {
            subview.removeFromSuperview()
        }
        cellView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
    }
    
    required init?(coder aDecoder: NSCoder) {
       super.init(coder: aDecoder)
    }
}
