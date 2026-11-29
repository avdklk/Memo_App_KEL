//
//  TextView.swift
//  GlassNote
//
//  Created by 하고 싶은 걸 하고 살자 on 12/6/25.
//
import SwiftUI
import UIKit

struct TextView: UIViewRepresentable {
    @ObservedObject var shapeManager: ShapeManager
    @ObservedObject var drawViewModel: DrawViewModel
    
    func makeUIView(context: Context) -> TextMoveView {
        let view = TextMoveView(delegate: context.coordinator)
        return view
    }
    
    func updateUIView(_ uiView: TextMoveView, context: Context) {
        uiView.setFontSize(fontSize: shapeManager.userSettings.fontSize)
        uiView.setText(text: drawViewModel.text)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, TextMoveViewDelegate {
        var parent: TextView
        
        init(_ parent: TextView) {
            self.parent = parent
        }
        
        func editEnd(text: String, rect: CGRect) {
            let newText = text.isEmpty ? parent.drawViewModel.text : text
            parent.drawViewModel.applyText(text: newText, textRect: rect)
        }
        
        func editCancel() {
            parent.drawViewModel.show()
        }
    }
}
