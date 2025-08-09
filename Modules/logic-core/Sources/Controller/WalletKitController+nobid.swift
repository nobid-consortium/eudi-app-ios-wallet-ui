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
// <ATTESTATION>
//
import OpenID4VCI
import JOSESwift
import nobid_core
import Foundation


extension WalletKitControllerImpl {
    
    var attestationClient: Client? {
        do {
            return try selfSignedClient()
        }
        catch {
            NobidLogger.error("[Attestation] Error creating client: \(error)")
            return nil
        }
    }
    
    internal func selfSignedClient(
    ) throws -> Client {
        
        let algorithm = signerService.algorithm
        guard let privateKey: SecKey = signerService.privateKey else {
            fatalError("Key should be created")
        }
        
        guard NobidSignerServiceImpl.isECPrivateKey(privateKey) else {
            fatalError("Key shoulb be EC and private")
        }
        
        guard algorithm.isNotMacAlgorithm else {
            fatalError("MAC not supported")
        }
        
        guard let signer: Signer = signerService.signer else {
            fatalError("Signer should be created")
        }
        
        let header: JWSHeader = try .init(
            parameters: [
                "alg": algorithm.rawValue,
                "typ": "oauth-client-attestation+jwt"
            ]
        )
        
        let duration: TimeInterval = 300
        let now = Date().timeIntervalSince1970
        let exp = Date().addingTimeInterval(duration).timeIntervalSince1970
        let payload: Payload = try .init([
            "iss": "https://api.nobid-wallet-it-pid-provider.it", //clientId,
            "aud": "wallet-dev", //???clientId,
            "sub": "wallet-dev", //clientId,
            "iat": now,
            "exp": exp,
            "cnf": [
                "jwk": ECPublicKey(
                    publicKey: try NobidSignerServiceImpl.generateECDHPublicKey(
                        from: privateKey
                    )
                ).toDictionary()
            ]
        ].toThrowingJSONData())
        
//        let signer = Signer(
//            signatureAlgorithm: algorithm,
//            key: privateKey
//        )!
        
        return try .attested(
            attestationJWT: .init(
                jws: .init(
                    header: header,
                    payload: payload,
                    signer: signer
                )
            ),
            popJwtSpec: .init(
                signingAlgorithm: algorithm,
                duration: duration,
//                typ: "oauth-client-attestation-pop+jwt",
                typ: "jwt-client-attestation-pop",
                jwsSigner: signer
            )
        )
    }
}

fileprivate extension Encodable {
  func toDictionary() throws -> [String: Any] {
    let data = try JSONEncoder().encode(self)
    guard let dictionary = try JSONSerialization.jsonObject(
      with: data,
      options: .allowFragments
    ) as? [String: Any] else {
      throw NSError(
        domain: "ConversionError",
        code: 0,
        userInfo: [NSLocalizedDescriptionKey: "Failed to convert Codable object to dictionary."]
      )
    }
    return dictionary
  }
}

//
// </ATTESTATION>

