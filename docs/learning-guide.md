# DropletSandbox コード学習ガイド

このドキュメントは、DropletSandbox のコードを読み進めるための学習ガイドです。
Swift/SwiftUI 初学者向けに、読む順番と各ファイルで登場する文法を丁寧に解説します。

---

## 読む順番

コードは **下のレイヤーから上へ** 読み進めるのがおすすめです。

```
Step 1: Model/Droplet.swift          ← データの形を理解する
Step 2: Utility/ColorBlending.swift   ← 純粋な関数を1つだけ理解する
Step 3: Model/PhysicsEngine.swift     ← ロジックの中心を理解する
Step 4: ViewModel/DropletViewModel.swift ← 状態管理を理解する
Step 5: View/ContentView.swift        ← アプリの骨組みを理解する
Step 6: View/ToolbarView.swift        ← 小さなUIパーツを理解する
Step 7: View/DropletCanvas.swift      ← 描画とジェスチャーを理解する
```

この順番にしている理由は、**依存関係の方向** に沿っているからです。
`Droplet.swift` は他のファイルに依存していませんが、他の全ファイルが `Droplet` を使います。
先に「使われる側」を理解してから「使う側」を読むと、迷子になりにくいです。

---

## Step 1: Model/Droplet.swift — データの形を知る

このファイルには3つの型が定義されています。アプリ全体の「語彙」になる最も重要なファイルです。

### 1-1. DropletColor（色を表す構造体）

```swift
struct DropletColor: Equatable {
    var red: CGFloat
    var green: CGFloat
    var blue: CGFloat
    var alpha: CGFloat = 1.0
    // ...
}
```

**学べる文法:**

| 文法 | コードでの使われ方 | 意味 |
|------|-------------------|------|
| `struct` | `struct DropletColor` | 値型の定義。コピーされるとき中身ごと複製される |
| `: Equatable` | `struct DropletColor: Equatable` | プロトコル準拠。`==` で比較できるようになる |
| `var` vs `let` | `var red: CGFloat` | `var` は変更可能、`let` は変更不可 |
| デフォルト値 | `var alpha: CGFloat = 1.0` | 引数を省略したとき使われる値 |
| `CGFloat` | `var red: CGFloat` | Core Graphics の浮動小数点型。画面描画で多用 |

**Computed Property（計算プロパティ）:**

```swift
var swiftUIColor: Color {
    Color(red: red, green: green, blue: blue, opacity: alpha)
}
```

- 値を保持するのではなく、**アクセスされるたびに計算して返す** プロパティ
- `{ }` の中に `return` を書くか、1行なら省略できる（ここでは省略）
- `DropletColor` は計算用の独自型、`Color` は SwiftUI の描画用の型。この計算プロパティが橋渡しをしている

**`min()` 関数:**

```swift
var lighterTint: Color {
    Color(
        red: min(red + 0.3, 1.0),  // red + 0.3 と 1.0 の小さい方を返す
        // ...
    )
}
```

- `min(a, b)` は a と b の小さい方を返す組み込み関数
- 色の値は 0.0〜1.0 の範囲なので、1.0 を超えないようにしている

### 1-2. PresetColors（プリセット色の定義）

```swift
enum PresetColors {
    static let blue = DropletColor(red: 0.2, green: 0.5, blue: 1.0)
    // ...
    static let all: [DropletColor] = [blue, red, green, amber]
}
```

**学べる文法:**

| 文法 | コードでの使われ方 | 意味 |
|------|-------------------|------|
| `enum`（ケースなし） | `enum PresetColors` | インスタンスを作れない名前空間として使う技法 |
| `static let` | `static let blue = ...` | 型に紐づく定数。`PresetColors.blue` でアクセス |
| 配列リテラル | `[blue, red, green, amber]` | `[DropletColor]` 型の配列を作る |

**なぜ `enum` なのか？**

`case` が1つもない `enum` はインスタンスを作れません。
つまり `let x = PresetColors()` はコンパイルエラーになります。
「定数をまとめるだけの箱」として使う Swift のイディオムです。

### 1-3. Droplet（水滴を表す構造体）

