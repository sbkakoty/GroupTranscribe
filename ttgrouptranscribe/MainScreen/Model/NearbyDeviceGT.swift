//
//  NearbyDeviceGT.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 02/12/22.
//

import Foundation
import CoreBluetooth

class NearbyDeviceGT: NSObject {
    
    var peripheral : CBPeripheral
    var name : String
    var messages = Array<String>()
    
    init(peripheral: CBPeripheral, name:String) {
        self.peripheral = peripheral
        self.name = name
    }
}
