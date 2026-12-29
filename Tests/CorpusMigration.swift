import Foundation
import JavaScriptCore
let html=try String(contentsOfFile:CommandLine.arguments[1],encoding:.utf8)
let start=html.range(of:"function migratePublicCorpus(){")!.lowerBound
let end=html.range(of:"migratePublicCorpus();let poems=")!.lowerBound
let fn=String(html[start..<end]);let context=JSContext()!
let old="{p:0,favorites:[0,1,2],history:[{p:2}],custom:[]}"
context.evaluateScript("let state=\(old);let window={SHIQI_PUBLIC_CORPUS:true};\(fn)migratePublicCorpus();")
let data=context.evaluateScript("JSON.stringify(state)")!.toString()!.data(using:.utf8)!
let state=try JSONSerialization.jsonObject(with:data) as! [String:Any]
assert(state["p"] as? Int==119);assert(state["custom"] as? [[String:Any]] != nil)
assert(context.evaluateScript("state.favorites[0]===119&&state.favorites[1]===252&&state.favorites[2]==='legacy-sample-2'&&state.custom.length===1&&state.history[0].p==='legacy-sample-2'")!.toBool())
assert(context.evaluateScript("migratePublicCorpus();state.custom.length===1&&state.p===119")!.toBool())
assert(context.evaluateScript("state=\(old);window.SHIQI_PUBLIC_CORPUS=false;migratePublicCorpus();state.p===0&&state.custom.length===0")!.toBool())
print("migration tests passed")

let wallStart = html.range(of: "function reconcileWallpapers(){")!.lowerBound
let wallEnd = html.range(of: "reconcileWallpapers();")!.lowerBound
let reconcile = String(html[wallStart..<wallEnd])
let wallTest = JSContext()!
wallTest.evaluateScript("""
let window={SHIQI_WALLPAPER_MIGRATION:{replacement:"true",2:"a.jpeg",5:"c.jpeg"}};
let state={w:1,walls:[2,4,5],history:[{w:2,p:8},{w:1,p:9}]};
let WALLPAPERS=["c.jpeg","a.jpeg"];
\(reconcile)
reconcileWallpapers();
""")
precondition(wallTest.evaluateScript("state.w===0 && state.walls.join(',')==='1,0' && state.history[0].w===1 && state.history[1].w===null && state.history[1].p===9").toBool())
wallTest.evaluateScript("WALLPAPERS=['a.jpeg','c.jpeg'];reconcileWallpapers();reconcileWallpapers()")
precondition(wallTest.evaluateScript("state.w===1 && state.walls.join(',')==='0,1' && state.history[0].w===0 && state.history[1].w===null").toBool())
wallTest.evaluateScript("state={w:1,walls:[1],history:[]};window.SHIQI_WALLPAPER_MIGRATION={};reconcileWallpapers()")
precondition(wallTest.evaluateScript("state.w===1 && state.walls[0]===1").toBool())
print("wallpaper migration tests passed")