```swift
struct Droplet: Identifiable, Equatable {
    let id: UUID
    var position: CGPoint
    var radius: CGFloat
    var color: DropletColor
    var velocity: CGVector

    var area: CGFloat { .pi * radius * radius }

    init(
        id: UUID = UUID(),
        position: CGPoint,
        radius: CGFloat = 20.0,
        color: DropletColor = PresetColors.blue,
        velocity: CGVector = .zero
    ) {
        self.id = id
        self.position = position
        self.radius = radius
        self.color = color
        self.velocity = velocity
    }
}
```

**学べる文法:**

| 文法 | コードでの使われ方 | 意味 |
|------|-------------------|------|
| `Identifiable` | `struct Droplet: Identifiable` | `id` プロパティを持つことを保証するプロトコル。SwiftUI の `ForEach` で必要 |
| `UUID` | `let id: UUID` | ユニバーサルに一意な識別子。`UUID()` で毎回異なる値が生成される |
| `let` vs `var` | `let id` / `var position` | `id` は作成後に変えない。`position` は移動で変わる |
| `CGPoint` | `var position: CGPoint` | x, y 座標を持つ構造体 |
| `CGVector` | `var velocity: CGVector` | dx, dy を持つベクトル。速度の方向と大きさを表す |
| `.pi` | `.pi * radius * radius` | `CGFloat.pi` の省略形。型が `CGFloat` と推論されるため |
| カスタム `init` | `init(id: UUID = UUID(), ...)` | デフォルト引数付きの初期化子。必須は `position` だけ |
| `self.` | `self.id = id` | 引数名とプロパティ名が同じとき、プロパティ側を `self.` で区別 |

**`let` と `var` の使い分けのコツ:**

- `let id` — 水滴が作られた後に ID は変わらない → `let`
- `var position` — ドラッグで常に変わる → `var`
- 「変わる可能性があるか？」で決める。迷ったら `let` で始めて、コンパイラに怒られたら `var` にする

---

## Step 2: Utility/ColorBlending.swift — 純粋関数を読む

```swift
func blendColors(
    _ a: DropletColor, areaA: CGFloat,
    _ b: DropletColor, areaB: CGFloat
) -> DropletColor {
    let totalArea = areaA + areaB
    guard totalArea > 0 else { return a }

    return DropletColor(
        red: (areaA * a.red + areaB * b.red) / totalArea,
        // ...
    )
}
```

**学べる文法:**

| 文法 | コードでの使われ方 | 意味 |
|------|-------------------|------|
| 自由関数 | `func blendColors(...)` | どの型にも属さない関数。テストしやすい |
| `_`（引数ラベル省略） | `_ a: DropletColor` | 呼ぶ側でラベルを省略できる。`blendColors(colorA, areaA: 100, ...)` |
| `-> DropletColor` | 戻り値の型 | 関数が何を返すかを宣言 |
| `guard ... else` | `guard totalArea > 0 else { return a }` | 条件を満たさなければ早期リターン。「ガード節」 |

**`guard` について詳しく:**

```swift
guard totalArea > 0 else { return a }
```

これは「`totalArea` が 0 以下ならここで処理を打ち切る」という意味です。
`if` で書き換えると：

```swift
if totalArea <= 0 {
    return a
}
```

`guard` を使う利点は、**正常系のコードのインデントが深くならない** こと。
Swift では「異常なケースを先に弾いて、残りを正常系として書く」スタイルが好まれます。

**`_`（引数ラベル省略）について詳しく:**

Swift の関数は呼び出し時にラベルをつけるのがデフォルトです：

```swift
// ラベルあり（デフォルト）
func greet(name: String) { }
greet(name: "Taro")

// ラベル省略（_ を使う）
func greet(_ name: String) { }
greet("Taro")
```

`blendColors` は `_ a` と `_ b` にラベル省略をつけているので、
呼ぶ側は `blendColors(colorA, areaA: 100, colorB, areaB: 200)` と自然に読めます。

---

## Step 3: Model/PhysicsEngine.swift — ロジックの中心

このファイルが最も長く（約120行）、アプリのコアロジックを担っています。

