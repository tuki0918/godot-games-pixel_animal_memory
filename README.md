# Pixel Animal Memory

Godot Engine 4.6.2 向けの、一人用ドット風神経衰弱ゲームです。表示されたカードから同じ動物のペアを探し、クリアタイムを競います。

![Pixel Animal Memory gameplay](recordings/pixel-animal-memory-play.gif)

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

## 録画方法

Godot の Movie Maker 機能で録画できます。

通常のシーン表示を録画する場合:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path . --scene res://scenes/main.tscn --write-movie recordings/pixel-animal-memory-scene.avi --fixed-fps 60 --quit-after 240
```

自動プレイ付きで録画する場合:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path . --scene res://scenes/main.tscn --write-movie recordings/pixel-animal-memory-play.avi --fixed-fps 60 --quit-after 360 -- --recording-demo
```

`--recording-demo` は録画確認用の起動引数です。通常起動では自動プレイされません。

## GIF 変換方法

録画した AVI を README や itch.io ページに載せやすい GIF へ変換するには、ffmpeg を使います。

```bash
ffmpeg -y -i recordings/pixel-animal-memory-play.avi -vf "fps=12,scale=480:-1:flags=lanczos,palettegen" recordings/pixel-animal-memory-play-palette.png
ffmpeg -y -i recordings/pixel-animal-memory-play.avi -i recordings/pixel-animal-memory-play-palette.png -lavfi "fps=12,scale=480:-1:flags=lanczos[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=3" recordings/pixel-animal-memory-play.gif
```

## itch.io 向け Web 書き出し

1. Godot の Export 画面で Web 用テンプレートをインストールします。
2. `Web itch.io` プリセットを選び、`build/web/index.html` に書き出します。
3. `build/web` の中身を zip 化して itch.io にアップロードします。
4. itch.io の Kind of project は `HTML`、Viewport dimensions は `960 x 640` から始めると確認しやすいです。

## 素材

- `assets/animal_icons.png`: `imagegen` built-in tool で生成した動物ドットアイコン素材
