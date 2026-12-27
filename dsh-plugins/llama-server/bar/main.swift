// llama-bar — macOS menu bar status + control for llama-srvd (the local llama-server backend).
// Build: swiftc -O main.swift -o llama-bar      (see bin/build-bar.sh; no Xcode project, no deps)
// Talks only to the control port (default http://127.0.0.1:1237): GET /status every 3 s,
// POST /start /stop /config /reload. Accessory app: no Dock icon, lives in the menu bar.

import AppKit
import Foundation

let control = ProcessInfo.processInfo.environment["LLAMA_SRVD_CONTROL"] ?? "http://127.0.0.1:1237"
let controlURL = URL(string: control)!

struct Status: Codable {
    var state: String
    var hold: Bool
    var pinned: Bool
    var pid: Int
    var rssMB: Int
    var coldStartSec: Double?
    var upSec: Int?
    var inFlight: Int
    var idleMin: Double
    var idleThresholdMin: Double
    var idleMinSetting: Double
    var memFreePct: Int?
    var tg: Double?
    var pp: Double?
    var lastCtxTokens: Int?
    var loadError: String?
    var unloadCount: Int?
    var conf: Conf?
    struct Conf: Codable { var alias: String; var serverLog: String; var extraFlags: String; var ctx: String }
}

final class BarController: NSObject, NSMenuDelegate {
    let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    var status: Status?
    var reachable = false
    var busy = false
    let menu = NSMenu()
    let session = URLSession(configuration: .ephemeral)

