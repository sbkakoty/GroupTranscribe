//
//  GTUserData.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 02/12/22.
//

import Foundation

struct GTUserData {
    
    private let userDataKey = "userData"
    
    var name: String = ""
    var UUID: String = ""
    
    var hasAllDataFilled: Bool {
        return !name.isEmpty && !UUID.isEmpty
    }
    
    public init(){
        
        if let dictionary = UserDefaults.standard.dictionary(forKey: userDataKey) {
            
            name = dictionary["name"] as? String ?? ""
            UUID = dictionary["UUID"] as? String ?? ""
        }
    }
    
    public func saveData() {
        
        var dictionary : Dictionary = Dictionary<String, Any>()
        dictionary["name"] = name
        dictionary["UUID"] = UUID
        
        UserDefaults.standard.set(dictionary, forKey: userDataKey)
    }
    
}

