//
//  GTConstants.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 02/12/22.
//

import UIKit
import CoreBluetooth

struct GTConstants {
    
    static let SERVICE_UUID = CBUUID(string: "4DF91029-B356-463E-9F48-BAB077BF3EF5")
    static let RX_UUID = CBUUID(string: "3B66D024-2336-4F22-A980-8095F4898C42")
    static let RX_PROPERTIES: CBCharacteristicProperties = .write
    static let RX_PERMISSIONS: CBAttributePermissions = .writeable
}
