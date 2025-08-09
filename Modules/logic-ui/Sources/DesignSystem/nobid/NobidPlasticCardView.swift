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
import nobid_core
import logic_resources


public struct NobidPlasticCardModel: Identifiable, Equatable {
    public let id: String
    public let isPaymentCard: Bool
    public let line1: String?
    public let line2: String?
    public let line3: String?
    public let logoUrl: URL?
    public let bgImage: Image?
    public let bgImageUrl: URL?
    public let bgColor: Color?
    public let textColor: Color?
    
    public init(docId: String, isPaymentCard: Bool, line1: String?, line2: String?, line3: String?, logoUrl: URL?, bgImage: Image?, bgImageUrl: URL?, bgColor: Color?, textColor: Color?) {
        self.id = docId
        self.isPaymentCard = isPaymentCard
        self.line1 = line1
        self.line2 = line2
        self.line3 = line3
        self.logoUrl = logoUrl
        self.bgImage = bgImage
        self.bgImageUrl = bgImageUrl
        self.bgColor = bgColor
        self.textColor = textColor
        NobidLogger.debug("[meta] NobidPlasticCardModel: backgroundImageUrl=\(bgImageUrl?.absoluteString ?? "nil")")
        NobidLogger.debug("[meta] NobidPlasticCardModel: bgImage.isNil=\(bgImage == nil)")
        NobidLogger.debug("[meta] NobidPlasticCardModel: documentLogoUrl=\(logoUrl?.absoluteString ?? "nil")")
        NobidLogger.debug("[meta] NobidPlasticCardModel: backgroundColor=\(bgColor?.description ?? "nil")")
        NobidLogger.debug("[meta] NobidPlasticCardModel: textColor=\(textColor?.description ?? "nil")")
    }

    public static func cardBackgroundImage(docType: String) -> Image {
        return switch(docType) {
        case "urn:eu.europa.nobid:a2pay:1":
            Theme.shared.image.nobidPaymentCardBgImage
        case "A2PayIntesa":
            Theme.shared.image.nobidCustomImage(name: "nobidPaymentBankomatCardBgImage")
        default:
            Theme.shared.image.nobidPidCardBgImage
        }
    }

    public static func textColor(docType: String) -> Color? {
        return switch(docType) {
        case "urn:eu.europa.nobid:a2pay:1":
                .black
        case "A2PayIntesa":
            nil
        default:
            nil
        }
    }

//    func cardBackgroundImage(type: String): Image {
//        return switch(type) {
//        case .other(formatType: "urn:eu.europa.nobid:a2pay:1")
//            Theme.shared.image.nobidPaymentCardBgImage
//        case .other(formatType: "A2PayIntesa")
//            Theme.shared.image.nobidCustomImage(name: "nobidPaymentBankomatCardBgImage")
//        default
//            Theme.shared.image.nobidPidCardBgImage
//        }
//    }
}

public struct NobidPlasticCardView: View {
    public let model: NobidPlasticCardModel
    public init(model: NobidPlasticCardModel) {
        self.model = model
    }

