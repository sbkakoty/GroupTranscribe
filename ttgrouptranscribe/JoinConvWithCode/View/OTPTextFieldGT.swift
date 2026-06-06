//
//  OTPTextFieldGT.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 11/01/23.
//

import UIKit

class OTPTextFieldGT: UITextField {
    weak var previousTextField: OTPTextFieldGT?
    weak var nextTextField: OTPTextFieldGT?
    override public func deleteBackward(){
        text = ""
        previousTextField?.becomeFirstResponder()
    }
}
