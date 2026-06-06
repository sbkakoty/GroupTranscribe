//
//  UIViewController+Extn.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 20/01/23.
//

import UIKit

@nonobjc extension UIViewController {
    
    func addChildViewController(_ child: UIViewController, frame: CGRect? = nil) {
        addChild(child)

        if let frame = frame {
            child.view.frame = frame
        }

        view.addSubview(child.view)
        child.didMove(toParent: self)
    }

    func removeFromParentViewController() {
        willMove(toParent: nil)
        view.removeFromSuperview()
        removeFromParent()
    }
    
    func removeTopChildViewController(){
         if self.children.count > 0{
             let viewControllers:[UIViewController] = self.children
                viewControllers.last?.willMove(toParent: nil)
                viewControllers.last?.removeFromParent()
                viewControllers.last?.view.removeFromSuperview()
         }
     }
}
