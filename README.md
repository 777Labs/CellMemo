<div align="center">

<img src="assets/icon.png" width="128" height="128" alt="CellMemo Icon" />

# CellMemo (セルメモ)

**軽快に起動し、Excelのように直感操作できるタブ型スプレッドシート・メモアプリ**

[![Release](https://img.shields.io/badge/Release-v1.0.0-238636?style=flat-square)](https://github.com/777Labs/CellMemo/releases)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%2F%2011-0078D4?style=flat-square)](https://github.com/777Labs/CellMemo)
[![License](https://img.shields.io/badge/License-Freeware-blue?style=flat-square)](LICENSE)

[📥 最新版をダウンロード (Releases)](https://github.com/777Labs/CellMemo/releases/latest)

</div>

---

## 📸 スクリーンショット

![CellMemo Screenshot](assets/screenshot.png)

---

## ✨ 主な特徴

- 🚀 **超高速・軽量起動 ＆ 選べる導入形式**:
  - Windows インストーラーによる標準導入（インストール版）と、展開するだけですぐに使えるポータブル版の両方を提供。.NET ランタイムを同梱しているため、追加ランタイムの事前インストール不要で起動します。
- 📑 **マルチタブ対応**:
  - 複数の表・メモをブラウザ感覚でタブ切り替え。`Ctrl+N` / `Ctrl+W` / ダブルクリックで自由自在に扱えます。
- 📊 **Excel と同等の直感的な操作感**:
  - カーソルキー移動、Enterでの入力モード開始、Alt+Enterでのセル内改行に対応。
  - 数式入力時にセルや範囲をクリック＆ドラッグするだけでアドレス参照を自動挿入。
  - 行番号・列番号のドラッグ選択、右クリックからの一括挿入・削除に対応。
  - 境界ドラッグ時に **ピクセルとポイントをリアルタイム表示** ＆ 数値指定でのサイズ一括変更。
- 🧮 **便利な計算・ステータス表示**:
  - ステータスバーに現在の行・列位置、選択セルの合計値・平均値・個数、文字数をリアルタイム表示。
  - `=SUM()`, `=AVERAGE()`, `=COUNT()`, `=COUNTA()`, `=MIN()`, `=MAX()`, `=ROUND()`, `=ABS()`, `=IF()`, `=CONCAT()` などの基本関数をサポート。
- 🌓 **モダンなUI ＆ ダークモード完全対応**:
  - 目に優しいダークテーマと、清潔感のあるライトテーマをワンクリックで切り替え可能。
- 🔤 **多様な文字コード・改行コード対応**:
  - UTF-8（BOM 有/無）、Shift-JIS、UTF-16、および CRLF / LF / CR を自在に切り替え可能。

---

## 📥 ダウンロードと使い方

[**Releases**](https://github.com/777Labs/CellMemo/releases) ページから、ご利用環境に合わせて **インストール版** または **ポータブル版** をダウンロードしてください。

### パターンA：インストール版（推奨）
1. `CellMemo_Setup_v1.0.0.exe` をダウンロードして実行します。
2. 画面の指示に従ってインストールを完了します。
   - **標準インストール先**: `C:\Program Files\777Labs\CellMemo`
   - スタートメニューへの登録と、任意のデスクトップアイコン作成に対応しています。
3. アンインストールは Windows の「設定」＞「アプリ」またはスタートメニューの「CellMemo をアンインストール」から行えます（アンインストール時にユーザーデータの削除有無を選択可能です）。

### パターンB：ポータブル版（インストール不要）
1. `CellMemo_Portable_v1.0.0.zip` をダウンロードし、お好みのフォルダーにすべて展開（解凍）します。
2. 展開されたフォルダー内の `CellMemo.exe` をダブルクリックして起動します。

### ユーザーデータの保存先
- 設定ファイル（`settings.json`）・タブ復元セッション・エラーログは `%LocalAppData%\777Labs\CellMemo\` に保存されます。
- 旧バージョンのデータ保存先（`%LocalAppData%\CellMemo\`）に既存の設定やセッションがある場合は、初回起動時に自動で新パスへ引き継ぎます。

---

> [!IMPORTANT]
> ### 🛡️ Windows SmartScreen 警告が出た場合
> インターネットから新しくダウンロードしたアプリを初めて起動する際、Windows によって「**Windows によって PC が保護されました**」という青い画面が表示される場合があります。
>
> これは個人開発のフリーソフトにおいてデジタル署名が未知であるために表示される標準的なセキュリティ確認画面です。以下の手順でそのまま起動できます：
> 1. 画面内の「**詳細情報**」リンクをクリックします。
> 2. 右下に表示される「**実行**」ボタンをクリックします。
> （一度実行を許可すれば、次回以降はこの画面は表示されなくなります）

---

## ⌨️ 主なショートカットキー

| ショートカット | 機能 |
| :--- | :--- |
| `Ctrl + N` | 新しいタブを開く |
| `Ctrl + W` | 現在のタブを閉じる |
| `Ctrl + O` | ファイルを開く |
| `Ctrl + S` | 上書き保存 |
| `Ctrl + Shift + S` | 名前を付けて保存 |
| `Ctrl + Z` / `Ctrl + Y` | 元に戻す / やり直し |
| `Ctrl + X` / `C` / `V` | 切り取り / コピー / 貼り付け |
| `Delete` | 選択セルの内容を消去 |
| `Enter` | セルの編集を開始 / 編集を確定して下のセルへ移動 |
| `Tab` | 編集を確定して右のセルへ移動 |
| `Alt + Enter` | セル内改行 |
| `Ctrl + F` | 検索と置換 |
| `Ctrl + マウスホイール` | 表示倍率の拡大・縮小 |

---

## 💻 動作環境

- **OS**: Windows 10 (64-bit) / Windows 11 (64-bit)
- **ランタイム**: 不要（必要な .NET 8 ランタイムが同梱されているため、追加のインストールは不要です）

---

## 🛠️ ビルド手順（開発者向け）

本プロジェクトをソースコードからビルド・パッケージングする場合は、**.NET 8 SDK** および **Inno Setup 7**（または **6**）が必要です。

```powershell
# 単体テスト → publish\ 発行 → Setup EXE ＆ Portable ZIP を一括生成
cmd /c "build.bat"
```

成功すると `dist\` フォルダに以下が出力されます：
- インストール版: `dist\CellMemo_Setup_v1.0.0.exe`
- ポータブル版: `dist\CellMemo_Portable_v1.0.0.zip`

---

## 📄 利用規約・ライセンス

本ソフトウェアは **無料（フリーウェア）** として提供されています。個人利用・商用利用を問わず、どなたでも無償でご利用いただけます。
詳細については [LICENSE](LICENSE) をご確認ください。

---

## 👤 作者 / お問い合わせ

- **開発元**: 777Labs
- **GitHub**: [https://github.com/777Labs](https://github.com/777Labs)
- **不具合報告・ご要望**: [GitHub Issues](https://github.com/777Labs/CellMemo/issues)
