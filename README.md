# Pixel Animal Memory

Godot Engine 4.6.2 向けの、一人用ドット風神経衰弱ゲームです。表示されたカードから同じ動物のペアを探し、クリアタイムを競います。

## 内容

- 難易度: 初心者 4 ペア / 中級者 6 ペア / プロ 8 ペア
- タイマー、手数、難易度別ベストタイム保存
- マウス操作のみで遊べる一画面構成
- `imagegen` で生成した動物ドットアイコンをカード絵柄として使用

## 開き方

1. Godot 4.6.2 を起動します。
2. このフォルダをプロジェクトとしてインポートします。
3. `scenes/main.tscn` を実行します。

Apple Intel 環境では、同梱の `export_presets.cfg` に `macOS Apple Intel` プリセットを用意しています。

## itch.io 向け Web 書き出し

1. Godot の Export 画面で Web 用テンプレートをインストールします。
2. `Web itch.io` プリセットを選び、`build/web/index.html` に書き出します。
3. `build/web` の中身を zip 化して itch.io にアップロードします。
4. itch.io の Kind of project は `HTML`、Viewport dimensions は `960 x 640` から始めると確認しやすいです。

## 素材

- `assets/animal_icons.png`: `imagegen` built-in tool で生成した動物ドットアイコン素材
