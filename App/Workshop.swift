import SwiftUI

extension Color {
    static let paper = Color(red: 0.995, green: 0.965, blue: 0.88)
    static let pine = Color(red: 0.075, green: 0.235, blue: 0.195)
    static let holly = Color(red: 0.69, green: 0.17, blue: 0.13)
}

/// Paper-cut scenery. Only the bell, characters and music notes move.
struct Workshop: View {
    let scene: SceneArt
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1/15, paused: reduceMotion || scene == .phone)) { timeline in
            Canvas { context, size in
                let scale = min(size.width/360, size.height/224)
                var c = context
                c.translateBy(x: (size.width-360*scale)/2, y: (size.height-224*scale)/2)
                c.scaleBy(x: scale, y: scale)
                let gold = Color(red: 0.98, green: 0.75, blue: 0.35)
                let jade = Color(red: 0.32, green: 0.58, blue: 0.47)
                let pale = Color(red: 0.79, green: 0.87, blue: 0.74)
                let night = Color.pine
                func oval(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ fill: Color) {
                    c.fill(Path(ellipseIn: CGRect(x:x,y:y,width:w,height:h)), with:.color(fill))
                }
                func poly(_ points: [(Double,Double)], _ fill: Color) {
                    var p = Path()
                    for (i, point) in points.enumerated() {
                        let xy = CGPoint(x:point.0,y:point.1)
                        if i == 0 { p.move(to:xy) } else { p.addLine(to:xy) }
                    }
                    p.closeSubpath()
                    c.fill(p,with:.color(fill))
                }
                func stroke(_ points: [(Double,Double)], _ fill: Color, _ width: Double) {
                    var p = Path()
                    for (i,point) in points.enumerated() {
                        let xy = CGPoint(x:point.0,y:point.1)
                        if i == 0 { p.move(to:xy) } else { p.addLine(to:xy) }
                    }
                    c.stroke(p,with:.color(fill),style:StrokeStyle(lineWidth:width,lineCap:.round,lineJoin:.round))
                }
                func star(_ x: Double, _ y: Double, _ r: Double) {
                    poly([(x,y-r),(x+r*0.24,y-r*0.22),(x+r,y),(x+r*0.24,y+r*0.22),(x,y+r),(x-r*0.24,y+r*0.22),(x-r,y),(x-r*0.24,y-r*0.22)],gold)
                }
                // The stage has a scalloped roof and a snowy shelf.
                c.fill(Path(roundedRect:CGRect(x:0,y:0,width:360,height:224),cornerRadius:23),with:.color(night))
                oval(277,25,25,25,gold)
                oval(271,21,24,24,night)
                for i in 0..<21 {
                    let x = Double(12+(i*79)%334), y = Double(15+(i*41)%137)
                    if i%5 == 0 { star(x,y,4) } else { oval(x,y,2,2,.paper.opacity(0.8)) }
                }
                func tree(_ x: Double, _ y: Double, _ s: Double, _ fill: Color) {
                    for j in 0..<3 {
                        let h = Double(j)*10*s, w = Double(10+j*4)*s
                        poly([(x,y+h),(x-w,y+h+23*s),(x+w,y+h+23*s)],fill)
                    }
                }
                for (x,y,s) in [(31.0,104.0,1.45),(334,111,1.3),(66,135,0.86),(299,142,0.72)] {
                    tree(x,y,s,jade)
                }
                poly([(0,182),(42,174),(80,179),(133,173),(192,182),(260,174),(319,178),(360,172),(360,204),(0,204)],pale)
                c.fill(Path(roundedRect:CGRect(x:0,y:186,width:360,height:38),cornerRadius:18),with:.color(pale))
                oval(108,183,144,11,night.opacity(0.21))

                let t = timeline.date.timeIntervalSinceReferenceDate
                let lift = reduceMotion ? 0.0 : sin(t * (scene == .music ? 4.2 : 1.8)) * 2.3
                c.translateBy(x:0,y:lift)
                switch scene {
                case .phone:
                    // A cherry-red rotary desk phone with a cream dial.
                    poly([(134,113),(224,113),(239,166),(227,181),(122,181),(116,169)],.holly)
                    stroke([(125,171),(230,171)],night.opacity(0.58),5)
                    oval(155,120,48,44,.paper)
                    oval(167,131,24,22,gold)
                    for i in 0..<9 {
                        let a = Double(i)*0.56 + 0.55
                        oval(177+cos(a)*18,139+sin(a)*16,5.5,5.5,night)
                    }
                    stroke([(122,107),(130,92),(150,85),(186,83),(212,86),(231,96),(237,106)],.holly,17)
                    oval(111,97,36,19,.holly)
                    oval(215,98,35,19,.holly)
                    stroke([(119,108),(135,110)],gold,2)
                    stroke([(224,109),(241,108)],gold,2)
                    stroke([(142,66),(136,56)],gold,3)
                    stroke([(162,59),(161,46)],gold,3)
                    stroke([(207,64),(214,54)],gold,3)
                case .elf, .music, .santa:
                    let santa = scene == .santa
                    let coat: Color = santa ? .holly : jade
                    let skin = Color(red:0.95,green:0.73,blue:0.54)
                    poly([(131,185),(141,150),(159,139),(203,139),(221,151),(230,185)],coat)
                    oval(139,72,82,92,skin)
                    if !santa {
                        poly([(144,100),(122,88),(136,119),(147,117)],skin)
                        poly([(216,100),(238,88),(225,118),(215,119)],skin)
                        poly([(145,146),(172,158),(181,148),(190,158),(214,144),(204,165),(151,165)],gold)
                    }
                    poly([(136,85),(155,46),(180,29),(217,34),(238,66),(208,50),(222,88)],coat)
                    oval(228,60,14,14,gold)
                    c.fill(Path(roundedRect:CGRect(x:135,y:80,width:89,height:15),cornerRadius:7),with:.color(santa ? .paper : gold))
                    if santa {
                        poly([(140,112),(153,127),(167,120),(181,124),(197,120),(209,127),(220,111),(218,145),(208,159),(182,178),(152,158),(141,142)],.paper)
                    }
                    oval(154,103,6,7,night); oval(195,103,6,7,night)
                    oval(173,111,15,9,Color(red:0.84,green:0.43,blue:0.32))
                    stroke([(172,130),(179,133),(185,133),(192,129)],night,2.4)
                    if scene == .music {
                        oval(144,156,47,26,.holly)
                        stroke([(183,165),(216,145)],gold,6)
                        oval(164,162,11,9,night)
                        for i in 0..<2 {
                            let x=Double(246+i*13), y=Double(106-i*18)-lift
                            oval(x,y,10,7,gold); stroke([(x+9,y+2),(x+9,y-13),(x+14,y-11)],gold,2)
                        }
                    }
                }
            }
        }.accessibilityHidden(true).aspectRatio(360/224,contentMode:.fit)
    }
}
