import Cocoa
import FlutterMacOS
import MediaPlayer

class MainFlutterWindow: NSWindow, NSWindowDelegate {
  private var desktopBridge: MacDesktopBridge?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    self.delegate = self
    self.styleMask.insert(.fullSizeContentView)
    self.titlebarAppearsTransparent = true
    self.titleVisibility = .hidden

    desktopBridge = MacDesktopBridge(
      window: self,
      messenger: flutterViewController.engine.binaryMessenger
    )

    super.awakeFromNib()
  }

  func windowShouldClose(_ sender: NSWindow) -> Bool {
    if let bridge = desktopBridge, bridge.handleWindowShouldClose() {
      return false
    }
    return true
  }
}

final class MacDesktopBridge: NSObject {
  private weak var window: NSWindow?
  private let windowChannel: FlutterMethodChannel
  private let trayChannel: FlutterMethodChannel
  private let mediaChannel: FlutterMethodChannel
  private let lyricsChannel: FlutterMethodChannel
  private let fileExportChannel: FlutterMethodChannel

  private var windowInitialized = false
  private var forceQuitRequested = false

  // Tray state
  private var statusItem: NSStatusItem?
  private var traySongTitle = ""
  private var trayArtist = ""
  private var trayIsPlaying = false
  private var trayLyricsVisible = false
  private var trayLyricsLocked = false
  private var trayIsZh = true

  // Media controls
  private var mediaInitialized = false
  private var currentArtUrl = ""
  private var currentArtwork: MPMediaItemArtwork?

  // Desktop lyrics overlay
  private var lyricsPanel: LyricsOverlayPanel?

  init(window: NSWindow, messenger: FlutterBinaryMessenger) {
    self.window = window
    self.windowChannel = FlutterMethodChannel(
      name: "com.utopiaxc.utopia.music/desktop_window",
      binaryMessenger: messenger
    )
    self.trayChannel = FlutterMethodChannel(
      name: "com.utopiaxc.utopia.music/desktop_tray",
      binaryMessenger: messenger
    )
    self.mediaChannel = FlutterMethodChannel(
      name: "com.utopiaxc.utopia.music/desktop_media",
      binaryMessenger: messenger
    )
    self.lyricsChannel = FlutterMethodChannel(
      name: "com.utopiaxc.utopia.music/desktop_lyrics",
      binaryMessenger: messenger
    )
    self.fileExportChannel = FlutterMethodChannel(
      name: "com.utopiaxc.utopia.music/file_export",
      binaryMessenger: messenger
    )
    super.init()

    windowChannel.setMethodCallHandler(handleWindowCall)
    trayChannel.setMethodCallHandler(handleTrayCall)
    mediaChannel.setMethodCallHandler(handleMediaCall)
    lyricsChannel.setMethodCallHandler(handleLyricsCall)
    fileExportChannel.setMethodCallHandler(handleFileExportCall)
  }

