//
//  Untitled.swift
//  GlassNote
//
//  Created by 하고 싶은 걸 하고 살자 on 11/23/25.
//
import SwiftUI
import CoreData

struct DrawView: View {
    @Environment(\.managedObjectContext) private var context
    @ObservedObject var note: Note
    @StateObject private var shapeManager: ShapeManager
    @StateObject private var drawViewModel:DrawViewModel
    @State private var didLoad = false
    
    init(note: Note, context: NSManagedObjectContext) {
        self.note = note
        let manager = ShapeManager(context: context, note: note)
        let vm = DrawViewModel(shapeManager: manager)
        
        _shapeManager = StateObject(wrappedValue: manager)
        _drawViewModel = StateObject(wrappedValue: vm)
    }
    
    var body: some View {
        GeometryReader { geoProxy in
            let paperWidth = geoProxy.size.width
            let paperHeight = geoProxy.size.height
            
            VStack(alignment: .leading) {
                toolView
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ZStack {
                            drawingView
                            
                            if drawViewModel.showTextView && !drawViewModel.isScollable {
                                
                                TextView(text: drawViewModel.text, textWidth: drawViewModel.getFontSize(), show: drawViewModel.show ,apply: drawViewModel.applyText)
                            }
                        }.frame(height: drawViewModel.height)
                        
                        Color.clear
                            .frame(height: 1)
                            .onAppear {
                                withAnimation {
                                    drawViewModel.scrollToEnd(paperSize: geoProxy.size)
                                }
                            }
                    }
                }.scrollDisabled(!drawViewModel.isScollable)
            }
            .onAppear {
                if !didLoad {
                    didLoad = true
                    drawViewModel.height = paperHeight
                    shapeManager.canvasSize = CGSize(width: paperWidth, height: drawViewModel.height)
                    shapeManager.getShape()
                    drawViewModel.toolType = .pen
                    shapeManager.tool = PenTool()
                }
            }
            .fullScreenCover(isPresented: $drawViewModel.showCamera) {
                CameraPicker(image: $drawViewModel.selectedImage)
                    .ignoresSafeArea()
            }
            .sheet(isPresented: $drawViewModel.isPickerPresented) {
                PhotoPicker(image: $drawViewModel.selectedImage)
            }
        }
    }
}

extension DrawView {
    private var toolView: some View {
        VStack(alignment: .leading, spacing: 5) {
            if drawViewModel.isScollable {
                GlassTextButton(title: "읽기전용") {
                    drawViewModel.isScollable = false
                }
            } else {
                GlassTextButton(title: "필기전용") {
                    drawViewModel.isScollable = true
                }
                HStack(spacing: 3) {
                    pen
                    rect
                    eraser
                    text
                    undo
                    redo
                    select
                    image
                    imageResize
                    ColorPicker("", selection: $drawViewModel.changedColor)
                }
            }
        }
    }
    
    private var drawingView: some View {
        ZStack {
            Canvas { context, size in
                context.withCGContext { cgContext in
                    for shape in shapeManager.shapes {
                        shape.render(in: cgContext)
                    }
                }
            }
            
            // 핸들 리사이즈 모드일 때 선택된 이미지에 핸들 표시
            if drawViewModel.toolType == .imageResize,
               let tool = drawViewModel.handleResizeTool,
               let selectedShape = tool.selectedShape {
                ResizeHandleOverlay(shape: selectedShape, activeHandle: tool.activeHandle)
            }
        }.gesture(
            SpatialTapGesture(count: 1).onEnded{ value in
                shapeManager.tab(point: value.location)
            }.simultaneously(with: DragGesture(minimumDistance: 0, coordinateSpace: .local).onChanged{ value in
                guard !drawViewModel.isScollable else {return}
                
                if shapeManager.isStart {
                    shapeManager.drawStart(point: value.location)
                } else {
                    shapeManager.drawContinue(point: value.location)
                }
            }.onEnded{ value in
                guard !drawViewModel.isScollable else {return}
                shapeManager.drawEnd(point: value.location)
            })
            .simultaneously(with:
                                MagnificationGesture()
                .onChanged { value in
                    shapeManager.drawMagnification(scale: value)
                }
                .onEnded { value in
                    shapeManager.drawEnd(point: .zero)
                }
                           ), including: drawViewModel.isScollable ? .none: .all
        )
    }
    
