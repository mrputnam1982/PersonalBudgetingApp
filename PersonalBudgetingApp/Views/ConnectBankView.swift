import LinkKit
import SwiftUI

struct ConnectBankView: View {
    @SwiftUI.Environment(PlaidLinkViewModel.self) private var plaidLinkModel
    @SwiftUI.Environment(AuthViewModel.self) private var auth
    @SwiftUI.Environment(\.dismiss) private var dismiss
    
    var body: some View {
        @Bindable var model = plaidLinkModel
        ZStack {
            LinearGradient(
                colors: [.blue, .purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ).ignoresSafeArea()
            VStack {
                if let msg = model.errorMessage {
                    Text(msg).foregroundStyle(.red)
                } else {
                    ProgressView("Connecting to Plaid…")
                }
            }
            .task {
                model.didFinish = false
                model.errorMessage = nil
                model.autoOpen = true
                await model.prepare()
            }
            .sheet(isPresented: $model.isPresenting) {
                model.session?.sheet()
            }
            .onChange(of: model.didFinish) { _, finished in
                if finished && model.errorMessage == nil { dismiss() }
            }
        }
    }
}
