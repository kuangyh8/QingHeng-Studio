import AppKit
let set=URL(fileURLWithPath:CommandLine.arguments[1])
for d in [16,32,128,256,512] {
 for k in 1...2{
  let n=d*k
  let b=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:n,pixelsHigh:n,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:b)
  let c=NSGraphicsContext.current!.cgContext
  c.scaleBy(x:CGFloat(n)/1024,y:CGFloat(n)/1024)
  let tile=NSBezierPath(roundedRect:CGRect(x:76,y:76,width:872,height:872),xRadius:198,yRadius:198)
  let gold=NSColor(srgbRed:0.95,green:0.84,blue:0.61,alpha:1)
  NSGradient(starting:NSColor(srgbRed:0.13,green:0.34,blue:0.31,alpha:1),ending:NSColor(srgbRed:0.012,green:0.074,blue:0.088,alpha:1))!.draw(in:tile,angle:-65)
  gold.withAlphaComponent(0.5).setStroke();tile.lineWidth=6;tile.stroke()
  gold.setFill();gold.setStroke()
  let moon=NSBezierPath()
  moon.move(to:NSPoint(x:632,y:793));moon.curve(to:NSPoint(x:239,y:537),controlPoint1:NSPoint(x:431,y:883),controlPoint2:NSPoint(x:233,y:727))
  moon.curve(to:NSPoint(x:811,y:479),controlPoint1:NSPoint(x:247,y:158),controlPoint2:NSPoint(x:772,y:154))
  moon.curve(to:NSPoint(x:632,y:793),controlPoint1:NSPoint(x:502,y:321),controlPoint2:NSPoint(x:346,y:695));moon.fill()
  let jewel=NSBezierPath();jewel.move(to:NSPoint(x:706,y:790))
  jewel.curve(to:NSPoint(x:826,y:657),controlPoint1:NSPoint(x:722,y:705),controlPoint2:NSPoint(x:750,y:676))
  jewel.curve(to:NSPoint(x:706,y:521),controlPoint1:NSPoint(x:744,y:642),controlPoint2:NSPoint(x:720,y:607))
  jewel.curve(to:NSPoint(x:586,y:657),controlPoint1:NSPoint(x:690,y:607),controlPoint2:NSPoint(x:665,y:640))
  jewel.curve(to:NSPoint(x:706,y:790),controlPoint1:NSPoint(x:661,y:675),controlPoint2:NSPoint(x:696,y:705));jewel.fill()
  if d>=32{for i in 0...2{
    let y=213-i*34,w=140-i*38
    NSBezierPath(ovalIn:CGRect(x:512-w+i*10,y:y,width:2*w,height:12)).fill()
  }}
  NSGraphicsContext.restoreGraphicsState()
  let name="icon_\(d)x\(d)"+(k==2 ? "@2x":"")+".png"
  try! b.representation(using:.png,properties:[:])!.write(to:set.appendingPathComponent(name))
 }
}
