# OFFSUB Native

OFFSUB Native は、インターネット接続なしで個人のサブスクリプション支出を可視化できる SwiftUI 製 iOS アプリです。月額・年額の合計、ジャンル別内訳、上位サブスクを直感的に把握でき、端末ローカルに安全に保存します。

## 特徴
- 完全オフライン動作（JSON 永続化）
- 月額 / 年額サマリーカードによる支出インパクトの可視化
- ジャンル別内訳と上位サブスクのグラフ表示
- サブスク一覧からの編集・削除操作
- ローカル通知による支払い日リマインダー（任意機能）

## 要件
- Xcode 15 以降
- iOS 17 SDK（SwiftUI + Charts の利用を想定）

## セットアップ
1. Xcode で新規に **App**（SwiftUI）プロジェクトを作成し、Bundle Identifier などを設定します。
2. 生成されたプロジェクトに、本リポジトリ内の `OffsubNative/` ディレクトリ配下の Swift ファイルを追加します。
   - `OffsubApp.swift`
   - `Models/Subscription.swift`
   - `Stores/SubscriptionStore.swift`
   - `Services/NotificationManager.swift`
   - `Views/` 以下の各ファイル
   - `Utilities/Formatters.swift`
3. `Info.plist` に通知権限の説明文 (`NSUserNotificationUsageDescription`) を追加します。
4. ビルドしてシミュレーターまたは実機で動作を確認します。

## 開発ポインタ
- JSON 破損時のフェイルセーフや、フィルター/検索などのUI拡張を順次検討しています。
- 通知スケジュールは将来的に上限対策（次回のみ登録など）を実装予定です。

## ライセンス
MIT License

## 各種ポリシー
- [利用規約](TERMS_OF_USE.md)
- [プライバシーポリシー](PRIVACY_POLICY.md)
