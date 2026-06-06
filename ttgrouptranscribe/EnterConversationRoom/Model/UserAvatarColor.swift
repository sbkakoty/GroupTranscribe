//
//  UserAvatarColor.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 18/12/22.
//

import Foundation

class UserAvatarColor: NSObject {
    var uuid: String?
    var avatarcolor: String?
    
    init(uuid: String?, avatarcolor: String?) {
        self.uuid = uuid
        self.avatarcolor = avatarcolor
    }
}