### 3-1. 構造体と定数

```swift
struct PhysicsEngine {
    var boundarySize: CGSize = .zero
    let mergeFactor: CGFloat = 0.7
    let dampingFactor: CGFloat = 0.95
}
```

- `PhysicsEngine` は**状態をほとんど持たない** struct。`boundarySize` だけが外から変わる
- `mergeFactor` と `dampingFactor` は `let` で固定値。チューニング用の定数

### 3-2. step() — 1フレームの処理

```swift
func step(_ droplets: [Droplet], dt: CGFloat, draggedID: UUID? = nil) -> [Droplet] {
    guard !droplets.isEmpty else { return droplets }
    var result = applyVelocity(droplets, dt: dt, draggedID: draggedID)
    result = applyDamping(result, draggedID: draggedID)
    result = detectMerges(result)
    result = enforceBoundaries(result)
    return result
}
```

**学べる文法:**

| 文法 | コードでの使われ方 | 意味 |
|------|-------------------|------|
| `[Droplet]` | 配列型 | `Array<Droplet>` の省略形 |
| `UUID?` | `draggedID: UUID?` | Optional型。値があるかもしれないし `nil` かもしれない |
| `= nil` | デフォルト引数 | 省略時は `nil`（ドラッグ中の水滴がない状態） |
| `!` (否定) | `!droplets.isEmpty` | `isEmpty` の結果を反転。「空でなければ」 |

**関数設計のポイント:**
`step()` は **入力（配列）を受け取って、新しい配列を返す** 設計です。
元の配列を書き換える（破壊的変更）のではなく、新しい配列を作って返します。
これにより、テストで「入力 → 出力」を簡単に検証できます。

### 3-3. map() — 配列の各要素を変換する

```swift
func applyVelocity(_ droplets: [Droplet], dt: CGFloat, draggedID: UUID? = nil) -> [Droplet] {
    droplets.map { droplet in
        if droplet.id == draggedID { return droplet }
        var d = droplet
        d.position.x += d.velocity.dx * dt
        d.position.y += d.velocity.dy * dt
        return d
    }
}
```

**`map` は Swift で最も重要な高階関数の一つです。**

- `配列.map { 要素 in 変換処理 }` — 各要素に変換を適用して新しい配列を返す
- 元の配列は変更されない（非破壊的）
- `{ droplet in ... }` の部分は **クロージャ（無名関数）** と呼ばれる

for ループで書き換えるとこうなります：

```swift
var result: [Droplet] = []
for droplet in droplets {
    if droplet.id == draggedID {
        result.append(droplet)
        continue
    }
    var d = droplet
    d.position.x += d.velocity.dx * dt
    d.position.y += d.velocity.dy * dt
    result.append(d)
}
return result
```

`map` を使う利点：
- `var result` の宣言が不要（変更可能な変数が減る）
- 「配列の変換」という意図が関数名から一目でわかる

**`var d = droplet` について:**

`Droplet` は `struct`（値型）なので、`var d = droplet` でコピーが作られます。
`d` を変更しても元の `droplet` には影響しません。
これが `struct` の重要な特性：**代入するとコピーされる**。

### 3-4. detectMerges() — 衝突検出とマージ

```swift
for i in 0..<result.count {
    for j in (i + 1)..<result.count {
        let dx = result[i].position.x - result[j].position.x
        let dy = result[i].position.y - result[j].position.y
        let dist = sqrt(dx * dx + dy * dy)
        let threshold = (result[i].radius + result[j].radius) * mergeFactor

        if dist < threshold {
            // マージ処理...
        }
    }
}
```

**学べる文法:**

| 文法 | コードでの使われ方 | 意味 |
|------|-------------------|------|
| `0..<count` | `for i in 0..<result.count` | 半開区間。0 から count-1 まで |
| `(i+1)..<count` | `for j in (i + 1)..<result.count` | i より後ろの要素だけチェック（重複を避ける） |
| `while` + フラグ | `while merged { merged = false; ... }` | マージが起きなくなるまで繰り返す |

**マージのアルゴリズム:**

