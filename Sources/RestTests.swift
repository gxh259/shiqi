import Cocoa
extension Delegate {
 func runRestSelfTest(){
  var finished=0;let c=RestOverlayController{finished+=1}
  let frames=[NSRect(x:0,y:0,width:1280,height:800),NSRect(x:-1024,y:0,width:1024,height:768)]
  func labels(_ w:NSWindow)->[String] {
   let stack=w.contentView!.subviews.compactMap{$0 as? NSStackView}.first!
   return stack.arrangedSubviews.compactMap{($0 as? NSTextField)?.stringValue}
  }
  let sample="明月松间照，清泉石上流。"
  c.start(seconds:60,image:lastImage,present:false,frames:frames)
  precondition(c.windows.count==2);precondition(c.windows.map{$0.frame}==frames);precondition(c.windows.allSatisfy{$0.level.rawValue==Int(CGWindowLevelForKey(.screenSaverWindow))})
  for window in c.windows {
   let text=labels(window)
   precondition(text.contains(where:{$0.contains("6 米") && $0.contains("20 秒")}))
   precondition(text.contains(where:{$0.contains("眨几下眼睛")}))
   precondition(text.count==5 && !text.contains(sample))
  }
  precondition(c.countdownLabels.count==2 && c.countdownLabels.allSatisfy{$0.stringValue=="01:00"});c.tick(now:c.countdown!.deadline.addingTimeInterval(-12.5));precondition(c.countdownLabels.allSatisfy{$0.stringValue=="00:13"})
  c.finish();c.finish();precondition(finished==1 && c.windows.isEmpty && c.timer==nil)
  c.start(seconds:60,image:nil,present:false,frames:frames);c.tick(now:c.countdown!.deadline.addingTimeInterval(1));precondition(finished==2 && !c.isActive)
  c.startScreensaver(image:nil,poem:sample,present:false,frames:frames);precondition(c.isActive && c.mode == .screensaver && c.countdown==nil && c.timer==nil && c.windows.count==2 && c.countdownLabels.isEmpty)
  precondition(c.windows.allSatisfy{labels($0).contains(sample) && !labels($0).contains(where:{$0.contains("眨几下眼睛")})})
  c.finish();precondition(finished==3)
  c.start(seconds:1,image:nil,present:false,frames:frames)
  precondition(c.windows.allSatisfy{!labels($0).contains(sample) && labels($0).contains(where:{$0.contains("眨几下眼睛")})})
  DispatchQueue.main.asyncAfter(deadline:.now()+1.6){
   precondition(finished==4 && !c.isActive && c.windows.isEmpty)
   let preview=RestOverlayController{};preview.start(seconds:300,image:self.lastImage,present:false,frames:[NSScreen.main!.frame]);let view=preview.windows[0].contentView!;view.layoutSubtreeIfNeeded()
   if let bitmap=view.bitmapImageRepForCachingDisplay(in:view.bounds){view.cacheDisplay(in:view.bounds,to:bitmap);if let png=bitmap.representation(using:.png,properties:[:]){try? png.write(to:URL(fileURLWithPath:FileManager.default.currentDirectoryPath+"/outputs/休息屏保预览.png"))}}
   preview.finish()
   print("{\"success\":true,\"checks\":[\"rest shows both eye break prompts without poetry\",\"manual saver keeps poetry only\",\"two-screen frame coverage\",\"screen saver window level\",\"synchronized countdown\",\"early exit and timer cleanup\",\"deadline exit\",\"real timer automatic exit\"]}");fflush(stdout);NSApp.terminate(nil)
  }
 }
}
