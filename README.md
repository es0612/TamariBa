# たまり場

片付けても、同じ場所にまた物が戻る家のために。寝る前に床に残った物の場所へ印をつけ、毎晩たまる場所を見つけて、置き方を1つだけ変え、7晩で減ったかを確かめる iPhone アプリ。

- 誰の何を: 小さい子がいて、毎日片付けても同じ場所に物が戻る家
- 画面: 今夜の床 → たまり場 → ためす
- 片付けの指示も点数も出さない
- 通信なし。データは端末の中だけに置く

くわしくは [docs/concept.md](docs/concept.md)、触れる試作は [docs/prototype.html](docs/prototype.html)（ブラウザで開く）。

## 開発

- `app/TamariBa.xcodeproj` を Xcode で開く。iOS 17 以上、SwiftUI / SwiftData / Swift Testing
- プロジェクトの元は `app/project.yml`（XcodeGen）。変えて push すると、`xcodeproj` ワークフローがプロジェクトを作り直し、テストを流してコミットする
- 作業は Issue ごとに進める
