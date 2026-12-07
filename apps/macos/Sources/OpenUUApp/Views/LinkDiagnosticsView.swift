import AppKit
import SwiftUI

// ============================================================================
// TAB 3: 链路检测 (Plain-Language Link Health, Jitter, Clarity & Tuning)
// ============================================================================

enum DiagHealthLevel: Equatable {
    case good
    case warning
    case critical

    var color: Color {
        switch self {
        case .good: return .green
        case .warning: return .orange
        case .critical: return .red
        }
    }

    var icon: String {
        switch self {
        case .good: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .critical: return "xmark.octagon.fill"
        }
    }

    var badgeText: String {
        switch self {
        case .good: return L10n.t("diag.level_good")
        case .warning: return L10n.t("diag.level_warn")
        case .critical: return L10n.t("diag.level_crit")
        }
    }
}

struct DiagCheckItem: Identifiable {
    let id: String
    let icon: String
    let categoryTitle: String
    let level: DiagHealthLevel
    let headline: String
    let plainExplanation: String
}

struct EvaluatedLinkDiagnosis {
    let overallLevel: DiagHealthLevel
    let heroTitle: String
    let heroSummary: String
    let punchFailureSummary: String
    let localEnvBadge: String
    let remoteEnvBadge: String
    let activeProxyBadge: String
    let showGuidesExpandedByDefault: Bool
    let recommendSmoothPreset: Bool
    let recommendHighClarityPreset: Bool
    let items: [DiagCheckItem]
}

enum LinkDiagnosisEvaluator {
    static func natLabel(_ natCode: String) -> String {
        switch natCode.lowercased() {
        case "cone": return L10n.t("diag.nat_cone")
        case "symmetric": return L10n.t("diag.nat_symmetric")
        case "udp_blocked": return L10n.t("diag.nat_udp_blocked")
        default: return L10n.t("diag.nat_unknown")
        }
    }

    static func ipv6StatusNote(localV6: Bool, remoteV6: Bool) -> String {
        if !localV6 && !remoteV6 {
            return L10n.t("diag.v6_note_both_missing")
        } else if !localV6 && remoteV6 {
            return L10n.t("diag.v6_note_local_missing")
        } else if localV6 && !remoteV6 {
            return L10n.t("diag.v6_note_remote_missing")
        } else {
            return L10n.t("diag.v6_yes")
        }
    }

    static func diagnoseHolePunchFailure(report: LinkDiagReportModel) -> (headline: String, detail: String, level: DiagHealthLevel) {
        if report.same_lan_subnet_missed {
            return (
                L10n.t("diag.path_missed_lan_title"),
                L10n.t("diag.path_missed_lan_desc"),
                .critical
            )
        }

        let v6Note = ipv6StatusNote(localV6: report.local_has_ipv6, remoteV6: report.remote_has_ipv6)
        var headline: String
        var detail: String

        if report.local_tun_detected {
            headline = L10n.t("diag.path_relay_tun_title")
            detail = L10n.f("diag.path_relay_tun_desc", report.local_tun_interface)
            if !report.local_has_ipv6 || !report.remote_has_ipv6 {
                detail += " " + v6Note
            }
        } else if report.local_has_ipv6 && report.remote_has_ipv6 {
            headline = L10n.t("diag.punch_v6_blocked_title")
            detail = L10n.t("diag.punch_v6_blocked_desc")
        } else if report.local_nat_type == "udp_blocked" || report.remote_nat_type == "udp_blocked" {
            headline = L10n.t("diag.punch_udp_blocked_title")
            detail = L10n.f("diag.punch_udp_blocked_desc", v6Note)
        } else if report.local_nat_type == "symmetric" && report.remote_nat_type == "symmetric" {
            headline = L10n.t("diag.punch_both_sym_title")
            detail = L10n.f("diag.punch_both_sym_desc", v6Note)
        } else if report.remote_nat_type == "symmetric" {
            headline = L10n.t("diag.punch_remote_sym_title")
            detail = L10n.f("diag.punch_remote_sym_desc", v6Note)
        } else if report.local_nat_type == "symmetric" {
            headline = L10n.t("diag.punch_local_sym_title")
            detail = L10n.f("diag.punch_local_sym_desc", v6Note)
        } else {
            headline = L10n.t("diag.punch_cgnat_title")
            detail = L10n.f("diag.punch_cgnat_desc", v6Note)
        }

        if !report.local_tun_detected && report.local_proxy_detected {
            detail += " " + L10n.f("diag.proxy_relay_detour_note", report.local_proxy_detail)
        }
        return (headline, detail, .warning)
    }