    var logo: some View {
        if model.bgImage == nil, model.bgImageUrl == nil, let url = model.logoUrl {
            AsyncImage(url: url) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 95)
                    .frame(maxHeight: 50, alignment: .top)
                    //.background(Color.white.opacity(0.8))
            } placeholder: {
                Color.clear
            }
            .eraseToAnyView()
        }
        else {
            Color.clear
                .eraseToAnyView()
        }
    }
    
    var cardBg: some View {
        if let url = model.bgImageUrl {
            AsyncImage(url: url) { image in
                image
                    .resizable()
                    .scaledToFit()
                    .aspectRatio(624/362, contentMode: .fit)
            } placeholder: {
                (model.bgImage ?? Image("card-pid"))
                    .resizable()
                    .scaledToFit()
                    .aspectRatio(624/362, contentMode: .fit)
            }
            .eraseToAnyView()
        }
        else if let bgColor = model.bgColor {
            Rectangle()
                .fill(bgColor)
                .aspectRatio(624/362, contentMode: .fit)
                .eraseToAnyView()
        }
        else {
            (model.bgImage ?? Image("nobid-card-bg-placeholder"))
                .resizable()
                .scaledToFit()
                .aspectRatio(624/362, contentMode: .fit)
                .eraseToAnyView()
        }
    }

    public var body: some View {
        let textColor = model.textColor ?? .white
        ZStack(alignment: .leading) {
            cardBg
            VStack(alignment: .leading, spacing: 10) {
                Text(model.line1 ?? "")
                    .font(.title2)
                    .foregroundColor(textColor)
                    .padding(.trailing, 100)
                
                Spacer()
                
                Text(model.line2 ?? "")
                    .font(.title3)
                    .foregroundColor(textColor)
                
                if (model.line3 ?? "").isEmpty == false {
                    Text(model.line3 ?? "")
                        .font(.caption)
                        .foregroundColor(textColor)
                }
            }
            .padding(30)
        }
        .aspectRatio(624/362, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay (alignment: .topTrailing) {
            logo
                .offset(x: -20, y: 24)
        }
    }
}

#Preview {
    let m = NobidPlasticCardModel(
        docId: "1",
        isPaymentCard: true,
        line1: "Marta Rossignoli",
//        line1: "MartaRossignoliMartaRossignoliMarta Rossignoli Marta Rossignoli Marta Rossignoli",
        line2: "Digital Identity",
//        line2: "Digital Identity Digital Identity Digital Identity Digital Identity Digital Identity ",
//        line3: "RSGMRT80A41H501XRSGMRT80A41H501X asdf asdf asdfW ABC RSGMRT80A41H501X RSGMRT80A41H501X RSGMRT80A41H501X RSGMRT80A41H501X "
        line3: "RSGMRT80A41H501X",
        logoUrl: URL(string: "https://nobid-backend.digitallabor.dev:443/img/wero-logo.png"),
        bgImage: NobidPlasticCardModel.cardBackgroundImage(docType: "urn:eu.europa.nobid:a2pay:1"),
        bgImageUrl: URL(string: "https://nobid-backend.digitallabor.dev:443/img/wero-card-bg.png"),
        bgColor: nil,
        textColor: .green
    )
    let m2 = NobidPlasticCardModel(
        docId: "2",
        isPaymentCard: false,
//        line1: "Marta Rossignoli",
                line1: "MartaRossignoliMartaRossignoliMarta Rossignoli Marta Rossignoli Marta Rossignoli",
//        line2: "Digital Identity",
                line2: "Digital Identity Digital Identity Digital Identity Digital Identity Digital Identity ",
        line3: nil,
//        line3: "RSGMRT80A41H501X"
        logoUrl: URL(string: "https://nobid-backend.digitallabor.dev:443/img/wero-logo.png"),
        bgImage: NobidPlasticCardModel.cardBackgroundImage(docType: "urn:eu.europa.nobid:a2pay:1"),
        bgImageUrl: nil,
        bgColor: nil,
        textColor: nil
    )
    let m3 = NobidPlasticCardModel(
        docId: "3",
        isPaymentCard: true,
        line1: "Marta Rossignoli",
        line2: "Digital Identity",
        line3: "RSGMRT80A41H501X",
        logoUrl: URL(string: "https://nobid-backend.digitallabor.dev:443/img/wero-logo.png"),
        bgImage: nil,//NobidPlasticCardModel.cardBackgroundImage(docType: "urn:eu.europa.nobid:a2pay:1"),
        bgImageUrl: nil,//URL(string: "https://nobid-backend.digitallabor.dev:443/img/wero-card-bg.png"),
        bgColor: nil,//.purple,// nil,
        textColor: .white
    )
    VStack(spacing: 0) {
        NobidPlasticCardView(
            model: m
        )
        
        NobidPlasticCardView(
            model: m2
        )
        
        NobidPlasticCardView(
            model: m3
        )
        
        Spacer()
    }
    .padding(0)
}
