import Foundation
import UIKit

private final class EyeChartResourceToken {}

public enum EyeChartResourceBundle {
    public static let bundle: Bundle = {
        #if SWIFT_PACKAGE
        return Bundle.module
        #else
        let frameworkBundle = Bundle(for: EyeChartResourceToken.self)
        if let nestedURL = frameworkBundle.url(forResource: "THLEyeChartFrameworkResources", withExtension: "bundle"),
           let nestedBundle = Bundle(url: nestedURL) {
            return nestedBundle
        }
        return frameworkBundle
        #endif
    }()

    public static func image(named name: String) -> UIImage? {
        if let mainImage = UIImage(named: name, in: .main, compatibleWith: nil) {
            return mainImage
        }
        return UIImage(named: name, in: bundle, compatibleWith: nil)
    }
}
