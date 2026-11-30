# <div align="center">

  <h1>GlassNote</h1>
  <p><b>유리처럼 투명한 감성의 iOS 필기 & 메모 앱</b></p> 


## 📱 앱 소개

**GlassNote**는 반투명 유리 질감(Glassmorphism) 디자인에 자유로운 손글씨 필기, 사진 편집, 글자 추출(OCR) 기능을 담은 iOS 메모 앱입니다.

**💡 PencilKit 없이 구현한 드로잉 엔진**  
애플 기본 프레임워크인 `PencilKit`에 의존하지 않고, **SwiftUI `Canvas`와 `CoreGraphics`만으로 필기부터 도형·사진 변형까지 구현**했습니다.  
이를 통해 기본 툴바의 제약을 벗어나 앱만의 유리 감성 UI와 자유로운 데이터 저장 구조를 완벽하게 커스텀했습니다.

## 📸 미리보기

| 펜, 지우개, 사각형 | 사진, 구독 결제 |
| :---: | :---: |
| <video src="https://github.com/user-attachments/assets/d2518a06-d769-4c27-9a75-111a3c3bb8f9" width="250" controls></video> | <video src="https://github.com/user-attachments/assets/ac941db3-2559-4070-9ec7-50c00f9ff2ee" width="250" controls></video> |

## ✨ 주요 기능

* **자유로운 필기 & 그리기:** 펜, 지우개, 사각형, 텍스트 도구와 색상·굵기 조절 지원
* **편리한 종이 확장:** 화면 아래까지 필기하면 노트가 자동으로 길어지며, `읽기전용` / `필기전용` 모드로 편하게 스크롤 가능
* **사진 추가 및 크기 조절:** 카메라나 앨범에서 사진을 불러오고, 모서리 핸들을 드래그해 원하는 크기로 조절
* **사진 속 글자 추출 (OCR):** 사진에서 텍스트를 자동으로 인식해 메모에 바로 입력
* **실행 취소 / 다시 실행:** 잘못 그린 획이나 작업을 언제든 되돌리기(Undo / Redo) 가능
* **자동 저장:** 작성한 모든 필기와 메모는 기기 내부(CoreData)에 안전하게 저장


## 🛠 사용 기술

* **화면 구성:** SwiftUI, UIKit
* **필기 및 그래픽:** SwiftUI Canvas, CoreGraphics
* **데이터 저장:** CoreData
* **기타 기능:** Vision (텍스트 인식), StoreKit (인앱 결제), Keychain (보안 저장)


## 📚 참고 오픈소스 (Credits)

* **[Asana / Drawsana](https://github.com/Asana/Drawsana)** (MIT License)
  * 커스텀 드로잉 엔진의 도형(`Shape`) 및 도구(`Tool`) 구조 설계와 부드러운 곡선 렌더링 방식을 참고하여 구현했습니다.
