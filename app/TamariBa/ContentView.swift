import SwiftUI

struct ContentView: View {
    var body: some View {
        PileMapView(room: .sample, nights: .sample)
    }
}

#if DEBUG
#Preview {
    ContentView()
}
#endif