    static func evaluate(
        report: LinkDiagReportModel,
        liveTelemetry: VideoStreamTelemetry?
    ) -> EvaluatedLinkDiagnosis {
        let localV6Str = report.local_has_ipv6 ? L10n.t("diag.v6_yes") : L10n.t("diag.v6_no")
        let remoteV6Str = report.remote_has_ipv6 ? L10n.t("diag.v6_yes") : L10n.t("diag.v6_no")
        let localBadge = L10n.f("diag.env_local_badge", localV6Str, natLabel(report.local_nat_type))
        let remoteBadge = L10n.f("diag.env_remote_badge", remoteV6Str, natLabel(report.remote_nat_type))

        let proxyBadge: String = {
            if report.local_tun_detected && report.local_proxy_detected {
                return "\(report.local_tun_interface) · \(report.local_proxy_detail)"
            } else if report.local_tun_detected {
                return report.local_tun_interface
            } else if report.local_proxy_detected {
                return report.local_proxy_detail
            } else {
                return ""
            }
        }()

        if !report.ok {
            let errText = L10n.translateCoreMessage(report.error)
            var extraHint = L10n.t("diag.fail_hint_general")
            if report.local_tun_detected {
                extraHint = L10n.f("diag.fail_hint_tun", report.local_tun_interface)
            } else if report.local_proxy_detected {
                extraHint = L10n.f("diag.proxy_relay_detour_note", report.local_proxy_detail)
            }
            let punch = diagnoseHolePunchFailure(report: report)
            return EvaluatedLinkDiagnosis(
                overallLevel: .critical,
                heroTitle: L10n.t("diag.fail_hero_title"),
                heroSummary: "\(errText) — \(extraHint)",
                punchFailureSummary: punch.headline,
                localEnvBadge: localBadge,
                remoteEnvBadge: remoteBadge,
                activeProxyBadge: proxyBadge,
                showGuidesExpandedByDefault: true,
                recommendSmoothPreset: false,
                recommendHighClarityPreset: false,
                items: []
            )
        }

        // 1. Path & Routing Check (近道还是绕远路 + 打洞失败具体原因)
        let pathItem: DiagCheckItem
        let isRelay = report.link_mode == "wan_relay"
        let isLan = report.link_mode == "lan"
        var punchSummary = ""
        if isLan {
            pathItem = DiagCheckItem(
                id: "path",
                icon: "point.3.connected.trianglepath.dotted",
                categoryTitle: L10n.t("diag.cat_path"),
                level: .good,
                headline: L10n.t("diag.path_lan_title"),
                plainExplanation: L10n.t("diag.path_lan_desc")
            )
        } else if !isRelay {
            let modeTitle = report.is_ipv6
                ? L10n.t("diag.path_p2p_v6_title")
                : L10n.t("diag.path_p2p_v4_title")
            var desc = L10n.t("diag.path_p2p_desc")
            if report.local_tun_detected {
                desc += " " + L10n.f("diag.path_tun_note", report.local_tun_interface)
            }
            pathItem = DiagCheckItem(
                id: "path",
                icon: "point.3.connected.trianglepath.dotted",
                categoryTitle: L10n.t("diag.cat_path"),
                level: .good,
                headline: modeTitle,
                plainExplanation: desc
            )
        } else {
            let punch = diagnoseHolePunchFailure(report: report)
            punchSummary = "\(punch.headline) — \(punch.detail)"
            pathItem = DiagCheckItem(
                id: "path",
                icon: "point.3.connected.trianglepath.dotted",
                categoryTitle: L10n.t("diag.cat_path"),
                level: punch.level,
                headline: punch.headline,
                plainExplanation: punch.detail
            )
        }

        // 2. Lag, Jitter & Bandwidth Check (为什么卡顿/不跟手)
        let rttSpread = report.rtt_max_ms > report.rtt_min_ms ? (report.rtt_max_ms - report.rtt_min_ms) : 0
        let liveIdle: Bool = {
            guard let t = liveTelemetry else { return true }
            return (CFAbsoluteTimeGetCurrent() - t.updatedAt) >= 1.2
        }()
        let liveSpike = (!liveIdle ? (liveTelemetry?.maxGapMs ?? 0) : 0)
        let hasSevereJitterOrLoss = report.loss_percent >= 2.0
            || report.jitter_ms >= 42
            || rttSpread >= 95
            || liveSpike >= 190
        let hasHighLatency = report.rtt_avg_ms >= 125
        let hasLowBandwidth = report.probe_supported && report.downlink_mbps > 0 && report.downlink_mbps < 2.4

        let latencyItem: DiagCheckItem
        if hasSevereJitterOrLoss {
            latencyItem = DiagCheckItem(
                id: "latency",
                icon: "waveform.path.ecg",
                categoryTitle: L10n.t("diag.cat_lag"),
                level: .critical,
                headline: L10n.f("diag.lag_jitter_title", Int(report.rtt_avg_ms), Int(report.rtt_max_ms)),
                plainExplanation: L10n.f(
                    "diag.lag_jitter_desc",
                    Int(report.jitter_ms),
                    String(format: "%.1f", report.loss_percent)
                )
            )
        } else if hasHighLatency {
            latencyItem = DiagCheckItem(
                id: "latency",
                icon: "waveform.path.ecg",
                categoryTitle: L10n.t("diag.cat_lag"),
                level: .warning,
                headline: L10n.f("diag.lag_high_rtt_title", Int(report.rtt_avg_ms)),
                plainExplanation: L10n.t("diag.lag_high_rtt_desc")
            )
        } else if hasLowBandwidth {
            latencyItem = DiagCheckItem(
                id: "latency",
                icon: "waveform.path.ecg",
                categoryTitle: L10n.t("diag.cat_lag"),
                level: .warning,
                headline: L10n.f("diag.lag_low_bw_title", String(format: "%.1f", report.downlink_mbps)),
                plainExplanation: L10n.t("diag.lag_low_bw_desc")
            )
        } else {
            let bwText = report.downlink_mbps > 0
                ? String(format: "%.1f Mbps", report.downlink_mbps)
                : L10n.t("diag.bw_sufficient")
            latencyItem = DiagCheckItem(
                id: "latency",
                icon: "waveform.path.ecg",
                categoryTitle: L10n.t("diag.cat_lag"),
                level: .good,
                headline: L10n.f("diag.lag_good_title", Int(report.rtt_avg_ms), bwText),
                plainExplanation: L10n.f("diag.lag_good_desc", Int(report.jitter_ms))
            )
        }

        // 3. Clarity & Codec Check (为什么画面不清晰/字发虚)
        let clarityItem: DiagCheckItem
        var isScaledDownBlur = false
        var canOfferHighClarityPreset = false
        if let tele = liveTelemetry, tele.logicalWidth > 0 {
            let isMacHost = report.host_os.lowercased().contains("mac")
            // On Retina Mac Hosts full sharpness is ~1.8-2.0x; on 1x PC/Mac monitors full sharpness is ~1.0x.
            let expectedScale = isMacHost ? 1.55 : 0.92
            if tele.scaleRatio < expectedScale {
                isScaledDownBlur = true
                canOfferHighClarityPreset = true
                let pct = min(99, max(25, Int((tele.scaleRatio / (isMacHost ? 2.0 : 1.0)) * 100.0)))
                clarityItem = DiagCheckItem(
                    id: "clarity",
                    icon: "sparkles.tv",
                    categoryTitle: L10n.t("diag.cat_clarity"),
                    level: .warning,
                    headline: L10n.f("diag.clarity_scaled_title", pct),
                    plainExplanation: L10n.f(
                        "diag.clarity_scaled_desc",
                        "\(tele.encodedWidth)×\(tele.encodedHeight)",
                        tele.codecName
                    )
                )
            } else if isRelay && tele.codecName == "H.264" {
                clarityItem = DiagCheckItem(
                    id: "clarity",
                    icon: "sparkles.tv",
                    categoryTitle: L10n.t("diag.cat_clarity"),
                    level: .warning,
                    headline: L10n.t("diag.clarity_h264_relay_title"),
                    plainExplanation: L10n.t("diag.clarity_h264_relay_desc")
                )
            } else {
                clarityItem = DiagCheckItem(
                    id: "clarity",
                    icon: "sparkles.tv",
                    categoryTitle: L10n.t("diag.cat_clarity"),
                    level: .good,
                    headline: L10n.f("diag.clarity_live_good_title", "\(tele.encodedWidth)×\(tele.encodedHeight)", tele.codecName),
                    plainExplanation: L10n.t("diag.clarity_live_good_desc")
                )
            }
        } else {
            // Pre-stream / standalone prediction based on measured bandwidth & path
            let mbps = report.downlink_mbps
            if (report.probe_supported && mbps >= 8.0 && !isRelay) || isLan {
                clarityItem = DiagCheckItem(
                    id: "clarity",
                    icon: "sparkles.tv",
                    categoryTitle: L10n.t("diag.cat_clarity"),
                    level: .good,
                    headline: L10n.t("diag.clarity_pred_uhd_title"),
                    plainExplanation: L10n.t("diag.clarity_pred_uhd_desc")
                )
            } else if !report.probe_supported || mbps >= 3.0 {
                let level: DiagHealthLevel = isRelay && report.host_dynamic_res ? .warning : .good
                let title = isRelay
                    ? L10n.t("diag.clarity_pred_relay_ok_title")
                    : L10n.t("diag.clarity_pred_hd_title")
                let desc = isRelay
                    ? L10n.t("diag.clarity_pred_relay_ok_desc")
                    : L10n.t("diag.clarity_pred_hd_desc")
                if isRelay && report.host_dynamic_res {
                    canOfferHighClarityPreset = true
                }
                clarityItem = DiagCheckItem(
                    id: "clarity",
                    icon: "sparkles.tv",
                    categoryTitle: L10n.t("diag.cat_clarity"),
                    level: level,
                    headline: title,
                    plainExplanation: desc
                )
            } else {
                canOfferHighClarityPreset = true
                clarityItem = DiagCheckItem(
                    id: "clarity",
                    icon: "sparkles.tv",
                    categoryTitle: L10n.t("diag.cat_clarity"),
                    level: .warning,
                    headline: L10n.f("diag.clarity_pred_low_title", String(format: "%.1f", mbps)),
                    plainExplanation: L10n.t("diag.clarity_pred_low_desc")
                )
            }
        }

        // 4. Dual-End Hardware & Permissions Check (哪边电脑带不动/缺权限)
        let deviceItem: DiagCheckItem
        let missingPerm = report.probe_supported && (!report.host_screen_perm_ok || !report.host_input_perm_ok)
        let slowDecode = (liveTelemetry?.avgDecodeMs ?? 0) >= 16.5
        if missingPerm {
            deviceItem = DiagCheckItem(
                id: "device",
                icon: "cpu",
                categoryTitle: L10n.t("diag.cat_device"),
                level: .critical,
                headline: L10n.t("diag.dev_perm_missing_title"),
                plainExplanation: L10n.t("diag.dev_perm_missing_desc")
            )
        } else if slowDecode, let decMs = liveTelemetry?.avgDecodeMs {
            deviceItem = DiagCheckItem(
                id: "device",
                icon: "cpu",
                categoryTitle: L10n.t("diag.cat_device"),
                level: .warning,
                headline: L10n.f("diag.dev_slow_decode_title", String(format: "%.1f", decMs)),
                plainExplanation: L10n.t("diag.dev_slow_decode_desc")
            )
        } else if !report.probe_supported {
            deviceItem = DiagCheckItem(
                id: "device",
                icon: "cpu",
                categoryTitle: L10n.t("diag.cat_device"),
                level: .good,
                headline: L10n.t("diag.dev_legacy_host_title"),
                plainExplanation: L10n.t("diag.dev_legacy_host_desc")
            )
        } else {
            let fpsCap = report.host_target_fps > 0 ? Int(report.host_target_fps) : 45
            deviceItem = DiagCheckItem(
                id: "device",
                icon: "cpu",
                categoryTitle: L10n.t("diag.cat_device"),
                level: .good,
                headline: L10n.f("diag.dev_good_title", fpsCap),
                plainExplanation: L10n.t("diag.dev_good_desc")
            )
        }

        let items = [pathItem, latencyItem, clarityItem, deviceItem]
        let overall: DiagHealthLevel
        if items.contains(where: { $0.level == .critical }) {
            overall = .critical
        } else if items.contains(where: { $0.level == .warning }) {
            overall = .warning
        } else {
            overall = .good
        }

        // Compose the top plain-language Hero Verdict summarizing the #1 actionable finding
        let heroTitle: String
        let heroSummary: String
        if missingPerm {
            heroTitle = L10n.t("diag.hero_perm_title")
            heroSummary = L10n.t("diag.dev_perm_missing_desc")
        } else if report.same_lan_subnet_missed {
            heroTitle = L10n.t("diag.hero_missed_lan_title")
            heroSummary = L10n.t("diag.path_missed_lan_desc")
        } else if hasSevereJitterOrLoss {
            heroTitle = L10n.t("diag.hero_jitter_title")
            heroSummary = latencyItem.plainExplanation
        } else if isScaledDownBlur {
            heroTitle = L10n.t("diag.hero_blur_title")
            heroSummary = clarityItem.plainExplanation
        } else if hasLowBandwidth || isRelay {
            heroTitle = L10n.t("diag.hero_relay_title")
            heroSummary = pathItem.plainExplanation
        } else if hasHighLatency {
            heroTitle = L10n.t("diag.hero_high_rtt_title")
            heroSummary = latencyItem.plainExplanation
        } else {
            heroTitle = L10n.t("diag.hero_excellent_title")
            heroSummary = L10n.t("diag.hero_excellent_desc")
        }

        let recommendSmooth = hasSevereJitterOrLoss || hasLowBandwidth || hasHighLatency || slowDecode
        let recommendHighClarity = canOfferHighClarityPreset && !hasSevereJitterOrLoss && (report.downlink_mbps >= 2.0 || !report.probe_supported)
        let showGuides = isRelay || report.local_tun_detected || report.local_proxy_detected

        return EvaluatedLinkDiagnosis(
            overallLevel: overall,
            heroTitle: heroTitle,
            heroSummary: heroSummary,
            punchFailureSummary: punchSummary,
            localEnvBadge: localBadge,
            remoteEnvBadge: remoteBadge,
            activeProxyBadge: proxyBadge,
            showGuidesExpandedByDefault: showGuides,
            recommendSmoothPreset: recommendSmooth,
            recommendHighClarityPreset: recommendHighClarity,
            items: items
        )
    }

