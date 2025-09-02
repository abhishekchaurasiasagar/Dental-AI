//
//  DentalPredictor.swift
//  Automated Diagnosis
//
//  Created by Abhishek on 02/09/25.
//

import CoreML
import Vision
import UIKit

import UIKit
import Vision

class DentalPredictor {
    private let model: VNCoreMLModel

    init?() {
        do {
            let coreMLModel = try DentalClassifier(configuration: MLModelConfiguration()).model
            self.model = try VNCoreMLModel(for: coreMLModel)
        } catch {
            print("❌ Model load error:", error.localizedDescription)
            return nil
        }
    }

    func predict(image: UIImage, completion: @escaping (String, Float) -> Void) {
        guard let cgImage = image.cgImage else {
            print("⚠️ Failed to get CGImage")
            return
        }

        let request = VNCoreMLRequest(model: model) { request, error in
            if let error = error {
                print("❌ Prediction error:", error.localizedDescription)
                return
            }

            guard let results = request.results as? [VNClassificationObservation],
                  let top = results.first else {
                print("⚠️ No results found")
                return
            }

            completion(top.identifier, top.confidence)
        }

        // Image orientation fix
        let orientation = CGImagePropertyOrientation(rawValue: UInt32(image.imageOrientation.rawValue)) ?? .up
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation)

        do {
            try handler.perform([request])
        } catch {
            print("❌ Failed to perform request:", error.localizedDescription)
        }
    }
}
