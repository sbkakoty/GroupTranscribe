//
//  OTPStackViewGT.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 11/01/23.
//

import Foundation
import UIKit

protocol OTPDelegate: AnyObject {
    //always triggers when the OTP field is valid
    func didChangeValidityGT(isValid: Bool)
}


class OTPStackViewGT: UIStackView {
    
    //Customise the OTPField here
    let numberOfFields = 5
    var textFieldsCollection: [OTPTextFieldGT] = []
    weak var delegate: OTPDelegate?
    var showsWarningColor = false
    
    //Colors
    let inactiveFieldBorderColor = UIColor(white: 1, alpha: 0.3)
    let textBackgroundColor = UIColor(white: 1, alpha: 0.5)
    let activeFieldBorderColor = UIColor.white
    var remainingStrStack: [String] = []
    
    required init(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setUpOTPStackView()
        addOTPFields()
    }
    
    //Customisation and setting stackView
    private final func setUpOTPStackView() {
        self.backgroundColor = .clear
        self.isUserInteractionEnabled = true
        self.translatesAutoresizingMaskIntoConstraints = false
        self.contentMode = .center
        self.distribution = .fillEqually
        self.spacing = 10
    }
    
    //Adding each OTPfield to stack view
    private final func addOTPFields() {
        for index in 0..<numberOfFields{
            let field = OTPTextFieldGT()
            setupTextField(field)
            textFieldsCollection.append(field)
            //Adding a marker to previous field
            index != 0 ? (field.previousTextField = textFieldsCollection[index-1]) : (field.previousTextField = nil)
            //Adding a marker to next field for the field at index-1
            index != 0 ? (textFieldsCollection[index-1].nextTextField = field) : ()
        }
        //textFieldsCollection[0].becomeFirstResponder()
    }
    
    //Customisation and setting OTPTextFields
    private final func setupTextField(_ textField: OTPTextFieldGT){
        textField.delegate = self
        textField.translatesAutoresizingMaskIntoConstraints = false
        self.addArrangedSubview(textField)
        textField.centerYAnchor.constraint(equalTo: self.centerYAnchor).isActive = true
        textField.heightAnchor.constraint(equalToConstant: 60).isActive = true
        textField.widthAnchor.constraint(equalToConstant: 50).isActive = true
        textField.font = UIFont.preferredFont(forTextStyle: .title1).boldFont()
        textField.textColor = UIColor(hex: "#000000")
        textField.textAlignment = .center
        textField.frame.size = CGSize(width: 50, height: 60)
        textField.layer.borderColor = UIColor(hex: "#A092AB")?.cgColor
        textField.layer.borderWidth = 1
        textField.keyboardType = .alphabet
        textField.autocorrectionType = .yes
        textField.textContentType = .oneTimeCode
    }
    
    //checks if all the OTPfields are filled
    private final func checkForValidity(){
        for fields in textFieldsCollection{
            if (fields.text == ""){
                delegate?.didChangeValidityGT(isValid: false)
                return
            }
        }
        delegate?.didChangeValidityGT(isValid: true)
    }
    
    //gives the OTP text
    final func getOneTimePass() -> String {
        var OTP = ""
        for textField in textFieldsCollection{
            OTP += textField.text ?? ""
        }
        return OTP
    }

    //set isWarningColor true for using it as a warning color
    final func setAllFieldColor(isWarningColor: Bool = false, color: UIColor){
        for textField in textFieldsCollection{
            textField.layer.borderColor = color.cgColor
        }
        showsWarningColor = isWarningColor
    }
    
    //autofill textfield starting from first
    private final func autoFillTextField(with string: String) {
        remainingStrStack = string.reversed().compactMap{String($0)}
        for textField in textFieldsCollection {
            if let charToAdd = remainingStrStack.popLast() {
                textField.text = String(charToAdd)
            } else {
                break
            }
        }
        checkForValidity()
        remainingStrStack = []
    }
    
}

//MARK: - TextField Handling
extension OTPStackViewGT: UITextFieldDelegate {
        
    func textFieldDidBeginEditing(_ textField: UITextField) {
        /*if showsWarningColor {
            setAllFieldColor(color: inactiveFieldBorderColor)
            showsWarningColor = false
        }
        textField.layer.borderColor = activeFieldBorderColor.cgColor*/
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        checkForValidity()
        //textField.layer.borderColor = inactiveFieldBorderColor.cgColor
    }
    
    //switches between OTPTextfields
    func textField(_ textField: UITextField, shouldChangeCharactersIn range:NSRange,
                   replacementString string: String) -> Bool {
        guard let textField = textField as? OTPTextFieldGT else { return true }
        if string.count > 1 {
            textField.resignFirstResponder()
            autoFillTextField(with: string.uppercased())
            return false
        } else {
            if (range.length == 0){
                if textField.nextTextField == nil {
                    textField.text? = string.uppercased()
                    textField.resignFirstResponder()
                }else{
                    textField.text? = string.uppercased()
                    textField.nextTextField?.becomeFirstResponder()
                }
                return false
            }
            return true
        }
    }
    
}