    private var pen: some View {
        GlassDrawToolButton(systemName: "pencil.tip", myToolType: .pen, nowToolType: drawViewModel.toolType) {
            drawViewModel.setTool(type: .pen)
            drawViewModel.isShowPenWidth.toggle()
        }
        .tooltip(isPresented: $drawViewModel.isShowPenWidth, title: "펜의 굵기", toSize: 25, value: drawViewModel.getStrokeWidth(), color: $drawViewModel.changedColor, toolWidthArr: [3, 5, 10, 15, 25])
    }
    
    private var rect: some View {
        GlassDrawToolButton(systemName: "square", myToolType: .rect, nowToolType: drawViewModel.toolType) { //rect
            drawViewModel.setTool(type: .rect)
        }
    }
    
    private var eraser: some View {
        GlassDrawToolButton(systemName: "eraser", myToolType: .eraser, nowToolType: drawViewModel.toolType) { //eraser
            drawViewModel.setTool(type: .eraser)
            drawViewModel.isShowEraserWidth.toggle()
        }
        .tooltip(isPresented: $drawViewModel.isShowEraserWidth, title: "지우개의 굵기", toSize: 25, value: drawViewModel.getEraserWidth(), toolWidthArr: [3, 5, 10, 15, 25])
        
    }
    
    private var text: some View {
        GlassDrawToolButton(systemName: "t.circle", myToolType: .text, nowToolType: drawViewModel.toolType) { //text
            drawViewModel.setTool(type: .text)
            drawViewModel.isShowTextSize.toggle()
        }
        .tooltip(isPresented: $drawViewModel.isShowTextSize, title: "텍스트 크기", toSize: 30, value: drawViewModel.getFontSize(), color: $drawViewModel.changedColor, toolWidthArr: [10, 15, 20, 25, 30]) {
            HStack(alignment: .center, spacing: 10) {
                GlassDrawToolButton(systemName: "camera", myToolType: nil, nowToolType: nil, isSelected: false) {
                    drawViewModel.showCamera = true
                }
                
                GlassDrawToolButton(systemName: "photo", myToolType: nil, nowToolType: nil, isSelected: false) {
                    drawViewModel.isPickerPresented = true
                }
            }
        }
    }
    
    private var undo: some View {
        GlassDrawToolButton(systemName: "arrow.uturn.backward.circle", myToolType: .undo, nowToolType: drawViewModel.toolType, isSelected: shapeManager.canUndo) { //undo
            drawViewModel.setTool(type: .undo)
        }
    }
    
    private var redo: some View {
        GlassDrawToolButton(systemName: "arrow.uturn.forward.circle", myToolType: .redo, nowToolType: drawViewModel.toolType, isSelected: shapeManager.canRedo) { //redo
            drawViewModel.setTool(type: .redo)
        }
    }
    
    private var select: some View {
        GlassDrawToolButton(systemName: "arrow.up.left.and.down.right.and.arrow.up.right.and.down.left", myToolType: .select, nowToolType: drawViewModel.toolType) { //select
            drawViewModel.setTool(type: .select)
            if drawViewModel.isFirstExplainSelectTool {
                drawViewModel.isExplainSelectTool = true
                drawViewModel.isFirstExplainSelectTool = false
            }
        }
        .explainTooltip(isPresented: $drawViewModel.isExplainSelectTool, title: "필기 위치를 바꾸는 기능입니다.")
    }
    
    private var image: some View {
        GlassDrawToolButton(systemName: "photo.artframe", myToolType: .image, nowToolType: drawViewModel.toolType) { //image
            drawViewModel.setTool(type: .image)
        }
        .tooltip(isPresented: $drawViewModel.isShowImageTool, edge: .top, title: "이미지를 추가해보세요.") {
            HStack(alignment: .center, spacing: 10) {
                GlassDrawToolButton(systemName: "camera", myToolType: nil, nowToolType: nil, isSelected: false) {
                    drawViewModel.showCamera = true
                }
                
                GlassDrawToolButton(systemName: "photo", myToolType: nil, nowToolType: nil, isSelected: false) {
                    drawViewModel.isPickerPresented = true
                }
            }
        }
    }
    
    private var imageResize: some View {
        GlassDrawToolButton(systemName: "crop", myToolType: .imageResize, nowToolType: drawViewModel.toolType) { //imageResize
            drawViewModel.setTool(type: .imageResize)
        }
    }
}

enum ToolType {
    case pen
    case eraser
    case rect
    case text
    case undo
    case redo
    case select
    case image
    case imageResize  // 핸들 리사이즈 도구
    case none
}
