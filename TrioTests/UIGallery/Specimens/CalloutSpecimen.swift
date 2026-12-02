import SwiftUI

/// GALLERY: callout
///
/// Source: `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiSensorPlacementView.swift`
/// (`CalloutKind` note and caution, `callout`, `bullet`).
///
/// Tier: B - private members of `SyaiSensorPlacementView`, recomposed in
/// `SyaiCallout` with the same colours, corners and typography.
///
/// The point of showing it alone: G7, AccuChek and Eversense all draw a tinted
/// note box with an icon and a bulleted body, so the box is a candidate while
/// the copy and the colour choice stay local.
struct CalloutSpecimen: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SyaiCallout(kind: .note, title: "Note") {
                SyaiBullet(text: "Wash your hands and let the skin dry completely before applying the sensor.")
                SyaiBullet(text: "Apply to the back of the upper arm, away from muscle and from where clothing rubs.")
            }

            SyaiCallout(kind: .caution, title: "Caution") {
                SyaiBullet(text: "Do not apply over a site that is bruised, scarred or recently injected.")
                SyaiBullet(text: "The sensor is not water-resistant for the first hour after application.", indented: true)
            }
        }
    }
}
