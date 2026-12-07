import AppTrackingTransparency
import UIKit

/// 新しく起動したときの、広告の同意（UMP）・ATT（トラッキングの許可）・広告の SDK の初期化の順番（`AdsManager.handleColdLaunch`）。
///
/// 同じ Mac で作っている別のアプリ（ごはん屋さんで何食べよう？の iOS 版）が、App Store の審査で
/// 「審査の端末（iOS・iPadOS 27.2.1）で ATT のダイアログが出ない」とリジェクトされた（Guideline 2.1。2026-12-03）。
/// アプリが active になる前（起動の途中）に ATT を聞くと、iOS はダイアログを出さずに `.notDetermined` のまま返すため。
/// このアプリも同じ作りだったので、次の順に直した（片思いチェッカー iOS と同じ形）:
/// 1. アプリが active になるまで待つ
/// 2. 同意の確認（UMP）。必要なら同意の画面・IDFA の説明を出す（説明の「続ける」の後に UMP が ATT のダイアログを出す）
/// 3. UMP の流れで ATT に答え終わっていれば、ここでは聞かない。まだ `.notDetermined` なら、active を確かめてから聞く
/// 4. 返ってきた値がまだ `.notDetermined` なら（ダイアログを出せなかったとみなし）、起動画面と同じ見た目の覆いを外してから、
///    次に active になったときにもう一度だけ聞く
/// 5. ATT の答えが決まるまで（または、もう一度聞いても決まらないとわかるまで）、広告の SDK の初期化・広告の読み込みはしない
///
/// iOS・SDK を呼ぶところは関数を持つ値で差し替えられる（protocol は作らない方針。単体テスト `AdsLaunchFlowTests`）。
/// Android 版には無い（ATT は iOS だけ）
struct AdsLaunchFlow {
    /// アプリが active になるまで待つ（もう active ならすぐ戻る）
    var waitUntilActive: () async -> Void
    /// 次に active になるまで待つ（いま active でも、いったん active でなくなって、また active になるまで）
    var waitForNextActivation: () async -> Void
    /// 同意の確認（UMP）。必要なら同意の画面・IDFA の説明を出す。出したら true
    var gatherConsent: () async -> Bool
    /// いまの ATT の状態
    var trackingStatus: () -> ATTrackingManager.AuthorizationStatus
    /// ATT のダイアログを出す。実際に出して答えが決まったら true（`AdsConsentManager.requestTrackingIfNeeded`）
    var requestTracking: () async -> Bool
    /// 広告の SDK を初期化して、広告を読み込めるようにする（ATT の答えが決まってから）
    var startAds: () -> Void

    /// - Parameter finishLaunch: 起動の分が終わったとき（覆いを外す）。引数は、アプリ起動広告を出してよいか
    ///   （同意の画面・ATT のダイアログを出さず、広告の SDK も初期化した回だけ true。全画面の表示を続けないため）
    func run(finishLaunch: (_ canShowAppOpenAd: Bool) async -> Void) async {
        await waitUntilActive()
        let formShown = await gatherConsent()
        var trackingAsked = false
        // UMP の「IDFA の説明」→ ATT で答え終わっていれば、ここでは聞かない
        if trackingStatus() == .notDetermined {
            await waitUntilActive()
            trackingAsked = await requestTracking()
            if !trackingAsked {
                // ダイアログを出せなかった。覆いで待たせずに外し、次に active になったときにもう一度だけ聞く。
                // 答えが決まる（もう一度聞いても決まらないとわかる）までは、広告の SDK を初期化しない
                await finishLaunch(false)
                await waitForNextActivation()
                await waitUntilActive()
                let askedAgain = await requestTracking()
                if !askedAgain { AppLog.error("ATT のダイアログをもう一度聞いても出せなかった") }
                startAds()
                return
            }
        }
        startAds()
        await finishLaunch(!formShown && !trackingAsked)
    }

    /// アプリで使うもの
    /// - Parameter onWillAsk: 同意の画面・ATT のダイアログを出す直前（覆いを外すため）
    static func live(consent: AdsConsentManager, onWillAsk: @escaping () -> Void, startAds: @escaping () -> Void) -> AdsLaunchFlow {
        AdsLaunchFlow(
            waitUntilActive: { await AppActivation.waitUntilActive() },
            waitForNextActivation: { await AppActivation.waitForNextActivation() },
            gatherConsent: { await consent.gatherConsent(onFormWillShow: onWillAsk) },
            trackingStatus: { ATTrackingManager.trackingAuthorizationStatus },
            requestTracking: {
                onWillAsk()
                return await consent.requestTrackingIfNeeded()
            },
            startAds: startAds
        )
    }
}

/// アプリが active（画面が出ていて操作できる状態）になるのを待つ
enum AppActivation {
    /// active になるまで待つ（もう active ならすぐ戻る）
    static func waitUntilActive() async {
        guard UIApplication.shared.applicationState != .active else { return }
        await ActivationWaiter().wait(finishIfActiveNow: true)
    }

    /// 次に active になるまで待つ（いま active でも、いったんほかのアプリ・ホーム画面などに移って戻ってくるまで待つ）
    static func waitForNextActivation() async {
        await ActivationWaiter().wait(finishIfActiveNow: false)
    }
}

/// `didBecomeActiveNotification` を1回だけ待つ
private final class ActivationWaiter {
    private var observer: (any NSObjectProtocol)?
    private var continuation: CheckedContinuation<Void, Never>?

    func wait(finishIfActiveNow: Bool) async {
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            observer = NotificationCenter.default.addObserver(
                forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.finish() }
            }
            // 待ち始める前に active になっていた場合も取りこぼさない（通知を登録した後で確かめる）
            if finishIfActiveNow, UIApplication.shared.applicationState == .active { finish() }
        }
    }

    private func finish() {
        guard let continuation else { return }
        self.continuation = nil
        if let observer { NotificationCenter.default.removeObserver(observer) }
        observer = nil
        continuation.resume()
    }
}
