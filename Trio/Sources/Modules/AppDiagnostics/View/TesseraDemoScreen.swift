import SwiftUI

/// The TesseraUI demo surface, reachable from App Diagnostics.
///
/// It is a demo, not a feature: it renders TesseraUI's real
/// `DeviceStatusSection` - through `DeviceStatusSectionGallery`, which is where
/// the TesseraUI import lives - with SyaiKit-shaped data, so the component can
/// be seen running inside the app rather than only in a test gallery.
///
/// It is deleted when the kits adopt the components in place. The destructive
/// row on the expired specimen is inert here: it shows the slot, it does not
/// end a sensor.
struct TesseraDemoScreen: View {
    var body: some View {
        ScrollView {
            TesseraDemoContent()
        }
        .navigationTitle(String(localized: "TesseraUI demo", comment: "App Diagnostics: TesseraUI demo screen title"))
    }
}

/// What the demo screen scrolls: the explanation, then the three specimens.
///
/// Split out from the `ScrollView` so a snapshot can render the whole of it: a
/// scroll view is greedy in height, so photographing the screen itself would
/// capture only the first viewport.
struct TesseraDemoContent: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text(
                String(
                    localized: "A demo of the TesseraUI device status composite, rendering SyaiKit-shaped data: a healthy sensor with every slot filled, an expired sensor with the destructive end action, and a state with no slots at all. This screen is deleted when the kits adopt the components in place.",
                    comment: "App Diagnostics: TesseraUI demo screen explanation"
                )
            )
            .font(.footnote)
            .foregroundColor(.secondary)

            DeviceStatusSectionGallery()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .systemGroupedBackground))
    }
}
