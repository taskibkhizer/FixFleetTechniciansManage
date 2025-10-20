
import SwiftUI

@available(iOS 14.0, *)
struct FortiKeyLaunchView: View {
    @StateObject private var handler = FortiKeyManager()
    @State private var verifiedURL: URL?
    @State private var isLoading = true
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea(.all)
            if verifiedURL == nil && !isLoading {
                DashboardView().ignoresSafeArea()
            }
            if let url = verifiedURL {
                FortiKeyWebView(url: url, isLoading: $isLoading)
                    .edgesIgnoringSafeArea(.all)
                    .statusBar(hidden: true)
            }
            if isLoading {
                Color.black
                    .edgesIgnoringSafeArea(.all)
                    .overlay(
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.8)
                    )
            }
        }
        .onReceive(handler.$processStatus) { state in
            switch state {
            case .validating:
                isLoading = true
            case .approved(_, let url):
                verifiedURL = url
                isLoading = false
            case .localAccess:
                verifiedURL = nil
                isLoading = false
            case .idle:
                break
            }
        }
        .onAppear {
            isLoading = true
            handler.startValidation()
        }
    }
}
