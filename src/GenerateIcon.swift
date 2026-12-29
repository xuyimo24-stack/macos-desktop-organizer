import AppKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let out = CommandLine.arguments[1]
let size = 1024
let cs = CGColorSpace(name:CGColorSpace.sRGB)!
let ctx = CGContext(data:nil,width:size,height:size,bitsPerComponent:8,bytesPerRow:size*4,space:cs,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.translateBy(x:0,y:CGFloat(size));ctx.scaleBy(x:1,y:-1)
func color(_ rgb:UInt32,_ a:CGFloat=1)->CGColor { CGColor(srgbRed:CGFloat((rgb>>16)&255)/255,green:CGFloat((rgb>>8)&255)/255,blue:CGFloat(rgb&255)/255,alpha:a) }
func round(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ r:CGFloat)->CGPath { CGPath(roundedRect:CGRect(x:x,y:y,width:w,height:h),cornerWidth:r,cornerHeight:r,transform:nil) }
func fill(_ p:CGPath,_ c:CGColor){ctx.addPath(p);ctx.setFillColor(c);ctx.fillPath()}
func stroke(_ p:CGPath,_ c:CGColor,_ w:CGFloat){ctx.addPath(p);ctx.setStrokeColor(c);ctx.setLineWidth(w);ctx.strokePath()}
func grad(_ p:CGPath,_ colors:[CGColor],_ stops:[CGFloat],_ x1:CGFloat,_ y1:CGFloat,_ x2:CGFloat,_ y2:CGFloat){
    ctx.saveGState();ctx.addPath(p);ctx.clip()
    let g=CGGradient(colorsSpace:cs,colors:colors as CFArray,locations:stops)!
    ctx.drawLinearGradient(g,start:CGPoint(x:x1,y:y1),end:CGPoint(x:x2,y:y2),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
    ctx.restoreGState()
}
func shadow(_ p:CGPath,_ c:CGColor,_ dy:CGFloat,_ blur:CGFloat){
    ctx.saveGState();ctx.setShadow(offset:CGSize(width:0,height:dy),blur:blur,color:c);fill(p,color(0x48678C,0.88));ctx.restoreGState()
}
func highlight(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ r:CGFloat){
    grad(round(x,y,w,h,r),[color(0xFFFFFF,0.8),color(0xFFFFFF,0.02)],[0,1],x,y,x,y+h)
}

// A continuous-radius glass tile, with an icy-blue top and a darker lower edge.
let base=round(93,91,838,838,188)
shadow(base,color(0x24446A,0.22),13,34)
grad(base,[color(0xFDFEFF),color(0xE6F2FC),color(0xB8D7F6),color(0xA4C7EF)],[0,0.35,0.78,1],155,93,855,926)
stroke(base,color(0x91B5D8,0.65),2)
let rim=round(98,96,828,828,184)
gradStroke(rim)
func gradStroke(_ p:CGPath){
    ctx.saveGState();ctx.addPath(p);ctx.setLineWidth(9);ctx.replacePathWithStrokedPath();ctx.clip()
    let g=CGGradient(colorsSpace:cs,colors:[color(0xFFFFFF,0.95),color(0xFFFFFF,0.13),color(0xDDE9FF,0.65)] as CFArray,locations:[0,0.65,1])!
    ctx.drawLinearGradient(g,start:CGPoint(x:512,y:94),end:CGPoint(x:512,y:930),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation]);ctx.restoreGState()
}
// Low, cool inset shadow on a soft glass desktop.
let desk=round(190,231,644,567,115)
shadow(desk,color(0x315A85,0.16),8,28)
grad(desk,[color(0xF4FAFF,0.88),color(0xD4E9FA,0.92),color(0xC2DCF3,0.96)],[0,0.38,1],240,236,800,795)
stroke(desk,color(0xFFFFFF,0.88),3.5)
stroke(round(195,236,634,557,111),color(0xA3C5E6,0.35),1.5)

// Left: recognisable folder, with its folded tab and dimensional cyan glass front.
let folderBack=CGMutablePath()
folderBack.move(to:CGPoint(x:263,y:395))
folderBack.addQuadCurve(to:CGPoint(x:286,y:372),control:CGPoint(x:263,y:372))
folderBack.addLine(to:CGPoint(x:369,y:372))
folderBack.addQuadCurve(to:CGPoint(x:394,y:389),control:CGPoint(x:385,y:372))
folderBack.addLine(to:CGPoint(x:412,y:411))
folderBack.addLine(to:CGPoint(x:518,y:411))
folderBack.addQuadCurve(to:CGPoint(x:542,y:435),control:CGPoint(x:542,y:411))
folderBack.addLine(to:CGPoint(x:542,y:614))
folderBack.addQuadCurve(to:CGPoint(x:515,y:641),control:CGPoint(x:542,y:641))
folderBack.addLine(to:CGPoint(x:289,y:641))
folderBack.addQuadCurve(to:CGPoint(x:263,y:614),control:CGPoint(x:263,y:641));folderBack.closeSubpath()
shadow(folderBack,color(0x164C8A,0.28),11,19)
grad(folderBack,[color(0xB8E8FF),color(0x50B7F8),color(0x2184E4)],[0,0.4,1],270,374,270,640)
stroke(folderBack,color(0xFFFFFF,0.66),2.5)
let folderFront=round(252,444,301,205,38)
shadow(folderFront,color(0x2164A6,0.21),10,15)
grad(folderFront,[color(0xA7DBFF),color(0x6BC9FD),color(0x2D96EB),color(0x2787E2)],[0,0.22,0.66,1],300,445,475,648)
stroke(folderFront,color(0xDDF5FF,0.78),3.3)
highlight(261,450,283,25,12)

// Right: a neat two-row stack of document tiles.
func doc(_ y:CGFloat){
    let p=CGMutablePath()
    p.move(to:CGPoint(x:608,y:y+25));p.addQuadCurve(to:CGPoint(x:632,y:y),control:CGPoint(x:608,y:y))
    p.addLine(to:CGPoint(x:715,y:y));p.addLine(to:CGPoint(x:768,y:y+54));p.addLine(to:CGPoint(x:768,y:y+143))
    p.addQuadCurve(to:CGPoint(x:744,y:y+167),control:CGPoint(x:768,y:y+167));p.addLine(to:CGPoint(x:632,y:y+167))
    p.addQuadCurve(to:CGPoint(x:608,y:y+143),control:CGPoint(x:608,y:y+167));p.closeSubpath()
    shadow(p,color(0x3169A1,0.29),8,13)
    grad(p,[color(0xFFFFFF),color(0xF2F9FF),color(0xD7EAFB)],[0,0.38,1],620,y,755,y+170)
    stroke(p,color(0xFFFFFF,0.85),2)
    let fold=CGMutablePath();fold.move(to:CGPoint(x:715,y:y));fold.addLine(to:CGPoint(x:768,y:y+54))
    fold.addLine(to:CGPoint(x:732,y:y+54));fold.addQuadCurve(to:CGPoint(x:715,y:y+37),control:CGPoint(x:715,y:y+54));fold.closeSubpath()
    grad(fold,[color(0xD3E8FD),color(0x9BC4ED)],[0,1],715,y,763,y+57);stroke(fold,color(0xFFFFFF,0.65),1.5)
    // Two restrained blue embossed rules for the file glyph.
    grad(round(633,y+82,104,13,6.5),[color(0x7CA9D8),color(0xB1D1F0)],[0,1],635,y+82,635,y+96)
    grad(round(633,y+110,77,13,6.5),[color(0xA3C7E9),color(0xC4DEF5)],[0,1],635,y+110,635,y+124)
}
doc(316);doc(521)

let image=ctx.makeImage()!
let url=URL(fileURLWithPath:out) as CFURL
let dest=CGImageDestinationCreateWithURL(url,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(dest,image,nil);CGImageDestinationFinalize(dest)
