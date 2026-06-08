# おねがいモグラたたき リリース作業引き継ぎ

## 目的

Claude in Chrome に App Store Connect 周りのリリース準備を進めてもらうための引き継ぎメモです。

## 現在の状態

- iOSアプリ本体は SwiftUI で実装済み。
- GitHub リポジトリは作成済み。
  - `https://github.com/hiranuma-shuya/onegai-mogura-tataki`
- GitHub Pages は公開済み。
  - `https://hiranuma-shuya.github.io/onegai-mogura-tataki/`
- サポートメールは確定済み。
  - `hiranuma.shuya@gmail.com`
- サービスページ、プライバシーポリシー、サポートページは作成済み。
  - `index.html`
  - `privacy-policy.html`
  - `support.html`
- アプリアイコンは `アプリアイコン/` 内のハンマーを持ったモグラ画像を採用済み。
- アプリに必要なアイコンは `OnegaiMoguraTataki/AppIcons/` に生成済み。
- 実機向け・シミュレータ向けの `xcodebuild` は成功済み。
- 最新コミット:
  - `abbaf43 Add app icon resources`
  - `bc15e8a Prepare app site for GitHub Pages`

## 注意点

- `アプリアイコン/` フォルダは元画像候補素材で、Git未追跡のまま残っています。
- アプリ内に必要なアイコンPNGは `OnegaiMoguraTataki/AppIcons/` に入っていて、これはコミット済みです。
- App Store Connect本番用のBundle IDとIAP商品IDはまだ確定作業が必要です。
- 現在のコード内Product IDはローカル/仮設定の可能性があるため、本番登録時に必ず確認してください。

## 次にやること

### 1. App Store Connectでアプリ作成

App Store Connectで新規アプリを作成してください。

入力候補:

- アプリ名: `おねがいモグラたたき`
- プライマリ言語: `日本語`
- カテゴリ: `ゲーム`
- サブカテゴリ候補:
  - `ファミリー`
  - `教育`
  - `カジュアル`
- 対象年齢: 子ども向け。年齢レーティング質問は慎重に回答。
- SKU: 任意。例: `onegai-mogura-tataki-ios`

Bundle IDはApple Developer側で正式に作成してからApp Store Connectに紐づける必要があります。

### 2. Bundle ID

本番Bundle ID:

```text
com.hiranumashuya.onegaimoguratataki
```

Xcode側のBundle IDは本番値に変更済みです。

```text
PRODUCT_BUNDLE_IDENTIFIER = com.hiranumashuya.onegaimoguratataki
```

UITestターゲット:

```text
com.hiranumashuya.onegaimoguratataki.UITests
```

### 3. In-App Purchase商品を作成

アプリは買い切りアンロック型の想定です。

商品タイプ:

```text
非消耗型
```

商品ID:

```text
com.hiranumashuya.onegaimoguratataki.fullunlock
```

Xcode側のStoreKit設定とコード内Product IDもこの値に変更済みです。

商品名候補:

```text
ぜんぶあそべるパック
```

説明候補:

```text
すべてのステージを開放して、もっとたくさん遊べます。
```

価格帯は未決定。子ども向け・保護者向けの買い切りなので、まずは低価格帯がよさそうです。

### 4. Sandbox購入テスト

App Store ConnectでSandboxテスターを作成して、実機で確認してください。

必須確認:

- 未購入状態で無料範囲だけ遊べる
- 購入ボタンからSandbox購入できる
- 購入後に有料ステージが開放される
- アプリ再起動後も購入状態が維持される
- 復元ボタンで購入復元できる
- キャンセル時に破綻しない
- 保護者ガードを通らないと購入導線に進めない

### 5. App Store用スクリーンショット作成

最低5枚は用意したいです。

候補:

1. ホーム画面
2. ステージ選択画面
3. ゲーム中画面
4. 結果画面
5. 保護者ガード/購入画面

スクショの見せ方:

- 文字を詰め込みすぎない
- 子ども向けの楽しい雰囲気を出す
- 保護者向けには「安心」「無料でも遊べる」「追加購入は保護者確認あり」を伝える
- ゲーム中のスクショは、穴・モグラ・スコア・残り時間が崩れていない瞬間を使う

### 6. App Storeメタデータ案

#### サブタイトル案

```text
親子であそべるモグラたたき
```

30文字以内。

#### プロモーションテキスト案

```text
小さなお子さまでも遊びやすい、やさしいモグラたたきゲームです。
```

#### 説明文案

```text
「おねがいモグラたたき」は、小さなお子さまでも楽しめる、やさしいモグラたたきゲームです。

出てきたモグラをよく見てタップしながら、スコアアップを目指します。無料でも複数のステージを遊べて、たすけるモグラや看板モグラなど、ただ叩くだけではない遊びも楽しめます。

ゲーム中は明るい効果音やBGM、結果画面のごほうび演出で、短い時間でも楽しく遊べるようにしています。

追加ステージの開放には保護者確認があります。
```

#### キーワード案

```text
モグラたたき,子ども,知育,ゲーム,親子,タップ,幼児,ファミリー
```

### 7. プライバシー設定

Privacy Policy URL:

```text
https://hiranuma-shuya.github.io/onegai-mogura-tataki/privacy-policy.html
```

Support URL:

```text
https://hiranuma-shuya.github.io/onegai-mogura-tataki/support.html
```

Support Email:

```text
hiranuma.shuya@gmail.com
```

App Privacy回答の想定:

- 個人情報収集なし
- 広告なし
- トラッキングなし
- アカウント作成なし
- 位置情報なし
- 解析SDKなし

ただし、App Store Connectで最終回答する前に、コード内に外部SDKや通信処理がないことを再確認してください。

### 8. 最終QA

提出前に以下を確認してください。

- 小さい端末で文字切れがない
- iPhone SE相当で結果画面のボタンが切れない
- ゲーム中のヘッダーが崩れない
- 停止メニューからステージ選択/ホームに戻れる
- 中断・復帰でタイマーや音が破綻しない
- BGMが画面ごとに切り替わる
- SE音量がBGMに負けない
- 無料ステージだけでも楽しい
- 有料誘導がしつこすぎない
- 保護者ガードが簡単すぎない
- アプリアイコンがホーム画面で視認しやすい
- GitHub Pagesのリンクがすべて200で返る

## Claudeに依頼したいこと

以下をChrome上で進めてください。

1. App Store Connectで新規アプリ作成
2. Apple Developerで正式Bundle ID作成
3. IAPの非消耗型商品作成
4. Privacy Policy URL / Support URL の設定
5. App Storeメタデータの入力
6. 年齢レーティングの回答
7. Sandboxテスター作成
8. Sandbox購入テスト手順の整理
9. スクリーンショット不足があれば、必要なサイズと枚数を整理

## 最後に確認すべきリリースブロッカー

- Apple Developer Programの契約/税務/銀行情報が完了しているか
- App Store ConnectでIAPが審査提出可能な状態か
- 本番Bundle IDとXcodeのBundle IDが一致しているか
- IAP Product IDがコードとApp Store Connectで一致しているか
- TestFlightにアップロードできる署名設定になっているか
- Sandboxで購入/復元が通っているか
- プライバシー回答と実装内容に矛盾がないか
