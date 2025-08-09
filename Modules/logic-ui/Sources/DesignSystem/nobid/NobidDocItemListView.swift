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

public struct NobidDocItemListView: View {
    public let values: [(label: String, value: String)]
    public init(values: [(label: String, value: String)]) {
        self.values = values
    }
    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(values, id: \.label) { detail in
                VStack(alignment: .leading, spacing: 6) {
                    Text(detail.label)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                    Text(detail.value)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black)
                }
                Divider()
                    .background(Color.gray.opacity(0.3))
            }
        }
    }
}

#Preview {
    NobidDocItemListView(values: [
        ("Issued by", "Intesa Sanpaolo"),
        ("IBAN", "IT60 X054 2811 0100 0000 0123 456"),
        ("Scheme", "BANCOMAT")
    ])
}