  // MARK: - File Export Channel (NSSavePanel)
  private func handleFileExportCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard call.method == "saveFile" else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let args = call.arguments as? [String: Any],
          let typedData = args["bytes"] as? FlutterStandardTypedData else {
      result(["status": "error", "message": "Invalid arguments"])
      return
    }
    let fileName = (args["fileName"] as? String) ?? "UtopiaMusic.log"
    DispatchQueue.main.async { [weak self] in
      let panel = NSSavePanel()
      panel.canCreateDirectories = true
      panel.nameFieldStringValue = fileName
      if #available(macOS 11.0, *) {
        panel.allowedContentTypes = []
      }
      let finish: (NSApplication.ModalResponse) -> Void = { response in
        guard response == .OK, let url = panel.url else {
          result(["status": "cancelled"])
          return
        }
        do {
          try typedData.data.write(to: url, options: .atomic)
          result(["status": "saved", "path": url.path])
        } catch {
          result(["status": "error", "message": error.localizedDescription])
        }
      }
      if let win = self?.window {
        panel.beginSheetModal(for: win, completionHandler: finish)
      } else {
        finish(panel.runModal())
      }
    }
  }

  func handleWindowShouldClose() -> Bool {
    if !windowInitialized || forceQuitRequested {
      return false
    }
    windowChannel.invokeMethod("onCloseRequested", arguments: nil)
    return true
  }

  // MARK: - Window Channel
  private func handleWindowCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initialize":
      windowInitialized = true
      result(nil)
    case "startDragging":
      if let event = NSApp.currentEvent {
        window?.performDrag(with: event)
      }
      result(nil)
    case "minimize":
      window?.miniaturize(nil)
      result(nil)
    case "toggleMaximize":
      window?.zoom(nil)
      result(window?.isZoomed ?? false)
    case "isMaximized":
      result(window?.isZoomed ?? false)
    case "close":
      if handleWindowShouldClose() {
        result(nil)
      } else {
        window?.close()
        result(nil)
      }
    case "hideToTray":
      window?.orderOut(nil)
      result(nil)
    case "showFromTray":
      window?.makeKeyAndOrderFront(nil)
      NSApp.activate(ignoringOtherApps: true)
      result(nil)
    case "forceQuit":
      forceQuitRequested = true
      if let appDelegate = NSApp.delegate as? AppDelegate {
        appDelegate.allowTerminate = true
      }
      lyricsPanel?.close()
      if let item = statusItem {
        NSStatusBar.system.removeStatusItem(item)
        statusItem = nil
      }
      NSApp.terminate(nil)
      result(nil)
    case "setAlwaysOnTop":
      let args = call.arguments as? [String: Any]
      let onTop = (args?["value"] as? Bool) ?? false
      window?.level = onTop ? .floating : .normal
      result(nil)
    case "setDarkMode":
      let args = call.arguments as? [String: Any]
      let isDark = (args?["isDark"] as? Bool) ?? true
      window?.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Tray Channel
  private func handleTrayCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initialize":
      if statusItem == nil {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let btn = item.button {
          if #available(macOS 11.0, *),
             let img = NSImage(systemSymbolName: "music.note", accessibilityDescription: "Utopia Music") {
            img.isTemplate = true
            btn.image = img
          } else {
            btn.title = "♫"
          }
        }
        statusItem = item
        rebuildTrayMenu()
      }
      result(nil)
    case "updateState":
      if let args = call.arguments as? [String: Any] {
        traySongTitle = (args["songTitle"] as? String) ?? ""
        trayArtist = (args["artist"] as? String) ?? ""
        trayIsPlaying = (args["isPlaying"] as? Bool) ?? false
        trayLyricsVisible = (args["lyricsVisible"] as? Bool) ?? false
        trayLyricsLocked = (args["lyricsLocked"] as? Bool) ?? false
        trayIsZh = (args["isZh"] as? Bool) ?? true
        rebuildTrayMenu()
      }
      result(nil)
    case "dispose":
      if let item = statusItem {
        NSStatusBar.system.removeStatusItem(item)
        statusItem = nil
      }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func rebuildTrayMenu() {
    guard let item = statusItem else { return }
    let menu = NSMenu()
    let zh = trayIsZh

    let showItem = NSMenuItem(
      title: zh ? "显示 / 隐藏主窗口" : "Show / Hide Window",
      action: #selector(onTrayShowHide),
      keyEquivalent: ""
    )
    showItem.target = self
    menu.addItem(showItem)

    if !traySongTitle.isEmpty {
      let trackText = trayArtist.isEmpty ? traySongTitle : "\(traySongTitle) - \(trayArtist)"
      let infoItem = NSMenuItem(title: trackText, action: nil, keyEquivalent: "")
      infoItem.isEnabled = false
      menu.addItem(infoItem)
    }

    menu.addItem(.separator())

    let playItem = NSMenuItem(
      title: trayIsPlaying ? (zh ? "暂停" : "Pause") : (zh ? "播放" : "Play"),
      action: #selector(onTrayPlayPause),
      keyEquivalent: ""
    )
    playItem.target = self
    menu.addItem(playItem)

    let prevItem = NSMenuItem(title: zh ? "上一首" : "Previous", action: #selector(onTrayPrev), keyEquivalent: "")
    prevItem.target = self
    menu.addItem(prevItem)

    let nextItem = NSMenuItem(title: zh ? "下一首" : "Next", action: #selector(onTrayNext), keyEquivalent: "")
    nextItem.target = self
    menu.addItem(nextItem)

    menu.addItem(.separator())

    let lyricsItem = NSMenuItem(
      title: zh ? "桌面字幕" : "Desktop Lyrics",
      action: #selector(onTrayToggleLyrics),
      keyEquivalent: ""
    )
    lyricsItem.target = self
    lyricsItem.state = trayLyricsVisible ? .on : .off
    menu.addItem(lyricsItem)

    if trayLyricsVisible {
      let lockItem = NSMenuItem(
        title: zh ? "锁定桌面字幕" : "Lock Desktop Lyrics",
        action: #selector(onTrayToggleLyricsLock),
        keyEquivalent: ""
      )
      lockItem.target = self
      lockItem.state = trayLyricsLocked ? .on : .off
      menu.addItem(lockItem)
    }

    menu.addItem(.separator())

    let quitItem = NSMenuItem(
      title: zh ? "退出 Utopia Music" : "Quit Utopia Music",
      action: #selector(onTrayQuit),
      keyEquivalent: "q"
    )
    quitItem.target = self
    menu.addItem(quitItem)

    item.menu = menu
  }

  @objc private func onTrayShowHide() { trayChannel.invokeMethod("onShowHide", arguments: nil) }
  @objc private func onTrayPlayPause() { trayChannel.invokeMethod("onPlayPause", arguments: nil) }
  @objc private func onTrayPrev() { trayChannel.invokeMethod("onPrevious", arguments: nil) }
  @objc private func onTrayNext() { trayChannel.invokeMethod("onNext", arguments: nil) }
  @objc private func onTrayToggleLyrics() { trayChannel.invokeMethod("onToggleLyrics", arguments: nil) }
  @objc private func onTrayToggleLyricsLock() { trayChannel.invokeMethod("onToggleLyricsLock", arguments: nil) }
  @objc private func onTrayQuit() { trayChannel.invokeMethod("onQuit", arguments: nil) }

  // MARK: - Media Controls (MPNowPlayingInfoCenter & MPRemoteCommandCenter)
  private func handleMediaCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initialize":
      initializeMediaCommands()
      result(nil)
    case "updateNowPlaying":
      if let args = call.arguments as? [String: Any] {
        updateNowPlayingInfo(args)
      }
      result(nil)
    case "updatePosition":
      if let args = call.arguments as? [String: Any] {
        var info = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
        if let pos = args["position"] as? Double {
          info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = pos
        }
        if let rate = args["playbackRate"] as? Double {
          info[MPNowPlayingInfoPropertyPlaybackRate] = rate
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
      }
      result(nil)
    case "updatePlaybackState":
      if let args = call.arguments as? [String: Any] {
        let isPlaying = (args["isPlaying"] as? Bool) ?? false
        var info = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
        info[MPNowPlayingInfoPropertyPlaybackRate] = (args["playbackRate"] as? Double) ?? (isPlaying ? 1.0 : 0.0)
        if let pos = args["position"] as? Double {
          info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = pos
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
        MPNowPlayingInfoCenter.default().playbackState = isPlaying ? .playing : .paused
      }
      result(nil)
    case "updateCommandState":
      if let args = call.arguments as? [String: Any] {
        let rc = MPRemoteCommandCenter.shared()
        rc.nextTrackCommand.isEnabled = (args["hasNext"] as? Bool) ?? true
        rc.previousTrackCommand.isEnabled = (args["hasPrevious"] as? Bool) ?? true
      }
      result(nil)
    case "clearNowPlaying":
      MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
      MPNowPlayingInfoCenter.default().playbackState = .stopped
      currentArtUrl = ""
      currentArtwork = nil
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func initializeMediaCommands() {
    if mediaInitialized { return }
    mediaInitialized = true
    let rc = MPRemoteCommandCenter.shared()
    rc.playCommand.isEnabled = true
    rc.playCommand.addTarget { [weak self] _ in
      self?.mediaChannel.invokeMethod("onPlay", arguments: nil)
      return .success
    }
    rc.pauseCommand.isEnabled = true
    rc.pauseCommand.addTarget { [weak self] _ in
      self?.mediaChannel.invokeMethod("onPause", arguments: nil)
      return .success
    }
    rc.togglePlayPauseCommand.isEnabled = true
    rc.togglePlayPauseCommand.addTarget { [weak self] _ in
      self?.mediaChannel.invokeMethod("onPlayPause", arguments: nil)
      return .success
    }
    rc.nextTrackCommand.isEnabled = true
    rc.nextTrackCommand.addTarget { [weak self] _ in
      self?.mediaChannel.invokeMethod("onNext", arguments: nil)
      return .success
    }
    rc.previousTrackCommand.isEnabled = true
    rc.previousTrackCommand.addTarget { [weak self] _ in
      self?.mediaChannel.invokeMethod("onPrevious", arguments: nil)
      return .success
    }
    rc.changePlaybackPositionCommand.isEnabled = true
    rc.changePlaybackPositionCommand.addTarget { [weak self] event in
      guard let posEvent = event as? MPChangePlaybackPositionCommandEvent else {
        return .commandFailed
      }
      self?.mediaChannel.invokeMethod("onSeek", arguments: posEvent.positionTime)
      return .success
    }
  }

  private func updateNowPlayingInfo(_ args: [String: Any]) {
    let title = (args["title"] as? String) ?? ""
    let artist = (args["artist"] as? String) ?? ""
    let artUrl = (args["albumArt"] as? String) ?? ""
    let duration = (args["duration"] as? Double) ?? 0.0
    let position = (args["position"] as? Double) ?? 0.0
    let rate = (args["playbackRate"] as? Double) ?? 1.0
    let isPlaying = (args["isPlaying"] as? Bool) ?? false

    var info: [String: Any] = [
      MPMediaItemPropertyTitle: title,
      MPMediaItemPropertyArtist: artist,
      MPMediaItemPropertyPlaybackDuration: duration,
      MPNowPlayingInfoPropertyElapsedPlaybackTime: position,
      MPNowPlayingInfoPropertyPlaybackRate: rate,
    ]
    if artUrl == currentArtUrl, let art = currentArtwork {
      info[MPMediaItemPropertyArtwork] = art
    } else if !artUrl.isEmpty, let url = URL(string: artUrl) {
      currentArtUrl = artUrl
      currentArtwork = nil
      URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
        guard let self = self, let data = data, let img = NSImage(data: data),
              self.currentArtUrl == artUrl else { return }
        let artwork = MPMediaItemArtwork(boundsSize: img.size) { _ in img }
        DispatchQueue.main.async {
          self.currentArtwork = artwork
          var latest = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
          latest[MPMediaItemPropertyArtwork] = artwork
          MPNowPlayingInfoCenter.default().nowPlayingInfo = latest
        }
      }.resume()
    }
    MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    MPNowPlayingInfoCenter.default().playbackState = isPlaying ? .playing : .paused
  }

  // MARK: - Desktop Lyrics Overlay
  private func handleLyricsCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "show":
      if lyricsPanel == nil {
        lyricsPanel = LyricsOverlayPanel(channel: lyricsChannel)
      }
      lyricsPanel?.orderFrontRegardless()
      result(nil)
    case "hide":
      lyricsPanel?.orderOut(nil)
      result(nil)
    case "setLocked":
      if let args = call.arguments as? [String: Any] {
        let locked = (args["locked"] as? Bool) ?? false
        lyricsPanel?.setLocked(locked)
      }
      result(nil)
    case "updateLyric":
      if let args = call.arguments as? [String: Any] {
        let primary = (args["primary"] as? String) ?? ""
        let secondary = (args["secondary"] as? String) ?? ""
        let progress = CGFloat((args["progress"] as? Double) ?? 0.0)
        let isPlaying = (args["isPlaying"] as? Bool) ?? false
        lyricsPanel?.updateLyric(primary: primary, secondary: secondary, progress: progress, isPlaying: isPlaying)
      }
      result(nil)
    case "updateStyle":
      if let args = call.arguments as? [String: Any] {
        let fontSize = CGFloat((args["fontSize"] as? Double) ?? 26.0)
        let colorVal = (args["color"] as? Int) ?? 0xFFFFFF
        let opacity = CGFloat((args["opacity"] as? Double) ?? 0.95)
        lyricsPanel?.updateStyle(fontSize: fontSize, argb: colorVal, opacity: opacity)
      }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

final class LyricsOverlayPanel: NSPanel {
  private let overlayView: LyricsOverlayView

  init(channel: FlutterMethodChannel) {
    let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1280, height: 800)
    let width: CGFloat = 820
    let height: CGFloat = 116
    let origin = NSPoint(
      x: screenFrame.midX - width / 2,
      y: screenFrame.minY + 42
    )
    self.overlayView = LyricsOverlayView(
      frame: NSRect(x: 0, y: 0, width: width, height: height),
      channel: channel
    )
    super.init(
      contentRect: NSRect(origin: origin, size: NSSize(width: width, height: height)),
      styleMask: [.borderless, .nonactivatingPanel],
      backing: .buffered,
      defer: false
    )
    self.isOpaque = false
    self.backgroundColor = .clear
    self.hasShadow = false
    self.level = .floating
    self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    self.isMovableByWindowBackground = false
    self.contentView = overlayView
  }

  func setLocked(_ locked: Bool) {
    self.ignoresMouseEvents = locked
    overlayView.isLocked = locked
    overlayView.needsDisplay = true
  }

  func updateLyric(primary: String, secondary: String, progress: CGFloat, isPlaying: Bool) {
    overlayView.primaryText = primary.isEmpty ? "Utopia Music" : primary
    overlayView.secondaryText = secondary
    overlayView.progress = min(max(progress, 0.0), 1.0)
    overlayView.isPlaying = isPlaying
    overlayView.needsDisplay = true
  }

  func updateStyle(fontSize: CGFloat, argb: Int, opacity: CGFloat) {
    overlayView.fontSize = fontSize
    overlayView.textColor = NSColor(
      red: CGFloat((argb >> 16) & 0xFF) / 255.0,
      green: CGFloat((argb >> 8) & 0xFF) / 255.0,
      blue: CGFloat(argb & 0xFF) / 255.0,
      alpha: opacity
    )
    overlayView.needsDisplay = true
  }
}

final class LyricsOverlayView: NSView {
  private let channel: FlutterMethodChannel
  private var trackingArea: NSTrackingArea?
  private var hovered = false
  private var dragOffset: NSPoint?

  var isLocked = false
  var isPlaying = false
  var primaryText = "Utopia Music"
  var secondaryText = ""
  var progress: CGFloat = 0.0
  var fontSize: CGFloat = 26.0
  var textColor: NSColor = .white

  init(frame: NSRect, channel: FlutterMethodChannel) {
    self.channel = channel
    super.init(frame: frame)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func updateTrackingAreas() {
    super.updateTrackingAreas()
    if let existing = trackingArea {
      removeTrackingArea(existing)
    }
    let area = NSTrackingArea(
      rect: bounds,
      options: [.mouseEnteredAndExited, .activeAlways],
      owner: self,
      userInfo: nil
    )
    addTrackingArea(area)
    trackingArea = area
  }

  override func mouseEntered(with event: NSEvent) {
    if !isLocked {
      hovered = true
      needsDisplay = true
    }
  }

  override func mouseExited(with event: NSEvent) {
    if hovered {
      hovered = false
      needsDisplay = true
    }
  }

  private func buttonIndex(at point: NSPoint) -> Int? {
    guard hovered, !isLocked else { return nil }
    let btnY = bounds.height - 28
    guard point.y >= btnY, point.y <= btnY + 22 else { return nil }
    let totalW: CGFloat = 5 * 28 + 4 * 6
    let startX = (bounds.width - totalW) / 2
    for i in 0..<5 {
      let bx = startX + CGFloat(i) * 34
      if point.x >= bx && point.x <= bx + 28 {
        return i
      }
    }
    return nil
  }

  override func mouseDown(with event: NSEvent) {
    if isLocked { return }
    let pt = convert(event.locationInWindow, from: nil)
    if let idx = buttonIndex(at: pt) {
      switch idx {
      case 0: channel.invokeMethod("onPrevious", arguments: nil)
      case 1: channel.invokeMethod("onPlayPause", arguments: nil)
      case 2: channel.invokeMethod("onNext", arguments: nil)
      case 3: channel.invokeMethod("onToggleLock", arguments: nil)
      case 4: channel.invokeMethod("onClose", arguments: nil)
      default: break
      }
      return
    }
    dragOffset = event.locationInWindow
  }

  override func mouseDragged(with event: NSEvent) {
    guard !isLocked, let start = dragOffset, let win = window else { return }
    let current = NSEvent.mouseLocation
    win.setFrameOrigin(NSPoint(x: current.x - start.x, y: current.y - start.y))
  }

  override func mouseUp(with event: NSEvent) {
    dragOffset = nil
  }

  override func draw(_ dirtyRect: NSRect) {
    super.draw(dirtyRect)
    if hovered && !isLocked {
      let bgPath = NSBezierPath(roundedRect: bounds.insetBy(dx: 2, dy: 2), xRadius: 10, yRadius: 10)
      NSColor(calibratedWhite: 0.11, alpha: 0.72).setFill()
      bgPath.fill()
      NSColor(calibratedWhite: 1.0, alpha: 0.28).setStroke()
      bgPath.lineWidth = 1
      bgPath.stroke()

      let labels = ["⏮", isPlaying ? "⏸" : "▶", "⏭", "🔒", "✕"]
      let totalW: CGFloat = 5 * 28 + 4 * 6
      let startX = (bounds.width - totalW) / 2
      let btnY = bounds.height - 28
      let btnStyle = NSMutableParagraphStyle()
      btnStyle.alignment = .center
      let btnAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 12),
        .foregroundColor: NSColor.white,
        .paragraphStyle: btnStyle,
      ]
      for i in 0..<5 {
        let rect = NSRect(x: startX + CGFloat(i) * 34, y: btnY, width: 28, height: 22)
        NSColor(calibratedWhite: 1.0, alpha: 0.16).setFill()
        NSBezierPath(roundedRect: rect, xRadius: 5, yRadius: 5).fill()
        NSString(string: labels[i]).draw(in: rect.offsetBy(dx: 0, dy: -2), withAttributes: btnAttrs)
      }
    }

    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.85)
    shadow.shadowBlurRadius = 4
    shadow.shadowOffset = NSSize(width: 0, height: -1)

    let para = NSMutableParagraphStyle()
    para.alignment = .center
    para.lineBreakMode = .byTruncatingTail

    let primaryFont = NSFont.systemFont(ofSize: fontSize, weight: .bold)
    let primaryAttrs: [NSAttributedString.Key: Any] = [
      .font: primaryFont,
      .foregroundColor: textColor,
      .shadow: shadow,
      .paragraphStyle: para,
    ]
    let primaryY: CGFloat = secondaryText.isEmpty ? 30 : 42
    let availW: CGFloat = bounds.width - 32
    let measureAttrs: [NSAttributedString.Key: Any] = [.font: primaryFont]
    let naturalWidth = (primaryText as NSString).size(withAttributes: measureAttrs).width

    if naturalWidth > availW + 2 {
      let clipRect = NSRect(x: 16, y: primaryY - 4, width: availW, height: fontSize + 20)
      NSGraphicsContext.saveGraphicsState()
      NSBezierPath(rect: clipRect).addClip()
      let scrollT = min(max((progress - 0.12) / 0.76, 0.0), 1.0)
      let drawX = 16 - (naturalWidth - availW) * scrollT
      let scrollPara = NSMutableParagraphStyle()
      scrollPara.alignment = .left
      scrollPara.lineBreakMode = .byClipping
      let scrollAttrs: [NSAttributedString.Key: Any] = [
        .font: primaryFont,
        .foregroundColor: textColor,
        .shadow: shadow,
        .paragraphStyle: scrollPara,
      ]
      NSString(string: primaryText).draw(
        in: NSRect(x: drawX, y: primaryY, width: naturalWidth + 24, height: fontSize + 14),
        withAttributes: scrollAttrs
      )
      NSGraphicsContext.restoreGraphicsState()
    } else {
      NSString(string: primaryText).draw(
        in: NSRect(x: 16, y: primaryY, width: availW, height: fontSize + 14),
        withAttributes: primaryAttrs
      )
    }

    if !secondaryText.isEmpty {
      let subAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: max(13, fontSize * 0.58), weight: .regular),
        .foregroundColor: textColor.withAlphaComponent(0.85),
        .shadow: shadow,
        .paragraphStyle: para,
      ]
      NSString(string: secondaryText).draw(
        in: NSRect(x: 16, y: 12, width: bounds.width - 32, height: 26),
        withAttributes: subAttrs
      )
    }
  }
}
