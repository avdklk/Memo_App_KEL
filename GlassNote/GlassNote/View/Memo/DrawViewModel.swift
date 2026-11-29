//
//  DrawViewModel.swift
//  GlassNote
//
//  Created by 이경은 on 11/29/26.
//

import Foundation
import SwiftUI

final class DrawViewModel: ObservableObject {
    private let recognizer = TextRecognizer()
    
    @ObservedObject var shapeManager: ShapeManager
    @Published var isScollable = true
    @Published var height: CGFloat = 0
    @Published var showTextView: Bool = false
    @Published var isShowPenWidth: Bool = false
    @Published var isShowEraserWidth: Bool = false
    @Published var isShowTextSize: Bool = false
    @Published var text: String = ""
    @Published var toolType: ToolType = .pen
    @Published var showCamera = false
    @Published var isShowImageTool = false
    @Published var isExplainSelectTool = false
    @Published var isFirstExplainSelectTool = true
    @Published var handleResizeTool: HandleResizeTool? = nil
    @Published var isPickerPresented = false
    
    @Published var changedColor: Color = .blue {
        didSet {
            changeColor()
        }
    }
    @Published var selectedImage: UIImage? = nil {
        didSet {
            selectImage()
        }
    }

    
    init(shapeManager: ShapeManager) {
        self.shapeManager = shapeManager
    }
    
    func scrollToEnd(paperSize: CGSize) {
        if isScollable {
            let lastPageHeight = height - paperSize.height
            let lastPageFrame = CGRect(x: 0, y: lastPageHeight, width: paperSize.width, height: paperSize.height)
            for shape in shapeManager.shapes {
                if let boundShape = shape as? ShapeWithBoundingRect, lastPageFrame.contains(boundShape.boundingRect) {
                    changeToScroll(paperSize: paperSize)
                    break
                }
            }
        }
    }
    
    func changeToScroll(paperSize: CGSize) {
        height += paperSize.height
        shapeManager.canvasSize = CGSize(width: paperSize.width, height: height)
    }
    
    func applyText(text: String, textRect: CGRect) {
        let textShape = TextShape()
        textShape.text = text
        textShape.boundingRect = textRect
        textShape.apply(userSettings: shapeManager.userSettings)
        shapeManager.addShape(shape: textShape)
        shapeManager.saveNewNoteElement()
        showTextView = false
    }
    
    func show() {
        toolType = .pen
        shapeManager.tool = PenTool()
        changedColor = Color(shapeManager.userSettings.strokeColor ?? .blue)
        text = ""
    }
    
    func changeColor() {
        switch toolType {
        case .pen:
            shapeManager.userSettings.strokeColor = UIColor(changedColor)
        case .eraser:
            print("eraser")
        case .rect:
            shapeManager.userSettings.fillColor = UIColor(changedColor)
        case .text:
            shapeManager.userSettings.fontColor = UIColor(changedColor)
        default:
            print("default")
        }
    }
    
    func selectImage() {
        if toolType == .text {
            shapeManager.tool = nil
            toolType = .text
            showTextView = true
            changedColor = Color(shapeManager.userSettings.fontColor)
            
            if let newValue = selectedImage {
                recognizer.recognizeText(from: newValue) { text in
                    self.text = text
                }
            }
        } else if toolType == .image {
            if let newValue = selectedImage {
                shapeManager.tool = ImageTool(image: newValue)
            }
        }
    }
    
    func setTool(type: ToolType) {
        switch type {
        case .pen:
            toolType = type
            shapeManager.tool = PenTool()
            changedColor = Color(shapeManager.userSettings.strokeColor ?? .blue)
            showTextView = false
        case .eraser:
            toolType = type
            let pentool = PenTool()
            pentool.setEraserMode(isEraser: true)
            shapeManager.tool = pentool
            showTextView = false
        case .rect:
            toolType = type
            shapeManager.tool = RectTool()
            changedColor = Color(shapeManager.userSettings.fillColor ?? .blue)
            showTextView = false
        case .text:
            toolType = type
            shapeManager.tool = nil
            showTextView.toggle()
            changedColor = Color(shapeManager.userSettings.fontColor)
        case .undo:
            shapeManager.undo()
            showTextView = false
        case .redo:
            shapeManager.redo()
            showTextView = false
        case .select:
            let selectTool = SelectionTool()
            toolType = type
            shapeManager.tool = selectTool
            showTextView = false
        case .image:
            toolType = type
            shapeManager.tool = TransformDrawingTool()
            isShowImageTool = true
            showTextView = false
        case .imageResize:
            toolType = type
            let tool = HandleResizeTool()
            handleResizeTool = tool
            shapeManager.tool = tool
            showTextView = false
        case .none:
            print("none")
        }
    }
    
    func getStrokeWidth() -> Binding<CGFloat> {
        return $shapeManager.userSettings.strokeWidth
    }
    
    func getEraserWidth() -> Binding<CGFloat> {
        return $shapeManager.userSettings.eraserWidth
    }
    
    func getFontSize() -> Binding<CGFloat> {
        return $shapeManager.userSettings.fontSize
    }
}
