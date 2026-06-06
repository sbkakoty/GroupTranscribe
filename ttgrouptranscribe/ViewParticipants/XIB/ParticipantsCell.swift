//
//  ParticipantsCell.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 09/12/22.
//

import UIKit

class ParticipantsCell: UITableViewCell {
    
    private var colors: [String] = ["#C7127E", "#2FA9EE", "#EE2F2F", "#F3B514"]
    
    let cellView: UIView = {
        let view = UIView()
        view.tag = 11
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let circle: CircleGT = {
        let view = CircleGT()
        view.tag = 12
        view.frame.size = CGSize(width: 40, height: 40)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let userNameLabel: UILabel = {
        let label = UILabel()
        label.tag = 13
        label.textAlignment = .left
        label.textColor = UIColor(hex: "#000000")
        label.font = UIFont.preferredFont(forTextStyle: .title2)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let statusLabel: UILabel = {
        let label = UILabel()
        label.tag = 14
        label.textAlignment = .right
        label.textColor = UIColor(hex: "#FF3B30")
        label.font = UIFont.preferredFont(forTextStyle: .title3)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    func setUpViewsViewParticipantsCell(cellWidth: CGFloat?) {
        
        userNameLabel.text = ""
        statusLabel.text = ""
        
        if let foundView = self.viewWithTag(11) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(12) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(13) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(14) {
            foundView.removeFromSuperview()
        }
        
        self.selectionStyle = .none
        
        self.addSubview(cellView)
        cellView.addSubview(circle)
        cellView.addSubview(userNameLabel)
        cellView.addSubview(statusLabel)
        
        cellView.topAnchor.constraint(equalTo: self.topAnchor, constant: 10).isActive = true
        cellView.leftAnchor.constraint(equalTo: self.leftAnchor).isActive = true
        cellView.widthAnchor.constraint(equalToConstant: cellWidth!).isActive = true
        cellView.heightAnchor.constraint(equalToConstant: self.bounds.height-10).isActive = true
        
        circle.centerYAnchor.constraint(equalTo: cellView.centerYAnchor).isActive = true
        circle.leftAnchor.constraint(equalTo: cellView.leftAnchor).isActive = true
        circle.widthAnchor.constraint(equalToConstant: 40).isActive = true
        circle.heightAnchor.constraint(equalToConstant: 40).isActive = true
        
        userNameLabel.centerYAnchor.constraint(equalTo: cellView.centerYAnchor).isActive = true
        userNameLabel.leftAnchor.constraint(equalTo: circle.rightAnchor, constant: 10.0).isActive = true
        userNameLabel.widthAnchor.constraint(equalToConstant: ((cellWidth!/4)*3)-50).isActive = true
        
        statusLabel.centerYAnchor.constraint(equalTo: cellView.centerYAnchor).isActive = true
        statusLabel.leftAnchor.constraint(equalTo: cellView.leftAnchor, constant: ((cellWidth!/4)*3)+10).isActive = true
        statusLabel.widthAnchor.constraint(equalToConstant: (cellWidth!/4)-50).isActive = true
    }
    
    func drawCircleViewParticipants(circleText: String?) {
        
        let circleColor = colors.randomElement()
        circle.layer.cornerRadius = 20
        circle.layer.backgroundColor = UIColor(hex: circleColor!)!.cgColor
        circle.drawAvatarCircle(rect: CGRect(origin: CGPoint.zero, size: CGSize(width: 40, height: 40)), color: UIColor(hex: circleColor!)!.cgColor, text: circleText!)
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    // we have to implement this initializer, but will only ever use this class programmatically
    required init?(coder aDecoder: NSCoder) {
       super.init(coder: aDecoder)
    }
}
