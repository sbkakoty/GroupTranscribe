//
//  HelperGT.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 29/11/22.
//

import UIKit

func getViewRelativeHeight(_ size: CGFloat) -> CGFloat {
    return (size * (CGFloat(UIScreen.main.bounds.height) / 812.0)) * 0.97
}

func getViewRelativeWidth(_ size: CGFloat) -> CGFloat {
    return size * (CGFloat(UIScreen.main.bounds.width) / 375.0)
}

func getBackgroundColorGT()-> String{
    
    let preferences = UserDefaults.standard
    let themeColorKey = "themeColor"
    
    let themeColor = preferences.string(forKey: themeColorKey)
    return themeColor ?? "#F7F3FA";
}

func setBackgroundColorGT(themeColor: String){
    
    let preferences = UserDefaults.standard
    
    let themeColorKey = "themeColor"
    preferences.set(themeColor, forKey: themeColorKey)
    
    preferences.synchronize()
}

func getMenuBackColorGT()-> String{
    
    let preferences = UserDefaults.standard
    let menuBackColorKey = "menuBackColor"
    
    let menuBackColor = preferences.string(forKey: menuBackColorKey)
    return menuBackColor ?? "#474747";
}

func setMenuBackColorGT(menuBackColor: String){
    
    let preferences = UserDefaults.standard
    
    let menuBackColorKey = "menuBackColor"
    preferences.set(menuBackColor, forKey: menuBackColorKey)
    
    preferences.synchronize()
}

func getContentColorGT()-> String {
    
    let preferences = UserDefaults.standard
    let contentColorKey = "contentColor"
    
    let contentColor = preferences.string(forKey: contentColorKey)
    return contentColor ?? "#000000";
}

func setContentColorGT(contentColor: String){
    
    let preferences = UserDefaults.standard
    
    let contentColorKey = "contentColor"
    preferences.set(contentColor, forKey: contentColorKey)
    
    preferences.synchronize()
}

func getLanguageGT()-> String{
    
    let preferences = UserDefaults.standard
    let languageCodeKey = "languageCode"
    
    let languageCode = preferences.string(forKey: languageCodeKey)
    return languageCode ?? "";
}

func setLanguageGT(languageCode: String){
    
    let preferences = UserDefaults.standard
    
    let languageCodeKey = "languageCode"
    preferences.set(languageCode, forKey: languageCodeKey)
    
    preferences.synchronize()
}

func getLanguageNameGT()-> String{
    
    let preferences = UserDefaults.standard
    let languageNameKey = "languageName"
    
    let languageName = preferences.string(forKey: languageNameKey)
    return languageName ?? "";
}

func setLanguageNameGT(languageName: String){
    
    let preferences = UserDefaults.standard
    
    let languageNameKey = "languageName"
    preferences.set(languageName, forKey: languageNameKey)
    
    preferences.synchronize()
}

func getUserNameGT()-> String{
    
    let preferences = UserDefaults.standard
    let userNameKey = "userName"
    
    let userName = preferences.string(forKey: userNameKey)
    return userName ?? "";
}

func setUserNameGT(userName: String){
    
    let preferences = UserDefaults.standard
    
    let userNameKey = "userName"
    preferences.set(userName, forKey: userNameKey)
    
    preferences.synchronize()
}

func getUUIDGT()-> String{
    
    let preferences = UserDefaults.standard
    let UUIDKey = "UUID"
    
    let UUID = preferences.string(forKey: UUIDKey)
    return UUID ?? "";
}

func setUUIDGT(UUID: String){
    
    let preferences = UserDefaults.standard
    
    let UUIDKey = "UUID"
    preferences.set(UUID, forKey: UUIDKey)
    
    preferences.synchronize()
}

func getConversationCodeGT()-> String{
    
    let preferences = UserDefaults.standard
    let conversationCodeKey = "conversationCode"
    
    let conversationCode = preferences.string(forKey: conversationCodeKey)
    return conversationCode ?? "";
}

func setConversationCodeGT(conversationCode: String){
    
    let preferences = UserDefaults.standard
    
    let conversationCodeKey = "conversationCode"
    preferences.set(conversationCode, forKey: conversationCodeKey)
    
    preferences.synchronize()
}

func randomStringGT(length: Int) -> String {
    let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    return String((0..<length).map{ _ in letters.randomElement()! })
}

func randomColorsGT(size: Int, colorSets: [String]) -> [String] {
    
    var randomColors = Set<String>()
    while randomColors.count < size {
        let randomColor = colorSets.randomElement()
        randomColors.insert(randomColor!)
    }
    
    return Array(randomColors)
}

func convertSecondsToHoursMinutesSeconds(_ seconds: Int) -> (Int, Int, Int) {
    return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
}

func heightForViewGT(text:String, font:UIFont, width:CGFloat) -> CGFloat{
    let label:UILabel = UILabel(frame: CGRect(x: 0, y: 0, width: width, height: CGFloat.greatestFiniteMagnitude))
    label.numberOfLines = 0
    label.lineBreakMode = .byWordWrapping
    label.font = font
    label.text = text
    label.sizeToFit()
    return label.frame.height
}
