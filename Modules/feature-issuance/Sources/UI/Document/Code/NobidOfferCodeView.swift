/*
 * Copyright (c) 2023 European Commission
 *
 * Licensed under the EUPL, Version 1.2 or - as soon they will be approved by the European
 * Commission - subsequent versions of the EUPL (the "Licence"); You may not use this work
 * except in compliance with the Licence.
 *
 * You may obtain a copy of the Licence at:
 * https://joinup.ec.europa.eu/software/page/eupl
 *
 * Unless required by applicable law or agreed to in writing, software distributed under
 * the Licence is distributed on an "AS IS" basis, WITHOUT WARRANTIES OR CONDITIONS OF
 * ANY KIND, either express or implied. See the Licence for the specific language
 * governing permissions and limitations under the Licence.
 */
import SwiftUI
import logic_ui
import logic_resources
import feature_common

struct NobidOfferCodeView<Router: RouterHost>: View {
    
    @ObservedObject var viewModel: OfferCodeViewModel<Router>
    
    init(with viewModel: OfferCodeViewModel<Router>) {
        self.viewModel = viewModel
        self.title = viewModel.viewState.title.toString
        self.message = viewModel.viewState.caption.toString
        self.prompt = "Transaction code"
        self.maxLength = viewModel.viewState.config.txCodeLength
        onOkAction = { }
        onCancelAction = { viewModel.onPop() }
        self.isTextFieldFocused = true
    }

    let onOkAction: () -> Void
    let onCancelAction: () -> Void
    let title: String
    let message: String
    let prompt: String
    let maxLength: Int
    let placeholder: String = "Enter here"
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        VStack {
            if let errorConfig = viewModel.viewState.error {
              ContentErrorView(config: errorConfig)
            }
            else if viewModel.viewState.isLoading {
                NobidProgressScreenView()
            }
            else {
                offerCodeView
            }
        }
        .task {
            await viewModel.checkPendingIssuance()
        }
    }

    var offerCodeView: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 15) {
                NobidNavigationBarView(
                  leadingAction: (Theme.shared.image.nobidCustomImage(name: "nobid-arrow-left"), onCancelAction),
                  trailingActions: [(Theme.shared.image.nobidCustomImage(name: "nobid-questionMark"), {})]
                )
                
                Text(title)
                    .font(.system(size: 32).weight(.medium))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 10)
                
                Text(message)
                    .font(.system(size: 18).weight(.regular))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)
                
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.nobidButtonBackground, lineWidth: 3)
                        .frame(height: 70)
                    
                    HStack {
                        Theme.shared.image.nobidCustomImage(name: "nobid-shieldCheck")
                            .padding(12)

                        VStack(alignment: .leading, spacing: 6) {
                            Text(prompt)
                                .font(.subheadline)
                                .foregroundColor(.black)
                            
                            TextField(placeholder, text: Binding(
                                get: { viewModel.codeInput },
                                set: { newValue in
                                    if newValue.count <= maxLength {
                                        viewModel.codeInput = newValue
                                    }
                                }
                            ))
                                .textFieldStyle(PlainTextFieldStyle())
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .keyboardType(.numberPad)
                                .textContentType(.oneTimeCode)
                                .focused($isTextFieldFocused)
                                .onAppear {
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                    isTextFieldFocused = true // Show keyboard after a slight delay
                                                }
                                            }

                        }
                    }
                }
                .padding(.top, 18)
                
//                Button(action: onOkAction) {
//                    Text("Confirm")
//                        .font(.headline)
//                        .foregroundColor(.white)
//                        .frame(maxWidth: .infinity)
//                        .padding()
//                        .background(Color.nobidButtonBackground)
//                        .cornerRadius(8)
//                }
//                .padding(.top, 38)
                
                HStack {
                    Spacer()
                    Button(action: onCancelAction) {
                        Text("Cancel")
                            .font(.subheadline)
                            .foregroundColor(.nobidButtonBackground)
                    }
                }
                .padding(.top, 18)
                
                Spacer()
            }
            .padding(.horizontal, 16)
        }
    }
}

//struct NobidOfferCodeView_Previews: PreviewProvider {
//    static var previews: some View {
//        NobidOfferCodeView(
//            onOkAction: {},
//            onCancelAction: {},
//            title: "Confirm the operation",
//            message: "Enter the OTP sent via [email/SMS].",
//            prompt: "One Time Password"
//        )
//    }
//}
