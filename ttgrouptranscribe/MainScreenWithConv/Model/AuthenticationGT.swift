//
//  AuthenticationGT.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 03/12/22.
//

import Foundation
import FirebaseAuth

class AuthenticationGT: NSObject {
    
    func signUp(emailAddress: String?, password: String?) {
        Auth.auth().createUser(withEmail: emailAddress!, password: password!)
    }
}