    override init() {
        super.init()
        if let b = statusItem.button { b.imagePosition = .imageLeading }
        menu.delegate = self
        statusItem.menu = menu
        render()
        Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in self?.poll() }
        poll()
    }

    // MARK: networking
    func poll() {
        var req = URLRequest(url: controlURL.appendingPathComponent("status"), timeoutInterval: 3)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        session.dataTask(with: req) { [weak self] data, resp, _ in
            DispatchQueue.main.async {
                guard let self else { return }
                if (resp as? HTTPURLResponse)?.statusCode == 200, let data, let s = try? JSONDecoder().decode(Status.self, from: data) {
                    self.status = s; self.reachable = true
                } else { self.reachable = false }
                self.render()
            }
        }.resume()
    }

    func post(_ path: String, body: [String: Any]? = nil, done: (() -> Void)? = nil) {
        var req = URLRequest(url: controlURL.appendingPathComponent(path), timeoutInterval: 900)
        req.httpMethod = "POST"
        if let body { req.httpBody = try? JSONSerialization.data(withJSONObject: body); req.setValue("application/json", forHTTPHeaderField: "Content-Type") }
        busy = true; render()
        session.dataTask(with: req) { [weak self] _, _, _ in
            DispatchQueue.main.async { self?.busy = false; self?.poll(); done?() }
        }.resume()
    }

    // MARK: status item text
    func render() {
        guard let b = statusItem.button else { return }
        b.image = NSImage(systemSymbolName: "brain.head.profile", accessibilityDescription: "llama-server") ?? NSImage(named: NSImage.actionTemplateName)
        var title = " ❌"
        if reachable, let s = status {
            let gb = String(format: "%.0fG", Double(s.rssMB) / 1024)
            switch s.state {
            case "ready":
                title = " \(gb)"
                if let tg = s.tg, s.upSec ?? 0 < 600 { title += " · \(Int(tg.rounded()))t/s" }
                if s.inFlight > 0 { title += " ●" }
                if s.pinned { title += " 📌" }
            case "loading": title = " ⏳ loading"
            case "stopping": title = " ⏳ stopping"
            default: title = s.hold ? " ⏸ \(s.conf?.alias ?? "")" : " 💤 \(s.conf?.alias ?? "")"
            }
        }
        b.title = title
        b.toolTip = "llama-server backend (llama-srvd)"
    }

    // MARK: menu
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let s = status
        let line1 = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        let line2 = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        let line3 = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        if !reachable {
            line1.title = "llama-srvd not reachable"
            line2.title = control
        } else if let s {
            let alias = s.conf?.alias ?? "model"
            let st = s.state == "ready" ? "ready" : s.state
            line1.title = "\(alias) · \(st)\(s.hold && s.state != "ready" ? " (stopped by you)" : "")\(s.pinned ? " · keep loaded" : "")"
            var parts = [String]()
            if s.state == "ready" {
                parts.append(String(format: "%.1f GB", Double(s.rssMB) / 1024))
                if let tg = s.tg { parts.append("\(Int(tg.rounded())) tok/s gen") }
                if let pp = s.pp { parts.append("\(Int(pp.rounded())) tok/s prompt") }
                if let c = s.lastCtxTokens { parts.append("ctx \(c / 1000)K") }
                parts.append("pid \(s.pid)")
            } else if s.state == "loading" {
                parts.append("cold start… (last: \(s.coldStartSec.map { "\($0)s" } ?? "?"))")
            } else {
                parts.append("RAM released")
                parts.append("wakes automatically on the next request")
            }
            line2.title = parts.joined(separator: " · ")
            var idle = "idle timeout \(Int(s.idleThresholdMin)) min"
            if s.state == "ready" { idle += " · idle \(String(format: "%.0f", s.idleMin)) min" }
            if let m = s.memFreePct { idle += " · mem free \(m)%" }
            line3.title = idle + (s.loadError.map { " · ⚠️ \($0)" } ?? "")
        }
        for l in [line1, line2, line3] { l.isEnabled = false; menu.addItem(l) }
        menu.addItem(.separator())

        let load = NSMenuItem(title: s?.state == "ready" ? "Stop & release memory" : "Load now", action: #selector(toggleLoad), keyEquivalent: "")
        load.target = self; load.isEnabled = reachable && !(s?.state == "loading" || s?.state == "stopping") && !busy
        menu.addItem(load)

        let pin = NSMenuItem(title: "Keep loaded (never idle-unload)", action: #selector(togglePin), keyEquivalent: "")
        pin.target = self; pin.state = (s?.pinned ?? false) ? .on : .off; pin.isEnabled = reachable
        menu.addItem(pin)

        let auto = NSMenuItem(title: "Wake automatically on a request", action: #selector(toggleAuto), keyEquivalent: "")
        auto.target = self; auto.state = (s?.hold ?? false) ? .off : .on; auto.isEnabled = reachable
        menu.addItem(auto)

        let idleItem = NSMenuItem(title: "Idle timeout", action: nil, keyEquivalent: "")
        let idleMenu = NSMenu()
        for min in [5, 15, 30, 60, 120, 240] {
            let it = NSMenuItem(title: min >= 60 && min % 60 == 0 ? "\(min / 60) h" : "\(min) min", action: #selector(setIdle(_:)), keyEquivalent: "")
            it.target = self; it.tag = min
            it.state = Int(s?.idleMinSetting ?? 30) == min ? .on : .off; it.isEnabled = reachable
            idleMenu.addItem(it)
        }
        let never = NSMenuItem(title: "Never (same as keep loaded)", action: #selector(setIdle(_:)), keyEquivalent: "")
        never.target = self; never.tag = 100000; never.state = Int(s?.idleMinSetting ?? 0) >= 100000 ? .on : .off; never.isEnabled = reachable
        idleMenu.addItem(never)
        idleItem.submenu = idleMenu
        menu.addItem(idleItem)

        let reload = NSMenuItem(title: "Reload config & restart server", action: #selector(reloadServer), keyEquivalent: "r")
        reload.target = self; reload.isEnabled = reachable && !busy
        menu.addItem(reload)
        menu.addItem(.separator())

        let openSrv = NSMenuItem(title: "Open server log", action: #selector(openLog(_:)), keyEquivalent: "")
        openSrv.target = self; openSrv.representedObject = s?.conf?.serverLog ?? ""
        let openDaemon = NSMenuItem(title: "Open daemon log", action: #selector(openLog(_:)), keyEquivalent: "")
        openDaemon.target = self; openDaemon.representedObject = NSHomeDirectory() + "/Library/Logs/llama-srvd/daemon.log"
        let copy = NSMenuItem(title: "Copy status JSON", action: #selector(copyStatus), keyEquivalent: "c")
        copy.target = self
        for it in [openSrv, openDaemon, copy] { it.isEnabled = reachable; menu.addItem(it) }
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit llama-bar (server keeps running)", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quit)
    }

    // MARK: actions
    @objc func toggleLoad() {
        if status?.state == "ready" { post("stop") } else { post("start") }
    }
    @objc func togglePin() { post("config", body: ["PINNED": !(status?.pinned ?? false)]) }
    @objc func toggleAuto() { post("config", body: ["HOLD": !(status?.hold ?? false)]) }
    @objc func setIdle(_ sender: NSMenuItem) { post("config", body: ["IDLE_MIN": sender.tag]) }
    @objc func reloadServer() { post("reload") }
    @objc func openLog(_ sender: NSMenuItem) {
        if let p = sender.representedObject as? String, !p.isEmpty { NSWorkspace.shared.open(URL(fileURLWithPath: p)) }
    }
    @objc func copyStatus() {
        if let s = status, let data = try? JSONEncoder().encode(s) {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(String(data: data, encoding: .utf8) ?? "", forType: .string)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var bar: BarController?
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        bar = BarController()
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
