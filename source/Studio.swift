import Cocoa
import WebKit
import ApplicationServices

// Only inspect semantic button labels. Never query AXValue, chat text, keys or screenshots.
enum Phase:String { case idle, sent, think, done }
struct Signals {
    var thinking=false, misses=0, ready=0
    mutating func update(_ button:Int)->Phase? {
        if button==2 {
            misses=0;ready=0
            if !thinking {thinking=true;return .sent}
            return nil
        }
        if button==1 {
            misses=0; ready += 1
            if thinking && ready>=2 {thinking=false;return .done}
        } else {
            ready=0; misses += 1
            if thinking && misses>=6 {thinking=false;return .idle}
        }
        return nil
    }
}
func buttonKind(_ s:String)->Int {
    let v=s.trimmingCharacters(in:.whitespacesAndNewlines).lowercased()
    if ["停止","停止生成","停止回复","停止响应","停止任务","停止运行","停止流式传输","stop","stop generating","stop streaming","stop response","stop responding","stop task","stop turn","stop running","stop generation"].contains(v){return 2}
    if ["发送","发送消息","发送提示","提交","发送提示词","send","send message","send prompt","submit","submit message","submit prompt","语音模式","start voice mode","使用语音模式","启动语音模式","start voice","进入语音模式","use voice mode","开启语音聊天","开始语音聊天","开始新的语音聊天","start voice chat","start new voice chat","start a new voice chat"].contains(v){return 1}
    return 0
}
func attr(_ e:AXUIElement,_ key:String)->CFTypeRef? {
    var a:CFTypeRef?
    return AXUIElementCopyAttributeValue(e,key as CFString,&a) == .success ? a:nil
}
func rect(_ e:AXUIElement)->CGRect? {
    guard let a=attr(e,"AXPosition"),let b=attr(e,"AXSize"),CFGetTypeID(a)==AXValueGetTypeID(),CFGetTypeID(b)==AXValueGetTypeID() else{return nil}
    var p=CGPoint.zero,z=CGSize.zero
    guard AXValueGetValue(a as! AXValue,.cgPoint,&p),AXValueGetValue(b as! AXValue,.cgSize,&z) else{return nil}
    return CGRect(origin:p,size:z)
}
final class Reader {
    var saved:AXUIElement?, savedWindow:AXUIElement?, parent:AXUIElement?
    func inspect(_ pid:pid_t)->(CGRect?,Int,Bool){
        let app=AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app,0.10)
        guard let a=attr(app,"AXFocusedWindow"),CFGetTypeID(a)==AXUIElementGetTypeID() else{return(nil,0,false)}
        let win=a as! AXUIElement
        guard let frame=rect(win) else{return(nil,0,false)}
        let changed=savedWindow.map{!CFEqual($0,win)} ?? true
        if changed {saved=nil;parent=nil;savedWindow=win}
        func kind(_ e:AXUIElement)->Int{
            guard let p=rect(e),p.midY>frame.minY+frame.height*0.48,p.midX>frame.minX+frame.width*0.36,frame.contains(CGPoint(x:p.midX,y:p.midY)) else{return 0}
            for k in ["AXDescription","AXTitle","AXHelp","AXIdentifier"] {
                if let x=attr(e,k) as? String {
                    let q=buttonKind(x.replacingOccurrences(of:"-",with:" "))
                    if q>0{return q}
                }
            };return 0
        }
        if let old=saved {let q=kind(old);if q>0{return(frame,q,changed)};saved=nil}
        let started=ProcessInfo.processInfo.systemUptime
        var todo:[AXUIElement]=[win];if let p=parent{todo.append(p)}
        var visited=0, fallback:AXUIElement?
        while let n=todo.popLast(),visited<480,ProcessInfo.processInfo.systemUptime-started<0.31 {
            visited+=1
            let role=attr(n,"AXRole") as? String ?? ""
            if role=="AXButton" {
                let q=kind(n)
                if q==2 {saved=n;break}
                if q==1 && fallback==nil {fallback=n}
                continue
            }
            if ["AXTextField","AXTextArea","AXStaticText","AXImage","AXLink","AXMenu","AXHeading","AXCode","AXRow","AXList","AXTable"].contains(role){continue}
            if let children=attr(n,"AXChildren") as? [AXUIElement] {todo.append(contentsOf:children.suffix(90))}
        }
        if saved==nil {saved=fallback}
        if let e=saved,let p=attr(e,"AXParent"),CFGetTypeID(p)==AXUIElementGetTypeID(){parent=(p as! AXUIElement)}
        return(frame,saved.map(kind) ?? 0,changed)
    }
}
final class Ghost:NSPanel {
    override var canBecomeKey:Bool {false}
    override var canBecomeMain:Bool {false}
}
final class ShadeView:NSView {
 var skip:(()->Void)?
 override var acceptsFirstResponder:Bool{false}
 override func acceptsFirstMouse(for event:NSEvent?)->Bool{true}
 override func mouseDown(with event:NSEvent){skip?()}
}
let defaults=UserDefaults.standard
let target="com.openai.codex"
let selfTest=CommandLine.arguments.contains("--test")
let overlayTest=CommandLine.arguments.contains("--verify-overlay")
let verifyLive=CommandLine.arguments.contains("--verify-live")
let verifyUntil=Date().addingTimeInterval(600)
func trace(_ message:String){
 guard verifyLive,Date()<verifyUntil else{return}
 let url=FileManager.default.urls(for:.cachesDirectory,in:.userDomainMask)[0].appendingPathComponent("studio.qingheng.lake-check.log")
 if !FileManager.default.fileExists(atPath:url.path){_=FileManager.default.createFile(atPath:url.path,contents:nil,attributes:[.posixPermissions:0o600])}
 guard let handle=try? FileHandle(forWritingTo:url) else{return}
 defer {try? handle.close()}
 _=try? handle.seekToEnd()
 try? handle.write(contentsOf:Data("\(Date().timeIntervalSince1970) \(message)\n".utf8))
}
let diagnostic=CommandLine.arguments.contains("--verify-window")
func chatBounds(_ pid:pid_t)->CGRect? {
 guard let wins=CGWindowListCopyWindowInfo([.optionOnScreenOnly,.excludeDesktopElements],kCGNullWindowID) as? [[String:Any]] else{return nil}
 for w in wins where w[kCGWindowOwnerPID as String] as? Int32==pid && w[kCGWindowLayer as String] as? Int == 0 {
   if let bounds=w[kCGWindowBounds as String] as? [String:Any],let r=CGRect(dictionaryRepresentation:bounds as CFDictionary),r.width>=480,r.height>=360{return r}
 }
 return nil
}
final class Studio:NSObject,NSApplicationDelegate,WKScriptMessageHandler,NSWindowDelegate{
 let ws=NSWorkspace.shared,reader=Reader(),queue=DispatchQueue(label:"studio.qingheng.observe",qos:.utility)
 var win:NSWindow!,panel:Ghost!,web:WKWebView!,hit:ShadeView!,status:NSStatusItem!
 var info=NSTextField(labelWithString:"载入画面…"),enable=NSButton(),preview=NSButton(),link=NSButton(),pause=NSButton(),auto=NSButton(),slider=NSSlider(),strength=NSTextField(labelWithString:"")
 var ready=false,visible=false,playing=false,enabled=false,previewing=false,paused=false,busy=false
 var launchPID:pid_t?,deadline=Date.distantPast,showID=0,reactID=0,signals=Signals(),seen:pid_t=0,tickCount=0
 var front:NSRunningApplication?{ws.frontmostApplication}
 var reduced:Bool{ws.accessibilityDisplayShouldReduceMotion}
 var authorized:Bool{AXIsProcessTrusted()}
 var lastStatus=""
 var suspendedUntil:TimeInterval?
 func applicationDidFinishLaunching(_ n:Notification){
  if diagnostic{
   let sizes=NSRunningApplication.runningApplications(withBundleIdentifier:target).compactMap{chatBounds($0.processIdentifier)}
   print("ChatGPT window sizes:",sizes.map{$0.size});exit(sizes.isEmpty ? 1:0)
  }
  defaults.register(defaults:["alpha":0.29,"auto":true])
  panel=Ghost(contentRect:NSRect(x:0,y:0,width:1000,height:620),styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
  panel.level = .floating;panel.collectionBehavior=[.canJoinAllSpaces,.fullScreenAuxiliary,.ignoresCycle]
  panel.isOpaque=false;panel.backgroundColor = .clear;panel.hasShadow=false;panel.hidesOnDeactivate=false
  panel.ignoresMouseEvents=true;panel.isReleasedWhenClosed=false
  let cfg=WKWebViewConfiguration();cfg.websiteDataStore = .nonPersistent()
  cfg.userContentController.add(self,name:"stage")
  let frame=panel.contentView!.bounds
  web=WKWebView(frame:frame,configuration:cfg);web.setValue(false,forKey:"drawsBackground")
  web.autoresizingMask=[.width,.height];web.wantsLayer=true;web.layer?.cornerRadius=16;web.layer?.masksToBounds=true
  panel.contentView!.addSubview(web)
  hit=ShadeView(frame:frame);hit.autoresizingMask=[.width,.height];hit.skip={ [weak self] in self?.skipIntro() };panel.contentView!.addSubview(hit)
  let url=Bundle.main.url(forResource:"stage",withExtension:"html")!
  web.loadFileURL(url,allowingReadAccessTo:url.deletingLastPathComponent())
  if selfTest || overlayTest{DispatchQueue.main.asyncAfter(deadline:.now()+12){exit(5)};return}
  buildControls()
  let nc=ws.notificationCenter
  nc.addObserver(self,selector:#selector(launch(_:)),name:NSWorkspace.didLaunchApplicationNotification,object:nil)
  nc.addObserver(self,selector:#selector(activated(_:)),name:NSWorkspace.didActivateApplicationNotification,object:nil)
  nc.addObserver(self,selector:#selector(terminated(_:)),name:NSWorkspace.didTerminateApplicationNotification,object:nil)
  Timer.scheduledTimer(withTimeInterval:0.17,repeats:true){[weak self] _ in self?.refresh()}
  if !verifyLive{showSettings()}
 }
 func applicationShouldHandleReopen(_ s:NSApplication,hasVisibleWindows f:Bool)->Bool{showSettings();return true}
 func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool{false}
 func button(_ title:String,_ action:Selector,_ x:Int,_ y:Int,_ w:Int)->NSButton{
  let b=NSButton(title:title,target:self,action:action);b.bezelStyle = .rounded;b.frame=NSRect(x:x,y:y,width:w,height:34);win.contentView!.addSubview(b);return b
 }
 func label(_ title:String,_ x:Int,_ y:Int,_ size:CGFloat,_ width:Int=460)->NSTextField{
  let v=NSTextField(labelWithString:title);v.frame=NSRect(x:x,y:y,width:width,height:Int(size)+10);v.font = .systemFont(ofSize:size);win.contentView!.addSubview(v);return v
 }
 func buildControls(){
  win=NSWindow(contentRect:NSRect(x:0,y:0,width:540,height:465),styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
  win.isReleasedWhenClosed=false;win.title="青珩  ·  湖月";win.center();win.appearance=NSAppearance(named:.darkAqua)
  win.backgroundColor=NSColor(srgbRed:0.048,green:0.107,blue:0.106,alpha:1)
  let banner=NSView(frame:NSRect(x:0,y:305,width:540,height:160));banner.wantsLayer=true
  banner.layer!.contents=NSImage(contentsOf:Bundle.main.url(forResource:"blink",withExtension:"png",subdirectory:"web")!)
  banner.layer!.contentsGravity = .resizeAspectFill;banner.layer!.masksToBounds=true;win.contentView!.addSubview(banner)
  let t=label("青 珩",28,369,36);t.font=NSFont(name:"Songti SC",size:36);t.textColor=NSColor(red:1,green:0.9,blue:0.72,alpha:1)
  label("湖 月    /    Q I N G H E N G",30,347,11).textColor=t.textColor
  info=label("正在准备动态画面…",26,267,13,495)
  enable=button("启用并打开 ChatGPT",#selector(start),20,217,202)
  preview=button("预览开场",#selector(previewFilm),226,217,126)
  pause=button("暂停动态",#selector(togglePause),358,217,154)
  auto=NSButton(checkboxWithTitle:"用原版 ChatGPT 图标冷启动时播放开场",target:self,action:#selector(toggleIntro))
  auto.frame=NSRect(x:25,y:184,width:475,height:24);auto.state=defaults.bool(forKey:"auto") ? .on:.off
  win.contentView!.addSubview(auto)
  _=label("画面浓度",26,142,13,80)
  slider=NSSlider(value:defaults.double(forKey:"alpha"),minValue:0.09,maxValue:0.50,target:self,action:#selector(change))
  slider.frame=NSRect(x:110,y:143,width:337,height:24);win.contentView!.addSubview(slider)
  strength=label("",461,143,13,60);change()
  link=button("开启表情联动…",#selector(authorize),20,92,186)
  _=button("一键还原",#selector(stop),213,92,145)
  _=button("退出青珩",#selector(quit),367,92,145)
  label("开场时点画面可跳过。日常画层不接收点击、输入或滚动。",26,54,12,500).textColor = .secondaryLabelColor
  label("关闭面板后仍会运行。点程序坞中的青珩可重新打开面板。",26,30,12,500).textColor = .secondaryLabelColor
  status=NSStatusBar.system.statusItem(withLength:NSStatusItem.variableLength);status.button?.title="湖月"
  let m=NSMenu()
  for (title,action) in [("打开青珩面板",#selector(showSettings)),("一键还原",#selector(stop)),("退出青珩",#selector(quit))] {m.addItem(withTitle:title,action:action,keyEquivalent:"").target=self}
  status.menu=m
 }
 @objc func showSettings(){if win==nil{return};if previewing{hide()};win.makeKeyAndOrderFront(nil);NSApp.activate(ignoringOtherApps:true)}
 @objc func toggleIntro(){defaults.set(auto.state == .on,forKey:"auto")}
 @objc func change(){defaults.set(slider.doubleValue,forKey:"alpha");strength.stringValue="\(Int((slider.doubleValue*100).rounded()))%";if visible{js("show")}}
 @objc func authorize(){
  if authorized{defaults.set(!defaults.bool(forKey:"react"),forKey:"react");signals=Signals();signal(.idle);refresh();return}
  defaults.set(true,forKey:"react")
  let key=kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
  _ = AXIsProcessTrustedWithOptions([key:true] as CFDictionary)
 }
 @objc func togglePause(){paused.toggle();pause.title=paused ? "恢复动态":"暂停动态";if playing{skipIntro()};if visible{js("show")}}
 @objc func quit(){stop();NSApp.terminate(nil)}
 @objc func stop(){enabled=false;launchPID=nil;hide();refresh()}
 func oldApps()->[NSRunningApplication]{
  ["studio.qingheng.companion","studio.qingheng.watch"].flatMap{ NSRunningApplication.runningApplications(withBundleIdentifier:$0) }.filter{ $0.bundleURL?.lastPathComponent=="青珩伴随.app" || $0.bundleURL?.lastPathComponent=="原图标开场.app" }
 }
 @objc func start(){
  guard ready,let url=ws.urlForApplication(withBundleIdentifier:target) else {info.stringValue="正在加载，或未找到 ChatGPT";return}
  let old=oldApps()
  if !old.isEmpty{
   let a=NSAlert();a.messageText="避免同时播放两套动画";a.informativeText="检测到旧版青珩组件正在运行。是否退出旧版并启用湖月？原文件会保留。"
   a.addButton(withTitle:"退出旧版并启用");a.addButton(withTitle:"取消")
   guard a.runModal() == .alertFirstButtonReturn else{return}
   for app in old{_=app.terminate()}
  }
  enabled=true;win.orderOut(nil)
  let running=NSRunningApplication.runningApplications(withBundleIdentifier:target)
  let cold=running.isEmpty
  if let current=running.first{seen=current.processIdentifier}
  let config=NSWorkspace.OpenConfiguration();config.activates=true
  ws.openApplication(at:url,configuration:config){[weak self] a,err in
   DispatchQueue.main.async{
    guard let self=self else{return}
    if let e=err{self.stop();self.showSettings();NSApp.presentError(e);return}
    if cold,let a=a,self.seen != a.processIdentifier{self.mark(a)}
    self.refresh()
   }
  }
 }
 @objc func previewFilm(){
  guard ready,let screen=win.screen ?? NSScreen.main else{return}
  hide();previewing=true
  let b=screen.visibleFrame,w=min(b.width*0.90,b.height*1.53)
  panel.setFrame(NSRect(x:b.midX-w*0.5,y:b.midY-w*9/32,width:w,height:w*9/16),display:true)
  show(true)
 }
 func mark(_ a:NSRunningApplication){trace("launch pid=\(a.processIdentifier)");launchPID=a.processIdentifier;deadline=Date().addingTimeInterval(18)}
 @objc func launch(_ n:Notification){
  if enabled,let a=n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,a.bundleIdentifier==target,a.processIdentifier != seen{mark(a);refresh()}
 }
 @objc func activated(_ n:Notification){
  if previewing && front?.processIdentifier != getpid(){hide()}
  refresh()
 }
 @objc func terminated(_ n:Notification){
  if let a=n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,a.bundleIdentifier==target,a.processIdentifier==seen{hide();seen=0;launchPID=nil}
 }
 func userContentController(_ u:WKUserContentController,didReceive m:WKScriptMessage){
  guard m.name=="stage",m.body as? String=="ready" else{return}
  ready=true
  if verifyLive {
   trace("ready ax=\(authorized) linked=\(defaults.bool(forKey:"react")) intro=\(auto.state == .on) reduced=\(reduced)")
   start()
   return
  }
  if overlayTest {
   guard let app=front,app.bundleIdentifier==target,let r=chatBounds(app.processIdentifier),let scr=NSScreen.screens.first else{print("No active ChatGPT window");exit(4)}
   slider=NSSlider(value:0.25,minValue:0.09,maxValue:0.5,target:nil,action:nil)
   let actual=CGRect(x:r.minX,y:scr.frame.maxY-r.maxY,width:r.width,height:r.height).integral
   panel.setFrame(actual,display:true);show(false)
   DispatchQueue.main.asyncAfter(deadline:.now()+1.4){
    self.web.evaluateJavaScript("lake.time>0 && lake.running && lake.native && lake.j.a.complete"){v,error in
     let ok=(v as? Bool)==true && self.panel.ignoresMouseEvents && self.panel.isVisible && self.panel.frame.equalTo(actual) && !self.panel.isKeyWindow && self.front?.processIdentifier==app.processIdentifier
     print("Verified real window:",ok,"size",self.panel.frame.size,"renderer",v as Any,"clicks",self.panel.ignoresMouseEvents,"focus",!self.panel.isKeyWindow)
     self.hide();exit(ok ? 0:6)
    }
   }
   return
  }
  if selfTest{
   web.evaluateJavaScript("command('intro',0.29,false);lake.render(lake.start+5);command('skip',0.29,false);lake.render(lake.j.clock());lake.j.a.naturalWidth === 1672 && lake.j.b.naturalWidth === 1671 && lake.native && lake.j.c.globalCompositeOperation === 'source-over'"){v,e in
    let ok=(v as? Bool)==true
    print("Native stage",ok,"pass-through",self.panel.ignoresMouseEvents,"error",e as Any)
    guard ok && self.panel.ignoresMouseEvents else{exit(1)}
    self.web.takeSnapshot(with:nil){image,error in
     guard let data=image?.tiffRepresentation,let bmp=NSBitmapImageRep(data:data) else{print(error as Any);exit(2)}
     let alpha=bmp.colorAt(x:bmp.pixelsWide/2,y:bmp.pixelsHigh/2)?.alphaComponent ?? 0
     print("snapshot alpha",alpha)
     exit(alpha>0 && alpha<0.35 ? 0:3)
    }
   }
  }else{refresh()}
 }
 func js(_ name:String){
  guard ready else{return}
  web.evaluateJavaScript("command('\(name)',\(slider.doubleValue),\(paused || reduced))",completionHandler:nil)
  guard verifyLive,Date()<verifyUntil else{return}
  trace("cue=\(name) pid=\(seen) passthrough=\(panel.ignoresMouseEvents)")
  guard name != "hide" else{return}
  let token=showID
  let delays:[Double]=name=="intro" ? [1,6,10.8] : [name=="sent" ? 0.36 : 0.74]
  for delay in delays {
   DispatchQueue.main.asyncAfter(deadline:.now()+delay){[weak self] in
    guard let self=self,self.showID==token,self.visible,self.panel.isVisible else{return}
    let pid=self.seen
    let fit=chatBounds(pid).map{self.panel.frame.size==$0.size} ?? false
    let focus=self.front?.processIdentifier==pid && !self.panel.isKeyWindow
    let crop=WKSnapshotConfiguration()
    crop.rect=CGRect(x:self.web.bounds.midX-2,y:self.web.bounds.midY-2,width:4,height:4)
    self.web.takeSnapshot(with:crop){image,_ in
     if let data=image?.tiffRepresentation,let bmp=NSBitmapImageRep(data:data),let color=bmp.colorAt(x:bmp.pixelsWide/2,y:bmp.pixelsHigh/2){trace("stageAlpha=\(color.alphaComponent)")}
    }
    self.web.evaluateJavaScript("""
    (()=>{let j=lake.j,t=lake.time,c=j.c.canvas;
      return JSON.stringify({mode:j.mode,live:lake.running&&!document.hidden,frame:+t.toFixed(2),opening:t-lake.start<12,...j.probe})
    })()
    """){result,_ in
     trace("sample pid=\(pid) fit=\(fit) focus=\(focus) \(result as? String ?? "unavailable")")
    }
   }
  }
 }
 func signal(_ phase:Phase){
  reactID+=1;let token=reactID;js(phase.rawValue)
  if phase == .sent || phase == .done{
   DispatchQueue.main.asyncAfter(deadline:.now()+(phase == .sent ? 0.48:3.15)){[weak self] in
    guard let self=self,self.reactID==token,self.visible else{return}
    self.js(phase == .sent ? "think":"idle")
   }
  }
 }
 // Keep the intro clock across a brief window replacement. Never cover other apps.
 func loseWindow(){
  guard visible else{return}
  guard playing,!previewing else{hide();return}
  let now=ProcessInfo.processInfo.systemUptime
  if let until=suspendedUntil {
   if now>=until{hide()}
  }else{
   suspendedUntil=now+0.85
   panel.orderOut(nil)
   trace("intro suspended")
  }
 }
 func hide(){
  suspendedUntil=nil
  if visible{panel.orderOut(nil);js("hide")}
  showID+=1;reactID+=1;visible=false;playing=false;previewing=false;panel.ignoresMouseEvents=true;signals=Signals()
 }
 func show(_ intro:Bool){
  if visible{return};showID+=1;let token=showID;visible=true
  playing=intro && !reduced && !paused
  panel.ignoresMouseEvents = !playing;panel.alphaValue=0
  js("idle");js(playing ? "intro":"skip")
  panel.orderFrontRegardless()
  NSAnimationContext.runAnimationGroup{ctx in ctx.duration=0.18;panel.animator().alphaValue=1}
  if playing || previewing{
   DispatchQueue.main.asyncAfter(deadline:.now()+(playing ? 12.05:2.0)){[weak self] in if self?.showID==token{self?.skipIntro()} }
  }
 }
 func skipIntro(){playing=false;panel.ignoresMouseEvents=true;if previewing{hide();return};js("skip")}
 @objc func refresh(){
  if !ready || selfTest{return}
  let linked=defaults.bool(forKey:"react") && authorized
  if linked && link.title != "关闭表情联动"{trace("linked=true")}
  link.title=linked ? "关闭表情联动":"开启表情联动…"
  enable.title=enabled ? "回到 ChatGPT":"启用并打开 ChatGPT"
  info.stringValue = !enabled ? "准备就绪 · 不需要 ReTheme" : (reduced ? "系统已开启减少动态效果" : (linked ? "已启用 · "+lastStatus:(defaults.bool(forKey:"react") ? "已启用 · 表情联动等待辅助功能授权":"已启用 · 常驻动效，表情联动可选")))
  if previewing{return}
  guard enabled,let a=front,a.bundleIdentifier==target,let screen=NSScreen.screens.first else{loseWindow();return}
  let pid=a.processIdentifier
  guard let r=chatBounds(pid) else{loseWindow();return}
  let box=CGRect(x:r.minX,y:screen.frame.maxY-r.maxY,width:r.width,height:r.height).integral
  if !panel.frame.equalTo(box){panel.setFrame(box,display:true)}
  if suspendedUntil != nil {
   if seen==pid && playing{
    suspendedUntil=nil;panel.orderFrontRegardless();trace("intro resumed")
   }else{hide()}
  }
  let recent = pid != seen && (a.launchDate.map{ Date().timeIntervalSince($0)<18 } ?? false)
  let intro=((launchPID==pid && Date()<deadline) || recent) && auto.state == .on
  if launchPID==pid{launchPID=nil};seen=pid;show(intro)
  tickCount+=1
  guard !playing,linked,!paused,!reduced,!busy,tickCount%3==0 else{return}
  busy=true;let token=showID
  queue.async{[weak self] in
   guard let self=self else{return}
   let (_,key,changed)=self.reader.inspect(pid)
   DispatchQueue.main.async{
    self.busy=false
    guard token==self.showID,self.visible,self.front?.processIdentifier==pid,defaults.bool(forKey:"react") else{return}
    if changed{self.signals=Signals();self.signal(.idle)}
    if let p=self.signals.update(key){self.signal(p)}
    let previous=self.lastStatus
    self.lastStatus=key==0 ? "等待识别按钮":(key==2 ? "生成中":"联动就绪")
    if previous != self.lastStatus{trace("button=\(key)")}
   }
  }
 }
}
if CommandLine.arguments.contains("--self-test"){
 var s=Signals()
 for (x,y) in [(1,"-"),(2,"sent"),(2,"-"),(0,"-"),(1,"-"),(1,"done"),(1,"-")] {precondition((s.update(x)?.rawValue ?? "-")==y)}
 precondition(buttonKind("停止生成")==2 && buttonKind("Send message")==1);precondition(["开启语音聊天","开始新的语音聊天","Start new voice chat","Start voice chat"].allSatisfy{buttonKind($0)==1});print("state transitions passed");exit(0)
}
let app=NSApplication.shared
let delegate=Studio()
app.delegate=delegate
app.setActivationPolicy(selfTest || diagnostic || overlayTest ? .accessory : .regular)
app.run()