    private static func extractHostFromURL(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if let url = URL(string: trimmed), let host = url.host, !host.isEmpty {
            return host.trimmingCharacters(in: CharacterSet(charactersIn: ".")).lowercased()
        }
        return nil
    }

    private static func isIPv4Literal(_ host: String) -> Bool {
        let parts = host.split(separator: ".")
        guard parts.count == 4 else { return false }
        return parts.allSatisfy { UInt8($0) != nil }
    }

    static func collectDirectDomains(
        coordURL: String,
        relayURL: String,
        enablePublicFallback: Bool
    ) -> (domainSuffixes: [String], exactDomains: [String], ipCidrs: [String]) {
        var suffixes: [String] = ["1kb.ren"]
        var exact: [String] = []
        var ips: [String] = []

        let rawList = [coordURL] + relayURL.components(separatedBy: CharacterSet(charactersIn: ",; \t\n"))
        for item in rawList {
            guard let host = extractHostFromURL(item) else { continue }
            if host == "1kb.ren" || host.hasSuffix(".1kb.ren") {
                continue
            }
            if isIPv4Literal(host) {
                let cidr = "\(host)/32"
                if !ips.contains(cidr) { ips.append(cidr) }
            } else if !host.contains(":") {
                if !exact.contains(host) { exact.append(host) }
            }
        }
        if enablePublicFallback && !suffixes.contains("iroh.link") {
            suffixes.append("iroh.link")
        }
        for stun in ["stun.miwifi.com", "stun.qq.com", "stun.chat.bilibili.com", "stun.cloudflare.com"] {
            if !exact.contains(stun) { exact.append(stun) }
        }
        return (suffixes, exact, ips)
    }