1. 全ペアの距離を計算（二重ループ）
2. 距離 < 閾値 なら合体
3. 合体後に新しい水滴が別の水滴と重なるかもしれないので、もう一度チェック（`while merged`）

**`result.remove(at: j)` → `result.remove(at: i)` の順番が大事:**

j > i なので、先に j を消すと i のインデックスはズレません。
逆にすると j のインデックスが1つズレてバグになります。

---

## Step 4: ViewModel/DropletViewModel.swift — 状態管理

### 4-1. クラス定義とプロパティラッパー

```swift
@MainActor
final class DropletViewModel: ObservableObject {
    @Published private(set) var droplets: [Droplet] = []
    @Published var selectedColor: DropletColor = PresetColors.blue

    var physics = PhysicsEngine()
    private(set) var draggedDropletID: UUID?
}
```

**ここが最も SwiftUI らしい部分です。新しい概念が多いので、1つずつ解説します。**

| 文法 | 意味 |
|------|------|
| `class` | 参照型。`struct` と違い、コピーではなく参照を共有する |
| `final` | このクラスを継承できなくする。パフォーマンス最適化にもなる |
| `ObservableObject` | 「変更を監視できるオブジェクト」プロトコル。SwiftUI がこれを監視して画面を更新する |
| `@Published` | このプロパティが変わったとき、SwiftUI に「変わったよ」と通知する |
| `private(set)` | 外から読めるが、書き込みはこのクラス内のみ。読み取り専用インターフェース |
| `@MainActor` | このクラスのメソッドは全てメインスレッドで実行される |

**`struct` でなく `class` を使う理由:**

SwiftUI の `@StateObject` / `@ObservedObject` は `ObservableObject` プロトコルに準拠した型を要求します。
`ObservableObject` は class にしか準拠できません（`struct` では不可）。
ViewModel は「画面が参照する共有オブジェクト」なので、参照型である `class` が適切です。

**`@Published private(set)` の意味:**

```swift
@Published private(set) var droplets: [Droplet] = []
```

- `@Published` → 値が変わるとViewに通知
- `private(set)` → 外から `viewModel.droplets = [...]` はできない
- `var` → クラス内からは変更可能

この組み合わせで「外部からは読み取り専用だが、変更は通知される」という安全なインターフェースを作れます。

### 4-2. Optional のアンラップ

```swift
func beginDrag(at position: CGPoint) -> UUID? {
    for droplet in droplets.reversed() {
        let dx = droplet.position.x - position.x
        let dy = droplet.position.y - position.y
        let dist = sqrt(dx * dx + dy * dy)
        if dist <= droplet.radius {
            draggedDropletID = droplet.id
            return droplet.id
        }
    }
    return nil  // どの水滴にも当たらなかった
}
```

- 戻り値は `UUID?`（Optional）。見つからなかったら `nil` を返す
- `.reversed()` で配列を逆順にして、最後に追加された（画面上で一番上の）水滴から探す

```swift
func updateDrag(id: UUID, to position: CGPoint) {
    guard let index = droplets.firstIndex(where: { $0.id == id }) else { return }
    droplets[index].position = position
    droplets[index].velocity = .zero
}
```

**`guard let` — Optional のアンラップ:**

- `firstIndex(where:)` は `Int?` を返す（見つからなかったら `nil`）
- `guard let index = ...` で `nil` でなければ `index` にアンラップ（中身を取り出す）
- `nil` だった場合は `else { return }` で早期リターン

**`$0` — クロージャの省略記法:**

```swift
droplets.firstIndex(where: { $0.id == id })
```

- `$0` はクロージャの第1引数を表す省略記法
- フル記法だと `{ droplet in droplet.id == id }`
- 短いクロージャでは `$0` がよく使われる

### 4-3. if let — もう一つのアンラップ方法

```swift
func tick(dt: CGFloat) {
    guard !droplets.isEmpty else { return }
    let newDroplets = physics.step(droplets, dt: dt, draggedID: draggedDropletID)
    if newDroplets != droplets {
        droplets = newDroplets
    }
    if let dragID = draggedDropletID,
       !droplets.contains(where: { $0.id == dragID }) {
        draggedDropletID = nil
    }
}
```

