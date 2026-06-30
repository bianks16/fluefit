//
//  UIKitBridges.swift
//  FlueFit
//
//  ImagePicker, SignaturePad and PDF / share helpers.
//

import SwiftUI
import UIKit

// MARK: - Image picker

struct ImagePicker: UIViewControllerRepresentable {
    @Environment(\.presentationMode) var presentationMode
    var onPick: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }
        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let img = info[.originalImage] as? UIImage {
                parent.onPick(img)
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

// MARK: - Signature pad

struct SignaturePad: View {
    @Binding var lines: [[CGPoint]]
    var body: some View {
        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(FF.cardBorder, lineWidth: 1))
                Path { path in
                    for stroke in lines {
                        guard let first = stroke.first else { continue }
                        path.move(to: first)
                        for pt in stroke.dropFirst() { path.addLine(to: pt) }
                    }
                }
                .stroke(FF.onCard, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { v in
                    if lines.isEmpty || v.startLocation != lastStart {
                        // continue current stroke
                    }
                    appendPoint(v.location, start: v.startLocation)
                }
                .onEnded { _ in lastStart = nil })
        }
    }

    @State private var lastStart: CGPoint? = nil

    private func appendPoint(_ p: CGPoint, start: CGPoint) {
        if lastStart != start {
            lastStart = start
            lines.append([p])
        } else {
            lines[lines.count - 1].append(p)
        }
    }
}

// Convert stored stroke arrays
extension Array where Element == [CGPoint] {
    func renderImage(size: CGSize) -> UIImage? {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            UIColor(FF.onCard).setStroke()
            for stroke in self {
                guard let first = stroke.first else { continue }
                let path = UIBezierPath()
                path.lineWidth = 2.5
                path.lineCapStyle = .round
                path.move(to: first)
                for pt in stroke.dropFirst() { path.addLine(to: pt) }
                path.stroke()
            }
        }
    }
}

// MARK: - Share sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - PDF generator

enum PDFGenerator {
    /// Render a multi-section report into a paginated PDF, return the file URL.
    static func makeReport(title: String, sections: [(String, [String])]) -> URL? {
        let pageW: CGFloat = 612, pageH: CGFloat = 792
        let bounds = CGRect(x: 0, y: 0, width: pageW, height: pageH)
        let renderer = UIGraphicsPDFRenderer(bounds: bounds)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("FlueFit-\(Int(Date().timeIntervalSince1970)).pdf")

        do {
            try renderer.writePDF(to: url) { ctx in
                ctx.beginPage()
                var y: CGFloat = 48
                let margin: CGFloat = 44

                // Header band
                UIColor(FF.bg).setFill()
                ctx.cgContext.fill(CGRect(x: 0, y: 0, width: pageW, height: 96))
                draw("Flue Fit — \(title)", at: CGPoint(x: margin, y: 36),
                     font: .systemFont(ofSize: 22, weight: .heavy), color: .white)
                draw("Local stove & flue install report", at: CGPoint(x: margin, y: 66),
                     font: .systemFont(ofSize: 12, weight: .medium), color: UIColor(FF.primaryGlow))
                y = 124

                for (heading, lines) in sections {
                    if y > pageH - 120 { ctx.beginPage(); y = 48 }
                    draw(heading, at: CGPoint(x: margin, y: y),
                         font: .systemFont(ofSize: 15, weight: .bold), color: UIColor(FF.primaryActive))
                    y += 24
                    for line in lines {
                        if y > pageH - 60 { ctx.beginPage(); y = 48 }
                        draw("•  \(line)", at: CGPoint(x: margin + 8, y: y),
                             font: .systemFont(ofSize: 12, weight: .regular), color: .darkGray)
                        y += 19
                    }
                    y += 14
                }

                if y > pageH - 80 { ctx.beginPage(); y = 48 }
                draw("Disclaimer: planning-grade estimates only. Installation and commissioning",
                     at: CGPoint(x: margin, y: y), font: .systemFont(ofSize: 9), color: .gray)
                draw("must be carried out by a licensed/certified professional. A CO alarm is mandatory.",
                     at: CGPoint(x: margin, y: y + 13), font: .systemFont(ofSize: 9), color: .gray)
            }
            return url
        } catch {
            return nil
        }
    }

    private static func draw(_ text: String, at point: CGPoint, font: UIFont, color: UIColor) {
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
        (text as NSString).draw(at: point, withAttributes: attrs)
    }
}
