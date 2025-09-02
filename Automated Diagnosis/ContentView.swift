//
//  ContentView.swift
//  Automated Diagnosis
//
//  Created by Abhishek on 02/09/25.
//

import SwiftUI

import SwiftUI

struct ContentView: View {
    @State private var showCamera = false
    @State private var showGallery = false
    @State private var capturedImage: UIImage?
    @State private var status: String = ""
    private let predictor = DentalPredictor()

    var body: some View {
        VStack(spacing: 20) {
            Text("🦷 Dental AI Checkup")
                .font(.title).bold()

            if let img = capturedImage {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 250)
                    .cornerRadius(12)

                Text(status)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
            } else {
                Text("Take or upload a photo of your teeth")
                    .foregroundColor(.gray)
            }

            HStack {
                Button("📸 Camera") {
                    showCamera = true
                }
                .buttonStyle(.borderedProminent)

                Button("🖼 Upload") {
                    showGallery = true
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        // Camera sheet
        .sheet(isPresented: $showCamera) {
            ImagePicker(image: $capturedImage, sourceType: .camera)
                .onDisappear {
                    runPrediction()
                }
        }
        // Gallery sheet
        .sheet(isPresented: $showGallery) {
            ImagePicker(image: $capturedImage, sourceType: .photoLibrary)
                .onDisappear {
                    runPrediction()
                }
        }
    }

    private func runPrediction() {
        if let img = capturedImage {
            predictor?.predict(image: img) { label, confidence in
                DispatchQueue.main.async {
                    status = "\(label.capitalized) (\(Int(confidence * 100))% sure)"
                }
            }
        }
    }
}



#Preview {
    ContentView()
}