    static func buildProxyDirectRulesSnippet(
        coordURL: String,
        relayURL: String,
        enablePublicFallback: Bool
    ) -> String {
        let collected = collectDirectDomains(
            coordURL: coordURL,
            relayURL: relayURL,
            enablePublicFallback: enablePublicFallback
        )
        var lines: [String] = [
            "# OpenUU Direct Rules (Clash / Mihomo / Surge)",
            "- PROCESS-NAME,OpenUU,DIRECT",
            "- PROCESS-NAME,OpenUUApp,DIRECT",
            "- PROCESS-NAME,OpenUUProxy,DIRECT",
            "- PROCESS-NAME,OpenUU.exe,DIRECT"
        ]
        for s in collected.domainSuffixes {
            lines.append("- DOMAIN-SUFFIX,\(s),DIRECT")
        }
        for d in collected.exactDomains {
            lines.append("- DOMAIN,\(d),DIRECT")
        }
        for ip in collected.ipCidrs {
            lines.append("- IP-CIDR,\(ip),DIRECT,no-resolve")
        }
        return lines.joined(separator: "\n")
    }

    static func buildRouterAIPrompt(
        report: LinkDiagReportModel,
        evaluated: EvaluatedLinkDiagnosis
    ) -> String {
        let localV6 = report.local_has_ipv6 ? L10n.t("diag.v6_yes") : L10n.t("diag.v6_no")
        let remoteV6 = report.remote_has_ipv6 ? L10n.t("diag.v6_yes") : L10n.t("diag.v6_no")
        let localDesc = "\(localV6), \(natLabel(report.local_nat_type))"
        let remoteDesc = "\(remoteV6), \(natLabel(report.remote_nat_type))"
        let punchReason = evaluated.punchFailureSummary.isEmpty ? evaluated.heroSummary : evaluated.punchFailureSummary
        let hostOS = report.host_os.isEmpty ? "Desktop" : report.host_os
        return L10n.f("diag.router_ai_prompt_tpl", localDesc, hostOS, remoteDesc, punchReason)
    }

    static func buildProxyAIPrompt(
        report: LinkDiagReportModel,
        evaluated: EvaluatedLinkDiagnosis,
        coordURL: String,
        relayURL: String,
        enablePublicFallback: Bool
    ) -> String {
        let collected = collectDirectDomains(
            coordURL: coordURL,
            relayURL: relayURL,
            enablePublicFallback: enablePublicFallback
        )
        let domainSummary = (collected.domainSuffixes.map { "*.\($0)" } + collected.exactDomains.filter { !$0.hasPrefix("stun.") } + collected.ipCidrs)
            .joined(separator: ", ")
        let detectedText = evaluated.activeProxyBadge.isEmpty ? "System Proxy / TUN" : evaluated.activeProxyBadge
        let procList = "OpenUU, OpenUUApp, OpenUUProxy (Windows: OpenUU.exe)"
        return L10n.f("diag.proxy_ai_prompt_tpl", "macOS", detectedText, procList, domainSummary)
    }

