# CLCL Empty Data Remover Plugin

CLCL用のプラグインです。空データがコピーされた際に自動的に削除し、直近のデータをクリップボードに設定します。

## 機能

- 空のクリップボードデータ（2バイト）を自動検出
- 検出した空データを履歴から削除
- 削除後、直近のデータをクリップボードに設定

## 動作環境

- Windows 11 x64
- CLCL Ver 2.1.3

## インストール方法

1. CLCLのオプション画面を開く（タスクトレイアイコンを右クリック → オプション）
2. 「ツール」タブを開く
3. `tool_empty_remover.dll` をツール一覧にドラッグ&ドロップ
4. 「Empty Data Remover」を選択して追加
5. 「履歴にデータが追加された時」にチェックが入っていることを確認
6. OKをクリック

## 参考リンク

- [CLCL 公式サイト](https://nakka.com/soft/clcl/)
- [CLCL GitHub](https://github.com/nakkag/CLCL)