- `if let dragID = draggedDropletID` — `draggedDropletID` が `nil` でなければ `dragID` に取り出す
- `,` で条件をつなげる — AND 条件。`dragID` が取り出せて、かつ、その ID の水滴がもう存在しなければ
- `newDroplets != droplets` — 変化があったときだけ代入。不要な画面更新を防ぐ最適化

---

## Step 5: View/ContentView.swift — アプリの骨組み

```swift
struct ContentView: View {
    @StateObject private var viewModel = DropletViewModel()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.086, blue: 0.157),
                    Color(red: 0.102, green: 0.04, blue: 0.157)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                DropletCanvas(viewModel: viewModel)
                ToolbarView(
                    selectedColor: $viewModel.selectedColor,
                    onClear: { viewModel.clearAll() }
                )
            }
        }
    }
}
```

**学べる文法:**

| 文法 | コードでの使われ方 | 意味 |
|------|-------------------|------|
| `: View` | `struct ContentView: View` | SwiftUI の View プロトコルに準拠 |
| `body` | `var body: some View` | View が表示する内容を定義する必須プロパティ |
| `some View` | 戻り値型 | 「View プロトコルに準拠した何かの型」（Opaque Type） |
| `@StateObject` | `@StateObject private var viewModel` | View が所有する ObservableObject。View の寿命と一致 |
| `$` (Binding) | `$viewModel.selectedColor` | 双方向バインディング。子ビューから値を変更できるようにする |
| `{ viewModel.clearAll() }` | クロージャ | ボタンが押されたときに実行される処理 |

**`@StateObject` vs `@ObservedObject`:**

| プロパティラッパー | 誰が所有するか | いつ使うか |
|-------------------|--------------|----------|
| `@StateObject` | この View が作成・所有 | ViewModel を最初に作る場所（ContentView） |
| `@ObservedObject` | 外から渡される | ViewModel を受け取って使う場所（DropletCanvas） |

`@StateObject` で作った ViewModel は View が再描画されても作り直されません。
`@ObservedObject` だと再描画のたびに新しいインスタンスが作られる可能性があります。

**レイアウトの構造:**

```
ZStack {                    ← 奥から手前に重ねる
    LinearGradient           ← 背景グラデーション（一番奥）
    VStack {                 ← 上から下に並べる
        DropletCanvas        ← 水滴のキャンバス（上）
        ToolbarView          ← ツールバー（下）
    }
}
```

---

## Step 6: View/ToolbarView.swift — 小さなUIパーツ

```swift
struct ToolbarView: View {
    @Binding var selectedColor: DropletColor
    let onClear: () -> Void
    // ...
}
```

**学べる文法:**

| 文法 | コードでの使われ方 | 意味 |
|------|-------------------|------|
| `@Binding` | `@Binding var selectedColor` | 親ビューの値への双方向参照。変更すると親にも反映される |
| `() -> Void` | `let onClear: () -> Void` | 引数なし・戻り値なしの関数型。コールバック |

**`@Binding` の仕組み:**

```
ContentView:  @StateObject var viewModel   ← 値の実体
                    ↓ $viewModel.selectedColor (Binding を渡す)
ToolbarView:  @Binding var selectedColor    ← 参照
```

ToolbarView で `selectedColor = preset` と書くと、ContentView の `viewModel.selectedColor` も変わります。
これが「双方向バインディング」です。

**ForEach + enumerated():**

```swift
ForEach(Array(PresetColors.all.enumerated()), id: \.offset) { _, preset in
    Circle()
        .fill(preset.swiftUIColor)
        // ...
}
```

- `enumerated()` は `(offset: Int, element: DropletColor)` のタプルを返す
- `id: \.offset` で各要素をインデックスで識別
- `{ _, preset in ... }` — `_` で offset は使わない、`preset` で色を使う
- SwiftUI の `ForEach` はリストを動的に生成するのに使う

**三項演算子:**

```swift
lineWidth: selectedColor == preset ? 2.5 : 0
```

`条件 ? 真の値 : 偽の値` — 選択中の色なら白い枠を表示、そうでなければ枠なし。