    static func buildCopyableReport(
        device: ManagedRemoteDevice,
        report: LinkDiagReportModel,
        liveTelemetry: VideoStreamTelemetry?,
        evaluated: EvaluatedLinkDiagnosis
    ) -> String {
        var lines: [String] = []
        lines.append("=== OpenUU \(L10n.t("tab.link_diagnostics")) ===")
        lines.append("\(device.alias) (\(device.formattedTarget))")
        lines.append("[\(evaluated.overallLevel.badgeText)] \(evaluated.heroTitle)")
        lines.append(evaluated.heroSummary)
        lines.append("\(evaluated.localEnvBadge) | \(evaluated.remoteEnvBadge)")
        lines.append("")
        for item in evaluated.items {
            lines.append("• [\(item.categoryTitle)] \(item.headline)")
            lines.append("  \(item.plainExplanation)")
        }
        if report.ok {
            lines.append("")
            lines.append("--- Technical Metrics ---")
            lines.append("Mode: \(report.link_mode) | Proto: \(report.transport_protocol) | Remote: \(report.remote_addr)")
            lines.append(String(
                format: "RTT min/avg/max: %d/%d/%d ms | Jitter: %d ms | Loss: %.1f%% | Downlink: %.1f Mbps",
                report.rtt_min_ms, report.rtt_avg_ms, report.rtt_max_ms, report.jitter_ms, report.loss_percent, report.downlink_mbps
            ))
            lines.append("Local IPv6: \(report.local_has_ipv6) | Local NAT: \(report.local_nat_type) | Remote IPv6: \(report.remote_has_ipv6) | Remote NAT: \(report.remote_nat_type)")
            lines.append("Local TUN: \(report.local_tun_detected ? report.local_tun_interface : "none") | Local Proxy: \(report.local_proxy_detected ? report.local_proxy_detail : "none")")
            if let t = liveTelemetry {
                lines.append(String(
                    format: "Live Stream: %@ %dx%d (logical %dx%d, scale %.2fx) | FPS %d/%d | %.2f Mbps | MaxGap %d ms | Decode %.2f ms",
                    t.codecName, t.encodedWidth, t.encodedHeight, t.logicalWidth, t.logicalHeight, t.scaleRatio,
                    t.fps, t.hostFPS, t.bitrateMbps, t.maxGapMs, t.avgDecodeMs
                ))
            }
        }
        return lines.joined(separator: "\n")
    }
}

struct LinkDiagnosticsView: View {
    @ObservedObject var state: AppState
    @ObservedObject var deviceBook: DeviceBookStore
    var onAddDevice: () -> Void

    @State private var showTechnicalDetails: Bool = false
    @State private var showGuidesOnHealthyLink: Bool = false
    @State private var copiedReportToast: Bool = false
    @State private var copiedRouterAIToast: Bool = false
    @State private var copiedProxyRulesToast: Bool = false
    @State private var copiedProxyAIToast: Bool = false

    private var sortedDevices: [ManagedRemoteDevice] {
        state.sortedDiagnosticDevices
    }

    var body: some View {
        Group {
            if sortedDevices.isEmpty {
                emptyDeviceBookView
            } else {
                HStack(spacing: 0) {
                    deviceSelectionColumn
                    Divider()
                    diagnosticDetailPane
                }
            }
        }
        .onAppear {
            if state.diagSelectedDeviceID == nil || state.selectedDiagnosticDevice == nil {
                if let first = sortedDevices.first {
                    state.selectDeviceForDiagnostics(first, autoStart: false)
                }
            }
        }
    }

    // MARK: - Empty Device Book State

    private var emptyDeviceBookView: some View {
        VStack(spacing: 14) {
            Image(systemName: "waveform.path.ecg.rectangle")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(Color.accentColor)
            Text(L10n.t("diag.empty_devices_title"))
                .font(.system(size: 16, weight: .bold))
            Text(L10n.t("diag.empty_devices_desc"))
                .font(.system(size: 12.5))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)
            Button {
                onAddDevice()
            } label: {
                Label(L10n.t("btn.add_device"), systemImage: "plus.circle.fill")
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.regular)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }

    // MARK: - Left Device List Selector ("选择设备列表 就会进入体检")

