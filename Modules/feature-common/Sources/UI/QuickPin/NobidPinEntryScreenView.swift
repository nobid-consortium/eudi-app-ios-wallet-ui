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


// <C> used for Change Pin
struct NobidQuickPinView<Router: RouterHost>: View {
    
    @ObservedObject var viewModel: QuickPinViewModel<Router>
    
    init(with viewModel: QuickPinViewModel<Router>) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        NobidPinEntryScreenView(
            shouldResetPinAfterEntered: true, // <C> workaround for making existing unchanged viewModel work with this view
            pinLength: 6,
            title: viewModel.viewState.title.toString,
            subtitle: viewModel.viewState.caption.toString,
            errorMessage: viewModel.viewState.pinError?.toString,
            onPinChanged: { _ in },
            onPinEntered: {
                pin in viewModel.uiPinInputField = pin; viewModel.onButtonClick();
            }
        )
      .confirmationDialog(
        title: .quickPinUpdateCancellationTitle,
        message: .quickPinUpdateCancellationCaption,
        destructiveText: .cancelButton,
        baseText: .quickPinUpdateCancellationContinue,
        isPresented: $viewModel.isCancelModalShowing,
        destructiveAction: {
          viewModel.onPop()
        },
        baseAction: viewModel.onShowCancellationModal()
      )
    }
}


// <C> used for Login
struct NobidBiometryView<Router: RouterHost>: View {

  @ObservedObject var viewModel: BiometryViewModel<Router>
  @Environment(\.scenePhase) var scenePhase
    
  init(with viewModel: BiometryViewModel<Router>) {
    self.viewModel = viewModel
  }

    var body: some View {
        NobidPinEntryScreenView(
            shouldResetPinAfterEntered: false,
            pinLength: 6,
            title: viewModel.viewState.config.title?.toString ?? "PIN",
            subtitle: viewModel.viewState.areBiometricsEnabled
            ? viewModel.viewState.config.caption.toString
            : viewModel.viewState.config.quickPinOnlyCaption.toString,
            errorMessage: viewModel.viewState.pinError,
            onPinChanged: { pin in viewModel.uiPinInputField = pin },
            onPinEntered: { _ in }
        )
        .alert(item: $viewModel.biometryError) { error in
            Alert(
                title: Text(.genericErrorTitle),
                message: Text(error.errorDescription.orEmpty),
                primaryButton: .default(Text(.biometryOpenSettings)) {
                    self.viewModel.onSettings()
                },
                secondaryButton: .cancel {}
            )
        }
        .onChange(of: scenePhase) { phase in
            self.viewModel.setPhase(with: phase)
        }
        .onAppear {
            self.viewModel.onAppearBiometry()
        }
    }
}


public struct NobidPinEntryScreenView: View {
    @State public var pin: String = ""
    let shouldResetPinAfterEntered: Bool
    let pinLength: Int
    let title: String
    let subtitle: String
    var errorMessage: String?
    let onPinChanged: (String) -> Void
    let onPinEntered: (String) -> Void

    public init(shouldResetPinAfterEntered: Bool = false, pinLength: Int, title: String, subtitle: String, errorMessage: String? = nil, onPinChanged: @escaping (String) -> Void, onPinEntered: @escaping (String) -> Void) {
        self.shouldResetPinAfterEntered = shouldResetPinAfterEntered
        self.pinLength = pinLength
        self.title = title
        self.subtitle = subtitle
        self.errorMessage = errorMessage
        self.onPinChanged = onPinChanged
        self.onPinEntered = onPinEntered
    }
    
    public var body: some View {
        ZStack {
            Color(hex: 0x0B3EE3).ignoresSafeArea()
            
            VStack {
                Text(title)
                    .multilineTextAlignment(.center)
                    .font(.title)
                    .foregroundColor(.white)
                    .padding(.bottom, 10)

                Text(subtitle)
                    .multilineTextAlignment(.center)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                
                if let errorMessage = errorMessage {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.yellow)
                            .font(.system(size: 26))
                        
                        Text(errorMessage)
                            .font(.title3)
                            .foregroundColor(.yellow)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                }
                
                HStack(spacing: 10) {
                    ForEach(0..<pinLength) { index in
                        Circle()
                            .frame(width: 15, height: 15)
                            .foregroundColor(pin.count > index ? .white : .white.opacity(0.3))
                    }
                }
                .padding(.top, 48)

                Spacer()
                    .frame(height: 40)
                
                VStack(spacing: 20) {
                    ForEach(0..<3) { row in
                        HStack(spacing: 30) {
                            ForEach(1..<4) { col in
                                let number = row * 3 + col
                                Button(action: {
                                    if pin.count < pinLength {
                                        pin += "\(number)"
                                        onPinChanged(pin)
                                        if pin.count == pinLength {
                                            onPinEntered(pin)
                                            if shouldResetPinAfterEntered {
                                                pin = ""
                                            }
                                        }
                                    }
                                }) {
                                    Text("\(number)")
                                        .font(.title)
                                        .frame(width: 70, height: 70)
                                        .background(Circle().fill(Color.white.opacity(0.2)))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                    }
                    
                    HStack(spacing: 30) {
                        Spacer()
                            .frame(width: 70, height: 70)
                        
                        Button(action: {
                            if pin.count < pinLength {
                                pin += "0"
                                onPinChanged(pin)
                                if pin.count == pinLength {
                                    onPinEntered(pin)
                                    if shouldResetPinAfterEntered {
                                        pin = ""
                                    }
                                }
                            }
                        }) {
                            Text("0")
                                .font(.title)
                                .frame(width: 70, height: 70)
                                .background(Circle().fill(Color.white.opacity(0.2)))
                                .foregroundColor(.white)
                        }
                        
                        Button(action: {
                            if !pin.isEmpty {
                                pin.removeLast()
                                onPinChanged(pin)
                            }
                        }) {
                            Image(systemName: "delete.backward")
                                .frame(width: 70, height: 70)
                                .foregroundColor(.white)
                        }
                    }
                }
            }
        }
    }
}

struct NobidPinEntryScreenView_Previews: PreviewProvider {
    static var previews: some View {
        NobidPinEntryScreenView(
            pinLength: 4,
            title: "Enter your PIN",
            subtitle: "Use your 6 digits PIN",
            errorMessage: "Incorrect PIN. Please try again with the correct PIN.",
            onPinChanged: { _ in },
            onPinEntered: { _ in }
        )
    }
}
