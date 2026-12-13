# Sample PR Output Example

Here is an example of what the agent should produce when this skill runs:

---

### PR Title Proposal
- `feat(settings): add keyword search for application settings`

---

### PR Body

```markdown
## 概要 (Summary)
アプリケーションの設定項目が増えたことに伴う視認性低下を解消するため、設定画面上部にキーワード検索バーを追加し、各種設定（テーマ、レイアウト、通知、出力設定など）をインクリメンタルに絞り込んで直接ジャンプできるようにしました。

## 変更内容 (Changes)
- **Settings UI の拡張 (`src/ui/settings-tab.ts`)**:
  - `filterSettings()` を実装し、設定項目のタイトル・説明・検索キーワードでの絞り込みに対応
  - 検索結果クリック時に対応する設定セクションへ自動スクロールするアンカーリンクを追加
- **型定義の更新 (`src/types/settings.ts`)**:
  - `SettingDefinition` インターフェースを追加し、検索用メタデータの型安全性を確保
- **ドキュメント更新**:
  - `README.md` および `README_ja.md` に設定検索機能についての記述を追加

## 動作確認・検証 (Verification)
- [x] Lint および TypeScript ビルドチェック (`npm run lint && npm run build`)
- [x] ユニットテストの通過 (`npm test`)
- [x] ローカル環境での手動動作確認:
  1. 設定画面上部の検索バーに「テーマ」や「export」を入力
  2. 一致する設定項目のみが候補に表示されることを確認
  3. 検索候補をクリックした際、対象の設定位置までスムーズにスクロールすることを確認

## 影響範囲・破壊的変更 (Impact & Breaking Changes)
- 影響範囲: 設定画面 (`SettingsTab`)
- 破壊的変更: なし（既存の設定スキーマおよび保存データとの後方互換性を維持しています）

## 関連Issue
- Closes #42
```
