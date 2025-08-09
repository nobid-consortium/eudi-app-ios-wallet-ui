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
import logic_resources

public struct NobidPaymentDetailsListView: View {
    @State private var isExpanded = true
    let title: String
    let paymentDetails: [(label: String, value: String)]
    
    public init(isExpanded: Bool = true, title: String, items: [(label: String, value: String)]) {
        self.isExpanded = isExpanded
        self.title = title
        self.paymentDetails = items
    }
    
    public var body: some View {
        DisclosureGroup(
            isExpanded: $isExpanded,
            content: {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(paymentDetails.indices, id: \.self) { index in
                        let item = paymentDetails[index]
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.label)
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                                Text(item.value)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.black)
                            }
                            Spacer()
                            Theme.shared.image.nobidCustomImage(name: "nobid-check")
                        }
                        if index < paymentDetails.count - 1 {
                            Divider()
                                .padding(.vertical, 4)
                        }
                    }
                }
                .padding(.vertical, 12)
            },
            label: {
                Text(title)
                    .typography(Theme.shared.font.headlineMedium)
//                    .foregroundStyle(Theme.shared.color.onSurface)
                    .fontWeight(.bold)
  //                  .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.vertical, 14)
            }
        )
        .padding(.horizontal, 16)
        .background(Theme.shared.color.surfaceContainer)
        //.background(Color(hex: 0xF4F5F8))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    let title = "Payment Method"
    let values = [
        ("Issued by", "Intesa Sanpaolo"),
        ("Account Number", "IT60 X054 **** **** **23 456"),
        ("Scheme", "Bancomat")
    ]
    NobidPaymentDetailsListView(isExpanded: true, title: title, items: values)
}
