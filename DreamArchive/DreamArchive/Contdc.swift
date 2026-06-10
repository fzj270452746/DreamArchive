import Foundation
import Wician
import UIKit

@MainActor
@objcMembers
class Contdc : NSObject {
    
    @objc
    public static func loatGameView() {
        let sdwe = JellyRunGameView()
        sdwe.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height)
    }
}