---

## Step 7: View/DropletCanvas.swift — 描画とジェスチャー

このファイルが最も複雑で、SwiftUI の多くの機能を使っています。

### 7-1. プロパティラッパーの使い分け

```swift
struct DropletCanvas: View {
    @ObservedObject var viewModel: DropletViewModel  // 外から受け取る
    @State private var draggedID: UUID?               // この View 内だけの状態
    @State private var canvasSize: CGSize = .zero     // この View 内だけの状態
}
```

| ラッパー | スコープ | 用途 |
|---------|---------|------|
| `@ObservedObject` | アプリ全体の共有状態 | ViewModel（水滴の配列、選択色など） |
| `@State` | この View だけのローカル状態 | ドラッグ中の ID、キャンバスサイズ |

### 7-2. GeometryReader — 画面サイズの取得

```swift
GeometryReader { geometry in
    // geometry.size でこの領域のサイズを取得できる
}
```

- SwiftUI では View のサイズを直接知ることができない
- `GeometryReader` を使うと、その中の `geometry.size` でサイズが取れる
- このサイズを ViewModel に渡して境界判定に使う

### 7-3. TimelineView — 毎フレーム再描画

```swift
TimelineView(.animation) { timeline in
    Canvas { context, size in
        for droplet in viewModel.droplets {
            drawDroplet(droplet, in: &context)
        }
    }
}
```

- `TimelineView(.animation)` は画面のリフレッシュレート（60fps）に合わせてクロージャを呼ぶ
- `Canvas` は低レベルの描画 API。UIKit の `draw(_:)` に似ている
- `&context` の `&` は **inout 参照**。`context` を変更可能な形で渡すという意味

### 7-4. Canvas 描画 — 3レイヤーで水滴を描く

```swift
private func drawDroplet(_ droplet: Droplet, in context: inout GraphicsContext) {
    // Layer 1: Glow（ぼんやり光る外側）
    // Layer 2: Body（水滴の本体）
    // Layer 3: Specular highlight（光の反射点）
}
```

各レイヤーは同じパターンで描かれます：

```swift
// 1. 矩形を定義（楕円の外接矩形）
let rect = CGRect(x: ..., y: ..., width: ..., height: ...)
// 2. グラデーションを定義
let gradient = Gradient(colors: [中心の色, 端の色])
// 3. 楕円を塗りつぶす
context.fill(
    Path(ellipseIn: rect),          // 矩形に内接する楕円のパス
    with: .radialGradient(          // 放射状グラデーションで塗る
        gradient,
        center: centerPoint,
        startRadius: 0,
        endRadius: r
    )
)
```

### 7-5. DragGesture — タップとドラッグの統一処理

```swift
private var dragGesture: some Gesture {
    DragGesture(minimumDistance: 0)
        .onChanged { value in
            if draggedID == nil {
                draggedID = viewModel.beginDrag(at: value.startLocation)
            }
            if let id = draggedID {
                viewModel.updateDrag(id: id, to: value.location)
            }
        }
        .onEnded { value in
            if let id = draggedID {
                viewModel.endDrag(id: id)
            } else {
                let dist = hypot(value.translation.width, value.translation.height)
                if dist < 5 {
                    viewModel.addDroplet(at: value.startLocation)
                }
            }
            draggedID = nil
        }
}
```

**設計の工夫:**

1つの `DragGesture(minimumDistance: 0)` で「タップ」と「ドラッグ」の両方を処理しています。

| 操作 | 判定ロジック |
|------|------------|
| ドラッグ | `onChanged` で水滴にヒット → `draggedID` にIDがセットされる |
| タップ | `onEnded` で `draggedID` が nil（何もドラッグしていない）かつ移動量 < 5pt |

**`value.startLocation` vs `value.location`:**

- `startLocation` — タッチが始まった座標（固定）
- `location` — 現在の指の座標（移動で変わる）
- `translation` — 開始位置からの移動量

### 7-6. Timer + onReceive — 物理シミュレーションの駆動

```swift
.onReceive(Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()) { _ in
    viewModel.tick(dt: 1.0 / 60.0)
}
```

