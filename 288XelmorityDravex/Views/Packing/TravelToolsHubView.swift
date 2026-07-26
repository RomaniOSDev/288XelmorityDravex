import SwiftUI

struct TravelToolsHubView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var segment = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Section", selection: $segment) {
                    Text("Packing").tag(0)
                    Text("Reference").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 12)
                .onChange(of: segment) { value in
                    HapticService.light()
                    store.setLastVisitedSection(value == 0 ? "packing" : "reference")
                }

                Group {
                    if segment == 0 {
                        PackingManagerView()
                    } else {
                        TravelReferenceView()
                    }
                }
            }
            .navigationTitle(segment == 0 ? "Packing Manager" : "Travel Reference")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppSurface"), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .screenBackground()
            .onAppear {
                if store.lastVisitedSection == "reference" {
                    segment = 1
                }
            }
        }
    }
}
