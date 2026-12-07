// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'MangaTracker';

  @override
  String get welcomeBack => 'おかえりなさい';

  @override
  String get emailAddress => 'メールアドレス';

  @override
  String get password => 'パスワード';

  @override
  String get forgotPassword => 'パスワードをお忘れですか？';

  @override
  String get login => 'サインイン';

  @override
  String get googleLoginFailed => 'Googleログインに失敗しました';

  @override
  String get googleLoginConfigError => 'Googleログインを利用できません（アプリ設定エラー）';

  @override
  String get googlePopupBlocked =>
      'ログインウィンドウがブラウザにブロックされました。このサイトのポップアップを許可して再試行してください';

  @override
  String get loginWithGoogle => 'Googleでサインイン';

  @override
  String get back => '戻る';

  @override
  String get signUp => 'サインアップ';

  @override
  String get invalidCredentials => '無効な認証情報';

  @override
  String get unknownError => '不明なエラー';

  @override
  String get trending => 'トレンド';

  @override
  String get popular => '人気';

  @override
  String get newMangas => '新着';

  @override
  String get offlineMode => 'オフラインモード';

  @override
  String get offlineModeNoCache => 'オフラインモード - キャッシュデータなし';

  @override
  String get offlineModeActionQueued => 'オフラインモード - アクションキュー';

  @override
  String pendingActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
      one: '$count件',
      zero: '',
    );
    return '保留中のアクション $_temp0';
  }

  @override
  String get retry => '再試行';

  @override
  String get searchNoResults => '結果が見つかりません';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の結果',
    );
    return '$_temp0';
  }

  @override
  String get searchLoadFailed => '検索に失敗しました';

  @override
  String get searchLoadMoreFailed => '続きを読み込めませんでした';

  @override
  String get error => 'エラー';

  @override
  String get library => 'ライブラリ';

  @override
  String get search => '検索';

  @override
  String get profile => 'プロフィール';

  @override
  String get account => 'アカウント';

  @override
  String get settings => '設定';

  @override
  String get actions => 'アクション';

  @override
  String get changePassword => 'パスワードを変更';

  @override
  String get changePasswordSubtitle => 'ログインパスワードを変更';

  @override
  String get changePasswordTitle => 'パスワードを変更';

  @override
  String get changePasswordIntro =>
      '現在のパスワードを入力し、新しいパスワードを設定してください。他の端末はログアウトされます。';

  @override
  String get currentPasswordLabel => '現在のパスワード';

  @override
  String get newPasswordLabel => '新しいパスワード';

  @override
  String get confirmNewPasswordLabel => '新しいパスワード（確認）';

  @override
  String get changePasswordSuccess => 'パスワードを変更しました';

  @override
  String get changePasswordSuccessHint => '他の端末はログアウトされました。プロフィールに戻ります…';

  @override
  String get changePasswordWrongCurrent => '現在のパスワードが正しくありません';

  @override
  String get changePasswordSocialAccount =>
      'このアカウントはGoogleログインを使用しているため、変更できるパスワードはありません';

  @override
  String get accountInformation => 'アカウント情報';

  @override
  String get email => 'メール';

  @override
  String get notifications => '通知';

  @override
  String get newChapterNotifications => '新しい章の通知';

  @override
  String get newChapterNotificationsEnabled => '有効';

  @override
  String get newChapterNotificationsDisabled => '無効';

  @override
  String get manageNotifications => '通知を管理';

  @override
  String get notifSectionApp => 'アプリの通知';

  @override
  String get notifSectionInfo => '情報';

  @override
  String get notifNewChaptersTitle => '新しい章';

  @override
  String get notifNewChaptersSubtitle => 'フォロー中の漫画が新しい章を公開したときに通知を受け取ります';

  @override
  String get notifFriendReqTitle => '友達リクエスト';

  @override
  String get notifFriendReqSubtitle => '誰かがあなたを友達に追加したいと言っています';

  @override
  String get notifSharesTitle => '受け取ったおすすめ';

  @override
  String get notifSharesSubtitle => '友達があなたに漫画を共有します';

  @override
  String get notifPermissionExplanation =>
      '通知はアプリがシステム権限を持っている場合にのみ表示されます。受け取れない場合は、電話の設定から有効にしてください。';

  @override
  String get notifOpenSystemSettings => 'システム設定を開く';

  @override
  String get pushNotifFriendRequestTitle => '新しい友達リクエスト';

  @override
  String pushNotifFriendRequestBody(String senderUsername) {
    return '$senderUsernameがあなたを友達に追加したいと思っています';
  }

  @override
  String get pushNotifShareTitle => '新しいおすすめ';

  @override
  String pushNotifShareBody(String senderUsername, String mangaTitle) {
    return '$senderUsernameが$mangaTitleをおすすめしています';
  }

  @override
  String get theme => 'テーマ';

  @override
  String get lightMode => 'ライトモード';

  @override
  String get darkMode => 'ダークモード';

  @override
  String get systemMode => 'システム';

  @override
  String get language => '言語';

  @override
  String get selectLanguage => '言語を選択';

  @override
  String get french => 'フランス語';

  @override
  String get english => '英語';

  @override
  String get logout => 'サインアウト';

  @override
  String get logoutSubtitle => 'アカウントからサインアウト';

  @override
  String get confirmLogout => 'サインアウト';

  @override
  String get confirmLogoutMessage => '本当にサインアウトしますか？';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteAccountSubtitle => '元に戻せない操作';

  @override
  String get confirmDeleteAccount => 'アカウントを削除';

  @override
  String get confirmDeleteAccountMessage =>
      'この操作は元に戻せません。すべてのデータが永久に削除され、復元できません。';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get passwordChangedSuccess => 'パスワードが正常に変更されました';

  @override
  String get passwordChangeError => 'パスワード変更エラー';

  @override
  String get accountDeletedSuccess => 'アカウントが正常に削除されました';

  @override
  String get accountDeleteError => 'アカウント削除エラー';

  @override
  String get userInfoLoadError => 'ユーザー情報を読み込めません';

  @override
  String get user => 'ユーザー';

  @override
  String get comingSoon => '近日公開';

  @override
  String get comingSoonAvatar => '近日公開：アバター変更';

  @override
  String get whatsNew => '新機能';

  @override
  String get version => 'バージョン';

  @override
  String get newFeaturesAvailable => '新機能が利用可能';

  @override
  String get currentVersion => '現在のバージョン';

  @override
  String get great => '素晴らしい！';

  @override
  String get authorizationRequired => '認証が必要です';

  @override
  String get modifyLink => 'リンクを変更';

  @override
  String get removeLink => 'リンクを削除';

  @override
  String get chapterSkip => '章をスキップ';

  @override
  String get validateReading => '読書を検証';

  @override
  String get addToLibrary => 'ライブラリに追加';

  @override
  String get removeFromLibrary => 'ライブラリから削除';

  @override
  String get updateStatus => 'ステータスを更新';

  @override
  String get reading => '読書中';

  @override
  String get completed => '完了';

  @override
  String get onHold => '保留中';

  @override
  String get dropped => 'ドロップ';

  @override
  String get planToRead => '読む予定';

  @override
  String get reReading => '再読';

  @override
  String get chapters => '章';

  @override
  String get readChapters => '読んだ章';

  @override
  String get totalChapters => '総章数';

  @override
  String get associatedNames => '関連する名前';

  @override
  String associatedNamesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count名前',
      one: '$count名前',
      zero: '名前なし',
    );
    return '$_temp0';
  }

  @override
  String get saveProgress => '進捗を保存';

  @override
  String get description => '説明';

  @override
  String get authors => '著者';

  @override
  String get genres => 'ジャンル';

  @override
  String get recommendations => 'おすすめ';

  @override
  String get loading => '読み込み中...';

  @override
  String get noData => 'データがありません';

  @override
  String get noResults => '結果がありません';

  @override
  String get noAccount => 'アカウントをお持ちでないですか？';

  @override
  String get home => 'ホーム';

  @override
  String get myAccount => 'マイアカウント';

  @override
  String get offlineModeCached => 'オフラインモード - キャッシュデータ';

  @override
  String get biometricAuthFailed => '生体認証に失敗しました';

  @override
  String get biometricAuth => '生体認証ログイン';

  @override
  String get addLink => 'リンクを追加';

  @override
  String get addOrModifyLink => 'リンクを追加または変更';

  @override
  String get linkUrlPlaceholder => 'https://example.com';

  @override
  String get validate => '検証';

  @override
  String get invalidLink => '無効なリンク。リンクは http:// または https:// で始まる必要があります';

  @override
  String get linkSaved => 'リンクが保存されました！';

  @override
  String get linkRemoved => 'リンクが削除されました！';

  @override
  String get readOnline => 'オンラインで読む';

  @override
  String get manageLink => 'リンクを管理';

  @override
  String get recommendedMangas => 'おすすめマンガ';

  @override
  String get noRecommendationsAvailable => 'おすすめがありません。';

  @override
  String get close => '閉じる';

  @override
  String get changeStatus => 'ステータスを変更';

  @override
  String get mangaAddedToLibrary => 'マンガがライブラリに追加されました';

  @override
  String get mangaMarkedAs => 'マンガをマーク';

  @override
  String get readLater => '後で読む';

  @override
  String get upToDate => '最新';

  @override
  String get addToReadLater => '\"後で読む\"に追加';

  @override
  String get mangaRemovedFromLibrary => 'マンガがライブラリから削除されました';

  @override
  String get searchPlaceholder => 'マンガ、マンファを検索...';

  @override
  String get year => '年';

  @override
  String get status => 'ステータス';

  @override
  String get author => '著者';

  @override
  String get artist => 'アーティスト';

  @override
  String get synopsis => 'あらすじ';

  @override
  String get seeMore => 'もっと見る';

  @override
  String get seeLess => '折りたたむ';

  @override
  String get all => 'すべて';

  @override
  String get newReleases => '新刊';

  @override
  String get chapter => '章';

  @override
  String get chapterNotFound => '章が見つかりません';

  @override
  String get readerNoContentAvailable => '利用できるコンテンツがありません';

  @override
  String get previousChapterTooltip => '前の章';

  @override
  String get nextChapterTooltip => '次の章';

  @override
  String chaptersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count章',
      one: '$count章',
      zero: '章なし',
    );
    return '$_temp0';
  }

  @override
  String chapterSaved(String chapter) {
    return '章 $chapter が保存されました';
  }

  @override
  String get chapterRead => '読了';

  @override
  String get chapterUnread => '未読';

  @override
  String mangaAddedToLibrarySuccess(String title) {
    return '$title がライブラリに追加されました！';
  }

  @override
  String get errorAddingToLibrary => 'ライブラリへの追加エラー。';

  @override
  String get errorUpdatingChapter => '章の更新エラー。';

  @override
  String cannotOpenLink(String url) {
    return 'リンクを開けません：$url';
  }

  @override
  String get searchHistoryTitle => '検索履歴';

  @override
  String get searchEmptyStateMessage => 'マンガ、マンファ、またはマンファを検索';

  @override
  String get clear => 'クリア';

  @override
  String get searchTitle => '検索';

  @override
  String get searchEmptyHistory => '最近の検索はありません';

  @override
  String get searchPopularGenres => '人気のジャンル';

  @override
  String get biometricAuthTitle => '生体認証';

  @override
  String get biometricAuthSubtitle => '指紋またはFace IDを使用してすばやくサインイン';

  @override
  String get enableBiometricAuth => '生体認証が有効になりました';

  @override
  String get disableBiometricAuth => '生体認証が無効になりました';

  @override
  String get biometricAuthEnabled => '有効';

  @override
  String get biometricAuthDisabled => '無効';

  @override
  String get biometricAuthFirstTimeTitle => '生体認証を有効にしますか？';

  @override
  String get biometricAuthFirstTimeMessage =>
      '今後、指紋またはFace IDを使用してすばやくサインインしますか？';

  @override
  String get biometricAuthNotAvailable => 'このデバイスでは生体認証は利用できません';

  @override
  String get biometricAuthRequiresReconnect => '生体認証を有効にするには、再度サインインしてください';

  @override
  String get or => 'または';

  @override
  String get startTrackingNow => '今すぐ読書を追跡し始めましょう';

  @override
  String get username => 'ユーザー名';

  @override
  String get confirmPassword => '確認';

  @override
  String get alreadyHaveAccount => 'すでにアカウントをお持ちですか？';

  @override
  String get newPassword => '新しいパスワード';

  @override
  String get validationEmailRequired => 'メールアドレスを入力してください';

  @override
  String get validationEmailInvalid => '有効なメールアドレスを入力してください';

  @override
  String get validationPasswordRequired => 'パスワードを入力してください';

  @override
  String get validationPasswordLength => 'パスワードは8文字以上64文字以下である必要があります';

  @override
  String get validationPasswordComplexity =>
      'パスワードには、少なくとも1つの小文字、1つの大文字、1つの特殊文字が含まれている必要があります';

  @override
  String get validationConfirmPasswordRequired => 'パスワードを確認してください';

  @override
  String get validationPasswordsDoNotMatch => 'パスワードが一致しません';

  @override
  String get showPassword => 'パスワードを表示';

  @override
  String get hidePassword => 'パスワードを非表示';

  @override
  String get emailAlreadyUsed => 'このメールアドレスは既に登録されています';

  @override
  String get networkError => 'インターネット接続を確認してください';

  @override
  String get timeoutError => 'サーバーの応答に時間がかかっています。もう一度お試しください。';

  @override
  String get passwordStrengthLabel => 'パスワードの強度';

  @override
  String get passwordStrengthWeak => '弱い';

  @override
  String get passwordStrengthMedium => '普通';

  @override
  String get passwordStrengthStrong => '強い';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get yesValidate => 'はい、確認する';

  @override
  String chapterSkipMessage(String prev, String next) {
    return '章 $prev から $next にジャンプします。\n$prev を読了としてマークしますか？';
  }

  @override
  String validateReadingMessage(String chapter) {
    return '章 $chapter を読み終えましたか？';
  }

  @override
  String get validateReadingHint => '進行状況は自動的に保存されます。';

  @override
  String get adBlockerTitle => '広告ブロッカー';

  @override
  String get adBlockerDescription =>
      '広告ブロッカーは、読書サイトの広告を自動的にブロックします。\n\nリンクを追加したり、広告ブロッキングの改善を提案したい場合は、Discordサーバーに参加してください！';

  @override
  String get adBlockerTooltip => '広告ブロッカー情報';

  @override
  String get joinDiscord => 'Discordに参加';

  @override
  String get joinDiscordSubtitle => '提案を共有し、問題を報告する';

  @override
  String get contactUs => 'お問い合わせ';

  @override
  String get downloads => 'ダウンロード';

  @override
  String get manageDownloads => 'ダウンロードを管理';

  @override
  String get manageDownloadsSubtitle => 'ダウンロードした章の確認と削除';

  @override
  String get discordLinkError => 'Discordリンクを開けません';

  @override
  String get urlCopied => 'URLがクリップボードにコピーされました';

  @override
  String get urlCopyError => 'URLのコピーエラー';

  @override
  String get copyUrl => 'URLをコピー';

  @override
  String get progressUpdated => '進行状況が更新されました';

  @override
  String get invalidUrl => '無効なURL';

  @override
  String get webModeProgressTracking => 'Webモード - 進行状況の追跡';

  @override
  String get webModeProgressDescription =>
      '進行状況を追跡するには、現在読んでいる章のURLを貼り付けてください。';

  @override
  String get chapterUrlLabel => '章のURL';

  @override
  String get updateProgress => '進行状況を更新';

  @override
  String get openInNewTab => '新しいタブで開く';

  @override
  String get linkUrlLabel => 'スキャンサイトのURL';

  @override
  String get linkFormatInfo => '章の形式が必要';

  @override
  String get linkFormatDescription =>
      '自動進行状況保存を有効にするには、URLに章番号を含めてください。\n\n受け入れられる形式:\n• /章-23/ または /chapter-23/\n• /c23/ または /ch23/\n• /ep-23/ または /episode-23/\n• ?chapter=23 または ?num=24';

  @override
  String get linkFormatWarning =>
      '章の形式が検出されませんでした。リンクはマンガページにリダイレクトされます（特定の章ではありません）。';

  @override
  String get linkFormatDetected => '章の形式が検出されました！進行状況は自動的に保存されます。';

  @override
  String get linkAddCustomPattern => 'この形式用のカスタムパターンを追加';

  @override
  String get customSelectors => 'カスタムセレクター';

  @override
  String get manageCustomSelectors => 'セレクターを管理';

  @override
  String get manageCustomSelectorsSubtitle =>
      '広告のブロックやコンテンツの識別に使うカスタムCSSセレクターを追加します';

  @override
  String get addCustomSelector => 'セレクターを追加';

  @override
  String get selectorDomainLabel => 'ドメイン（例：example.com）';

  @override
  String get selectorCssLabel => 'CSSセレクター';

  @override
  String get selectorTypeLabel => 'セレクターの種類';

  @override
  String get selectorTypeUrlPattern => 'URLパターン';

  @override
  String get selectorUrlPatternLabel => 'URLパターン（正規表現）';

  @override
  String get selectorUrlPatternHint => '例：/chapter-(\\d+)/ で /chapter-22 を検出';

  @override
  String get selectorExamplesUrlPattern => 'URLパターンの例：';

  @override
  String get selectorExampleUrlPattern => '例：/chapter-22';

  @override
  String get selectorExampleUrlPatternExplanation =>
      'サイトのURLに「/chapter-22」が含まれているのに、システムが自動検出しない場合：';

  @override
  String get selectorUrlPatternExampleDesc =>
      '(\\d+) を含む正規表現（regex）を使って章番号を取得します。\n\nこのパターンはすべてのサイトに適用されます。\n\nパターンの例：\n• /chapter-(\\d+)/ → /chapter-22 を検出\n• /chapppter-(\\d+)/ → /chapppter-22 を検出（pが3つ）\n• /manga/chapter-(\\d+)/ → /manga/chapter-22 を検出\n• /episode-(\\d+)/ → /episode-22 を検出';

  @override
  String get selectorUrlPatternGlobal =>
      'このパターンはすべてのサイトに適用されます。ドメインを指定する必要はありません。';

  @override
  String get selectorTypeAdBlocker => '広告ブロッカー';

  @override
  String get selectorTypeChapterContent => '章のコンテンツ';

  @override
  String get selectorDescriptionLabel => '説明（任意）';

  @override
  String get selectorDescriptionHint => 'セレクターの説明';

  @override
  String get selectorRequiredFields => 'すべての項目が必須です';

  @override
  String get selectorAdded => 'セレクターを追加しました';

  @override
  String get deleteSelector => 'セレクターを削除';

  @override
  String get deleteSelectorConfirm => 'このセレクターを削除してもよろしいですか？';

  @override
  String get selectorDeleted => 'セレクターを削除しました';

  @override
  String get selectorsExported => 'セレクターをクリップボードにエクスポートしました';

  @override
  String get importSelectors => 'セレクターをインポート';

  @override
  String get selectorsJsonLabel => 'セレクターのJSON';

  @override
  String get import => 'インポート';

  @override
  String selectorsImported(String count) {
    return '$count件のセレクターをインポートしました';
  }

  @override
  String get selectorsReadyToShare =>
      'セレクターを共有する準備ができました！JSONをDiscordに貼り付けてください。';

  @override
  String get exportSelectors => 'エクスポート';

  @override
  String get shareSelectors => '共有';

  @override
  String get noCustomSelectors => 'カスタムセレクターはありません';

  @override
  String get addFirstSelector => '最初のセレクターを追加して始めましょう';

  @override
  String get selectorExamples => '例';

  @override
  String get selectorExamplesAdBlocker => '広告をブロックする例：';

  @override
  String get selectorExampleAd1 => '広告バナー';

  @override
  String get selectorExampleAd2 => 'IDで指定した広告';

  @override
  String get selectorExampleAd3 => '広告のiframe';

  @override
  String get selectorExampleAd4 => '広告スクリプト';

  @override
  String get selectorExamplesChapter => '章のコンテンツを識別する例：';

  @override
  String get selectorExampleChapter1 => '章のコンテナ';

  @override
  String get selectorExampleChapter2 => 'マンガリーダー';

  @override
  String get selectorExampleChapter3 => '章の画像';

  @override
  String get selectorExampleChapter4 => '読書コンテンツ';

  @override
  String get selectorExampleChapter5 => 'manga/chapter-22 形式';

  @override
  String get selectorExampleChapter5Explanation =>
      '具体例：URLが「mysite.com/manga/chapter-22」の場合';

  @override
  String get selectorUrlFormatDetected =>
      '朗報：URL内の「/manga/chapter-22」形式は、すでにシステムが自動的に検出します！\n\nサイトがURLでこの形式のみを使用している場合、CSSセレクターを追加する必要はありません。';

  @override
  String get selectorWhenNeeded => 'CSSセレクターを追加するのはどんなとき？';

  @override
  String get selectorPracticalExample => '実践例：';

  @override
  String get selectorExampleScenario =>
      'ケース：サイトが「/chapter-22」ではなく「/chapppter-22」（pが3つ）を使用している';

  @override
  String get selectorStep1 => 'ブラウザで章のページを開く';

  @override
  String get selectorStep2 => 'F12キーを押して開発者ツールを開く';

  @override
  String get selectorStep3 => '「検証」アイコンをクリック（または Ctrl+Shift+C）';

  @override
  String get selectorStep4 => '章の画像を含むコンテナをクリック';

  @override
  String get selectorStep5 => 'HTMLコード内でコンテナのクラスまたはIDを探す';

  @override
  String get selectorFillForm => 'フォームに入力する：';

  @override
  String get selectorCssWhenNeededDesc =>
      'ページのHTMLコンテンツを識別するために特定のセレクターが必要な場合のみ使用してください。\n\nシステムがすでにURLから章を正しく検出している場合、CSSセレクターを追加する必要はありません。\n\nCSSセレクターを追加するのは次の場合のみです：\n• システムが章のコンテンツを正しく検出しない\n• このサイト特有の広告をブロックしたい\n• サイトがコンテンツに特殊なクラス/IDを使用している\n\nセレクターの見つけ方：ページを開き（F12 → 検証）、章の画像を含むコンテナを見つけて、そのクラスまたはIDを使用します（例：.manga-content、#chapter-images）';

  @override
  String get selectorDomainExampleDesc =>
      'ドメイン名のみを入力してください（http://、www、パス /manga/chapter-22 は不要）';

  @override
  String get selectorOtherExamples => 'その他のよくある例：';

  @override
  String get selectorExampleChapter5Desc =>
      'URLに manga/chapter-22 形式を使用しているサイト向け。例：URLが「site.com/manga/chapter-22」の場合、これらのセレクターを使ってコンテンツを識別します。';

  @override
  String get selectorExamplesHint =>
      'ヒント：ブラウザの開発者ツール（F12）で要素を検証し、適切なCSSセレクターを見つけましょう。';

  @override
  String get captchaDetected => 'CAPTCHAが検出されました - 広告ブロッカーが一時的に無効になりました';

  @override
  String get captchaResolved => 'CAPTCHAが解決されました - 広告ブロッカーが再有効化されました';

  @override
  String get scrollPositionSaved => 'スクロール位置が保存されました';

  @override
  String get chapterProgressSaved => '章の進行状況が保存されました';

  @override
  String get readingOffline => 'オフラインで読む';

  @override
  String get chapterDownloaded => '章がダウンロードされました';

  @override
  String get offlineReadingMode => 'オフライン読書モード';

  @override
  String get deleteChapterTitle => '章を削除';

  @override
  String deleteChapterMessage(int chapterNumber) {
    return '本当に章 $chapterNumber を削除しますか？';
  }

  @override
  String get deleteAllChaptersTitle => 'すべての章を削除';

  @override
  String get deleteAllChaptersMessage => 'この漫画のすべてのダウンロード済み章を本当に削除しますか？';

  @override
  String get deleteAllDownloadsTitle => 'すべてのダウンロードを削除';

  @override
  String get deleteAllDownloadsMessage => '本当にすべてのダウンロードを削除しますか？この操作は元に戻せません。';

  @override
  String get deleteAll => 'すべて削除';

  @override
  String get chapterDeleted => '章が削除されました';

  @override
  String get allChaptersDeleted => 'すべての章が削除されました';

  @override
  String get allDownloadsDeleted => 'すべてのダウンロードが削除されました';

  @override
  String get noChaptersDownloaded => 'ダウンロードされた章はありません';

  @override
  String chaptersDownloadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count章がダウンロードされました',
      one: '1章がダウンロードされました',
      zero: 'ダウンロードされた章はありません',
    );
    return '$_temp0';
  }

  @override
  String get readChapter => '読む';

  @override
  String get deleteAllChaptersAction => 'すべての章を削除';

  @override
  String get deleteAllDownloadsTooltip => 'すべてのダウンロードを削除';

  @override
  String get recommendedForYou => 'あなたへのおすすめ';

  @override
  String get recommendedForYouEmpty => 'ライブラリに漫画を追加して\nパーソナライズされたおすすめを取得しましょう。';

  @override
  String recommendedForYouCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '$_temp0';
  }

  @override
  String get recommendedForYouCached => 'キャッシュされたおすすめ（オフラインモード）';

  @override
  String errorWithMessage(String message) {
    return 'エラー: $message';
  }

  @override
  String recommendedBecauseOf(String titles) {
    return '$titles がお気に入りだったため';
  }

  @override
  String get yourRating => 'あなたの評価';

  @override
  String get myDataTitle => 'マイデータ';

  @override
  String get myDataSubtitle => 'データの表示、エクスポート、削除（GDPR）';

  @override
  String get gdprIntro =>
      'GDPRに基づき、あなたは個人データに関する権利を持っています。このページでそれらを簡単に行使できます。';

  @override
  String get gdprAccessTitle => 'データを表示';

  @override
  String get gdprAccessSubtitle => '第15条 — 保存された情報の概要';

  @override
  String get gdprExportTitle => 'データをエクスポート';

  @override
  String get gdprExportSubtitle => '第20条 — 完全なJSONがクリップボードにコピーされます';

  @override
  String get gdprLegalDocs => '法的文書';

  @override
  String get gdprDeleteHint =>
      'アカウントを完全に削除するには、プロフィール → アカウント削除に移動してください。この操作は元に戻せません。';

  @override
  String get privacyPolicyTitle => 'プライバシーポリシー';

  @override
  String get termsOfServiceTitle => '利用規約';

  @override
  String get myDataInfoBanner => 'GDPRに基づき、データへのアクセス、エクスポート、削除を要求する権利があります。';

  @override
  String get myDataSectionPersonalData => '個人データ';

  @override
  String get myDataSectionMyRights => '私の権利';

  @override
  String get myDataSectionDeletion => '削除';

  @override
  String get myDataSummaryTitle => 'データの概要';

  @override
  String get myDataSummarySubtitle => '保存されたデータの概要を表示';

  @override
  String get myDataExportSubtitle => '完全なJSONファイルをダウンロード（第20条）';

  @override
  String get privacyPolicySubtitle => '完全な文書を読む';

  @override
  String get termsOfServiceSubtitle => '利用規約を表示';

  @override
  String get myDataDeleteAccountSubtitle => 'この操作は元に戻せません';

  @override
  String get gdprExportSuccessSnack => 'データがクリップボードにコピーされました（JSON）。';

  @override
  String get gdprExportFailedSnack => 'エクスポートに失敗しました';

  @override
  String get gdprSummaryLoadFailed => '読み込みエラー';

  @override
  String get myDataBackLabel => 'プロフィール';

  @override
  String get tosShortVersion =>
      'Manga Trackerは現状のまま、保証なしで提供されます。編集者は、ユーザーによる非準拠の使用（違法コンテンツ、スクレイピングなど）に関するすべての責任を否認します。\n\n完全な文書は公式ウェブサイトにあります。';

  @override
  String get privacyShortVersion =>
      '収集データ：メール、パスワード（ハッシュ化）、漫画ライブラリ、設定。データは第三者に販売されません。データはいつでもエクスポートまたは削除できます。\n\n完全な文書は公式ウェブサイトにあります。';

  @override
  String get iAcceptTos => '利用規約に同意します';

  @override
  String get iAcceptPrivacy => 'プライバシーポリシーに同意します';

  @override
  String get iAccept => '同意する';

  @override
  String get consentRequired => '利用規約とプライバシーポリシーに同意する必要があります。';

  @override
  String get consentRefreshTitle => '規約が更新されました';

  @override
  String get consentRefreshIntro => '利用規約とプライバシーポリシーが更新されました。続行するには同意してください。';

  @override
  String get refuseAndLogout => '拒否してログアウト';

  @override
  String get versionLabel => 'バージョン';

  @override
  String get welcomeTitle => 'ようこそ！';

  @override
  String get loginSubtitle => 'アカウントにサインインしてください';

  @override
  String get createAccountTitle => 'アカウントを作成';

  @override
  String get registerSubtitle => '読書の記録を始めましょう';

  @override
  String get orLoginWith => '別の方法でサインイン';

  @override
  String get orSignUpWith => '別の方法で登録';

  @override
  String get continueWithApple => 'Appleで続行';

  @override
  String get loadingApp => '読み込み中…';

  @override
  String get forgotPasswordTitle => 'パスワードをお忘れですか';

  @override
  String get forgotPasswordIntro =>
      'メールアドレスを入力してください。アカウントが存在する場合、新しいパスワードを設定するリンクをお送りします。';

  @override
  String get sendResetLink => 'リンクを送信';

  @override
  String get resetEmailSentTitle => '受信ボックスをご確認ください';

  @override
  String resetEmailSentMessage(String email) {
    return '$email のアカウントが存在する場合、新しいパスワードを設定するためのリンクを含むメールが送信されました。\n\nリンクは30分で期限切れになります。';
  }

  @override
  String get resetPasswordTitle => '新しいパスワード';

  @override
  String get resetPasswordIntro => 'アカウントの新しいパスワードを設定してください。確認後、自動的にログインされます。';

  @override
  String get confirmReset => '確認';

  @override
  String get resetTokenExpired => 'リンクが無効または期限切れです。再度リクエストしてください。';

  @override
  String get resetPasswordSuccess => 'パスワードが変更されました';

  @override
  String get resetPasswordSuccessHint => 'ログインしました。リダイレクト中…';

  @override
  String get verifyingEmail => '確認中…';

  @override
  String get emailVerifiedSuccess => 'メールが確認されました！';

  @override
  String get emailVerifiedHint => 'ログイン中…';

  @override
  String get emailVerifyFailedTitle => 'リンクが無効または期限切れです';

  @override
  String get emailVerifyFailedHint =>
      'ご使用のリンクは有効ではありません。ログインしてプロフィールから新しいリンクをリクエストしてください。';

  @override
  String get backToLogin => 'ログインに戻る';

  @override
  String get verifyEmailBannerMessage => 'すべての機能を有効にするには、メールアドレスを確認してください。';

  @override
  String get emailSentShort => '送信済み';

  @override
  String get resendEmailShort => '再送信';

  @override
  String get recommendedForYouHome => 'あなたへのおすすめ';

  @override
  String get seeMoreByGenre => 'ジャンル別にもっと見る';

  @override
  String get recommendationsByGenreTitle => 'ジャンル別のおすすめ';

  @override
  String get recommendationsByGenreEmpty =>
      'まだおすすめがありません。ライブラリに漫画を追加してパーソナライズされた候補を取得してください。';

  @override
  String get recommendationsAllTitle => 'すべてのおすすめ';

  @override
  String get recommendationsAllEmpty => 'まだあなたへのおすすめはありません。';

  @override
  String get seeAllRecommendations => 'すべて見る';

  @override
  String get browseByGenre => 'ジャンル別';

  @override
  String get recommendationsTabAll => 'すべて';

  @override
  String get recommendationsTabByGenre => 'ジャンル別';

  @override
  String get statsTitle => 'マイ統計';

  @override
  String get statsTotalMangas => '冊がライブラリにあります';

  @override
  String statsMemberSince(String date) {
    return '$dateからのメンバー';
  }

  @override
  String get statsTotalChapters => '読了話数';

  @override
  String get statsReadingTime => '推定読書時間';

  @override
  String get statsCompletionRate => '完了率';

  @override
  String get statsLastRead => '最後に読んだ作品';

  @override
  String get statsByStatusTitle => 'ステータス別';

  @override
  String get statsByStatusEmpty => 'ライブラリに漫画がまだありません。';

  @override
  String get statsTopGenresTitle => '好きなジャンル';

  @override
  String get statsTopGenresEmpty => '漫画を追加して、お気に入りのジャンルを見つけましょう。';

  @override
  String statsMinutesShort(int count) {
    return '$count分';
  }

  @override
  String statsHoursAndMinutesShort(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String statsDaysAndHoursShort(int days, int hours) {
    return '$days日$hours時間';
  }

  @override
  String get statusReadLater => 'あとで読む';

  @override
  String get statusReading => '読書中';

  @override
  String get statusCaughtUp => '最新まで';

  @override
  String get statusCompleted => '完結済み';

  @override
  String get statsSectionOverview => '概要';

  @override
  String get statsSectionBreakdown => 'ステータス別マンガ';

  @override
  String get statsSectionGenres => 'お気に入りのジャンル';

  @override
  String get statsLibraryTotal => 'ライブラリのマンガ';

  @override
  String statsMonthsSinceJoin(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '登録から$countヶ月',
      zero: '登録から1ヶ月未満',
    );
    return '$_temp0';
  }

  @override
  String statsHeroBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count冊',
    );
    return '$_temp0';
  }

  @override
  String get profileMyStats => 'マイ統計';

  @override
  String get profileEditTitle => 'プロフィールを編集';

  @override
  String get profileEditBackLabel => 'プロフィール';

  @override
  String get profileEditMenuTitle => 'プロフィール編集';

  @override
  String get profileEditMenuSubtitle => '写真、表示名、自己紹介、プライバシー';

  @override
  String get profileFieldAvatarUrl => 'アバターURL';

  @override
  String get profileFieldDisplayName => '表示名';

  @override
  String get profileFieldBio => '自己紹介';

  @override
  String get profileFieldDateOfBirth => '生年月日';

  @override
  String get profileFieldGender => '性別';

  @override
  String get profileGenderNotSet => '未設定';

  @override
  String get profileGenderMale => '男性';

  @override
  String get profileGenderFemale => '女性';

  @override
  String get profileGenderNonBinary => 'ノンバイナリー';

  @override
  String get profileGenderPreferNotToSay => '回答しない';

  @override
  String get profileFieldIsPublic => '公開プロフィール';

  @override
  String get profileFieldIsPublicSubtitle => '他のユーザーに表示されます';

  @override
  String get profileSaved => 'プロフィールを保存しました';

  @override
  String get profileSaveFailed => '保存に失敗しました';

  @override
  String get friendsTitle => 'フレンド';

  @override
  String get friendsTabAccepted => 'フレンド';

  @override
  String get friendsTabPending => 'リクエスト';

  @override
  String get friendsSearchLabel => 'フレンドを検索';

  @override
  String get friendsSearchHint => 'ユーザー名を入力（2文字以上）';

  @override
  String get friendsAddRequest => 'リクエストを送信';

  @override
  String get friendsAccept => '承認';

  @override
  String get friendsReject => '拒否';

  @override
  String get friendsRemove => '削除';

  @override
  String get friendsRequestSent => 'リクエストを送信しました';

  @override
  String get friendsError => 'エラー';

  @override
  String get friendsEmptyAccepted => 'フレンドがいません';

  @override
  String get friendsEmptyAcceptedSubtitle => '上の検索でユーザーを追加しましょう。';

  @override
  String get friendsEmptyPending => '保留中のリクエストはありません';

  @override
  String get friendsEmptyPendingSubtitle => '受信したリクエストはここに表示されます。';

  @override
  String get friendsSectionAccepted => 'マイフレンド';

  @override
  String get friendsSectionPending => '受信したリクエスト';

  @override
  String get friendsSearchClear => 'クリア';

  @override
  String get friendsSearchResults => '検索結果';

  @override
  String get friendsSearchEmpty => 'ユーザーが見つかりません。';

  @override
  String get profileMyFriends => 'マイフレンド';

  @override
  String get commentsTitle => 'コメント';

  @override
  String get commentsEmpty => 'まだコメントがありません。最初に投稿しましょう！';

  @override
  String get commentsSortRecent => '新着';

  @override
  String get commentsSortTop => '人気';

  @override
  String get commentsInputHint => '感想を書きましょう（3〜2000文字）';

  @override
  String get commentsPost => '投稿';

  @override
  String get commentsDelete => '削除';

  @override
  String get commentsLoadMore => 'もっと見る';

  @override
  String commentsReplyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の返信',
      one: '1件の返信',
    );
    return '$_temp0';
  }

  @override
  String get timeJustNow => 'たった今';

  @override
  String timeMinutesAgo(int count) {
    return '$count分前';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count時間前';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count日前';
  }

  @override
  String get shareTitle => '友達におすすめする';

  @override
  String get shareMessageHint => 'メッセージを追加（任意）';

  @override
  String get shareCancel => 'キャンセル';

  @override
  String get shareSend => '送信';

  @override
  String get shareSuccess => 'おすすめを送信しました';

  @override
  String get shareFailed => '送信に失敗しました';

  @override
  String get shareLoadError => 'フレンドを読み込めませんでした';

  @override
  String get shareNoFriends => 'まだ共有できるフレンドがいません。フレンドページから追加してください。';

  @override
  String get inboxTitle => '受け取ったおすすめ';

  @override
  String get inboxEmpty => 'まだおすすめはありません。';

  @override
  String get inboxBadgeNew => '新着';

  @override
  String inboxSenderRecommends(String sender) {
    return '$senderさんがおすすめしています';
  }

  @override
  String inboxSharedYouLabel(String sender) {
    return '$senderさんがシェアしました';
  }

  @override
  String get inboxFilterAll => 'すべて';

  @override
  String get inboxFilterUnread => '未読';

  @override
  String get inboxFilterRead => '既読';

  @override
  String get inboxGroupToday => '今日';

  @override
  String get inboxGroupYesterday => '昨日';

  @override
  String get inboxGroupThisWeek => '今週';

  @override
  String get inboxGroupOlder => 'それ以前';

  @override
  String get inboxEmptyTitle => 'おすすめはありません';

  @override
  String get inboxEmptySubtitle => '友達にお気に入りの作品を共有してもらいましょう。';

  @override
  String get inboxEmptyFilteredUnread => '未読のおすすめはありません。';

  @override
  String get inboxEmptyFilteredRead => '既読のおすすめはありません。';

  @override
  String get profileMyInbox => '受信箱';

  @override
  String get readingGroupsTitle => '一緒に読む';

  @override
  String get readingGroupsEmpty => 'まだ読書グループがありません。漫画の詳細ページから作成しましょう。';

  @override
  String get readingGroupDetailTitle => '読書グループ';

  @override
  String get readingGroupMembersTitle => 'メンバー';

  @override
  String get readingGroupOwnerBadge => 'オーナー';

  @override
  String get readingGroupOpenManga => '漫画を開く';

  @override
  String get readingGroupNotStarted => '未開始';

  @override
  String readingGroupChaptersRead(int count) {
    return '第$count話';
  }

  @override
  String get readingGroupChaptersReadLabel => '読了';

  @override
  String readingGroupMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人のメンバー',
      one: '1人のメンバー',
    );
    return '$_temp0';
  }

  @override
  String get profileMyReadingGroups => '一緒に読む';

  @override
  String get profileSectionPublicInfo => '公開情報';

  @override
  String get profileSectionAbout => 'あなたについて';

  @override
  String get profileSectionPrivacy => 'プライバシー';

  @override
  String get profileNotSet => '未設定';

  @override
  String get profileSectionAvatar => 'アバター';

  @override
  String get profileEditAvatarHeroHint => '画像URLを貼り付けるとプレビューが更新されます。';

  @override
  String get profileEditPickPhoto => '写真を選ぶ';

  @override
  String get profileEditClearAvatar => 'クリア';

  @override
  String get profileEditPhotoPickFailed => '写真を選択できませんでした';

  @override
  String get profileGenderClear => 'クリア';

  @override
  String get avatarUrlLabel => 'アバターのURL';

  @override
  String get avatarUrlInvalid => 'URLはhttp://またはhttps://で始まる必要があります';

  @override
  String get profileSectionAccount => 'アカウント';

  @override
  String get profileFieldUsername => 'ユーザー名';

  @override
  String get profileFieldEmail => 'メールアドレス';

  @override
  String get profileFieldReadOnly => '変更不可';

  @override
  String get profileChangePhoto => '写真を変更';

  @override
  String get changelogCardTitle => 'リリースノート';

  @override
  String get readingGroupCreateTitle => '一緒に読む';

  @override
  String get readingGroupCreateNameLabel => 'グループ名（任意）';

  @override
  String get readingGroupCreateNameHint => '例：Berserk とレア';

  @override
  String get readingGroupCreateInviteSection => 'フレンドを招待';

  @override
  String get readingGroupCreateConfirm => 'グループを作成';

  @override
  String get readingGroupCreateFailed => 'グループ作成に失敗しました';

  @override
  String get readingGroupCreateInviteRequired =>
      'グループを作成するには少なくとも1人のフレンドを選択してください';

  @override
  String get readingGroupDelete => 'グループを削除';

  @override
  String get readingGroupDeleteConfirmTitle => 'このグループを削除しますか？';

  @override
  String get readingGroupDeleteConfirm =>
      'この操作は取り消せません。すべてのメンバーがグループへのアクセスを失います。';

  @override
  String get readingGroupDeleteSuccess => 'グループを削除しました';

  @override
  String get readingGroupDeleteFailed => 'グループの削除に失敗しました';

  @override
  String get readingGroupSharedReading => '共有読書';

  @override
  String get readingGroupViewGroup => 'グループを見る';

  @override
  String get readingGroupChapterShort => '話';

  @override
  String get profileHighlightTitle => '新機能';

  @override
  String get profileNewBadge => '新着';

  @override
  String get profileFooterBrand => 'MANGA TRACKER';

  @override
  String get readingGroupListSectionTitle => 'マイグループ';

  @override
  String readingGroupWithLabel(String name) {
    return '$name と';
  }

  @override
  String get readingGroupYouLabel => 'あなた';

  @override
  String readingGroupProgressYouVsFriend(
    String you,
    String friend,
    String their,
  ) {
    return 'あなた：$you話 ・ $friend：$their話';
  }

  @override
  String get readingGroupChapterDash => '—';

  @override
  String get readingGroupSectionHero => '読書中';

  @override
  String get readingGroupSectionProgress => '進捗';

  @override
  String get readingGroupSectionActions => '操作';

  @override
  String get readingGroupActionsMarkProgress => '自分の進捗を更新';

  @override
  String get readingGroupActionsMarkProgressSubtitle => 'マンガページを開いて続きを読む';

  @override
  String get readingGroupActionsInvite => '友達を招待';

  @override
  String readingGroupActionsCopyFriendLink(String friend) {
    return '$friendのリンクを使う';
  }

  @override
  String readingGroupActionsCopyFriendLinkSubtitle(int chapter) {
    return '第$chapter話に調整済み';
  }

  @override
  String readingGroupApplyLinkSuccess(int chapter) {
    return '第$chapter話のリンクを保存しました';
  }

  @override
  String readingGroupCopyLinkSuccess(int chapter) {
    return 'リンクをコピーしました — 第$chapter話';
  }

  @override
  String get readingGroupCopyLinkFailed => 'このリンクを調整できません（不明な形式）';

  @override
  String get readingGroupActionsInviteSubtitle => 'グループに人を追加';

  @override
  String get readingGroupActionsLeave => 'グループを退会';

  @override
  String get readingGroupActionsLeaveSubtitle => '共有された進捗が見えなくなります';

  @override
  String get readingGroupActionsDeleteSubtitle => '全メンバーに対して完全削除します';

  @override
  String get readingGroupLeaveConfirmTitle => 'このグループを退会しますか？';

  @override
  String get readingGroupLeaveConfirm => '共有された進捗にアクセスできなくなります。';

  @override
  String get readingGroupLeaveSuccess => 'グループを退会しました';

  @override
  String get readingGroupLeaveFailed => 'グループを退会できませんでした';

  @override
  String get readingGroupEmptyTitle => '共有読書はまだありません';

  @override
  String get readingGroupEmptySubtitle => '友達と一緒にマンガを始めて、進捗を共有しましょう。';

  @override
  String get readingGroupEmptyAction => 'マンガを探す';

  @override
  String get readingGroupTotalLabel => '合計';

  @override
  String readingGroupChaptersTotal(int count) {
    return '$count 話';
  }

  @override
  String get readingGroupInviteSoonTitle => '近日公開';

  @override
  String get readingGroupInviteSoonMessage =>
      'グループからの招待機能はもうすぐ登場します。現時点ではマンガページから新しいグループを作成してください。';

  @override
  String readingGroupMyProgressSubtitle(int chapter) {
    return '最後に読み終えた話：$chapter';
  }

  @override
  String get readingGroupMyProgressEmpty => '最後に読み終えた話を入力してください';

  @override
  String get readingGroupProgressSaving => '保存中…';

  @override
  String get readingGroupOpenMangaSubtitle => '話一覧、オンライン閲覧、作品の詳細';

  @override
  String get readingGroupProgressDialogTitle => '自分の進捗';

  @override
  String get readingGroupProgressDialogExplainer =>
      '最後に読み終えた話を入力してください。グループのメンバーにあなたの進捗が表示されます。';

  @override
  String get readingGroupProgressFieldLabel => '最後に読み終えた話';

  @override
  String get readingGroupProgressInvalid => '0以上の整数を入力してください。';

  @override
  String get readingGroupProgressDecrease => '1話戻す';

  @override
  String get readingGroupProgressIncrease => '1話進める';

  @override
  String readingGroupProgressAlignWith(String name, int chapter) {
    return '$nameに合わせる（第$chapter話）';
  }

  @override
  String get readingGroupProgressUnknown =>
      'あなたの進捗を取得できませんでした。少し待ってからもう一度お試しください。';

  @override
  String get readingGroupCopyLinkClipboardFailed => 'この端末ではリンクをコピーできませんでした。';

  @override
  String get readingGroupCopyLinkManualTitle => 'コピーできませんでした — リンクはこちら';

  @override
  String chapterProgressSavedAt(int chapter) {
    return '進捗を保存しました：第$chapter話';
  }

  @override
  String chapterProgressSavedReported(int chapter) {
    return '進捗を保存しました：第$chapter話。作品の話数を更新しました。';
  }

  @override
  String chapterProgressAboveTotal(int chapter) {
    return '第$chapter話は作品の既知の話数を超えています。マンガページから新しい話を報告してください。';
  }

  @override
  String get chapterProgressThrottled => '短時間に変更が多すぎます。しばらくしてからもう一度お試しください。';

  @override
  String chapterProgressQueued(int chapter) {
    return 'オフライン：第$chapter話はオンラインに戻ったときに保存されます。';
  }

  @override
  String get chapterProgressSessionRejected =>
      'セッションの有効期限が切れました。進捗を保存するには再ログインしてください。';

  @override
  String get chapterProgressNotInLibrary =>
      'この作品はライブラリにありません。進捗を記録するには作品ページから追加してください。';

  @override
  String chapterProgressFailedCode(int code) {
    return '進捗を保存できませんでした（エラー $code）。もう一度お試しください。';
  }

  @override
  String get chapterProgressFailed => '進捗を保存できませんでした。もう一度お試しください。';

  @override
  String offlineProgressRefused(int chapter) {
    return 'オフラインで保存した進捗（第$chapter話）がサーバーに拒否されました。';
  }

  @override
  String get ratingSaveFailed => '評価を保存できませんでした。もう一度お試しください。';

  @override
  String get ratingSaveOffline => 'オフライン：評価は保存されませんでした。';

  @override
  String get libraryToggleListView => 'リスト表示';

  @override
  String get libraryToggleCardView => 'カード表示';

  @override
  String get libraryShowDownloadedOnly => 'ダウンロード済みのみ表示';

  @override
  String get libraryShowAllMangas => 'すべてのマンガを表示';

  @override
  String libraryProgressLabel(int read, int total) {
    return '$total話中$read話を読了';
  }

  @override
  String votesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count票',
      zero: '投票なし',
    );
    return '$_temp0';
  }

  @override
  String get detailSectionSimilar => '類似の漫画';

  @override
  String get rating => '評価';

  @override
  String get anonymousUser => '匿名ユーザー';

  @override
  String get recommendationsColdStartTitle => '人気のマンガを見つけよう';

  @override
  String get recommendationsColdStartSubtitle =>
      '最初の作品を追加すると、あなた好みのおすすめが表示されます';

  @override
  String get friendLibraryError => 'この友達のライブラリを読み込めませんでした。';

  @override
  String get friendLibraryEmpty => 'ライブラリはまだ空です。';

  @override
  String friendLibraryCount(int count) {
    return 'ライブラリに$count作品';
  }

  @override
  String get statsHistoryTitle => '最近の読書';

  @override
  String get statsActivityTitle => '読書アクティビティ';

  @override
  String get statsBonusTag => '番外編';

  @override
  String get statsNoHistory => 'まだ読書記録がありません。進捗を更新すると履歴が始まります。';

  @override
  String get reportMoreChaptersCta => 'チャプター数を報告';

  @override
  String get reportMoreChaptersDialogTitle => 'チャプター数を報告';

  @override
  String get reportMoreChaptersExplainer =>
      '既知の合計より多くのチャプターを読みましたか？新しい合計を入力してください。進捗に反映され、他の読者の報告と照合されます。';

  @override
  String get reportMoreChaptersInputLabel => '新しいチャプター合計';

  @override
  String reportMoreChaptersInvalidLow(int total) {
    return '合計は$totalより大きい必要があります。';
  }

  @override
  String reportMoreChaptersInvalidHigh(int max) {
    return '合計は$maxを超えられません。';
  }

  @override
  String get reportMoreChaptersSubmit => '報告する';

  @override
  String get reportMoreChaptersSuccess => 'ありがとうございます！チャプター数が更新されました。';

  @override
  String get reportMoreChaptersError => '現在報告を送信できません。後でもう一度お試しください。';

  @override
  String get reportMoreChaptersErrorInvalid =>
      '既知の合計数がその間に変更されました。ページを再読み込みして、もう一度お試しください。';

  @override
  String get reportMoreChaptersErrorThrottled =>
      '短時間に報告が多すぎます。しばらくしてからもう一度お試しください。';

  @override
  String get reportMoreChaptersOffline => 'オフラインでは利用できません。';

  @override
  String get dismissRecommendationSheetTitle => 'この作品をおすすめしない';

  @override
  String dismissRecommendationSheetSubtitle(String title) {
    return '「$title」はおすすめに表示されなくなります。あとで元に戻せます。';
  }

  @override
  String get dismissReasonAlreadyRead => '読んだことがある';

  @override
  String get dismissReasonAlreadyReadHint => '読了済みで、新しい発見はありません';

  @override
  String get dismissReasonNotInterested => '興味がない';

  @override
  String get dismissReasonNotInterestedHint => '好みではありません';

  @override
  String get dismissReasonSeenElsewhere => '他で見た';

  @override
  String get dismissReasonSeenElsewhereHint => 'アニメ・ドラマ・映画で';

  @override
  String dismissRecommendationSuccess(String title) {
    return '「$title」はおすすめに表示されなくなりました';
  }

  @override
  String get dismissRecommendationUndo => '元に戻す';

  @override
  String get dismissRecommendationUndone => 'おすすめを元に戻しました';

  @override
  String get dismissRecommendationError => '現在この作品を除外できません。しばらくしてからお試しください。';

  @override
  String get dismissRecommendationOffline => 'オフラインでは利用できません。';

  @override
  String get dismissRecommendationAccessibility => '長押しでこの作品をおすすめから除外';

  @override
  String get recommendationsTipTitle => '興味のない作品がありますか？';

  @override
  String get recommendationsTipBody =>
      'カードを長押しするか、右上のボタンをタップすると、その作品はおすすめに表示されなくなります。';

  @override
  String get recommendationsTipAction => '了解';

  @override
  String get dismissRecommendationAction => 'この作品をおすすめしない';

  @override
  String get recommendationsSleepersTitle => '隠れた名作';

  @override
  String get sessionRejectedBanner => 'セッションの有効期限が切れました — 保存済みのデータを表示しています';

  @override
  String get sessionRejectedAction => '再ログイン';

  @override
  String get challengeLoopTitle => '認証が完了しません';

  @override
  String get challengeLoopMessage =>
      'このサイトのロボット認証が完了せず、繰り返し再読み込みされています。ブラウザでページを開いて認証を完了してから、こちらに戻ってください。';

  @override
  String get challengeLoopOpenBrowser => 'ブラウザで開く';

  @override
  String get readerChallengeHandoffInfo =>
      'サイトのセキュリティ確認です。表示される指示に従ってください。完了すると自動的に読書を再開します。';

  @override
  String get downloadNoImages => '章の画像を保存できませんでした。ダウンロードを中止しました。';

  @override
  String downloadWrongChapter(String chapter) {
    return 'このページは第$chapter章ではありません。ダウンロードを中止しました。';
  }

  @override
  String get downloadNotReady => '章の読み込みが完了しませんでした。ダウンロードを中止しました。';

  @override
  String downloadBatchSummary(int done, int failed) {
    return '$done章をダウンロード、$failed件失敗';
  }

  @override
  String downloadSelectRange(int from, int to) {
    return '範囲をすべて選択（$from → $to）';
  }

  @override
  String get downloadSelectionHint =>
      '長押し：最後にチェックした章から範囲をまとめて選択。長押ししてドラッグ：連続して選択。';

  @override
  String get chapterReadBadge => '既読';

  @override
  String get chapterAlreadyDownloaded => 'ダウンロード済み';

  @override
  String get readerRefresh => 'ページを再読み込み';

  @override
  String get readerMoreActions => 'その他の操作';

  @override
  String get readerDownloadPage => 'このページをダウンロード';

  @override
  String get adBlockerEnableAction => '広告ブロッカーを有効にする';

  @override
  String get adBlockerDisableAction => '広告ブロッカーを無効にする';

  @override
  String get adBlockerInteractiveEnable => '広告検出モードを有効にする';

  @override
  String get adBlockerInteractiveDisable => '広告検出モードを無効にする';

  @override
  String get adBlockerEnabledNotice => 'このページで広告ブロッカーを有効にしました。';

  @override
  String get adBlockerDisabledNotice =>
      '広告ブロッカーを無効にしました — コンテンツを復元するためページを再読み込みしました。';

  @override
  String get adBlockerInteractiveOnNotice => '検出モードがオンです — 広告をタップするとブロックします。';

  @override
  String get adBlockerInteractiveOffNotice => '検出モードがオフです。';

  @override
  String get homeSectionLatest => '最新リリース';

  @override
  String get homeSectionPopular => '今いちばん人気';

  @override
  String get homeSectionTopRated => '高評価作品';

  @override
  String get homeSectionTypeManga => 'マンガ';

  @override
  String get homeSectionTypeManhwa => 'マンファ';

  @override
  String get homeSectionTypeManhua => 'マンホア';

  @override
  String homeSectionGenre(String genre) {
    return 'ジャンル：$genre';
  }

  @override
  String homeSectionYear(String year) {
    return '$year年の作品';
  }

  @override
  String get homeSectionCommunity => 'コミュニティのおすすめ';

  @override
  String get homeSectionHiddenGems => '隠れた名作';

  @override
  String get homeSectionSeeAll => 'すべて見る';

  @override
  String homeSectionSeeAllAccessibility(String title) {
    return '$titleのセクションをすべて見る';
  }

  @override
  String get homeSectionsEmptyTitle => 'まだ表示するものがありません';

  @override
  String get homeSectionsEmptySubtitle => '下に引っ張ってカタログを更新してください。';

  @override
  String get homeSectionsLoadError => '現在ホーム画面を読み込めません。';

  @override
  String get homeSectionNotFound => 'このセクションはもう存在しません。';

  @override
  String get homeSectionLoadError => 'このセクションを読み込めません。';

  @override
  String get homeSectionLoadMoreFailed => '続きを読み込めませんでした。';

  @override
  String get homeSectionEmpty => 'このセクションにはまだ作品がありません。';

  @override
  String get homeSectionEndOfList => 'すべて表示しました';

  @override
  String homeSectionTitlesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count作品',
      zero: '作品なし',
    );
    return '$_temp0';
  }

  @override
  String get genreRomance => '恋愛';

  @override
  String get genreDrama => 'ドラマ';

  @override
  String get genreFantasy => 'ファンタジー';

  @override
  String get genreComedy => 'コメディ';

  @override
  String get genreSliceOfLife => '日常';

  @override
  String get genreAction => 'アクション';

  @override
  String get genreSchoolLife => '学園';

  @override
  String get genreSupernatural => '超自然';

  @override
  String get genreAdventure => '冒険';

  @override
  String get genreHistorical => '歴史';

  @override
  String get genreMystery => 'ミステリー';

  @override
  String get genrePsychological => '心理';

  @override
  String get genreSciFi => 'SF';

  @override
  String get genreHorror => 'ホラー';

  @override
  String get genreMartialArts => '武術';

  @override
  String get resumeReadingTitle => '読書を再開しますか？';

  @override
  String resumeReadingMessage(String chapter) {
    return '第$chapter話を読みかけです。続きから再開しますか？';
  }

  @override
  String resumeReadingConfirm(String chapter) {
    return '第$chapter話を再開';
  }

  @override
  String resumeReadingDecline(String chapter) {
    return '第$chapter話を開く';
  }

  @override
  String get homeSectionLoadingMore => '続きのタイトルを読み込み中';

  @override
  String get libraryOwnedBadge => 'すでにライブラリにあります';

  @override
  String get dataSourceCredit => '作品情報・カタログ・おすすめの提供元は MangaUpdates です';

  @override
  String get genreShounen => '少年';

  @override
  String get genreSeinen => '青年';

  @override
  String get genreShoujo => '少女';

  @override
  String get genreJosei => '女性';

  @override
  String get genreSports => 'スポーツ';

  @override
  String get genreTragedy => '悲劇';

  @override
  String searchGenreChipAccessibility(String genre) {
    return '$genreジャンルの作品を見る';
  }

  @override
  String get ratingGlobalLabel => '総合評価';

  @override
  String get ratingSourceMangaUpdates => 'MangaUpdates';

  @override
  String get ratingSourceApp => 'Manga Tracker';

  @override
  String get ratingGlobalExplanation =>
      'MangaUpdatesとManga Trackerの投票の平均（1票の重みはすべて同じ）。';

  @override
  String get communityRecoTitle => 'この作品が好きなら';

  @override
  String get communityRecoSubtitle => 'MangaUpdatesとManga Trackerの読者によるおすすめ';

  @override
  String communityRecoVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'おすすめ $count 件',
    );
    return '$_temp0';
  }

  @override
  String communityRecoAppVotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'うちManga Tracker $count 件',
    );
    return '$_temp0';
  }

  @override
  String get communityRecoAdd => '似た作品を提案する';

  @override
  String get communityRecoToggleOn => '私も提案する';

  @override
  String get communityRecoToggleOff => '提案を取り消す';

  @override
  String get communityRecoAdded => 'ありがとうございます！提案を登録しました';

  @override
  String get communityRecoRemoved => '提案を取り消しました';

  @override
  String get communityRecoEmpty => '似た作品の提案はまだありません。最初に提案してみましょう！';

  @override
  String get communityRecoLoadError => 'おすすめを読み込めませんでした';

  @override
  String get communityRecoActionError => '提案を保存できませんでした。後でもう一度お試しください。';

  @override
  String get communityRecoThrottled => '短時間に多くの作品を提案しました。しばらくしてからお試しください。';

  @override
  String get communityRecoPickerTitle => 'どの似た作品を提案しますか？';

  @override
  String get communityRecoPickerHint => '作品を検索';

  @override
  String get communityRecoPickerEmpty => '作品が見つかりません';

  @override
  String get communityRecoReadersAlsoRead => 'この作品の読者はこちらも読んでいます';

  @override
  String get communityRecoSelf => '作品自身をおすすめすることはできません';

  @override
  String authorOpenAccessibility(String name) {
    return '$nameのプロフィールと作品を見る';
  }

  @override
  String authorWorksTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '作品 $count 件',
    );
    return '$_temp0';
  }

  @override
  String authorBirthday(String date) {
    return '生年月日：$date';
  }

  @override
  String authorBirthplace(String place) {
    return '出身：$place';
  }

  @override
  String authorOtherNames(String names) {
    return '別名：$names';
  }

  @override
  String get authorOfficialSite => '公式サイト';

  @override
  String get authorBioMore => '続きを読む';

  @override
  String get authorBioLess => '閉じる';

  @override
  String get authorNoBio => 'この作者の紹介はまだありません。';

  @override
  String get authorNoWorks => 'この作者の作品は見つかりませんでした。';

  @override
  String get authorWorksIncomplete => '作品の一覧をすべて読み込めませんでした。';

  @override
  String get authorLoadError => '現在この作者のプロフィールを読み込めません。';

  @override
  String get authorNotFound => '作者が見つかりません。';

  @override
  String get readerSetAsMangaLink => 'これを新しいリンクにする';

  @override
  String get readerLinkSaveFailed => 'このリンクを保存できませんでした。もう一度お試しください。';

  @override
  String linkDiscoveryHint(String title) {
    return 'このサイトで「$title」を検索し（タイトルはコピー済み）、作品ページを開いて保存してください。';
  }

  @override
  String get linkDiscoveryHintNoTitle => 'このサイトで作品を検索し、作品ページを開いて保存してください。';

  @override
  String linkDiscoveryTitleCopied(String title) {
    return '「$title」をコピーしました：サイトの検索に貼り付けてください';
  }

  @override
  String linkSuggestionTitle(String host) {
    return '$hostでこの作品を探す';
  }

  @override
  String linkSuggestionSource(String title) {
    return '最近読んだ作品のサイト：$title';
  }

  @override
  String get linkSuggestionCopy => 'リンクをコピー';

  @override
  String get linkSuggestionSearch => 'サイトで探す';

  @override
  String get readingGroupActionsCopyLink => '読書リンクをコピー';

  @override
  String get readingGroupActionsCopyLinkSubtitle => '他のアプリで開いたり共有したりできます';

  @override
  String accountTabPendingBadge(int count) {
    return '$count件の未確認があります';
  }

  @override
  String profileFriendRequestsBadge(int count) {
    return '保留中の友達リクエスト$count件';
  }

  @override
  String profileUnseenSharesBadge(int count) {
    return '新しいおすすめ$count件';
  }

  @override
  String get pendingSyncTitle => '送信待ちの変更があります';

  @override
  String get syncNowAction => '同期';

  @override
  String get communityRecoMuSuggested => 'MangaUpdatesのおすすめ';

  @override
  String get biometricUnlockReason => 'Manga Trackerのロックを解除';

  @override
  String get biometricLockedOut => '試行回数が多すぎます。端末をパスコードでロック解除してから、もう一度お試しください。';

  @override
  String get biometricNotEnrolled =>
      'この端末には画面ロックが設定されていません。設定でパスコード、指紋、または顔を追加してください。';

  @override
  String get biometricUnlockError =>
      'ロックを解除できませんでした。もう一度お試しいただくか、パスワードでログインしてください。';

  @override
  String get homeGreeting => 'こんにちは、';

  @override
  String get downloadChaptersTitle => '章をダウンロード';

  @override
  String downloadProgressChapter(int chapter) {
    return 'ダウンロード中：$chapter章';
  }

  @override
  String get downloadSelectAll => 'すべて選択';

  @override
  String get downloadDeselectAll => '選択をすべて解除';

  @override
  String downloadSelectUnread(int count) {
    return '未読を選択（$count）';
  }

  @override
  String get downloadSelectPrompt => 'ダウンロードする章を選択してください：';

  @override
  String downloadConfirmCount(int count) {
    return 'ダウンロード（$count）';
  }

  @override
  String get errorGeneric => 'エラーが発生しました。もう一度お試しください。';

  @override
  String get errorTooManyRequests => '試行回数が多すぎます。しばらくしてからもう一度お試しください';

  @override
  String get errorServerUnavailable => 'サービスは一時的に利用できません。後でもう一度お試しください。';

  @override
  String get errorForbidden => 'この操作を行う権限がありません。';

  @override
  String get errorNotFound => '見つかりません。削除された可能性があります。';

  @override
  String get errorConflict => 'すでに完了しています。';

  @override
  String get errorSessionExpired => 'セッションの有効期限が切れました。もう一度ログインしてください。';

  @override
  String get notificationsMarkAllRead => 'すべて既読にする';

  @override
  String get notificationsSettingsTooltip => '通知設定';

  @override
  String get notificationsEmptyTitle => '通知はありません';

  @override
  String get notificationsEmptySubtitle => 'ライブラリの新着、友達リクエスト、おすすめ：すべてここに届きます。';

  @override
  String get notificationsLoadError => '通知を読み込めませんでした。';

  @override
  String get notificationsLoadMoreError => '続きを読み込めませんでした。';

  @override
  String get notificationsUnread => '未読';

  @override
  String notificationsBellUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '通知、未読 $count 件',
      zero: '通知',
    );
    return '$_temp0';
  }

  @override
  String get notificationsSomeone => '誰か';

  @override
  String get notificationsSomeTitle => '作品';

  @override
  String notifItemFriendRequest(String name) {
    return '$nameさんから友達リクエストが届きました';
  }

  @override
  String notifItemFriendAccepted(String name) {
    return '$nameさんが友達リクエストを承認しました';
  }

  @override
  String notifItemMangaShare(String name, String title) {
    return '$nameさんが$titleをおすすめしています';
  }

  @override
  String notifItemReadingGroupNamed(String name, String group) {
    return '$nameさんがあなたを共有読書「$group」に追加しました';
  }

  @override
  String notifItemReadingGroup(String name, String title) {
    return '$nameさんがあなたを$titleの共有読書に追加しました';
  }

  @override
  String notifItemNewChapters(int count, String title, String chapter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$titleの新しい話が$count件（第$chapter話）',
    );
    return '$_temp0';
  }

  @override
  String get pushNotifFriendAcceptedTitle => '友達リクエストが承認されました';

  @override
  String get pushNotifReadingGroupTitle => '新しい共有読書';

  @override
  String get pushNotifNewChaptersTitle => '新しい話';

  @override
  String get notifFriendAcceptedTitle => '承認されたリクエスト';

  @override
  String get notifFriendAcceptedSubtitle => '友達リクエストが承認されたとき';

  @override
  String get notifReadingGroupsTitle => '共有読書';

  @override
  String get notifReadingGroupsSubtitle => '友達があなたを共有読書に追加したとき';

  @override
  String get friendsSearchError => '検索に失敗しました。もう一度お試しください。';

  @override
  String get friendsRelationAdd => '追加';

  @override
  String get friendsRelationFriends => '友達';

  @override
  String get friendsCancelRequest => 'リクエストを取り消す';

  @override
  String friendsSendConfirmTitle(String name) {
    return '$nameさんに友達リクエストを送信しますか？';
  }

  @override
  String get friendsSendConfirmBody => '相手は承認または拒否できます。';

  @override
  String get friendsSendConfirmAction => '送信';

  @override
  String friendsCancelConfirmTitle(String name) {
    return '$nameさんへのリクエストを取り消しますか？';
  }

  @override
  String get friendsKeepRequest => 'そのままにする';

  @override
  String get friendsSectionSent => '送信したリクエスト';

  @override
  String get friendsRequestCancelled => 'リクエストを取り消しました';

  @override
  String friendsNowFriends(String name) {
    return '$nameさんと友達になりました';
  }

  @override
  String get commentsReport => '報告';

  @override
  String get commentsReportConfirmTitle => 'このコメントを報告しますか？';

  @override
  String get commentsReportConfirmBody => 'モデレーションチームが確認します。';

  @override
  String get commentsReportSuccess => 'ご報告ありがとうございます。';

  @override
  String get commentsMoreActions => 'その他の操作';

  @override
  String get similarTitles => '似た作品';

  @override
  String receivedShareBy(String name) {
    return '$nameさんのおすすめ';
  }

  @override
  String receivedShareByMany(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$nameさんほか$count人のおすすめ',
    );
    return '$_temp0';
  }

  @override
  String receivedShareMessage(String message) {
    return '「$message」';
  }

  @override
  String get routeNotFoundTitle => 'ページが見つかりません';

  @override
  String get routeNotFoundMessage => 'このアドレスに対応するページはありません。';

  @override
  String get backToHome => 'ホームに戻る';

  @override
  String get newVersionAvailable => 'アプリの新しいバージョンがあります。';

  @override
  String get reloadApp => '再読み込み';

  @override
  String get carouselPrevious => '前のタイトル';

  @override
  String get carouselNext => '次のタイトル';

  @override
  String detailProgressCount(int read, int total) {
    return '$read / $total話';
  }

  @override
  String detailProgressReadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count話読了',
      zero: 'まだ読んでいません',
    );
    return '$_temp0';
  }

  @override
  String detailProgressNext(int chapter) {
    return '次：$chapter話';
  }

  @override
  String get statsHistorySeeAll => '履歴をすべて見る';

  @override
  String get readingHistoryTitle => '読書履歴';

  @override
  String get readingHistoryEmptyTitle => 'まだ読書記録がありません';

  @override
  String get readingHistoryEmptySubtitle => '読み終えた章が日ごとにここに表示されます。';

  @override
  String get readingHistoryLoadError => '履歴を読み込めませんでした。';

  @override
  String get readingHistoryLoadMoreError => '続きを読み込めませんでした。';

  @override
  String get statsKeyFiguresTitle => 'ひと目でわかる';

  @override
  String get statsLast7Days => '過去7日間';

  @override
  String get statsThisMonth => '今月';

  @override
  String statsPreviousMonthCompare(int count) {
    return '先月は$count';
  }

  @override
  String get statsCurrentStreak => '連続記録';

  @override
  String statsLongestStreak(int count) {
    return '最長：$count日';
  }

  @override
  String statsDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日',
    );
    return '$_temp0';
  }

  @override
  String get statsActiveDays => 'アクティブ日数（30日）';

  @override
  String statsAveragePerDay(String value) {
    return 'アクティブ日あたり$value章';
  }

  @override
  String get statsMonthlyTitle => '過去12か月の活動';

  @override
  String get statsWeekdayTitle => 'よく読む曜日';

  @override
  String get statsTopSeriesTitle => 'よく読んだ作品';

  @override
  String get releaseCalendarTitle => '発売カレンダー';

  @override
  String get releaseCalendarEstimated => '予測';

  @override
  String get releaseCalendarConfidenceHigh => '信頼度：高';

  @override
  String get releaseCalendarConfidenceMedium => '信頼度：中';

  @override
  String get releaseCalendarConfidenceLow => '信頼度：低';

  @override
  String releaseCalendarNextChapter(String chapter) {
    return '第$chapter話の予定';
  }

  @override
  String releaseCalendarRhythmWeekday(String weekday) {
    return 'ふだんは$weekday';
  }

  @override
  String releaseCalendarRhythmEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日ごと',
    );
    return '$_temp0';
  }

  @override
  String get releaseCalendarLate => 'いつもより遅れています';

  @override
  String get releaseCalendarTomorrow => '明日';

  @override
  String get releaseCalendarEmptyTitle => '予測できる発売はありません';

  @override
  String get releaseCalendarEmptySubtitle =>
      'ライブラリに、近日中の発売を予測できるほど規則的な作品がありません。';

  @override
  String get releaseCalendarDisclaimer => '過去の発売日から予測した日付です。休載や遅れでずれることがあります。';

  @override
  String get releaseCalendarNotPredictedTitle => '予測なし';

  @override
  String releaseCalendarBeyond(int count) {
    return 'それ以降：$count';
  }

  @override
  String releaseCalendarIrregular(int count) {
    return '不定期：$count';
  }

  @override
  String releaseCalendarHiatus(int count) {
    return '休載中：$count';
  }

  @override
  String releaseCalendarInsufficient(int count) {
    return '発売データ不足：$count';
  }

  @override
  String releaseCalendarCompleted(int count) {
    return '完結：$count';
  }

  @override
  String get releaseCalendarLoadError => 'カレンダーを読み込めませんでした。';
}
