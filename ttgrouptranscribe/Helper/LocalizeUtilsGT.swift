//
//  LocalizeUtilsGT.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 30/11/22.
//

import UIKit

class LocalizeUtilsGT: NSObject {
    
    static let defaultLocalizer = LocalizeUtilsGT()
    var appbundle = Bundle.main
    
    func setSelectedLanguage(lang: String) {
        guard let langPath = Bundle.main.path(forResource: lang, ofType: "lproj") else {
            appbundle = Bundle.main
            return
        }
        appbundle = Bundle(path: langPath)!
    }
    
    func stringForKey(key: String) -> String {
        return appbundle.localizedString(forKey: key, value: "", table: nil)
    }
}

