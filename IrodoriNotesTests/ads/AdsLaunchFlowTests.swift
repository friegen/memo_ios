import AppTrackingTransparency
import Testing
@testable import IrodoriNotes

/// 新しく起動したときの、広告の同意・ATT・広告の SDK の初期化の順番（`AdsLaunchFlow`）。
/// 別のアプリが審査で「ATT のダイアログが出ない」とリジェクトされた（2026-12-03）のと同じ作りを直したことを確かめる
/// （片思いチェッカー iOS の AdsLaunchFlowTests と同じ観点）。
struct AdsLaunchFlowTests {

    /// 呼ばれた順を記録する偽物。`requestResults` は ATT のダイアログを出したときに決まる値（順に使う）
    private final class Recorder {
        var log: [String] = []
        var status: ATTrackingManager.AuthorizationStatus
        var requestResults: [ATTrackingManager.AuthorizationStatus]
        /// 同意の確認（UMP）の中で ATT が決まる（UMP が IDFA の説明 → ATT を出した）とき、その値
        var statusAfterConsent: ATTrackingManager.AuthorizationStatus?
        var formShown = false

        init(status: ATTrackingManager.AuthorizationStatus, requestResults: [ATTrackingManager.AuthorizationStatus] = []) {
            self.status = status
            self.requestResults = requestResults
        }

        var flow: AdsLaunchFlow {
            AdsLaunchFlow(
                waitUntilActive: { self.log.append("active") },
                waitForNextActivation: { self.log.append("nextActive") },
                gatherConsent: {
                    self.log.append("consent")
                    if let after = self.statusAfterConsent { self.status = after }
                    return self.formShown
                },
                trackingStatus: { self.status },
                requestTracking: {
                    self.log.append("att")
                    if !self.requestResults.isEmpty { self.status = self.requestResults.removeFirst() }
                    return self.status != .notDetermined
                },
                startAds: { self.log.append("startAds") }
            )
        }

        func run() async {
            await flow.run { canShowAppOpenAd in
                self.log.append("finish(\(canShowAppOpenAd))")
            }
        }
    }

    @Test func waitsForActive_thenConsent_thenChecksActiveAgain_thenAsksTracking_thenStartsAds() async {
        let recorder = Recorder(status: .notDetermined, requestResults: [.authorized])
        await recorder.run()
        // ATT のダイアログを出した回はアプリ起動広告を出さない
        #expect(recorder.log == ["active", "consent", "active", "att", "startAds", "finish(false)"])
    }

    @Test func trackingStillNotDetermined_finishesLaunch_andAsksOnceMoreOnNextActivation() async {
        let recorder = Recorder(status: .notDetermined, requestResults: [.notDetermined, .denied])
        await recorder.run()
        #expect(recorder.log == ["active", "consent", "active", "att", "finish(false)", "nextActive", "active", "att", "startAds"])
    }

    @Test func doesNotStartAdsUntilTrackingIsDecided() async throws {
        let recorder = Recorder(status: .notDetermined, requestResults: [.notDetermined, .authorized])
        await recorder.run()
        let startAds = try #require(recorder.log.firstIndex(of: "startAds"))
        let lastAtt = try #require(recorder.log.lastIndex(of: "att"))
        #expect(lastAtt < startAds)
        #expect(recorder.log.filter { $0 == "startAds" }.count == 1)
    }

    @Test func stillNotDeterminedAfterRetry_doesNotAskAgain_andStartsAds() async {
        let recorder = Recorder(status: .notDetermined, requestResults: [.notDetermined, .notDetermined])
        await recorder.run()
        #expect(recorder.log.filter { $0 == "att" }.count == 2)
        #expect(recorder.log.last == "startAds")
    }

    @Test func denied_isNotAskedAgain() async {
        let recorder = Recorder(status: .notDetermined, requestResults: [.denied])
        await recorder.run()
        #expect(recorder.log == ["active", "consent", "active", "att", "startAds", "finish(false)"])
    }

    @Test func trackingDecidedInUmpExplainer_isNotAskedByApp() async {
        let recorder = Recorder(status: .notDetermined)
        recorder.statusAfterConsent = .authorized
        recorder.formShown = true
        await recorder.run()
        #expect(recorder.log == ["active", "consent", "startAds", "finish(false)"])
    }

    @Test func trackingDecidedInEarlierLaunch_isNotAsked_andAppOpenAdIsAllowed() async {
        for status in [ATTrackingManager.AuthorizationStatus.authorized, .denied, .restricted] {
            let recorder = Recorder(status: status)
            await recorder.run()
            #expect(recorder.log == ["active", "consent", "startAds", "finish(true)"])
        }
    }

    @Test func consentFormShown_appOpenAdIsNotAllowed() async {
        let recorder = Recorder(status: .denied)
        recorder.formShown = true
        await recorder.run()
        #expect(recorder.log == ["active", "consent", "startAds", "finish(false)"])
    }
}
