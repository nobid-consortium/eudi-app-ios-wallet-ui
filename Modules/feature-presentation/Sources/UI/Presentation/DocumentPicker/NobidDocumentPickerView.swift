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
import feature_common

struct NobidDocumentPickerView<Router: RouterHost>: View {

  @ObservedObject private var viewModel: NobidDocumentPickerViewModel<Router>

  init(with viewModel: NobidDocumentPickerViewModel<Router>) {
    self.viewModel = viewModel
  }

  var body: some View {
      ZStack {
          Color.orange
          VStack {
              Text("Choose payment credential:")
                  .padding()
              ForEach(viewModel.documents.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                  Text(value)
                      .padding()
                      .onTapGesture {
                          viewModel.onSelectionChanged(id: key)
                      }
              }
              Spacer()
          }
      }
      //.navigationBarHidden(true)  // <C> uncomment once custom navigation bar or back button is implemented
      .onAppear {
        self.viewModel.onAppear()
      }
//    BaseRequestView(
//      with: viewModel.router,
//      viewModel: viewModel
//    )
    .onReceive(
      NotificationCenter.default.publisher(
        for: NSNotification.PresentationVC
      )
    ) { data in
      guard let payload = data.userInfo else {
        return
      }
      viewModel.handleDeepLinkNotification(with: payload)
    }
  }
}