    private var deviceSelectionColumn: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(L10n.t("diag.select_device_header"))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(sortedDevices.count)")
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 1)
                    .background(Color.secondary.opacity(0.14))
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)

            Divider()

            ScrollView {
                LazyVStack(spacing: 6) {
                    ForEach(sortedDevices) { dev in
                        let isSelected = (state.diagSelectedDeviceID == dev.id)
                        let sess = state.sessions[dev.id]
                        let isConnected = (sess?.phase.isConnected == true)
                        let onlineState = deviceBook.presenceByID[dev.id] ?? .offline
                        let hasAuth = state.canDiagnoseWithoutPasswordPrompt(dev)

                        Button {
                            state.selectDeviceForDiagnostics(dev, autoStart: true)
                        } label: {
                            HStack(spacing: 10) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(isConnected ? Color.green.opacity(0.16) : Color.primary.opacity(0.06))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: "desktopcomputer")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(isConnected ? Color.green : (isSelected ? Color.accentColor : Color.secondary))
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 4) {
                                        Text(dev.alias)
                                            .font(.system(size: 13, weight: isSelected ? .bold : .medium))
                                            .lineLimit(1)
                                        if !hasAuth {
                                            Image(systemName: "lock.fill")
                                                .font(.system(size: 9.5))
                                                .foregroundStyle(.orange)
                                                .help(L10n.t("diag.need_pw_badge"))
                                        }
                                    }
                                    HStack(spacing: 5) {
                                        Circle()
                                            .fill(isConnected ? Color.green : (onlineState.isOnline ? Color.green.opacity(0.8) : Color.gray.opacity(0.45)))
                                            .frame(width: 6, height: 6)
                                        Text(isConnected ? L10n.t("devices.connected") : onlineState.label)
                                            .font(.system(size: 10.5))
                                            .foregroundStyle(isConnected || onlineState.isOnline ? Color.green : Color.secondary)
                                            .lineLimit(1)
                                    }
                                }
                                Spacer(minLength: 2)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .contentShape(RoundedRectangle(cornerRadius: 9))
                            .background(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .strokeBorder(isSelected ? Color.accentColor.opacity(0.4) : Color.clear, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(10)
            }
        }
        .frame(width: 215)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.45))
    }

    // MARK: - Right Diagnostic Report & Action Pane

    private var diagnosticDetailPane: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let dev = state.selectedDiagnosticDevice {
                    selectedDeviceHeaderCard(dev)

                    if state.diagNeedsPasswordPrompt {
                        passwordRequiredCard(dev)
                    }

                    if state.diagIsRunning {
                        runningProgressCard
                    } else if let report = state.diagReport {
                        let liveSnap = (state.sessions[dev.id]?.phase.isConnected == true)
                            ? (state.sessions[dev.id]?.primaryVideoTelemetry ?? state.diagLiveTelemetrySnapshot)
                            : state.diagLiveTelemetrySnapshot
                        let evaluated = LinkDiagnosisEvaluator.evaluate(report: report, liveTelemetry: liveSnap)

                        heroVerdictCard(dev: dev, report: report, liveSnap: liveSnap, evaluated: evaluated)

                        if report.ok {
                            quickTuningPrescriptionCard(dev: dev, evaluated: evaluated)

                            VStack(spacing: 10) {
                                ForEach(evaluated.items) { item in
                                    diagnosticItemCard(item)
                                }
                            }
                        }

                        optimizationGuidesSection(report: report, evaluated: evaluated)

                        if report.ok {
                            technicalDetailsSection(report: report, liveSnap: liveSnap)
                        }
                    } else if !state.diagNeedsPasswordPrompt {
                        readyToStartCard
                    }
                }
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func selectedDeviceHeaderCard(_ dev: ManagedRemoteDevice) -> some View {
        let isConnected = (state.sessions[dev.id]?.phase.isConnected == true)
        return HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(isConnected ? Color.green.opacity(0.15) : Color.accentColor.opacity(0.12))
                    .frame(width: 42, height: 42)
                Image(systemName: isConnected ? "bolt.horizontal.circle.fill" : "stethoscope")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(isConnected ? Color.green : Color.accentColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(dev.alias)
                        .font(.system(size: 16, weight: .bold))
                    Text(dev.formattedTarget)
                        .font(.system(size: 11.5, design: .monospaced))
                        .foregroundStyle(.secondary)
                    if isConnected {
                        Text(L10n.t("diag.live_session_tag"))
                            .font(.system(size: 10.5, weight: .semibold))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.18))
                            .foregroundStyle(.green)
                            .clipShape(Capsule())
                    }
                }
                Text(isConnected ? L10n.t("diag.mode_live_desc") : L10n.t("diag.mode_probe_desc"))
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if state.diagIsRunning {
                Button {
                    state.cancelLinkDiagnostics()
                } label: {
                    Label(L10n.t("btn.cancel"), systemImage: "stop.circle")
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)
            } else if !state.diagNeedsPasswordPrompt || !state.diagPasswordInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Button {
                    state.startLinkDiagnostics()
                } label: {
                    Label(
                        state.diagReport == nil ? L10n.t("diag.start_btn") : L10n.t("diag.retest_btn"),
                        systemImage: "arrow.clockwise.circle.fill"
                    )
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)
            }
        }
        .padding(14)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private func passwordRequiredCard(_ dev: ManagedRemoteDevice) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "lock.shield.fill")
                    .foregroundStyle(.orange)
                    .font(.system(size: 16))
                Text(L10n.t("diag.pw_required_title"))
                    .font(.system(size: 13.5, weight: .bold))
            }
            Text(L10n.t("diag.pw_required_desc"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                SecureField(L10n.t("diag.pw_placeholder"), text: $state.diagPasswordInput)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 240)
                    .onSubmit {
                        if !state.diagPasswordInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            state.startLinkDiagnostics(explicitPassword: state.diagPasswordInput)
                        }
                    }

                Toggle(L10n.t("diag.pw_remember"), isOn: $state.diagRememberPassword)
                    .toggleStyle(.checkbox)
                    .font(.system(size: 12))

                Spacer()

                Button {
                    state.startLinkDiagnostics(explicitPassword: state.diagPasswordInput)
                } label: {
                    Label(L10n.t("diag.start_btn"), systemImage: "play.fill")
                }
                .buttonStyle(.borderedProminent)
                .disabled(state.diagPasswordInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(14)
        .background(Color.orange.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(Color.orange.opacity(0.32), lineWidth: 1)
        )
    }

    private var readyToStartCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "stethoscope.circle")
                .font(.system(size: 38, weight: .light))
                .foregroundStyle(Color.accentColor)
            Text(L10n.t("diag.ready_title"))
                .font(.system(size: 14.5, weight: .bold))
            Text(L10n.t("diag.ready_desc"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 440)
            Button {
                state.startLinkDiagnostics()
            } label: {
                Label(L10n.t("diag.start_btn"), systemImage: "play.fill")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var runningProgressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ProgressView()
                    .controlSize(.small)
                Text(stageDescription(state.diagStageKey))
                    .font(.system(size: 13.5, weight: .semibold))
                Spacer()
                Text("\(Int(state.diagProgressValue * 100))%")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: state.diagProgressValue, total: 1.0)
                .progressViewStyle(.linear)
            Text(L10n.t("diag.running_hint"))
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func stageDescription(_ key: String) -> String {
        switch key {
        case "stage:handshake": return L10n.t("diag.stage_handshake")
        case "stage:path": return L10n.t("diag.stage_path")
        case "stage:latency": return L10n.t("diag.stage_latency")
        case "stage:bandwidth": return L10n.t("diag.stage_bandwidth")
        case "stage:summary": return L10n.t("diag.stage_summary")
        default: return L10n.t("diag.stage_handshake")
        }
    }

    private func heroVerdictCard(
        dev: ManagedRemoteDevice,
        report: LinkDiagReportModel,
        liveSnap: VideoStreamTelemetry?,
        evaluated: EvaluatedLinkDiagnosis
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: evaluated.overallLevel.icon)
                    .font(.system(size: 22))
                    .foregroundStyle(evaluated.overallLevel.color)
                Text(evaluated.overallLevel.badgeText)
                    .font(.system(size: 11.5, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2.5)
                    .background(evaluated.overallLevel.color.opacity(0.16))
                    .foregroundStyle(evaluated.overallLevel.color)
                    .clipShape(Capsule())
                Text(evaluated.heroTitle)
                    .font(.system(size: 15.5, weight: .bold))
                Spacer()

                Button {
                    let text = LinkDiagnosisEvaluator.buildCopyableReport(
                        device: dev,
                        report: report,
                        liveTelemetry: liveSnap,
                        evaluated: evaluated
                    )
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(text, forType: .string)
                    copiedReportToast = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        copiedReportToast = false
                    }
                } label: {
                    Label(
                        copiedReportToast ? L10n.t("diag.copied_btn") : L10n.t("diag.copy_report_btn"),
                        systemImage: copiedReportToast ? "checkmark" : "doc.on.doc"
                    )
                }
                .controlSize(.small)
                .buttonStyle(.bordered)
            }

            Text(evaluated.heroSummary)
                .font(.system(size: 13))
                .foregroundStyle(.primary.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)

            if report.ok {
                HStack(spacing: 18) {
                    metricPill(label: L10n.t("diag.pill_channel"), value: channelShortLabel(report))
                    metricPill(label: L10n.t("diag.pill_rtt"), value: "\(report.rtt_avg_ms) ms")
                    metricPill(label: L10n.t("diag.pill_jitter"), value: "\(report.jitter_ms) ms")
                    if report.downlink_mbps > 0 {
                        metricPill(label: L10n.t("diag.pill_bw"), value: String(format: "%.1f Mbps", report.downlink_mbps))
                    }
                    metricPill(label: L10n.t("diag.pill_loss"), value: String(format: "%.1f%%", report.loss_percent))
                }
                .padding(.top, 4)
            }
        }
        .padding(16)
        .background(evaluated.overallLevel.color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(evaluated.overallLevel.color.opacity(0.32), lineWidth: 1)
        )
    }

    private func quickTuningPrescriptionCard(
        dev: ManagedRemoteDevice,
        evaluated: EvaluatedLinkDiagnosis
    ) -> some View {
        let activeMode = state.sessions[dev.id]?.qualityMode ?? .auto
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(L10n.t("diag.tune_title"), systemImage: "slider.horizontal.3")
                    .font(.system(size: 13, weight: .bold))
                Spacer()
                if !state.diagOptimizationFeedback.isEmpty {
                    Text(state.diagOptimizationFeedback)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.green)
                }
            }

            HStack(spacing: 10) {
                if evaluated.recommendHighClarityPreset {
                    Button {
                        state.applyDiagQualityOptimization(mode: .high, preferHEVC: true)
                    } label: {
                        Label(L10n.t("diag.btn_lock_high"), systemImage: "sparkles")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                } else {
                    Button {
                        state.applyDiagQualityOptimization(mode: .high, preferHEVC: true)
                    } label: {
                        Label(L10n.t("diag.btn_lock_high"), systemImage: "sparkles")
                    }
                    .buttonStyle(.bordered)
                    .tint(activeMode == .high ? .accentColor : nil)
                    .controlSize(.small)
                }

                if evaluated.recommendSmoothPreset {
                    Button {
                        state.applyDiagQualityOptimization(mode: .smooth, preferHEVC: true)
                    } label: {
                        Label(L10n.t("diag.btn_smooth_anti_lag"), systemImage: "hare.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                } else {
                    Button {
                        state.applyDiagQualityOptimization(mode: .smooth, preferHEVC: true)
                    } label: {
                        Label(L10n.t("diag.btn_smooth_anti_lag"), systemImage: "hare.fill")
                    }
                    .buttonStyle(.bordered)
                    .tint(activeMode == .smooth ? .accentColor : nil)
                    .controlSize(.small)
                }

                Button {
                    state.applyDiagQualityOptimization(mode: .auto, preferHEVC: true)
                } label: {
                    Text(L10n.t("diag.btn_auto_balanced"))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Spacer()
            }
        }
        .padding(13)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    private func diagnosticItemCard(_ item: DiagCheckItem) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(item.level.color.opacity(0.14))
                    .frame(width: 32, height: 32)
                Image(systemName: item.icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(item.level.color)
            }
            .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 7) {
                    Text(item.categoryTitle)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Circle()
                        .fill(item.level.color)
                        .frame(width: 6, height: 6)
                    Text(item.headline)
                        .font(.system(size: 13.5, weight: .bold))
                }
                Text(item.plainExplanation)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(13)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(item.level == .good ? Color.primary.opacity(0.06) : item.level.color.opacity(0.28), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func optimizationGuidesSection(
        report: LinkDiagReportModel,
        evaluated: EvaluatedLinkDiagnosis
    ) -> some View {
        if evaluated.showGuidesExpandedByDefault {
            VStack(alignment: .leading, spacing: 10) {
                Label(L10n.t("diag.guide_section_title"), systemImage: "bolt.shield.fill")
                    .font(.system(size: 13.5, weight: .bold))
                    .padding(.top, 2)
                routerDirectGuideCard(report: report, evaluated: evaluated)
                proxyDirectGuideCard(report: report, evaluated: evaluated)
            }
        } else {
            DisclosureGroup(isExpanded: $showGuidesOnHealthyLink) {
                VStack(alignment: .leading, spacing: 10) {
                    routerDirectGuideCard(report: report, evaluated: evaluated)
                    proxyDirectGuideCard(report: report, evaluated: evaluated)
                }
                .padding(.top, 8)
            } label: {
                Label(L10n.t("diag.guide_toggle_hint"), systemImage: "network.badge.shield.half.filled")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .background(Color(nsColor: .controlBackgroundColor).opacity(0.55))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }

    private func routerDirectGuideCard(
        report: LinkDiagReportModel,
        evaluated: EvaluatedLinkDiagnosis
    ) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .center, spacing: 8) {
                Image(systemName: "wifi.router.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
                Text(L10n.t("diag.router_card_title"))
                    .font(.system(size: 13.5, weight: .bold))
                Spacer()
                Button {
                    let prompt = LinkDiagnosisEvaluator.buildRouterAIPrompt(report: report, evaluated: evaluated)
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(prompt, forType: .string)
                    copiedRouterAIToast = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        copiedRouterAIToast = false
                    }
                } label: {
                    Label(
                        copiedRouterAIToast ? L10n.t("diag.copied_btn") : L10n.t("diag.btn_copy_router_ai"),
                        systemImage: copiedRouterAIToast ? "checkmark" : "sparkles.rectangle.stack"
                    )
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }

            HStack(spacing: 8) {
                envTagBadge(evaluated.localEnvBadge, highlight: !report.local_has_ipv6 || report.local_nat_type == "symmetric")
                envTagBadge(evaluated.remoteEnvBadge, highlight: !report.remote_has_ipv6 || report.remote_nat_type == "symmetric")
            }

            Text(L10n.t("diag.router_card_sub"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 5) {
                guideBulletText(L10n.t("diag.router_tip_1"))
                guideBulletText(L10n.t("diag.router_tip_2"))
                guideBulletText(L10n.t("diag.router_tip_3"))
                guideBulletText(L10n.t("diag.router_tip_4"))
            }

            Text("💡 " + L10n.t("diag.router_ai_hint"))
                .font(.system(size: 11.5))
                .foregroundStyle(Color.accentColor)
                .padding(.top, 2)
        }
        .padding(14)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(Color.accentColor.opacity(0.24), lineWidth: 1)
        )
    }

    private func proxyDirectGuideCard(
        report: LinkDiagReportModel,
        evaluated: EvaluatedLinkDiagnosis
    ) -> some View {
        let proxyActive = !evaluated.activeProxyBadge.isEmpty
        let rulesSnippet = LinkDiagnosisEvaluator.buildProxyDirectRulesSnippet(
            coordURL: state.wanCoordURL,
            relayURL: state.wanRelayURL,
            enablePublicFallback: state.wanEnablePublicFallback
        )
        return VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .center, spacing: 8) {
                Image(systemName: "arrow.triangle.branch")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(proxyActive ? Color.orange : Color.accentColor)
                Text(L10n.t("diag.proxy_card_title"))
                    .font(.system(size: 13.5, weight: .bold))
                Spacer()
                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(rulesSnippet, forType: .string)
                    copiedProxyRulesToast = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        copiedProxyRulesToast = false
                    }
                } label: {
                    Label(
                        copiedProxyRulesToast ? L10n.t("diag.copied_btn") : L10n.t("diag.btn_copy_proxy_rules"),
                        systemImage: copiedProxyRulesToast ? "checkmark" : "doc.on.clipboard"
                    )
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Button {
                    let prompt = LinkDiagnosisEvaluator.buildProxyAIPrompt(
                        report: report,
                        evaluated: evaluated,
                        coordURL: state.wanCoordURL,
                        relayURL: state.wanRelayURL,
                        enablePublicFallback: state.wanEnablePublicFallback
                    )
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(prompt, forType: .string)
                    copiedProxyAIToast = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                        copiedProxyAIToast = false
                    }
                } label: {
                    Label(
                        copiedProxyAIToast ? L10n.t("diag.copied_btn") : L10n.t("diag.btn_copy_proxy_ai"),
                        systemImage: copiedProxyAIToast ? "checkmark" : "sparkles.rectangle.stack"
                    )
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }

            if proxyActive {
                envTagBadge(L10n.f("diag.proxy_detected_badge", evaluated.activeProxyBadge), highlight: true)
            }

            Text(L10n.t("diag.proxy_card_desc"))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Text(rulesSnippet)
                .font(.system(size: 11, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(9)
                .background(Color(nsColor: .windowBackgroundColor).opacity(0.85))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                )

            Text("💡 " + L10n.t("diag.proxy_ai_hint"))
                .font(.system(size: 11.5))
                .foregroundStyle(proxyActive ? Color.orange : Color.accentColor)
        }
        .padding(14)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder((proxyActive ? Color.orange : Color.primary).opacity(proxyActive ? 0.36 : 0.1), lineWidth: 1)
        )
    }

    private func envTagBadge(_ text: String, highlight: Bool) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background((highlight ? Color.orange : Color.green).opacity(0.14))
            .foregroundStyle(highlight ? Color.orange : Color.green)
            .clipShape(Capsule())
    }

    private func guideBulletText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(.primary.opacity(0.9))
            .fixedSize(horizontal: false, vertical: true)
    }

    private func technicalDetailsSection(
        report: LinkDiagReportModel,
        liveSnap: VideoStreamTelemetry?
    ) -> some View {
        DisclosureGroup(isExpanded: $showTechnicalDetails) {
            VStack(alignment: .leading, spacing: 6) {
                techRow(L10n.t("diag.tech_protocol"), "\(report.transport_protocol) (\(report.remote_addr))")
                techRow(
                    L10n.t("diag.tech_rtt_detail"),
                    "min \(report.rtt_min_ms) ms / avg \(report.rtt_avg_ms) ms / max \(report.rtt_max_ms) ms (jitter \(report.jitter_ms) ms)"
                )
                techRow(
                    L10n.t("diag.tech_bw_loss"),
                    String(format: "%.1f Mbps · Loss %.1f%%", report.downlink_mbps, report.loss_percent)
                )
                techRow(
                    L10n.t("diag.tech_local_env"),
                    "IPv6: \(report.local_has_ipv6 ? "Yes" : "No") · NAT: \(report.local_nat_type) · Remote IPv6: \(report.remote_has_ipv6 ? "Yes" : "No") (\(report.remote_nat_type)) · TUN: \(report.local_tun_detected ? report.local_tun_interface : "None") · Proxy: \(report.local_proxy_detected ? report.local_proxy_detail : "None")"
                )
                if let snap = liveSnap {
                    techRow(
                        L10n.t("diag.tech_live_video"),
                        String(
                            format: "%@ %dx%d (%.2fx) · %d FPS · %.2f Mbps · Decode %.2f ms · MaxGap %d ms",
                            snap.codecName, snap.encodedWidth, snap.encodedHeight, snap.scaleRatio,
                            snap.fps, snap.bitrateMbps, snap.avgDecodeMs, snap.maxGapMs
                        )
                    )
                }
            }
            .padding(.top, 8)
        } label: {
            Text(L10n.t("diag.tech_toggle"))
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func techRow(_ key: String, _ val: String) -> some View {
        HStack {
            Text(key)
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
                .frame(width: 150, alignment: .leading)
            Text(val)
                .font(.system(size: 11.5, design: .monospaced))
                .textSelection(.enabled)
            Spacer()
        }
    }

    private func metricPill(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.75))
        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
    }

    private func channelShortLabel(_ r: LinkDiagReportModel) -> String {
        switch r.link_mode {
        case "lan": return L10n.t("tier.lan")
        case "wan_direct": return r.is_ipv6 ? "IPv6 P2P" : L10n.t("tier.wan_direct")
        default: return L10n.t("tier.wan_relay")
        }
    }
}
