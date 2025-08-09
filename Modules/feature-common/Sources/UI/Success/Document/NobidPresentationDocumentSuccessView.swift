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
import logic_business
import logic_ui
import SiopOpenID4VP
import nobid_core

public struct NobidPresentationDocumentSuccessView<Router: RouterHost, RequestItem: Sendable>: View {

  @ObservedObject private var viewModel: DocumentSuccessViewModel<Router, RequestItem>

  public init(
    with viewModel: DocumentSuccessViewModel<Router, RequestItem>
  ) {
    self.viewModel = viewModel
  }

  public var body: some View {
      if viewModel.paymentContext.isPaymentFlow {
          NobidPaymentPresentationDocumentSuccessView(
            onOkAction: viewModel.onDone,
            viewModel: viewModel
          )
              .background(Color.white)
              .navigationBarHidden(true)
      }
      else {
          VStack {
              DocumentSuccessView(with: viewModel)
                  .background(Color.white)
                  .navigationBarHidden(true)
              Spacer()
              Button(action: viewModel.onDone) {
                  Text("Continue to wallet")
                      .font(.system(size: 16, weight: .bold))
                      .foregroundColor(.white)
                      .frame(maxWidth: .infinity)
                      .padding(.vertical, 16)
                      .background(Color.nobidButtonBackground)
                      .cornerRadius(8)
              }
              .padding(.horizontal, 20)
              .padding(.vertical, 10)
          }
      }
  }
}

struct NobidPaymentPresentationDocumentSuccessView<Router: RouterHost, RequestItem: Sendable>: View {
    
    let onOkAction: () -> Void
    @ObservedObject private var viewModel: DocumentSuccessViewModel<Router, RequestItem>

    init(
        onOkAction: @escaping () -> Void,
        viewModel: DocumentSuccessViewModel<Router, RequestItem>
    ) {
        self.onOkAction = onOkAction
        self.viewModel = viewModel
    }

    private var message: String {
        guard !viewModel.isFetchingFinished else {
            return "Payment status is unknown, please contact bank for more details."
        }
        switch viewModel.paymentStatus {
        case .pending:
            return "Please wait for payment confirmation..."
        case .completed:
            return "Payment completed"
        case .canceled:
            return "Payment failed, contact bank for more details."
        }
    }
    
    private var iconName: String {
        guard !viewModel.isFetchingFinished else {
            return "nobid-icon-info"
        }
        switch viewModel.paymentStatus {
        case .pending:
            return "nobid-icon-time"
        case .completed:
            return "nobid-icon-success"
        case .canceled:
            return "nobid-icon-stop"
        }
    }
    var body: some View {
        content(
            message: message,
            iconName: iconName,
            isFinished: viewModel.paymentStatus != .pending || viewModel.isFetchingFinished,
            onOkAction: onOkAction
        )
        .task {
            await viewModel.doWork()
        }
    }
}


@MainActor
@ViewBuilder
private func content(
    message: String,
    iconName: String,
    isFinished: Bool = false,
    onOkAction: @escaping () -> Void
) -> some View
{
    VStack(alignment: .center, spacing: 16) {
        Spacer()
        Theme.shared.image.nobidCustomImage(name: iconName)
        
        Text("\(message)")
            .multilineTextAlignment(.center)
            .font(.largeTitle)
            .foregroundColor(.black)
            .background(Color.white)
        
        Spacer()
        
        Button(action: onOkAction) {
            if isFinished {
                Text("Close")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity)
                    .background(Color.nobidButtonBackground)
                    .cornerRadius(8)
            }
            else {
                Text("Close")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.gray)
                    .padding(.vertical, 16)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.bottom, 16)
    }
    .padding(.horizontal, 20)
}



#Preview {
//    NobidPaymentPresentationDocumentSuccessView(onOkAction: {})
//    content(
//        onOkAction: {}
//    )
}