- `Timer.publish(every:)` — 指定間隔で値を発行する Combine パブリッシャー
- `.autoconnect()` — 購読時に自動的にタイマーを開始
- `.onReceive` — パブリッシャーから値を受け取るたびにクロージャを実行
- `{ _ in ... }` — タイマーの値（Date）は使わないので `_` で捨てる

つまり「1/60秒ごとに `viewModel.tick()` を呼んで物理シミュレーションを1ステップ進める」仕組みです。

---

## まとめ: ファイル間のデータの流れ

```
[ユーザーがタップ]
    ↓ DragGesture (DropletCanvas.swift)
    ↓ viewModel.addDroplet(at:)
    ↓ DropletViewModel.swift: droplets に追加
    ↓ @Published が変更を通知
    ↓ Canvas が再描画
    ↓ drawDroplet() で3レイヤー描画
[画面に水滴が表示される]

[1/60秒ごと]
    ↓ Timer → onReceive (DropletCanvas.swift)
    ↓ viewModel.tick(dt:)
    ↓ physics.step(droplets, dt:)  (PhysicsEngine.swift)
    ↓   applyVelocity → applyDamping → detectMerges → enforceBoundaries
    ↓ droplets が更新される
    ↓ @Published が変更を通知
    ↓ Canvas が再描画
[水滴が動く / 合体する / 止まる]
```

---

## 文法の横断索引

コード内で登場する Swift 文法を、初学者が引きやすいように一覧にまとめます。

### 型の定義

| 文法 | 登場ファイル | 一言 |
|------|------------|------|
| `struct` | Droplet, PhysicsEngine, 全View | 値型。コピーで渡される |
| `class` | DropletViewModel | 参照型。参照を共有する |
| `enum`（ケースなし） | PresetColors | 名前空間として使う |
| `protocol 準拠` | `: Equatable`, `: Identifiable`, `: View` | 型が持つべき能力を宣言 |

### プロパティ

| 文法 | 登場ファイル | 一言 |
|------|------------|------|
| `let` / `var` | 全ファイル | 不変 / 可変 |
| Computed Property | Droplet (`area`), DropletColor (`swiftUIColor`) | アクセス時に計算 |
| `static let` | PresetColors | 型に紐づく定数 |
| `private(set)` | DropletViewModel | 外から読めるが書けない |

### SwiftUI プロパティラッパー

| ラッパー | 登場ファイル | 一言 |
|---------|------------|------|
| `@StateObject` | ContentView | ViewModel を作成・所有 |
| `@ObservedObject` | DropletCanvas | ViewModel を外から受け取る |
| `@State` | DropletCanvas | View 内のローカル状態 |
| `@Binding` | ToolbarView | 親ビューの値への双方向参照 |
| `@Published` | DropletViewModel | 変更を View に通知 |
| `@MainActor` | DropletViewModel | メインスレッド保証 |

### 制御構文

| 文法 | 登場ファイル | 一言 |
|------|------------|------|
| `guard ... else` | ColorBlending, DropletViewModel, PhysicsEngine | 異常系を先に弾く |
| `if let` | DropletViewModel, DropletCanvas | Optional のアンラップ |
| `for ... in` | PhysicsEngine, DropletCanvas | ループ |
| `while` | PhysicsEngine (`detectMerges`) | 条件付きループ |
| `0..<count` | PhysicsEngine | 半開区間 |

### 関数・クロージャ

| 文法 | 登場ファイル | 一言 |
|------|------------|------|
| `func` | 全ファイル | 関数定義 |
| `_ label` | ColorBlending, PhysicsEngine | 引数ラベル省略 |
| `-> 型` | ColorBlending, PhysicsEngine | 戻り値の型 |
| `.map { }` | PhysicsEngine | 配列の各要素を変換 |
| `$0` | DropletViewModel | クロージャの第1引数の省略記法 |
| `{ 引数 in 処理 }` | DropletCanvas, PhysicsEngine | クロージャ（無名関数） |
| `() -> Void` | ToolbarView | 関数型（コールバック） |
| `&context` | DropletCanvas | inout 参照渡し |
