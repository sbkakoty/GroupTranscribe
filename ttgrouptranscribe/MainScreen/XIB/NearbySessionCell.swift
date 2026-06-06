//
//  NearbySessionCell.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 02/12/22.
//

import UIKit

class NearbySessionCell: UITableViewCell {

    @IBOutlet weak var labelName: UILabel!
    @IBOutlet weak var imageViewSession: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        labelName.font = UIFont.preferredFont(forTextStyle: .title1)
        labelName.textColor = UIColor(hex: getContentColorGT())
        labelName.textAlignment = .left
        labelName.adjustsFontForContentSizeCategory = false
        self.backgroundColor = UIColor.white
    }
}
