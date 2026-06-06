//
//  GTChatMessageCell.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 16/01/23.
//

import UIKit

class GTChatMessageCell: UICollectionViewCell {
    @IBOutlet weak var cellView: UIView!
    
    private var colors: [String] = ["#C7127E", "#2FA9EE", "#EE2F2F", "#F3B514"]
    private var sharedConstraints: [NSLayoutConstraint] = []
    
    let incommingMessageContainerView: UIView = {
        let view = UIView()
        view.tag = 12
        view.backgroundColor = .white
        view.layer.cornerRadius = 10
        view.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let outgoingMessageContainerView: UIView = {
        let view = UIView()
        view.tag = 13
        view.backgroundColor = UIColor(hex: getBackgroundColorGT())
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let leftVerticalLine: UIView = {
        let view = UIView()
        view.tag = 14
        view.backgroundColor = UIColor(hex: "#EAE1EB")
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let circle: CircleGT = {
        let view = CircleGT()
        view.tag = 15
        view.frame.size = CGSize(width: 40, height: 40)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let userNameLabel: UILabel = {
        let label = UILabel()
        label.tag = 16
        label.textColor = UIColor(hex: "#A092AB")
        label.font = UIFont.preferredFont(forTextStyle: .title3)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let messageInUserLanguageLabel: UILabel = {
        let label = UILabel()
        label.tag = 17
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        label.sizeToFit()
        label.textColor = UIColor(hex: getContentColorGT())
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let messageInEnglishLabel: UILabel = {
        let label = UILabel()
        label.tag = 18
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        label.sizeToFit()
        label.textColor = UIColor(hex: getContentColorGT())
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let userJoinedInConversationLabel: UILabel = {
        let label = UILabel()
        label.tag = 19
        label.textAlignment = .center
        label.textColor = UIColor(hex: "#A092AB")
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let divider: UIView = {
        let view = UIView()
        view.tag = 20
        view.backgroundColor = UIColor(hex: "#EAE1EB")
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let userLeftConversationTimeLabel: UILabel = {
        let label = UILabel()
        label.tag = 21
        label.textAlignment = .center
        label.textColor = UIColor(hex: "#A092AB")
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let userLeftConversationLabel: UILabel = {
        let label = UILabel()
        label.tag = 22
        label.textAlignment = .center
        label.textColor = UIColor(hex: "#A092AB")
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /*override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
       super.init(style: style, reuseIdentifier: "messageCell")
    }*/
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        cellView.backgroundColor = UIColor(hex: getBackgroundColorGT())
    }
    
    func setUpJoinStatusContainer(cellWidth: CGFloat?) {
        
        if let foundView = self.viewWithTag(19) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(20) {
            foundView.removeFromSuperview()
        }
        
        cellView.addSubview(userJoinedInConversationLabel)
        
        if !sharedConstraints.isEmpty {
            NSLayoutConstraint.deactivate(sharedConstraints)
            sharedConstraints.removeAll()
        }
        
        sharedConstraints.append(contentsOf: [
                
            userJoinedInConversationLabel.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 5),
            userJoinedInConversationLabel.centerXAnchor.constraint(equalTo: cellView.centerXAnchor),
            userJoinedInConversationLabel.widthAnchor.constraint(equalToConstant: cellWidth!),
            userJoinedInConversationLabel.heightAnchor.constraint(equalToConstant: 35),
            
            /*divider.topAnchor.constraint(equalTo: userJoinedInConversationLabel.bottomAnchor, constant: 10),
            divider.centerXAnchor.constraint(equalTo: cellView.centerXAnchor),
            divider.widthAnchor.constraint(equalToConstant: cellWidth!-20),
            divider.heightAnchor.constraint(equalToConstant: 1),*/
        ])
        
        NSLayoutConstraint.activate(sharedConstraints)
    }
    
    func setUpLeaveStatusContainer(cellWidth: CGFloat?) {
        
        if let foundView = self.viewWithTag(21) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(22) {
            foundView.removeFromSuperview()
        }
        
        cellView.addSubview(userLeftConversationTimeLabel)
        cellView.addSubview(userLeftConversationLabel)
        
        if !sharedConstraints.isEmpty {
            NSLayoutConstraint.deactivate(sharedConstraints)
            sharedConstraints.removeAll()
        }
        
        sharedConstraints.append(contentsOf: [
            userLeftConversationTimeLabel.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 5),
            userLeftConversationTimeLabel.centerXAnchor.constraint(equalTo: cellView.centerXAnchor),
            userLeftConversationTimeLabel.widthAnchor.constraint(equalToConstant: cellWidth!),
            userLeftConversationTimeLabel.heightAnchor.constraint(equalToConstant: 35),
            
            userLeftConversationLabel.topAnchor.constraint(equalTo: userLeftConversationTimeLabel.bottomAnchor, constant: 5),
            userLeftConversationLabel.centerXAnchor.constraint(equalTo: cellView.centerXAnchor),
            userLeftConversationLabel.widthAnchor.constraint(equalToConstant: cellWidth!),
            userLeftConversationLabel.heightAnchor.constraint(equalToConstant: 35),
        ])
        
        NSLayoutConstraint.activate(sharedConstraints)
    }
    
    func setUpIncommingMessageViews(cellWidth: CGFloat?, containerHeight: CGFloat?) {
        
        self.backgroundColor = UIColor(hex: getBackgroundColorGT())
        
        userNameLabel.text = ""
        messageInUserLanguageLabel.text = ""
        messageInEnglishLabel.text = ""
        
        if let foundView = self.viewWithTag(12) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(13) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(14) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(15) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(16) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(17) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(18) {
            foundView.removeFromSuperview()
        }
        
        cellView.addSubview(circle)
        cellView.addSubview(userNameLabel)
        cellView.addSubview(leftVerticalLine)
        cellView.addSubview(messageInUserLanguageLabel)
        cellView.addSubview(incommingMessageContainerView)
        incommingMessageContainerView.addSubview(messageInEnglishLabel)
        
        if !sharedConstraints.isEmpty {
            NSLayoutConstraint.deactivate(sharedConstraints)
            sharedConstraints.removeAll()
        }
        
        sharedConstraints.append(contentsOf: [
            circle.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 5),
            circle.leftAnchor.constraint(equalTo: cellView.leftAnchor, constant: 10.0),
            circle.widthAnchor.constraint(equalToConstant: 40),
            circle.heightAnchor.constraint(equalToConstant: 40),
            
            userNameLabel.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 15),
            userNameLabel.leftAnchor.constraint(equalTo: circle.rightAnchor, constant: 10.0),
            userNameLabel.widthAnchor.constraint(equalToConstant: cellWidth!-100),
            
            messageInUserLanguageLabel.topAnchor.constraint(equalTo: userNameLabel.bottomAnchor, constant: 10),
            messageInUserLanguageLabel.leftAnchor.constraint(equalTo: circle.rightAnchor, constant: 10.0),
            messageInUserLanguageLabel.widthAnchor.constraint(equalToConstant: cellWidth!-90),
            
            incommingMessageContainerView.topAnchor.constraint(equalTo: messageInUserLanguageLabel.bottomAnchor, constant: 10),
            incommingMessageContainerView.leftAnchor.constraint(equalTo: circle.rightAnchor, constant: 10.0),
            incommingMessageContainerView.widthAnchor.constraint(equalToConstant: cellWidth!-90),
            incommingMessageContainerView.heightAnchor.constraint(equalToConstant: containerHeight!+20),
            
            messageInEnglishLabel.leftAnchor.constraint(equalTo: incommingMessageContainerView.leftAnchor, constant: 10),
            messageInEnglishLabel.rightAnchor.constraint(equalTo: incommingMessageContainerView.rightAnchor, constant: -10),
            messageInEnglishLabel.centerYAnchor.constraint(equalTo: incommingMessageContainerView.centerYAnchor),
            
            leftVerticalLine.topAnchor.constraint(equalTo: circle.bottomAnchor, constant: 10),
            leftVerticalLine.leftAnchor.constraint(equalTo: circle.leftAnchor, constant: 20),
            leftVerticalLine.widthAnchor.constraint(equalToConstant: 1),
            leftVerticalLine.bottomAnchor.constraint(equalTo: incommingMessageContainerView.bottomAnchor),
        ])
        
        NSLayoutConstraint.activate(sharedConstraints)
    }
    
    func setUpOutgoingMessageViews(cellWidth: CGFloat?, containerHeight: CGFloat?) {
        
        self.backgroundColor = UIColor(hex: getBackgroundColorGT())
        
        userNameLabel.text = ""
        messageInUserLanguageLabel.text = ""
        messageInEnglishLabel.text = ""
        
        if let foundView = self.viewWithTag(12) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(13) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(14) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(15) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(16) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(17) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(18) {
            foundView.removeFromSuperview()
        }
        
        cellView.addSubview(circle)
        cellView.addSubview(userNameLabel)
        cellView.addSubview(leftVerticalLine)
        cellView.addSubview(messageInUserLanguageLabel)
        cellView.addSubview(outgoingMessageContainerView)
        outgoingMessageContainerView.addSubview(messageInEnglishLabel)
        
        if !sharedConstraints.isEmpty {
            NSLayoutConstraint.deactivate(sharedConstraints)
            sharedConstraints.removeAll()
        }
        
        sharedConstraints.append(contentsOf: [
            circle.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 5),
            circle.leftAnchor.constraint(equalTo: cellView.leftAnchor, constant: 15.0),
            circle.widthAnchor.constraint(equalToConstant: 40),
            circle.heightAnchor.constraint(equalToConstant: 40),
            
            userNameLabel.topAnchor.constraint(equalTo: cellView.topAnchor, constant: 15),
            userNameLabel.leftAnchor.constraint(equalTo: circle.rightAnchor, constant: 10.0),
            userNameLabel.widthAnchor.constraint(equalToConstant: cellWidth!-100),
            
            messageInUserLanguageLabel.topAnchor.constraint(equalTo: userNameLabel.bottomAnchor, constant: 10),
            messageInUserLanguageLabel.leftAnchor.constraint(equalTo: circle.rightAnchor, constant: 10.0),
            messageInUserLanguageLabel.widthAnchor.constraint(equalToConstant: cellWidth!-90),
            
            outgoingMessageContainerView.topAnchor.constraint(equalTo: messageInUserLanguageLabel.bottomAnchor, constant: 10),
            outgoingMessageContainerView.leftAnchor.constraint(equalTo: circle.rightAnchor, constant: 10.0),
            outgoingMessageContainerView.widthAnchor.constraint(equalToConstant: cellWidth!-90),
            outgoingMessageContainerView.heightAnchor.constraint(equalToConstant: containerHeight!+10),
            
            messageInEnglishLabel.leftAnchor.constraint(equalTo: outgoingMessageContainerView.leftAnchor, constant: 10),
            messageInEnglishLabel.rightAnchor.constraint(equalTo: outgoingMessageContainerView.rightAnchor, constant: -10),
            messageInEnglishLabel.centerYAnchor.constraint(equalTo: outgoingMessageContainerView.centerYAnchor),
            
            leftVerticalLine.topAnchor.constraint(equalTo: circle.bottomAnchor, constant: 10),
            leftVerticalLine.leftAnchor.constraint(equalTo: circle.leftAnchor, constant: 20),
            leftVerticalLine.widthAnchor.constraint(equalToConstant: 1),
            leftVerticalLine.bottomAnchor.constraint(equalTo: outgoingMessageContainerView.bottomAnchor),
        ])
        
        NSLayoutConstraint.activate(sharedConstraints)
    }
    
    func removeMessageContainer() {
        
        userNameLabel.text = ""
        messageInUserLanguageLabel.text = ""
        messageInEnglishLabel.text = ""
        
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
        
        if let foundView = self.viewWithTag(15) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(16) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(17) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(18) {
            foundView.removeFromSuperview()
        }
        
        if !sharedConstraints.isEmpty {
            NSLayoutConstraint.deactivate(sharedConstraints)
            sharedConstraints.removeAll()
        }
    }
    
    func removeJoinStatusContainer() {
        
        userJoinedInConversationLabel.text = ""
        
        if let foundView = self.viewWithTag(19) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(20) {
            foundView.removeFromSuperview()
        }
        
        if !sharedConstraints.isEmpty {
            NSLayoutConstraint.deactivate(sharedConstraints)
            sharedConstraints.removeAll()
        }
    }
    
    func removeLeaveStatusContainer() {
        
        userLeftConversationTimeLabel.text = ""
        userLeftConversationLabel.text = ""
        
        if let foundView = self.viewWithTag(21) {
            foundView.removeFromSuperview()
        }
        
        if let foundView = self.viewWithTag(22) {
            foundView.removeFromSuperview()
        }
        
        if !sharedConstraints.isEmpty {
            NSLayoutConstraint.deactivate(sharedConstraints)
            sharedConstraints.removeAll()
        }
    }
    
    func drawCircleChatMessage(circleText: String?, circleColor: String?) {
        
        circle.layer.cornerRadius = 20
        circle.layer.backgroundColor = UIColor(hex: circleColor!)?.cgColor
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
