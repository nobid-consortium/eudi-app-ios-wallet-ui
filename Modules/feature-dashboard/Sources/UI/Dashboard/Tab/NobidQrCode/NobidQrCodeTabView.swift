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
import Foundation
import SwiftUI
import logic_ui
import logic_resources
import logic_core
import CodeScanner


struct NobidQrCodeTabView<Router: RouterHost>: View {

  @ObservedObject private var viewModel: NobidQrCodeTabViewModel<Router>

  private var cameraSurfaceSize: CGFloat = .zero

  init(with viewModel: NobidQrCodeTabViewModel<Router>) {
    self.viewModel = viewModel
    self.cameraSurfaceSize = getScreenRect().width - (Theme.shared.dimension.padding * 2)
  }

  var body: some View {

    ContentScreenView(
      padding: SPACING_NONE,
      navigationTitle: .custom(""), //viewModel.viewState.title,
      toolbarContent: nil//toolbarContent()
    ) {
      content(
        viewState: viewModel.viewState,
        onBack: viewModel.onBack,
        cameraSurfaceSize: cameraSurfaceSize,
        onError: viewModel.onError,
        onErrorClick: viewModel.onErrorClick) { scanResult in
          viewModel.onResult(scanResult: scanResult)
        }
    }
  }

  func toolbarContent() -> ToolBarContent {
    .init(
      trailingActions: [],
      leadingActions: [
        Action(image: Theme.shared.image.chevronLeft) {
          viewModel.pop()
        }
      ]
    )
  }
}

@MainActor
@ViewBuilder
private func content(
  viewState: NobidQrCodeTabState,
  onBack: @escaping () -> Void,
  cameraSurfaceSize: CGFloat,
  onError: @escaping () -> Void,
  onErrorClick: @escaping () -> Void,
  onResult: @escaping (_ scanResult: String) -> Void
) -> some View {
  VStack(spacing: SPACING_LARGE_MEDIUM) {
//    ContentCaptionView(
//      caption: viewState.caption
//    )
//    .padding(.horizontal, Theme.shared.dimension.padding)

    ZStack {
      CodeScannerView(
        codeTypes: [.qr],
        scanMode: .continuous,
        scanInterval: 1.0,
        showViewfinder: true,
        shouldVibrateOnSuccess: false
      ) { response in
        switch response {
        case .success(let result):
          onResult(result.string)
        case .failure:
          onError()
        }
      }

      if let error = viewState.error {
        ContentEmptyView(
          title: error,
          iconColor: Theme.shared.color.white,
          textColor: Theme.shared.color.white,
          onClick: { onErrorClick() }
        )
        .padding()
      }
//      informativeText(viewState: viewState)
//        Button(action: onBack) {
//                Text("Back")
//                .foregroundColor(.white)
//            }
        NobidQRScannerOverlayView(onBackAction: onBack)
    }
    .animation(.easeInOut, value: false)
  }
  .ignoresSafeArea(.all, edges: .bottom)
}

@MainActor
@ViewBuilder
private func informativeText(viewState: NobidQrCodeTabState) -> some View {
  ZStack {
    VStack {
      HStack(spacing: SPACING_MEDIUM) {

        Theme.shared.image.errorIndicator
          .renderingMode(.template)
          .foregroundStyle(Theme.shared.color.onSurface)

        Text(viewState.informativeTest)
          .typography(Theme.shared.font.bodyLarge)
          .foregroundStyle(Theme.shared.color.onSurface)
          .multilineTextAlignment(.center)

      }
    }
    .padding()
    .background(Theme.shared.color.surfaceContainer)
    .clipShape(Theme.shared.shape.highCornerRadiusShape)
    .opacity(viewState.showInformativeText ? 1.0 : 0.0)
  }
  .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
  .padding(.bottom, SPACING_LARGE)
}


//import SwiftUI
//import logic_resources
//import logic_ui
//import logic_core
//import SiopOpenID4VP
//
//struct NobidQrCodeTabView<Router: RouterHost>: View {
//
//  @Environment(\.scenePhase) private var scenePhase
//
//  @ObservedObject private var viewModel: NobidQrCodeTabViewModel<Router>
//  @ObservedObject private var manager = NobidPaymentTransactionsManager.shared
//
//  public init(with viewModel: NobidQrCodeTabViewModel<Router>) {
//    self.viewModel = viewModel
//  }
//
//  var body: some View {
//    content(
//        manager: manager,
//      onAction: { viewModel.onNobidQrCodeDetails(transaction: $0) }
//    )
//    .background { Color.orange }
//    .onAppear {
//      viewModel.onAppear()
//    }
//  }
//}
//
//@MainActor
//@ViewBuilder
//private func content(
//    manager: NobidPaymentTransactionsManager,
//  onAction: @escaping (NobidPaymentTransaction) -> Void
//) -> some View {
//    VStack {
//        Text("Nobid QR Code")
//            
//    }
//  .background(Theme.shared.color.background)
//}
