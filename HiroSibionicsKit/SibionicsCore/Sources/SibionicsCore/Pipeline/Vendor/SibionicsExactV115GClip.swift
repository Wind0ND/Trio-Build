// GENERATED — do not edit.
// Source: Common/src/main/java/tk/glucodata/drivers/sibionics/SibionicsExactV115GClip.kt @ 86c81f7717610aa7d018043224697e6219020a94, sha256 1b75664b6cf9ebf566cc005714f9215af947bd64e6e917b3b804e562f0be2a6d
// Translator: Scripts/port-vendor-cores.py v0.3

import Foundation

private func initClipContext(_ p: Ptr) {
    p.buffer.fill(0)
    writeI64(p.plus(0x000), 0x4120000042c80000)
    writeI64(p.plus(0x134), 0x4120000041c80000)
    writeI64(p.plus(0x13c), 0x4120000000000000)
    for off in ([0x158, 0x15c, 0x160, 0x164, 0x178, 0x180] as [Int32]) {
        writeF32(p.plus(off), 10.0)
    }
    // 0x270 is an integer counter; the constructor's trailing 10.0f is at 0x274.
    writeF32(p.plus(0x274), 10.0)
    writeF32(p.plus(0x1e4), 100.0)
    // The clipping seed is fixed and independent of the decoded per-sensor sensitivity.
    writeF32(p.plus(0x208), 1.5)
    writeF32(p.plus(0x20c), 1.5)
    writeI64(p.plus(0x214), 0x4248000000000000)
    writeF32(p.plus(0x21c), 50.0)
    writeF32(p.plus(0x268), 100.0)
}

private func initCalibrationContext(_ p: Ptr) {
    p.buffer.fill(0)
    writeI64(p.plus(0x44), 0x0000000041a00000)
}

private let ARR_0012d070: [Double] = ([-5.2, -4.7] as [Double])
private let ARR_0012d080: [Double] = ([0.9, 0.4] as [Double])
private let ARR_0012d090: [Double] = ([0.8, 0.4] as [Double])
private let DAT_0012cc40: Double = 0.8
private let DAT_0012cc78: Double = -0.05
private let DAT_0012cc80: Double = 1.3
private let DAT_0012cc88: Double = 0.03
private let DAT_0012cc90: Double = -0.27
private let DAT_0012cc98: Double = 0.2
private let DAT_0012cca0: Double = 4.2
private let DAT_0012cca8: Double = 1.8
private let DAT_0012ccb0: Double = 0.4
private let DAT_0012ccb8: Double = 0.65
private let DAT_0012cd18: Double = 7.2
private let DAT_0012cdc0: Double = 0.55
private let DAT_0012cdc8: Double = 0.1
private let DAT_0012cdd0: Double = -0.1
private let DAT_0012cdd8: Double = 0.01
private let DAT_0012cde0: Double = 3.2
private let DAT_0012cde8: Double = 2.7
private let DAT_0012cdf0: Double = 0.45
private let DAT_0012cdf8: Double = 3.6
private let DAT_0012ce00: Double = 3.7
private let DAT_0012ce08: Double = 0.83
private let DAT_0012ce10: Double = 2.6
private let DAT_0012ce18: Double = 2.2
private let DAT_0012ce20: Double = 3.1
private let DAT_0012ce28: Double = 1.11
private let DAT_0012ce30: Double = 5.9
private let DAT_0012ce38: Double = 1.1
private let DAT_0012ce40: Double = 1.6
private let DAT_0012ce48: Double = 4.4
private let DAT_0012ce50: Double = -3.2
private let DAT_0012ce58: Double = -4.7
private let DAT_0012ce60: Double = 4.7
private let DAT_0012ce68: Double = 8.8
private let DAT_0012ce70: Double = -0.01
private let DAT_0012ce78: Double = 0.93
private let DAT_0012ce80: Double = 0.97
private let DAT_0012ce88: Double = 0.9
private let DAT_0012ce90: Double = 11.8
private let DAT_0012ce98: Double = -0.4
private let DAT_0012cea0: Double = 0.065
private let DAT_0012cea8: Double = -12.8
private let DAT_0012ceb0: Double = 10.8
private let DAT_0012ceb8: Double = 11.3
private let DAT_0012cec0: Double = 12.3
private let DAT_0012cec8: Double = 13.3
private let DAT_0012ced0: Double = -0.32
private let DAT_0012ced8: Double = -13.4
private let DAT_0012cee0: Double = -11.8
private let DAT_0012cee8: Double = -12.3
private let DAT_0012cef0: Double = -13.3
private let DAT_0012cef8: Double = 2.1
private let DAT_0012cf00: Double = -0.39
private let DAT_0012cf08: Double = 8.3
private let DAT_0012cf10: Double = -0.37
private let DAT_0012cf18: Double = 5.2
private let DAT_0012cf20: Double = -5.2
private let DAT_0012cf28: Double = 6.2
private let DAT_0012cf30: Double = -5.7
private let DAT_0012cf38: Double = 4.9
private let DAT_0012cf40: Double = -4.9
private let DAT_0012cf48: Double = -0.29
private let DAT_0012cf50: Double = 0.29
private let DAT_0012cf58: Double = -3.6
private let DAT_0012cf60: Double = -0.04
private let DAT_0012cf68: Double = -0.08
private let DAT_0012cf70: Double = -0.28
private let DAT_0012cf78: Double = 0.27
private let DAT_0012cf80: Double = 0.02
private let DAT_0012cf88: Double = 0.37
private let DAT_0012cf90: Double = 5.7
private let DAT_0012cf98: Double = -0.8
private let DAT_0012cfa0: Int64 = 0x41200000
private let DAT_0012cfa8: Double = -0.03
private let DAT_0012cfb0: Double = 0.025
private let DAT_0012cfb8: Double = 0.08
private let DAT_0012cfc0: Double = -0.33
private let DAT_0012cfc8: Double = 0.28
private let DAT_0012cfd0: Double = 12.8
private let DAT_0012cfd8: Double = -0.34
private let DAT_0012cfe0: Double = 0.33
private let DAT_0012cfe8: Double = -0.06
private let DAT_0012cff0: Double = 0.05
private let DAT_0012cff8: Double = 0.32
private let DAT_0012d000: Double = 0.31
private let DAT_0012d008: Double = 9.4
private let DAT_0012d010: Double = 6.4
private let DAT_0012d018: Double = -2.2
private let DAT_0012d020: Double = -2.7
private let DAT_0012d028: Double = 5.4
private let DAT_0012d030: Double = -3.7
private let DAT_0012d038: Double = 7.4
private let DAT_0012d040: Double = -4.2
private let DAT_0012d048: Double = 8.4
private let DAT_0012d050: Double = 9.8
private let DAT_0012d058: Double = -0.02
private let DAT_0012d060: Double = -0.36
private let DAT_0012d068: Double = -0.032

private final class CalibrationbaselineFrame {
    var param_1: Ptr
    var param_2: Double
    var param_3: Double
    var param_4: Double
    var param_5: Double
    var param_6: Double
    var param_7: Double
    var param_8: Double
    var param_9: Int32
    var iVar1: Int32 = 0
    var bVar2: Int32 = 0
    var fVar3: Double = 0.0
    var fVar4: Double = 0.0
    var fVar5: Double = 0.0
    var fVar6: Double = 0.0
    var result: Int32 = 0
    init(_ param_1: Ptr, _ param_2: Double, _ param_3: Double, _ param_4: Double, _ param_5: Double, _ param_6: Double, _ param_7: Double, _ param_8: Double, _ param_9: Int32) {
        self.param_1 = param_1
        self.param_2 = param_2
        self.param_3 = param_3
        self.param_4 = param_4
        self.param_5 = param_5
        self.param_6 = param_6
        self.param_7 = param_7
        self.param_8 = param_8
        self.param_9 = param_9
    }
}

private func CalibrationbaselineStep0(_ f: CalibrationbaselineFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 0: return 30
        case 1: return 24
        case 2: return 14
        case 3: return 5
        case 4: f.result = readI32(f.param_1.plus(0x28)); return C_DONE
        case 5: writeF32(f.param_1.plus(4), f32(f.fVar3)); return 4
        case 6: writeI32(f.param_1.plus(0x40), 0); return 3
        case 7: writeI32(f.param_1.plus(0x48), ((readI32(f.param_1.plus(0x48))) &+ (1))); return 6
        case 8: if ((b((4.0) < (readF32(f.param_1.plus(0x40))))) != 0) { return 7 } else { return 6 }
        case 9: writeF32(f.param_1.plus(0x40), f32(((f.fVar3) * (30.0)))); return 3
        case 10: if ((b((((f.fVar3) * (30.0))) <= (readF32(f.param_1.plus(0x40))))) != 0) { return 8 } else { return 9 }
        case 11: if ((b(((b((0.0) < (f.fVar5))) != 0) && ((b((f.fVar5) < (f.fVar3))) != 0))) != 0) { return 10 } else { return 3 }
        case 12: f.fVar5 = f32(readF32(f.param_1.plus(4))); return 11
        case 13: return 3
        case 14: if ((b((f.fVar3) <= (0.0))) != 0) { return 13 } else { return 12 }
        case 15: writeI32(f.param_1.plus(0x34), 0); return 2
        case 16: writeI32(f.param_1.plus(0x20), 0); return 15
        case 17: writeI32(f.param_1.plus(0x18), 0); return 16
        case 18: return 1
        case 19: f.fVar6 = f32(((f.param_4) - (readF32(f.param_1.plus(0x20))))); return 18
        case 20: if ((b(((b((0x11f) < (f.param_9))) != 0) && ((b((4.0) < (((readF32(f.param_1.plus(0x3c))) - (readF32(f.param_1.plus(0x38))))))) != 0))) != 0) { return 19 } else { return 17 }
        case 21: return 2
        case 22: writeI64(f.param_1.plus(0x30), Int64((0))); return 21
        case 23: writeI32(f.param_1.plus(8), 1); return 22
        case 24: if ((b((f.fVar6) < (1.0))) != 0) { return 23 } else { return 17 }
        case 25: f.fVar6 = f32(((f.param_3) - (readF32(f.param_1.plus(0x20))))); return 1
        case 26: if ((b(((b((0x11f) < (f.param_9))) != 0) || ((b((((readF32(f.param_1.plus(0x3c))) - (readF32(f.param_1.plus(0x38))))) <= (4.0))) != 0))) != 0) { return 20 } else { return 25 }
        case 27: if ((b(((b(!((b((((b((0.0) <= (f.fVar3))) | ((f.bVar2) ^ 1))) != 0)) != 0))) != 0) && ((b((0.0) < (readF32(f.param_1.plus(4))))) != 0))) != 0) { return 26 } else { return 2 }
        case 28: writeF32(f.param_1.plus(0x30), f32(((f.fVar3) * (30.0)))); return 2
        case 29: if ((b((((f.fVar3) * (30.0))) < (readF32(f.param_1.plus(0x30))))) != 0) { return 28 } else { return 2 }
        case 30: if ((b(((b(((b((0.0) <= (f.fVar3))) != 0) || ((b((readI32(f.param_1.plus(8))) != (1))) != 0))) != 0) || ((b((0.0) <= (readF32(f.param_1.plus(4))))) != 0))) != 0) { return 27 } else { return 29 }
        case 31: f.bVar2 = b((b((readI32(f.param_1.plus(0x34))) == (1))) != 0); return 0
        default: fatalError("bad C state: \(pc)")
    }
}

private func CalibrationbaselineStep1(_ f: CalibrationbaselineFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 32: writeF32(f.param_1.plus(0x3c), f32(((f.fVar3) * (30.0)))); return 11
        case 33: if ((b((readF32(f.param_1.plus(0x3c))) < (((f.fVar3) * (30.0))))) != 0) { return 32 } else { return 11 }
        case 34: return 0
        case 35: if ((b(((b(((b((f.fVar3) <= (0.0))) != 0) || ((b((readI32(f.param_1.plus(0x34))) != (1))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar5 = f32(readF32(f.param_1.plus(4))); return f32(readF32(f.param_1.plus(4))) })(); return b((f.fVar5) <= (0.0)) })()) != 0))) != 0) { return 34 } else { return 33 }
        case 36: f.bVar2 = b((b((readI32(f.param_1.plus(0x34))) == (1))) != 0); return 35
        case 37: writeI32(f.param_1.plus(0x3c), 0); return 11
        case 38: writeI32(f.param_1.plus(0x34), 1); return 37
        case 39: writeI32(f.param_1.plus(0x18), ((f.param_9) &+ ((0 &- (1))))); return 38
        case 40: writeF32(f.param_1.plus(0x38), f32(f.fVar5)); return 39
        case 41: writeF32(f.param_1.plus(0x20), f32(f.fVar6)); return 40
        case 42: if ((b(((b((0.0) < (f.fVar5))) != 0) || ((b((readI32(f.param_1.plus(0x34))) != (0))) != 0))) != 0) { return 36 } else { return 41 }
        case 43: writeI32(f.param_1.plus(0x2c), 1); return 11
        case 44: writeF32(f.param_1.plus(0x44), f32(f.fVar6)); return 43
        case 45: if ((b(((b((f.param_5) < (f.fVar6))) != 0) && ((b((f.fVar6) < (f.param_8))) != 0))) != 0) { return 44 } else { return 11 }
        case 46: writeF32(f.param_1.plus(0x28), f32(((f.fVar4) / (f32(Double((((f.iVar1) &+ (1))))))))); return 45
        case 47: writeI32(f.param_1.plus(0xc), ((f.iVar1) &+ (1))); return 46
        case 48: writeI32(f.param_1.plus(8), 0); return 47
        case 49: writeF32(f.param_1.plus(0x1c), f32(f.fVar6)); return 48
        case 50: writeF32(f.param_1.plus(0x10), f32(f.fVar4)); return 49
        case 51: f.fVar4 = f32(((((readF32(f.param_1.plus(0x10))) + (f32(Double((((f.param_9) &+ ((0 &- (1)))))))))) - (f32(Double((readI32(f.param_1.plus(0x18)))))))); return 50
        case 52: writeI32(f.param_1.plus(0x14), ((f.param_9) &+ ((0 &- (1))))); return 51
        case 53: f.iVar1 = readI32(f.param_1.plus(0xc)); return 52
        case 54: if ((b(((b(((b((f.fVar4) < (-(5.0)))) != 0) || ((b((abs(((f.fVar6) - (readF32(f.param_1.plus(0x20)))))) < (2.0))) != 0))) != 0) && ((b((f.fVar6) < (((f.param_6) * (DAT_0012cc40))))) != 0))) != 0) { return 53 } else { return 11 }
        case 55: writeF32(f.param_1.plus(0x28), f32(((f.fVar6) / (f32(Double((((f.iVar1) &+ (1))))))))); return 11
        case 56: writeI32(f.param_1.plus(0xc), ((f.iVar1) &+ (1))); return 55
        case 57: writeI32(f.param_1.plus(8), 0); return 56
        case 58: writeF32(f.param_1.plus(0x10), f32(f.fVar6)); return 57
        case 59: f.fVar6 = f32(((((readF32(f.param_1.plus(0x10))) + (f32(Double((((f.param_9) &+ ((0 &- (1)))))))))) - (f32(Double((readI32(f.param_1.plus(0x18)))))))); return 58
        case 60: writeF32(f.param_1.plus(0x1c), f32(f.fVar6)); return 59
        case 61: writeI32(f.param_1.plus(0x14), ((f.param_9) &+ ((0 &- (1))))); return 60
        case 62: f.iVar1 = readI32(f.param_1.plus(0xc)); return 61
        case 63: if ((b(((b(((b((f.fVar4) < (-(5.0)))) != 0) || ((b((abs(((f.fVar6) - (readF32(f.param_1.plus(0x20)))))) < (1.5))) != 0))) != 0) && ((b(((b(((b((f.fVar4) < (-(2.0)))) != 0) && ((b((f.fVar6) < (((f.param_7) * (0.7))))) != 0))) != 0) || ((b(((b(((b((f.fVar4) < (-(5.0)))) != 0) && ((b((f.fVar4) < (-(2.0)))) != 0))) != 0) && ((b((((f.fVar6) - (readF32(f.param_1.plus(0x20))))) < (1.5))) != 0))) != 0))) != 0))) != 0) { return 62 } else { return 11 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func CalibrationbaselineStep2(_ f: CalibrationbaselineFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 64: if ((b((f.param_9) < (0x240))) != 0) { return 54 } else { return 63 }
        case 65: f.fVar4 = f32(((readF32(f.param_1.plus(0x30))) - (f.fVar3))); return 64
        case 66: if ((b(((b((0.0) <= (f.fVar5))) != 0) || ((b((readI32(f.param_1.plus(8))) != (1))) != 0))) != 0) { return 42 } else { return 65 }
        case 67: f.fVar5 = f32(readF32(f.param_1.plus(4))); return 66
        case 68: if ((b((f.fVar3) <= (0.0))) != 0) { return 31 } else { return 67 }
        case 69: return 3
        case 70: if ((b((f.param_9) < (6))) != 0) { return 69 } else { return 68 }
        case 71: writeF32(f.param_1, f32(f.fVar3)); return 70
        case 72: f.fVar3 = f32(((f.param_2) - (f.fVar6))); return 71
        case 73: f.fVar6 = f32(readF32(f.param_1.plus(0x24))); return 72
        case 74: return 3
        case 75: writeI32(f.param_1, 0); return 74
        case 76: f.fVar3 = f32(0.0); return 75
        case 77: if ((b((f.param_9) < (1))) != 0) { return 76 } else { return 73 }
        case 78: writeI32(f.param_1, 0); return 77
        case 79: writeI32(f.param_1.plus(0x2c), 0); return 78
        default: fatalError("bad C state: \(pc)")
    }
}

private func Calibration_baseline(_ param_1: Ptr, _ param_2: Double, _ param_3: Double, _ param_4: Double, _ param_5: Double, _ param_6: Double, _ param_7: Double, _ param_8: Double, _ param_9: Int32) -> Int32 {
    let f: CalibrationbaselineFrame = CalibrationbaselineFrame(param_1, f32(param_2), f32(param_3), f32(param_4), f32(param_5), f32(param_6), f32(param_7), f32(param_8), param_9)
    var pc: Int32 = 79
    while (true) {
        switch pc / 32 {
            case 0: pc = CalibrationbaselineStep0(f, pc)
            case 1: pc = CalibrationbaselineStep1(f, pc)
            case 2: pc = CalibrationbaselineStep2(f, pc)
            default: fatalError("bad C chunk: \(pc)")
        }
        if (pc == C_DONE) { return f.result }
    }
}

private final class adjustmentrangeFrame {
    var param_1: Ptr
    var param_2: Double
    var param_3: Double
    var param_4: Double
    var param_5: Double
    var param_6: Double
    var param_7: Double
    var param_8: Double
    var param_9: Double
    var param_10: Double
    var param_11: Double
    var param_12: Double
    var param_13: Double
    var param_14: Int32
    var param_15: Double
    var param_16: Double
    var param_17: Double
    var param_18: Double
    var param_19: Double
    var param_20: Double
    var param_21: Double
    var param_22: Double
    var param_23: Double
    var param_24: Double
    var param_25: Double
    var param_26: Int32
    var param_27: Double
    var param_28: Double
    var param_29: Double
    var param_30: Double
    var iVar1: Int32 = 0
    var bVar2: Int32 = 0
    var bVar3: Int32 = 0
    var bVar4: Int32 = 0
    var bVar5: Int32 = 0
    var bVar6: Int32 = 0
    var bVar7: Int32 = 0
    var bVar8: Int32 = 0
    var bVar9: Int32 = 0
    var fVar10: Double = 0.0
    var fVar11: Double = 0.0
    var fVar12: Double = 0.0
    var fVar13: Double = 0.0
    var fVar14: Double = 0.0
    var fVar15: Double = 0.0
    var fVar16: Double = 0.0
    var fVar17: Double = 0.0
    var fVar18: Double = 0.0
    var fVar19: Double = 0.0
    var fVar20: Double = 0.0
    var fVar21: Double = 0.0
    var fVar22: Double = 0.0
    var fVar23: Double = 0.0
    var dVar24: Double = 0.0
    var fVar25: Double = 0.0
    var dVar26: Double = 0.0
    var fVar27: Double = 0.0
    var dVar28: Double = 0.0
    var fVar29: Double = 0.0
    var dVar30: Double = 0.0
    var fVar31: Double = 0.0
    var fVar32: Double = 0.0
    var fVar33: Double = 0.0
    var dVar34: Double = 0.0
    var fVar35: Double = 0.0
    var fVar36: Double = 0.0
    var fVar37: Double = 0.0
    var fVar38: Double = 0.0
    var dVar39: Double = 0.0
    var dVar40: Double = 0.0
    var fVar41: Double = 0.0
    var fVar42: Double = 0.0
    var dVar43: Double = 0.0
    var dVar44: Double = 0.0
    var fVar45: Double = 0.0
    var fVar46: Double = 0.0
    var fVar47: Double = 0.0
    var dVar48: Double = 0.0
    var fVar49: Double = 0.0
    var dVar50: Double = 0.0
    var dVar51: Double = 0.0
    var dVar52: Double = 0.0
    var result: Double = 0.0
    init(_ param_1: Ptr, _ param_2: Double, _ param_3: Double, _ param_4: Double, _ param_5: Double, _ param_6: Double, _ param_7: Double, _ param_8: Double, _ param_9: Double, _ param_10: Double, _ param_11: Double, _ param_12: Double, _ param_13: Double, _ param_14: Int32, _ param_15: Double, _ param_16: Double, _ param_17: Double, _ param_18: Double, _ param_19: Double, _ param_20: Double, _ param_21: Double, _ param_22: Double, _ param_23: Double, _ param_24: Double, _ param_25: Double, _ param_26: Int32, _ param_27: Double, _ param_28: Double, _ param_29: Double, _ param_30: Double) {
        self.param_1 = param_1
        self.param_2 = param_2
        self.param_3 = param_3
        self.param_4 = param_4
        self.param_5 = param_5
        self.param_6 = param_6
        self.param_7 = param_7
        self.param_8 = param_8
        self.param_9 = param_9
        self.param_10 = param_10
        self.param_11 = param_11
        self.param_12 = param_12
        self.param_13 = param_13
        self.param_14 = param_14
        self.param_15 = param_15
        self.param_16 = param_16
        self.param_17 = param_17
        self.param_18 = param_18
        self.param_19 = param_19
        self.param_20 = param_20
        self.param_21 = param_21
        self.param_22 = param_22
        self.param_23 = param_23
        self.param_24 = param_24
        self.param_25 = param_25
        self.param_26 = param_26
        self.param_27 = param_27
        self.param_28 = param_28
        self.param_29 = param_29
        self.param_30 = param_30
    }
}

private func adjustmentrangeStep0(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 0: return 935
        case 1: return 944
        case 2: return 934
        case 3: return 893
        case 4: return 714
        case 5: return 471
        case 6: return 482
        case 7: return 500
        case 8: return 506
        case 9: return 541
        case 10: return 539
        case 11: return 572
        case 12: return 618
        case 13: return 630
        case 14: return 638
        case 15: return 655
        case 16: return 468
        case 17: return 448
        case 18: return 435
        case 19: return 403
        case 20: return 402
        case 21: return 397
        case 22: return 398
        case 23: return 298
        case 24: return 312
        case 25: return 294
        case 26: return 44
        case 27: return 43
        case 28: return 288
        case 29: return 258
        case 30: return 257
        case 31: return 189
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep1(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 32: return 188
        case 33: return 152
        case 34: return 170
        case 35: return 80
        case 36: return 76
        case 37: return 60
        case 38: return 41
        case 39: return 40
        case 40: f.result = f32(((f.fVar38) * (f.fVar31))); return C_DONE
        case 41: f.fVar31 = f32(0.5); return 39
        case 42: return 39
        case 43: f.fVar31 = f32(0.25); return 42
        case 44: if ((b((1.5) <= (f.param_3))) != 0) { return 27 } else { return 38 }
        case 45: return 29
        case 46: f.bVar2 = b((b((f.fVar13) < (3.5))) != 0); return 45
        case 47: if ((b(((b((f.fVar31) < (3.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar13)).isNaN)) != 0)) })()) != 0))) != 0) { return 46 } else { return 45 }
        case 48: f.bVar2 = b((0) != 0); return 47
        case 49: f.result = f32(f.fVar38); return C_DONE
        case 50: if ((b(((b((f.fVar42) <= (2.0))) != 0) && ((b((f.param_23) <= (9.0))) != 0))) != 0) { return 49 } else { return 48 }
        case 51: f.result = f32(f.fVar38); return C_DONE
        case 52: if ((b((DAT_0012cde0) <= (f.dVar39))) != 0) { return 51 } else { return 50 }
        case 53: if ((b((f.fVar13) < (3.9))) != 0) { return 52 } else { return 38 }
        case 54: f.result = f32(f.fVar38); return C_DONE
        case 55: if ((b((f.fVar13) < (4.5))) != 0) { return 54 } else { return 53 }
        case 56: f.result = f32(f.fVar38); return C_DONE
        case 57: if ((b((72.0) < (f.param_20))) != 0) { return 56 } else { return 55 }
        case 58: if ((b(((b((f.param_23) < (8.5))) != 0) && ((b(((b((f.param_19) < (8.0))) != 0) || ((b((f.param_30) < (54.0))) != 0))) != 0))) != 0) { return 57 } else { return 53 }
        case 59: return 27
        case 60: f.result = f32(f32(f.dVar51)); return C_DONE
        case 61: if ((b(((b(((b((f.dVar44) < (3.9))) != 0) && ((b((f.param_16) < (4.5))) != 0))) != 0) && ((b(((b((3.0) <= (f.param_5))) != 0) || ((b((f.dVar26) <= (6.3))) != 0))) != 0))) != 0) { return 37 } else { return 59 }
        case 62: return 27
        case 63: return 36
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep2(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 64: if ((b(((b(((b((42.0) < (f.param_20))) != 0) && ((b((f.dVar39) < (DAT_0012cde0))) != 0))) != 0) && ((b((11.0) < (f.param_19))) != 0))) != 0) { return 63 } else { return 62 }
        case 65: return 36
        case 66: return 37
        case 67: if ((b(((b(((b((2.0) < (f.fVar42))) != 0) && ((b((f.dVar39) < (2.8))) != 0))) != 0) && ((b((42.0) < (f.param_20))) != 0))) != 0) { return 66 } else { return 65 }
        case 68: f.result = f32(f.fVar38); return C_DONE
        case 69: if ((b(((b((f.param_16) < (3.5))) != 0) && ((b(((b(((b(((b((f.param_3) < (2.5))) != 0) && ((b((f.param_4) < (2.5))) != 0))) != 0) && ((b((f.param_19) < (12.0))) != 0))) != 0) && ((b(((b((54.0) < (f.param_20))) != 0) || ((b((((f.dVar52) + (f.param_2))) < (3.0))) != 0))) != 0))) != 0))) != 0) { return 68 } else { return 67 }
        case 70: if ((b(((b((f.dVar40) <= (2.4))) != 0) || ((b((f.param_21) <= (11.0))) != 0))) != 0) { return 69 } else { return 64 }
        case 71: f.result = f32(f.fVar38); return C_DONE
        case 72: if ((b((f.dVar50) <= (DAT_0012ce08))) != 0) { return 71 } else { return 70 }
        case 73: f.result = f32(f.fVar38); return C_DONE
        case 74: if ((b((48.0) < (f.param_20))) != 0) { return 73 } else { return 72 }
        case 75: if ((b(((b((60.0) < (f.param_20))) != 0) || ((b((f.dVar50) <= (DAT_0012ce38))) != 0))) != 0) { return 74 } else { return 70 }
        case 76: f.result = f32(f32(f.dVar52)); return C_DONE
        case 77: if ((b((60.0) < (f.param_20))) != 0) { return 36 } else { return 75 }
        case 78: f.result = f32(f.fVar38); return C_DONE
        case 79: f.result = f32(f.fVar31); return C_DONE
        case 80: if ((b(((b(!((f.bVar6) != 0))) != 0) && ((b((f.bVar2) == (f.bVar3))) != 0))) != 0) { return 79 } else { return 78 }
        case 81: f.fVar31 = f32(f32(f.dVar52)); return 35
        case 82: f.bVar3 = b((0) != 0); return 81
        case 83: f.bVar6 = b((b((f.param_16) == (3.0))) != 0); return 82
        case 84: f.bVar2 = b((b((f.param_16) < (3.0))) != 0); return 83
        case 85: if ((b(!((b(((f.param_16)).isNaN)) != 0))) != 0) { return 84 } else { return 81 }
        case 86: f.bVar3 = b((1) != 0); return 85
        case 87: f.bVar6 = b((0) != 0); return 86
        case 88: f.bVar2 = b((0) != 0); return 87
        case 89: if ((b(((b(!((f.bVar5) != 0))) != 0) && ((b((f.bVar4) == (f.bVar7))) != 0))) != 0) { return 88 } else { return 81 }
        case 90: f.bVar3 = b((0) != 0); return 89
        case 91: f.bVar6 = b((1) != 0); return 90
        case 92: f.bVar2 = b((0) != 0); return 91
        case 93: f.bVar7 = b((0) != 0); return 92
        case 94: f.bVar5 = b((b((f.fVar42) == (1.5))) != 0); return 93
        case 95: f.bVar4 = b((b((f.fVar42) < (1.5))) != 0); return 94
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep3(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 96: if ((b(!((b(((f.fVar42)).isNaN)) != 0))) != 0) { return 95 } else { return 92 }
        case 97: f.bVar7 = b((1) != 0); return 96
        case 98: f.bVar5 = b((0) != 0); return 97
        case 99: f.bVar4 = b((0) != 0); return 98
        case 100: if ((b((f.param_20) < (42.0))) != 0) { return 99 } else { return 92 }
        case 101: f.bVar7 = b((0) != 0); return 100
        case 102: f.bVar5 = b((1) != 0); return 101
        case 103: f.bVar4 = b((0) != 0); return 102
        case 104: return 36
        case 105: if ((b(((b(((b(((b(((b((3.5) < (f.param_3))) != 0) && ((b((3.5) < (f.param_4))) != 0))) != 0) && ((b((f.param_5) < (3.0))) != 0))) != 0) && ((b((0.5) < (((abs(f.fVar32)) - (abs(f.fVar11)))))) != 0))) != 0) || ((b(((b(((b((f.param_5) < (3.0))) != 0) && ((b((0.5) < (f.fVar31))) != 0))) != 0) && ((b(((b(((b((f.fVar10) < (0.3))) != 0) && ((b(((b((f.param_16) < (3.0))) != 0) && ((b((DAT_0012ccb0) < (f.fVar37))) != 0))) != 0))) != 0) || ((b(((b((3.0) < (f.param_3))) != 0) && ((b(((b((2.3) < (f.dVar39))) != 0) && ((b(((b(((b((1.2) < (f.dVar24))) != 0) || ((b((0.35) < (f.fVar37))) != 0))) != 0) || ((b((8.5) < (f.param_22))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 104 } else { return 103 }
        case 106: f.result = f32(f.fVar38); return C_DONE
        case 107: if ((b((-(0.5)) <= (f.fVar32))) != 0) { return 106 } else { return 105 }
        case 108: return 37
        case 109: return 36
        case 110: return 33
        case 111: if ((b(((b(((b((f.param_3) < (f.param_4))) != 0) && ((b((f.param_4) < (f.param_5))) != 0))) != 0) && ((b(((b((f.param_5) < (2.5))) != 0) || ((b((f.param_22) < (7.5))) != 0))) != 0))) != 0) { return 110 } else { return 109 }
        case 112: f.result = f32(0.0); return C_DONE
        case 113: if ((b(((b((3.5) < (f.param_16))) != 0) && ((b((2.0) < (f.fVar42))) != 0))) != 0) { return 112 } else { return 111 }
        case 114: if ((b(((b(((b((f.dVar43) < (2.4))) != 0) || ((b(((b((f.dVar40) < (2.4))) != 0) || ((b((f.dVar44) < (2.4))) != 0))) != 0))) != 0) && ((b((2.9) < (f.dVar39))) != 0))) != 0) { return 113 } else { return 108 }
        case 115: if ((b(((b(((b(((b(((b((f.dVar39) < (3.9))) != 0) && ((b((10.0) < (f.param_19))) != 0))) != 0) && ((b((DAT_0012cca8) < (f.dVar24))) != 0))) != 0) && ((b((7.5) < (f.param_23))) != 0))) != 0) && ((b(((b(((b((f.param_4) < (3.0))) != 0) || ((b((f.param_3) < (3.0))) != 0))) != 0) || ((b((f.param_5) < (3.0))) != 0))) != 0))) != 0) { return 114 } else { return 103 }
        case 116: return 37
        case 117: f.result = f32(f.fVar38); return C_DONE
        case 118: if ((b((f.param_19) < (10.0))) != 0) { return 117 } else { return 116 }
        case 119: return 36
        case 120: if ((b(((b(((b((f.param_4) <= (f.param_3))) != 0) || ((b((f.param_5) <= (f.param_4))) != 0))) != 0) || ((b((7.5) <= (f.param_22))) != 0))) != 0) { return 119 } else { return 118 }
        case 121: if ((b(((b(((b((f.dVar43) < (2.8))) != 0) && ((b((0.5) < (f.fVar32))) != 0))) != 0) && ((b(((b((0.6) < (f.fVar32))) != 0) && ((b(((b(((b((60.0) < (f.param_20))) != 0) && ((b((f.param_19) < (11.0))) != 0))) != 0) && ((b(((b((3.9) < (f.dVar39))) != 0) && ((b((6.0) < (f.param_22))) != 0))) != 0))) != 0))) != 0))) != 0) { return 120 } else { return 115 }
        case 122: return 36
        case 123: if ((b(((b(((b(((b((0.6) < (f.fVar32))) != 0) && ((b((f.param_16) < (3.0))) != 0))) != 0) && ((b((11.0) < (f.param_19))) != 0))) != 0) && ((b((8.6) < (f.dVar26))) != 0))) != 0) { return 122 } else { return 121 }
        case 124: return 37
        case 125: if ((b(((b(((b((f.param_19) < (9.0))) != 0) && ((b((0.6) < (f.fVar11))) != 0))) != 0) && ((b(((b((f.param_16) < (3.0))) != 0) && ((b((6.0) < (f.param_22))) != 0))) != 0))) != 0) { return 124 } else { return 123 }
        case 126: if ((b((0.5) < (f.fVar32))) != 0) { return 125 } else { return 121 }
        case 127: return 37
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep4(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 128: return 36
        case 129: if ((b(((b((11.0) <= (f.param_19))) != 0) || ((b((7.5) <= (f.param_22))) != 0))) != 0) { return 128 } else { return 127 }
        case 130: if ((b(((b(((b((DAT_0012ce08) < (f.fVar32))) != 0) && ((b((0.6) < (f.fVar11))) != 0))) != 0) && ((b((3.0) < (f.param_16))) != 0))) != 0) { return 129 } else { return 126 }
        case 131: if ((b((f.param_4) < (2.5))) != 0) { return 130 } else { return 121 }
        case 132: return 37
        case 133: return 36
        case 134: if ((b((10.5) <= (f.param_19))) != 0) { return 133 } else { return 132 }
        case 135: f.result = f32(f.fVar38); return C_DONE
        case 136: if ((b((f.fVar31) <= (1.0))) != 0) { return 135 } else { return 132 }
        case 137: if ((b(((b((f.param_5) <= (f.param_4))) != 0) || ((b((2.4) <= (f.dVar44))) != 0))) != 0) { return 134 } else { return 136 }
        case 138: if ((b(((b(((b((f.param_4) < (3.0))) != 0) && ((b((f.param_5) < (3.0))) != 0))) != 0) && ((b(((b((0.5) < (f.fVar31))) != 0) && ((b(((b((f.param_16) < (3.0))) != 0) && ((b((DAT_0012ccb0) < (f.fVar37))) != 0))) != 0))) != 0))) != 0) { return 137 } else { return 131 }
        case 139: return 36
        case 140: if ((b(((b(((b(((b(((b((3.5) < (f.param_3))) != 0) && ((b((3.5) < (f.param_5))) != 0))) != 0) && ((b((f.param_4) < (3.0))) != 0))) != 0) && ((b((0.5) < (((f.fVar31) - (abs(((f.param_3) - (f.param_5)))))))) != 0))) != 0) || ((b(((b(((b((DAT_0012ccb8) < (f.fVar31))) != 0) && ((b((3.5) < (f.param_3))) != 0))) != 0) && ((b(((b((3.5) < (f.param_5))) != 0) && ((b(((b(((b((f.dVar43) < (DAT_0012ce20))) != 0) && ((b((DAT_0012ce40) < (f.dVar24))) != 0))) != 0) && ((b((8.5) < (f.param_23))) != 0))) != 0))) != 0))) != 0))) != 0) { return 139 } else { return 138 }
        case 141: if ((b((-(0.5)) <= (f.fVar12))) != 0) { return 107 } else { return 140 }
        case 142: f.fVar31 = f32(abs(f.fVar12)); return 141
        case 143: return 36
        case 144: return 37
        case 145: return 36
        case 146: if ((b(((b((2.8) <= (f.dVar39))) != 0) || ((b((DAT_0012cde0) <= (f.fVar35))) != 0))) != 0) { return 145 } else { return 144 }
        case 147: f.result = f32(f32(f.dVar51)); return C_DONE
        case 148: f.result = f32(f.fVar38); return C_DONE
        case 149: if ((f.bVar2) != 0) { return 148 } else { return 147 }
        case 150: f.bVar2 = b((b((f.param_5) < (2.5))) != 0); return 149
        case 151: if ((b(((b((f.param_20) <= (60.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_5)).isNaN)) != 0)) })()) != 0))) != 0) { return 150 } else { return 149 }
        case 152: f.bVar2 = b((1) != 0); return 151
        case 153: if ((b(((b(((b((f.param_3) < (f.param_4))) != 0) && ((b((f.param_4) < (f.param_5))) != 0))) != 0) && ((b(((b((f.param_5) < (2.5))) != 0) || ((b((f.param_22) < (7.5))) != 0))) != 0))) != 0) { return 33 } else { return 146 }
        case 154: f.result = f32(0.0); return C_DONE
        case 155: if ((b(((b((3.5) < (f.param_16))) != 0) && ((b((2.0) < (f.fVar42))) != 0))) != 0) { return 154 } else { return 153 }
        case 156: if ((b(((b(((b((f.dVar43) < (2.4))) != 0) || ((b((f.dVar40) < (2.4))) != 0))) != 0) || ((b((f.dVar44) < (2.4))) != 0))) != 0) { return 155 } else { return 144 }
        case 157: f.result = f32(f.fVar38); return C_DONE
        case 158: if ((b(((b(((b((DAT_0012cde8) <= (f.dVar43))) != 0) && ((b((DAT_0012cde8) <= (f.dVar40))) != 0))) != 0) && ((b((DAT_0012cde8) <= (f.dVar44))) != 0))) != 0) { return 157 } else { return 156 }
        case 159: f.result = f32(f.fVar38); return C_DONE
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep5(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 160: if ((b((f.param_23) <= (7.5))) != 0) { return 159 } else { return 158 }
        case 161: f.result = f32(f.fVar38); return C_DONE
        case 162: if ((b((f.dVar24) <= (DAT_0012cc40))) != 0) { return 161 } else { return 160 }
        case 163: f.result = f32(f.fVar38); return C_DONE
        case 164: if ((b((f.param_19) <= (10.0))) != 0) { return 163 } else { return 162 }
        case 165: f.result = f32(f.fVar38); return C_DONE
        case 166: if ((b((3.9) <= (f.dVar39))) != 0) { return 165 } else { return 164 }
        case 167: if ((b(((b(((b(((b((f.dVar43) <= (DAT_0012ce48))) != 0) || ((b((3.9) <= (f.dVar40))) != 0))) != 0) || ((b(((b((f.dVar44) <= (DAT_0012ce48))) != 0) || ((b((f.dVar39) <= (3.9))) != 0))) != 0))) != 0) && ((b(((b(((b(((b(((b((f.dVar43) <= (3.9))) != 0) || ((b((DAT_0012cdf8) <= (f.dVar40))) != 0))) != 0) || ((b((f.dVar44) <= (3.9))) != 0))) != 0) || ((b((f.dVar39) <= (3.9))) != 0))) != 0) && ((b(((b(((b((f.param_16) <= (3.0))) != 0) || ((b((f.fVar42) <= (1.5))) != 0))) != 0) || ((b((42.0) <= (f.param_20))) != 0))) != 0))) != 0))) != 0) { return 166 } else { return 143 }
        case 168: f.result = f32(f32(f.dVar51)); return C_DONE
        case 169: f.result = f32(f.fVar38); return C_DONE
        case 170: if ((f.bVar2) != 0) { return 169 } else { return 168 }
        case 171: f.bVar2 = b((b((f.param_5) < (2.5))) != 0); return 34
        case 172: if ((b(((b((f.param_20) <= (60.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_5)).isNaN)) != 0)) })()) != 0))) != 0) { return 171 } else { return 34 }
        case 173: f.bVar2 = b((1) != 0); return 172
        case 174: if ((b(((b((f.param_3) < (f.param_4))) != 0) && ((b(((b((f.param_4) < (f.param_5))) != 0) && ((b(((b((f.param_5) < (2.5))) != 0) || ((b((f.param_22) < (7.5))) != 0))) != 0))) != 0))) != 0) { return 173 } else { return 143 }
        case 175: if ((b(((b(((b(((b((f.param_4) <= (3.5))) != 0) || ((b((f.param_5) <= (3.5))) != 0))) != 0) || ((b((3.0) <= (f.param_3))) != 0))) != 0) || ((b((((abs(f.fVar11)) - (f.fVar19))) <= (0.5))) != 0))) != 0) { return 167 } else { return 174 }
        case 176: if ((b((f.fVar11) < (-(0.5)))) != 0) { return 175 } else { return 142 }
        case 177: if ((b(((b(((b((f.dVar39) <= (2.4))) != 0) || ((b(((b(((b((DAT_0012ce18) <= (f.dVar40))) != 0) && ((b((DAT_0012ce18) <= (f.dVar43))) != 0))) != 0) && ((b((DAT_0012ce18) <= (f.dVar44))) != 0))) != 0))) != 0) || ((b(((b((f.dVar48) <= (DAT_0012ce08))) != 0) && ((b(((b((f.dVar34) <= (DAT_0012ce08))) != 0) && ((b((f.dVar30) <= (DAT_0012ce08))) != 0))) != 0))) != 0))) != 0) { return 176 } else { return 77 }
        case 178: return 28
        case 179: if ((b(((b((1.2) < (f.dVar34))) != 0) && ((b((7.0) < (f.param_22))) != 0))) != 0) { return 178 } else { return 62 }
        case 180: return 36
        case 181: if ((b(((b((f.dVar39) <= (4.3))) != 0) || ((b((f.param_19) <= (8.0))) != 0))) != 0) { return 180 } else { return 179 }
        case 182: if ((b(((b(((b(((b((f.param_29) <= (5.0))) != 0) || ((b(((b(((b((f.dVar48) <= (0.6))) != 0) && ((b((f.dVar34) <= (0.6))) != 0))) != 0) && ((b((f.dVar30) <= (0.6))) != 0))) != 0))) != 0) || ((b(((b(((b((3.9) <= (f.dVar40))) != 0) && ((b((3.9) <= (f.dVar43))) != 0))) != 0) && ((b((3.9) <= (f.dVar44))) != 0))) != 0))) != 0) || ((b(((b(((b((f.dVar39) <= (4.1))) != 0) && ((b(((b((f.dVar39) <= (DAT_0012cdf8))) != 0) || ((b((f.param_23) <= (8.0))) != 0))) != 0))) != 0) || ((b((f.param_20) <= (60.0))) != 0))) != 0))) != 0) { return 177 } else { return 181 }
        case 183: return 31
        case 184: if ((b(((b(((b(((b((f.dVar43) < (2.8))) != 0) && ((b((15.0) < (f.param_21))) != 0))) != 0) && ((b((DAT_0012cca8) < (f.dVar24))) != 0))) != 0) && ((b((8.0) < (f.param_22))) != 0))) != 0) { return 183 } else { return 182 }
        case 185: return 27
        case 186: return 36
        case 187: if ((b(((b(((b(((b((f.dVar39) < (4.3))) != 0) && ((b((f.dVar40) < (2.8))) != 0))) != 0) && ((b((f.param_19) < (11.0))) != 0))) != 0) || ((b(((b((f.fVar31) < (3.8))) != 0) && ((b((f.fVar13) < (3.8))) != 0))) != 0))) != 0) { return 186 } else { return 185 }
        case 188: f.result = f32(f32(f.dVar51)); return C_DONE
        case 189: if ((b((f.param_16) <= (3.5))) != 0) { return 32 } else { return 187 }
        case 190: if ((b((f.dVar43) < (2.8))) != 0) { return 31 } else { return 182 }
        case 191: if ((b((f.dVar39) <= (3.3))) != 0) { return 184 } else { return 190 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep6(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 192: if ((b((48.0) < (f.param_20))) != 0) { return 191 } else { return 182 }
        case 193: return 36
        case 194: if ((b(((b((8.5) < (f.param_21))) != 0) && ((b(((b((f.dVar43) < (DAT_0012cde0))) != 0) && ((b(((b((7.0) < (f.param_22))) != 0) || ((b((7.0) < (f.param_23))) != 0))) != 0))) != 0))) != 0) { return 193 } else { return 192 }
        case 195: return 27
        case 196: return 36
        case 197: if ((b(((b((f.param_3) < (3.0))) != 0) && ((b((f.param_5) < (3.0))) != 0))) != 0) { return 196 } else { return 195 }
        case 198: if ((b(((b((8.5) < (f.param_21))) != 0) && ((b(((b(((b(((b((6.0) < (f.param_22))) != 0) && ((b((f.dVar43) < (3.3))) != 0))) != 0) && ((b((6.0) < (f.param_23))) != 0))) != 0) && ((b(((b((2.0) < (((((f.param_10) - (f.param_4))) / (f.fVar42))))) != 0) || ((b((DAT_0012ccb8) < (f.dVar24))) != 0))) != 0))) != 0))) != 0) { return 197 } else { return 194 }
        case 199: if ((b(((b((3.0) < (f.param_16))) != 0) && ((b((72.0) < (f.param_20))) != 0))) != 0) { return 198 } else { return 192 }
        case 200: if ((b(((b(((b(((b((f.dVar39) <= (DAT_0012cca0))) != 0) || ((b((f.param_20) <= (60.0))) != 0))) != 0) || ((b(((b(((b((3.5) <= (f.param_3))) != 0) && ((b((3.5) <= (f.param_4))) != 0))) != 0) && ((b((3.5) <= (f.param_5))) != 0))) != 0))) != 0) || ((b(((b(((b((0.25) <= (f.fVar37))) != 0) || ((b((10.0) <= (f.param_19))) != 0))) != 0) || ((b(((b((f.dVar28) <= (6.8))) != 0) || ((b((f.dVar26) <= (6.8))) != 0))) != 0))) != 0))) != 0) { return 199 } else { return 61 }
        case 201: if ((b(((b((f.dVar39) <= (3.9))) != 0) || ((b(((b(((b((f.param_20) <= (60.0))) != 0) || ((b(((b(((b((DAT_0012cde0) <= (f.dVar40))) != 0) && ((b((DAT_0012cde0) <= (f.dVar43))) != 0))) != 0) && ((b((DAT_0012cde0) <= (f.dVar44))) != 0))) != 0))) != 0) || ((b((0.25) <= (f.fVar37))) != 0))) != 0))) != 0) { return 200 } else { return 61 }
        case 202: return 37
        case 203: return 36
        case 204: if ((b(((b((DAT_0012ce18) <= (f.dVar40))) != 0) || ((b((3.5) <= (f.fVar13))) != 0))) != 0) { return 203 } else { return 202 }
        case 205: f.result = f32(f.fVar38); return C_DONE
        case 206: if ((b((f.fVar37) <= (0.35))) != 0) { return 205 } else { return 204 }
        case 207: if ((b(((b(((b(((b(((b((f.dVar39) < (DAT_0012cde0))) != 0) && ((b((f.dVar44) < (DAT_0012cde0))) != 0))) != 0) && ((b((f.dVar40) < (DAT_0012cde0))) != 0))) != 0) && ((b(((b((f.dVar43) < (DAT_0012cde0))) != 0) && ((b((f.param_19) < (11.0))) != 0))) != 0))) != 0) && ((b(((b((54.0) < (f.param_20))) != 0) || ((b((((f.dVar52) + (f.param_2))) < (3.9))) != 0))) != 0))) != 0) { return 206 } else { return 201 }
        case 208: f.dVar52 = ((f.dVar50) * (0.5)); return 207
        case 209: if ((b(((b((DAT_0012ce18) <= (f.dVar40))) != 0) || ((b(((b((DAT_0012ce18) <= (f.dVar43))) != 0) || ((b((DAT_0012ce18) <= (f.dVar44))) != 0))) != 0))) != 0) { return 208 } else { return 58 }
        case 210: return 32
        case 211: if ((b(((b((12.0) < (f.param_19))) != 0) && ((b((f.param_23) < (8.0))) != 0))) != 0) { return 210 } else { return 38 }
        case 212: return 27
        case 213: if ((b(((b(((b((DAT_0012cca8) <= (f.dVar43))) != 0) && ((b(((b((DAT_0012cca8) <= (f.dVar40))) != 0) && ((b((DAT_0012cca8) <= (f.dVar44))) != 0))) != 0))) != 0) && ((b((2.8) <= (f.dVar39))) != 0))) != 0) { return 212 } else { return 211 }
        case 214: if ((b(((b(((b(((b((42.0) <= (f.param_20))) != 0) || ((b((f.fVar42) <= (2.0))) != 0))) != 0) || ((b((f.fVar38) <= (0.5))) != 0))) != 0) || ((b(((b((f.param_16) <= (3.0))) != 0) && ((b(((b((f.dVar39) <= (2.4))) != 0) || ((b((f.fVar42) <= (3.0))) != 0))) != 0))) != 0))) != 0) { return 209 } else { return 213 }
        case 215: if ((b(((b(((b(((b(((b((f.param_22) <= (7.0))) != 0) || ((b((0.3) <= (abs(((f.param_23) - (f.param_22)))))) != 0))) != 0) || ((b((f.param_16) <= (3.0))) != 0))) != 0) || ((b(((b(((b((f.fVar42) <= (1.0))) != 0) || ((b((3.5) <= (f.param_16))) != 0))) != 0) || ((b((12.0) <= (f.param_19))) != 0))) != 0))) != 0) && ((b(((b(((b((f.fVar13) <= (5.0))) != 0) || ((b((4.1) <= (f.dVar40))) != 0))) != 0) || ((b((f.dVar50) <= (DAT_0012ce08))) != 0))) != 0))) != 0) { return 214 } else { return 38 }
        case 216: return 34
        case 217: f.bVar2 = b((b((f.dVar43) < (DAT_0012ce18))) != 0); return 216
        case 218: if ((b(((f.bVar4) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar43)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ce18)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 217 } else { return 216 }
        case 219: f.bVar2 = b((0) != 0); return 218
        case 220: f.bVar4 = b((b((f.dVar40) < (DAT_0012ce18))) != 0); return 219
        case 221: if ((b(((f.bVar2) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar4 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar40)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ce18)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 220 } else { return 219 }
        case 222: f.bVar4 = b((0) != 0); return 221
        case 223: f.bVar2 = b((b((f.fVar13) < (3.5))) != 0); return 222
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep7(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 224: if ((b(((b((f.fVar31) < (3.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar13)).isNaN)) != 0)) })()) != 0))) != 0) { return 223 } else { return 222 }
        case 225: f.bVar2 = b((0) != 0); return 224
        case 226: if ((b(((b((f.param_16) < (3.5))) != 0) && ((b((((f.dVar51) + (f.dVar40))) < (3.5))) != 0))) != 0) { return 225 } else { return 215 }
        case 227: f.dVar51 = ((f.dVar50) * (0.75)); return 226
        case 228: return 30
        case 229: f.fVar31 = f32(0.75); return 228
        case 230: f.bVar2 = b((b((f.dVar43) < (DAT_0012ce18))) != 0); return 229
        case 231: if ((b(((f.bVar4) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar43)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ce18)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 230 } else { return 229 }
        case 232: f.bVar2 = b((0) != 0); return 231
        case 233: f.bVar4 = b((b((f.dVar40) < (DAT_0012ce18))) != 0); return 232
        case 234: if ((b(((f.bVar2) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar4 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar40)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ce18)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 233 } else { return 232 }
        case 235: f.bVar4 = b((0) != 0); return 234
        case 236: f.bVar2 = b((b((f.fVar13) < (3.5))) != 0); return 235
        case 237: if ((b(((b((f.fVar31) < (3.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar13)).isNaN)) != 0)) })()) != 0))) != 0) { return 236 } else { return 235 }
        case 238: f.bVar2 = b((0) != 0); return 237
        case 239: f.result = f32(f.fVar38); return C_DONE
        case 240: if ((b((f.dVar39) < (2.8))) != 0) { return 239 } else { return 238 }
        case 241: if ((b(((b((f.fVar13) < (3.9))) != 0) && ((b(((b((f.fVar31) < (3.9))) != 0) && ((b((((f.fVar38) + (f.param_5))) < (3.9))) != 0))) != 0))) != 0) { return 240 } else { return 227 }
        case 242: if ((b(((b(((b((DAT_0012cca8) <= (f.dVar44))) != 0) || ((b(((b(((b((DAT_0012cca8) <= (f.dVar40))) != 0) || ((b((f.param_22) <= (7.5))) != 0))) != 0) || ((b((f.param_23) <= (7.5))) != 0))) != 0))) != 0) || ((b(((b((DAT_0012cca8) <= (f.dVar43))) != 0) || ((b((f.fVar38) <= (2.0))) != 0))) != 0))) != 0) { return 241 } else { return 38 }
        case 243: return 27
        case 244: if ((b((4.5) <= (f.fVar13))) != 0) { return 243 } else { return 38 }
        case 245: if ((b(((b(((b(((b((3.9) <= (f.dVar40))) != 0) || ((b(((b((2.8) <= (f.dVar44))) != 0) || ((b((f.fVar22) <= (DAT_0012ce08))) != 0))) != 0))) != 0) || ((b((3.5) <= (f.param_16))) != 0))) != 0) || ((b(((b((f.param_23) <= (7.0))) != 0) || ((b((f.fVar13) <= (3.8))) != 0))) != 0))) != 0) { return 242 } else { return 244 }
        case 246: return 27
        case 247: if ((b(((b((4.5) <= (f.fVar13))) != 0) || ((b((f.dVar40) < (3.3))) != 0))) != 0) { return 246 } else { return 38 }
        case 248: if ((b(((b(((b(((b(((b((3.9) <= (f.dVar40))) != 0) || ((b((2.8) <= (f.dVar43))) != 0))) != 0) || ((b((f.fVar11) <= (DAT_0012ce08))) != 0))) != 0) || ((b((3.5) <= (f.param_16))) != 0))) != 0) || ((b(((b((f.param_23) <= (7.0))) != 0) || ((b((f.fVar13) <= (3.8))) != 0))) != 0))) != 0) { return 245 } else { return 247 }
        case 249: f.result = f32(f.fVar38); return C_DONE
        case 250: if ((b((((((f.dVar50) + (0.3))) - (f.param_15))) <= (0.5))) != 0) { return 249 } else { return 248 }
        case 251: f.result = f32(f.fVar38); return C_DONE
        case 252: if ((b((f.param_14) < (0x241))) != 0) { return 251 } else { return 250 }
        case 253: f.result = f32(f.fVar38); return C_DONE
        case 254: if ((b((1) < (f.bVar8))) != 0) { return 253 } else { return 252 }
        case 255: f.result = f32(((f.fVar38) * (f.fVar31))); return C_DONE
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep8(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 256: f.result = f32(f.fVar38); return C_DONE
        case 257: if ((f.bVar2) != 0) { return 256 } else { return 255 }
        case 258: f.fVar31 = f32(0.5); return 30
        case 259: f.bVar2 = b((b((f.dVar40) < (2.8))) != 0); return 29
        case 260: if ((b(((b(((b(!((f.bVar5) != 0))) != 0) && ((b((f.bVar3) == (f.bVar7))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar40)).isNaN)) != 0)) })()) != 0))) != 0) { return 259 } else { return 29 }
        case 261: f.bVar2 = b((0) != 0); return 260
        case 262: f.bVar7 = b((0) != 0); return 261
        case 263: f.bVar5 = b((b((f.param_4) == (f.param_3))) != 0); return 262
        case 264: f.bVar3 = b((b((f.param_4) < (f.param_3))) != 0); return 263
        case 265: if ((b(((b(!((b(((f.param_4)).isNaN)) != 0))) != 0) && ((b(!((b(((f.param_3)).isNaN)) != 0))) != 0))) != 0) { return 264 } else { return 261 }
        case 266: f.bVar7 = b((1) != 0); return 265
        case 267: f.bVar5 = b((0) != 0); return 266
        case 268: f.bVar3 = b((0) != 0); return 267
        case 269: if ((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) { return 268 } else { return 261 }
        case 270: f.bVar7 = b((0) != 0); return 269
        case 271: f.bVar5 = b((1) != 0); return 270
        case 272: f.bVar3 = b((0) != 0); return 271
        case 273: f.bVar6 = b((0) != 0); return 272
        case 274: f.bVar4 = b((b((f.param_5) == (f.param_4))) != 0); return 273
        case 275: f.bVar2 = b((b((f.param_5) < (f.param_4))) != 0); return 274
        case 276: if ((b(((b(!((b(((f.param_5)).isNaN)) != 0))) != 0) && ((b(!((b(((f.param_4)).isNaN)) != 0))) != 0))) != 0) { return 275 } else { return 272 }
        case 277: f.bVar6 = b((1) != 0); return 276
        case 278: f.bVar4 = b((0) != 0); return 277
        case 279: f.bVar2 = b((0) != 0); return 278
        case 280: if ((b((f.fVar13) < (3.5))) != 0) { return 279 } else { return 272 }
        case 281: f.bVar6 = b((0) != 0); return 280
        case 282: f.bVar4 = b((1) != 0); return 281
        case 283: f.bVar2 = b((0) != 0); return 282
        case 284: if ((b(((b(((b(((b((3.5) < (f.param_16))) != 0) && ((b((48.0) <= (f.param_20))) != 0))) != 0) && ((b(((b((f.dVar40) < (DAT_0012cde0))) != 0) || ((b(((b((f.dVar43) < (DAT_0012cde0))) != 0) || ((b((f.dVar44) < (DAT_0012cde0))) != 0))) != 0))) != 0))) != 0) && ((b(((b((8.5) < (f.param_21))) != 0) && ((b(((b((6.0) < (f.param_22))) != 0) || ((b(((b((6.0) < (f.param_23))) != 0) && ((b(((b((1.0) < (f.fVar20))) != 0) || ((b((1.0) < (f.fVar19))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 283 } else { return 254 }
        case 285: return 26
        case 286: if ((b(((b(((b(((b((f.param_20) < (45.0))) != 0) && ((b((f.param_16) < (2.5))) != 0))) != 0) && ((b(((b((2.0) < (f.param_16))) != 0) && ((b(((b((0.5) < (f.fVar42))) != 0) && ((b((1.0) < (f.fVar38))) != 0))) != 0))) != 0))) != 0) && ((b(((b((9.0) < (f.param_22))) != 0) || ((b((9.0) < (f.param_23))) != 0))) != 0))) != 0) { return 285 } else { return 284 }
        case 287: return 39
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep9(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 288: f.fVar31 = f32(0.0); return 287
        case 289: return 38
        case 290: if ((b((1.5) <= (f.param_3))) != 0) { return 289 } else { return 28 }
        case 291: if ((b(((b(((b(((b((f.param_20) < (42.0))) != 0) && ((b(((b((0.85) < (f.dVar24))) != 0) && ((b((10.0) < (f.param_23))) != 0))) != 0))) != 0) && ((b((f.param_16) < (3.0))) != 0))) != 0) && ((b(((b(((b((10.0) < (f.param_22))) != 0) && ((b((2.0) < (f.param_16))) != 0))) != 0) && ((b((0.5) < (f.fVar38))) != 0))) != 0))) != 0) { return 290 } else { return 286 }
        case 292: if ((b(((b(((b(((b((DAT_0012cde8) < (f.dVar39))) != 0) && ((b((2.5) < (f.fVar42))) != 0))) != 0) && ((b(((b((f.param_20) < (42.0))) != 0) && ((b(((b((0.3) < (f.dVar50))) != 0) && ((b(((b((9.0) < (f.param_22))) != 0) || ((b((9.0) < (f.param_23))) != 0))) != 0))) != 0))) != 0))) != 0) || ((b(((b((f.param_20) < (39.0))) != 0) && ((b(((b(((b(((b((DAT_0012ce38) < (f.dVar24))) != 0) && ((b((0.3) < (f.dVar50))) != 0))) != 0) && ((b((f.dVar39) < (DAT_0012cdf8))) != 0))) != 0) && ((b(((b((DAT_0012cde8) < (f.dVar39))) != 0) && ((b((7.0) < (f.param_22))) != 0))) != 0))) != 0))) != 0))) != 0) { return 26 } else { return 291 }
        case 293: return 38
        case 294: if ((b(((b(((b(((b(((b((f.param_20) < (48.0))) != 0) && ((b((f.param_16) < (4.5))) != 0))) != 0) && ((b((7.0) < (f.param_23))) != 0))) != 0) && ((b(((b((f.param_30) < (60.0))) != 0) && ((b((f.param_29) < (4.6))) != 0))) != 0))) != 0) && ((b(((b((3.0) < (f.param_16))) != 0) && ((b((DAT_0012ce08) < (f.dVar50))) != 0))) != 0))) != 0) { return 293 } else { return 292 }
        case 295: return 27
        case 296: return 23
        case 297: if ((b(((b((DAT_0012cde0) <= (f.dVar39))) != 0) || ((b(((b((f.dVar40) <= (2.4))) != 0) || ((b((f.dVar24) <= (1.2))) != 0))) != 0))) != 0) { return 296 } else { return 295 }
        case 298: f.result = f32(((f.fVar38) * (0.5))); return C_DONE
        case 299: return 24
        case 300: if ((b(((b((((f.dVar50) + (f.dVar40))) < (3.5))) != 0) && ((b((((f.dVar50) + (f.dVar43))) < (3.9))) != 0))) != 0) { return 299 } else { return 23 }
        case 301: f.dVar50 = ((f.dVar50) * (0.75)); return 300
        case 302: f.result = f32(f.fVar38); return C_DONE
        case 303: if ((b(((b((f.fVar13) < (3.9))) != 0) && ((b(((b((42.0) < (f.param_20))) != 0) && ((b((f.fVar31) < (3.9))) != 0))) != 0))) != 0) { return 302 } else { return 301 }
        case 304: if ((b(((b((f.dVar40) < (2.8))) != 0) || ((b((f.dVar43) < (2.8))) != 0))) != 0) { return 303 } else { return 297 }
        case 305: return 24
        case 306: f.result = f32(((f.fVar38) * (0.5))); return C_DONE
        case 307: if ((b(((b(((b((3.9) <= (((f.dVar50) + (f.dVar44))))) != 0) || ((b((3.9) <= (((f.dVar50) + (f.dVar40))))) != 0))) != 0) || ((b((3.9) <= (((f.dVar50) + (f.dVar43))))) != 0))) != 0) { return 306 } else { return 305 }
        case 308: f.dVar50 = ((f.dVar50) * (0.75)); return 307
        case 309: if ((b(((b(((b((DAT_0012cde0) <= (f.dVar39))) != 0) || ((b((f.dVar40) <= (2.4))) != 0))) != 0) || ((b((f.dVar24) <= (1.2))) != 0))) != 0) { return 308 } else { return 295 }
        case 310: return 39
        case 311: f.fVar31 = f32(0.75); return 310
        case 312: f.result = f32(f32(f.dVar50)); return C_DONE
        case 313: if ((b(((b(((b((3.9) <= (((f.dVar50) + (f.dVar44))))) != 0) || ((b((3.5) <= (((f.dVar50) + (f.dVar40))))) != 0))) != 0) || ((b((3.9) <= (((f.dVar50) + (f.dVar43))))) != 0))) != 0) { return 24 } else { return 311 }
        case 314: f.result = f32(f.fVar38); return C_DONE
        case 315: if ((b(((b(((b((((f.dVar50) + (f.dVar44))) < (DAT_0012cde0))) != 0) && ((b((((f.dVar50) + (f.dVar40))) < (3.0))) != 0))) != 0) && ((b((((f.dVar50) + (f.dVar43))) < (DAT_0012cde0))) != 0))) != 0) { return 314 } else { return 313 }
        case 316: f.dVar50 = ((f.dVar50) * (0.5)); return 315
        case 317: if ((b(((b(((b((f.param_3) < (2.5))) != 0) || ((b((f.param_4) < (2.5))) != 0))) != 0) || ((b((f.param_5) < (2.5))) != 0))) != 0) { return 316 } else { return 309 }
        case 318: if ((b((f.param_14) < (0x240))) != 0) { return 304 } else { return 317 }
        case 319: return 25
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep10(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 320: if ((b(((b(((b(((b((60.0) <= (f.param_30))) != 0) || ((b(((b((10.0) <= (f.param_19))) != 0) && ((b((54.0) <= (f.param_30))) != 0))) != 0))) != 0) || ((b((f.dVar39) <= (DAT_0012ce10))) != 0))) != 0) || ((b((f.dVar50) <= (DAT_0012ccb8))) != 0))) != 0) { return 319 } else { return 318 }
        case 321: if ((b(((b((f.dVar39) < (3.9))) != 0) && ((b((6.5) < (f.param_23))) != 0))) != 0) { return 320 } else { return 25 }
        case 322: return 38
        case 323: return 24
        case 324: if ((b(((b((48.0) < (f.param_20))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar50 = ((f.dVar50) * (0.75)); return ((f.dVar50) * (0.75)) })(); return b((((f.dVar50) + (f.dVar40))) < (3.9)) })()) != 0))) != 0) { return 323 } else { return 322 }
        case 325: f.result = f32(f.fVar38); return C_DONE
        case 326: if ((b((f.fVar13) <= (3.5))) != 0) { return 325 } else { return 324 }
        case 327: f.result = f32(f.fVar38); return C_DONE
        case 328: if ((b(((b((f.param_22) <= (7.0))) != 0) && ((b((f.param_23) <= (7.0))) != 0))) != 0) { return 327 } else { return 326 }
        case 329: f.result = f32(f.fVar38); return C_DONE
        case 330: if ((b((f.dVar24) <= (DAT_0012cc80))) != 0) { return 329 } else { return 328 }
        case 331: f.result = f32(f.fVar38); return C_DONE
        case 332: if ((b(((b((3.9) <= (f.dVar43))) != 0) && ((b(((b(((b((3.9) <= (f.dVar40))) != 0) && ((b((DAT_0012cde0) <= (f.dVar39))) != 0))) != 0) && ((b((DAT_0012cca0) <= (f.dVar39))) != 0))) != 0))) != 0) { return 331 } else { return 330 }
        case 333: if ((b(((b((0x59f) < (f.param_14))) != 0) || ((b(((b(((b(((b((3.9) <= (f.dVar43))) != 0) && ((b((3.9) <= (f.dVar40))) != 0))) != 0) && ((b(((b((DAT_0012cde0) <= (f.dVar39))) != 0) && ((b((DAT_0012cca0) <= (f.dVar39))) != 0))) != 0))) != 0) || ((b(((b(((b((f.param_22) <= (7.0))) != 0) && ((b((f.param_23) <= (7.0))) != 0))) != 0) || ((b((f.fVar13) <= (3.0))) != 0))) != 0))) != 0))) != 0) { return 332 } else { return 322 }
        case 334: return 35
        case 335: f.fVar31 = f32(((f.fVar38) * (0.5))); return 334
        case 336: f.bVar3 = b((0) != 0); return 335
        case 337: f.bVar6 = b((b((f.dVar24) == (DAT_0012cc80))) != 0); return 336
        case 338: f.bVar2 = b((b((f.dVar24) < (DAT_0012cc80))) != 0); return 337
        case 339: if ((b(((b(!((b(((f.dVar24)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012cc80)).isNaN)) != 0))) != 0))) != 0) { return 338 } else { return 335 }
        case 340: f.bVar3 = b((1) != 0); return 339
        case 341: f.bVar6 = b((0) != 0); return 340
        case 342: f.bVar2 = b((0) != 0); return 341
        case 343: if ((b((f.param_20) < (42.0))) != 0) { return 342 } else { return 335 }
        case 344: f.bVar3 = b((0) != 0); return 343
        case 345: f.bVar6 = b((1) != 0); return 344
        case 346: f.bVar2 = b((0) != 0); return 345
        case 347: f.result = f32(f.fVar38); return C_DONE
        case 348: if ((b((f.fVar13) <= (3.5))) != 0) { return 347 } else { return 346 }
        case 349: f.result = f32(f.fVar38); return C_DONE
        case 350: if ((b(((b((f.param_22) <= (7.0))) != 0) && ((b((f.param_23) <= (7.0))) != 0))) != 0) { return 349 } else { return 348 }
        case 351: f.result = f32(f.fVar38); return C_DONE
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep11(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 352: if ((b(((b(((b(((b((3.9) <= (f.dVar43))) != 0) && ((b((3.9) <= (f.dVar40))) != 0))) != 0) && ((b((DAT_0012cde0) <= (f.dVar39))) != 0))) != 0) && ((b((DAT_0012cca0) <= (f.dVar39))) != 0))) != 0) { return 351 } else { return 350 }
        case 353: if ((b(((b(((b((f.dVar44) < (((f.param_11) - (f.param_5))))) != 0) || ((b((f.dVar44) < (((f.param_10) - (f.param_4))))) != 0))) != 0) || ((b((f.dVar44) < (((f.param_9) - (f.param_3))))) != 0))) != 0) { return 352 } else { return 333 }
        case 354: f.dVar44 = ((f.dVar24) + (0.75)); return 353
        case 355: if ((b(((b(((b(((b(((b((f.param_16) < (3.5))) != 0) && ((b((DAT_0012ce08) < (f.dVar50))) != 0))) != 0) && ((b((0x360) < (f.param_14))) != 0))) != 0) && ((b(((b((1.5) < (f.fVar42))) != 0) && ((b(((b((f.param_3) < (3.5))) != 0) || ((b((f.param_4) < (3.5))) != 0))) != 0))) != 0))) != 0) && ((b((3.9) < (f.fVar13))) != 0))) != 0) { return 354 } else { return 321 }
        case 356: return 25
        case 357: if ((b((60.0) <= (f.param_20))) != 0) { return 356 } else { return 355 }
        case 358: f.fVar31 = f32(((f.fVar38) + (f.param_4))); return 357
        case 359: f.fVar13 = f32(((f.fVar38) + (f.param_3))); return 358
        case 360: f.dVar24 = f.fVar42; return 359
        case 361: f.dVar50 = f.fVar38; return 360
        case 362: return 38
        case 363: return 35
        case 364: f.fVar31 = f32(((f.fVar38) * (0.5))); return 363
        case 365: f.bVar3 = b((0) != 0); return 364
        case 366: f.bVar6 = b((b((f.fVar42) == (0.5))) != 0); return 365
        case 367: f.bVar2 = b((b((f.fVar42) < (0.5))) != 0); return 366
        case 368: if ((b(!((b(((f.fVar42)).isNaN)) != 0))) != 0) { return 367 } else { return 364 }
        case 369: f.bVar3 = b((1) != 0); return 368
        case 370: f.bVar6 = b((0) != 0); return 369
        case 371: f.bVar2 = b((0) != 0); return 370
        case 372: if ((f.bVar4) != 0) { return 371 } else { return 364 }
        case 373: f.bVar3 = b((0) != 0); return 372
        case 374: f.bVar6 = b((1) != 0); return 373
        case 375: f.bVar2 = b((0) != 0); return 374
        case 376: f.bVar4 = b((b((f.dVar40) < (3.3))) != 0); return 375
        case 377: if ((b(((b(!((f.bVar2) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar4 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar40)).isNaN)) != 0)) })()) != 0))) != 0) { return 376 } else { return 375 }
        case 378: f.bVar4 = b((1) != 0); return 377
        case 379: f.bVar2 = b((b((f.dVar43) < (3.3))) != 0); return 378
        case 380: if ((b(((b((3.3) <= (f.dVar44))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar43)).isNaN)) != 0)) })()) != 0))) != 0) { return 379 } else { return 378 }
        case 381: f.bVar2 = b((1) != 0); return 380
        case 382: f.result = f32(f.fVar38); return C_DONE
        case 383: if ((b(((b(((b((f.fVar10) <= (DAT_0012ce08))) != 0) && ((b((abs(((f.param_5) - (f.param_3)))) <= (DAT_0012ce08))) != 0))) != 0) && ((b((f.fVar21) <= (DAT_0012ce08))) != 0))) != 0) { return 382 } else { return 381 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep12(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 384: f.result = f32(((f.fVar38) * (0.5))); return C_DONE
        case 385: if ((b(((b(((b((f.fVar15) < (0.0))) != 0) || ((b((f.fVar13) < (0.0))) != 0))) != 0) || ((b((f.fVar14) < (0.0))) != 0))) != 0) { return 384 } else { return 383 }
        case 386: f.result = f32(f.fVar38); return C_DONE
        case 387: if ((b(((b(((b((f.param_6) < (f.param_7))) != 0) && ((b((f.param_7) < (f.param_8))) != 0))) != 0) && ((b(((b((0.0) < (f.fVar16))) != 0) && ((b(((b((0.0) < (f.fVar17))) != 0) && ((b((0.0) < (f.fVar18))) != 0))) != 0))) != 0))) != 0) { return 386 } else { return 385 }
        case 388: f.result = f32(f.fVar38); return C_DONE
        case 389: if ((b(((b(((b((6.0) < (f.param_3))) != 0) && ((b((6.0) < (f.param_4))) != 0))) != 0) && ((b((6.0) < (f.param_5))) != 0))) != 0) { return 388 } else { return 387 }
        case 390: if ((b(((b(((b((0.0) < (f.fVar15))) != 0) && ((b((0.0) < (f.fVar13))) != 0))) != 0) && ((b((0.0) < (f.fVar14))) != 0))) != 0) { return 389 } else { return 362 }
        case 391: if ((b(((b(((b(((b((1.0) < (f.fVar38))) != 0) && ((b((f.dVar40) < (3.9))) != 0))) != 0) && ((b((f.param_20) < (48.0))) != 0))) != 0) && ((b(((b(((b((4.5) < (f.param_16))) != 0) && ((b(((b((DAT_0012ce08) < (f.dVar48))) != 0) || ((b(((b((DAT_0012ce08) < (f.dVar34))) != 0) || ((b((DAT_0012ce08) < (f.dVar30))) != 0))) != 0))) != 0))) != 0) && ((b(((b((0x240) < (f.param_14))) != 0) && ((b((3.5) < (f.fVar35))) != 0))) != 0))) != 0))) != 0) { return 390 } else { return 361 }
        case 392: return 22
        case 393: return 21
        case 394: if ((b(((b((4.5) <= (f.fVar31))) != 0) && ((b((3.9) <= (((((f.dVar50) * (0.5))) + (f.dVar40))))) != 0))) != 0) { return 393 } else { return 392 }
        case 395: if ((b(((b(((b((f.dVar40) < (3.9))) != 0) && ((b(((b(((b((f.dVar44) < (2.8))) != 0) && ((b((DAT_0012ce08) < (f.fVar22))) != 0))) != 0) && ((b(((b((f.param_16) < (3.5))) != 0) && ((b((7.0) < (f.param_23))) != 0))) != 0))) != 0))) != 0) && ((b(((b((3.8) < (f.fVar31))) != 0) || ((b(((b((1.5) < (f.fVar42))) != 0) && ((b((3.5) < (f.fVar31))) != 0))) != 0))) != 0))) != 0) { return 394 } else { return 391 }
        case 396: f.fVar38 = f32(((f.fVar38) * (f.fVar31))); return 391
        case 397: f.fVar31 = f32(0.25); return 396
        case 398: f.fVar31 = f32(0.5); return 396
        case 399: if ((b(((b(((b((4.5) <= (f.fVar31))) != 0) && ((b((3.9) <= (((((f.dVar50) * (0.5))) + (f.dVar40))))) != 0))) != 0) || ((b(((b((f.dVar40) < (3.3))) != 0) && ((b((3.9) < (((((f.dVar50) * (0.5))) + (f.dVar40))))) != 0))) != 0))) != 0) { return 21 } else { return 22 }
        case 400: if ((b(((b(((b(((b(((b(((b((3.9) <= (f.dVar40))) != 0) || ((b((2.8) <= (f.dVar43))) != 0))) != 0) || ((b((f.fVar11) <= (DAT_0012ce08))) != 0))) != 0) || ((b((3.5) <= (f.param_16))) != 0))) != 0) || ((b((f.param_23) <= (7.0))) != 0))) != 0) || ((b(((b((f.fVar31) <= (3.8))) != 0) && ((b(((b((f.fVar42) <= (1.5))) != 0) || ((b((f.fVar31) <= (3.5))) != 0))) != 0))) != 0))) != 0) { return 395 } else { return 399 }
        case 401: f.dVar50 = f.fVar38; return 400
        case 402: f.fVar31 = f32(((f.fVar38) + (f.param_3))); return 401
        case 403: f.bVar8 = 1; return 20
        case 404: f.bVar8 = 1; return 20
        case 405: if ((b(((b(!((f.bVar5) != 0))) != 0) && ((b((f.bVar3) == (f.bVar7))) != 0))) != 0) { return 404 } else { return 20 }
        case 406: f.bVar7 = b((0) != 0); return 405
        case 407: f.bVar5 = b((b((f.fVar42) == (1.0))) != 0); return 406
        case 408: f.bVar3 = b((b((f.fVar42) < (1.0))) != 0); return 407
        case 409: if ((b(!((b(((f.fVar42)).isNaN)) != 0))) != 0) { return 408 } else { return 405 }
        case 410: f.bVar7 = b((1) != 0); return 409
        case 411: f.bVar5 = b((0) != 0); return 410
        case 412: f.bVar3 = b((0) != 0); return 411
        case 413: if ((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) { return 412 } else { return 405 }
        case 414: f.bVar7 = b((0) != 0); return 413
        case 415: f.bVar5 = b((1) != 0); return 414
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep13(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 416: f.bVar3 = b((0) != 0); return 415
        case 417: f.bVar6 = b((0) != 0); return 416
        case 418: f.bVar4 = b((b((f.param_19) == (10.0))) != 0); return 417
        case 419: f.bVar2 = b((b((f.param_19) < (10.0))) != 0); return 418
        case 420: if ((b(!((b(((f.param_19)).isNaN)) != 0))) != 0) { return 419 } else { return 416 }
        case 421: f.bVar6 = b((1) != 0); return 420
        case 422: f.bVar4 = b((0) != 0); return 421
        case 423: f.bVar2 = b((0) != 0); return 422
        case 424: if ((b((6.5) < (f.param_23))) != 0) { return 423 } else { return 416 }
        case 425: f.bVar6 = b((0) != 0); return 424
        case 426: f.bVar4 = b((1) != 0); return 425
        case 427: f.bVar2 = b((0) != 0); return 426
        case 428: if ((b(((b(((b(((b(((b((f.param_3) < (3.5))) != 0) && ((b((3.9) < (f.dVar39))) != 0))) != 0) && ((b(((b((0.7) < (f.fVar10))) != 0) || ((b((0.7) < (f.fVar19))) != 0))) != 0))) != 0) && ((b(((b((0.35) < (f.fVar37))) != 0) && ((b((f.param_20) < (48.0))) != 0))) != 0))) != 0) && ((b((6.5) < (f.param_22))) != 0))) != 0) { return 427 } else { return 20 }
        case 429: return 20
        case 430: if ((b((f.bVar8) < (2))) != 0) { return 429 } else { return 428 }
        case 431: return 19
        case 432: if ((b(((b(((b((2.5) < (f.param_3))) != 0) && ((b((DAT_0012ce30) < (f.dVar26))) != 0))) != 0) && ((b((6.0) < (f.param_23))) != 0))) != 0) { return 431 } else { return 428 }
        case 433: if ((b(((b(((b(((b((f.param_16) <= (4.0))) != 0) || ((b((f.bVar8) < (2))) != 0))) != 0) || ((b(((b((DAT_0012cde0) <= (f.dVar40))) != 0) && ((b(((b((DAT_0012cde0) <= (f.dVar43))) != 0) && ((b((DAT_0012cde0) <= (f.dVar44))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b((f.fVar10) <= (DAT_0012ce08))) != 0) && ((b((f.fVar19) <= (DAT_0012ce08))) != 0))) != 0) || ((b(((b((DAT_0012cdf0) <= (f.fVar37))) != 0) || ((b((f.param_20) <= (60.0))) != 0))) != 0))) != 0))) != 0) { return 430 } else { return 432 }
        case 434: if ((b(((b(((b(((b((f.dVar40) < (3.9))) != 0) && ((b((1) < (f.bVar8))) != 0))) != 0) && ((b(((b(((b((0.7) < (f.fVar11))) != 0) && ((b(((b(((b((f.param_4) < (2.5))) != 0) && ((b((0.7) < (f.fVar32))) != 0))) != 0) && ((b((f.dVar39) < (DAT_0012cdf8))) != 0))) != 0))) != 0) || ((b(((b(((b((0.7) < (f.fVar12))) != 0) && ((b((f.param_5) < (2.5))) != 0))) != 0) && ((b((0.7) < (f.fVar22))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b((f.param_3) < (3.0))) != 0) && ((b((1) < (f.bVar8))) != 0))) != 0) && ((b(((b((DAT_0012ce08) < (f.fVar20))) != 0) && ((b(((b(((b((f.param_4) < (2.5))) != 0) && ((b((DAT_0012ce08) < (((f.param_5) - (f.param_3))))) != 0))) != 0) && ((b((f.fVar21) < (0.7))) != 0))) != 0))) != 0))) != 0))) != 0) { return 19 } else { return 433 }
        case 435: f.bVar8 = ((f.bVar8) &+ (b(((b((f.fVar42) < (1.0))) != 0) && ((b(((b((f.dVar39) < (3.3))) != 0) && ((b(((b((60.0) < (f.param_20))) != 0) && ((b((f.param_21) < (12.0))) != 0))) != 0))) != 0)))); return 434
        case 436: f.bVar8 = 0; return 18
        case 437: f.bVar8 = 0; return 18
        case 438: if ((b(!((f.bVar2) != 0))) != 0) { return 437 } else { return 18 }
        case 439: f.bVar2 = b((b((f.fVar37) < (0.25))) != 0); return 438
        case 440: if ((b(((b((f.param_19) < (9.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar37)).isNaN)) != 0)) })()) != 0))) != 0) { return 439 } else { return 438 }
        case 441: f.bVar2 = b((0) != 0); return 440
        case 442: if ((b(((b(((b((DAT_0012ce20) < (f.dVar39))) != 0) && ((b(((b(((b((f.dVar39) < (DAT_0012cdf8))) != 0) && ((b((4.0) < (f.fVar35))) != 0))) != 0) && ((b(((b(((b((f.param_3) < (2.5))) != 0) || ((b((f.param_4) < (2.5))) != 0))) != 0) || ((b((f.param_5) < (2.5))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b((60.0) < (f.param_20))) != 0) && ((b((f.fVar42) < (1.2))) != 0))) != 0) && ((b((6.3) < (f.dVar28))) != 0))) != 0))) != 0) { return 441 } else { return 18 }
        case 443: f.bVar8 = f.bVar9; return 442
        case 444: return 17
        case 445: if ((b(((b(((b((f.param_16) < (3.0))) != 0) && ((b((f.dVar39) < (2.8))) != 0))) != 0) && ((b((1.2) < (f.fVar42))) != 0))) != 0) { return 444 } else { return 443 }
        case 446: return 18
        case 447: if ((b(((b((f.dVar40) < (2.8))) != 0) || ((b((f.dVar43) < (2.8))) != 0))) != 0) { return 446 } else { return 443 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep14(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 448: f.bVar8 = 0; return 447
        case 449: if ((b((f.param_16) < (3.0))) != 0) { return 17 } else { return 443 }
        case 450: if ((b((f.fVar42) <= (1.5))) != 0) { return 445 } else { return 449 }
        case 451: if ((b(((b(((b((60.0) < (f.param_20))) != 0) && ((b((6.5) < (f.param_22))) != 0))) != 0) && ((b((f.param_30) < (48.0))) != 0))) != 0) { return 450 } else { return 443 }
        case 452: if ((b(((b(((b((f.param_4) < (2.5))) != 0) && ((b((((abs(((f.param_3) - (f.param_5)))) + (DAT_0012ce28))) < (f.fVar19))) != 0))) != 0) || ((b(((b(((b((f.param_5) < (2.5))) != 0) && ((b((((f.fVar10) + (DAT_0012ce28))) < (f.fVar21))) != 0))) != 0) || ((b(((b((f.param_3) < (2.5))) != 0) && ((b((((f.fVar19) + (DAT_0012ce28))) < (abs(((f.param_3) - (f.param_4)))))) != 0))) != 0))) != 0))) != 0) { return 436 } else { return 451 }
        case 453: if ((b((1) < (f.bVar9))) != 0) { return 452 } else { return 18 }
        case 454: f.bVar8 = f.bVar9; return 453
        case 455: f.bVar9 = ((f.bVar9) &+ (1)); return 454
        case 456: if ((b(((b(((b(((b(((b((f.param_5) < (3.5))) != 0) && ((b((0.3) < (f.dVar48))) != 0))) != 0) && ((b(((b((f.fVar42) <= (1.5))) != 0) || ((b(((b(((b((f.param_16) <= (2.5))) != 0) || ((b((2.8) <= (f.dVar44))) != 0))) != 0) || ((b((f.param_30) <= (60.0))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar26) <= (DAT_0012cd18))) != 0) || ((b(((b(((b(((b((3.0) <= (f.param_16))) != 0) || ((b((f.dVar28) <= (DAT_0012cd18))) != 0))) != 0) || ((b(((b((2.8) <= (f.dVar40))) != 0) || ((b((f.param_30) <= (60.0))) != 0))) != 0))) != 0) && ((b(((b(((b(((b(((b((DAT_0012ce00) <= (f.param_16))) != 0) || ((b((f.dVar28) <= (DAT_0012cd18))) != 0))) != 0) || ((b((2.4) <= (f.dVar44))) != 0))) != 0) || ((b((72.0) <= (f.param_20))) != 0))) != 0) || ((b(((b((f.param_30) <= (60.0))) != 0) && ((b(((b((DAT_0012ce18) <= (f.dVar44))) != 0) || ((b((f.param_22) <= (7.0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b((f.param_16) <= (3.3))) != 0) || ((b((f.param_23) <= (9.0))) != 0))) != 0) && ((b(((b(((b(((b(((b((f.param_16) <= (DAT_0012ce00))) != 0) || ((b((f.param_20) <= (54.0))) != 0))) != 0) || ((b((1.2) <= (f.fVar42))) != 0))) != 0) || ((b(((b((f.param_23) <= (7.0))) != 0) || ((b((DAT_0012ce20) <= (f.dVar44))) != 0))) != 0))) != 0) || ((b((f.param_30) <= (56.0))) != 0))) != 0))) != 0))) != 0) { return 455 } else { return 454 }
        case 457: f.dVar48 = f.fVar15; return 456
        case 458: f.bVar9 = ((f.bVar9) &+ (1)); return 457
        case 459: if ((b(((b(((b(((b(((b((f.param_4) < (3.5))) != 0) && ((b((0.3) < (f.dVar30))) != 0))) != 0) && ((b(((b((f.fVar42) <= (1.5))) != 0) || ((b(((b(((b((f.param_16) <= (2.5))) != 0) || ((b((2.8) <= (f.dVar43))) != 0))) != 0) || ((b((f.param_30) <= (60.0))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar26) <= (DAT_0012cd18))) != 0) || ((b(((b(((b(((b((3.0) < (f.param_16))) != 0) || ((b((f.dVar28) <= (DAT_0012cd18))) != 0))) != 0) || ((b(((b((2.8) <= (f.dVar40))) != 0) || ((b((f.param_30) <= (60.0))) != 0))) != 0))) != 0) && ((b(((b(((b((f.dVar28) <= (DAT_0012cd18))) != 0) || ((b((f.param_16) <= (3.0))) != 0))) != 0) || ((b(((b((DAT_0012ce00) <= (f.param_16))) != 0) || ((b(((b(((b((2.4) <= (f.dVar43))) != 0) || ((b((72.0) <= (f.param_20))) != 0))) != 0) || ((b(((b((f.param_30) <= (60.0))) != 0) && ((b(((b((DAT_0012ce18) <= (f.dVar43))) != 0) || ((b((f.param_22) <= (7.0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b((f.param_16) <= (3.3))) != 0) || ((b((f.param_23) <= (9.0))) != 0))) != 0) && ((b(((b(((b(((b(((b((f.param_16) <= (DAT_0012ce00))) != 0) || ((b((f.param_20) <= (54.0))) != 0))) != 0) || ((b((1.2) <= (f.fVar42))) != 0))) != 0) || ((b(((b((f.param_23) <= (7.0))) != 0) || ((b((DAT_0012ce20) <= (f.dVar43))) != 0))) != 0))) != 0) || ((b((f.param_30) <= (56.0))) != 0))) != 0))) != 0))) != 0) { return 458 } else { return 457 }
        case 460: f.dVar30 = f.fVar14; return 459
        case 461: f.bVar9 = 0; return 460
        case 462: f.bVar9 = 1; return 460
        case 463: if ((b(((b(((b(((b(((b((1.5) < (f.fVar42))) != 0) && ((b(((b(((b((2.5) < (f.param_16))) != 0) && ((b((f.dVar40) < (2.8))) != 0))) != 0) && ((b((60.0) < (f.param_30))) != 0))) != 0))) != 0) || ((b(((b((DAT_0012cd18) < (f.dVar26))) != 0) && ((b(((b(((b(((b((f.param_16) <= (3.0))) != 0) && ((b((DAT_0012cd18) < (f.dVar28))) != 0))) != 0) && ((b(((b((f.dVar40) < (2.8))) != 0) && ((b((60.0) < (f.param_30))) != 0))) != 0))) != 0) || ((b(((b(((b((DAT_0012cd18) < (f.dVar28))) != 0) && ((b((3.0) < (f.param_16))) != 0))) != 0) && ((b(((b((f.param_16) < (DAT_0012ce00))) != 0) && ((b(((b(((b((f.dVar40) < (2.4))) != 0) && ((b((f.param_20) < (72.0))) != 0))) != 0) && ((b(((b((60.0) < (f.param_30))) != 0) || ((b(((b((f.dVar40) < (DAT_0012ce18))) != 0) && ((b((7.0) < (f.param_22))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) || ((b(((b((3.3) < (f.param_16))) != 0) && ((b((9.0) < (f.param_23))) != 0))) != 0))) != 0) || ((b(((b(((b(((b(((b((DAT_0012ce00) < (f.param_16))) != 0) && ((b((54.0) < (f.param_20))) != 0))) != 0) && ((b((f.fVar42) < (1.2))) != 0))) != 0) && ((b(((b((7.0) < (f.param_23))) != 0) && ((b((f.dVar40) < (DAT_0012ce20))) != 0))) != 0))) != 0) && ((b((56.0) < (f.param_30))) != 0))) != 0))) != 0) { return 461 } else { return 462 }
        case 464: if ((b(((b((f.param_3) < (3.5))) != 0) && ((b((0.3) < (f.dVar34))) != 0))) != 0) { return 463 } else { return 460 }
        case 465: f.dVar28 = f.param_23; return 464
        case 466: f.dVar34 = f.fVar13; return 465
        case 467: f.dVar26 = f.param_22; return 466
        case 468: f.bVar9 = 0; return 467
        case 469: f.fVar38 = f32(((f.fVar35) - (f.param_16))); return 16
        case 470: if ((b((f.param_16) < (f.fVar47))) != 0) { return 469 } else { return 16 }
        case 471: f.fVar38 = f32(f.fVar31); return 470
        case 472: return 6
        case 473: if ((b(((b((f.fVar27) < (0.5))) != 0) && ((b((DAT_0012cc40) < (f.fVar13))) != 0))) != 0) { return 472 } else { return 5 }
        case 474: f.fVar47 = f32(f.param_3); return 473
        case 475: f.fVar31 = f32(f.fVar47); return 474
        case 476: f.fVar38 = f32(((f.fVar31) * (0.5))); return 16
        case 477: f.fVar38 = f32(((((f.fVar35) - (f.param_16))) * (0.5))); return 16
        case 478: if ((b((f.param_4) <= (f.param_16))) != 0) { return 476 } else { return 477 }
        case 479: return 5
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep15(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 480: if ((b(((b((f.fVar11) <= (0.5))) != 0) || ((b((0x35f) < (f.param_14))) != 0))) != 0) { return 479 } else { return 478 }
        case 481: f.fVar47 = f32(f.param_4); return 480
        case 482: f.fVar38 = f32(((((((f.fVar25) - (f.fVar29))) - (f.param_16))) * (0.5))); return 16
        case 483: if ((b(((b((0.5) <= (f.fVar27))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar29 = f32(f.param_4); return f32(f.param_4) })(); return b((f.fVar14) <= (DAT_0012cc40)) })()) != 0))) != 0) { return 481 } else { return 6 }
        case 484: if ((b((f.param_3) <= (f.param_4))) != 0) { return 475 } else { return 483 }
        case 485: if ((b(((b(((b((f.fVar46) < (0.5))) != 0) && ((b((1.0) < (f.param_4))) != 0))) != 0) && ((b((0.5) <= (f.fVar41))) != 0))) != 0) { return 484 } else { return 16 }
        case 486: return 7
        case 487: if ((b((f.param_2) < (f.fVar35))) != 0) { return 486 } else { return 16 }
        case 488: f.fVar31 = f32(f.param_3); return 487
        case 489: f.fVar47 = f32(f.param_2); return 488
        case 490: f.fVar38 = f32(((((((f.fVar31) - (f.param_16))) - (f.param_2))) / (3.0))); return 16
        case 491: return 14
        case 492: f.fVar31 = f32(((f.fVar31) - (f.param_2))); return 491
        case 493: if ((b((f.param_3) < (f.fVar35))) != 0) { return 492 } else { return 490 }
        case 494: f.fVar31 = f32(((((f.fVar35) * (3.0))) - (f.param_3))); return 493
        case 495: return 6
        case 496: if ((b((f.fVar35) <= (f.param_2))) != 0) { return 495 } else { return 494 }
        case 497: if ((b(((b((f.param_16) <= (1.0))) != 0) || ((b((0.5) <= (f.fVar27))) != 0))) != 0) { return 489 } else { return 496 }
        case 498: if ((b(((b(((b((0.5) <= (f.fVar23))) != 0) || ((b((f.param_3) <= (1.0))) != 0))) != 0) || ((b((f.fVar33) < (0.5))) != 0))) != 0) { return 485 } else { return 497 }
        case 499: f.fVar29 = f32(f.param_3); return 498
        case 500: f.fVar38 = f32(((((((f.fVar25) - (f.fVar31))) - (f.fVar47))) * (0.5))); return 16
        case 501: if ((b((((f.param_11) - (f.fVar35))) < (0.5))) != 0) { return 7 } else { return 16 }
        case 502: f.fVar31 = f32(f.param_11); return 501
        case 503: f.fVar47 = f32(f.param_8); return 502
        case 504: f.fVar38 = f32(f.fVar31); return 16
        case 505: if ((b((b((f.iVar1) < (0))) == (f.bVar2))) != 0) { return 504 } else { return 16 }
        case 506: f.fVar38 = f32(((f.fVar31) * (0.5))); return 505
        case 507: f.fVar31 = f32(((((((f.fVar25) - (f.param_8))) - (f.param_5))) * (0.5))); return 8
        case 508: f.iVar1 = ((f.param_14) &+ ((0 &- (0x360)))); return 507
        case 509: f.bVar2 = b((b(sBorrow4(f.param_14, 0x360))) != 0); return 508
        case 510: if ((b(((b((f.param_13) <= (f.fVar49))) != 0) || ((b((0.5) <= (((f.param_5) - (f.fVar35))))) != 0))) != 0) { return 503 } else { return 509 }
        case 511: if ((b(((b(((b((f.param_3) <= (f.param_5))) != 0) || ((b((f.param_4) <= (f.param_5))) != 0))) != 0) || ((b((0.5) <= (f.fVar29))) != 0))) != 0) { return 499 } else { return 510 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep16(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 512: f.fVar38 = f32(((f.fVar35) - (f.param_7))); return 16
        case 513: f.fVar38 = f32(f.fVar31); return 16
        case 514: if ((b((0x35f) < (f.param_14))) != 0) { return 513 } else { return 16 }
        case 515: f.fVar38 = f32(((f.fVar31) * (0.5))); return 514
        case 516: f.fVar31 = f32(((((((f.fVar25) - (f.param_10))) - (f.param_7))) * (0.5))); return 515
        case 517: if ((b((0.5) <= (f.fVar36))) != 0) { return 512 } else { return 516 }
        case 518: f.fVar38 = f32(f.fVar31); return 16
        case 519: if ((b(((f.bVar4) != 0) || ((b((f.bVar2) != (f.bVar6))) != 0))) != 0) { return 518 } else { return 16 }
        case 520: f.fVar38 = f32(((f.fVar31) * (0.5))); return 519
        case 521: f.bVar6 = b((0) != 0); return 520
        case 522: f.bVar4 = b((b((f.fVar11) == (0.5))) != 0); return 521
        case 523: f.bVar2 = b((b((f.fVar11) < (0.5))) != 0); return 522
        case 524: if ((b(!((b(((f.fVar11)).isNaN)) != 0))) != 0) { return 523 } else { return 520 }
        case 525: f.bVar6 = b((1) != 0); return 524
        case 526: f.bVar4 = b((0) != 0); return 525
        case 527: f.bVar2 = b((0) != 0); return 526
        case 528: if ((b((f.param_14) < (0x360))) != 0) { return 527 } else { return 520 }
        case 529: f.bVar6 = b((0) != 0); return 528
        case 530: f.bVar4 = b((1) != 0); return 529
        case 531: f.bVar2 = b((0) != 0); return 530
        case 532: f.fVar31 = f32(((((((f.fVar25) - (f.param_7))) - (f.param_4))) * (0.5))); return 531
        case 533: if ((b((f.param_13) <= (f.fVar45))) != 0) { return 517 } else { return 532 }
        case 534: f.fVar38 = f32(((((f.fVar31) - (f.param_16))) / (3.0))); return 16
        case 535: f.fVar31 = f32(((((((f.fVar35) * (3.0))) - (f.param_10))) - (f.param_7))); return 534
        case 536: return 9
        case 537: f.fVar31 = f32(((((f.fVar25) - (f.param_7))) - (f.param_16))); return 536
        case 538: if ((b((0.5) <= (f.fVar36))) != 0) { return 537 } else { return 535 }
        case 539: f.fVar31 = f32(((((((f.fVar35) * (3.0))) - (f.param_7))) - (f.param_4))); return 534
        case 540: return 16
        case 541: f.fVar38 = f32(((f.fVar31) * (0.5))); return 540
        case 542: f.fVar31 = f32(((((((f.fVar25) - (f.param_7))) - (f.param_4))) * (0.5))); return 9
        case 543: if ((b((f.param_14) < (0x360))) != 0) { return 542 } else { return 10 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep17(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 544: if ((b((f.param_13) <= (f.fVar45))) != 0) { return 538 } else { return 543 }
        case 545: if ((b(((b((f.param_4) <= (f.param_16))) != 0) || ((b((f.param_16) <= (1.0))) != 0))) != 0) { return 533 } else { return 544 }
        case 546: f.fVar38 = f32(f.fVar31); return 16
        case 547: if ((b((0x47f) < (f.param_14))) != 0) { return 546 } else { return 16 }
        case 548: f.fVar38 = f32(((f.fVar31) * (0.5))); return 547
        case 549: f.fVar31 = f32(((((((f.fVar25) - (f.param_8))) - (f.param_5))) * (0.5))); return 548
        case 550: if ((b(((b(((b(((b((f.param_4) <= (f.param_5))) != 0) || ((b((f.param_13) <= (f.fVar49))) != 0))) != 0) || ((b((f.param_7) <= (f.param_8))) != 0))) != 0) || ((b((0.5) <= (f.fVar29))) != 0))) != 0) { return 545 } else { return 549 }
        case 551: if ((b(((b(((b((f.param_3) <= (f.param_4))) != 0) || ((b((0.5) <= (f.fVar41))) != 0))) != 0) || ((b((0.5) <= (f.fVar46))) != 0))) != 0) { return 511 } else { return 550 }
        case 552: f.fVar38 = f32(((f.fVar35) - (f.param_6))); return 16
        case 553: f.fVar38 = f32(((((((f.fVar25) - (f.param_6))) - (f.param_2))) * (0.5))); return 16
        case 554: return 11
        case 555: if ((b((0.5) < (f.fVar11))) != 0) { return 554 } else { return 16 }
        case 556: f.fVar38 = f32(((((((f.fVar25) - (f.param_3))) - (f.param_2))) * (0.5))); return 555
        case 557: if ((b((f.fVar35) <= (f.param_3))) != 0) { return 553 } else { return 556 }
        case 558: if ((b((f.fVar35) <= (f.param_2))) != 0) { return 552 } else { return 557 }
        case 559: f.fVar38 = f32(f.fVar31); return 16
        case 560: if ((b((0x35f) < (f.param_14))) != 0) { return 559 } else { return 16 }
        case 561: f.fVar38 = f32(((f.fVar31) * (0.5))); return 560
        case 562: f.fVar31 = f32(((((((f.fVar25) - (f.param_6))) - (f.param_16))) * (0.5))); return 561
        case 563: f.fVar31 = f32(((((((((((f.fVar35) * (3.0))) - (f.param_6))) - (f.param_16))) - (f.param_2))) / (3.0))); return 561
        case 564: return 16
        case 565: f.fVar38 = f32(f.fVar31); return 564
        case 566: if ((b(((b((f.param_3) <= (f.param_16))) != 0) || ((b((0x35f) < (f.param_14))) != 0))) != 0) { return 565 } else { return 564 }
        case 567: f.fVar38 = f32(((f.fVar31) * (0.5))); return 566
        case 568: f.fVar31 = f32(((((((((((f.fVar35) * (3.0))) - (f.param_3))) - (f.param_2))) - (f.param_16))) / (3.0))); return 567
        case 569: if ((b((f.param_3) < (f.fVar35))) != 0) { return 568 } else { return 563 }
        case 570: if ((b((f.fVar35) <= (f.param_2))) != 0) { return 562 } else { return 569 }
        case 571: if ((b(((b(((b((0.5) <= (f.fVar27))) != 0) || ((b((f.param_16) <= (1.0))) != 0))) != 0) || ((b((f.param_13) <= (f.fVar37))) != 0))) != 0) { return 558 } else { return 570 }
        case 572: f.fVar38 = f32(((f.fVar38) * (0.5))); return 16
        case 573: if ((b((DAT_0012ce08) < (f.fVar22))) != 0) { return 11 } else { return 16 }
        case 574: f.fVar38 = f32(((((((f.fVar25) - (f.param_8))) - (f.param_5))) * (0.5))); return 573
        case 575: f.fVar38 = f32(((((((f.fVar25) - (f.param_8))) - (f.param_5))) * (0.5))); return 16
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep18(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 576: if ((b((f.param_14) < (0x480))) != 0) { return 574 } else { return 575 }
        case 577: if ((b(((b(((b((0.5) <= (((f.param_5) - (f.fVar35))))) != 0) || ((b((f.param_13) <= (f.fVar49))) != 0))) != 0) || ((b(((b((f.param_6) <= (f.param_8))) != 0) || ((b((0.5) <= (f.fVar29))) != 0))) != 0))) != 0) { return 571 } else { return 576 }
        case 578: f.fVar38 = f32(f.fVar31); return 16
        case 579: if ((b(((f.bVar4) != 0) || ((b((f.bVar2) != (f.bVar6))) != 0))) != 0) { return 578 } else { return 16 }
        case 580: f.fVar38 = f32(((f.fVar31) * (0.5))); return 579
        case 581: f.bVar6 = b((0) != 0); return 580
        case 582: f.bVar4 = b((b((f.fVar11) == (0.5))) != 0); return 581
        case 583: f.bVar2 = b((b((f.fVar11) < (0.5))) != 0); return 582
        case 584: if ((b(!((b(((f.fVar11)).isNaN)) != 0))) != 0) { return 583 } else { return 580 }
        case 585: f.bVar6 = b((1) != 0); return 584
        case 586: f.bVar4 = b((0) != 0); return 585
        case 587: f.bVar2 = b((0) != 0); return 586
        case 588: if ((b((f.param_14) < (0x480))) != 0) { return 587 } else { return 580 }
        case 589: f.bVar6 = b((0) != 0); return 588
        case 590: f.bVar4 = b((1) != 0); return 589
        case 591: f.bVar2 = b((0) != 0); return 590
        case 592: f.fVar31 = f32(((((((f.fVar25) - (f.param_7))) - (f.param_4))) * (0.5))); return 591
        case 593: if ((b(((b(((b((f.param_6) <= (f.param_7))) != 0) || ((b(((b(((b((0.5) <= (f.fVar46))) != 0) || ((b((f.param_13) <= (f.fVar45))) != 0))) != 0) || ((b((f.param_8) <= (f.param_7))) != 0))) != 0))) != 0) || ((b((0.5) <= (f.fVar41))) != 0))) != 0) { return 577 } else { return 592 }
        case 594: f.fVar38 = f32(((f.fVar47) * (0.5))); return 16
        case 595: return 12
        case 596: if ((b(((b((f.fVar33) <= (0.0))) != 0) || ((b((0.0) <= (f.fVar23))) != 0))) != 0) { return 595 } else { return 594 }
        case 597: return 8
        case 598: f.iVar1 = ((f.param_14) &+ ((0 &- (0x480)))); return 597
        case 599: f.bVar2 = b((b(sBorrow4(f.param_14, 0x480))) != 0); return 598
        case 600: f.fVar31 = f32(((((((((((f.fVar35) * (3.0))) - (f.param_16))) - (f.param_6))) - (f.param_3))) / (3.0))); return 599
        case 601: if ((b(((b((f.param_16) < (f.param_3))) != 0) && ((b((1.0) < (f.param_16))) != 0))) != 0) { return 600 } else { return 596 }
        case 602: f.fVar38 = f32(f.fVar31); return 16
        case 603: if ((b(((f.bVar4) != 0) || ((b((f.bVar2) != (f.bVar6))) != 0))) != 0) { return 602 } else { return 16 }
        case 604: f.fVar38 = f32(((f.fVar31) * (0.5))); return 603
        case 605: f.bVar6 = b((0) != 0); return 604
        case 606: f.bVar4 = b((b((f.fVar22) == (0.5))) != 0); return 605
        case 607: f.bVar2 = b((b((f.fVar22) < (0.5))) != 0); return 606
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep19(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 608: if ((b(!((b(((f.fVar22)).isNaN)) != 0))) != 0) { return 607 } else { return 604 }
        case 609: f.bVar6 = b((1) != 0); return 608
        case 610: f.bVar4 = b((0) != 0); return 609
        case 611: f.bVar2 = b((0) != 0); return 610
        case 612: if ((b((f.param_14) < (0x480))) != 0) { return 611 } else { return 604 }
        case 613: f.bVar6 = b((0) != 0); return 612
        case 614: f.bVar4 = b((1) != 0); return 613
        case 615: f.bVar2 = b((0) != 0); return 614
        case 616: f.fVar31 = f32(((((((f.fVar25) - (f.param_8))) - (f.param_5))) * (0.5))); return 615
        case 617: if ((b(((b((f.param_16) <= (f.param_5))) != 0) || ((b(((b(((b((f.param_13) <= (f.fVar49))) != 0) || ((b((f.param_3) <= (f.param_5))) != 0))) != 0) || ((b((0.5) <= (f.fVar29))) != 0))) != 0))) != 0) { return 601 } else { return 616 }
        case 618: f.fVar38 = f32(((((((f.fVar25) - (f.param_6))) - (f.param_3))) * (0.5))); return 16
        case 619: return 13
        case 620: f.fVar31 = f32(((((((f.fVar35) * (3.0))) - (f.param_6))) - (f.param_3))); return 619
        case 621: if ((b(((b((f.param_16) < (f.param_3))) != 0) && ((b((1.0) < (f.param_16))) != 0))) != 0) { return 620 } else { return 12 }
        case 622: f.fVar38 = f32(((f.fVar38) * (0.5))); return 16
        case 623: if ((b((0.5) <= (((f.param_6) - (f.param_8))))) != 0) { return 622 } else { return 16 }
        case 624: f.fVar38 = f32(((((((f.fVar25) - (f.param_8))) - (f.param_5))) * (0.5))); return 623
        case 625: f.fVar38 = f32(((((((f.fVar25) - (f.param_8))) - (f.param_5))) * (0.5))); return 16
        case 626: if ((b((f.param_14) < (0x480))) != 0) { return 624 } else { return 625 }
        case 627: f.fVar38 = f32(f.fVar31); return 16
        case 628: if ((b((0x47f) < (f.param_14))) != 0) { return 627 } else { return 16 }
        case 629: f.fVar38 = f32(((f.fVar31) * (0.5))); return 628
        case 630: f.fVar31 = f32(((((f.fVar31) - (f.param_16))) / (3.0))); return 629
        case 631: f.fVar31 = f32(((((((f.fVar35) * (3.0))) - (f.param_8))) - (f.param_5))); return 13
        case 632: if ((b(((b((f.param_5) <= (f.param_16))) != 0) || ((b((f.param_16) <= (1.0))) != 0))) != 0) { return 626 } else { return 631 }
        case 633: if ((b(((b((f.param_13) <= (f.fVar49))) != 0) || ((b(((b((f.param_4) <= (f.param_5))) != 0) || ((b((0.5) <= (f.fVar29))) != 0))) != 0))) != 0) { return 621 } else { return 632 }
        case 634: f.fVar38 = f32(((f.fVar38) * (0.6))); return 16
        case 635: if ((b((f.param_14) < (0x360))) != 0) { return 634 } else { return 16 }
        case 636: f.fVar38 = f32(((((((f.fVar25) - (f.param_10))) - (f.param_7))) * (0.5))); return 635
        case 637: f.fVar38 = f32(((((((f.fVar25) - (f.param_6))) - (f.param_3))) * (0.5))); return 16
        case 638: f.fVar38 = f32(((((f.fVar31) - (f.param_16))) / (3.0))); return 16
        case 639: f.fVar31 = f32(((((((f.fVar35) * (3.0))) - (f.param_6))) - (f.param_3))); return 14
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep20(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 640: if ((b(((b((f.param_3) <= (f.param_16))) != 0) || ((b((f.param_16) <= (0.0))) != 0))) != 0) { return 637 } else { return 639 }
        case 641: if ((b((f.fVar36) < (0.5))) != 0) { return 636 } else { return 640 }
        case 642: f.fVar38 = f32(((f.fVar31) * (0.5))); return 16
        case 643: f.fVar31 = f32(((((((f.fVar25) - (f.param_7))) - (f.param_4))) * (0.5))); return 642
        case 644: f.fVar31 = f32(((((((((((f.fVar35) * (3.0))) - (f.param_7))) - (f.param_4))) - (f.param_16))) / (3.0))); return 642
        case 645: if ((b(((b((f.param_4) <= (f.param_16))) != 0) || ((b((f.param_16) <= (1.0))) != 0))) != 0) { return 643 } else { return 644 }
        case 646: return 15
        case 647: if ((b((((f.param_6) - (f.param_7))) <= (DAT_0012ccb0))) != 0) { return 646 } else { return 645 }
        case 648: return 16
        case 649: f.fVar38 = f32(((f.fVar31) * (0.75))); return 648
        case 650: if ((b((f.fVar11) < (DAT_0012ce08))) != 0) { return 649 } else { return 642 }
        case 651: f.fVar31 = f32(((((((f.fVar25) - (f.param_7))) - (f.param_4))) * (0.5))); return 650
        case 652: if ((b((((f.param_6) - (f.param_7))) <= (DAT_0012cc98))) != 0) { return 647 } else { return 651 }
        case 653: f.fVar31 = f32(((((f.fVar25) - (f.param_7))) - (f.param_4))); return 642
        case 654: return 10
        case 655: if ((b(((b((f.param_16) < (f.param_4))) != 0) && ((b((1.0) < (f.param_16))) != 0))) != 0) { return 654 } else { return 653 }
        case 656: if ((b((f.param_14) < (0x360))) != 0) { return 652 } else { return 15 }
        case 657: if ((b(((b((f.param_13) <= (f.fVar45))) != 0) || ((b((0.5) <= (f.fVar46))) != 0))) != 0) { return 641 } else { return 656 }
        case 658: if ((b(((b((f.param_5) <= (f.param_4))) != 0) || ((b((f.param_6) <= (f.param_7))) != 0))) != 0) { return 633 } else { return 657 }
        case 659: if ((b(((b((0.5) <= (f.fVar41))) != 0) || ((b(((b((f.param_3) <= (f.param_4))) != 0) && ((b((f.param_6) <= (f.param_7))) != 0))) != 0))) != 0) { return 617 } else { return 658 }
        case 660: if ((b(((b((f.param_13) <= (((f.param_6) - (f.param_3))))) != 0) || ((b((0.5) <= (f.fVar23))) != 0))) != 0) { return 593 } else { return 659 }
        case 661: if ((b((0.5) <= (f.fVar33))) != 0) { return 551 } else { return 660 }
        case 662: f.fVar36 = f32(((f.param_10) - (f.fVar35))); return 661
        case 663: f.fVar25 = f32(((f.fVar35) + (f.fVar35))); return 662
        case 664: f.fVar49 = f32(((f.param_8) - (f.param_5))); return 663
        case 665: f.fVar29 = f32(((f.param_8) - (f.fVar35))); return 664
        case 666: f.fVar46 = f32(((f.param_4) - (f.fVar35))); return 665
        case 667: f.fVar45 = f32(((f.param_7) - (f.param_4))); return 666
        case 668: f.fVar41 = f32(((f.param_7) - (f.fVar35))); return 667
        case 669: f.fVar23 = f32(((f.param_3) - (f.fVar35))); return 668
        case 670: f.fVar33 = f32(((f.param_6) - (f.fVar35))); return 669
        case 671: return 16
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep21(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 672: if ((b(((b(((b((5.5) < (f.fVar35))) != 0) && ((b(((b((1.5) < (((f.fVar35) - (f.param_5))))) != 0) || ((b(((b((1.5) < (f.fVar47))) != 0) || ((b((1.5) < (f.fVar31))) != 0))) != 0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar27 = f32(((f.param_16) - (f.fVar35))); return f32(((f.param_16) - (f.fVar35))) })(); return b(((b((f.param_16) < (0.0))) != 0) && ((b((2.0) < (f.fVar27))) != 0)) })()) != 0))) != 0) { return 671 } else { return 670 }
        case 673: f.fVar38 = f32(0.0); return 672
        case 674: f.fVar22 = f32(((f.param_3) - (f.param_5))); return 673
        case 675: f.fVar31 = f32(((f.fVar35) - (f.param_4))); return 674
        case 676: f.fVar47 = f32(((f.fVar35) - (f.param_3))); return 675
        case 677: return 4
        case 678: f.bVar3 = b((b((f.param_30) < (48.0))) != 0); return 677
        case 679: if ((b(((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar3 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_30)).isNaN)) != 0)) })()) != 0))) != 0) { return 678 } else { return 677 }
        case 680: f.bVar3 = b((0) != 0); return 679
        case 681: f.fVar38 = f32(3.2); return 680
        case 682: f.bVar6 = b((0) != 0); return 681
        case 683: f.bVar4 = b((b((f.param_22) == (9.0))) != 0); return 682
        case 684: f.bVar2 = b((b((f.param_22) < (9.0))) != 0); return 683
        case 685: if ((b(!((b(((f.param_22)).isNaN)) != 0))) != 0) { return 684 } else { return 681 }
        case 686: f.bVar6 = b((1) != 0); return 685
        case 687: f.bVar4 = b((0) != 0); return 686
        case 688: f.bVar2 = b((0) != 0); return 687
        case 689: if ((b((f.param_23) <= (9.0))) != 0) { return 688 } else { return 681 }
        case 690: f.bVar6 = b((0) != 0); return 689
        case 691: f.bVar4 = b((0) != 0); return 690
        case 692: f.bVar2 = b((0) != 0); return 691
        case 693: if ((b(((b(((b((42.0) < (f.param_20))) != 0) && ((b((f.dVar26) < (2.8))) != 0))) != 0) && ((b(((b(((b((f.param_16) <= (2.5))) != 0) || ((b(((b((f.fVar42) <= (2.0))) != 0) || ((b(((b((f.param_22) <= (9.0))) != 0) && ((b((f.param_23) <= (9.0))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar39) <= (DAT_0012ce18))) != 0) || ((b(((b(((b(((b((3.0) <= (f.param_16))) != 0) || ((b((48.0) <= (f.param_20))) != 0))) != 0) || ((b((f.param_22) <= (10.0))) != 0))) != 0) || ((b((f.param_23) <= (10.0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 692 } else { return 676 }
        case 694: f.fVar35 = f32(f.fVar31); return 693
        case 695: f.fVar35 = f32(3.2); return 676
        case 696: f.fVar35 = f32(3.0); return 676
        case 697: if ((b(!((f.bVar2) != 0))) != 0) { return 696 } else { return 676 }
        case 698: f.fVar35 = f32(3.2); return 697
        case 699: f.bVar2 = b((b((f.dVar39) < (DAT_0012ce10))) != 0); return 698
        case 700: if ((b(((b((3.9) <= (f.param_18))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar39)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ce10)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 699 } else { return 698 }
        case 701: f.bVar2 = b((1) != 0); return 700
        case 702: f.fVar35 = f32(2.7); return 676
        case 703: if ((b(((b(((b(((b((f.dVar39) <= (DAT_0012ce18))) != 0) || ((b((DAT_0012cde8) <= (f.dVar39))) != 0))) != 0) || ((b((f.param_22) <= (9.0))) != 0))) != 0) || ((b(((b((f.fVar42) <= (2.0))) != 0) || ((b((f.param_23) <= (9.0))) != 0))) != 0))) != 0) { return 701 } else { return 702 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep22(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 704: f.fVar35 = f32(2.8); return 676
        case 705: if ((b((f.param_20) <= (42.0))) != 0) { return 704 } else { return 676 }
        case 706: f.fVar35 = f32(3.0); return 705
        case 707: if ((b(((b((DAT_0012ce18) <= (f.dVar39))) != 0) || ((b(((b(((b((f.dVar39) <= (2.4))) != 0) || ((b((f.param_18) <= (3.9))) != 0))) != 0) && ((b(((b((f.fVar42) <= (DAT_0012cc80))) != 0) || ((b((f.param_23) <= (7.0))) != 0))) != 0))) != 0))) != 0) { return 703 } else { return 706 }
        case 708: if ((b((72.0) < (f.param_20))) != 0) { return 695 } else { return 707 }
        case 709: if ((b(((b(((b((f.param_20) <= (42.0))) != 0) || ((b((0x23f) < (f.param_14))) != 0))) != 0) || ((b((9.5) <= (f.param_19))) != 0))) != 0) { return 708 } else { return 676 }
        case 710: if ((b(((b(((b((2.9) <= (f.dVar43))) != 0) || ((b((f.fVar31) < (3.0))) != 0))) != 0) || ((b(((b(((b(((b((DAT_0012ce10) <= (f.dVar40))) != 0) && ((b((DAT_0012ce10) <= (f.dVar44))) != 0))) != 0) || ((b(((b((DAT_0012cde8) <= (f.dVar39))) != 0) && ((b(((b((3.3) <= (f.dVar39))) != 0) || ((b((f.fVar42) <= (DAT_0012cc80))) != 0))) != 0))) != 0))) != 0) || ((b(((b((f.fVar42) <= (1.0))) != 0) || ((b((f.param_23) <= (6.5))) != 0))) != 0))) != 0))) != 0) { return 694 } else { return 709 }
        case 711: if ((b(((b(((b(((b(((b((f.fVar31) <= (3.5))) != 0) || ((b(((b(((b((2.9) <= (f.dVar40))) != 0) && ((b((2.9) <= (f.dVar43))) != 0))) != 0) && ((b((2.9) <= (f.dVar44))) != 0))) != 0))) != 0) || ((b(((b(((b((f.param_19) <= (10.0))) != 0) || ((b((45.0) <= (f.param_20))) != 0))) != 0) || ((b((f.param_22) <= (7.0))) != 0))) != 0))) != 0) || ((b((f.param_23) <= (7.0))) != 0))) != 0) || ((b(((b(((b((f.fVar10) <= (DAT_0012ce08))) != 0) && ((b((abs(((f.param_5) - (f.param_3)))) <= (DAT_0012ce08))) != 0))) != 0) && ((b((f.fVar21) <= (DAT_0012ce08))) != 0))) != 0))) != 0) { return 710 } else { return 676 }
        case 712: f.fVar35 = f32(f.fVar38); return 676
        case 713: if ((b(!((f.bVar3) != 0))) != 0) { return 712 } else { return 676 }
        case 714: f.fVar35 = f32(f.fVar31); return 713
        case 715: f.fVar38 = f32(3.5); return 4
        case 716: f.bVar3 = b((b((f.fVar31) < (4.5))) != 0); return 715
        case 717: if ((b(((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar3 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar31)).isNaN)) != 0)) })()) != 0))) != 0) { return 716 } else { return 715 }
        case 718: f.bVar3 = b((0) != 0); return 717
        case 719: f.bVar6 = b((0) != 0); return 718
        case 720: f.bVar4 = b((b((f.param_20) == (84.0))) != 0); return 719
        case 721: f.bVar2 = b((b((f.param_20) < (84.0))) != 0); return 720
        case 722: if ((b(!((b(((f.param_20)).isNaN)) != 0))) != 0) { return 721 } else { return 718 }
        case 723: f.bVar6 = b((1) != 0); return 722
        case 724: f.bVar4 = b((0) != 0); return 723
        case 725: f.bVar2 = b((0) != 0); return 724
        case 726: if ((b(((b(!((f.bVar5) != 0))) != 0) && ((b((f.bVar3) == (f.bVar7))) != 0))) != 0) { return 725 } else { return 718 }
        case 727: f.bVar6 = b((0) != 0); return 726
        case 728: f.bVar4 = b((1) != 0); return 727
        case 729: f.bVar2 = b((0) != 0); return 728
        case 730: f.bVar7 = b((0) != 0); return 729
        case 731: f.bVar5 = b((b((f.dVar40) == (3.4))) != 0); return 730
        case 732: f.bVar3 = b((b((f.dVar40) < (3.4))) != 0); return 731
        case 733: if ((b(!((b(((f.dVar40)).isNaN)) != 0))) != 0) { return 732 } else { return 729 }
        case 734: f.bVar7 = b((1) != 0); return 733
        case 735: f.bVar5 = b((0) != 0); return 734
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep23(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 736: f.bVar3 = b((0) != 0); return 735
        case 737: if ((b(((f.bVar4) != 0) || ((b((f.bVar2) != (f.bVar6))) != 0))) != 0) { return 736 } else { return 729 }
        case 738: f.bVar7 = b((0) != 0); return 737
        case 739: f.bVar5 = b((0) != 0); return 738
        case 740: f.bVar3 = b((0) != 0); return 739
        case 741: f.bVar6 = b((0) != 0); return 740
        case 742: f.bVar4 = b((b((f.dVar43) == (3.4))) != 0); return 741
        case 743: f.bVar2 = b((b((f.dVar43) < (3.4))) != 0); return 742
        case 744: if ((b(!((b(((f.dVar43)).isNaN)) != 0))) != 0) { return 743 } else { return 740 }
        case 745: f.bVar6 = b((1) != 0); return 744
        case 746: f.bVar4 = b((0) != 0); return 745
        case 747: f.bVar2 = b((0) != 0); return 746
        case 748: if ((b((f.dVar44) <= (3.4))) != 0) { return 747 } else { return 740 }
        case 749: f.bVar6 = b((0) != 0); return 748
        case 750: f.bVar4 = b((0) != 0); return 749
        case 751: f.bVar2 = b((0) != 0); return 750
        case 752: if ((b(((b(((b(((b(((b((2.4) <= (f.dVar40))) != 0) && ((b((2.4) <= (f.dVar43))) != 0))) != 0) && ((b((2.4) <= (f.dVar44))) != 0))) != 0) && ((b((f.dVar39) <= (DAT_0012cdf8))) != 0))) != 0) || ((b(((b((f.param_20) <= (54.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar35 = f32(f.fVar31); return f32(f.fVar31) })(); return b((7.0) <= (f.param_23)) })()) != 0))) != 0))) != 0) { return 751 } else { return 676 }
        case 753: f.fVar35 = f32(3.2); return 676
        case 754: if ((b(((f.bVar5) != 0) || ((b((f.bVar3) != (f.bVar7))) != 0))) != 0) { return 753 } else { return 676 }
        case 755: f.fVar35 = f32(f.fVar31); return 754
        case 756: f.bVar7 = b((0) != 0); return 755
        case 757: f.bVar5 = b((b((f.param_16) == (3.5))) != 0); return 756
        case 758: f.bVar3 = b((b((f.param_16) < (3.5))) != 0); return 757
        case 759: if ((b(!((b(((f.param_16)).isNaN)) != 0))) != 0) { return 758 } else { return 755 }
        case 760: f.bVar7 = b((1) != 0); return 759
        case 761: f.bVar5 = b((0) != 0); return 760
        case 762: f.bVar3 = b((0) != 0); return 761
        case 763: if ((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) { return 762 } else { return 755 }
        case 764: f.bVar7 = b((0) != 0); return 763
        case 765: f.bVar5 = b((1) != 0); return 764
        case 766: f.bVar3 = b((0) != 0); return 765
        case 767: f.bVar6 = b((0) != 0); return 766
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep24(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 768: f.bVar4 = b((b((f.param_20) == (48.0))) != 0); return 767
        case 769: f.bVar2 = b((b((f.param_20) < (48.0))) != 0); return 768
        case 770: if ((b(!((b(((f.param_20)).isNaN)) != 0))) != 0) { return 769 } else { return 766 }
        case 771: f.bVar6 = b((1) != 0); return 770
        case 772: f.bVar4 = b((0) != 0); return 771
        case 773: f.bVar2 = b((0) != 0); return 772
        case 774: if ((b((f.dVar26) < (4.1))) != 0) { return 773 } else { return 766 }
        case 775: f.bVar6 = b((0) != 0); return 774
        case 776: f.bVar4 = b((1) != 0); return 775
        case 777: f.bVar2 = b((0) != 0); return 776
        case 778: if ((b(((b(((b((3.9) <= (f.dVar39))) != 0) || ((b(((b((f.dVar39) <= (DAT_0012cde0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar35 = f32(f.param_16); return f32(f.param_16) })(); return b((6.5) <= (f.param_23)) })()) != 0))) != 0))) != 0) && ((b(((b((0.5) <= (f.fVar37))) != 0) || ((b(((b((f.param_20) <= (45.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar35 = f32(f.fVar31); return f32(f.fVar31) })(); return b((DAT_0012ce00) <= (f.dVar26)) })()) != 0))) != 0))) != 0))) != 0) { return 777 } else { return 676 }
        case 779: f.fVar35 = f32(3.5); return 676
        case 780: if ((f.bVar2) != 0) { return 779 } else { return 676 }
        case 781: f.fVar35 = f32(f.fVar31); return 780
        case 782: f.bVar2 = b((b((f.dVar39) < (DAT_0012cde0))) != 0); return 781
        case 783: if ((b(((b((DAT_0012cdc0) < (f.fVar42))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar39)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012cde0)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 782 } else { return 781 }
        case 784: f.bVar2 = b((0) != 0); return 783
        case 785: if ((b(((b((0.35) <= (f.fVar37))) != 0) || ((b(((b((2.8) < (f.dVar39))) != 0) && ((b((1.5) < (f.fVar42))) != 0))) != 0))) != 0) { return 778 } else { return 784 }
        case 786: if ((b(((b(((b((0.25) < (f.fVar37))) != 0) && ((b((f.fVar37) <= (0.35))) != 0))) != 0) || ((b(((b((f.param_16) < (3.5))) != 0) && ((b((f.param_19) < (10.0))) != 0))) != 0))) != 0) { return 752 } else { return 785 }
        case 787: if ((b(((b(((b((f.dVar26) <= (3.4))) != 0) || ((b(((b(((b(((b((f.fVar19) <= (0.6))) != 0) && ((b((f.fVar20) <= (0.6))) != 0))) != 0) || ((b(((b((3.3) <= (f.dVar40))) != 0) && ((b(((b((3.3) <= (f.dVar43))) != 0) && ((b((3.3) <= (f.dVar44))) != 0))) != 0))) != 0))) != 0) && ((b(((b((DAT_0012ce00) <= (f.dVar40))) != 0) || ((b(((b((DAT_0012ce00) <= (f.dVar43))) != 0) || ((b((DAT_0012ce00) <= (f.dVar44))) != 0))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b((DAT_0012cca0) <= (f.dVar39))) != 0) || ((b(((b((f.fVar42) <= (DAT_0012cdc0))) != 0) && ((b((39.0) <= (f.param_20))) != 0))) != 0))) != 0) || ((b(((b((f.param_22) < (6.0))) != 0) && ((b((f.param_23) < (6.0))) != 0))) != 0))) != 0))) != 0) { return 711 } else { return 786 }
        case 788: f.fVar35 = f32(3.5); return 676
        case 789: if ((b(((f.bVar6) != 0) || ((b((f.bVar4) != (f.bVar3))) != 0))) != 0) { return 788 } else { return 676 }
        case 790: f.fVar35 = f32(f.param_16); return 789
        case 791: f.bVar3 = b((0) != 0); return 790
        case 792: f.bVar6 = b((b((f.param_5) == (3.5))) != 0); return 791
        case 793: f.bVar4 = b((b((f.param_5) < (3.5))) != 0); return 792
        case 794: if ((b(!((b(((f.param_5)).isNaN)) != 0))) != 0) { return 793 } else { return 790 }
        case 795: f.bVar3 = b((1) != 0); return 794
        case 796: f.bVar6 = b((0) != 0); return 795
        case 797: f.bVar4 = b((0) != 0); return 796
        case 798: if ((b(((b(!((f.bVar5) != 0))) != 0) && ((b((f.bVar2) == (f.bVar7))) != 0))) != 0) { return 797 } else { return 790 }
        case 799: f.bVar3 = b((0) != 0); return 798
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep25(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 800: f.bVar6 = b((1) != 0); return 799
        case 801: f.bVar4 = b((0) != 0); return 800
        case 802: f.bVar7 = b((0) != 0); return 801
        case 803: f.bVar5 = b((b((f.param_4) == (3.5))) != 0); return 802
        case 804: f.bVar2 = b((b((f.param_4) < (3.5))) != 0); return 803
        case 805: if ((b(!((b(((f.param_4)).isNaN)) != 0))) != 0) { return 804 } else { return 801 }
        case 806: f.bVar7 = b((1) != 0); return 805
        case 807: f.bVar5 = b((0) != 0); return 806
        case 808: f.bVar2 = b((0) != 0); return 807
        case 809: if ((b(((b(!((f.bVar6) != 0))) != 0) && ((b((f.bVar4) == (f.bVar3))) != 0))) != 0) { return 808 } else { return 801 }
        case 810: f.bVar7 = b((0) != 0); return 809
        case 811: f.bVar5 = b((1) != 0); return 810
        case 812: f.bVar2 = b((0) != 0); return 811
        case 813: f.bVar3 = b((0) != 0); return 812
        case 814: f.bVar6 = b((b((f.param_3) == (3.5))) != 0); return 813
        case 815: f.bVar4 = b((b((f.param_3) < (3.5))) != 0); return 814
        case 816: if ((b(!((b(((f.param_3)).isNaN)) != 0))) != 0) { return 815 } else { return 812 }
        case 817: f.bVar3 = b((1) != 0); return 816
        case 818: f.bVar6 = b((0) != 0); return 817
        case 819: f.bVar4 = b((0) != 0); return 818
        case 820: if ((f.bVar2) != 0) { return 819 } else { return 812 }
        case 821: f.bVar3 = b((0) != 0); return 820
        case 822: f.bVar6 = b((1) != 0); return 821
        case 823: f.bVar4 = b((0) != 0); return 822
        case 824: f.bVar2 = b((b((f.param_16) < (4.5))) != 0); return 823
        case 825: if ((b(((b((3.5) < (f.param_16))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_16)).isNaN)) != 0)) })()) != 0))) != 0) { return 824 } else { return 823 }
        case 826: f.bVar2 = b((0) != 0); return 825
        case 827: if ((b(((b((4.0) <= (f.param_16))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar35 = f32(f.param_16); return f32(f.param_16) })(); return b((f.param_16) <= (3.5)) })()) != 0))) != 0) { return 826 } else { return 676 }
        case 828: f.fVar35 = f32(4.2); return 676
        case 829: if ((b((0.25) <= (f.fVar37))) != 0) { return 827 } else { return 828 }
        case 830: if ((b(((b(((b(((b(((b(((b((f.dVar40) <= (2.9))) != 0) || ((b((f.dVar43) <= (2.9))) != 0))) != 0) || ((b((f.dVar44) <= (2.9))) != 0))) != 0) || ((b((7.5) <= (f.param_22))) != 0))) != 0) && ((b(((b(((b((f.dVar40) <= (3.3))) != 0) || ((b((f.dVar43) <= (3.3))) != 0))) != 0) || ((b((f.dVar44) <= (3.3))) != 0))) != 0))) != 0) || ((b(((b((f.param_20) <= (42.0))) != 0) || ((b((3.9) <= (f.dVar26))) != 0))) != 0))) != 0) { return 787 } else { return 829 }
        case 831: f.dVar26 = f.fVar31; return 830
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep26(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 832: f.fVar35 = f32(4.2); return 676
        case 833: if ((b((0.3) <= (f.fVar37))) != 0) { return 832 } else { return 676 }
        case 834: f.fVar35 = f32(4.7); return 833
        case 835: if ((b(((b(((b(((b(((b((DAT_0012cca0) <= (f.dVar26))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar35 = f32(f.fVar31); return f32(f.fVar31) })(); return b((f.fVar42) <= (2.0)) })()) != 0))) != 0) && ((b(((b((DAT_0012cca0) <= (f.dVar26))) != 0) || ((b(((b(((b((f.fVar42) <= (0.85))) != 0) || ((b((10.0) <= (f.param_19))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar35 = f32(f.fVar31); return f32(f.fVar31) })(); return b((f.param_23) <= (6.5)) })()) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b((54.0) <= (f.param_20))) != 0) || ((b((5.0) <= (f.param_16))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar35 = f32(f.param_16); return f32(f.param_16) })(); return b((f.dVar26) <= (3.9)) })()) != 0))) != 0))) != 0) && ((b(((b(((b((0x23f) < (f.param_14))) != 0) || ((b((f.param_22) <= (8.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar35 = f32(f.fVar31); return f32(f.fVar31) })(); return b((f.param_23) <= (8.0)) })()) != 0))) != 0))) != 0) { return 834 } else { return 676 }
        case 836: f.dVar26 = f.param_16; return 835
        case 837: if ((b(((b(((b((f.dVar40) <= (DAT_0012cdf8))) != 0) || ((b((f.dVar43) <= (DAT_0012cdf8))) != 0))) != 0) || ((b(((b((f.dVar44) <= (DAT_0012cdf8))) != 0) || ((b(((b(((b((f.param_20) <= (54.0))) != 0) && ((b(((b((f.param_16) <= (DAT_0012ce00))) != 0) || ((b((f.param_20) <= (42.0))) != 0))) != 0))) != 0) || ((b((4.0) <= (f.fVar31))) != 0))) != 0))) != 0))) != 0) { return 831 } else { return 836 }
        case 838: f.fVar21 = f32(abs(((f.param_5) - (f.param_4)))); return 837
        case 839: f.fVar20 = f32(((f.param_4) - (f.param_3))); return 838
        case 840: f.fVar19 = f32(abs(((f.param_4) - (f.param_5)))); return 839
        case 841: f.fVar31 = f32(2.7); return 840
        case 842: if ((b((DAT_0012cde8) <= (f.fVar31))) != 0) { return 841 } else { return 840 }
        case 843: f.fVar31 = f32(((((f.param_12) + (f.param_16))) * (0.5))); return 842
        case 844: if ((b((15.0) < (f.param_21))) != 0) { return 843 } else { return 840 }
        case 845: f.fVar31 = f32(3.0); return 840
        case 846: if ((b(((b((f.param_12) <= (3.5))) != 0) || ((b((f.param_12) <= (f.param_16))) != 0))) != 0) { return 844 } else { return 845 }
        case 847: if ((b(((b(((b((f.dVar39) < (DAT_0012cde0))) != 0) && ((b(((b(((b((1.5) < (f.fVar15))) != 0) || ((b((1.5) < (f.fVar13))) != 0))) != 0) || ((b((1.5) < (f.fVar14))) != 0))) != 0))) != 0) && ((b(((b((f.param_4) < (f.param_3))) != 0) || ((b(((b((f.param_5) < (f.param_4))) != 0) && ((b((8.0) < (f.param_22))) != 0))) != 0))) != 0))) != 0) { return 846 } else { return 840 }
        case 848: f.fVar31 = f32(f.param_12); return 840
        case 849: if ((b(((f.bVar5) != 0) || ((b((f.bVar3) != (f.bVar7))) != 0))) != 0) { return 848 } else { return 840 }
        case 850: f.bVar7 = b((0) != 0); return 849
        case 851: f.bVar5 = b((b((f.param_3) == (6.0))) != 0); return 850
        case 852: f.bVar3 = b((b((f.param_3) < (6.0))) != 0); return 851
        case 853: if ((b(!((b(((f.param_3)).isNaN)) != 0))) != 0) { return 852 } else { return 849 }
        case 854: f.bVar7 = b((1) != 0); return 853
        case 855: f.bVar5 = b((0) != 0); return 854
        case 856: f.bVar3 = b((0) != 0); return 855
        case 857: if ((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) { return 856 } else { return 849 }
        case 858: f.bVar7 = b((0) != 0); return 857
        case 859: f.bVar5 = b((1) != 0); return 858
        case 860: f.bVar3 = b((0) != 0); return 859
        case 861: f.bVar6 = b((0) != 0); return 860
        case 862: f.bVar4 = b((b((f.param_4) == (6.0))) != 0); return 861
        case 863: f.bVar2 = b((b((f.param_4) < (6.0))) != 0); return 862
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep27(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 864: if ((b(!((b(((f.param_4)).isNaN)) != 0))) != 0) { return 863 } else { return 860 }
        case 865: f.bVar6 = b((1) != 0); return 864
        case 866: f.bVar4 = b((0) != 0); return 865
        case 867: f.bVar2 = b((0) != 0); return 866
        case 868: if ((b((6.0) < (f.param_5))) != 0) { return 867 } else { return 860 }
        case 869: f.bVar6 = b((0) != 0); return 868
        case 870: f.bVar4 = b((1) != 0); return 869
        case 871: f.bVar2 = b((0) != 0); return 870
        case 872: f.fVar31 = f32(f.fVar19); return 840
        case 873: if ((b(!((f.bVar3) != 0))) != 0) { return 872 } else { return 840 }
        case 874: f.fVar31 = f32(2.7); return 873
        case 875: f.bVar3 = b((b((f.param_16) < (DAT_0012cde8))) != 0); return 874
        case 876: if ((b(((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar3 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.param_16)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012cde8)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 875 } else { return 874 }
        case 877: f.bVar3 = b((0) != 0); return 876
        case 878: f.bVar6 = b((0) != 0); return 877
        case 879: f.bVar4 = b((b((f.param_21) == (15.0))) != 0); return 878
        case 880: f.bVar2 = b((b((f.param_21) < (15.0))) != 0); return 879
        case 881: if ((b(!((b(((f.param_21)).isNaN)) != 0))) != 0) { return 880 } else { return 877 }
        case 882: f.bVar6 = b((1) != 0); return 881
        case 883: f.bVar4 = b((0) != 0); return 882
        case 884: f.bVar2 = b((0) != 0); return 883
        case 885: if ((b((((f.param_24) + (f.param_25))) < (0.0))) != 0) { return 884 } else { return 877 }
        case 886: f.bVar6 = b((0) != 0); return 885
        case 887: f.bVar4 = b((1) != 0); return 886
        case 888: f.bVar2 = b((0) != 0); return 887
        case 889: return 3
        case 890: if ((b(((b((f.param_26) < (1))) != 0) && ((b(((b(((b((60.0) < (f.param_20))) != 0) && ((b((f.param_16) < (f.fVar19))) != 0))) != 0) && ((b((3.0) < (f.fVar19))) != 0))) != 0))) != 0) { return 889 } else { return 888 }
        case 891: if ((b(((b((f.fVar32) <= (0.5))) != 0) || ((b((((f.param_5) - (f.param_3))) <= (0.5))) != 0))) != 0) { return 890 } else { return 840 }
        case 892: if ((b((abs(((f.fVar10) - (f.fVar32)))) <= (0.5))) != 0) { return 871 } else { return 891 }
        case 893: f.fVar31 = f32(2.7); return 840
        case 894: f.fVar31 = f32(f.fVar19); return 840
        case 895: if ((b(((f.bVar4) != 0) || ((b((f.bVar2) != (f.bVar6))) != 0))) != 0) { return 894 } else { return 840 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep28(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 896: f.fVar31 = f32(2.8); return 895
        case 897: f.bVar6 = b((0) != 0); return 896
        case 898: f.bVar4 = b((b((f.dVar40) == (2.8))) != 0); return 897
        case 899: f.bVar2 = b((b((f.dVar40) < (2.8))) != 0); return 898
        case 900: if ((b(!((b(((f.dVar40)).isNaN)) != 0))) != 0) { return 899 } else { return 896 }
        case 901: f.bVar6 = b((1) != 0); return 900
        case 902: f.bVar4 = b((0) != 0); return 901
        case 903: f.bVar2 = b((0) != 0); return 902
        case 904: if ((b(((b(!((f.bVar5) != 0))) != 0) && ((b((f.bVar3) == (f.bVar7))) != 0))) != 0) { return 903 } else { return 896 }
        case 905: f.bVar6 = b((0) != 0); return 904
        case 906: f.bVar4 = b((1) != 0); return 905
        case 907: f.bVar2 = b((0) != 0); return 906
        case 908: f.bVar7 = b((0) != 0); return 907
        case 909: f.bVar5 = b((b((f.dVar43) == (2.8))) != 0); return 908
        case 910: f.bVar3 = b((b((f.dVar43) < (2.8))) != 0); return 909
        case 911: if ((b(!((b(((f.dVar43)).isNaN)) != 0))) != 0) { return 910 } else { return 907 }
        case 912: f.bVar7 = b((1) != 0); return 911
        case 913: f.bVar5 = b((0) != 0); return 912
        case 914: f.bVar3 = b((0) != 0); return 913
        case 915: if ((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) { return 914 } else { return 907 }
        case 916: f.bVar7 = b((0) != 0); return 915
        case 917: f.bVar5 = b((1) != 0); return 916
        case 918: f.bVar3 = b((0) != 0); return 917
        case 919: f.bVar6 = b((0) != 0); return 918
        case 920: f.bVar4 = b((b((f.param_16) == (3.3))) != 0); return 919
        case 921: f.bVar2 = b((b((f.param_16) < (3.3))) != 0); return 920
        case 922: if ((b(!((b(((f.param_16)).isNaN)) != 0))) != 0) { return 921 } else { return 918 }
        case 923: f.bVar6 = b((1) != 0); return 922
        case 924: f.bVar4 = b((0) != 0); return 923
        case 925: f.bVar2 = b((0) != 0); return 924
        case 926: if ((b((7.5) < (f.param_19))) != 0) { return 925 } else { return 918 }
        case 927: f.bVar6 = b((0) != 0); return 926
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep29(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 928: f.bVar4 = b((1) != 0); return 927
        case 929: f.bVar2 = b((0) != 0); return 928
        case 930: if ((b(((b((72.0) < (f.param_20))) != 0) && ((b(((b(((b((1.2) < (f.fVar14))) != 0) || ((b((1.2) < (f.fVar15))) != 0))) != 0) || ((b((1.2) < (f.fVar13))) != 0))) != 0))) != 0) { return 929 } else { return 840 }
        case 931: if ((b(((b(((b(((b((4.0) < (f.param_5))) != 0) && ((b((f.param_16) < (f.fVar19))) != 0))) != 0) && ((b((3.0) < (f.fVar19))) != 0))) != 0) || ((b(((b(((b((15.0) < (f.param_21))) != 0) && ((b((f.param_16) < (3.3))) != 0))) != 0) && ((b((((((((f.param_28) - (f.param_27))) - (f.param_27))) + (f.param_29))) < (1.0))) != 0))) != 0))) != 0) { return 3 } else { return 930 }
        case 932: if ((b(((b(((b((f.param_3) <= (f.param_4))) != 0) && ((b((f.param_4) <= (f.param_5))) != 0))) != 0) || ((b(((b((f.fVar11) <= (0.5))) != 0) && ((b((f.fVar12) <= (0.5))) != 0))) != 0))) != 0) { return 892 } else { return 931 }
        case 933: if ((b(((b(((b((1.5) < (f.fVar15))) != 0) || ((b((1.5) < (f.fVar13))) != 0))) != 0) || ((b((1.5) < (f.fVar14))) != 0))) != 0) { return 932 } else { return 840 }
        case 934: f.fVar31 = f32(f.fVar19); return 933
        case 935: f.fVar19 = f32(((((f.param_12) + (f.param_16))) * (0.5))); return 2
        case 936: return 0
        case 937: return 1
        case 938: f.fVar19 = f32(0.25); return 937
        case 939: if ((b((2.0) < (f.fVar31))) != 0) { return 938 } else { return 936 }
        case 940: if ((b(((b((f.fVar42) <= (2.0))) != 0) && ((b((42.0) <= (f.param_20))) != 0))) != 0) { return 939 } else { return 2 }
        case 941: return 0
        case 942: if ((b(((b(((b(((b(((b((f.param_16) < (f.param_5))) != 0) && ((b((f.dVar43) < (((f.dVar26) + (0.3))))) != 0))) != 0) && ((b((f.param_3) < (f.param_16))) != 0))) != 0) && ((b((42.0) < (f.param_20))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar15) < (1.0))) != 0) && ((b((f.fVar14) < (1.0))) != 0))) != 0) && ((b(((b((0.0) < (f.fVar13))) != 0) && ((b(((b((0.0) < (f.fVar14))) != 0) && ((b((f.fVar13) < (1.0))) != 0))) != 0))) != 0))) != 0) && ((b((0.0) < (f.fVar15))) != 0))) != 0))) != 0) { return 941 } else { return 2 }
        case 943: if ((b(((b((f.dVar26) <= (DAT_0012cca0))) != 0) || ((b(((b((f.param_17) <= (f.param_18))) != 0) && ((b(((b((f.fVar37) <= (0.25))) != 0) || ((b((f.fVar42) <= (1.0))) != 0))) != 0))) != 0))) != 0) { return 940 } else { return 942 }
        case 944: f.fVar19 = f32(((((f.fVar31) * (f.fVar19))) + (f.param_12))); return 2
        case 945: f.fVar19 = f32(0.75); return 1
        case 946: if ((b(((b(((b((3.8) < (f.dVar40))) != 0) && ((b((f.param_14) < (0x360))) != 0))) != 0) || ((b(((b(((b((3.4) < (f.dVar40))) != 0) && ((b(((b((3.4) < (f.dVar43))) != 0) && ((b((3.4) < (f.dVar44))) != 0))) != 0))) != 0) && ((b(((b((f.param_16) <= (5.5))) != 0) || ((b(((b(((b((3.9) <= (f.dVar43))) != 0) && ((b((3.9) <= (f.dVar40))) != 0))) != 0) && ((b((3.9) <= (f.dVar44))) != 0))) != 0))) != 0))) != 0))) != 0) { return 945 } else { return 2 }
        case 947: if ((b(((b(((b((f.fVar31) <= (1.5))) != 0) || ((b((f.dVar26) <= (3.9))) != 0))) != 0) || ((b((3.9) <= (f.param_12))) != 0))) != 0) { return 943 } else { return 946 }
        case 948: f.fVar31 = f32(((f.param_16) - (f.param_12))); return 947
        case 949: if ((b((f.param_12) < (f.param_16))) != 0) { return 948 } else { return 2 }
        case 950: return 0
        case 951: if ((b(((b((f.param_16) <= (3.0))) != 0) || ((b((f.fVar42) <= (DAT_0012cca8))) != 0))) != 0) { return 950 } else { return 2 }
        case 952: if ((b(((b(((b(((b((f.fVar15) <= (0.0))) != 0) || ((b((f.fVar14) <= (0.0))) != 0))) != 0) || ((b((f.param_16) <= (f.param_12))) != 0))) != 0) || ((b((DAT_0012cca0) <= (f.dVar26))) != 0))) != 0) { return 949 } else { return 951 }
        case 953: f.dVar26 = f.param_16; return 952
        case 954: if ((b(((b(((b(((b((f.param_12) < (f.param_16))) != 0) && ((b((f.fVar37) < (0.5))) != 0))) != 0) && ((b(((b((f.fVar16) < (0.5))) != 0) && ((b(((b(((b(((b((f.fVar17) < (0.5))) != 0) && ((b((0.0) < (f.fVar18))) != 0))) != 0) && ((b((0.0) < (f.fVar17))) != 0))) != 0) && ((b(((b((f.fVar18) < (0.5))) != 0) && ((b((0.0) < (f.fVar16))) != 0))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar18) < (2.0))) != 0) && ((b(((b((f.fVar17) < (2.0))) != 0) && ((b((f.fVar16) < (2.0))) != 0))) != 0))) != 0) && ((b(((b((5.0) < (f.param_8))) != 0) && ((b(((b(((b((5.0) < (f.param_7))) != 0) && ((b((5.0) < (f.param_6))) != 0))) != 0) && ((b((f.fVar37) < (0.5))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b(((b(((b((f.fVar37) < (DAT_0012cdf0))) != 0) && ((b((f.fVar16) < (1.0))) != 0))) != 0) && ((b((f.fVar18) < (1.0))) != 0))) != 0) && ((b(((b((f.fVar17) < (1.0))) != 0) && ((b((f.param_12) < (f.param_16))) != 0))) != 0))) != 0) && ((b(((b((f.param_12) < (f.param_17))) != 0) && ((b((f.param_17) < (4.0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 0 } else { return 953 }
        case 955: return 2
        case 956: if ((b((2.0) < (((abs(f.param_16)) - (f.param_12))))) != 0) { return 955 } else { return 954 }
        case 957: f.fVar19 = f32(f.param_12); return 956
        case 958: if ((b((f.param_14) < (0x241))) != 0) { return 847 } else { return 957 }
        case 959: f.fVar31 = f32(f.param_12); return 958
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep30(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 960: f.fVar42 = f32(((f.param_18) - (f.param_16))); return 959
        case 961: f.fVar37 = f32(((f.param_17) - (f.param_16))); return 960
        case 962: f.dVar39 = f.param_16; return 961
        case 963: f.fVar32 = f32(((f.param_5) - (f.param_4))); return 962
        case 964: f.dVar44 = f.param_5; return 963
        case 965: f.dVar40 = f.param_3; return 964
        case 966: f.dVar43 = f.param_4; return 965
        case 967: f.fVar18 = f32(((f.param_17) - (f.param_8))); return 966
        case 968: f.fVar17 = f32(((f.param_17) - (f.param_7))); return 967
        case 969: f.fVar16 = f32(((f.param_17) - (f.param_6))); return 968
        case 970: f.fVar15 = f32(((f.param_16) - (f.param_5))); return 969
        case 971: f.fVar14 = f32(((f.param_16) - (f.param_4))); return 970
        case 972: f.fVar13 = f32(((f.param_16) - (f.param_3))); return 971
        case 973: f.fVar12 = f32(((f.param_4) - (f.param_5))); return 972
        case 974: f.fVar11 = f32(((f.param_3) - (f.param_4))); return 973
        case 975: f.fVar10 = f32(abs(((f.param_4) - (f.param_3)))); return 974
        case 976: f.fVar35 = f32(3.5); return 975
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustment_range(_ param_1: Ptr, _ param_2: Double, _ param_3: Double, _ param_4: Double, _ param_5: Double, _ param_6: Double, _ param_7: Double, _ param_8: Double, _ param_9: Double, _ param_10: Double, _ param_11: Double, _ param_12: Double, _ param_13: Double, _ param_14: Int32, _ param_15: Double, _ param_16: Double, _ param_17: Double, _ param_18: Double, _ param_19: Double, _ param_20: Double, _ param_21: Double, _ param_22: Double, _ param_23: Double, _ param_24: Double, _ param_25: Double, _ param_26: Int32, _ param_27: Double, _ param_28: Double, _ param_29: Double, _ param_30: Double) -> Double {
    let f: adjustmentrangeFrame = adjustmentrangeFrame(param_1, f32(param_2), f32(param_3), f32(param_4), f32(param_5), f32(param_6), f32(param_7), f32(param_8), f32(param_9), f32(param_10), f32(param_11), f32(param_12), f32(param_13), param_14, f32(param_15), f32(param_16), f32(param_17), f32(param_18), f32(param_19), f32(param_20), f32(param_21), f32(param_22), f32(param_23), f32(param_24), f32(param_25), param_26, f32(param_27), f32(param_28), f32(param_29), f32(param_30))
    var pc: Int32 = 976
    while (true) {
        switch pc / 32 {
            case 0: pc = adjustmentrangeStep0(f, pc)
            case 1: pc = adjustmentrangeStep1(f, pc)
            case 2: pc = adjustmentrangeStep2(f, pc)
            case 3: pc = adjustmentrangeStep3(f, pc)
            case 4: pc = adjustmentrangeStep4(f, pc)
            case 5: pc = adjustmentrangeStep5(f, pc)
            case 6: pc = adjustmentrangeStep6(f, pc)
            case 7: pc = adjustmentrangeStep7(f, pc)
            case 8: pc = adjustmentrangeStep8(f, pc)
            case 9: pc = adjustmentrangeStep9(f, pc)
            case 10: pc = adjustmentrangeStep10(f, pc)
            case 11: pc = adjustmentrangeStep11(f, pc)
            case 12: pc = adjustmentrangeStep12(f, pc)
            case 13: pc = adjustmentrangeStep13(f, pc)
            case 14: pc = adjustmentrangeStep14(f, pc)
            case 15: pc = adjustmentrangeStep15(f, pc)
            case 16: pc = adjustmentrangeStep16(f, pc)
            case 17: pc = adjustmentrangeStep17(f, pc)
            case 18: pc = adjustmentrangeStep18(f, pc)
            case 19: pc = adjustmentrangeStep19(f, pc)
            case 20: pc = adjustmentrangeStep20(f, pc)
            case 21: pc = adjustmentrangeStep21(f, pc)
            case 22: pc = adjustmentrangeStep22(f, pc)
            case 23: pc = adjustmentrangeStep23(f, pc)
            case 24: pc = adjustmentrangeStep24(f, pc)
            case 25: pc = adjustmentrangeStep25(f, pc)
            case 26: pc = adjustmentrangeStep26(f, pc)
            case 27: pc = adjustmentrangeStep27(f, pc)
            case 28: pc = adjustmentrangeStep28(f, pc)
            case 29: pc = adjustmentrangeStep29(f, pc)
            case 30: pc = adjustmentrangeStep30(f, pc)
            default: fatalError("bad C chunk: \(pc)")
        }
        if (pc == C_DONE) { return f.result }
    }
}

private final class ClippingfilterFrame {
    var param_1: Ptr
    var param_2: Ptr
    var param_3: Ptr
    var param_4: Double
    var param_5: Double
    var param_6: Double
    var param_7: Double
    var param_8: Double
    var param_9: Double
    var param_10: Double
    var param_11: Double
    var param_12: Double
    var param_13: Double
    var param_14: Int32
    var pjVar1: Ptr = Ptr(ByteBuffer(count: 0), 0)
    var iVar2: Int32 = 0
    var lVar3: Int32 = 0
    var lVar4: Int32 = 0
    var lVar5: Int32 = 0
    var uVar6: Int64 = 0
    var bVar7: Int32 = 0
    var bVar8: Int32 = 0
    var bVar9: Int32 = 0
    var bVar10: Int32 = 0
    var bVar11: Int32 = 0
    var bVar12: Int32 = 0
    var bVar13: Int32 = 0
    var iVar14: Int32 = 0
    var iVar15: Int32 = 0
    var iVar16: Int32 = 0
    var iVar17: Int32 = 0
    var lVar18: Int32 = 0
    var iVar19: Int32 = 0
    var iVar20: Int32 = 0
    var iVar21: Int32 = 0
    var fVar22: Double = 0.0
    var fVar23: Double = 0.0
    var fVar24: Double = 0.0
    var fVar25: Double = 0.0
    var fVar26: Double = 0.0
    var fVar27: Double = 0.0
    var fVar28: Double = 0.0
    var fVar29: Double = 0.0
    var uVar30: Int32 = 0
    var dVar31: Double = 0.0
    var dVar32: Double = 0.0
    var dVar33: Double = 0.0
    var dVar34: Double = 0.0
    var fVar35: Double = 0.0
    var fVar36: Double = 0.0
    var fVar37: Double = 0.0
    var dVar38: Double = 0.0
    var dVar39: Double = 0.0
    var fVar40: Double = 0.0
    var fVar41: Double = 0.0
    var dVar42: Double = 0.0
    var fVar43: Double = 0.0
    var fVar44: Double = 0.0
    var fVar45: Double = 0.0
    var fVar46: Double = 0.0
    var fVar47: Double = 0.0
    var dVar48: Double = 0.0
    var dVar49: Double = 0.0
    var fVar50: Double = 0.0
    var fVar51: Double = 0.0
    var fVar52: Double = 0.0
    var dVar53: Double = 0.0
    var fVar54: Double = 0.0
    var fVar55: Double = 0.0
    var fVar56: Double = 0.0
    var fVar57: Double = 0.0
    var fVar58: Double = 0.0
    var dVar59: Double = 0.0
    var fVar60: Double = 0.0
    var fVar61: Double = 0.0
    var dVar62: Double = 0.0
    var dVar63: Double = 0.0
    var fVar64: Double = 0.0
    var fVar65: Double = 0.0
    var fVar66: Double = 0.0
    var fVar67: Double = 0.0
    var fVar68: Double = 0.0
    var fVar69: Double = 0.0
    var fVar70: Double = 0.0
    var fVar71: Double = 0.0
    var fVar72: Double = 0.0
    var fVar73: Double = 0.0
    var fVar74: Double = 0.0
    var dVar75: Double = 0.0
    var fVar76: Double = 0.0
    var dVar77: Double = 0.0
    var fVar78: Double = 0.0
    var fVar79: Double = 0.0
    var fVar80: Double = 0.0
    var dVar81: Double = 0.0
    var fVar82: Double = 0.0
    var dVar83: Double = 0.0
    var local_178: Ptr = Ptr(ByteBuffer(count: 0), 0)
    var result: Int32 = 0
    init(_ param_1: Ptr, _ param_2: Ptr, _ param_3: Ptr, _ param_4: Double, _ param_5: Double, _ param_6: Double, _ param_7: Double, _ param_8: Double, _ param_9: Double, _ param_10: Double, _ param_11: Double, _ param_12: Double, _ param_13: Double, _ param_14: Int32) {
        self.param_1 = param_1
        self.param_2 = param_2
        self.param_3 = param_3
        self.param_4 = param_4
        self.param_5 = param_5
        self.param_6 = param_6
        self.param_7 = param_7
        self.param_8 = param_8
        self.param_9 = param_9
        self.param_10 = param_10
        self.param_11 = param_11
        self.param_12 = param_12
        self.param_13 = param_13
        self.param_14 = param_14
    }
}

private func ClippingfilterStep0(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 0: return 4321
        case 1: return 4313
        case 2: return 4287
        case 3: return 4285
        case 4: return 4277
        case 5: return 4276
        case 6: return 4274
        case 7: return 4272
        case 8: return 4270
        case 9: return 4682
        case 10: return 4678
        case 11: return 4677
        case 12: return 4675
        case 13: return 4674
        case 14: return 4671
        case 15: return 4656
        case 16: return 4655
        case 17: return 4631
        case 18: return 4629
        case 19: return 4606
        case 20: return 4574
        case 21: return 4572
        case 22: return 4553
        case 23: return 4561
        case 24: return 4539
        case 25: return 4526
        case 26: return 4507
        case 27: return 4471
        case 28: return 4465
        case 29: return 4452
        case 30: return 4481
        case 31: return 4485
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep1(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 32: return 4480
        case 33: return 4487
        case 34: return 4449
        case 35: return 4444
        case 36: return 4413
        case 37: return 4398
        case 38: return 4396
        case 39: return 4366
        case 40: return 4353
        case 41: return 4340
        case 42: return 4268
        case 43: return 4207
        case 44: return 4183
        case 45: return 4180
        case 46: return 4153
        case 47: return 4150
        case 48: return 4146
        case 49: return 4145
        case 50: return 4142
        case 51: return 4118
        case 52: return 4063
        case 53: return 4033
        case 54: return 4021
        case 55: return 4003
        case 56: return 4093
        case 57: return 4101
        case 58: return 4001
        case 59: return 3999
        case 60: return 3997
        case 61: return 3996
        case 62: return 4193
        case 63: return 4187
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep2(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 64: return 4184
        case 65: return 4208
        case 66: return 4218
        case 67: return 4221
        case 68: return 4233
        case 69: return 3994
        case 70: return 3992
        case 71: return 4252
        case 72: return 3970
        case 73: return 3979
        case 74: return 3968
        case 75: return 3850
        case 76: return 3847
        case 77: return 3928
        case 78: return 3903
        case 79: return 3779
        case 80: return 3726
        case 81: return 3749
        case 82: return 3691
        case 83: return 3682
        case 84: return 3660
        case 85: return 3616
        case 86: return 3573
        case 87: return 3560
        case 88: return 3559
        case 89: return 3518
        case 90: return 3516
        case 91: return 3506
        case 92: return 3539
        case 93: return 3489
        case 94: return 3483
        case 95: return 3547
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep3(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 96: return 3481
        case 97: return 3463
        case 98: return 3462
        case 99: return 3588
        case 100: return 3587
        case 101: return 3669
        case 102: return 3662
        case 103: return 3461
        case 104: return 3385
        case 105: return 3384
        case 106: return 3413
        case 107: return 3399
        case 108: return 3353
        case 109: return 1156
        case 110: return 1135
        case 111: return 1131
        case 112: return 1047
        case 113: return 1029
        case 114: return 1028
        case 115: return 1027
        case 116: return 1023
        case 117: return 1021
        case 118: return 988
        case 119: return 981
        case 120: return 977
        case 121: return 972
        case 122: return 966
        case 123: return 957
        case 124: return 951
        case 125: return 949
        case 126: return 899
        case 127: return 880
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep4(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 128: return 858
        case 129: return 853
        case 130: return 1114
        case 131: return 1109
        case 132: return 1103
        case 133: return 1087
        case 134: return 1083
        case 135: return 1076
        case 136: return 1070
        case 137: return 1060
        case 138: return 1056
        case 139: return 852
        case 140: return 851
        case 141: return 840
        case 142: return 832
        case 143: return 828
        case 144: return 826
        case 145: return 819
        case 146: return 815
        case 147: return 811
        case 148: return 796
        case 149: return 793
        case 150: return 803
        case 151: return 673
        case 152: return 706
        case 153: return 720
        case 154: return 715
        case 155: return 671
        case 156: return 663
        case 157: return 658
        case 158: return 667
        case 159: return 647
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep5(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 160: return 625
        case 161: return 594
        case 162: return 587
        case 163: return 571
        case 164: return 556
        case 165: return 553
        case 166: return 541
        case 167: return 516
        case 168: return 513
        case 169: return 505
        case 170: return 491
        case 171: return 485
        case 172: return 466
        case 173: return 451
        case 174: return 447
        case 175: return 432
        case 176: return 416
        case 177: return 422
        case 178: return 407
        case 179: return 402
        case 180: return 398
        case 181: return 396
        case 182: return 392
        case 183: return 1488
        case 184: return 1476
        case 185: return 1434
        case 186: return 1402
        case 187: return 1413
        case 188: return 1388
        case 189: return 1346
        case 190: return 1344
        case 191: return 1300
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep6(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 192: return 1291
        case 193: return 1276
        case 194: return 1250
        case 195: return 1243
        case 196: return 1234
        case 197: return 1212
        case 198: return 1201
        case 199: return 1194
        case 200: return 1187
        case 201: return 1172
        case 202: return 391
        case 203: return 3085
        case 204: return 1668
        case 205: return 1654
        case 206: return 1630
        case 207: return 1636
        case 208: return 1635
        case 209: return 1596
        case 210: return 1918
        case 211: return 1809
        case 212: return 1713
        case 213: return 1741
        case 214: return 1739
        case 215: return 1738
        case 216: return 1736
        case 217: return 1751
        case 218: return 2109
        case 219: return 2129
        case 220: return 2136
        case 221: return 2082
        case 222: return 2070
        case 223: return 2038
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep7(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 224: return 1991
        case 225: return 1967
        case 226: return 1953
        case 227: return 1944
        case 228: return 2198
        case 229: return 2197
        case 230: return 2232
        case 231: return 2257
        case 232: return 2290
        case 233: return 2271
        case 234: return 2270
        case 235: return 2280
        case 236: return 2278
        case 237: return 2334
        case 238: return 2327
        case 239: return 2362
        case 240: return 2359
        case 241: return 2370
        case 242: return 2355
        case 243: return 2380
        case 244: return 3027
        case 245: return 3014
        case 246: return 2966
        case 247: return 2854
        case 248: return 2863
        case 249: return 2940
        case 250: return 2935
        case 251: return 2910
        case 252: return 2904
        case 253: return 2921
        case 254: return 2901
        case 255: return 2951
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep8(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 256: return 2808
        case 257: return 2800
        case 258: return 2798
        case 259: return 2766
        case 260: return 2757
        case 261: return 2745
        case 262: return 2786
        case 263: return 2780
        case 264: return 2719
        case 265: return 2513
        case 266: return 2505
        case 267: return 2508
        case 268: return 2432
        case 269: return 2545
        case 270: return 2536
        case 271: return 2532
        case 272: return 2527
        case 273: return 2518
        case 274: return 2609
        case 275: return 2607
        case 276: return 2587
        case 277: return 2708
        case 278: return 2699
        case 279: return 2697
        case 280: return 2686
        case 281: return 2682
        case 282: return 2680
        case 283: return 2678
        case 284: return 2670
        case 285: return 2666
        case 286: return 2622
        case 287: return 2619
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep9(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 288: return 2618
        case 289: return 2415
        case 290: return 2411
        case 291: return 3066
        case 292: return 3069
        case 293: return 2394
        case 294: return 3284
        case 295: return 3271
        case 296: return 3294
        case 297: return 3288
        case 298: return 3249
        case 299: return 3201
        case 300: return 3104
        case 301: return 3162
        case 302: return 3156
        case 303: return 3115
        case 304: return 3146
        case 305: return 3195
        case 306: return 3203
        case 307: return 3208
        case 308: return 3211
        case 309: return 3216
        case 310: return 3217
        case 311: return 3228
        case 312: return 3221
        case 313: return 3243
        case 314: return 3102
        case 315: return 3086
        case 316: return 390
        case 317: return 351
        case 318: return 345
        case 319: return 342
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep10(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 320: return 376
        case 321: return 373
        case 322: return 369
        case 323: return 341
        case 324: return C_DONE
        case 325: writeF32(f.param_1.plus(0x250), f32(f.fVar54)); return 324
        case 326: writeF32(f.param_3.plus(0x24), f32(f.param_9)); return 325
        case 327: writeI32(f.param_1.plus(8), f.uVar30); return 326
        case 328: f.uVar30 = Calibration_baseline(f.param_3, f.param_9, f.fVar55, f.fVar78, readF32(f.param_1.plus(0x178)), readF32(f.param_1.plus(0x144)), readF32(f.param_1.plus(0x150)), f.fVar35, f.param_14); return 327
        case 329: writeI32(f.param_1.plus(0x270), f.iVar19); return 328
        case 330: f.iVar19 = ((readI32(f.param_1.plus(0x270))) &+ (1)); return 329
        case 331: if ((b(((b((f.param_5) < (7.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar24 = f32(((((((((((((f.fVar22) + (0.0))) + (f.fVar40))) + (f.fVar57))) + (f.fVar23))) + (f.param_7))) / (5.0))); return f32(((((((((((((f.fVar22) + (0.0))) + (f.fVar40))) + (f.fVar57))) + (f.fVar23))) + (f.param_7))) / (5.0))) })(); return b((((((((((((((((((((((f.fVar22) - (f.fVar24))) * (((f.fVar22) - (f.fVar24))))) + (0.0))) + (((((f.fVar40) - (f.fVar24))) * (((f.fVar40) - (f.fVar24))))))) + (((((f.fVar57) - (f.fVar24))) * (((f.fVar57) - (f.fVar24))))))) + (((((f.fVar23) - (f.fVar24))) * (((f.fVar23) - (f.fVar24))))))) + (((((f.param_7) - (f.fVar24))) * (((f.param_7) - (f.fVar24))))))) / (5.0))) * (100.0))) + (5.0))) <= (5.1)) })()) != 0))) != 0) { return 330 } else { return 329 }
        case 332: writeF32(f.param_1.plus(0x1c), f32(f.param_7)); return 331
        case 333: writeF32(f.param_1.plus(0x18), f32(f.fVar23)); return 332
        case 334: writeF32(f.param_1.plus(0x14), f32(f.fVar57)); return 333
        case 335: writeF32(f.param_1.plus(0x10), f32(f.fVar40)); return 334
        case 336: writeF32(f.param_1.plus(0xc), f32(f.fVar22)); return 335
        case 337: f.iVar19 = 0; return 336
        case 338: f.fVar23 = f32(readF32(f.param_1.plus(0x1c))); return 337
        case 339: f.fVar57 = f32(readF32(f.param_1.plus(0x18))); return 338
        case 340: f.fVar40 = f32(readF32(f.param_1.plus(0x14))); return 339
        case 341: f.fVar22 = f32(readF32(f.param_1.plus(0x10))); return 340
        case 342: f.fVar54 = f32(((f.fVar70) * (0.75))); return 323
        case 343: return 323
        case 344: if ((b(((b(((b((f.param_14) < (0x120))) != 0) || ((b(((b((DAT_0012cde8) <= (f.dVar31))) != 0) || ((b((f.fVar70) <= (1.5))) != 0))) != 0))) != 0) || ((b(((b((((f.fVar55) + (f.fVar70))) <= (3.9))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1d8))) <= (6.8))) != 0) && ((b((readF32(f.param_1.plus(0x1d4))) <= (6.8))) != 0))) != 0))) != 0))) != 0) { return 343 } else { return 319 }
        case 345: f.fVar54 = f32(f.fVar70); return 344
        case 346: return 322
        case 347: if ((b(((b(((b(((b((f.fVar55) < (3.5))) != 0) && ((b(((b((0x11f) < (f.param_14))) != 0) && ((b((f.iVar14) < (0x24))) != 0))) != 0))) != 0) && ((b((3.9) < (f.fVar54))) != 0))) != 0) || ((b(((b(((b((f.fVar55) < (1.0))) != 0) && ((b(((b((0x11f) < (f.param_14))) != 0) && ((b((f.iVar14) < (0x24))) != 0))) != 0))) != 0) && ((b((DAT_0012cca8) < (f.dVar38))) != 0))) != 0))) != 0) { return 346 } else { return 318 }
        case 348: return 317
        case 349: if ((b(((b((0.7) < (f.dVar38))) != 0) && ((b((((f.bVar7) & b((6.8) < (readF32(f.param_1.plus(0x1d4)))))) != 0)) != 0))) != 0) { return 348 } else { return 347 }
        case 350: return 319
        case 351: if ((b((DAT_0012ce68) < (readF32(f.param_1.plus(0x22c))))) != 0) { return 350 } else { return 347 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep11(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 352: if ((b(((b(!((b((((f.bVar7) ^ 1)) != 0)) != 0))) != 0) && ((b((0.7) < (f.dVar38))) != 0))) != 0) { return 317 } else { return 347 }
        case 353: if ((b((readF32(f.param_1.plus(0x1d8))) <= (6.8))) != 0) { return 349 } else { return 352 }
        case 354: if ((b(((b((f.dVar31) < (2.8))) != 0) && ((b((3.0) < (f.fVar54))) != 0))) != 0) { return 353 } else { return 347 }
        case 355: return 322
        case 356: if ((b(((b(((b(((b((f.dVar31) < (3.3))) != 0) && ((b((3.9) < (f.fVar54))) != 0))) != 0) && ((b(((b((DAT_0012cd18) < (readF32(f.param_1.plus(0x1d8))))) != 0) || ((b((DAT_0012cd18) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0))) != 0) || ((b(((b((f.dVar31) < (2.8))) != 0) && ((b(((b((3.9) < (f.fVar54))) != 0) && ((b(((b(((b((DAT_0012cf28) < (readF32(f.param_1.plus(0x1d8))))) != 0) || ((b((DAT_0012cf28) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0) && ((b((0.35) < (f.fVar28))) != 0))) != 0))) != 0))) != 0))) != 0) { return 355 } else { return 354 }
        case 357: f.fVar54 = f32(((f.fVar55) + (f.fVar70))); return 356
        case 358: return 323
        case 359: if ((b(((b((f.fVar70) < (0.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = f.fVar70; return f.fVar70 })(); _ = ({ () -> Double in f.fVar54 = f32(f.fVar70); return f32(f.fVar70) })(); return b(((b((((f.bVar9) ^ 1)) != 0)) != 0) || ((b((f.dVar38) <= (DAT_0012ccb0))) != 0)) })()) != 0))) != 0) { return 358 } else { return 357 }
        case 360: f.fVar54 = f32(0.0); return 359
        case 361: return 323
        case 362: f.fVar54 = f32(((f.fVar70) * (0.5))); return 361
        case 363: if ((b(!((f.bVar9) != 0))) != 0) { return 362 } else { return 361 }
        case 364: f.bVar9 = b((b((((f.fVar55) + (f.fVar70))) < (3.5))) != 0); return 363
        case 365: if ((b(((b((readF32(f.param_1.plus(0x1d8))) < (7.8))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar9 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((((f.fVar55) + (f.fVar70)))).isNaN)) != 0)) })()) != 0))) != 0) { return 364 } else { return 363 }
        case 366: f.bVar9 = b((0) != 0); return 365
        case 367: if ((b(((b(((b((f.dVar42) < (DAT_0012cde0))) != 0) && ((b((f.iVar14) < (0x24))) != 0))) != 0) && ((b(((b((6.8) < (readF32(f.param_1.plus(0x1d8))))) != 0) || ((b((6.8) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0))) != 0) { return 366 } else { return 361 }
        case 368: if ((b(((b((f.dVar42) < (DAT_0012cca0))) != 0) && ((b(((b(((b((f.iVar14) < (0x3c))) != 0) && ((b((4.5) < (f.fVar22))) != 0))) != 0) && ((b((DAT_0012cc40) < (((f.fVar22) - (f.fVar78))))) != 0))) != 0))) != 0) { return 367 } else { return 360 }
        case 369: f.fVar54 = f32(((f.fVar70) * (0.5))); return 323
        case 370: return 323
        case 371: if ((b(((b(((b(((b((DAT_0012cde0) <= (f.dVar42))) != 0) || ((b((0x26) < (f.iVar14))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1d8))) <= (6.8))) != 0) && ((b((readF32(f.param_1.plus(0x1d4))) <= (6.8))) != 0))) != 0))) != 0) || ((b(((b(((b(((b((((f.bVar11) ^ 1)) != 0)) != 0) || ((b((f.fVar70) <= (0.0))) != 0))) != 0) || ((b((readI32(f.local_178)) != (1))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar54 = f32(0.0); return f32(0.0) })(); return b((f.dVar38) < (0.3)) })()) != 0))) != 0))) != 0) { return 370 } else { return 322 }
        case 372: return 318
        case 373: if ((b(((b(((b(((b((3.5) <= (f.fVar55))) != 0) || ((b(((b((f.param_14) < (0x120))) != 0) || ((b((0x23) < (f.iVar14))) != 0))) != 0))) != 0) || ((b((f.fVar54) <= (3.9))) != 0))) != 0) && ((b(((b(((b((1.0) <= (f.fVar55))) != 0) || ((b(((b((f.param_14) < (0x120))) != 0) || ((b((0x23) < (f.iVar14))) != 0))) != 0))) != 0) || ((b((f.dVar38) <= (DAT_0012cca8))) != 0))) != 0))) != 0) { return 372 } else { return 322 }
        case 374: return 319
        case 375: return 321
        case 376: if ((b((readF32(f.param_1.plus(0x22c))) <= (DAT_0012ce68))) != 0) { return 375 } else { return 374 }
        case 377: return 321
        case 378: if ((b(((b((((f.bVar7) ^ 1)) != 0)) != 0) || ((b((f.dVar38) <= (0.7))) != 0))) != 0) { return 377 } else { return 320 }
        case 379: return 321
        case 380: return 320
        case 381: if ((b(((b((0.7) < (f.dVar38))) != 0) && ((b((((f.bVar7) & b((6.8) < (readF32(f.param_1.plus(0x1d4)))))) != 0)) != 0))) != 0) { return 380 } else { return 379 }
        case 382: if ((b((readF32(f.param_1.plus(0x1d8))) <= (6.8))) != 0) { return 381 } else { return 378 }
        case 383: if ((b(((b((f.dVar31) < (2.8))) != 0) && ((b((2.9) < (f.fVar54))) != 0))) != 0) { return 382 } else { return 321 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep12(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 384: if ((b(((b(((b((3.3) <= (f.dVar31))) != 0) || ((b((f.fVar54) <= (3.9))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1d8))) <= (DAT_0012cd18))) != 0) && ((b((readF32(f.param_1.plus(0x1d4))) <= (DAT_0012cd18))) != 0))) != 0))) != 0) { return 383 } else { return 322 }
        case 385: f.fVar54 = f32(((f.fVar55) + (f.fVar70))); return 384
        case 386: if ((b(((b((((f.bVar9) ^ 1)) != 0)) != 0) || ((b((f.dVar38) <= (DAT_0012ccb0))) != 0))) != 0) { return 371 } else { return 385 }
        case 387: f.dVar38 = f.fVar70; return 386
        case 388: if ((b(((b((f.param_12) < (10.5))) != 0) || ((b((f.fVar22) < (4.3))) != 0))) != 0) { return 368 } else { return 387 }
        case 389: f.fVar54 = f32(f.fVar70); return 388
        case 390: f.fVar22 = f32(readF32(f.param_1.plus(0x234))); return 389
        case 391: f.fVar70 = f32(f32(f.dVar62)); return 316
        case 392: f.dVar62 = ((f.dVar77) - (f.dVar34)); return 202
        case 393: f.dVar77 = 3.9; return 182
        case 394: return 316
        case 395: if ((b((0.0) <= (((f.dVar31) + (-(3.9)))))) != 0) { return 394 } else { return 393 }
        case 396: f.fVar70 = f32(0.0); return 395
        case 397: return 143
        case 398: f.dVar75 = 3.9; return 397
        case 399: return 179
        case 400: if ((b((((f.dVar49) + (-(3.9)))) < (0.5))) != 0) { return 399 } else { return 180 }
        case 401: return 202
        case 402: f.dVar62 = ((((((7.8) - (f.dVar49))) - (f.dVar63))) * (0.5)); return 401
        case 403: f.dVar49 = f.dVar31; return 179
        case 404: if ((b((1.0) < (f.fVar55))) != 0) { return 403 } else { return 179 }
        case 405: if ((b(((b((f.fVar28) < (1.0))) != 0) && ((b((((f.dVar49) + (-(3.9)))) < (0.5))) != 0))) != 0) { return 404 } else { return 400 }
        case 406: return 202
        case 407: f.dVar62 = ((((((f.dVar53) - (f.dVar63))) - (f.dVar31))) * (0.5)); return 406
        case 408: f.dVar53 = 7.8; return 178
        case 409: if ((b(((b(((b((f.fVar55) < (f.fVar22))) != 0) && ((b((((f.dVar31) + (-(3.9)))) < (0.0))) != 0))) != 0) && ((b(((b((f.fVar28) < (0.85))) != 0) && ((b((f.fVar60) < (1.0))) != 0))) != 0))) != 0) { return 408 } else { return 405 }
        case 410: if ((b((((f.dVar63) + (-(3.9)))) < (0.0))) != 0) { return 409 } else { return 181 }
        case 411: return 316
        case 412: f.fVar70 = f32(((((((9.0) - (f.fVar54))) - (f.fVar22))) * (0.5))); return 411
        case 413: return 176
        case 414: if ((b((f.fVar55) <= (1.0))) != 0) { return 413 } else { return 412 }
        case 415: f.fVar54 = f32(f.fVar55); return 414
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep13(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 416: f.fVar54 = f32(f.fVar35); return 412
        case 417: return 177
        case 418: if ((b((f.fVar35) <= (f.fVar22))) != 0) { return 417 } else { return 176 }
        case 419: if ((b((f.fVar28) < (DAT_0012cdf0))) != 0) { return 415 } else { return 418 }
        case 420: f.fVar70 = f32(f32(((4.5) - (f.dVar63)))); return 411
        case 421: return 180
        case 422: if ((b((1.0) < (((4.5) - (f.dVar63))))) != 0) { return 421 } else { return 420 }
        case 423: if ((b((((f.dVar49) + (-(4.5)))) < (0.5))) != 0) { return 419 } else { return 177 }
        case 424: return 219
        case 425: f.fVar22 = f32(((((9.0) - (f.fVar22))) - (f.fVar55))); return 424
        case 426: if ((b(((b(((b(((b((f.fVar55) < (f.fVar22))) != 0) && ((b((((f.dVar31) + (-(4.5)))) < (0.0))) != 0))) != 0) && ((b((f.fVar28) < (DAT_0012ccb8))) != 0))) != 0) && ((b((f.fVar60) < (1.0))) != 0))) != 0) { return 425 } else { return 423 }
        case 427: return 316
        case 428: if ((b((0.0) <= (((f.dVar63) + (-(4.5)))))) != 0) { return 427 } else { return 426 }
        case 429: f.fVar70 = f32(0.0); return 428
        case 430: if ((b(((b((f.fVar52) < (6.5))) != 0) && ((b((f.fVar79) < (6.5))) != 0))) != 0) { return 429 } else { return 410 }
        case 431: return 316
        case 432: f.fVar70 = f32(((3.5) - (f.param_4))); return 431
        case 433: return 182
        case 434: if ((b((2.0) <= (f.fVar55))) != 0) { return 433 } else { return 175 }
        case 435: f.dVar34 = f.dVar38; return 434
        case 436: f.dVar77 = DAT_0012cde0; return 435
        case 437: return 316
        case 438: if ((b((3.5) <= (f.param_4))) != 0) { return 437 } else { return 436 }
        case 439: f.fVar70 = f32(0.0); return 438
        case 440: return 202
        case 441: f.dVar62 = ((DAT_0012cde0) - (f.dVar31)); return 440
        case 442: if ((b(((b((((f.dVar31) + (DAT_0012ce50))) < (0.0))) != 0) && ((b((f.fVar28) < (1.0))) != 0))) != 0) { return 441 } else { return 439 }
        case 443: return 202
        case 444: return 173
        case 445: if ((b(((b((0.0) <= (((f.dVar31) + (DAT_0012ce50))))) != 0) || ((b((0.5) <= (f.fVar28))) != 0))) != 0) { return 444 } else { return 443 }
        case 446: f.dVar62 = ((((((DAT_0012d010) - (f.dVar63))) - (f.dVar31))) * (0.5)); return 445
        case 447: if ((b((((f.dVar63) + (DAT_0012ce50))) < (0.0))) != 0) { return 446 } else { return 442 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep14(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 448: return 172
        case 449: if ((b(((b(((b((f.fVar23) < (5.5))) != 0) && ((b((f.fVar52) < (7.0))) != 0))) != 0) && ((b((f.fVar79) < (7.0))) != 0))) != 0) { return 448 } else { return 174 }
        case 450: return 202
        case 451: f.dVar62 = ((f.dVar62) * (0.5)); return 450
        case 452: f.dVar62 = ((((((DAT_0012cd18) - (f.dVar63))) - (f.dVar31))) * (0.5)); return 173
        case 453: return 202
        case 454: f.dVar62 = ((((((DAT_0012cd18) - (f.dVar63))) - (f.dVar31))) * (0.5)); return 453
        case 455: if ((b(((b((((f.dVar31) + (DAT_0012cf58))) < (0.0))) != 0) && ((b((f.fVar28) < (DAT_0012cdf0))) != 0))) != 0) { return 454 } else { return 452 }
        case 456: return 182
        case 457: return 202
        case 458: f.dVar62 = ((DAT_0012cdf8) - (f.dVar38)); return 457
        case 459: if ((b((2.0) <= (f.fVar55))) != 0) { return 458 } else { return 456 }
        case 460: f.dVar34 = f.dVar38; return 459
        case 461: f.dVar77 = DAT_0012cde0; return 460
        case 462: return 316
        case 463: if ((b(((b((DAT_0012cdf8) <= (f.dVar38))) != 0) || ((b((7.5) <= (f.fVar52))) != 0))) != 0) { return 462 } else { return 461 }
        case 464: f.fVar70 = f32(0.0); return 463
        case 465: if ((b(((b((0.0) <= (((f.dVar31) + (DAT_0012cf58))))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar77 = DAT_0012cde0; return DAT_0012cde0 })(); return b((1.0) <= (f.fVar28)) })()) != 0))) != 0) { return 464 } else { return 456 }
        case 466: if ((b((0.0) <= (((f.dVar63) + (DAT_0012cf58))))) != 0) { return 465 } else { return 455 }
        case 467: return 174
        case 468: if ((b((5.5) <= (f.fVar23))) != 0) { return 467 } else { return 172 }
        case 469: if ((b((f.fVar79) < (6.0))) != 0) { return 468 } else { return 449 }
        case 470: return 165
        case 471: return 129
        case 472: return 166
        case 473: if ((b(((b((0.0) <= (((f.fVar55) + (-(3.0)))))) != 0) || ((b((DAT_0012ccb8) <= (f.fVar28))) != 0))) != 0) { return 472 } else { return 471 }
        case 474: if ((b((((f.fVar22) + (-(3.0)))) < (0.0))) != 0) { return 473 } else { return 470 }
        case 475: if ((b(((b((8.0) < (f.fVar52))) != 0) && ((b((DAT_0012cc40) < (f.fVar28))) != 0))) != 0) { return 474 } else { return 469 }
        case 476: return 316
        case 477: return 202
        case 478: f.dVar62 = ((DAT_0012ce18) - (f.dVar49)); return 477
        case 479: return 182
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep15(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 480: if ((b(((b((1.0) <= (f.fVar55))) != 0) || ((b((0.0) <= (((f.dVar49) + (DAT_0012d018))))) != 0))) != 0) { return 479 } else { return 478 }
        case 481: if ((b((((f.dVar31) + (DAT_0012d018))) < (0.0))) != 0) { return 480 } else { return 476 }
        case 482: f.fVar70 = f32(0.0); return 481
        case 483: if ((b(((b(((b(((b((0) < (f.iVar16))) != 0) && ((b((8.0) < (f.fVar52))) != 0))) != 0) && ((b((0) < (f.iVar17))) != 0))) != 0) && ((b(((b(((b((8.0) < (f.fVar79))) != 0) && ((b((f.fVar79) < (f.fVar52))) != 0))) != 0) && ((b((12.5) < (f.fVar57))) != 0))) != 0))) != 0) { return 482 } else { return 475 }
        case 484: return 202
        case 485: f.dVar62 = ((((f.dVar49) - (f.dVar63))) * (0.5)); return 484
        case 486: f.dVar49 = ((7.6) - (f.dVar63)); return 171
        case 487: return 169
        case 488: f.dVar63 = 3.8; return 487
        case 489: if ((b((0.5) <= (((f.dVar63) + (-(3.8)))))) != 0) { return 488 } else { return 486 }
        case 490: return 202
        case 491: f.dVar62 = ((((((7.6) - (f.dVar38))) - (f.dVar49))) * (0.5)); return 490
        case 492: if ((b((((f.dVar49) + (-(3.8)))) < (0.0))) != 0) { return 170 } else { return 489 }
        case 493: f.dVar38 = f.dVar31; return 492
        case 494: return 316
        case 495: f.fVar70 = f32(((3.8) - (f.fVar36))); return 494
        case 496: if ((b(((b((f.dVar38) < (3.8))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((((f.param_4) + (0.0))) < (3.8)) })()) != 0))) != 0) { return 495 } else { return 494 }
        case 497: f.fVar70 = f32(0.0); return 496
        case 498: if ((b((0.0) <= (((f.dVar31) + (-(3.8)))))) != 0) { return 497 } else { return 493 }
        case 499: return 143
        case 500: f.dVar75 = 3.8; return 499
        case 501: return 170
        case 502: if ((b((((f.dVar49) + (-(3.8)))) < (0.5))) != 0) { return 501 } else { return 500 }
        case 503: f.dVar38 = f.dVar63; return 502
        case 504: return 202
        case 505: f.dVar62 = ((((f.dVar63) - (f.dVar31))) * (0.5)); return 504
        case 506: f.dVar63 = ((7.6) - (f.dVar63)); return 169
        case 507: if ((b((f.fVar28) < (1.0))) != 0) { return 506 } else { return 503 }
        case 508: if ((b(((b((((f.dVar31) + (-(3.8)))) < (0.0))) != 0) && ((b(((b((0.5) < (f.fVar55))) != 0) || ((b((f.fVar28) < (0.85))) != 0))) != 0))) != 0) { return 507 } else { return 500 }
        case 509: if ((b((((f.dVar63) + (-(3.8)))) < (0.0))) != 0) { return 508 } else { return 498 }
        case 510: if ((b(((b(((b(((b((f.fVar52) < (8.0))) != 0) && ((b((f.iVar19) == (1))) != 0))) != 0) && ((b((f.fVar52) < (7.0))) != 0))) != 0) && ((b((((f.fVar40) - (readF32(f.param_1.plus(0x268))))) < (4.0))) != 0))) != 0) { return 509 } else { return 483 }
        case 511: return 147
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep16(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 512: f.dVar77 = DAT_0012cde0; return 511
        case 513: f.dVar38 = ((f.dVar31) + (DAT_0012ce50)); return 512
        case 514: return 178
        case 515: return 143
        case 516: if ((b((0.0) <= (f.dVar38))) != 0) { return 515 } else { return 514 }
        case 517: if ((b((((f.dVar63) + (DAT_0012ce50))) < (0.0))) != 0) { return 167 } else { return 168 }
        case 518: f.dVar53 = DAT_0012d010; return 517
        case 519: f.dVar75 = DAT_0012cde0; return 518
        case 520: f.dVar38 = ((f.dVar31) + (DAT_0012ce50)); return 519
        case 521: return 147
        case 522: return 167
        case 523: if ((b((((f.dVar63) + (DAT_0012d020))) < (0.0))) != 0) { return 522 } else { return 521 }
        case 524: f.dVar77 = DAT_0012cde8; return 523
        case 525: f.dVar53 = DAT_0012d028; return 524
        case 526: f.dVar75 = DAT_0012cde8; return 525
        case 527: f.dVar38 = ((f.dVar31) + (DAT_0012d020)); return 526
        case 528: if ((b((1.5) <= (f.fVar55))) != 0) { return 527 } else { return 520 }
        case 529: return 147
        case 530: return 131
        case 531: f.dVar63 = ((DAT_0012ce48) - (f.dVar63)); return 530
        case 532: return 143
        case 533: if ((b((0.0) <= (f.dVar38))) != 0) { return 532 } else { return 531 }
        case 534: f.dVar75 = DAT_0012ce18; return 533
        case 535: if ((b((((f.dVar63) + (DAT_0012d018))) < (0.0))) != 0) { return 534 } else { return 529 }
        case 536: f.dVar38 = ((f.dVar31) + (DAT_0012d018)); return 535
        case 537: if ((b(((b((7.5) < (f.fVar52))) != 0) && ((b((7.5) < (f.fVar79))) != 0))) != 0) { return 536 } else { return 528 }
        case 538: if ((b((0.35) < (readF32(f.param_1.plus(0x1a0))))) != 0) { return 537 } else { return 510 }
        case 539: f.dVar77 = DAT_0012ce18; return 538
        case 540: return 316
        case 541: f.fVar70 = f32(((3.0) - (f.fVar22))); return 540
        case 542: return 157
        case 543: if ((b((((f.fVar35) + (-(3.0)))) < (0.0))) != 0) { return 542 } else { return 166 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep17(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 544: f.fVar54 = f32(f.fVar35); return 543
        case 545: return 129
        case 546: if ((b(((b((((f.fVar55) + (-(3.0)))) < (0.0))) != 0) && ((b(((b((f.param_4) < (1.0))) != 0) || ((b((f.dVar53) < (DAT_0012cdf0))) != 0))) != 0))) != 0) { return 545 } else { return 544 }
        case 547: return 316
        case 548: return 200
        case 549: if ((b((((f.param_4) + (0.0))) < (3.0))) != 0) { return 548 } else { return 547 }
        case 550: f.fVar70 = f32(0.0); return 549
        case 551: f.fVar71 = f32(f.fVar36); return 550
        case 552: return 109
        case 553: if ((b((((f.fVar55) + (-(3.0)))) < (0.0))) != 0) { return 552 } else { return 551 }
        case 554: if ((b((0.0) <= (((f.fVar22) + (-(3.0)))))) != 0) { return 165 } else { return 546 }
        case 555: return 162
        case 556: if ((b(((b((f.dVar33) <= (DAT_0012cf28))) != 0) || ((b((1.0) <= (f.fVar73))) != 0))) != 0) { return 555 } else { return 554 }
        case 557: return 162
        case 558: if ((b((2.0) <= (f.fVar55))) != 0) { return 557 } else { return 164 }
        case 559: return 158
        case 560: return 153
        case 561: return 151
        case 562: return 219
        case 563: f.fVar22 = f32(((((7.0) - (f.fVar54))) - (f.fVar22))); return 562
        case 564: f.fVar54 = f32(f.fVar55); return 563
        case 565: if ((b((1.0) < (f.fVar55))) != 0) { return 564 } else { return 563 }
        case 566: f.fVar54 = f32(f.fVar35); return 565
        case 567: if ((b(((b((DAT_0012ccb8) < (f.dVar53))) != 0) && ((b((((f.dVar49) + (-(3.5)))) < (0.5))) != 0))) != 0) { return 566 } else { return 561 }
        case 568: if ((b(((b(((b((1.0) <= (f.fVar60))) != 0) || ((b((f.fVar22) <= (f.fVar55))) != 0))) != 0) || ((b(((b((0.0) <= (((f.dVar31) + (-(3.5)))))) != 0) || ((b((DAT_0012ccb8) <= (f.dVar53))) != 0))) != 0))) != 0) { return 567 } else { return 560 }
        case 569: if ((b((((f.dVar63) + (-(3.5)))) < (0.0))) != 0) { return 568 } else { return 559 }
        case 570: return 264
        case 571: f.dVar62 = ((((f.dVar38) - (f.dVar63))) - (f.dVar31)); return 570
        case 572: f.dVar38 = 7.8; return 163
        case 573: return 171
        case 574: f.dVar49 = ((7.8) - (f.dVar49)); return 573
        case 575: f.dVar49 = ((7.8) - (f.dVar31)); return 573
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep18(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 576: if ((b((f.fVar55) <= (1.0))) != 0) { return 574 } else { return 575 }
        case 577: return 180
        case 578: if ((b(((b((f.dVar53) <= (DAT_0012ccb8))) != 0) || ((b((0.5) <= (((f.dVar49) + (-(3.9)))))) != 0))) != 0) { return 577 } else { return 576 }
        case 579: if ((b(((b(((b(((b((1.0) <= (f.fVar60))) != 0) || ((b((f.fVar22) <= (f.fVar55))) != 0))) != 0) || ((b((0.0) <= (((f.dVar31) + (-(3.9)))))) != 0))) != 0) || ((b((DAT_0012ccb8) <= (f.dVar53))) != 0))) != 0) { return 578 } else { return 572 }
        case 580: return 181
        case 581: if ((b((0.0) <= (((f.dVar63) + (-(3.9)))))) != 0) { return 580 } else { return 579 }
        case 582: if ((b(((b((f.fVar79) < (6.0))) != 0) && ((b((f.fVar57) < (9.0))) != 0))) != 0) { return 581 } else { return 569 }
        case 583: return 316
        case 584: return 200
        case 585: if ((b((((f.fVar22) + (-(3.0)))) < (0.0))) != 0) { return 584 } else { return 583 }
        case 586: f.fVar70 = f32(0.0); return 585
        case 587: if ((b((1.0) <= (f.fVar28))) != 0) { return 586 } else { return 582 }
        case 588: return 164
        case 589: if ((b(((b((f.fVar55) < (2.0))) != 0) && ((b((7.0) < (f.fVar79))) != 0))) != 0) { return 588 } else { return 162 }
        case 590: if ((b((f.fVar52) <= (7.0))) != 0) { return 589 } else { return 558 }
        case 591: if ((b(((b((f.fVar54) < (10.0))) != 0) && ((b(((b((0xc) < (readI32(f.param_1.plus(0x1f8))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar53 = f.fVar28; return f.fVar28 })(); return b((f.dVar53) < (1.2)) })()) != 0))) != 0))) != 0) { return 590 } else { return 539 }
        case 592: if ((b(((b(((b((4.5) <= (f.fVar23))) != 0) || ((b((readI32(f.param_1.plus(0x188))) < (0x19))) != 0))) != 0) || ((b(((b(((b((10.0) <= (f.fVar26))) != 0) || ((b((readI32(f.param_1.plus(0x1f8))) < (0x37))) != 0))) != 0) && ((b(((b((DAT_0012cd18) <= (f.dVar33))) != 0) || ((b((1.2) <= (f.fVar28))) != 0))) != 0))) != 0))) != 0) { return 591 } else { return 430 }
        case 593: return 140
        case 594: f.fVar24 = f32(((f.fVar24) - (f.fVar22))); return 593
        case 595: return 316
        case 596: f.fVar70 = f32(((4.0) - (f.fVar22))); return 595
        case 597: if ((b((0.0) <= (((f.dVar31) + (-(4.0)))))) != 0) { return 596 } else { return 161 }
        case 598: return 316
        case 599: f.fVar70 = f32(((4.0) - (f.fVar55))); return 598
        case 600: if ((b((((f.dVar31) + (-(4.0)))) < (0.0))) != 0) { return 599 } else { return 598 }
        case 601: f.fVar70 = f32(0.0); return 600
        case 602: if ((b(((b((f.fVar22) <= (1.0))) != 0) || ((b((0.5) <= (((f.dVar63) + (-(4.0)))))) != 0))) != 0) { return 601 } else { return 597 }
        case 603: return 147
        case 604: return 167
        case 605: if ((b(((b((1.0) < (f.fVar22))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar53 = DAT_0012d008; return DAT_0012d008 })(); return b((((f.dVar63) + (DAT_0012ce58))) < (0.5)) })()) != 0))) != 0) { return 604 } else { return 603 }
        case 606: f.dVar77 = DAT_0012ce60; return 605
        case 607: f.dVar38 = ((f.dVar31) + (DAT_0012ce58)); return 606
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep19(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 608: if ((b((f.fVar28) < (DAT_0012ccb8))) != 0) { return 607 } else { return 602 }
        case 609: if ((b(((b(((b(((b(((b((f.fVar54) < (6.0))) != 0) && ((b((0x18) < (readI32(f.param_1.plus(0x1f8))))) != 0))) != 0) && ((b((f.fVar60) < (0.7))) != 0))) != 0) && ((b(((b((f.dVar33) < (6.8))) != 0) && ((b((f.fVar80) < (0.5))) != 0))) != 0))) != 0) && ((b((((f.fVar40) - (readF32(f.param_1.plus(0x268))))) < (3.0))) != 0))) != 0) { return 608 } else { return 592 }
        case 610: f.fVar24 = f32(8.0); return 609
        case 611: return 264
        case 612: f.dVar62 = ((((DAT_0012d010) - (f.dVar63))) - (f.dVar31)); return 611
        case 613: return 202
        case 614: f.dVar62 = ((DAT_0012cde0) - (f.dVar63)); return 613
        case 615: if ((b((0.0) <= (((f.dVar31) + (DAT_0012ce50))))) != 0) { return 614 } else { return 612 }
        case 616: return 168
        case 617: if ((b((0.0) <= (((f.dVar63) + (DAT_0012ce50))))) != 0) { return 616 } else { return 615 }
        case 618: f.dVar62 = ((3.5) - (f.dVar31)); return 611
        case 619: return 316
        case 620: if ((b((0.0) <= (((f.dVar31) + (-(3.5)))))) != 0) { return 619 } else { return 618 }
        case 621: f.fVar70 = f32(0.0); return 620
        case 622: return 151
        case 623: return 140
        case 624: f.fVar24 = f32(((7.0) - (f.fVar22))); return 623
        case 625: if ((b((((f.dVar31) + (-(3.5)))) < (0.0))) != 0) { return 624 } else { return 622 }
        case 626: if ((b((((f.dVar63) + (-(3.5)))) < (0.0))) != 0) { return 160 } else { return 621 }
        case 627: if ((b(((b((f.fVar55) <= (2.5))) != 0) || ((b((3.5) <= (f.fVar55))) != 0))) != 0) { return 617 } else { return 626 }
        case 628: return 316
        case 629: return 131
        case 630: f.dVar63 = 4.1; return 629
        case 631: f.dVar63 = ((8.2) - (f.dVar63)); return 629
        case 632: if ((b((0.5) <= (((f.dVar63) + (-(4.1)))))) != 0) { return 630 } else { return 631 }
        case 633: if ((b((((f.dVar31) + (-(4.1)))) < (0.0))) != 0) { return 632 } else { return 628 }
        case 634: f.fVar70 = f32(0.0); return 633
        case 635: return 202
        case 636: f.dVar62 = ((4.1) - (f.dVar63)); return 635
        case 637: return 183
        case 638: f.dVar38 = 8.2; return 637
        case 639: if ((b((((f.dVar31) + (-(4.1)))) < (0.0))) != 0) { return 638 } else { return 636 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep20(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 640: if ((b((((f.dVar63) + (-(4.1)))) < (0.0))) != 0) { return 639 } else { return 634 }
        case 641: return 156
        case 642: if ((b((10.0) <= (f.fVar26))) != 0) { return 641 } else { return 640 }
        case 643: f.fVar70 = f32(((2.5) - (f.fVar55))); return 628
        case 644: if ((b((((f.dVar31) + (-(2.5)))) < (0.0))) != 0) { return 643 } else { return 628 }
        case 645: f.fVar70 = f32(0.0); return 644
        case 646: return 140
        case 647: f.fVar24 = f32(((5.0) - (f.fVar22))); return 646
        case 648: return 152
        case 649: if ((b((0.0) <= (((f.dVar31) + (-(2.5)))))) != 0) { return 648 } else { return 159 }
        case 650: if ((b((((f.dVar63) + (-(2.5)))) < (0.0))) != 0) { return 649 } else { return 645 }
        case 651: return 158
        case 652: return 160
        case 653: if ((b((((f.dVar63) + (-(3.5)))) < (0.0))) != 0) { return 652 } else { return 651 }
        case 654: if ((b((f.fVar26) < (10.0))) != 0) { return 653 } else { return 650 }
        case 655: if ((b((f.iVar19) == (1))) != 0) { return 642 } else { return 654 }
        case 656: if ((b(((b((7.5) <= (f.fVar79))) != 0) || ((b((9.0) <= (f.fVar57))) != 0))) != 0) { return 655 } else { return 627 }
        case 657: return 316
        case 658: f.fVar70 = f32(((3.0) - (f.fVar54))); return 657
        case 659: if ((b((((f.fVar55) + (-(3.0)))) < (0.0))) != 0) { return 157 } else { return 657 }
        case 660: f.fVar70 = f32(0.0); return 659
        case 661: f.fVar54 = f32(f.fVar55); return 660
        case 662: return 150
        case 663: if ((b((((f.fVar22) + (-(3.0)))) < (0.0))) != 0) { return 662 } else { return 661 }
        case 664: return 175
        case 665: if ((b((((f.dVar31) + (-(3.5)))) < (0.0))) != 0) { return 664 } else { return 657 }
        case 666: f.fVar70 = f32(0.0); return 665
        case 667: f.param_4 = f32(f.fVar55); return 666
        case 668: return 148
        case 669: if ((b((((f.dVar63) + (-(3.5)))) < (0.0))) != 0) { return 668 } else { return 158 }
        case 670: if ((b(((b((3.5) <= (f.fVar55))) != 0) || ((b((0.3) <= (f.dVar48))) != 0))) != 0) { return 156 } else { return 669 }
        case 671: if ((b(((b((f.fVar79) < (7.5))) != 0) && ((b((DAT_0012cca8) < (f.fVar80))) != 0))) != 0) { return 670 } else { return 656 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep21(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 672: return 316
        case 673: f.fVar70 = f32(((3.5) - (f.fVar22))); return 672
        case 674: return 138
        case 675: if ((b(((b((((f.dVar31) + (-(3.5)))) < (0.0))) != 0) && ((b((f.fVar28) < (DAT_0012cdc0))) != 0))) != 0) { return 674 } else { return 151 }
        case 676: return 158
        case 677: if ((b((0.0) <= (((f.dVar63) + (-(3.5)))))) != 0) { return 676 } else { return 675 }
        case 678: return 155
        case 679: if ((b(((b(((b((4.0) <= (f.fVar40))) != 0) || ((b((f.iVar21) < (0x1f))) != 0))) != 0) || ((b(((b((7.8) < (f.dVar33))) != 0) && ((b(((b((f.iVar21) < (0x31))) != 0) || ((b((0.35) <= (f.fVar28))) != 0))) != 0))) != 0))) != 0) { return 678 } else { return 677 }
        case 680: f.fVar70 = f32(f32(f.dVar62)); return 672
        case 681: return 114
        case 682: if ((b((1.0) <= (f.fVar28))) != 0) { return 681 } else { return 680 }
        case 683: f.dVar62 = ((3.5) - (f.dVar31)); return 682
        case 684: if ((b(((b((((f.dVar31) + (-(3.5)))) < (0.0))) != 0) && ((b((DAT_0012cf98) < (((f.dVar31) + (DAT_0012ce50))))) != 0))) != 0) { return 683 } else { return 672 }
        case 685: f.fVar70 = f32(0.0); return 684
        case 686: return 154
        case 687: if ((b(((b((((f.dVar31) + (-(3.5)))) < (0.0))) != 0) && ((b((f.fVar28) < (1.0))) != 0))) != 0) { return 686 } else { return 685 }
        case 688: return 148
        case 689: if ((b((((f.dVar63) + (-(3.5)))) < (0.0))) != 0) { return 688 } else { return 687 }
        case 690: f.fVar70 = f32(((((3.0) - (f.fVar55))) * (0.5))); return 672
        case 691: if ((b(((b((((f.fVar55) + (-(3.0)))) < (0.0))) != 0) && ((b(((b((DAT_0012cf98) < (((f.dVar31) + (DAT_0012ce50))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(((3.0) - (f.fVar55))); return f32(((3.0) - (f.fVar55))) })(); return b((1.0) <= (f.fVar28)) })()) != 0))) != 0))) != 0) { return 690 } else { return 672 }
        case 692: f.fVar70 = f32(0.0); return 691
        case 693: return 109
        case 694: if ((b(((b((((f.fVar55) + (-(3.0)))) < (0.0))) != 0) && ((b((f.fVar28) < (1.0))) != 0))) != 0) { return 693 } else { return 692 }
        case 695: return 150
        case 696: if ((b((((f.fVar22) + (-(3.0)))) < (0.0))) != 0) { return 695 } else { return 694 }
        case 697: if ((b(((b((f.fVar26) <= (11.0))) != 0) || ((b(((b(((b((f.fVar52) <= (8.5))) != 0) && ((b((f.fVar79) <= (8.5))) != 0))) != 0) || ((b((60.0) <= (f.fVar27))) != 0))) != 0))) != 0) { return 689 } else { return 696 }
        case 698: f.fVar70 = f32(0.0); return 672
        case 699: if ((b(!((f.bVar8) != 0))) != 0) { return 698 } else { return 672 }
        case 700: f.fVar70 = f32(((2.5) - (f.fVar55))); return 699
        case 701: f.bVar8 = b((b((f.dVar38) < (0.0))) != 0); return 700
        case 702: if ((b(((b((DAT_0012cf98) < (f.dVar38))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar38)).isNaN)) != 0)) })()) != 0))) != 0) { return 701 } else { return 700 }
        case 703: f.bVar8 = b((0) != 0); return 702
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep22(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 704: f.fVar70 = f32(((2.5) - (f.fVar55))); return 672
        case 705: if ((b(((b((0.0) <= (f.dVar38))) != 0) || ((b((1.0) <= (f.fVar28))) != 0))) != 0) { return 703 } else { return 704 }
        case 706: f.fVar70 = f32(((2.5) - (f.fVar22))); return 672
        case 707: return 159
        case 708: if ((b((f.dVar38) < (0.0))) != 0) { return 707 } else { return 152 }
        case 709: if ((b((0.0) <= (((f.dVar63) + (-(2.5)))))) != 0) { return 705 } else { return 708 }
        case 710: f.dVar38 = ((f.dVar31) + (-(2.5))); return 709
        case 711: if ((b(((b((f.fVar52) <= (8.5))) != 0) || ((b((f.fVar79) <= (8.5))) != 0))) != 0) { return 697 } else { return 710 }
        case 712: return 175
        case 713: if ((b((((f.param_4) + (0.0))) < (3.5))) != 0) { return 712 } else { return 672 }
        case 714: f.fVar70 = f32(0.0); return 713
        case 715: f.fVar70 = f32(((3.5) - (f.fVar55))); return 672
        case 716: return 153
        case 717: if ((b((((f.dVar63) + (-(3.5)))) < (0.5))) != 0) { return 716 } else { return 154 }
        case 718: if ((b(((b((0.0) <= (((f.dVar31) + (-(3.5)))))) != 0) || ((b((1.0) <= (f.fVar28))) != 0))) != 0) { return 714 } else { return 717 }
        case 719: return 219
        case 720: f.fVar22 = f32(((((7.0) - (f.fVar22))) - (f.fVar55))); return 719
        case 721: return 151
        case 722: if ((b(((b((0.0) <= (((f.dVar31) + (-(3.5)))))) != 0) || ((b((1.2) <= (f.fVar28))) != 0))) != 0) { return 721 } else { return 153 }
        case 723: if ((b(((b((((f.dVar63) + (-(3.5)))) < (0.0))) != 0) && ((b((f.fVar79) < (7.5))) != 0))) != 0) { return 722 } else { return 718 }
        case 724: return 180
        case 725: return 198
        case 726: f.dVar38 = 7.8; return 725
        case 727: if ((b(((b((((f.dVar31) + (-(3.9)))) < (0.0))) != 0) && ((b((f.fVar28) < (0.85))) != 0))) != 0) { return 726 } else { return 724 }
        case 728: return 127
        case 729: f.bVar8 = b((b((f.fVar28) < (1.0))) != 0); return 728
        case 730: f.fVar70 = f32(((3.5) - (f.fVar55))); return 729
        case 731: f.dVar38 = ((f.dVar31) + (-(3.5))); return 730
        case 732: if ((b((0.0) <= (((f.dVar63) + (-(3.9)))))) != 0) { return 731 } else { return 727 }
        case 733: if ((b(((b((f.fVar79) < (6.5))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((0x24) < (f.iVar21)) })()) != 0))) != 0) { return 732 } else { return 672 }
        case 734: if ((b((readF32(f.param_1.plus(0x26c))) < (11.0))) != 0) { return 723 } else { return 733 }
        case 735: if ((b((7.5) <= (f.fVar52))) != 0) { return 711 } else { return 734 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep23(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 736: if ((b(((b((f.fVar79) <= (f.fVar52))) != 0) || ((b((readF32(f.param_1.plus(0x1a0))) != (0.0))) != 0))) != 0) { return 679 } else { return 735 }
        case 737: if ((b((0xb) < (f.iVar21))) != 0) { return 736 } else { return 155 }
        case 738: f.iVar21 = readI32(f.param_1.plus(0x1f8)); return 737
        case 739: return 316
        case 740: f.fVar70 = f32(((4.5) - (f.fVar35))); return 739
        case 741: return 125
        case 742: if ((b((0.5) <= (((f.dVar49) + (-(4.5)))))) != 0) { return 741 } else { return 740 }
        case 743: return 124
        case 744: if ((b(((b((((f.dVar31) + (-(4.5)))) < (0.0))) != 0) && ((b((f.fVar28) < (0.5))) != 0))) != 0) { return 743 } else { return 742 }
        case 745: return 158
        case 746: if ((b((0.0) <= (((f.dVar63) + (-(4.5)))))) != 0) { return 745 } else { return 744 }
        case 747: if ((b(((b((2.0) < (f.fVar70))) != 0) || ((b(((b((f.dVar33) < (DAT_0012cd18))) != 0) && ((b((f.dVar32) < (DAT_0012cd18))) != 0))) != 0))) != 0) { return 746 } else { return 738 }
        case 748: if ((b(((b(((b((f.fVar40) < (4.5))) != 0) && ((b((0x24) < (readI32(f.param_1.plus(0x188))))) != 0))) != 0) && ((b((3.5) < (f.fVar22))) != 0))) != 0) { return 747 } else { return 738 }
        case 749: return 316
        case 750: f.fVar70 = f32(f32(((f.dVar77) - (f.dVar63)))); return 749
        case 751: return 316
        case 752: f.fVar70 = f32(f32(((f.dVar77) - (f.dVar49)))); return 751
        case 753: if ((b((((f.dVar49) + (f.dVar53))) < (0.5))) != 0) { return 752 } else { return 750 }
        case 754: return 113
        case 755: f.dVar38 = f.dVar31; return 754
        case 756: f.dVar62 = ((f.dVar62) - (f.dVar63)); return 755
        case 757: if ((b(((b((f.fVar55) < (f.fVar22))) != 0) && ((b((abs(f.fVar28)) < (0.5))) != 0))) != 0) { return 756 } else { return 753 }
        case 758: if ((b((f.dVar38) < (0.0))) != 0) { return 757 } else { return 750 }
        case 759: return 147
        case 760: if ((b((0.0) <= (((f.dVar63) + (f.dVar53))))) != 0) { return 759 } else { return 758 }
        case 761: f.dVar38 = ((f.dVar31) + (f.dVar53)); return 760
        case 762: f.dVar62 = DAT_0012d038; return 761
        case 763: f.dVar53 = DAT_0012d030; return 762
        case 764: f.dVar77 = DAT_0012ce00; return 763
        case 765: if ((b((f.dVar32) < (6.8))) != 0) { return 764 } else { return 761 }
        case 766: f.dVar62 = DAT_0012d010; return 765
        case 767: f.dVar53 = DAT_0012ce50; return 766
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep24(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 768: f.dVar77 = DAT_0012cde0; return 767
        case 769: return 149
        case 770: return 153
        case 771: return 151
        case 772: if ((b((0.0) <= (((f.dVar31) + (-(3.5)))))) != 0) { return 771 } else { return 770 }
        case 773: if ((b((((f.dVar63) + (-(3.5)))) < (0.0))) != 0) { return 772 } else { return 769 }
        case 774: if ((b(((b((10.0) < (f.fVar57))) != 0) && ((b((8.0) < (f.fVar54))) != 0))) != 0) { return 773 } else { return 768 }
        case 775: return 146
        case 776: if ((b((((f.dVar49) + (DAT_0012d040))) < (0.0))) != 0) { return 775 } else { return 749 }
        case 777: f.fVar70 = f32(0.0); return 776
        case 778: return 202
        case 779: f.dVar62 = ((DAT_0012cca0) - (f.dVar31)); return 778
        case 780: if ((b(((b((f.fVar55) < (f.fVar22))) != 0) && ((b((((f.dVar31) + (DAT_0012d040))) < (0.0))) != 0))) != 0) { return 779 } else { return 777 }
        case 781: return 143
        case 782: return 264
        case 783: f.dVar62 = ((DAT_0012cca0) - (f.dVar63)); return 782
        case 784: return 163
        case 785: if ((b((f.fVar60) < (1.0))) != 0) { return 784 } else { return 783 }
        case 786: f.dVar38 = DAT_0012d048; return 785
        case 787: if ((b(((b((((f.dVar31) + (DAT_0012d040))) < (0.0))) != 0) && ((b((f.dVar38) < (DAT_0012ccb8))) != 0))) != 0) { return 786 } else { return 781 }
        case 788: if ((b((((f.dVar63) + (DAT_0012d040))) < (0.0))) != 0) { return 787 } else { return 780 }
        case 789: if ((b(((b(((b((DAT_0012cdf0) <= (f.dVar38))) != 0) || ((b((6.5) <= (f.fVar52))) != 0))) != 0) || ((b((6.5) <= (f.fVar79))) != 0))) != 0) { return 774 } else { return 788 }
        case 790: return 111
        case 791: f.fVar54 = f32(3.5); return 790
        case 792: if ((b((((f.dVar31) + (-(3.5)))) < (0.0))) != 0) { return 791 } else { return 749 }
        case 793: f.fVar70 = f32(0.0); return 792
        case 794: return 151
        case 795: return 138
        case 796: if ((b((((f.dVar31) + (-(3.5)))) < (0.0))) != 0) { return 795 } else { return 794 }
        case 797: if ((b(((b((((f.dVar63) + (-(3.5)))) < (0.0))) != 0) && ((b((f.dVar38) < (DAT_0012ccb8))) != 0))) != 0) { return 148 } else { return 149 }
        case 798: f.fVar70 = f32(((3.0) - (f.fVar55))); return 749
        case 799: if ((b((((f.fVar55) + (-(3.0)))) < (0.0))) != 0) { return 798 } else { return 749 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep25(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 800: f.fVar70 = f32(0.0); return 799
        case 801: return 129
        case 802: return 166
        case 803: if ((b((0.0) <= (((f.fVar55) + (-(3.0)))))) != 0) { return 802 } else { return 801 }
        case 804: if ((b((((f.fVar22) + (-(3.0)))) < (0.0))) != 0) { return 150 } else { return 800 }
        case 805: if ((b(((b((0.35) <= (f.dVar38))) != 0) || ((b((f.fVar57) <= (8.0))) != 0))) != 0) { return 797 } else { return 804 }
        case 806: if ((b((f.fVar52) <= (f.fVar79))) != 0) { return 789 } else { return 805 }
        case 807: if ((b(((b(((b((((f.fVar26) - (f.fVar22))) < (6.0))) != 0) && ((b((0x20) < (readI32(f.param_1.plus(0x1f8))))) != 0))) != 0) && ((b(((b((f.fVar52) < (7.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = f.fVar28; return f.fVar28 })(); return b(((b((f.dVar38) < (0.6))) != 0) && ((b((f.fVar79) < (7.5))) != 0)) })()) != 0))) != 0))) != 0) { return 806 } else { return 748 }
        case 808: return 316
        case 809: return 182
        case 810: if ((b((f.dVar38) < (0.0))) != 0) { return 809 } else { return 808 }
        case 811: f.fVar70 = f32(0.0); return 810
        case 812: return 143
        case 813: return 316
        case 814: return 202
        case 815: f.dVar62 = ((DAT_0012cca0) - (f.dVar49)); return 814
        case 816: if ((b((((f.dVar49) + (DAT_0012d040))) < (0.5))) != 0) { return 146 } else { return 813 }
        case 817: f.fVar70 = f32(0.0); return 816
        case 818: return 202
        case 819: f.dVar62 = ((((((f.dVar38) - (f.dVar63))) - (f.dVar31))) * (0.5)); return 818
        case 820: if ((b((f.fVar28) < (DAT_0012cdf0))) != 0) { return 145 } else { return 817 }
        case 821: f.dVar38 = DAT_0012d048; return 820
        case 822: if ((b((f.dVar38) < (0.0))) != 0) { return 821 } else { return 812 }
        case 823: if ((b((((f.dVar63) + (DAT_0012d040))) < (0.5))) != 0) { return 822 } else { return 147 }
        case 824: f.dVar38 = ((f.dVar31) + (DAT_0012d040)); return 823
        case 825: if ((b(((b(((b(((b((f.fVar40) < (2.0))) != 0) && ((b((f.fVar52) < (7.5))) != 0))) != 0) && ((b((f.fVar28) < (0.5))) != 0))) != 0) && ((b(((b((f.fVar79) < (7.5))) != 0) && ((b((0x3c) < (readI32(f.param_1.plus(0x188))))) != 0))) != 0))) != 0) { return 824 } else { return 807 }
        case 826: f.dVar75 = DAT_0012cca0; return 825
        case 827: return 202
        case 828: f.dVar62 = ((f.dVar75) - (f.dVar63)); return 827
        case 829: return 145
        case 830: return 316
        case 831: return 202
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep26(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 832: f.dVar62 = ((DAT_0012ce60) - (f.dVar49)); return 831
        case 833: if ((b((((f.dVar49) + (DAT_0012ce58))) < (0.5))) != 0) { return 142 } else { return 830 }
        case 834: f.fVar70 = f32(0.0); return 833
        case 835: if ((b(((b((0.35) <= (f.fVar28))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = DAT_0012d008; return DAT_0012d008 })(); return b((0.85) <= (f.fVar60)) })()) != 0))) != 0) { return 834 } else { return 829 }
        case 836: if ((b((f.dVar38) < (0.0))) != 0) { return 835 } else { return 143 }
        case 837: return 147
        case 838: if ((b((0.5) <= (((f.dVar63) + (DAT_0012ce58))))) != 0) { return 837 } else { return 836 }
        case 839: f.dVar77 = DAT_0012ce60; return 838
        case 840: f.dVar38 = ((f.dVar31) + (DAT_0012ce58)); return 839
        case 841: return 144
        case 842: if ((b((f.iVar14) < (0x49))) != 0) { return 841 } else { return 141 }
        case 843: return 144
        case 844: return 141
        case 845: if ((b(((b((0x48) < (f.iVar14))) != 0) && ((b((2.0) < (abs(((f.fVar52) - (f.fVar79)))))) != 0))) != 0) { return 844 } else { return 843 }
        case 846: if ((b(((b((7.5) <= (f.fVar52))) != 0) || ((b((7.5) <= (f.fVar79))) != 0))) != 0) { return 845 } else { return 842 }
        case 847: if ((b(((b((f.fVar40) < (DAT_0012ce10))) != 0) && ((b((f.fVar28) < (0.6))) != 0))) != 0) { return 846 } else { return 144 }
        case 848: f.fVar40 = f32(((f.fVar40) - (readF32(f.param_1.plus(0x268))))); return 847
        case 849: if ((b((2.0) < (f.fVar55))) != 0) { return 848 } else { return 610 }
        case 850: return 316
        case 851: f.fVar70 = f32(((((f.fVar24) - (f.fVar55))) * (0.5))); return 850
        case 852: f.fVar24 = f32(((f.fVar24) - (f.fVar22))); return 140
        case 853: f.fVar24 = f32(6.0); return 139
        case 854: return 316
        case 855: return 200
        case 856: if ((b((abs(((f.fVar22) - (f.fVar55)))) < (DAT_0012cc40))) != 0) { return 855 } else { return 854 }
        case 857: f.fVar70 = f32(0.0); return 856
        case 858: f.fVar70 = f32(((f.fVar54) - (f.fVar55))); return 854
        case 859: f.fVar70 = f32(((3.0) - (f.fVar35))); return 854
        case 860: if ((b((f.fVar55) <= (f.fVar35))) != 0) { return 128 } else { return 859 }
        case 861: f.fVar54 = f32(3.0); return 860
        case 862: if ((b((0.0) <= (f.fVar54))) != 0) { return 857 } else { return 861 }
        case 863: f.fVar70 = f32(((3.0) - (f.fVar35))); return 854
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep27(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 864: if ((b(((b((f.fVar35) <= (f.fVar55))) != 0) || ((b((0.0) <= (((f.dVar49) + (-(3.5)))))) != 0))) != 0) { return 862 } else { return 863 }
        case 865: if ((b(((b((0.0) <= (f.fVar54))) != 0) || ((b((f.fVar22) <= (f.fVar55))) != 0))) != 0) { return 864 } else { return 129 }
        case 866: return 316
        case 867: f.fVar70 = f32(0.0); return 866
        case 868: if ((b(!((f.bVar8) != 0))) != 0) { return 867 } else { return 866 }
        case 869: f.fVar70 = f32(((3.0) - (f.fVar55))); return 868
        case 870: f.bVar8 = b((b((f.fVar54) < (0.0))) != 0); return 869
        case 871: if ((b(((b((-(1.0)) < (f.fVar54))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar54)).isNaN)) != 0)) })()) != 0))) != 0) { return 870 } else { return 869 }
        case 872: f.bVar8 = b((0) != 0); return 871
        case 873: if ((b((0.0) <= (((f.fVar22) + (-(3.0)))))) != 0) { return 872 } else { return 865 }
        case 874: f.fVar54 = f32(((f.fVar55) + (-(3.0)))); return 873
        case 875: return 316
        case 876: f.fVar70 = f32(0.0); return 875
        case 877: if ((b(!((f.bVar12) != 0))) != 0) { return 876 } else { return 875 }
        case 878: f.bVar12 = b((b((f.dVar38) < (0.0))) != 0); return 877
        case 879: if ((b(((f.bVar8) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar38)).isNaN)) != 0)) })()) != 0))) != 0) { return 878 } else { return 877 }
        case 880: f.bVar12 = b((0) != 0); return 879
        case 881: f.bVar8 = b((b((f.fVar55) < (f.param_4))) != 0); return 127
        case 882: if ((b(((b((f.fVar26) < (8.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.fVar55)).isNaN)) != 0))) != 0) && ((b(!((b(((f.param_4)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 881 } else { return 127 }
        case 883: f.bVar8 = b((0) != 0); return 882
        case 884: f.dVar38 = ((f.dVar31) + (-(4.5))); return 883
        case 885: f.fVar70 = f32(((4.5) - (f.fVar55))); return 884
        case 886: return 202
        case 887: f.dVar62 = ((3.9) - (f.dVar31)); return 886
        case 888: if ((b(((b((f.fVar55) < (f.param_4))) != 0) && ((b((((f.dVar31) + (-(3.9)))) < (0.0))) != 0))) != 0) { return 887 } else { return 885 }
        case 889: return 316
        case 890: f.fVar70 = f32(((3.5) - (f.param_4))); return 889
        case 891: return 128
        case 892: if ((b((f.fVar55) < (f.param_4))) != 0) { return 891 } else { return 890 }
        case 893: f.fVar54 = f32(3.5); return 892
        case 894: if ((b((((f.dVar38) + (-(3.5)))) < (0.0))) != 0) { return 893 } else { return 888 }
        case 895: return 202
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep28(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 896: f.dVar62 = ((((3.5) - (f.dVar42))) * (0.5)); return 895
        case 897: if ((b(((b(((b((0.0) < (f.fVar78))) != 0) && ((b((3.0) < (f.fVar78))) != 0))) != 0) && ((b((((f.dVar42) + (-(3.5)))) < (0.0))) != 0))) != 0) { return 896 } else { return 894 }
        case 898: return 264
        case 899: f.dVar62 = ((3.5) - (f.dVar59)); return 898
        case 900: if ((b(((b((0.0) < (f.fVar41))) != 0) && ((b(((b((((f.fVar55) - (f.fVar41))) < (1.0))) != 0) && ((b((((f.dVar59) + (-(3.5)))) < (0.0))) != 0))) != 0))) != 0) { return 126 } else { return 897 }
        case 901: return 154
        case 902: return 126
        case 903: if ((b(((b((0.0) < (f.fVar41))) != 0) && ((b(((b((((f.fVar55) - (f.fVar41))) < (1.0))) != 0) && ((b((((f.dVar59) + (-(3.5)))) < (0.0))) != 0))) != 0))) != 0) { return 902 } else { return 901 }
        case 904: if ((b(((b((f.dVar53) < (0.0))) != 0) && ((b((f.fVar57) < (8.0))) != 0))) != 0) { return 903 } else { return 900 }
        case 905: return 151
        case 906: return 316
        case 907: f.fVar70 = f32(0.0); return 906
        case 908: if ((b(!((f.bVar8) != 0))) != 0) { return 907 } else { return 906 }
        case 909: f.fVar70 = f32(((3.5) - (f.param_4))); return 908
        case 910: f.bVar8 = b((b((f.param_4) < (3.5))) != 0); return 909
        case 911: if ((b(((b((((f.param_4) + (0.0))) < (3.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_4)).isNaN)) != 0)) })()) != 0))) != 0) { return 910 } else { return 909 }
        case 912: f.bVar8 = b((0) != 0); return 911
        case 913: if ((b((0.85) <= (((f.fVar55) - (f.fVar22))))) != 0) { return 912 } else { return 905 }
        case 914: return 154
        case 915: return 264
        case 916: f.dVar62 = ((3.5) - (f.dVar49)); return 915
        case 917: if ((b((f.fVar35) < (f.fVar55))) != 0) { return 916 } else { return 914 }
        case 918: if ((b((f.dVar53) < (0.0))) != 0) { return 917 } else { return 913 }
        case 919: return 316
        case 920: f.fVar70 = f32(((3.5) - (f.fVar35))); return 919
        case 921: if ((b(((b((f.fVar55) < (f.fVar35))) != 0) && ((b((((f.dVar49) + (-(3.5)))) < (0.0))) != 0))) != 0) { return 920 } else { return 918 }
        case 922: return 138
        case 923: if ((b(((b((f.fVar55) < (f.fVar22))) != 0) && ((b((f.dVar53) < (0.0))) != 0))) != 0) { return 922 } else { return 921 }
        case 924: if ((b((((f.dVar63) + (-(3.5)))) < (0.0))) != 0) { return 923 } else { return 904 }
        case 925: f.dVar53 = ((f.dVar31) + (-(3.5))); return 924
        case 926: return 120
        case 927: f.bVar8 = b((b((f.dVar31) < (3.9))) != 0); return 926
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep29(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 928: if ((b(((b((((f.dVar31) + (-(4.5)))) < (0.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar31)).isNaN)) != 0)) })()) != 0))) != 0) { return 927 } else { return 926 }
        case 929: f.bVar8 = b((0) != 0); return 928
        case 930: f.fVar70 = f32(((4.5) - (f.fVar55))); return 929
        case 931: return 125
        case 932: return 124
        case 933: if ((b((((f.dVar31) + (-(4.5)))) < (0.5))) != 0) { return 932 } else { return 931 }
        case 934: if ((b(((b((f.fVar28) < (0.5))) != 0) && ((b((((f.dVar63) + (-(4.5)))) < (0.5))) != 0))) != 0) { return 933 } else { return 930 }
        case 935: if ((b(((b((3.5) < (f.fVar55))) != 0) && ((b(((b(((b((f.fVar26) < (10.0))) != 0) && ((b((3.5) < (f.fVar22))) != 0))) != 0) && ((b((f.fVar79) < (7.0))) != 0))) != 0))) != 0) { return 934 } else { return 925 }
        case 936: if ((b(((b((f.dVar32) <= (7.8))) != 0) || ((b((0x35) < (readI32(f.param_1.plus(0x188))))) != 0))) != 0) { return 935 } else { return 874 }
        case 937: return 316
        case 938: return 202
        case 939: f.dVar62 = ((DAT_0012cde0) - (f.dVar31)); return 938
        case 940: if ((b(((b((f.dVar31) < (DAT_0012cdf8))) != 0) && ((b((((f.dVar31) + (DAT_0012ce50))) < (0.5))) != 0))) != 0) { return 939 } else { return 937 }
        case 941: f.fVar70 = f32(0.0); return 940
        case 942: f.fVar70 = f32(f32(((DAT_0012cde0) - (f.dVar63)))); return 937
        case 943: return 145
        case 944: if ((b((((f.dVar31) + (DAT_0012ce50))) < (0.5))) != 0) { return 943 } else { return 942 }
        case 945: f.dVar38 = DAT_0012d010; return 944
        case 946: if ((b((0.5) <= (((f.dVar63) + (DAT_0012ce50))))) != 0) { return 941 } else { return 945 }
        case 947: if ((b(((b(((b((8.0) < (f.fVar52))) != 0) && ((b(((b(((b((8.0) < (f.fVar79))) != 0) && ((b((-(0.5)) < (f.fVar80))) != 0))) != 0) && ((b((readI32(f.param_1.plus(0x188))) < (0x42))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x268))) < (DAT_0012cde0))) != 0))) != 0) { return 946 } else { return 936 }
        case 948: return 316
        case 949: f.fVar70 = f32(((4.5) - (f.fVar22))); return 948
        case 950: return 139
        case 951: f.fVar24 = f32(9.0); return 950
        case 952: if ((b(((b((((f.dVar31) + (-(4.5)))) < (0.0))) != 0) && ((b((f.fVar28) < (DAT_0012cc40))) != 0))) != 0) { return 124 } else { return 125 }
        case 953: return 110
        case 954: if ((b((0.0) <= (((f.dVar63) + (-(4.5)))))) != 0) { return 953 } else { return 952 }
        case 955: if ((b(((b(((b(((b((0x24) < (f.iVar19))) != 0) && ((b((((f.dVar31) + (DAT_0012cdd0))) < (f.dVar63))) != 0))) != 0) && ((b((((readF32(f.param_1.plus(0x26c))) - (f.fVar40))) < (4.0))) != 0))) != 0) && ((b(((b(((b((f.fVar40) < (5.0))) != 0) && ((b((f.dVar33) < (DAT_0012cd18))) != 0))) != 0) && ((b((f.dVar32) < (7.3))) != 0))) != 0))) != 0) { return 954 } else { return 947 }
        case 956: return 202
        case 957: f.dVar62 = ((DAT_0012cca0) - (f.dVar63)); return 956
        case 958: return 202
        case 959: f.dVar62 = ((3.9) - (f.dVar63)); return 958
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep30(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 960: if ((b(((b((5.3) < (f.dVar53))) != 0) && ((b((f.dVar63) < (3.9))) != 0))) != 0) { return 959 } else { return 123 }
        case 961: return 117
        case 962: if ((b(((b((5.3) < (f.dVar53))) != 0) && ((b((3.5) < (f.fVar55))) != 0))) != 0) { return 961 } else { return 960 }
        case 963: if ((b((((f.dVar31) + (DAT_0012d040))) < (0.0))) != 0) { return 962 } else { return 123 }
        case 964: return 130
        case 965: if ((b((0.0) <= (((f.dVar63) + (DAT_0012d040))))) != 0) { return 964 } else { return 963 }
        case 966: if ((b(((b(((b(((b(((b((f.fVar55) <= (f.fVar22))) != 0) && ((b((f.fVar28) < (1.0))) != 0))) != 0) && ((b((0x1d) < (f.iVar19))) != 0))) != 0) && ((b(((b((f.fVar57) < (8.5))) != 0) && ((b((f.fVar54) < (6.0))) != 0))) != 0))) != 0) && ((b((f.dVar53) < (5.8))) != 0))) != 0) { return 965 } else { return 955 }
        case 967: return 160
        case 968: return 154
        case 969: return 119
        case 970: f.fVar70 = f32(4.0); return 969
        case 971: if ((b((0.0) <= (((f.dVar31) + (-(3.5)))))) != 0) { return 970 } else { return 968 }
        case 972: if ((b((0.0) <= (((f.dVar63) + (-(3.5)))))) != 0) { return 971 } else { return 967 }
        case 973: return 118
        case 974: if ((b((0x2a) < (f.iVar19))) != 0) { return 973 } else { return 121 }
        case 975: return 316
        case 976: f.fVar70 = f32(0.0); return 975
        case 977: if ((b(!((f.bVar8) != 0))) != 0) { return 976 } else { return 975 }
        case 978: f.bVar8 = b((b((f.param_12) < (11.5))) != 0); return 120
        case 979: if ((b(((b((f.fVar55) < (4.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_12)).isNaN)) != 0)) })()) != 0))) != 0) { return 978 } else { return 120 }
        case 980: f.bVar8 = b((0) != 0); return 979
        case 981: f.fVar70 = f32(((f.fVar70) - (f.fVar55))); return 980
        case 982: f.fVar70 = f32(4.5); return 119
        case 983: return 182
        case 984: if ((b((((f.dVar31) + (DAT_0012d040))) < (0.0))) != 0) { return 983 } else { return 982 }
        case 985: return 116
        case 986: if ((b((((f.dVar63) + (DAT_0012d040))) < (0.0))) != 0) { return 985 } else { return 984 }
        case 987: return 121
        case 988: if ((b(((b(((b((9.0) <= (f.fVar57))) != 0) || ((b((f.fVar22) == (f.fVar55))) != 0))) != 0) || ((b(((b((0.35) <= (f.fVar28))) != 0) || ((b(((b((7.5) <= (f.fVar52))) != 0) || ((b((7.5) <= (f.fVar79))) != 0))) != 0))) != 0))) != 0) { return 987 } else { return 986 }
        case 989: return 316
        case 990: f.fVar70 = f32(f.fVar54); return 989
        case 991: if ((b(!((f.bVar8) != 0))) != 0) { return 990 } else { return 989 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep31(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 992: f.fVar70 = f32(((4.5) - (f.fVar55))); return 991
        case 993: f.bVar8 = b((b((f.param_12) < (11.5))) != 0); return 992
        case 994: if ((b(((b((f.fVar55) < (4.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_12)).isNaN)) != 0)) })()) != 0))) != 0) { return 993 } else { return 992 }
        case 995: f.bVar8 = b((0) != 0); return 994
        case 996: f.fVar70 = f32(((4.5) - (f.fVar55))); return 989
        case 997: if ((b((0.0) <= (((f.dVar31) + (DAT_0012d040))))) != 0) { return 995 } else { return 996 }
        case 998: return 161
        case 999: return 125
        case 1000: if ((b((0.0) <= (((f.dVar31) + (-(4.5)))))) != 0) { return 999 } else { return 998 }
        case 1001: if ((b((((f.dVar63) + (-(4.5)))) < (0.0))) != 0) { return 1000 } else { return 997 }
        case 1002: f.fVar24 = f32(9.0); return 1001
        case 1003: f.fVar54 = f32(f32(((3.9) - (f.dVar31)))); return 1002
        case 1004: if ((b(((b(((b((f.fVar22) == (f.fVar55))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar54 = f32(0.0); return f32(0.0) })(); return b((1.0) < (((4.5) - (f.dVar31)))) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar54 = f32(0.0); return f32(0.0) })(); return b((((f.dVar31) + (-(4.5)))) < (0.0)) })()) != 0))) != 0) { return 1003 } else { return 1002 }
        case 1005: f.fVar54 = f32(0.0); return 1004
        case 1006: if ((b(((b((f.fVar52) < (7.5))) != 0) && ((b((f.fVar79) < (7.5))) != 0))) != 0) { return 1005 } else { return 118 }
        case 1007: if ((b(((b((0x2e) < (f.iVar19))) != 0) && ((b((f.fVar57) < (9.5))) != 0))) != 0) { return 1006 } else { return 974 }
        case 1008: return 316
        case 1009: f.fVar70 = f32(((((((((7.0) - (f.fVar67))) - (f.fVar41))) * (0.5))) * (0.5))); return 1008
        case 1010: return 202
        case 1011: f.dVar62 = ((((3.5) - (f.dVar83))) * (0.5)); return 1010
        case 1012: if ((b((0.0) <= (((f.dVar59) + (-(3.5)))))) != 0) { return 1011 } else { return 1009 }
        case 1013: return 126
        case 1014: if ((b((((f.dVar59) + (-(3.5)))) < (0.0))) != 0) { return 1013 } else { return 1008 }
        case 1015: f.fVar70 = f32(0.0); return 1014
        case 1016: if ((b((((f.dVar83) + (-(3.5)))) < (0.0))) != 0) { return 1012 } else { return 1015 }
        case 1017: if ((b(((b((f.fVar67) < (f.fVar22))) != 0) && ((b((0.0) < (f.fVar67))) != 0))) != 0) { return 1016 } else { return 1007 }
        case 1018: return 122
        case 1019: if ((b(((b(((b((5.3) <= (f.dVar53))) != 0) || ((b((f.iVar19) < (0x25))) != 0))) != 0) || ((b((6.0) <= (f.fVar54))) != 0))) != 0) { return 1018 } else { return 1017 }
        case 1020: return 264
        case 1021: f.dVar62 = ((((DAT_0012d048) - (f.dVar63))) - (f.dVar31)); return 1020
        case 1022: return 123
        case 1023: if ((b((0.0) <= (((f.dVar31) + (DAT_0012d040))))) != 0) { return 1022 } else { return 117 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep32(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1024: return 130
        case 1025: if ((b((0.0) <= (((f.dVar63) + (DAT_0012d040))))) != 0) { return 1024 } else { return 116 }
        case 1026: return 316
        case 1027: f.fVar70 = f32(f32(((f.dVar62) * (f.dVar38)))); return 1026
        case 1028: f.dVar38 = 0.5; return 115
        case 1029: f.dVar62 = ((f.dVar62) - (f.dVar38)); return 114
        case 1030: f.dVar38 = f.dVar42; return 113
        case 1031: f.dVar62 = ((DAT_0012d008) - (f.dVar62)); return 1030
        case 1032: return 316
        case 1033: return 219
        case 1034: f.fVar22 = f32(((((7.0) - (f.fVar69))) - (f.fVar78))); return 1033
        case 1035: if ((b(((b(((b((((f.dVar42) + (-(3.5)))) < (0.0))) != 0) && ((b((((f.dVar62) + (-(3.5)))) < (0.0))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((f.fVar45) < (0.85)) })()) != 0))) != 0) { return 1034 } else { return 1032 }
        case 1036: f.fVar70 = f32(0.0); return 1035
        case 1037: if ((b(((b(((b((0.0) <= (((f.dVar42) + (DAT_0012ce58))))) != 0) || ((b((0.0) <= (((f.dVar62) + (DAT_0012ce58))))) != 0))) != 0) || ((b((0.6) <= (f.fVar45))) != 0))) != 0) { return 1036 } else { return 1031 }
        case 1038: return 316
        case 1039: if ((b((f.fVar78) <= (0.0))) != 0) { return 1038 } else { return 1037 }
        case 1040: f.fVar70 = f32(0.0); return 1039
        case 1041: return 202
        case 1042: f.dVar62 = ((DAT_0012ce60) - (f.dVar31)); return 1041
        case 1043: if ((b(((b((((f.dVar31) + (DAT_0012ce58))) < (0.0))) != 0) && ((b(((b((f.fVar22) == (25.0))) != 0) || ((b((f.fVar28) < (0.85))) != 0))) != 0))) != 0) { return 1042 } else { return 1040 }
        case 1044: return 202
        case 1045: f.dVar62 = ((DAT_0012ce60) - (f.dVar63)); return 1044
        case 1046: return 142
        case 1047: if ((b((((f.dVar49) + (DAT_0012ce58))) < (0.0))) != 0) { return 1046 } else { return 1045 }
        case 1048: if ((b((f.fVar55) < (f.fVar35))) != 0) { return 112 } else { return 1045 }
        case 1049: return 264
        case 1050: f.dVar62 = ((((DAT_0012d008) - (f.dVar63))) - (f.dVar31)); return 1049
        case 1051: if ((b(((b((((f.dVar31) + (DAT_0012ce58))) < (0.0))) != 0) && ((b((f.fVar28) < (DAT_0012cdf0))) != 0))) != 0) { return 1050 } else { return 1048 }
        case 1052: if ((b((((f.dVar63) + (DAT_0012ce58))) < (0.0))) != 0) { return 1051 } else { return 1043 }
        case 1053: if ((b(((b((f.dVar32) < (6.8))) != 0) && ((b((1.0) < (readF32(f.param_1.plus(0x268))))) != 0))) != 0) { return 1052 } else { return 1025 }
        case 1054: if ((b(((b(((b(((b((0x1d) < (f.iVar19))) != 0) && ((b((DAT_0012cde0) < (f.dVar31))) != 0))) != 0) && ((b((f.fVar54) < (5.5))) != 0))) != 0) && ((b(((b(((b((((f.fVar61) - (f.fVar23))) < (DAT_0012cef8))) != 0) && ((b((f.dVar53) < (6.6))) != 0))) != 0) && ((b(((b((((readF32(f.param_1.plus(0x26c))) - (f.fVar40))) < (4.5))) != 0) && ((b(((b((0.0) < (f.fVar52))) != 0) && ((b((f.fVar52) <= (f.fVar79))) != 0))) != 0))) != 0))) != 0))) != 0) { return 1053 } else { return 1019 }
        case 1055: if ((b((f.fVar55) < (f.fVar22))) != 0) { return 1054 } else { return 122 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep33(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1056: f.fVar24 = f32(7.0); return 139
        case 1057: return 151
        case 1058: return 316
        case 1059: f.fVar70 = f32(((3.5) - (f.fVar35))); return 1058
        case 1060: if ((b((((f.dVar49) + (-(3.5)))) < (0.0))) != 0) { return 1059 } else { return 1057 }
        case 1061: if ((b(((b((0.0) <= (((f.dVar31) + (-(3.5)))))) != 0) || ((b((DAT_0012ccb0) <= (f.fVar28))) != 0))) != 0) { return 137 } else { return 138 }
        case 1062: return 316
        case 1063: f.fVar70 = f32(0.0); return 1062
        case 1064: if ((b(!((f.bVar8) != 0))) != 0) { return 1063 } else { return 1062 }
        case 1065: f.fVar70 = f32(((3.5) - (f.fVar55))); return 1064
        case 1066: f.bVar8 = b((b((f.fVar22) == (25.0))) != 0); return 1065
        case 1067: if ((b(((b((0.85) <= (f.fVar28))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar22)).isNaN)) != 0)) })()) != 0))) != 0) { return 1066 } else { return 1065 }
        case 1068: f.bVar8 = b((1) != 0); return 1067
        case 1069: if ((b((((f.dVar31) + (-(3.5)))) < (0.0))) != 0) { return 1068 } else { return 1062 }
        case 1070: f.fVar70 = f32(0.0); return 1069
        case 1071: if ((b((0.0) <= (((f.fVar22) + (-(3.5)))))) != 0) { return 136 } else { return 1061 }
        case 1072: return 153
        case 1073: return 137
        case 1074: if ((b(((b((0.0) <= (((f.dVar31) + (-(3.5)))))) != 0) || ((b((DAT_0012ccb0) <= (f.fVar28))) != 0))) != 0) { return 1073 } else { return 1072 }
        case 1075: return 136
        case 1076: if ((b((0.0) <= (((f.dVar63) + (-(3.5)))))) != 0) { return 1075 } else { return 1074 }
        case 1077: return 132
        case 1078: if ((b((f.fVar26) < (9.0))) != 0) { return 1077 } else { return 135 }
        case 1079: return 146
        case 1080: return 123
        case 1081: if ((b((0.0) <= (((f.dVar49) + (DAT_0012ce58))))) != 0) { return 1080 } else { return 1079 }
        case 1082: return 202
        case 1083: f.dVar62 = ((((((f.dVar38) - (f.dVar63))) - (f.dVar31))) * (0.5)); return 1082
        case 1084: if ((b(((b((((f.dVar31) + (DAT_0012d040))) < (0.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = DAT_0012d048; return DAT_0012d048 })(); return b((f.fVar28) < (DAT_0012ccb0)) })()) != 0))) != 0) { return 134 } else { return 1081 }
        case 1085: return 182
        case 1086: return 316
        case 1087: if ((b(((b((f.fVar22) != (25.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((0.85) <= (f.fVar28)) })()) != 0))) != 0) { return 1086 } else { return 1085 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep34(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1088: return 316
        case 1089: if ((b((0.0) <= (((f.dVar31) + (DAT_0012d040))))) != 0) { return 1088 } else { return 133 }
        case 1090: f.fVar70 = f32(0.0); return 1089
        case 1091: if ((b((0.0) <= (((f.dVar63) + (DAT_0012d040))))) != 0) { return 1090 } else { return 1084 }
        case 1092: return 316
        case 1093: f.fVar70 = f32(f32(((DAT_0012ce60) - (f.dVar31)))); return 1092
        case 1094: return 112
        case 1095: if ((b(((b((f.fVar55) <= (3.5))) != 0) || ((b((f.dVar63) <= (DAT_0012ce00))) != 0))) != 0) { return 1094 } else { return 1093 }
        case 1096: return 134
        case 1097: if ((b(((b((((f.dVar31) + (DAT_0012ce58))) < (0.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = DAT_0012d008; return DAT_0012d008 })(); return b((f.fVar28) < (DAT_0012ccb0)) })()) != 0))) != 0) { return 1096 } else { return 1095 }
        case 1098: return 133
        case 1099: if ((b((((f.dVar31) + (DAT_0012ce58))) < (0.0))) != 0) { return 1098 } else { return 1092 }
        case 1100: f.dVar77 = DAT_0012ce60; return 1099
        case 1101: f.fVar70 = f32(0.0); return 1100
        case 1102: if ((b((((f.dVar63) + (DAT_0012ce58))) < (0.0))) != 0) { return 1097 } else { return 1101 }
        case 1103: if ((b((f.fVar79) < (6.0))) != 0) { return 1102 } else { return 1091 }
        case 1104: return 135
        case 1105: if ((b(((b(((b(((b((9.0) <= (f.fVar26))) != 0) || ((b((f.fVar55) <= (3.5))) != 0))) != 0) || ((b((f.dVar63) <= (DAT_0012ce00))) != 0))) != 0) || ((b((6.5) <= (f.fVar79))) != 0))) != 0) { return 1104 } else { return 132 }
        case 1106: if ((b((f.iVar19) < (0x31))) != 0) { return 1105 } else { return 1078 }
        case 1107: if ((b((f.dVar39) <= (DAT_0012cc40))) != 0) { return 1106 } else { return 1071 }
        case 1108: return 202
        case 1109: f.dVar62 = ((((f.dVar63) - (f.dVar31))) * (0.5)); return 1108
        case 1110: f.dVar63 = ((DAT_0012d048) - (f.dVar63)); return 131
        case 1111: return 123
        case 1112: if ((b((0.0) <= (((f.dVar31) + (DAT_0012d040))))) != 0) { return 1111 } else { return 1110 }
        case 1113: return 147
        case 1114: f.dVar38 = ((f.dVar31) + (DAT_0012d040)); return 1113
        case 1115: if ((b((0.5) <= (((f.dVar63) + (DAT_0012d040))))) != 0) { return 130 } else { return 1112 }
        case 1116: if ((b(((b((f.fVar35) <= (f.fVar22))) != 0) || ((b((f.fVar24) <= (1.0))) != 0))) != 0) { return 1115 } else { return 1107 }
        case 1117: if ((b(((b(((b(((b(((b((f.fVar22) <= (f.fVar55))) != 0) || ((b((f.iVar19) < (0x19))) != 0))) != 0) || ((b((5.5) <= (f.fVar54))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar24 = f32(readF32(f.param_1.plus(0x268))); return f32(readF32(f.param_1.plus(0x268))) })(); return b(((b((3.5) <= (((f.fVar40) - (f.fVar24))))) != 0) || ((b((f.fVar79) < (f.fVar52))) != 0)) })()) != 0))) != 0) || ((b(((b((0.5) <= (((f.fVar55) - (f.fVar24))))) != 0) || ((b(((b((6.6) <= (f.dVar53))) != 0) || ((b((4.0) <= (((readF32(f.param_1.plus(0x26c))) - (f.fVar40))))) != 0))) != 0))) != 0))) != 0) { return 1055 } else { return 1116 }
        case 1118: f.iVar19 = readI32(f.param_1.plus(0x1f8)); return 1117
        case 1119: if ((b((3.0) < (f.fVar55))) != 0) { return 1118 } else { return 849 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep35(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1120: f.fVar71 = f32(f.fVar22); return 1119
        case 1121: f.dVar77 = DAT_0012cca0; return 1120
        case 1122: return 316
        case 1123: f.fVar70 = f32(((5.0) - (f.fVar55))); return 1122
        case 1124: if ((b((((f.fVar55) + (-(5.0)))) < (0.0))) != 0) { return 1123 } else { return 1122 }
        case 1125: f.fVar70 = f32(0.0); return 1124
        case 1126: f.fVar70 = f32(((5.0) - (f.fVar22))); return 1122
        case 1127: return 139
        case 1128: f.fVar24 = f32(10.0); return 1127
        case 1129: if ((b((((f.fVar55) + (-(5.0)))) < (0.0))) != 0) { return 1128 } else { return 1126 }
        case 1130: if ((b((0.0) <= (((f.fVar22) + (-(5.0)))))) != 0) { return 1125 } else { return 1129 }
        case 1131: f.fVar70 = f32(((f.fVar54) - (f.fVar55))); return 1122
        case 1132: f.fVar54 = f32(4.5); return 111
        case 1133: return 316
        case 1134: if ((b((0.0) <= (((f.dVar31) + (-(4.5)))))) != 0) { return 1133 } else { return 1132 }
        case 1135: f.fVar70 = f32(0.0); return 1134
        case 1136: return 125
        case 1137: return 124
        case 1138: if ((b((((f.dVar31) + (-(4.5)))) < (0.0))) != 0) { return 1137 } else { return 1136 }
        case 1139: if ((b((((f.fVar22) + (-(4.5)))) < (0.0))) != 0) { return 1138 } else { return 110 }
        case 1140: if ((b((f.iVar19) == (1))) != 0) { return 1130 } else { return 1139 }
        case 1141: return 182
        case 1142: return 316
        case 1143: if ((b(((b(((b((f.fVar35) <= (f.fVar22))) != 0) || ((b((0.0) <= (((f.dVar31) + (DAT_0012ce58))))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar77 = DAT_0012ce60; return DAT_0012ce60 })(); return b((DAT_0012cdf0) <= (f.fVar28)) })()) != 0))) != 0) { return 1142 } else { return 1141 }
        case 1144: f.fVar70 = f32(0.0); return 1143
        case 1145: return 202
        case 1146: f.dVar62 = ((DAT_0012ce60) - (f.dVar62)); return 1145
        case 1147: return 264
        case 1148: f.dVar62 = ((((DAT_0012d008) - (f.dVar62))) - (f.dVar31)); return 1147
        case 1149: if ((b((((f.dVar31) + (DAT_0012ce58))) < (0.0))) != 0) { return 1148 } else { return 1146 }
        case 1150: if ((b(((b((f.fVar22) < (f.fVar35))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar62 = f.fVar22; return f.fVar22 })(); return b((((f.dVar62) + (DAT_0012ce58))) < (0.0)) })()) != 0))) != 0) { return 1149 } else { return 1144 }
        case 1151: if ((b(((b(((b(((b((f.fVar54) < (6.0))) != 0) && ((b((0xc) < (readI32(f.param_1.plus(0x1f8))))) != 0))) != 0) && ((b((f.fVar28) < (DAT_0012cc40))) != 0))) != 0) && ((b((8.0) < (f.fVar57))) != 0))) != 0) { return 1150 } else { return 1140 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep36(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1152: if ((b(((b(((b(((b((4.0) < (f.fVar55))) != 0) && ((b((0.0) < (f.fVar52))) != 0))) != 0) && ((b(((b((0.0) < (f.fVar79))) != 0) && ((b(((b((f.fVar52) < (7.5))) != 0) && ((b((f.fVar79) < (7.5))) != 0))) != 0))) != 0))) != 0) && ((b((((f.fVar40) - (readF32(f.param_1.plus(0x268))))) < (2.5))) != 0))) != 0) { return 1151 } else { return 1121 }
        case 1153: f.dVar34 = f.dVar31; return 1152
        case 1154: f.fVar54 = f32(((f.fVar57) - (f.fVar22))); return 1153
        case 1155: return 316
        case 1156: f.fVar70 = f32(((3.0) - (f.fVar55))); return 1155
        case 1157: return 316
        case 1158: return 219
        case 1159: f.fVar22 = f32(((((6.0) - (f.fVar67))) - (f.fVar41))); return 1158
        case 1160: if ((b(((b(((b((((f.fVar41) + (-(3.0)))) < (0.5))) != 0) && ((b((((f.fVar67) + (-(3.0)))) < (0.5))) != 0))) != 0) && ((b((((f.fVar67) - (f.fVar41))) < (0.85))) != 0))) != 0) { return 1159 } else { return 1157 }
        case 1161: f.fVar70 = f32(0.0); return 1160
        case 1162: if ((b((0.5) <= (((f.fVar55) + (-(3.0)))))) != 0) { return 1161 } else { return 109 }
        case 1163: return 202
        case 1164: f.dVar62 = ((((((((DAT_0012d008) - (f.dVar83))) - (f.dVar59))) * (0.5))) * (0.5)); return 1163
        case 1165: return 316
        case 1166: if ((b(((b((0.5) <= (((f.dVar59) + (DAT_0012ce58))))) != 0) || ((b((0.5) <= (((f.dVar83) + (DAT_0012ce58))))) != 0))) != 0) { return 1165 } else { return 1164 }
        case 1167: f.fVar70 = f32(0.0); return 1166
        case 1168: f.dVar62 = ((DAT_0012ce60) - (f.dVar31)); return 1163
        case 1169: if ((b((0.5) <= (((f.dVar31) + (DAT_0012ce58))))) != 0) { return 1167 } else { return 1168 }
        case 1170: if ((b(((b(((b((f.fVar40) < (5.5))) != 0) && ((b((f.fVar52) < (7.5))) != 0))) != 0) && ((b(((b((f.fVar79) < (7.5))) != 0) && ((b((0x24) < (readI32(f.param_1.plus(0x188))))) != 0))) != 0))) != 0) { return 1169 } else { return 1162 }
        case 1171: if ((b((5.0) <= (f.fVar55))) != 0) { return 1170 } else { return 1154 }
        case 1172: f.dVar62 = ((f.dVar62) * (f.dVar38)); return 202
        case 1173: f.dVar62 = ((4.5) - (f.dVar63)); return 201
        case 1174: f.dVar38 = 0.7; return 1173
        case 1175: return 316
        case 1176: if ((b((0.5) <= (((f.dVar63) + (-(4.5)))))) != 0) { return 1175 } else { return 1174 }
        case 1177: return 316
        case 1178: return 201
        case 1179: f.dVar62 = ((3.5) - (f.dVar63)); return 1178
        case 1180: f.dVar38 = 0.7; return 1179
        case 1181: if ((b((((f.dVar63) + (-(3.5)))) < (0.5))) != 0) { return 1180 } else { return 1177 }
        case 1182: if ((b((1.2) <= (abs(((f.fVar71) - (f.fVar69)))))) != 0) { return 1181 } else { return 1176 }
        case 1183: return 218
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep37(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1184: return 219
        case 1185: f.fVar22 = f32(((((9.0) - (f.fVar71))) - (f.fVar67))); return 1184
        case 1186: return 316
        case 1187: f.fVar70 = f32(((3.0) - (f.fVar71))); return 1186
        case 1188: return 316
        case 1189: if ((b((3.0) <= (f.fVar71))) != 0) { return 1188 } else { return 200 }
        case 1190: if ((b((0.5) <= (((f.dVar83) + (-(4.5)))))) != 0) { return 1189 } else { return 1185 }
        case 1191: if ((b((f.fVar82) < (1.2))) != 0) { return 1190 } else { return 1183 }
        case 1192: return 316
        case 1193: return 197
        case 1194: f.dVar38 = ((f.dVar38) - (f.dVar63)); return 1193
        case 1195: f.dVar38 = 9.6; return 199
        case 1196: if ((b((((f.dVar62) + (-(4.8)))) < (0.5))) != 0) { return 1195 } else { return 1192 }
        case 1197: if ((b((f.fVar22) < (5.5))) != 0) { return 1196 } else { return 1191 }
        case 1198: return 202
        case 1199: f.dVar62 = ((((((((7.8) - (f.dVar63))) - (f.dVar38))) * (0.5))) * (DAT_0012cc40)); return 1198
        case 1200: return 264
        case 1201: f.dVar62 = ((((f.dVar38) - (f.dVar63))) - (f.dVar31)); return 1200
        case 1202: return 316
        case 1203: if ((b((0.5) <= (((f.dVar63) + (DAT_0012ce58))))) != 0) { return 1202 } else { return 198 }
        case 1204: f.dVar38 = DAT_0012d008; return 1203
        case 1205: return 202
        case 1206: f.dVar62 = ((((((((DAT_0012d008) - (f.dVar63))) - (f.dVar38))) * (0.5))) * (DAT_0012cc40)); return 1205
        case 1207: if ((b((1.0) <= (f.fVar71))) != 0) { return 1206 } else { return 1204 }
        case 1208: if ((b((abs(((f.fVar69) - (f.fVar71)))) < (1.0))) != 0) { return 1207 } else { return 1199 }
        case 1209: if ((b((f.fVar22) < (4.5))) != 0) { return 1208 } else { return 1197 }
        case 1210: return 316
        case 1211: return 264
        case 1212: f.dVar62 = ((f.dVar38) - (f.dVar62)); return 1211
        case 1213: f.dVar38 = ((f.dVar38) - (f.dVar63)); return 197
        case 1214: f.dVar38 = 10.2; return 1213
        case 1215: return 316
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep38(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1216: return 199
        case 1217: f.dVar38 = 10.6; return 1216
        case 1218: if ((b((f.fVar22) < (6.5))) != 0) { return 1217 } else { return 1215 }
        case 1219: if ((b((6.0) <= (f.fVar22))) != 0) { return 1218 } else { return 1214 }
        case 1220: f.dVar38 = 9.6; return 1213
        case 1221: if ((b((5.5) <= (f.fVar22))) != 0) { return 1219 } else { return 1220 }
        case 1222: if ((b((abs(((f.fVar69) - (f.fVar22)))) < (DAT_0012cc40))) != 0) { return 1221 } else { return 1210 }
        case 1223: return 219
        case 1224: f.fVar22 = f32(((6.0) - (f.fVar22))); return 1223
        case 1225: if ((b((((f.fVar22) + (-(3.0)))) < (0.5))) != 0) { return 1224 } else { return 1210 }
        case 1226: return 264
        case 1227: f.dVar62 = ((3.9) - (f.dVar63)); return 1226
        case 1228: if ((b(((b(((b((((f.dVar63) + (-(3.9)))) < (0.5))) != 0) && ((b((f.fVar57) < (12.0))) != 0))) != 0) && ((b((((f.dVar31) + (-(3.9)))) < (0.5))) != 0))) != 0) { return 1227 } else { return 1225 }
        case 1229: if ((b((1.2) < (abs(((f.fVar69) - (f.fVar71)))))) != 0) { return 1228 } else { return 1210 }
        case 1230: if ((b((4.5) <= (f.fVar22))) != 0) { return 1222 } else { return 1229 }
        case 1231: if ((b(((b((7.0) <= (f.fVar71))) != 0) || ((b((f.dVar38) <= (DAT_0012cdc8))) != 0))) != 0) { return 1230 } else { return 1209 }
        case 1232: if ((b(((b(((b((3.9) <= (f.dVar38))) != 0) || ((b((f.fVar57) <= (8.0))) != 0))) != 0) || ((b(((b((f.fVar71) <= (2.0))) != 0) && ((b((f.fVar69) <= (2.0))) != 0))) != 0))) != 0) { return 1231 } else { return 1182 }
        case 1233: return 316
        case 1234: f.fVar70 = f32(f32(f.dVar62)); return 1233
        case 1235: f.dVar62 = ((((3.9) - (f.dVar38))) * (0.5)); return 196
        case 1236: return 202
        case 1237: f.dVar62 = ((((3.9) - (f.dVar38))) * (0.5)); return 1236
        case 1238: f.dVar62 = ((((((DAT_0012d008) - (f.dVar63))) - (f.dVar49))) * (0.5)); return 1236
        case 1239: if ((b((1.5) <= (f.fVar37))) != 0) { return 1237 } else { return 1238 }
        case 1240: if ((b((f.fVar71) < (1.0))) != 0) { return 1239 } else { return 1235 }
        case 1241: if ((b(((b(((b(((b((readF32(f.param_1.plus(0x7c))) < (4.0))) != 0) && ((b((1.2) < (readF32(f.param_1.plus(0x7c))))) != 0))) != 0) && ((b((6.0) < (f.fVar57))) != 0))) != 0) && ((b((f.dVar38) < (3.9))) != 0))) != 0) { return 1240 } else { return 1232 }
        case 1242: return 217
        case 1243: f.fVar76 = f32(3.0); return 1242
        case 1244: f.fVar57 = f32(1.2); return 195
        case 1245: return 316
        case 1246: if ((b(((b((f.fVar22) <= (f.fVar67))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(f.fVar36); return f32(f.fVar36) })(); return b((((f.dVar83) + (DAT_0012ce50))) == (0.0)) })()) != 0))) != 0) { return 1245 } else { return 1244 }
        case 1247: f.fVar70 = f32(0.0); return 1246
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep39(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1248: return 270
        case 1249: f.fVar57 = f32(3.2); return 1248
        case 1250: f.fVar60 = f32(1.2); return 1249
        case 1251: if ((b((((f.dVar63) + (DAT_0012ce50))) < (0.5))) != 0) { return 194 } else { return 1247 }
        case 1252: return 270
        case 1253: f.fVar57 = f32(3.0); return 1252
        case 1254: f.fVar60 = f32(1.2); return 1253
        case 1255: return 194
        case 1256: if ((b((((f.dVar63) + (DAT_0012ce50))) < (0.5))) != 0) { return 1255 } else { return 1254 }
        case 1257: if ((b((f.iVar14) < (0x19))) != 0) { return 1256 } else { return 1251 }
        case 1258: return 270
        case 1259: f.fVar57 = f32(2.2); return 1258
        case 1260: f.fVar60 = f32(1.3); return 1259
        case 1261: if ((b((13.0) <= (f.fVar57))) != 0) { return 1260 } else { return 1257 }
        case 1262: return 270
        case 1263: f.fVar57 = f32(3.5); return 1262
        case 1264: f.fVar60 = f32(1.0); return 1263
        case 1265: if ((b((f.fVar54) < (10.0))) != 0) { return 1264 } else { return 1261 }
        case 1266: return 193
        case 1267: if ((b((0x30) < (f.iVar14))) != 0) { return 1266 } else { return 1265 }
        case 1268: return 316
        case 1269: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.9, 0.95, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1268
        case 1270: return 293
        case 1271: f.fVar76 = f32(3.0); return 1270
        case 1272: f.fVar57 = f32(1.2); return 1271
        case 1273: f.fVar76 = f32(2.5); return 1270
        case 1274: f.fVar57 = f32(1.3); return 1273
        case 1275: if ((b(((b((f.fVar28) <= (0.5))) != 0) || ((b((readF32(f.param_1.plus(0x1a0))) <= (0.5))) != 0))) != 0) { return 1272 } else { return 1274 }
        case 1276: if ((b(((b((DAT_0012cc40) <= (f.fVar56))) != 0) || ((b((7.0) <= (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0) { return 1275 } else { return 1269 }
        case 1277: _ = adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 4.7, 0.5, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27); return 193
        case 1278: if ((b(((b(((b(((b((3.0) < (f.fVar23))) != 0) && ((b((f.fVar45) < (6.0))) != 0))) != 0) && ((b((0x30) < (f.iVar14))) != 0))) != 0) && ((b(((b((f.fVar54) < (11.0))) != 0) && ((b((((f.fVar71) - (f.fVar69))) < (1.2))) != 0))) != 0))) != 0) { return 1277 } else { return 1267 }
        case 1279: return 115
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep40(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1280: f.dVar38 = DAT_0012cc40; return 1279
        case 1281: f.dVar62 = ((DAT_0012cde0) - (f.dVar63)); return 1280
        case 1282: return 316
        case 1283: return 197
        case 1284: if ((b((((f.dVar62) + (DAT_0012ce50))) < (0.5))) != 0) { return 1283 } else { return 1282 }
        case 1285: f.dVar38 = DAT_0012cde0; return 1284
        case 1286: if ((b((0.5) <= (((f.dVar63) + (DAT_0012ce50))))) != 0) { return 1285 } else { return 1281 }
        case 1287: return 316
        case 1288: f.fVar70 = f32(((3.0) - (f.fVar22))); return 1287
        case 1289: return 219
        case 1290: f.fVar22 = f32(((3.0) - (f.fVar69))); return 1289
        case 1291: if ((b((((f.fVar69) + (-(3.0)))) < (0.5))) != 0) { return 1290 } else { return 1287 }
        case 1292: if ((b((((f.fVar22) + (-(3.0)))) < (0.5))) != 0) { return 1288 } else { return 192 }
        case 1293: if ((b((12.0) < (f.fVar57))) != 0) { return 1292 } else { return 1286 }
        case 1294: return 316
        case 1295: f.fVar70 = f32(f32(f.dVar38)); return 1294
        case 1296: f.dVar38 = ((f.dVar38) * (DAT_0012cc40)); return 1295
        case 1297: f.dVar38 = ((3.0) - (f.fVar22)); return 1296
        case 1298: return 192
        case 1299: if ((b((0.5) <= (((f.fVar22) + (-(3.0)))))) != 0) { return 1298 } else { return 1297 }
        case 1300: f.dVar38 = ((f.dVar38) - (f.dVar63)); return 1296
        case 1301: f.dVar38 = 3.5; return 191
        case 1302: return 316
        case 1303: return 197
        case 1304: f.dVar38 = 3.5; return 1303
        case 1305: if ((b((((f.dVar62) + (-(3.5)))) < (0.5))) != 0) { return 1304 } else { return 1302 }
        case 1306: if ((b((0.5) <= (((f.dVar63) + (-(3.5)))))) != 0) { return 1305 } else { return 1301 }
        case 1307: if ((b((readI32(f.param_1.plus(0x1f8))) < (0x19))) != 0) { return 1299 } else { return 1306 }
        case 1308: return 197
        case 1309: f.dVar38 = 3.9; return 1308
        case 1310: return 316
        case 1311: if ((b((0.5) <= (((f.dVar62) + (-(3.9)))))) != 0) { return 1310 } else { return 1309 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep41(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1312: return 191
        case 1313: f.dVar38 = 3.9; return 1312
        case 1314: if ((b((((f.dVar63) + (-(3.9)))) < (0.5))) != 0) { return 1313 } else { return 1311 }
        case 1315: if ((b((0x24) < (readI32(f.param_1.plus(0x1f8))))) != 0) { return 1314 } else { return 1307 }
        case 1316: f.dVar38 = ((2.3) - (f.dVar49)); return 1295
        case 1317: if ((b((((f.dVar49) + (-(2.3)))) < (0.5))) != 0) { return 1316 } else { return 1295 }
        case 1318: f.dVar38 = ((((((4.6) - (f.dVar63))) - (f.dVar31))) * (0.5)); return 1295
        case 1319: if ((b(((b((0.5) <= (((f.dVar31) + (-(2.3)))))) != 0) || ((b((DAT_0012cc40) <= (f.fVar28))) != 0))) != 0) { return 1317 } else { return 1318 }
        case 1320: return 316
        case 1321: if ((b((0.5) <= (f.dVar38))) != 0) { return 1320 } else { return 1319 }
        case 1322: f.dVar38 = ((f.dVar63) + (-(2.3))); return 1321
        case 1323: if ((b(((b((readF32(f.param_1.plus(0x1a0))) <= (0.5))) != 0) || ((b(((b((0x47) < (f.iVar14))) != 0) && ((b((f.fVar72) <= (0.6))) != 0))) != 0))) != 0) { return 1315 } else { return 1322 }
        case 1324: if ((b(((b((f.fVar22) <= (f.fVar71))) != 0) || ((b((0x3b) < (f.iVar14))) != 0))) != 0) { return 1323 } else { return 1293 }
        case 1325: return 316
        case 1326: if ((b((1.0) < (f.fVar69))) != 0) { return 1325 } else { return 1324 }
        case 1327: if ((b((f.fVar69) <= (1.0))) != 0) { return 1326 } else { return 1278 }
        case 1328: return 270
        case 1329: f.fVar57 = f32(3.5); return 1328
        case 1330: f.fVar60 = f32(0.55); return 1329
        case 1331: return 270
        case 1332: f.fVar57 = f32(3.2); return 1331
        case 1333: f.fVar60 = f32(0.55); return 1332
        case 1334: if ((b(((b((f.dVar42) < (DAT_0012cde0))) != 0) && ((b((f.iVar14) < (0x24))) != 0))) != 0) { return 1333 } else { return 1330 }
        case 1335: return 189
        case 1336: f.fVar60 = f32(0.55); return 1335
        case 1337: if ((b(((b((8.0) <= (f.fVar52))) != 0) || ((b(((b((7.0) <= (f.fVar52))) != 0) && ((b((8.0) <= (f.fVar79))) != 0))) != 0))) != 0) { return 1336 } else { return 1334 }
        case 1338: return 190
        case 1339: return 270
        case 1340: f.fVar57 = f32(4.0); return 1339
        case 1341: f.fVar60 = f32(1.0); return 1340
        case 1342: if ((b((1.5) < (f.fVar80))) != 0) { return 1341 } else { return 1338 }
        case 1343: if ((b(((b((0x1e) < (f.iVar14))) != 0) && ((b((f.fVar26) < (10.5))) != 0))) != 0) { return 1342 } else { return 1337 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep42(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1344: f.fVar60 = f32(1.0); return 1329
        case 1345: return 270
        case 1346: f.fVar57 = f32(3.0); return 1345
        case 1347: f.fVar60 = f32(1.2); return 189
        case 1348: if ((b(((b((1.5) < (f.fVar37))) != 0) && ((b((7.0) < (f.fVar52))) != 0))) != 0) { return 1347 } else { return 190 }
        case 1349: if ((b(((b((8.0) <= (f.fVar45))) != 0) || ((b((f.fVar37) <= (1.0))) != 0))) != 0) { return 1343 } else { return 1348 }
        case 1350: return 210
        case 1351: f.fVar57 = f32(4.2); return 1350
        case 1352: f.fVar60 = f32(0.55); return 1351
        case 1353: if ((b(((b(((b((f.fVar60) < (1.0))) != 0) && ((b((f.fVar45) < (6.5))) != 0))) != 0) && ((b(((b((f.fVar26) < (9.0))) != 0) && ((b((0x3c) < (f.iVar14))) != 0))) != 0))) != 0) { return 1352 } else { return 1349 }
        case 1354: return 217
        case 1355: f.fVar76 = f32(4.5); return 1354
        case 1356: f.fVar57 = f32(0.5); return 1355
        case 1357: if ((b(((b(((b(((b((f.fVar45) < (6.5))) != 0) && ((b((f.fVar82) < (1.0))) != 0))) != 0) && ((b((0x3c) < (f.iVar14))) != 0))) != 0) && ((b((f.dVar33) < (DAT_0012cd18))) != 0))) != 0) { return 1356 } else { return 1353 }
        case 1358: return 315
        case 1359: f.fVar57 = f32(3.0); return 1358
        case 1360: f.fVar60 = f32(1.2); return 1359
        case 1361: if ((b((12.0) < (f.fVar57))) != 0) { return 1360 } else { return 1357 }
        case 1362: if ((b((2.0) < (f.fVar69))) != 0) { return 1361 } else { return 1327 }
        case 1363: return 293
        case 1364: f.fVar57 = f32(1.0); return 1363
        case 1365: f.fVar76 = f32(3.5); return 1364
        case 1366: f.fVar76 = f32(3.0); return 1364
        case 1367: if ((b(((b(((b((f.fVar52) <= (9.0))) != 0) || ((b((f.fVar54) <= (14.5))) != 0))) != 0) || ((b((3.0) <= (f.fVar78))) != 0))) != 0) { return 1365 } else { return 1366 }
        case 1368: return 217
        case 1369: f.fVar76 = f32(3.2); return 1368
        case 1370: f.fVar57 = f32(1.2); return 1369
        case 1371: if ((b(((b(((b((f.iVar14) < (0x30))) != 0) && ((b((6.5) < (f.fVar52))) != 0))) != 0) && ((b(((b((8.0) < (f.fVar54))) != 0) || ((b((7.0) < (f.fVar79))) != 0))) != 0))) != 0) { return 1370 } else { return 1367 }
        case 1372: f.fVar57 = f32(1.0); return 1363
        case 1373: f.fVar76 = f32(3.5); return 1372
        case 1374: f.fVar76 = f32(4.5); return 1372
        case 1375: if ((b(((b(((b((10.0) <= (f.fVar57))) != 0) || ((b((5.0) <= (f.fVar23))) != 0))) != 0) || ((b(((b((7.0) <= (f.fVar52))) != 0) || ((b(((b((f.iVar14) < (0x49))) != 0) || ((b((60.0) <= (f.fVar27))) != 0))) != 0))) != 0))) != 0) { return 1373 } else { return 1374 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep43(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1376: return 270
        case 1377: f.fVar57 = f32(4.3); return 1376
        case 1378: f.fVar60 = f32(0.55); return 1377
        case 1379: f.fVar57 = f32(4.7); return 1376
        case 1380: f.fVar60 = f32(0.5); return 1379
        case 1381: if ((b(((b(((b((DAT_0012cf28) < (f.dVar33))) != 0) || ((b((f.iVar14) < (0x42))) != 0))) != 0) || ((b((DAT_0012cf28) < (f.dVar32))) != 0))) != 0) { return 1378 } else { return 1380 }
        case 1382: if ((b(((b(((b((f.fVar54) < (8.0))) != 0) && ((b((f.fVar52) < (7.5))) != 0))) != 0) && ((b((f.fVar79) < (7.5))) != 0))) != 0) { return 1381 } else { return 1375 }
        case 1383: if ((b(((b(((b((1.0) <= (((f.fVar67) - (f.fVar41))))) != 0) || ((b((6.0) <= (f.fVar45))) != 0))) != 0) || ((b((f.iVar14) < (0x30))) != 0))) != 0) { return 1371 } else { return 1382 }
        case 1384: if ((b((3.0) < (f.fVar69))) != 0) { return 1383 } else { return 1362 }
        case 1385: return 209
        case 1386: return 316
        case 1387: if ((b((f.iVar19) != (1))) != 0) { return 1386 } else { return 1385 }
        case 1388: f.fVar70 = f32(f.fVar54); return 1387
        case 1389: f.iVar19 = readI32(f.param_1.plus(0x168)); return 188
        case 1390: return 316
        case 1391: f.fVar70 = f32(f.fVar54); return 1390
        case 1392: writeF32(f.pjVar1, f32(f32(f.dVar38))); return 1391
        case 1393: f.dVar38 = ((((2.5) - (f.dVar31))) * (DAT_0012ce88)); return 1392
        case 1394: f.dVar38 = ((((2.8) - (f.dVar31))) * (0.5)); return 1392
        case 1395: if ((b((f.dVar31) <= (2.8))) != 0) { return 1393 } else { return 1394 }
        case 1396: writeI32(f.param_1.plus(0x168), 1); return 1395
        case 1397: if ((b(((b(((b((f.fVar55) < (3.5))) != 0) && ((b((2.5) < (f.fVar55))) != 0))) != 0) && ((b(((b((f.fVar54) == (0.0))) != 0) && ((b((2.5) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 1396 } else { return 1389 }
        case 1398: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.6, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1397
        case 1399: return 316
        case 1400: f.fVar70 = f32(f.fVar54); return 1399
        case 1401: writeF32(f.pjVar1, f32(f32(f.dVar39))); return 1400
        case 1402: f.dVar39 = ((f.dVar39) * (f.dVar53)); return 1401
        case 1403: return 187
        case 1404: if ((b((f.dVar38) < (f.dVar59))) != 0) { return 1403 } else { return 186 }
        case 1405: f.dVar53 = DAT_0012ce88; return 1404
        case 1406: writeI32(f.param_1.plus(0x168), 1); return 1405
        case 1407: f.dVar39 = ((DAT_0012cde0) - (f.dVar59)); return 1406
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep44(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1408: return 188
        case 1409: f.iVar19 = readI32(f.param_1.plus(0x168)); return 1408
        case 1410: if ((b(((b(((b((f.dVar59) <= (DAT_0012cde0))) != 0) || ((b((DAT_0012cca0) <= (f.dVar59))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (DAT_0012cde0))) != 0))) != 0) { return 1409 } else { return 1407 }
        case 1411: f.dVar39 = ((((3.3) - (f.dVar31))) * (DAT_0012ce88)); return 1401
        case 1412: return 186
        case 1413: f.dVar53 = 0.5; return 1412
        case 1414: f.dVar39 = ((f.dVar38) - (f.dVar31)); return 187
        case 1415: if ((b((f.dVar38) < (f.dVar31))) != 0) { return 1414 } else { return 1411 }
        case 1416: writeI32(f.param_1.plus(0x168), 1); return 1415
        case 1417: if ((b(((b((4.5) <= (f.fVar55))) != 0) || ((b(((b(((b((f.dVar31) <= (3.3))) != 0) || ((b((f.fVar54) != (0.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (3.3))) != 0))) != 0))) != 0) { return 1410 } else { return 1416 }
        case 1418: f.dVar38 = DAT_0012cdf8; return 1417
        case 1419: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.2, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1418
        case 1420: if ((b(((b((f.dVar33) <= (DAT_0012ce68))) != 0) || ((b(((b((f.dVar32) <= (DAT_0012ce68))) != 0) && ((b((readF32(f.param_1.plus(0x1a0))) <= (0.5))) != 0))) != 0))) != 0) { return 1419 } else { return 1398 }
        case 1421: return 316
        case 1422: f.fVar70 = f32(f.fVar54); return 1421
        case 1423: writeF32(f.pjVar1, f32(0.0)); return 1422
        case 1424: if ((b(((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) || ((b(((b((f.fVar54) != (0.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(readF32(f.pjVar1)); return f32(readF32(f.pjVar1)) })(); return b((((readF32(f.pjVar1)) + (f.param_4))) <= (3.0)) })()) != 0))) != 0))) != 0) { return 1423 } else { return 1421 }
        case 1425: f.fVar70 = f32(f.fVar54); return 1421
        case 1426: writeF32(f.pjVar1, f32(f32(f.dVar38))); return 1425
        case 1427: f.dVar38 = ((((3.3) - (f.dVar31))) * (DAT_0012ce88)); return 1426
        case 1428: f.dVar38 = ((((f.dVar38) - (f.dVar31))) * (0.5)); return 1426
        case 1429: if ((b((f.dVar31) <= (f.dVar38))) != 0) { return 1427 } else { return 1428 }
        case 1430: writeI32(f.param_1.plus(0x168), 1); return 1429
        case 1431: if ((b(((b(((b((4.5) <= (f.fVar55))) != 0) || ((b((f.dVar31) <= (3.3))) != 0))) != 0) || ((b(((b((f.fVar54) != (0.0))) != 0) || ((b(((b((f.fVar28) <= (DAT_0012cc40))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (DAT_0012cde0))) != 0))) != 0))) != 0))) != 0) { return 1424 } else { return 1430 }
        case 1432: f.dVar38 = DAT_0012cdf8; return 1431
        case 1433: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.5, 1.0, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1432
        case 1434: if ((b(((b(((b((f.fVar45) < (8.0))) != 0) && ((b(((b((0x24) < (f.iVar14))) != 0) || ((b((f.fVar52) < (6.5))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1a0))) < (0.3))) != 0))) != 0) { return 1433 } else { return 1420 }
        case 1435: return 217
        case 1436: f.fVar76 = f32(f.fVar78); return 1435
        case 1437: f.fVar57 = f32(1.0); return 1436
        case 1438: return 185
        case 1439: if ((b(((b((6.5) < (f.fVar79))) != 0) || ((b(((b(((b((4.8) <= (f.dVar42))) != 0) || ((b((f.fVar78) <= (3.5))) != 0))) != 0) || ((b((DAT_0012cf28) <= (f.dVar33))) != 0))) != 0))) != 0) { return 1438 } else { return 1437 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep45(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1440: f.fVar76 = f32(4.3); return 1435
        case 1441: f.fVar57 = f32(0.9); return 1440
        case 1442: if ((b(((b(((b(((b((f.iVar14) < (0x3c))) != 0) && ((b(((b((5.0) <= (f.fVar23))) != 0) || ((b((7.0) <= (f.fVar52))) != 0))) != 0))) != 0) || ((b((DAT_0012cc40) <= (f.fVar72))) != 0))) != 0) || ((b(((b((7.0) <= (f.fVar52))) != 0) || ((b((7.5) <= (f.fVar79))) != 0))) != 0))) != 0) { return 1439 } else { return 1441 }
        case 1443: if ((f.bVar9) != 0) { return 1442 } else { return 185 }
        case 1444: return 217
        case 1445: f.fVar76 = f32(4.2); return 1444
        case 1446: f.fVar57 = f32(0.8); return 1445
        case 1447: if ((b(((b(((b((3.5) < (f.fVar55))) != 0) && ((b((3.5) < (f.fVar41))) != 0))) != 0) && ((b(((b((f.fVar52) < (9.0))) != 0) && ((b(((b(((b((3.5) < (f.fVar24))) != 0) && ((b((3.5) < (f.fVar44))) != 0))) != 0) && ((b((0x36) < (f.iVar14))) != 0))) != 0))) != 0))) != 0) { return 1446 } else { return 1443 }
        case 1448: return 217
        case 1449: f.fVar76 = f32(4.7); return 1448
        case 1450: f.fVar57 = f32(0.8); return 1449
        case 1451: if ((b(((b(((b(((b((f.fVar82) < (1.0))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) && ((b((f.fVar57) < (12.0))) != 0))) != 0) && ((b(((b(((b((f.fVar45) < (6.0))) != 0) && ((b((0x48) < (f.iVar14))) != 0))) != 0) && ((b((f.fVar79) < (7.0))) != 0))) != 0))) != 0) { return 1450 } else { return 1447 }
        case 1452: if ((b((4.0) < (f.fVar69))) != 0) { return 1451 } else { return 1384 }
        case 1453: return 210
        case 1454: f.fVar60 = f32(1.2); return 1453
        case 1455: f.fVar57 = f32(3.5); return 1454
        case 1456: f.fVar57 = f32(3.9); return 1454
        case 1457: if ((b(((b((f.dVar42) <= (DAT_0012cde8))) != 0) || ((b((f.iVar14) < (0x31))) != 0))) != 0) { return 1455 } else { return 1456 }
        case 1458: return 315
        case 1459: f.fVar57 = f32(3.2); return 1458
        case 1460: f.fVar60 = f32(1.2); return 1459
        case 1461: if ((b(((b(((b((f.iVar14) < (0x2b))) != 0) || ((b((9.0) <= (f.fVar54))) != 0))) != 0) || ((b((7.8) <= (f.dVar32))) != 0))) != 0) { return 1460 } else { return 1457 }
        case 1462: return 217
        case 1463: f.fVar76 = f32(5.0); return 1462
        case 1464: f.fVar57 = f32(0.75); return 1463
        case 1465: return 184
        case 1466: if ((b((f.fVar54) < (13.0))) != 0) { return 1465 } else { return 1464 }
        case 1467: return 315
        case 1468: f.fVar57 = f32(4.2); return 1467
        case 1469: f.fVar60 = f32(0.9); return 1468
        case 1470: if ((b((f.fVar54) < (12.0))) != 0) { return 1469 } else { return 1466 }
        case 1471: if ((b(((b(((b((f.dVar33) < (DAT_0012cd18))) != 0) && ((b((f.fVar56) < (DAT_0012cc40))) != 0))) != 0) && ((b(((b((0x24) < (f.iVar14))) != 0) && ((b((f.dVar32) < (DAT_0012cd18))) != 0))) != 0))) != 0) { return 1470 } else { return 1461 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep46(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1472: return 217
        case 1473: f.fVar76 = f32(5.0); return 1472
        case 1474: f.fVar57 = f32(0.75); return 1473
        case 1475: return 196
        case 1476: f.dVar62 = ((DAT_0012cf18) - (f.dVar62)); return 1475
        case 1477: if ((b((f.fVar54) < (13.0))) != 0) { return 184 } else { return 1474 }
        case 1478: return 293
        case 1479: f.fVar76 = f32(4.7); return 1478
        case 1480: f.fVar57 = f32(1.0); return 1479
        case 1481: f.fVar76 = f32(4.3); return 1478
        case 1482: f.fVar57 = f32(0.9); return 1481
        case 1483: if ((b((f.fVar52) <= (6.0))) != 0) { return 1480 } else { return 1482 }
        case 1484: if ((b((f.fVar54) < (12.0))) != 0) { return 1483 } else { return 1477 }
        case 1485: if ((b(((b(((b(((b((f.fVar52) < (7.5))) != 0) && ((b((f.fVar45) < (6.0))) != 0))) != 0) && ((b((f.fVar72) < (DAT_0012cc40))) != 0))) != 0) && ((b((0x30) < (f.iVar14))) != 0))) != 0) { return 1484 } else { return 1471 }
        case 1486: if ((b((5.0) < (f.fVar69))) != 0) { return 1485 } else { return 1452 }
        case 1487: return 202
        case 1488: f.dVar62 = ((((((f.dVar38) - (f.dVar63))) - (f.dVar31))) * (0.5)); return 1487
        case 1489: return 143
        case 1490: if ((b((0.5) <= (((f.dVar31) + (DAT_0012ce58))))) != 0) { return 1489 } else { return 183 }
        case 1491: f.dVar38 = DAT_0012d008; return 1490
        case 1492: return 316
        case 1493: return 202
        case 1494: f.dVar62 = ((DAT_0012ce60) - (f.dVar38)); return 1493
        case 1495: if ((b((((f.dVar38) + (DAT_0012ce58))) < (0.5))) != 0) { return 1494 } else { return 1492 }
        case 1496: if ((b((0.6) <= (((f.dVar63) + (DAT_0012ce58))))) != 0) { return 1495 } else { return 1491 }
        case 1497: return 316
        case 1498: f.fVar70 = f32(((5.5) - (f.fVar69))); return 1497
        case 1499: return 202
        case 1500: f.dVar62 = ((DAT_0012cf38) - (f.dVar63)); return 1499
        case 1501: if ((b((((f.dVar63) + (DAT_0012cf40))) < (0.6))) != 0) { return 1500 } else { return 1498 }
        case 1502: f.fVar70 = f32(((5.5) - (f.fVar22))); return 1497
        case 1503: if ((b(((b((f.fVar54) < (12.0))) != 0) && ((b((((f.dVar63) + (-(5.5)))) < (0.6))) != 0))) != 0) { return 1502 } else { return 1497 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep47(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1504: return 143
        case 1505: f.dVar75 = 5.3; return 1504
        case 1506: if ((b((((f.dVar63) + (-(5.3)))) < (0.6))) != 0) { return 1505 } else { return 1497 }
        case 1507: if ((b((11.0) <= (f.fVar54))) != 0) { return 1503 } else { return 1506 }
        case 1508: return 143
        case 1509: f.dVar75 = 5.1; return 1508
        case 1510: if ((b((((f.dVar63) + (-(5.1)))) < (0.6))) != 0) { return 1509 } else { return 1497 }
        case 1511: if ((b((10.0) <= (f.fVar54))) != 0) { return 1507 } else { return 1510 }
        case 1512: if ((b((f.fVar54) < (9.0))) != 0) { return 1501 } else { return 1511 }
        case 1513: if ((b((8.0) <= (f.fVar54))) != 0) { return 1512 } else { return 1496 }
        case 1514: return 217
        case 1515: f.fVar76 = f32(3.9); return 1514
        case 1516: f.fVar57 = f32(1.2); return 1515
        case 1517: return 293
        case 1518: f.fVar57 = f32(1.2); return 1517
        case 1519: f.fVar76 = f32(3.0); return 1518
        case 1520: f.fVar76 = f32(3.5); return 1518
        case 1521: if ((b(((b((8.0) <= (f.fVar79))) != 0) || ((b((f.iVar19) < (0x31))) != 0))) != 0) { return 1519 } else { return 1520 }
        case 1522: if ((b(((b(((b(((b((7.0) <= (f.fVar52))) != 0) || ((b((7.0) <= (f.fVar79))) != 0))) != 0) || ((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0))) != 0) || ((b((f.iVar19) < (0x31))) != 0))) != 0) { return 1521 } else { return 1516 }
        case 1523: if ((b(((b((DAT_0012cc40) <= (f.fVar56))) != 0) || ((b(((b(((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0) || ((b((f.iVar19) < (0x31))) != 0))) != 0) || ((b((f.dVar31) <= (3.9))) != 0))) != 0))) != 0) { return 1522 } else { return 1513 }
        case 1524: f.iVar19 = readI32(f.param_1.plus(0x1f8)); return 1523
        case 1525: if ((b(((b((6.0) < (f.fVar69))) != 0) && ((b((f.fVar69) < (7.0))) != 0))) != 0) { return 1524 } else { return 1486 }
        case 1526: return 316
        case 1527: return 264
        case 1528: f.dVar62 = ((5.1) - (f.dVar63)); return 1527
        case 1529: if ((b(((b((f.fVar54) < (12.0))) != 0) && ((b((((f.dVar63) + (-(5.1)))) < (0.6))) != 0))) != 0) { return 1528 } else { return 1526 }
        case 1530: return 264
        case 1531: f.dVar62 = ((DAT_0012cf38) - (f.dVar63)); return 1530
        case 1532: if ((b((((f.dVar63) + (DAT_0012cf40))) < (0.6))) != 0) { return 1531 } else { return 1526 }
        case 1533: if ((b((11.0) <= (f.fVar54))) != 0) { return 1529 } else { return 1532 }
        case 1534: return 264
        case 1535: f.dVar62 = ((DAT_0012ce60) - (f.dVar63)); return 1534
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep48(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1536: if ((b((((f.dVar63) + (DAT_0012ce58))) < (0.6))) != 0) { return 1535 } else { return 1526 }
        case 1537: if ((b((10.0) <= (f.fVar54))) != 0) { return 1533 } else { return 1536 }
        case 1538: return 264
        case 1539: f.dVar62 = ((4.5) - (f.dVar63)); return 1538
        case 1540: if ((b((((f.dVar63) + (-(4.5)))) < (0.6))) != 0) { return 1539 } else { return 1526 }
        case 1541: if ((b((9.0) <= (f.fVar54))) != 0) { return 1537 } else { return 1540 }
        case 1542: return 217
        case 1543: f.fVar76 = f32(3.0); return 1542
        case 1544: f.fVar57 = f32(1.2); return 1543
        case 1545: if ((b(((b((1.0) <= (f.fVar82))) != 0) || ((b((readI32(f.param_1.plus(0x1f8))) < (0x31))) != 0))) != 0) { return 1544 } else { return 1541 }
        case 1546: if ((b((7.0) < (f.fVar69))) != 0) { return 1545 } else { return 1525 }
        case 1547: if ((b((f.fVar69) < (7.5))) != 0) { return 1546 } else { return 1241 }
        case 1548: f.dVar38 = f.fVar71; return 1547
        case 1549: return 293
        case 1550: f.fVar57 = f32(1.2); return 1549
        case 1551: f.fVar76 = f32(3.0); return 1550
        case 1552: f.fVar76 = f32(3.5); return 1550
        case 1553: if ((b(((b((8.0) <= (f.fVar52))) != 0) || ((b((8.0) <= (f.fVar79))) != 0))) != 0) { return 1551 } else { return 1552 }
        case 1554: return 217
        case 1555: f.fVar76 = f32(4.5); return 1554
        case 1556: f.fVar57 = f32(0.5); return 1555
        case 1557: if ((b(((b((f.fVar54) < (8.0))) != 0) && ((b((0x3c) < (f.iVar14))) != 0))) != 0) { return 1556 } else { return 1553 }
        case 1558: return 316
        case 1559: return 143
        case 1560: f.dVar75 = 4.8; return 1559
        case 1561: if ((b((((f.dVar63) + (-(4.8)))) < (0.0))) != 0) { return 1560 } else { return 1558 }
        case 1562: if ((b((4.5) <= (f.fVar22))) != 0) { return 1561 } else { return 1557 }
        case 1563: f.fVar76 = f32(3.0); return 1549
        case 1564: f.fVar57 = f32(1.2); return 1563
        case 1565: f.fVar76 = f32(2.5); return 1549
        case 1566: f.fVar57 = f32(1.3); return 1565
        case 1567: if ((b(((b((readF32(f.param_1.plus(0x1a0))) <= (0.5))) != 0) || ((b(((b((f.fVar45) <= (8.0))) != 0) && ((b((f.fVar72) <= (1.0))) != 0))) != 0))) != 0) { return 1564 } else { return 1566 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep49(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1568: f.fVar76 = f32(3.5); return 1549
        case 1569: f.fVar57 = f32(1.0); return 1568
        case 1570: f.fVar76 = f32(3.2); return 1549
        case 1571: f.fVar57 = f32(1.2); return 1570
        case 1572: if ((b((f.fVar57) < (10.0))) != 0) { return 1569 } else { return 1571 }
        case 1573: if ((b((readI32(f.param_1.plus(0x1f8))) < (0x19))) != 0) { return 1567 } else { return 1572 }
        case 1574: return 217
        case 1575: f.fVar76 = f32(4.7); return 1574
        case 1576: f.fVar57 = f32(0.5); return 1575
        case 1577: if ((b(((b(((b((((f.fVar71) - (f.fVar69))) < (1.2))) != 0) && ((b((f.fVar57) < (11.0))) != 0))) != 0) && ((b((0x30) < (readI32(f.param_1.plus(0x1f8))))) != 0))) != 0) { return 1576 } else { return 1573 }
        case 1578: if ((b((f.fVar57) <= (12.0))) != 0) { return 1562 } else { return 1577 }
        case 1579: if ((b((100.0) <= (f.fVar27))) != 0) { return 1578 } else { return 1548 }
        case 1580: f.fVar70 = f32(f.fVar36); return 1579
        case 1581: f.fVar45 = f32(((f.fVar54) - (f.fVar69))); return 1580
        case 1582: return 316
        case 1583: if ((b((f.param_14) < (0x120))) != 0) { return 1582 } else { return 1581 }
        case 1584: f.fVar70 = f32(0.0); return 1583
        case 1585: f.fVar36 = f32(0.0); return 1584
        case 1586: if ((b(uLt(((f.param_14) &- (6)), 0x11a))) != 0) { return 1171 } else { return 1585 }
        case 1587: f.dVar75 = DAT_0012ce60; return 1586
        case 1588: f.fVar60 = f32(((f.fVar35) - (f.fVar55))); return 1587
        case 1589: f.dVar49 = f.fVar35; return 1588
        case 1590: f.dVar63 = f.fVar22; return 1589
        case 1591: f.fVar70 = f32(f.fVar54); return 316
        case 1592: if ((b(!((f.bVar8) != 0))) != 0) { return 1591 } else { return 316 }
        case 1593: f.fVar70 = f32(readF32(f.pjVar1)); return 1592
        case 1594: f.bVar8 = b((b((f.fVar54) == (0.0))) != 0); return 1593
        case 1595: if ((b(((b((3.0) < (((readF32(f.pjVar1)) + (f.param_4))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar54)).isNaN)) != 0)) })()) != 0))) != 0) { return 1594 } else { return 1593 }
        case 1596: f.bVar8 = b((0) != 0); return 1595
        case 1597: if ((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) { return 209 } else { return 316 }
        case 1598: f.fVar70 = f32(f.fVar54); return 1597
        case 1599: writeF32(f.param_1.plus(0x16c), f32(f.fVar70)); return 316
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep50(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1600: f.fVar70 = f32(f32(((f.dVar53) * (f.dVar38)))); return 1599
        case 1601: writeI32(f.param_1.plus(0x168), 1); return 1600
        case 1602: f.dVar38 = ARR_0012d080[Int(b((DAT_0012cdf8) < (f.dVar42)))]; return 1601
        case 1603: f.dVar53 = ((DAT_0012cde0) - (f.dVar42)); return 1602
        case 1604: if ((b(((b(((b(((b((f.fVar54) != (0.0))) != 0) || ((b((f.dVar42) <= (DAT_0012cde0))) != 0))) != 0) || ((b((4.3) <= (f.dVar42))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (DAT_0012cde0))) != 0))) != 0) { return 1598 } else { return 1603 }
        case 1605: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1604
        case 1606: f.fVar57 = f32(3.2); return 1605
        case 1607: if ((b(((f.bVar12) != 0) || ((b((f.bVar8) != (f.bVar10))) != 0))) != 0) { return 1606 } else { return 1605 }
        case 1608: f.fVar57 = f32(2.8); return 1607
        case 1609: f.bVar10 = b((0) != 0); return 1608
        case 1610: f.bVar12 = b((b((f.fVar54) == (12.0))) != 0); return 1609
        case 1611: f.bVar8 = b((b((f.fVar54) < (12.0))) != 0); return 1610
        case 1612: if ((b(!((b(((f.fVar54)).isNaN)) != 0))) != 0) { return 1611 } else { return 1608 }
        case 1613: f.bVar10 = b((1) != 0); return 1612
        case 1614: f.bVar12 = b((0) != 0); return 1613
        case 1615: f.bVar8 = b((0) != 0); return 1614
        case 1616: if ((b((f.dVar42) < (2.8))) != 0) { return 1615 } else { return 1608 }
        case 1617: f.bVar10 = b((0) != 0); return 1616
        case 1618: f.bVar12 = b((1) != 0); return 1617
        case 1619: f.bVar8 = b((0) != 0); return 1618
        case 1620: return 293
        case 1621: f.fVar76 = f32(4.7); return 1620
        case 1622: f.fVar57 = f32(0.5); return 1621
        case 1623: return 208
        case 1624: f.fVar57 = f32(0.5); return 1623
        case 1625: if ((b(((b(((b((f.dVar38) < (4.3))) != 0) && ((b((7.0) < (f.fVar26))) != 0))) != 0) && ((b(((b((0.35) < (f.dVar39))) != 0) || ((b((5.8) <= (f.dVar32))) != 0))) != 0))) != 0) { return 1624 } else { return 1622 }
        case 1626: return 206
        case 1627: if ((b(((b(((b((f.fVar78) < (4.0))) != 0) && ((b((0.5) < (f.fVar60))) != 0))) != 0) && ((b((7.0) < (f.fVar52))) != 0))) != 0) { return 1626 } else { return 1625 }
        case 1628: return 217
        case 1629: f.fVar76 = f32(4.2); return 1628
        case 1630: f.fVar57 = f32(0.5); return 1629
        case 1631: if ((b((f.fVar78) < (4.0))) != 0) { return 206 } else { return 1625 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep51(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1632: if ((b((f.dVar39) <= (DAT_0012ccb8))) != 0) { return 1627 } else { return 1631 }
        case 1633: f.fVar76 = f32(3.2); return 1620
        case 1634: f.fVar57 = f32(0.55); return 1633
        case 1635: f.fVar76 = f32(4.2); return 1620
        case 1636: f.fVar57 = f32(0.55); return 208
        case 1637: if ((b(((b((f.iVar14) < (0x49))) != 0) || ((b((f.dVar49) <= (DAT_0012cc90))) != 0))) != 0) { return 1634 } else { return 207 }
        case 1638: if ((b(((b((3.9) <= (f.dVar38))) != 0) || ((b(((b((f.fVar26) <= (7.5))) != 0) || ((b((f.fVar52) <= (6.5))) != 0))) != 0))) != 0) { return 1632 } else { return 1637 }
        case 1639: f.fVar76 = f32(3.9); return 1620
        case 1640: f.fVar57 = f32(0.45); return 1639
        case 1641: return 205
        case 1642: f.fVar57 = f32(0.5); return 1641
        case 1643: if ((b(((b((f.dVar42) < (DAT_0012cdf8))) != 0) && ((b(((b((f.dVar38) < (3.9))) != 0) || ((b((DAT_0012ccb8) < (f.dVar39))) != 0))) != 0))) != 0) { return 1642 } else { return 1640 }
        case 1644: if ((b(((b(((b(((b(((b((4.5) <= (f.fVar23))) != 0) || ((b((f.fVar57) <= (1.0))) != 0))) != 0) && ((b(((b((DAT_0012ce48) <= (f.dVar38))) != 0) || ((b((f.fVar57) <= (0.7))) != 0))) != 0))) != 0) && ((b(((b((DAT_0012cca0) <= (f.dVar38))) != 0) || ((b((f.fVar57) <= (0.6))) != 0))) != 0))) != 0) || ((b(((b((f.dVar77) <= (8.2))) != 0) || ((b(((b((DAT_0012ce00) <= (f.dVar42))) != 0) || ((b((f.dVar39) <= (DAT_0012ccb0))) != 0))) != 0))) != 0))) != 0) { return 1638 } else { return 1643 }
        case 1645: return 217
        case 1646: f.fVar76 = f32(3.0); return 1645
        case 1647: f.fVar57 = f32(0.45); return 1646
        case 1648: if ((b(((b(((b(((b((f.fVar23) < (3.5))) != 0) && ((b((5.0) <= (f.fVar79))) != 0))) != 0) && ((b((7.0) < (f.fVar26))) != 0))) != 0) && ((b((f.iVar14) < (0x48))) != 0))) != 0) { return 1647 } else { return 1644 }
        case 1649: if ((b(((b(((b((f.fVar72) < (1.2))) != 0) && ((b((f.dVar38) < (DAT_0012cf18))) != 0))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (5.5))) != 0))) != 0) { return 1648 } else { return 1619 }
        case 1650: return 217
        case 1651: f.fVar57 = f32(1.0); return 1650
        case 1652: f.fVar76 = f32(3.5); return 1651
        case 1653: return 293
        case 1654: f.fVar76 = f32(3.5); return 1653
        case 1655: f.fVar57 = f32(0.55); return 205
        case 1656: return 207
        case 1657: if ((b((f.dVar33) <= (7.8))) != 0) { return 1656 } else { return 1655 }
        case 1658: return 204
        case 1659: if ((b(((b(((b((f.fVar54) < (9.5))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (6.0))) != 0))) != 0) && ((b((f.fVar52) < (6.5))) != 0))) != 0) { return 1658 } else { return 1657 }
        case 1660: f.fVar57 = f32(1.0); return 205
        case 1661: return 293
        case 1662: f.fVar76 = f32(3.0); return 1661
        case 1663: f.fVar57 = f32(1.0); return 1662
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep52(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1664: if ((b(((b((f.fVar54) < (8.5))) != 0) && ((b((8.0) < (f.fVar79))) != 0))) != 0) { return 1663 } else { return 1660 }
        case 1665: if ((b(((b(((b((3.0) <= (f.fVar23))) != 0) || ((b((f.dVar39) <= (DAT_0012cdc0))) != 0))) != 0) || ((b((f.fVar52) <= (6.0))) != 0))) != 0) { return 1659 } else { return 1664 }
        case 1666: return 217
        case 1667: f.fVar76 = f32(4.7); return 1666
        case 1668: f.fVar57 = f32(0.5); return 1667
        case 1669: if ((b((0.5) <= (((f.fVar22) + (-(3.5)))))) != 0) { return 204 } else { return 1665 }
        case 1670: if ((b(((b((4.3) <= (f.dVar38))) != 0) || ((b(((b(((b(((b((f.fVar52) <= (6.0))) != 0) && ((b((f.fVar79) <= (6.0))) != 0))) != 0) || ((b((f.fVar23) <= (2.0))) != 0))) != 0) || ((b(((b((f.fVar54) <= (6.8))) != 0) || ((b((f.dVar39) <= (DAT_0012cdf0))) != 0))) != 0))) != 0))) != 0) { return 1669 } else { return 1652 }
        case 1671: f.fVar76 = f32(3.0); return 1651
        case 1672: if ((b(((b(((b(((b(((b((3.0) <= (f.fVar23))) != 0) || ((b(((b((f.fVar52) <= (6.0))) != 0) && ((b((f.fVar79) <= (6.0))) != 0))) != 0))) != 0) || ((b((f.dVar39) <= (0.3))) != 0))) != 0) || ((b(((b((f.dVar77) <= (6.8))) != 0) || ((b((f.dVar38) <= (DAT_0012cca8))) != 0))) != 0))) != 0) || ((b((f.fVar78) <= (2.5))) != 0))) != 0) { return 1670 } else { return 1671 }
        case 1673: if ((b(((b(((b((f.fVar71) < (3.0))) != 0) && ((b((f.fVar69) < (3.0))) != 0))) != 0) && ((b((f.fVar52) < (8.5))) != 0))) != 0) { return 1672 } else { return 1649 }
        case 1674: if ((b((f.fVar67) <= (8.0))) != 0) { return 1673 } else { return 316 }
        case 1675: f.fVar70 = f32(0.0); return 1674
        case 1676: return 216
        case 1677: if ((b(((b(((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) || ((b((f.fVar54) != (0.0))) != 0))) != 0) || ((b(((b((((readF32(f.pjVar1)) + (f.param_4))) <= (3.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(readF32(f.pjVar1)); return f32(readF32(f.pjVar1)) })(); return b((0.5) <= (((((readF32(f.param_1.plus(0x230))) - (readF32(f.param_1.plus(0x1a8))))) - (((readF32(f.param_1.plus(0x1a8))) - (readF32(f.param_1.plus(0x234)))))))) })()) != 0))) != 0))) != 0) { return 1676 } else { return 316 }
        case 1678: writeF32(f.param_1.plus(0x16c), f32(f.fVar70)); return 316
        case 1679: writeI32(f.param_1.plus(0x168), 1); return 1678
        case 1680: f.fVar70 = f32(f32(((((3.3) - (f.dVar42))) * (f.dVar38)))); return 1679
        case 1681: f.dVar38 = DAT_0012ce88; return 1680
        case 1682: if ((b((f.dVar42) <= (DAT_0012cdf8))) != 0) { return 1681 } else { return 1680 }
        case 1683: f.dVar38 = 0.5; return 1682
        case 1684: if ((b(((b(((b(((b(((b((f.fVar54) != (0.0))) != 0) || ((b((f.dVar42) <= (3.3))) != 0))) != 0) || ((b((DAT_0012ce48) <= (f.dVar42))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x248))) <= (DAT_0012cfe0))) != 0) || ((b((((readF32(f.param_1.plus(0x248))) - (abs(readF32(f.param_1.plus(0x24c)))))) <= (DAT_0012cf68))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (3.3))) != 0))) != 0) { return 1677 } else { return 1683 }
        case 1685: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 1.0, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1684
        case 1686: f.fVar57 = f32(3.0); return 1685
        case 1687: if ((b(((b((DAT_0012cf88) <= (f.dVar48))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar57 = f32(3.5); return f32(3.5) })(); return b(((b((1.5) <= (f.fVar60))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar57 = f32(3.5); return f32(3.5) })(); return b((DAT_0012cd18) <= (f.dVar33)) })()) != 0)) })()) != 0))) != 0) { return 1686 } else { return 1685 }
        case 1688: f.fVar57 = f32(3.0); return 1685
        case 1689: if ((b(((f.bVar10) != 0) || ((b((f.bVar12) != (f.bVar13))) != 0))) != 0) { return 1688 } else { return 1685 }
        case 1690: f.fVar57 = f32(3.5); return 1689
        case 1691: f.bVar13 = b((0) != 0); return 1690
        case 1692: f.bVar10 = b((b((f.dVar42) == (DAT_0012ce20))) != 0); return 1691
        case 1693: f.bVar12 = b((b((f.dVar42) < (DAT_0012ce20))) != 0); return 1692
        case 1694: if ((b(((b(!((b(((f.dVar42)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ce20)).isNaN)) != 0))) != 0))) != 0) { return 1693 } else { return 1690 }
        case 1695: f.bVar13 = b((1) != 0); return 1694
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep53(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1696: f.bVar10 = b((0) != 0); return 1695
        case 1697: f.bVar12 = b((0) != 0); return 1696
        case 1698: if ((f.bVar8) != 0) { return 1697 } else { return 1690 }
        case 1699: f.bVar13 = b((0) != 0); return 1698
        case 1700: f.bVar10 = b((1) != 0); return 1699
        case 1701: f.bVar12 = b((0) != 0); return 1700
        case 1702: f.bVar8 = b((b((f.dVar48) < (0.35))) != 0); return 1701
        case 1703: if ((b(((b((f.fVar65) < (DAT_0012cc78))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar48)).isNaN)) != 0)) })()) != 0))) != 0) { return 1702 } else { return 1701 }
        case 1704: f.bVar8 = b((0) != 0); return 1703
        case 1705: if ((b(((b(((b((f.dVar53) <= (DAT_0012cca8))) != 0) && ((b((-(0.35)) <= (f.dVar49))) != 0))) != 0) || ((b((DAT_0012ce20) <= (f.dVar42))) != 0))) != 0) { return 1687 } else { return 1704 }
        case 1706: if ((b(((b((84.0) < (f.fVar27))) != 0) && ((b(((b((f.fVar52) < (8.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar57 = f32(3.0); return f32(3.0) })(); return b((f.fVar79) < (8.0)) })()) != 0))) != 0))) != 0) { return 1705 } else { return 1685 }
        case 1707: f.fVar57 = f32(3.0); return 1706
        case 1708: return 212
        case 1709: if ((b((0x36) < (f.iVar14))) != 0) { return 1708 } else { return 1707 }
        case 1710: return 293
        case 1711: f.fVar57 = f32(1.0); return 1710
        case 1712: f.fVar76 = f32(3.5); return 1711
        case 1713: if ((b(((b(((b((f.fVar78) <= (6.0))) != 0) || ((b(((b(((b((DAT_0012cc80) <= (f.fVar46))) != 0) || ((b((DAT_0012cc80) <= (f.fVar47))) != 0))) != 0) || ((b((DAT_0012cc80) <= (f.fVar74))) != 0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar76 = f32(f.fVar78); return f32(f.fVar78) })(); return b((0.3) <= (f.fVar45)) })()) != 0))) != 0) { return 1712 } else { return 1711 }
        case 1714: if ((b(((b((0x36) < (f.iVar14))) != 0) && ((b((f.dVar33) < (8.2))) != 0))) != 0) { return 212 } else { return 1707 }
        case 1715: if ((b((f.dVar53) < (DAT_0012ccb0))) != 0) { return 1709 } else { return 1714 }
        case 1716: return 293
        case 1717: f.fVar57 = f32(1.0); return 1716
        case 1718: f.fVar76 = f32(2.5); return 1717
        case 1719: f.fVar76 = f32(3.0); return 1717
        case 1720: if ((b((f.fVar78) <= (2.5))) != 0) { return 1718 } else { return 1719 }
        case 1721: return 217
        case 1722: f.fVar76 = f32(3.2); return 1721
        case 1723: f.fVar57 = f32(1.0); return 1722
        case 1724: if ((b((f.fVar65) < (DAT_0012cc78))) != 0) { return 1723 } else { return 1720 }
        case 1725: f.fVar76 = f32(3.5); return 1717
        case 1726: f.fVar76 = f32(3.2); return 1717
        case 1727: if ((b((f.fVar52) <= (f.fVar79))) != 0) { return 1725 } else { return 1726 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep54(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1728: if ((b(((b(((b((8.0) <= (f.fVar52))) != 0) || ((b((f.fVar27) <= (84.0))) != 0))) != 0) || ((b(((b((f.dVar42) <= (2.8))) != 0) || ((b((f.iVar14) < (0x31))) != 0))) != 0))) != 0) { return 1724 } else { return 1727 }
        case 1729: if ((b(((b(((b(((b((1.2) < (f.dVar53))) != 0) && ((b((DAT_0012ce40) < (f.dVar39))) != 0))) != 0) && ((b((f.dVar38) < (4.6))) != 0))) != 0) && ((b((f.dVar42) < (DAT_0012ce20))) != 0))) != 0) { return 1728 } else { return 1715 }
        case 1730: f.dVar53 = f.fVar57; return 1729
        case 1731: return 217
        case 1732: f.fVar76 = f32(2.7); return 1731
        case 1733: f.fVar57 = f32(1.0); return 1732
        case 1734: if ((b(((b((f.dVar49) < (DAT_0012d060))) != 0) && ((b(((b((f.dVar42) < (DAT_0012ce20))) != 0) && ((b((0.35) < (f.dVar48))) != 0))) != 0))) != 0) { return 1733 } else { return 1730 }
        case 1735: f.fVar70 = f32(f.fVar54); return 316
        case 1736: writeF32(f.pjVar1, f32(0.0)); return 1735
        case 1737: return 316
        case 1738: if ((b((2.5) < (f.fVar69))) != 0) { return 1737 } else { return 216 }
        case 1739: f.fVar69 = f32(((f.fVar70) + (f.param_4))); return 215
        case 1740: f.fVar70 = f32(readF32(f.pjVar1)); return 214
        case 1741: if ((b(((b((f.iVar19) == (1))) != 0) && ((b((f.fVar54) == (0.0))) != 0))) != 0) { return 1740 } else { return 216 }
        case 1742: f.iVar19 = readI32(f.param_1.plus(0x168)); return 213
        case 1743: writeI32(f.param_1.plus(0x168), 1); return 316
        case 1744: writeF32(f.param_1.plus(0x16c), f32(f.fVar70)); return 1743
        case 1745: f.fVar70 = f32(f32(((((2.8) - (f.dVar42))) * (ARR_0012d080[Int(b((3.0) < (f.fVar78)))])))); return 1744
        case 1746: if ((b(((b(((b((f.fVar54) != (0.0))) != 0) || ((b((f.fVar78) <= (2.5))) != 0))) != 0) || ((b(((b((3.5) <= (f.fVar78))) != 0) || ((b(((b((f.fVar28) <= (DAT_0012cc40))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (2.8))) != 0))) != 0))) != 0))) != 0) { return 1742 } else { return 1745 }
        case 1747: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar36, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1746
        case 1748: f.fVar36 = f32(2.5); return 1747
        case 1749: if ((b(((b(((b(((b(((b((9.0) <= (f.fVar79))) != 0) || ((b((f.dVar49) <= (DAT_0012ce98))) != 0))) != 0) || ((b((f.fVar78) <= (2.0))) != 0))) != 0) || ((b((f.fVar27) <= (90.0))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(2.8); return f32(2.8) })(); return b((f.fVar73) <= (2.0)) })()) != 0))) != 0) { return 1748 } else { return 1747 }
        case 1750: if ((b(((b(((b((f.fVar52) <= (8.0))) != 0) || ((b(((b((f.fVar60) <= (1.5))) != 0) && ((b((((f.fVar54) - (f.fVar69))) <= (8.0))) != 0))) != 0))) != 0) || ((b(((b((f.fVar79) <= (8.5))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(3.0); return f32(3.0) })(); return b(((b((3.0) <= (f.fVar78))) != 0) && ((b((f.fVar27) <= (108.0))) != 0)) })()) != 0))) != 0))) != 0) { return 1734 } else { return 1749 }
        case 1751: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar76, f.fVar57, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 316
        case 1752: f.fVar76 = f32(4.2); return 217
        case 1753: f.fVar57 = f32(0.55); return 1752
        case 1754: if ((b(((b(((b((1.0) <= (f.fVar56))) != 0) || ((b((8.0) <= (((f.fVar54) - (f.fVar69))))) != 0))) != 0) || ((b(((b((1.0) <= (f.fVar72))) != 0) || ((b((f.iVar14) < (0x3c))) != 0))) != 0))) != 0) { return 1750 } else { return 1753 }
        case 1755: return 293
        case 1756: f.fVar57 = f32(0.65); return 1755
        case 1757: f.fVar76 = f32(4.2); return 1756
        case 1758: f.fVar76 = f32(4.5); return 1756
        case 1759: if ((b(((b(((b((f.dVar31) <= (DAT_0012ce00))) != 0) || ((b((f.dVar59) <= (DAT_0012ce00))) != 0))) != 0) || ((b((f.dVar81) <= (DAT_0012ce00))) != 0))) != 0) { return 1757 } else { return 1758 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep55(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1760: return 316
        case 1761: return 293
        case 1762: f.fVar76 = f32(3.5); return 1761
        case 1763: f.fVar57 = f32(1.0); return 1762
        case 1764: return 270
        case 1765: f.fVar57 = f32(3.9); return 1764
        case 1766: f.fVar60 = f32(0.55); return 1765
        case 1767: f.fVar57 = f32(3.5); return 1764
        case 1768: f.fVar60 = f32(0.55); return 1767
        case 1769: if ((b(((b(((b((f.fVar27) <= (84.0))) != 0) || ((b((f.dVar39) <= (DAT_0012ccb8))) != 0))) != 0) || ((b(((b((DAT_0012ce00) <= (f.dVar42))) != 0) || ((b((f.fVar52) <= (6.5))) != 0))) != 0))) != 0) { return 1766 } else { return 1768 }
        case 1770: if ((b(((b(((b((4.5) <= (f.fVar23))) != 0) || ((b((f.fVar57) <= (DAT_0012cc40))) != 0))) != 0) || ((b((f.dVar39) <= (DAT_0012ccb8))) != 0))) != 0) { return 1769 } else { return 1763 }
        case 1771: return 217
        case 1772: f.fVar76 = f32(4.7); return 1771
        case 1773: f.fVar57 = f32(0.4); return 1772
        case 1774: return 316
        case 1775: if ((b(((b((8.0) <= (f.fVar26))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((DAT_0012cd18) <= (f.dVar32)) })()) != 0))) != 0) { return 1774 } else { return 1773 }
        case 1776: f.fVar76 = f32(4.2); return 1771
        case 1777: f.fVar57 = f32(0.55); return 1776
        case 1778: if ((b(((b((f.fVar60) <= (1.0))) != 0) || ((b(((b((f.fVar79) <= (7.0))) != 0) && ((b(((b((f.fVar54) <= (8.0))) != 0) || ((b((f.fVar52) <= (6.5))) != 0))) != 0))) != 0))) != 0) { return 1775 } else { return 1777 }
        case 1779: if ((b(((b(((b((5.3) <= (f.dVar38))) != 0) || ((b(((b((f.dVar39) <= (0.7))) != 0) && ((b((f.fVar79) <= (7.0))) != 0))) != 0))) != 0) || ((b((f.fVar26) <= (9.5))) != 0))) != 0) { return 1778 } else { return 1770 }
        case 1780: f.fVar57 = f32(1.2); return 1762
        case 1781: return 293
        case 1782: f.fVar76 = f32(3.0); return 1781
        case 1783: f.fVar57 = f32(1.2); return 1782
        case 1784: if ((b(((b((DAT_0012cff8) <= (f.dVar48))) != 0) || ((b((f.dVar49) <= (-(0.3)))) != 0))) != 0) { return 1783 } else { return 1780 }
        case 1785: if ((b(((b(((b((3.0) <= (f.fVar78))) != 0) || ((b((f.fVar26) <= (9.0))) != 0))) != 0) || ((b((f.dVar39) <= (DAT_0012cdc0))) != 0))) != 0) { return 1779 } else { return 1784 }
        case 1786: return 316
        case 1787: return 290
        case 1788: f.bVar12 = b((b((f.fVar22) < (3.0))) != 0); return 1787
        case 1789: f.bVar10 = b((b((f.fVar22) == (3.0))) != 0); return 1788
        case 1790: f.bVar8 = b((b(((f.fVar22)).isNaN)) != 0); return 1789
        case 1791: f.fVar22 = f32(((f.fVar70) + (f.param_4))); return 1790
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep56(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1792: f.fVar70 = f32(readF32(f.pjVar1)); return 1791
        case 1793: if ((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) { return 1792 } else { return 1786 }
        case 1794: f.fVar70 = f32(f.fVar54); return 1793
        case 1795: return 229
        case 1796: f.dVar38 = ((((f.dVar63) - (f.dVar42))) * (ARR_0012d080[Int(b((DAT_0012cdf8) < (f.dVar42)))])); return 1795
        case 1797: if ((b(((b(((b((f.dVar42) < (4.3))) != 0) && ((b((f.dVar63) < (f.dVar42))) != 0))) != 0) && ((b(((b((f.fVar54) == (0.0))) != 0) && ((b((3.0) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 1796 } else { return 1794 }
        case 1798: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.2, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1797
        case 1799: return 273
        case 1800: f.fVar57 = f32(3.5); return 1799
        case 1801: f.fVar60 = f32(1.0); return 1800
        case 1802: if ((b(((b(((b((f.fVar54) < (12.0))) != 0) && ((b((3.5) < (f.fVar23))) != 0))) != 0) && ((b(((b((f.fVar52) < (7.5))) != 0) && ((b(((b((f.fVar54) < (10.0))) != 0) || ((b((0x36) < (f.iVar14))) != 0))) != 0))) != 0))) != 0) { return 1801 } else { return 1798 }
        case 1803: return 228
        case 1804: f.dVar53 = ((3.0) - (f.fVar78)); return 1803
        case 1805: f.dVar38 = ARR_0012d080[Int(b((3.3) < (f.dVar42)))]; return 1804
        case 1806: if ((b(((b(((b(((b((f.dVar42) < (4.6))) != 0) && ((b((3.0) < (f.fVar78))) != 0))) != 0) && ((b((f.fVar54) == (0.0))) != 0))) != 0) && ((b((3.0) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0) { return 1805 } else { return 1794 }
        case 1807: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1806
        case 1808: if ((b(((b(((b((f.fVar79) <= (8.0))) != 0) || ((b(((b((f.fVar57) <= (DAT_0012cca8))) != 0) && ((b((f.dVar33) <= (DAT_0012ce68))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (3.0))) != 0))) != 0) { return 1802 } else { return 1807 }
        case 1809: if ((b(((b(((b(((b(((b((f.fVar57) <= (1.5))) != 0) || ((b((f.dVar81) <= (DAT_0012ce18))) != 0))) != 0) || ((b((f.dVar59) <= (DAT_0012ce18))) != 0))) != 0) || ((b(((b((0.75) <= (f.fVar45))) != 0) || ((b((f.fVar78) <= (2.5))) != 0))) != 0))) != 0) || ((b(((b((3.0) <= (f.fVar78))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((f.dVar39) <= (DAT_0012cca8)) })()) != 0))) != 0))) != 0) { return 1808 } else { return 1786 }
        case 1810: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1786
        case 1811: f.fVar57 = f32(3.2); return 1810
        case 1812: f.fVar57 = f32(2.5); return 1810
        case 1813: if ((b(((b(((b((f.dVar48) < (0.3))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0) || ((b(((b((f.dVar48) < (0.35))) != 0) && ((b((f.fVar65) < (DAT_0012cc78))) != 0))) != 0))) != 0) { return 1811 } else { return 1812 }
        case 1814: return 211
        case 1815: if ((b(((b(((b((0x35) < (f.iVar14))) != 0) || ((b((f.dVar33) <= (8.2))) != 0))) != 0) || ((b((f.dVar39) <= (1.2))) != 0))) != 0) { return 1814 } else { return 1813 }
        case 1816: f.fVar57 = f32(3.0); return 1810
        case 1817: f.fVar57 = f32(3.5); return 1810
        case 1818: if ((b(((b((f.iVar14) < (0x3d))) != 0) || ((b((DAT_0012cd18) <= (f.dVar33))) != 0))) != 0) { return 1816 } else { return 1817 }
        case 1819: if ((b(((b((f.fVar60) <= (1.0))) != 0) || ((b(((b((f.iVar14) < (0x3d))) != 0) && ((b((8.2) <= (f.dVar33))) != 0))) != 0))) != 0) { return 1815 } else { return 1818 }
        case 1820: if ((b(((b((3.0) <= (f.fVar78))) != 0) || ((b((f.fVar26) <= (9.0))) != 0))) != 0) { return 211 } else { return 1819 }
        case 1821: return 316
        case 1822: writeI32(f.param_1.plus(0x168), 1); return 1821
        case 1823: writeF32(f.param_1.plus(0x16c), f32(f.fVar70)); return 1822
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep57(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1824: f.fVar70 = f32(f32(((((2.5) - (f.dVar42))) * (ARR_0012d090[Int(b((2.8) < (f.dVar42)))])))); return 1823
        case 1825: return 213
        case 1826: f.iVar19 = readI32(f.param_1.plus(0x168)); return 1825
        case 1827: if ((b(((b(((b((3.8) <= (f.dVar42))) != 0) || ((b((f.fVar78) <= (2.5))) != 0))) != 0) || ((b(((b((f.fVar54) != (0.0))) != 0) || ((b(((b((f.fVar28) <= (DAT_0012cc40))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (2.5))) != 0))) != 0))) != 0))) != 0) { return 1826 } else { return 1824 }
        case 1828: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.5, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1827
        case 1829: if ((b(((b(((b((0.5) < (readF32(f.param_1.plus(0x1a0))))) != 0) && ((b((f.iVar14) < (0x3c))) != 0))) != 0) && ((b(((b((6.0) < (f.fVar36))) != 0) || ((b((0.6) < (f.fVar45))) != 0))) != 0))) != 0) { return 1828 } else { return 1820 }
        case 1830: return 316
        case 1831: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.5, 0.75, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1830
        case 1832: if ((b(((b(((b(((b((4.3) <= (f.dVar38))) != 0) || ((b((3.5) <= (f.fVar78))) != 0))) != 0) || ((b((f.fVar78) <= (3.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((f.fVar57) <= (1.2)) })()) != 0))) != 0) { return 1831 } else { return 1830 }
        case 1833: if ((b(((b((0.75) < (f.fVar60))) != 0) && ((b(((b((0x42) < (f.iVar14))) != 0) || ((b(((b((f.fVar54) < (10.0))) != 0) || ((b((f.fVar52) < (7.0))) != 0))) != 0))) != 0))) != 0) { return 1832 } else { return 1829 }
        case 1834: if ((b(((b((f.fVar36) < (7.0))) != 0) && ((b(((b((f.fVar54) < (10.0))) != 0) || ((b((f.fVar72) < (1.0))) != 0))) != 0))) != 0) { return 1833 } else { return 1829 }
        case 1835: return 243
        case 1836: f.fVar57 = f32(4.2); return 1835
        case 1837: f.fVar60 = f32(0.5); return 1836
        case 1838: if ((b(((b(((b((3.5) < (f.fVar78))) != 0) || ((b((f.fVar36) < (6.5))) != 0))) != 0) && ((b(((b((f.fVar45) < (0.5))) != 0) && ((b(((b((f.fVar72) < (DAT_0012ccb8))) != 0) && ((b((0x36) < (f.iVar14))) != 0))) != 0))) != 0))) != 0) { return 1837 } else { return 1834 }
        case 1839: f.fVar36 = f32(((f.fVar54) - (f.fVar69))); return 1838
        case 1840: if ((b(((b(((b(((b((5.1) <= (f.dVar38))) != 0) || ((b((0.85) <= (f.fVar45))) != 0))) != 0) || ((b((1.0) <= (f.fVar72))) != 0))) != 0) || ((b((f.iVar14) < (0x3d))) != 0))) != 0) { return 1839 } else { return 1785 }
        case 1841: return 217
        case 1842: f.fVar76 = f32(4.5); return 1841
        case 1843: f.fVar57 = f32(0.55); return 1842
        case 1844: f.fVar76 = f32(3.5); return 1841
        case 1845: f.fVar57 = f32(0.55); return 1844
        case 1846: return 293
        case 1847: f.fVar57 = f32(0.55); return 1846
        case 1848: f.fVar76 = f32(3.5); return 1847
        case 1849: if ((b(((b((f.fVar78) <= (3.5))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar76 = f32(f.fVar78); return f32(f.fVar78) })(); return b((4.5) <= (f.fVar78)) })()) != 0))) != 0) { return 1848 } else { return 1847 }
        case 1850: if ((b((DAT_0012ced0) <= (f.dVar49))) != 0) { return 1849 } else { return 1845 }
        case 1851: if ((b(((b((f.dVar39) <= (0.85))) != 0) || ((b((f.dVar33) <= (6.8))) != 0))) != 0) { return 1843 } else { return 1850 }
        case 1852: return 316
        case 1853: if ((b(((b((6.0) < (f.fVar52))) != 0) && ((b(((b((6.5) < (f.fVar79))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((5.5) < (f.fVar23)) })()) != 0))) != 0))) != 0) { return 1852 } else { return 1851 }
        case 1854: if ((b(((b(((b((4.55) < (f.dVar38))) != 0) && ((b((DAT_0012ce00) < (f.dVar42))) != 0))) != 0) && ((b(((b((0x36) < (f.iVar14))) != 0) || ((b(((b((f.dVar48) < (0.3))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0))) != 0))) != 0) { return 1853 } else { return 1840 }
        case 1855: f.fVar76 = f32(4.7); return 1761
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep58(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1856: f.fVar57 = f32(0.45); return 1855
        case 1857: f.fVar76 = f32(4.2); return 1761
        case 1858: f.fVar57 = f32(0.4); return 1857
        case 1859: if ((b(((b(((b(((b((f.fVar78) <= (3.0))) != 0) || ((b((f.fVar26) <= (8.5))) != 0))) != 0) || ((b((4.0) <= (f.fVar78))) != 0))) != 0) || ((b(((b((f.fVar60) <= (0.5))) != 0) || ((b((DAT_0012cfc0) <= (f.dVar49))) != 0))) != 0))) != 0) { return 1856 } else { return 1858 }
        case 1860: f.fVar76 = f32(4.2); return 1761
        case 1861: f.fVar57 = f32(0.45); return 1860
        case 1862: return 270
        case 1863: f.fVar57 = f32(4.7); return 1862
        case 1864: f.fVar60 = f32(0.45); return 1863
        case 1865: f.fVar57 = f32(4.2); return 1862
        case 1866: f.fVar60 = f32(0.45); return 1865
        case 1867: if ((b(((b((f.dVar39) <= (DAT_0012cdf0))) != 0) || ((b((f.fVar65) <= (DAT_0012d058))) != 0))) != 0) { return 1864 } else { return 1866 }
        case 1868: if ((b(((b(((b((f.dVar48) <= (0.3))) != 0) || ((b((-(0.3)) <= (f.dVar49))) != 0))) != 0) && ((b(((b((f.dVar48) <= (DAT_0012cfc8))) != 0) || ((b((f.fVar64) <= (f.fVar29))) != 0))) != 0))) != 0) { return 1867 } else { return 1861 }
        case 1869: f.fVar57 = f32(0.5); return 1860
        case 1870: if ((b(((b(((b((f.fVar60) <= (0.5))) != 0) && ((b(((b((DAT_0012cdf8) <= (f.dVar42))) != 0) || ((b((f.dVar39) <= (DAT_0012cdf0))) != 0))) != 0))) != 0) || ((b((f.dVar32) <= (DAT_0012cf28))) != 0))) != 0) { return 1868 } else { return 1869 }
        case 1871: return 217
        case 1872: f.fVar76 = f32(3.5); return 1871
        case 1873: f.fVar57 = f32(1.0); return 1872
        case 1874: if ((b(((b(((b(((b(((b((f.fVar23) < (4.5))) != 0) && ((b((1.0) < (f.fVar57))) != 0))) != 0) || ((b(((b((f.dVar38) < (DAT_0012ce48))) != 0) && ((b((0.7) < (f.fVar57))) != 0))) != 0))) != 0) || ((b(((b((f.dVar38) < (DAT_0012cca0))) != 0) && ((b((DAT_0012cdc0) < (f.fVar57))) != 0))) != 0))) != 0) && ((b(((b((f.dVar42) < (DAT_0012ce00))) != 0) && ((b(((b((8.2) < (f.dVar77))) != 0) && ((b((0.35) < (f.dVar39))) != 0))) != 0))) != 0))) != 0) { return 1873 } else { return 1870 }
        case 1875: if ((b(((b(((b((5.0) <= (f.fVar23))) != 0) || ((b((f.fVar26) <= (8.0))) != 0))) != 0) || ((b(((b(((b((f.fVar57) <= (0.5))) != 0) && ((b((f.fVar52) <= (7.0))) != 0))) != 0) && ((b((f.dVar32) <= (DAT_0012cd18))) != 0))) != 0))) != 0) { return 1859 } else { return 1874 }
        case 1876: f.fVar57 = f32(1.0); return 1761
        case 1877: f.fVar76 = f32(3.5); return 1876
        case 1878: f.fVar76 = f32(3.0); return 1876
        case 1879: if ((b(((b(((b((3.3) <= (f.dVar38))) != 0) || ((b(((b((f.fVar52) <= (6.0))) != 0) && ((b((f.fVar79) <= (6.0))) != 0))) != 0))) != 0) || ((b((f.dVar39) <= (DAT_0012cdc0))) != 0))) != 0) { return 1877 } else { return 1878 }
        case 1880: if ((b(((b(((b(((b((f.fVar26) <= (8.5))) != 0) || ((b((4.6) <= (f.dVar38))) != 0))) != 0) || ((b((f.fVar52) < (6.0))) != 0))) != 0) || ((b(((b((3.9) <= (f.dVar42))) != 0) || ((b((f.fVar27) <= (84.0))) != 0))) != 0))) != 0) { return 1875 } else { return 1879 }
        case 1881: if ((b(((b(((b(((b((0.6) <= (f.fVar45))) != 0) || ((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0))) != 0) || ((b((DAT_0012cc40) <= (f.fVar72))) != 0))) != 0) || ((b((f.iVar14) < (0x3d))) != 0))) != 0) { return 1854 } else { return 1880 }
        case 1882: return 217
        case 1883: f.fVar76 = f32(3.2); return 1882
        case 1884: f.fVar57 = f32(0.45); return 1883
        case 1885: if ((b(((b(((b((f.dVar38) < (DAT_0012cde0))) != 0) && ((b((f.fVar78) < (3.0))) != 0))) != 0) && ((b((6.5) < (f.fVar79))) != 0))) != 0) { return 1884 } else { return 1881 }
        case 1886: if ((b(((b(((b(((b((f.fVar78) <= (4.0))) != 0) || ((b((f.fVar46) <= (0.3))) != 0))) != 0) || ((b((-(0.7)) <= (f.fVar47))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((-(0.7)) <= (f.fVar74)) })()) != 0))) != 0) { return 1885 } else { return 1760 }
        case 1887: return 217
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep59(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1888: f.fVar76 = f32(3.5); return 1887
        case 1889: f.fVar57 = f32(0.65); return 1888
        case 1890: if ((b(((b((f.fVar54) < (9.0))) != 0) && ((b((0x3c) < (f.iVar14))) != 0))) != 0) { return 1889 } else { return 1760 }
        case 1891: f.fVar70 = f32(0.0); return 1890
        case 1892: if ((b(((b((f.dVar42) <= (DAT_0012cca0))) != 0) || ((b(((b(((b((f.fVar46) <= (1.2))) != 0) && ((b((f.fVar47) <= (1.2))) != 0))) != 0) && ((b((f.fVar74) <= (1.2))) != 0))) != 0))) != 0) { return 1886 } else { return 1891 }
        case 1893: if ((b(((b(((b(((b((f.dVar42) <= (DAT_0012ce00))) != 0) || ((b(((b((f.iVar14) < (0x37))) != 0) || ((b((f.dVar31) <= (3.3))) != 0))) != 0))) != 0) || ((b((f.dVar59) <= (3.3))) != 0))) != 0) || ((b((f.dVar81) <= (3.3))) != 0))) != 0) { return 1892 } else { return 1759 }
        case 1894: f.fVar57 = f32(0.55); return 1755
        case 1895: f.fVar76 = f32(4.7); return 1894
        case 1896: if ((b(((b(((b(((b((3.9) < (f.dVar31))) != 0) && ((b((3.9) < (f.dVar59))) != 0))) != 0) && ((b((3.9) < (f.dVar81))) != 0))) != 0) && ((b((f.dVar42) < (DAT_0012ce60))) != 0))) != 0) { return 1895 } else { return 1894 }
        case 1897: f.fVar76 = f32(f.fVar78); return 1896
        case 1898: return 217
        case 1899: f.fVar76 = f32(3.0); return 1898
        case 1900: f.fVar57 = f32(0.85); return 1899
        case 1901: if ((b((f.fVar78) < (2.5))) != 0) { return 1900 } else { return 1897 }
        case 1902: if ((b(((b(((b(((b((readI32(f.param_1.plus(0x228))) < (1))) != 0) || ((b((((f.param_14) &- (readI32(f.param_1.plus(0x228))))) < (0x241))) != 0))) != 0) || ((b((DAT_0012ce08) <= (f.fVar46))) != 0))) != 0) || ((b(((b((DAT_0012ce08) <= (f.fVar47))) != 0) || ((b((DAT_0012ce08) <= (f.fVar74))) != 0))) != 0))) != 0) { return 1893 } else { return 1901 }
        case 1903: if ((b((f.fVar54) <= (12.0))) != 0) { return 1902 } else { return 1754 }
        case 1904: return 316
        case 1905: return 293
        case 1906: f.fVar76 = f32(3.2); return 1905
        case 1907: f.fVar57 = f32(1.2); return 1906
        case 1908: f.fVar76 = f32(2.5); return 1905
        case 1909: f.fVar57 = f32(1.3); return 1908
        case 1910: if ((b((readF32(f.param_1.plus(0x1a0))) <= (0.5))) != 0) { return 1907 } else { return 1909 }
        case 1911: f.fVar57 = f32(0.5); return 1905
        case 1912: f.fVar76 = f32(4.5); return 1911
        case 1913: f.fVar76 = f32(4.2); return 1911
        case 1914: if ((b(((b((f.fVar26) <= (10.0))) != 0) || ((b((f.dVar39) <= (0.6))) != 0))) != 0) { return 1912 } else { return 1913 }
        case 1915: if ((b(((b(((b(((b((DAT_0012ccb8) <= (f.fVar45))) != 0) || ((b((DAT_0012cc40) <= (f.fVar72))) != 0))) != 0) || ((b((f.iVar14) < (0x25))) != 0))) != 0) || ((b(((b((f.dVar38) <= (4.6))) != 0) && ((b((8.5) <= (f.fVar54))) != 0))) != 0))) != 0) { return 1910 } else { return 1914 }
        case 1916: if ((b((200.0) <= (f.fVar27))) != 0) { return 1915 } else { return 1904 }
        case 1917: f.fVar70 = f32(0.0); return 1916
        case 1918: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, f.fVar60, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1904
        case 1919: f.fVar57 = f32(3.0); return 210
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep60(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1920: f.fVar60 = f32(1.2); return 1919
        case 1921: f.fVar57 = f32(2.5); return 210
        case 1922: f.fVar60 = f32(1.3); return 1921
        case 1923: if ((b(((b(((b((f.fVar57) <= (1.2))) != 0) || ((b((DAT_0012cde0) <= (f.dVar42))) != 0))) != 0) || ((b(((b((0x2f) < (f.iVar14))) != 0) || ((b(((b((4.5) <= (f.fVar23))) != 0) || ((b((f.fVar26) <= (13.0))) != 0))) != 0))) != 0))) != 0) { return 1920 } else { return 1922 }
        case 1924: if ((b((1.0) < (f.fVar56))) != 0) { return 1923 } else { return 1904 }
        case 1925: f.fVar70 = f32(0.0); return 1924
        case 1926: return 270
        case 1927: f.fVar60 = f32(0.5); return 1926
        case 1928: f.fVar57 = f32(4.2); return 1927
        case 1929: f.fVar57 = f32(4.7); return 1927
        case 1930: if ((b(((b(((b((0.3) < (f.dVar48))) != 0) && ((b((f.dVar49) < (-(0.3)))) != 0))) != 0) || ((b(((b((DAT_0012cfc8) < (f.dVar48))) != 0) && ((b((f.fVar29) < (f.fVar64))) != 0))) != 0))) != 0) { return 1928 } else { return 1929 }
        case 1931: if ((b(((b(((b((((f.fVar54) - (f.fVar69))) < (5.5))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) && ((b((0x3c) < (f.iVar14))) != 0))) != 0) { return 1930 } else { return 1925 }
        case 1932: if ((b(((b((f.fVar27) <= (180.0))) != 0) || ((b((200.0) <= (f.fVar27))) != 0))) != 0) { return 1917 } else { return 1931 }
        case 1933: if ((b(((b((f.fVar27) < (84.0))) != 0) || ((b((180.0) < (f.fVar27))) != 0))) != 0) { return 1932 } else { return 1903 }
        case 1934: return 234
        case 1935: f.iVar19 = readI32(f.param_1.plus(0x168)); return 1934
        case 1936: if ((b((f.fVar70) == (0.0))) != 0) { return 1935 } else { return 316 }
        case 1937: return 281
        case 1938: if ((b(((b(((b((f.fVar78) < (4.5))) != 0) && ((b((3.3) < (f.dVar42))) != 0))) != 0) && ((b(((b((f.fVar70) == (0.0))) != 0) && ((b((3.3) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 1937 } else { return 1936 }
        case 1939: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 1.0, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1938
        case 1940: f.fVar57 = f32(3.2); return 1939
        case 1941: f.fVar57 = f32(2.7); return 1939
        case 1942: if ((b(((b(((b(((b((f.fVar60) <= (2.0))) != 0) || ((b((f.fVar78) <= (3.0))) != 0))) != 0) || ((b((3.9) <= (f.dVar42))) != 0))) != 0) || ((b((39.0) <= (f.fVar50))) != 0))) != 0) { return 1940 } else { return 1941 }
        case 1943: f.fVar70 = f32(f32(f.dVar38)); return 316
        case 1944: writeF32(f.param_1.plus(0x16c), f32(f32(f.dVar38))); return 1943
        case 1945: writeI32(f.param_1.plus(0x168), 1); return 227
        case 1946: f.dVar38 = ((DAT_0012ce10) - (f.dVar42)); return 1945
        case 1947: if ((b((f.dVar42) <= (2.8))) != 0) { return 1946 } else { return 1945 }
        case 1948: f.dVar38 = ((((DAT_0012ce10) - (f.dVar42))) * (DAT_0012ccb0)); return 1947
        case 1949: return 216
        case 1950: return 268
        case 1951: f.fVar22 = f32(2.5); return 1950
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep61(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1952: f.fVar70 = f32(readF32(f.pjVar1)); return 1951
        case 1953: if ((b((f.fVar54) == (0.0))) != 0) { return 1952 } else { return 1949 }
        case 1954: return 216
        case 1955: if ((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) { return 1954 } else { return 226 }
        case 1956: if ((b(((b(((b(((b(((b((3.5) <= (f.fVar78))) != 0) || ((b((f.fVar78) <= (2.5))) != 0))) != 0) || ((b((f.fVar54) != (0.0))) != 0))) != 0) || ((b(((b((f.fVar28) <= (DAT_0012cc40))) != 0) || ((b((f.fVar45) <= (0.5))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (DAT_0012ce10))) != 0))) != 0) { return 1955 } else { return 1948 }
        case 1957: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1956
        case 1958: f.fVar57 = f32(3.2); return 1957
        case 1959: if ((b(((b(((b((f.fVar52) < (f.fVar79))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar57 = f32(2.5); return f32(2.5) })(); return b((f.fVar79) < (9.0)) })()) != 0))) != 0) && ((b((DAT_0012cc40) < (f.fVar70))) != 0))) != 0) { return 1958 } else { return 1957 }
        case 1960: f.fVar57 = f32(2.5); return 1959
        case 1961: if ((b(((b(((b((DAT_0012cde0) <= (f.dVar42))) != 0) || ((b((readF32(f.param_1.plus(0x1a0))) <= (0.35))) != 0))) != 0) || ((b(((b((f.fVar45) <= (0.5))) != 0) && ((b((((f.fVar54) - (f.fVar69))) <= (8.0))) != 0))) != 0))) != 0) { return 1942 } else { return 1960 }
        case 1962: return 225
        case 1963: f.fVar57 = f32(1.0); return 1962
        case 1964: if ((b(((b((f.fVar60) <= (2.0))) != 0) && ((b(((b((f.fVar52) <= (8.5))) != 0) || ((b((f.fVar79) <= (9.0))) != 0))) != 0))) != 0) { return 1963 } else { return 1961 }
        case 1965: if ((b((f.fVar54) <= (12.0))) != 0) { return 1964 } else { return 1961 }
        case 1966: return 217
        case 1967: f.fVar76 = f32(3.5); return 1966
        case 1968: f.fVar57 = f32(0.6); return 225
        case 1969: return 316
        case 1970: return 224
        case 1971: f.iVar19 = readI32(f.param_1.plus(0x168)); return 1970
        case 1972: return 236
        case 1973: f.dVar38 = ((2.5) - (f.dVar42)); return 1972
        case 1974: if ((b((f.dVar42) <= (2.8))) != 0) { return 1973 } else { return 1972 }
        case 1975: writeI32(f.param_1.plus(0x168), 1); return 1974
        case 1976: f.dVar38 = ((((2.5) - (f.dVar42))) * (DAT_0012ccb0)); return 1975
        case 1977: if ((b(((b(((b((f.fVar78) < (3.5))) != 0) && ((b((2.3) < (f.dVar42))) != 0))) != 0) && ((b(((b((DAT_0012cc40) < (f.fVar28))) != 0) && ((b((2.5) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 1976 } else { return 1971 }
        case 1978: if ((b((f.fVar70) == (0.0))) != 0) { return 1977 } else { return 1969 }
        case 1979: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.3, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1978
        case 1980: return 216
        case 1981: if ((b(((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) || ((b(((b((f.fVar54) != (0.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(readF32(f.pjVar1)); return f32(readF32(f.pjVar1)) })(); return b((((readF32(f.pjVar1)) + (f.param_4))) < (3.0)) })()) != 0))) != 0))) != 0) { return 1980 } else { return 1969 }
        case 1982: return 281
        case 1983: if ((b(((b(((b(((b((f.fVar54) == (0.0))) != 0) && ((b((f.fVar78) < (4.5))) != 0))) != 0) && ((b((3.3) < (f.dVar42))) != 0))) != 0) && ((b(((b((DAT_0012cfa8) < (((readF32(f.param_1.plus(0x248))) + (readF32(f.param_1.plus(0x24c))))))) != 0) && ((b((3.3) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 1982 } else { return 1981 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep62(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1984: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1983
        case 1985: return 231
        case 1986: f.fVar57 = f32(3.5); return 1985
        case 1987: f.fVar60 = f32(1.0); return 1986
        case 1988: if ((b(((b((78.0) < (f.fVar27))) != 0) && ((b(((b((f.fVar52) < (8.0))) != 0) || ((b((f.fVar79) < (8.0))) != 0))) != 0))) != 0) { return 1987 } else { return 1984 }
        case 1989: if ((b((0.5) < (readF32(f.param_1.plus(0x1a0))))) != 0) { return 1979 } else { return 1988 }
        case 1990: f.fVar70 = f32(readF32(f.pjVar1)); return 1969
        case 1991: if ((b((f.iVar19) == (1))) != 0) { return 1990 } else { return 1969 }
        case 1992: f.iVar19 = readI32(f.param_1.plus(0x168)); return 224
        case 1993: if ((b((f.fVar70) == (0.0))) != 0) { return 1992 } else { return 1969 }
        case 1994: return 227
        case 1995: f.dVar38 = ((2.5) - (f.dVar42)); return 1994
        case 1996: if ((b((f.dVar42) <= (2.8))) != 0) { return 1995 } else { return 1994 }
        case 1997: writeI32(f.param_1.plus(0x168), 1); return 1996
        case 1998: f.dVar38 = ((((2.5) - (f.dVar42))) * (DAT_0012ccb0)); return 1997
        case 1999: if ((b(((b((f.fVar78) < (3.5))) != 0) && ((b(((b(((b((2.3) < (f.dVar42))) != 0) && ((b((DAT_0012cc40) < (f.fVar45))) != 0))) != 0) && ((b((2.5) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 1998 } else { return 1993 }
        case 2000: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 1999
        case 2001: if ((b(((b((f.fVar57) <= (2.0))) != 0) || ((b(((b(((b((f.fVar54) <= (12.0))) != 0) || ((b((f.dVar33) <= (DAT_0012ce68))) != 0))) != 0) || ((b((DAT_0012ce10) <= (f.dVar42))) != 0))) != 0))) != 0) { return 1989 } else { return 2000 }
        case 2002: if ((b(((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0) || ((b((0.6) <= (f.dVar38))) != 0))) != 0) { return 2001 } else { return 1968 }
        case 2003: if ((b(((b(((b((f.fVar36) <= (1.0))) != 0) || ((b((f.fVar72) <= (1.0))) != 0))) != 0) || ((b((0x2f) < (f.iVar14))) != 0))) != 0) { return 2002 } else { return 1965 }
        case 2004: return 316
        case 2005: return 290
        case 2006: f.bVar8 = b((0) != 0); return 2005
        case 2007: f.bVar10 = b((b((f.fVar22) == (3.0))) != 0); return 2006
        case 2008: f.bVar12 = b((b((f.fVar22) < (3.0))) != 0); return 2007
        case 2009: if ((b(!((b(((f.fVar22)).isNaN)) != 0))) != 0) { return 2008 } else { return 2005 }
        case 2010: f.bVar8 = b((1) != 0); return 2009
        case 2011: f.bVar10 = b((0) != 0); return 2010
        case 2012: f.bVar12 = b((0) != 0); return 2011
        case 2013: f.fVar22 = f32(((f.fVar70) + (f.param_4))); return 2012
        case 2014: f.fVar70 = f32(readF32(f.pjVar1)); return 2013
        case 2015: if ((b((f.iVar19) == (1))) != 0) { return 2014 } else { return 2004 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep63(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2016: f.fVar70 = f32(f.fVar54); return 2015
        case 2017: f.iVar19 = readI32(f.param_1.plus(0x168)); return 2016
        case 2018: return 242
        case 2019: writeI32(f.param_1.plus(0x168), 1); return 2018
        case 2020: f.dVar38 = ARR_0012d080[Int(b((DAT_0012cdf8) < (f.dVar42)))]; return 2019
        case 2021: f.dVar53 = ((DAT_0012cde0) - (f.dVar42)); return 2020
        case 2022: if ((b(((b(((b(((b((f.fVar54) == (0.0))) != 0) && ((b((DAT_0012cde0) < (f.dVar42))) != 0))) != 0) && ((b((f.dVar42) < (DAT_0012cca0))) != 0))) != 0) && ((b((DAT_0012cde0) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0) { return 2021 } else { return 2017 }
        case 2023: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2022
        case 2024: f.fVar57 = f32(3.2); return 2023
        case 2025: f.fVar57 = f32(2.8); return 2023
        case 2026: if ((b(((b(((b((f.dVar39) <= (DAT_0012cca8))) != 0) || ((b((f.dVar32) <= (8.2))) != 0))) != 0) || ((b(((b((f.dVar42) <= (DAT_0012cde8))) != 0) || ((b((f.dVar33) <= (8.2))) != 0))) != 0))) != 0) { return 2024 } else { return 2025 }
        case 2027: return 223
        case 2028: if ((b(((b((f.fVar27) < (60.0))) != 0) && ((b((((f.fVar23) + (((((f.fVar61) - (f.fVar40))) - (f.fVar40))))) < (0.3))) != 0))) != 0) { return 2027 } else { return 2026 }
        case 2029: return 316
        case 2030: return 289
        case 2031: f.fVar22 = f32(2.5); return 2030
        case 2032: f.fVar70 = f32(readF32(f.pjVar1)); return 2031
        case 2033: if ((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) { return 2032 } else { return 2029 }
        case 2034: f.fVar70 = f32(f.fVar54); return 2033
        case 2035: return 241
        case 2036: if ((b(((b(((b(((b((1.0) < (f.fVar28))) != 0) && ((b((f.fVar78) < (3.5))) != 0))) != 0) && ((b((2.5) < (f.fVar78))) != 0))) != 0) && ((b(((b((f.fVar54) == (0.0))) != 0) && ((b((2.5) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 2035 } else { return 2034 }
        case 2037: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.5, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2036
        case 2038: if ((b((2.4) < (readF32(f.param_1.plus(0x274))))) != 0) { return 2037 } else { return 2026 }
        case 2039: if ((b((f.fVar27) < (60.0))) != 0) { return 223 } else { return 2026 }
        case 2040: if ((b((f.dVar33) <= (DAT_0012d048))) != 0) { return 2028 } else { return 2039 }
        case 2041: if ((b(((b((DAT_0012ccb0) < (readF32(f.param_1.plus(0x1a0))))) != 0) && ((b((f.dVar42) < (3.3))) != 0))) != 0) { return 2040 } else { return 2026 }
        case 2042: f.iVar19 = readI32(f.param_1.plus(0x168)); return 2016
        case 2043: return 285
        case 2044: f.dVar53 = f.dVar39; return 2043
        case 2045: if ((b((f.dVar42) <= (f.dVar38))) != 0) { return 2044 } else { return 2043 }
        case 2046: f.dVar53 = ((((3.5) - (f.dVar42))) * (0.5)); return 2045
        case 2047: writeI32(f.param_1.plus(0x168), 1); return 2046
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep64(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2048: f.dVar39 = ((((3.3) - (f.dVar42))) * (DAT_0012ce88)); return 2047
        case 2049: if ((b(((b(((b((f.fVar54) == (0.0))) != 0) && ((b((3.5) < (f.fVar78))) != 0))) != 0) && ((b(((b((f.fVar78) < (4.5))) != 0) && ((b((3.3) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 2048 } else { return 2042 }
        case 2050: f.dVar38 = DAT_0012cdf8; return 2049
        case 2051: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 0.55, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2050
        case 2052: f.fVar57 = f32(3.6); return 2051
        case 2053: if ((b(((f.bVar12) != 0) || ((b((f.bVar8) != (f.bVar10))) != 0))) != 0) { return 2052 } else { return 2051 }
        case 2054: f.fVar57 = f32(3.0); return 2053
        case 2055: f.bVar10 = b((0) != 0); return 2054
        case 2056: f.bVar12 = b((b((f.dVar48) == (DAT_0012cfe0))) != 0); return 2055
        case 2057: f.bVar8 = b((b((f.dVar48) < (DAT_0012cfe0))) != 0); return 2056
        case 2058: if ((b(((b(!((b(((f.dVar48)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012cfe0)).isNaN)) != 0))) != 0))) != 0) { return 2057 } else { return 2054 }
        case 2059: f.bVar10 = b((1) != 0); return 2058
        case 2060: f.bVar12 = b((0) != 0); return 2059
        case 2061: f.bVar8 = b((0) != 0); return 2060
        case 2062: if ((b((f.dVar49) < (DAT_0012cfc0))) != 0) { return 2061 } else { return 2054 }
        case 2063: f.bVar10 = b((0) != 0); return 2062
        case 2064: f.bVar12 = b((1) != 0); return 2063
        case 2065: f.bVar8 = b((0) != 0); return 2064
        case 2066: if ((b(((b(((b((f.iVar14) < (0x37))) != 0) || ((b((1.2) <= (f.dVar38))) != 0))) != 0) || ((b(((b((0.85) <= (f.fVar45))) != 0) && ((b((((((f.dVar62) + (DAT_0012cdc8))) - (f.dVar42))) <= (f.dVar38))) != 0))) != 0))) != 0) { return 2041 } else { return 2065 }
        case 2067: if ((b(((b((0x3c) < (f.iVar14))) != 0) || ((b((f.fVar27) < (66.0))) != 0))) != 0) { return 2066 } else { return 2003 }
        case 2068: f.dVar38 = f.fVar72; return 2067
        case 2069: return 217
        case 2070: f.fVar76 = f32(4.7); return 2069
        case 2071: f.fVar57 = f32(0.5); return 222
        case 2072: if ((b(((b(((b(((b((f.fVar36) < (1.0))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) && ((b(uLt(((readI32(f.param_1.plus(0x1f8))) &- (0x41)), 0x2b))) != 0))) != 0) && ((b(((b((((f.fVar54) - (f.fVar69))) < (7.0))) != 0) && ((b((f.fVar27) < (60.0))) != 0))) != 0))) != 0) { return 2071 } else { return 2068 }
        case 2073: return 316
        case 2074: f.fVar70 = f32(((4.5) - (f.fVar22))); return 2073
        case 2075: if ((b(((b((((f.fVar22) + (-(4.5)))) < (0.5))) != 0) && ((b((((f.dVar31) + (-(4.5)))) < (0.0))) != 0))) != 0) { return 2074 } else { return 2073 }
        case 2076: return 264
        case 2077: f.dVar62 = ((DAT_0012cde0) - (f.dVar62)); return 2076
        case 2078: if ((b((((f.fVar22) + (DAT_0012ce50))) < (0.6))) != 0) { return 2077 } else { return 2073 }
        case 2079: if ((b((f.fVar82) <= (1.0))) != 0) { return 2075 } else { return 2078 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep65(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2080: f.fVar70 = f32(f32(((((((6.6) - (f.dVar38))) - (f.dVar83))) / (3.0)))); return 2073
        case 2081: if ((b((((f.dVar38) + (-(3.3)))) < (0.5))) != 0) { return 2080 } else { return 2073 }
        case 2082: f.fVar70 = f32(f32(((f.dVar38) - (f.dVar62)))); return 2073
        case 2083: f.dVar38 = 3.3; return 221
        case 2084: f.fVar70 = f32(f32(((((((6.6) - (f.dVar62))) - (f.dVar38))) * (0.5)))); return 2073
        case 2085: if ((b((0.6) <= (((f.dVar38) + (-(3.3)))))) != 0) { return 2083 } else { return 2084 }
        case 2086: if ((b((0.0) <= (((((6.6) - (f.dVar62))) - (f.dVar83))))) != 0) { return 2081 } else { return 2085 }
        case 2087: f.dVar38 = f.fVar22; return 2086
        case 2088: if ((b((abs(((f.fVar69) - (f.fVar67)))) < (0.5))) != 0) { return 2079 } else { return 2087 }
        case 2089: return 218
        case 2090: if ((b((f.dVar62) <= (DAT_0012ce18))) != 0) { return 2089 } else { return 2088 }
        case 2091: f.fVar70 = f32(0.0); return 2090
        case 2092: if ((b((f.fVar54) < (12.0))) != 0) { return 2091 } else { return 2072 }
        case 2093: return 316
        case 2094: return 217
        case 2095: f.fVar76 = f32(f.fVar78); return 2094
        case 2096: f.fVar57 = f32(0.45); return 2095
        case 2097: if ((b((0x36) < (f.iVar14))) != 0) { return 2096 } else { return 2093 }
        case 2098: f.fVar70 = f32(0.0); return 2097
        case 2099: return 218
        case 2100: if ((b(((b(((b((2.0) <= (f.fVar74))) != 0) || ((b((2.0) <= (f.fVar47))) != 0))) != 0) || ((b((2.0) <= (f.fVar46))) != 0))) != 0) { return 2099 } else { return 2098 }
        case 2101: return 195
        case 2102: f.fVar57 = f32(1.0); return 2101
        case 2103: if ((b(((b((((f.fVar55) + (-(3.0)))) < (0.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((((f.fVar22) + (-(3.0)))) < (0.5)) })()) != 0))) != 0) { return 2102 } else { return 2093 }
        case 2104: f.fVar70 = f32(0.0); return 2103
        case 2105: return 293
        case 2106: f.fVar76 = f32(3.6); return 2105
        case 2107: f.fVar57 = f32(1.0); return 2106
        case 2108: if ((b(((b((f.fVar55) < (4.5))) != 0) && ((b((3.8) < (f.dVar31))) != 0))) != 0) { return 2107 } else { return 2104 }
        case 2109: f.fVar70 = f32(0.0); return 2093
        case 2110: if ((b((1.0) < (f.fVar82))) != 0) { return 2108 } else { return 218 }
        case 2111: if ((b((3.9) < (f.dVar83))) != 0) { return 2100 } else { return 2110 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep66(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2112: return 219
        case 2113: f.fVar22 = f32(((((12.0) - (f.fVar69))) - (f.fVar67))); return 2112
        case 2114: return 264
        case 2115: f.dVar62 = ((6.5) - (f.dVar62)); return 2114
        case 2116: if ((b((13.5) <= (f.fVar54))) != 0) { return 2115 } else { return 2113 }
        case 2117: if ((b(((b(((b((12.0) < (f.fVar54))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) && ((b((f.fVar27) < (96.0))) != 0))) != 0) { return 2116 } else { return 2093 }
        case 2118: return 218
        case 2119: if ((b((1.0) <= (f.fVar82))) != 0) { return 2118 } else { return 2117 }
        case 2120: f.fVar70 = f32(0.0); return 2119
        case 2121: if ((b(((b((f.fVar69) < (6.5))) != 0) || ((b((7.0) <= (f.fVar69))) != 0))) != 0) { return 2111 } else { return 2120 }
        case 2122: return 236
        case 2123: f.dVar38 = ((((3.3) - (f.dVar42))) * (0.6)); return 2122
        case 2124: writeI32(f.param_1.plus(0x168), 1); return 2123
        case 2125: return 233
        case 2126: if ((b(((b(((b((4.5) <= (f.fVar78))) != 0) || ((b((f.dVar42) <= (3.3))) != 0))) != 0) || ((b((f.fVar28) <= (DAT_0012cc40))) != 0))) != 0) { return 2125 } else { return 2124 }
        case 2127: if ((b((f.fVar70) == (0.0))) != 0) { return 2126 } else { return 2093 }
        case 2128: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.2, 1.35, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2127
        case 2129: f.fVar70 = f32(((f.fVar22) * (0.5))); return 2093
        case 2130: f.fVar22 = f32(((6.0) - (f.fVar69))); return 219
        case 2131: if ((b(((b((12.0) < (f.fVar54))) != 0) && ((b((f.fVar27) < (96.0))) != 0))) != 0) { return 2130 } else { return 2093 }
        case 2132: f.fVar70 = f32(0.0); return 2131
        case 2133: if ((b(((b(((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0) || ((b((1.0) <= (f.fVar82))) != 0))) != 0) || ((b((1.0) <= (f.fVar72))) != 0))) != 0) { return 2128 } else { return 2132 }
        case 2134: if ((b(((b((f.fVar69) < (6.0))) != 0) || ((b((6.5) <= (f.fVar69))) != 0))) != 0) { return 2121 } else { return 2133 }
        case 2135: return 216
        case 2136: if ((b(((b(((b((f.iVar19) != (1))) != 0) || ((b((f.fVar54) != (0.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(readF32(f.pjVar1)); return f32(readF32(f.pjVar1)) })(); return b((((readF32(f.pjVar1)) + (f.param_4))) <= (DAT_0012cde0)) })()) != 0))) != 0) { return 2135 } else { return 2093 }
        case 2137: f.iVar19 = readI32(f.param_1.plus(0x168)); return 220
        case 2138: return 240
        case 2139: if ((b(((b(((b((3.3) < (f.dVar42))) != 0) && ((b((f.dVar42) < (4.3))) != 0))) != 0) && ((b(((b((f.fVar54) == (0.0))) != 0) && ((b(((b((f.dVar75) < (f.fVar28))) != 0) && ((b((3.3) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0))) != 0) { return 2138 } else { return 2137 }
        case 2140: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2139
        case 2141: f.fVar57 = f32(3.2); return 2140
        case 2142: if ((b((f.fVar78) <= (5.0))) != 0) { return 2141 } else { return 2140 }
        case 2143: f.fVar57 = f32(3.5); return 2142
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep67(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2144: return 273
        case 2145: f.fVar57 = f32(2.5); return 2144
        case 2146: f.fVar60 = f32(1.3); return 2145
        case 2147: if ((b(((b(((b(((b((DAT_0012ce68) < (f.dVar32))) != 0) && ((b((0.5) < (f.fVar45))) != 0))) != 0) && ((b((15.0) < (f.fVar54))) != 0))) != 0) && ((b((9.0) < (f.fVar52))) != 0))) != 0) { return 2146 } else { return 2143 }
        case 2148: return 217
        case 2149: f.fVar76 = f32(f.fVar78); return 2148
        case 2150: f.fVar57 = f32(0.8); return 2149
        case 2151: if ((b(((b(((b(((b((4.5) < (f.fVar78))) != 0) && ((b(((b((f.fVar55) < (f.fVar78))) != 0) || ((b((f.fVar41) < (f.fVar78))) != 0))) != 0))) != 0) && ((b((0x6c0) < (f.param_14))) != 0))) != 0) && ((b(((b(((b((0x3c) < (f.iVar14))) != 0) && ((b((f.fVar52) < (7.5))) != 0))) != 0) && ((b((f.fVar79) < (8.0))) != 0))) != 0))) != 0) { return 2150 } else { return 2147 }
        case 2152: return 222
        case 2153: f.fVar57 = f32(0.55); return 2152
        case 2154: if ((b(((b(((b(((b((f.fVar82) < (DAT_0012cc40))) != 0) && ((b((((f.fVar54) - (f.fVar22))) < (9.0))) != 0))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) && ((b((0x48) < (f.iVar14))) != 0))) != 0) { return 2153 } else { return 2151 }
        case 2155: if ((b(((b((6.0) <= (f.fVar69))) != 0) || ((b((f.dVar62) < (DAT_0012cf18))) != 0))) != 0) { return 2134 } else { return 2154 }
        case 2156: return 217
        case 2157: f.fVar76 = f32(f.fVar78); return 2156
        case 2158: f.fVar57 = f32(1.2); return 2157
        case 2159: return 231
        case 2160: f.fVar57 = f32(2.8); return 2159
        case 2161: f.fVar60 = f32(1.2); return 2160
        case 2162: return 220
        case 2163: f.iVar19 = readI32(f.param_1.plus(0x168)); return 2162
        case 2164: return 316
        case 2165: f.fVar70 = f32(f32(((f.dVar38) * (f.dVar39)))); return 2164
        case 2166: writeF32(f.pjVar1, f32(f32(((f.dVar38) * (f.dVar39))))); return 2165
        case 2167: f.dVar39 = DAT_0012ccb0; return 2166
        case 2168: if ((b((DAT_0012cdf8) < (f.dVar53))) != 0) { return 2167 } else { return 2166 }
        case 2169: f.dVar39 = DAT_0012ce88; return 2168
        case 2170: f.dVar53 = f.dVar31; return 2169
        case 2171: f.dVar38 = ((3.5) - (f.dVar31)); return 2170
        case 2172: f.dVar53 = f.dVar42; return 2169
        case 2173: f.dVar38 = ((DAT_0012cde0) - (f.dVar42)); return 2172
        case 2174: if ((b(((b((4.5) <= (f.fVar78))) != 0) || ((b((f.dVar42) <= (DAT_0012cde0))) != 0))) != 0) { return 2171 } else { return 2173 }
        case 2175: writeI32(f.param_1.plus(0x168), 1); return 2174
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep68(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2176: if ((b(((b((f.fVar54) == (0.0))) != 0) && ((b(((b(((b(((b((f.dVar42) < (DAT_0012cca0))) != 0) && ((b((DAT_0012cde0) < (f.dVar42))) != 0))) != 0) || ((b(((b((f.dVar31) < (4.3))) != 0) && ((b((DAT_0012cde0) < (f.dVar31))) != 0))) != 0))) != 0) && ((b(((b(((b((f.iVar14) < (0x42))) != 0) && ((b((readF32(f.param_1.plus(0x24c))) < (-(0.35)))) != 0))) != 0) && ((b((3.3) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0))) != 0) { return 2175 } else { return 2163 }
        case 2177: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.2, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2176
        case 2178: if ((b(((b((f.fVar60) <= (2.0))) != 0) || ((b((f.fVar79) <= (8.5))) != 0))) != 0) { return 2177 } else { return 2161 }
        case 2179: if ((b(((b(((b((1.5) <= (f.fVar74))) != 0) || ((b((1.5) <= (f.fVar47))) != 0))) != 0) || ((b(((b((5.0) <= (f.fVar78))) != 0) || ((b(((b((1.5) <= (f.fVar46))) != 0) || ((b((DAT_0012cfc8) <= (f.fVar45))) != 0))) != 0))) != 0))) != 0) { return 2178 } else { return 2158 }
        case 2180: return 293
        case 2181: f.fVar57 = f32(1.2); return 2180
        case 2182: f.fVar76 = f32(3.5); return 2181
        case 2183: if ((b(((b(((b(((b((DAT_0012ce00) < (f.dVar42))) != 0) && ((b((DAT_0012cca8) < (f.dVar39))) != 0))) != 0) && ((b((DAT_0012cdf0) < (f.fVar45))) != 0))) != 0) && ((b((7.0) < (f.fVar52))) != 0))) != 0) { return 2182 } else { return 2181 }
        case 2184: f.fVar76 = f32(f.fVar78); return 2183
        case 2185: if ((b(((b(((b(((b((f.fVar46) < (1.0))) != 0) && ((b((f.fVar47) < (1.0))) != 0))) != 0) && ((b(((b((3.0) < (f.fVar44))) != 0) && ((b(((b((3.0) < (f.fVar41))) != 0) && ((b((3.0) < (f.fVar55))) != 0))) != 0))) != 0))) != 0) && ((b((f.fVar74) < (1.0))) != 0))) != 0) { return 2184 } else { return 2179 }
        case 2186: f.fVar76 = f32(4.7); return 2156
        case 2187: f.fVar57 = f32(0.5); return 2186
        case 2188: if ((b(((b(((b(((b((1.0) <= (f.fVar72))) != 0) || ((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0))) != 0) || ((b((1.0) <= (f.fVar82))) != 0))) != 0) || ((b((f.iVar14) < (0x3d))) != 0))) != 0) { return 2185 } else { return 2187 }
        case 2189: if ((b(((b((4.5) < (f.fVar69))) != 0) && ((b((f.dVar62) < (DAT_0012cf18))) != 0))) != 0) { return 2188 } else { return 2155 }
        case 2190: if ((b(((b((f.fVar69) < (3.0))) != 0) || ((b((3.8) < (f.dVar62))) != 0))) != 0) { return 2189 } else { return 2092 }
        case 2191: return 264
        case 2192: f.dVar62 = ((3.8) - (f.dVar62)); return 2191
        case 2193: if ((b((((f.dVar62) + (-(3.8)))) < (0.5))) != 0) { return 2192 } else { return 316 }
        case 2194: f.fVar70 = f32(0.0); return 2193
        case 2195: f.fVar70 = f32(f32(f.dVar38)); return 316
        case 2196: writeI32(f.param_1.plus(0x168), 1); return 2195
        case 2197: writeF32(f.param_1.plus(0x16c), f32(f32(f.dVar38))); return 2196
        case 2198: f.dVar38 = ((f.dVar38) * (f.dVar53)); return 229
        case 2199: f.dVar38 = ((DAT_0012cde0) - (f.dVar42)); return 228
        case 2200: f.dVar53 = ARR_0012d080[Int(b((DAT_0012cdf8) < (f.dVar42)))]; return 2199
        case 2201: return 216
        case 2202: return 239
        case 2203: f.fVar69 = f32(((f.fVar70) + (f.param_4))); return 2202
        case 2204: f.fVar70 = f32(readF32(f.pjVar1)); return 2203
        case 2205: if ((b(((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) && ((b((f.fVar54) == (0.0))) != 0))) != 0) { return 2204 } else { return 2201 }
        case 2206: if ((b(((b(((b((f.fVar54) != (0.0))) != 0) || ((b((4.5) <= (f.fVar78))) != 0))) != 0) || ((b(((b((f.dVar42) <= (DAT_0012cde0))) != 0) || ((b(((b(((b((f.param_12) <= (11.0))) != 0) || ((b((f.fVar60) <= (1.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (DAT_0012cde0))) != 0))) != 0))) != 0))) != 0) { return 2205 } else { return 2200 }
        case 2207: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2206
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep69(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2208: f.fVar57 = f32(3.2); return 2207
        case 2209: if ((b((f.iVar14) < (0x31))) != 0) { return 2208 } else { return 2207 }
        case 2210: f.fVar57 = f32(3.5); return 2209
        case 2211: return 243
        case 2212: f.fVar57 = f32(2.8); return 2211
        case 2213: f.fVar60 = f32(1.2); return 2212
        case 2214: if ((b(((b(((b(((b((8.5) < (f.fVar52))) != 0) || ((b((8.5) < (f.fVar79))) != 0))) != 0) && ((b((DAT_0012cca8) < (f.dVar39))) != 0))) != 0) && ((b(((b((f.dVar42) < (DAT_0012cca0))) != 0) && ((b((DAT_0012ce10) < (f.dVar42))) != 0))) != 0))) != 0) { return 2213 } else { return 2210 }
        case 2215: return 293
        case 2216: f.fVar76 = f32(3.0); return 2215
        case 2217: f.fVar57 = f32(1.0); return 2216
        case 2218: f.fVar76 = f32(2.8); return 2215
        case 2219: f.fVar57 = f32(1.2); return 2218
        case 2220: if ((b(((b((f.fVar60) <= (2.0))) != 0) || ((b(((b((DAT_0012cde0) <= (f.dVar42))) != 0) && ((b(((b(((b((f.fVar52) <= (9.0))) != 0) || ((b((3.5) <= (f.fVar78))) != 0))) != 0) || ((b((f.fVar79) <= (9.0))) != 0))) != 0))) != 0))) != 0) { return 2217 } else { return 2219 }
        case 2221: return 210
        case 2222: f.fVar57 = f32(3.5); return 2221
        case 2223: f.fVar60 = f32(1.0); return 2222
        case 2224: return 265
        case 2225: f.fVar57 = f32(3.2); return 2224
        case 2226: if ((b(((b(((b((1.2) < (f.dVar39))) != 0) && ((b(((b((f.iVar14) < (0x2a))) != 0) || ((b((f.fVar73) < (0.3))) != 0))) != 0))) != 0) && ((b(((b((7.0) < (f.fVar52))) != 0) || ((b((7.0) < (f.fVar79))) != 0))) != 0))) != 0) { return 2225 } else { return 2223 }
        case 2227: if ((b(((b((f.dVar33) <= (8.2))) != 0) || ((b(((b((f.dVar32) <= (8.2))) != 0) || ((b((72.0) <= (f.fVar27))) != 0))) != 0))) != 0) { return 2226 } else { return 2220 }
        case 2228: if ((b(((b((0x36) < (f.iVar14))) != 0) || ((b(((b((f.fVar52) < (7.5))) != 0) || ((b((f.fVar79) < (7.5))) != 0))) != 0))) != 0) { return 2227 } else { return 2214 }
        case 2229: return 290
        case 2230: f.bVar12 = b((b((f.fVar69) < (3.0))) != 0); return 2229
        case 2231: f.bVar10 = b((b((f.fVar69) == (3.0))) != 0); return 2230
        case 2232: f.bVar8 = b((b(((f.fVar69)).isNaN)) != 0); return 2231
        case 2233: f.fVar69 = f32(((f.fVar70) + (f.param_4))); return 230
        case 2234: f.fVar70 = f32(readF32(f.pjVar1)); return 2233
        case 2235: if ((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) { return 2234 } else { return 316 }
        case 2236: f.fVar70 = f32(f.fVar54); return 2235
        case 2237: writeI32(f.param_1.plus(0x168), 1); return 316
        case 2238: writeF32(f.param_1.plus(0x16c), f32(f.fVar70)); return 2237
        case 2239: f.fVar70 = f32(f32(((f.dVar38) * (((3.0) - (f.fVar78)))))); return 2238
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep70(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2240: f.dVar38 = DAT_0012ce88; return 2239
        case 2241: if ((b((f.dVar42) <= (3.3))) != 0) { return 2240 } else { return 2239 }
        case 2242: f.dVar38 = 0.5; return 2241
        case 2243: if ((b(((b(((b((f.fVar78) <= (3.0))) != 0) || ((b((f.fVar54) != (0.0))) != 0))) != 0) || ((b(((b((3.9) <= (f.dVar42))) != 0) || ((b(((b((f.fVar28) <= (DAT_0012cc40))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (3.0))) != 0))) != 0))) != 0))) != 0) { return 2236 } else { return 2242 }
        case 2244: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2243
        case 2245: if ((b(((b((f.fVar79) <= (8.5))) != 0) || ((b((readF32(f.param_1.plus(0x1a0))) <= (0.5))) != 0))) != 0) { return 2228 } else { return 2244 }
        case 2246: writeF32(f.param_1.plus(0x16c), f32(f.fVar70)); return 316
        case 2247: writeI32(f.param_1.plus(0x168), 1); return 2246
        case 2248: f.fVar70 = f32(f32(((((3.3) - (f.dVar42))) * (f.dVar38)))); return 2247
        case 2249: f.dVar38 = DAT_0012ce88; return 2248
        case 2250: if ((b((f.dVar42) <= (DAT_0012cdf8))) != 0) { return 2249 } else { return 2248 }
        case 2251: f.dVar38 = 0.5; return 2250
        case 2252: return 234
        case 2253: f.iVar19 = readI32(f.param_1.plus(0x168)); return 2252
        case 2254: if ((b(((b(((b(((b((f.dVar42) <= (3.3))) != 0) || ((b((4.3) <= (f.dVar42))) != 0))) != 0) || ((b((DAT_0012cca0) <= (f.dVar62))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (3.3))) != 0))) != 0) { return 2253 } else { return 2251 }
        case 2255: if ((b((f.fVar70) == (0.0))) != 0) { return 2254 } else { return 316 }
        case 2256: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.5, 1.0, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2255
        case 2257: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, f.fVar60, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 316
        case 2258: f.fVar57 = f32(4.3); return 231
        case 2259: f.fVar60 = f32(0.55); return 2258
        case 2260: if ((b(((b(((b((13.0) <= (f.fVar54))) != 0) || ((b((54.0) <= (f.fVar27))) != 0))) != 0) || ((b(((b((10.0) <= (f.fVar54))) != 0) && ((b((7.5) <= (f.fVar52))) != 0))) != 0))) != 0) { return 2256 } else { return 2259 }
        case 2261: return 217
        case 2262: f.fVar76 = f32(4.7); return 2261
        case 2263: f.fVar57 = f32(0.5); return 2262
        case 2264: if ((b(((b((0x48) < (f.iVar14))) != 0) && ((b(((b((f.fVar54) < (10.0))) != 0) || ((b((f.fVar52) < (7.5))) != 0))) != 0))) != 0) { return 2263 } else { return 2260 }
        case 2265: if ((b(((b((((f.fVar54) - (f.fVar69))) < (8.0))) != 0) && ((b((f.fVar27) < (72.0))) != 0))) != 0) { return 2264 } else { return 2260 }
        case 2266: if ((b(((b(((b((1.0) <= (f.fVar36))) != 0) || ((b((1.0) <= (f.fVar72))) != 0))) != 0) || ((b((readI32(f.param_1.plus(0x1f8))) < (0x3d))) != 0))) != 0) { return 2245 } else { return 2265 }
        case 2267: if ((b((f.fVar54) <= (12.0))) != 0) { return 2194 } else { return 2266 }
        case 2268: if ((b(((b((4.5) <= (f.fVar69))) != 0) || ((b((f.dVar62) <= (3.8))) != 0))) != 0) { return 2190 } else { return 2267 }
        case 2269: f.fVar70 = f32(readF32(f.pjVar1)); return 316
        case 2270: if ((b((f.iVar19) == (1))) != 0) { return 2269 } else { return 316 }
        case 2271: f.iVar19 = readI32(f.param_1.plus(0x168)); return 234
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep71(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2272: return 235
        case 2273: f.dVar38 = 3.3; return 2272
        case 2274: if ((b(((b(((b((3.3) < (f.dVar42))) != 0) && ((b((f.dVar42) < (4.6))) != 0))) != 0) && ((b((DAT_0012cde0) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0) { return 2273 } else { return 233 }
        case 2275: if ((b((f.fVar70) == (0.0))) != 0) { return 2274 } else { return 316 }
        case 2276: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2275
        case 2277: f.fVar70 = f32(f32(f.dVar38)); return 316
        case 2278: writeF32(f.param_1.plus(0x16c), f32(f32(f.dVar38))); return 2277
        case 2279: f.dVar38 = ((((f.dVar38) - (f.dVar42))) * (0.6)); return 236
        case 2280: writeI32(f.param_1.plus(0x168), 1); return 2279
        case 2281: f.dVar38 = 2.3; return 235
        case 2282: return 233
        case 2283: if ((b(((b(((b((f.dVar42) <= (2.3))) != 0) || ((b((DAT_0012cdf8) <= (f.dVar42))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (2.3))) != 0))) != 0) { return 2282 } else { return 2281 }
        case 2284: if ((b((f.fVar70) == (0.0))) != 0) { return 2283 } else { return 316 }
        case 2285: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.5, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2284
        case 2286: if ((b(((b((readF32(f.param_1.plus(0x1a0))) <= (0.5))) != 0) || ((b(((b(((b((((f.fVar54) - (f.fVar69))) <= (8.0))) != 0) && ((b((f.fVar45) <= (DAT_0012cc40))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (2.3))) != 0))) != 0))) != 0) { return 2276 } else { return 2285 }
        case 2287: if ((b((10.0) < (f.fVar54))) != 0) { return 2286 } else { return 316 }
        case 2288: f.fVar70 = f32(0.0); return 2287
        case 2289: return 217
        case 2290: f.fVar57 = f32(0.5); return 2289
        case 2291: f.fVar76 = f32(4.7); return 232
        case 2292: if ((b(((b(((b((f.fVar36) < (1.0))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) && ((b(((b((((f.fVar54) - (f.fVar69))) < (6.0))) != 0) && ((b((0x3c) < (readI32(f.param_1.plus(0x1f8))))) != 0))) != 0))) != 0) { return 2291 } else { return 2288 }
        case 2293: return 201
        case 2294: f.dVar62 = ((3.5) - (f.fVar22)); return 2293
        case 2295: f.dVar38 = 0.6; return 2294
        case 2296: if ((b((((f.fVar22) + (-(3.5)))) < (0.5))) != 0) { return 2295 } else { return 316 }
        case 2297: f.fVar70 = f32(0.0); return 2296
        case 2298: f.fVar70 = f32(f32(((((DAT_0012cde0) - (f.dVar62))) * (0.5)))); return 316
        case 2299: f.fVar70 = f32(((((((6.0) - (f.fVar22))) - (f.fVar69))) * (0.5))); return 316
        case 2300: if ((b((0.5) <= (((f.fVar22) + (DAT_0012ce50))))) != 0) { return 2298 } else { return 2299 }
        case 2301: return 196
        case 2302: f.dVar62 = ((((4.5) - (f.dVar83))) * (0.5)); return 2301
        case 2303: if ((b((f.fVar82) < (1.0))) != 0) { return 2302 } else { return 2300 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep72(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2304: f.fVar70 = f32(f32(((DAT_0012ce00) - (f.fVar22)))); return 316
        case 2305: if ((b((((f.fVar22) + (DAT_0012d030))) < (0.5))) != 0) { return 2304 } else { return 316 }
        case 2306: f.fVar70 = f32(0.0); return 2305
        case 2307: f.fVar70 = f32(((f.fVar67) * (0.5))); return 316
        case 2308: if ((b((3.0) <= (f.fVar22))) != 0) { return 2307 } else { return 316 }
        case 2309: f.fVar70 = f32(0.0); return 2308
        case 2310: f.fVar70 = f32(((((3.0) - (f.fVar69))) * (0.5))); return 316
        case 2311: if ((b((((f.fVar69) + (-(3.0)))) < (0.5))) != 0) { return 2310 } else { return 316 }
        case 2312: f.fVar70 = f32(0.0); return 2311
        case 2313: f.fVar70 = f32(((((((6.0) - (f.fVar69))) - (f.fVar22))) * (0.5))); return 316
        case 2314: if ((b((0.5) <= (((f.fVar22) + (-(3.0)))))) != 0) { return 2312 } else { return 2313 }
        case 2315: if ((b((f.fVar67) <= (0.0))) != 0) { return 2309 } else { return 2314 }
        case 2316: f.fVar67 = f32(((((6.0) - (f.fVar69))) - (f.fVar67))); return 2315
        case 2317: if ((b((f.fVar82) <= (1.0))) != 0) { return 2306 } else { return 2316 }
        case 2318: if ((b((0.5) <= (abs(((f.fVar67) - (f.fVar69)))))) != 0) { return 2303 } else { return 2317 }
        case 2319: if ((b((2.5) <= (f.fVar69))) != 0) { return 2297 } else { return 2318 }
        case 2320: return 230
        case 2321: f.fVar69 = f32(((f.fVar69) + (f.fVar70))); return 2320
        case 2322: f.fVar70 = f32(readF32(f.pjVar1)); return 2321
        case 2323: if ((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) { return 2322 } else { return 316 }
        case 2324: f.fVar70 = f32(f.fVar54); return 2323
        case 2325: return 316
        case 2326: f.fVar70 = f32(f32(f.dVar38)); return 2325
        case 2327: writeF32(f.param_1.plus(0x16c), f32(f32(f.dVar38))); return 2326
        case 2328: writeI32(f.param_1.plus(0x168), 1); return 238
        case 2329: f.dVar38 = ((((3.3) - (f.dVar42))) * (f.dVar38)); return 2328
        case 2330: f.dVar38 = DAT_0012ce88; return 2329
        case 2331: if ((b((f.dVar42) <= (DAT_0012cdf8))) != 0) { return 2330 } else { return 2329 }
        case 2332: f.dVar38 = 0.5; return 2331
        case 2333: if ((b(((b((f.fVar54) == (0.0))) != 0) && ((b(((b(((b((3.5) < (f.fVar78))) != 0) && ((b((f.dVar42) < (4.6))) != 0))) != 0) && ((b((3.3) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 2332 } else { return 2324 }
        case 2334: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.2, 1.1, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2333
        case 2335: return 238
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep73(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2336: f.dVar38 = ((((2.3) - (f.dVar42))) * (f.dVar38)); return 2335
        case 2337: f.dVar38 = DAT_0012ce88; return 2336
        case 2338: if ((b((f.dVar42) <= (f.dVar53))) != 0) { return 2337 } else { return 2336 }
        case 2339: f.dVar38 = 0.6; return 2338
        case 2340: writeI32(f.param_1.plus(0x168), 1); return 2339
        case 2341: if ((b(((b(((b((f.fVar78) < (4.0))) != 0) && ((b((f.fVar54) == (0.0))) != 0))) != 0) && ((b(((b((2.5) < (f.fVar78))) != 0) && ((b((2.3) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 2340 } else { return 2324 }
        case 2342: f.dVar53 = DAT_0012ce10; return 2341
        case 2343: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.3, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2342
        case 2344: return 237
        case 2345: if ((b(((b((f.fVar52) <= (8.0))) != 0) || ((b(((b((0x29) < (f.iVar14))) != 0) && ((b(((b((0x35) < (f.iVar14))) != 0) || ((b((f.fVar52) <= (9.0))) != 0))) != 0))) != 0))) != 0) { return 2344 } else { return 2343 }
        case 2346: if ((b((readF32(f.param_1.plus(0x1a0))) <= (DAT_0012ccb0))) != 0) { return 237 } else { return 2345 }
        case 2347: return 243
        case 2348: f.fVar57 = f32(4.2); return 2347
        case 2349: f.fVar60 = f32(0.55); return 2348
        case 2350: if ((b(((b(((b((f.fVar36) < (1.0))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (7.0))) != 0))) != 0) && ((b(((b((f.fVar72) < (1.0))) != 0) && ((b((0x48) < (f.iVar14))) != 0))) != 0))) != 0) { return 2349 } else { return 2346 }
        case 2351: return 316
        case 2352: f.fVar70 = f32(((((((6.0) - (f.fVar69))) - (f.fVar67))) * (0.5))); return 2351
        case 2353: if ((b((f.param_14) < (0x360))) != 0) { return 2352 } else { return 2350 }
        case 2354: f.fVar70 = f32(f32(((f.dVar53) * (f.dVar38)))); return 316
        case 2355: writeF32(f.param_1.plus(0x16c), f32(f32(((f.dVar53) * (f.dVar38))))); return 2354
        case 2356: f.dVar53 = ((3.3) - (f.dVar42)); return 242
        case 2357: f.dVar38 = ARR_0012d080[Int(b((f.dVar38) < (f.dVar42)))]; return 2356
        case 2358: writeI32(f.param_1.plus(0x168), 1); return 2357
        case 2359: f.dVar38 = DAT_0012cdf8; return 2358
        case 2360: return 216
        case 2361: return 316
        case 2362: if ((b((3.0) < (f.fVar69))) != 0) { return 2361 } else { return 2360 }
        case 2363: f.fVar69 = f32(((f.fVar69) + (f.fVar70))); return 239
        case 2364: f.fVar70 = f32(readF32(f.pjVar1)); return 2363
        case 2365: if ((b(((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) && ((b((f.fVar54) == (0.0))) != 0))) != 0) { return 2364 } else { return 2360 }
        case 2366: if ((b(((b(((b((f.fVar54) != (0.0))) != 0) || ((b((4.6) <= (f.dVar42))) != 0))) != 0) || ((b(((b((f.dVar42) <= (DAT_0012cde0))) != 0) || ((b(((b((f.fVar28) <= (DAT_0012cc40))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (3.3))) != 0))) != 0))) != 0))) != 0) { return 2365 } else { return 240 }
        case 2367: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2366
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep74(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2368: f.dVar53 = ((2.5) - (f.dVar42)); return 242
        case 2369: writeI32(f.param_1.plus(0x168), 1); return 2368
        case 2370: f.dVar38 = ARR_0012d080[Int(b((2.8) < (f.dVar42)))]; return 2369
        case 2371: return 216
        case 2372: return 215
        case 2373: f.fVar69 = f32(((f.fVar69) + (f.fVar70))); return 2372
        case 2374: f.fVar70 = f32(readF32(f.pjVar1)); return 2373
        case 2375: if ((b(((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) && ((b((f.fVar54) == (0.0))) != 0))) != 0) { return 2374 } else { return 2371 }
        case 2376: if ((b(((b(((b(((b((f.fVar54) != (0.0))) != 0) || ((b((f.fVar78) <= (2.5))) != 0))) != 0) || ((b((DAT_0012cdf8) <= (f.dVar42))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (2.5))) != 0))) != 0) { return 2375 } else { return 241 }
        case 2377: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.5, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2376
        case 2378: if ((b((readF32(f.param_1.plus(0x1a0))) <= (0.5))) != 0) { return 2367 } else { return 2377 }
        case 2379: if ((b(((b(((b(((b((f.fVar79) <= (9.0))) != 0) || ((b((((f.fVar54) - (f.fVar69))) <= (6.0))) != 0))) != 0) || ((b((0x3b) < (f.iVar14))) != 0))) != 0) || ((b((f.fVar52) <= (9.0))) != 0))) != 0) { return 2353 } else { return 2378 }
        case 2380: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, f.fVar60, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 316
        case 2381: f.fVar57 = f32(2.8); return 243
        case 2382: f.fVar60 = f32(1.3); return 2381
        case 2383: if ((b(((b(((b((f.fVar57) <= (2.5))) != 0) || ((b((f.dVar33) <= (DAT_0012ce68))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1a0))) <= (0.6))) != 0))) != 0) { return 2379 } else { return 2382 }
        case 2384: return 293
        case 2385: f.fVar57 = f32(1.3); return 2384
        case 2386: f.fVar76 = f32(3.0); return 2385
        case 2387: f.fVar76 = f32(3.3); return 2385
        case 2388: if ((b(((b((f.iVar14) < (0x31))) != 0) || ((b((f.fVar70) <= (1.0))) != 0))) != 0) { return 2386 } else { return 2387 }
        case 2389: if ((b(((b((DAT_0012cfe0) < (f.dVar48))) != 0) && ((b((f.dVar49) < (DAT_0012d060))) != 0))) != 0) { return 2388 } else { return 2383 }
        case 2390: if ((b((f.fVar54) <= (12.0))) != 0) { return 2319 } else { return 2389 }
        case 2391: if ((b(uLt(((f.param_14) &- (0x241)), 0x11f))) != 0) { return 2292 } else { return 2390 }
        case 2392: if ((b((3.0) <= (f.fVar69))) != 0) { return 2268 } else { return 2391 }
        case 2393: f.fVar36 = f32(abs(((f.fVar67) - (f.fVar71)))); return 2392
        case 2394: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar76, f.fVar57, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 316
        case 2395: f.fVar57 = f32(0.8); return 293
        case 2396: f.fVar76 = f32(4.2); return 2395
        case 2397: if ((b(((b(((b((0.5) <= (f.fVar74))) != 0) || ((b((0.5) <= (f.fVar46))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar76 = f32(f.fVar78); return f32(f.fVar78) })(); return b((0.5) <= (f.fVar47)) })()) != 0))) != 0) { return 2396 } else { return 2395 }
        case 2398: return 232
        case 2399: f.fVar76 = f32(4.8); return 2398
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep75(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2400: if ((b(((b(((b((f.fVar45) < (DAT_0012cc40))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (6.0))) != 0))) != 0) && ((b(((b((f.fVar72) < (1.0))) != 0) && ((b((0x48) < (f.iVar14))) != 0))) != 0))) != 0) { return 2399 } else { return 2397 }
        case 2401: f.fVar76 = f32(4.7); return 293
        case 2402: f.fVar57 = f32(0.5); return 2401
        case 2403: f.fVar76 = f32(3.7); return 293
        case 2404: f.fVar57 = f32(0.65); return 2403
        case 2405: if ((b(((b((f.fVar26) <= (9.0))) != 0) || ((b((f.fVar52) <= (6.0))) != 0))) != 0) { return 2402 } else { return 2404 }
        case 2406: return 316
        case 2407: f.fVar70 = f32(f.fVar54); return 2406
        case 2408: if ((b(!((f.bVar13) != 0))) != 0) { return 2407 } else { return 2406 }
        case 2409: f.bVar13 = b((b((f.fVar54) == (0.0))) != 0); return 2408
        case 2410: if ((b(((b(((b(!((f.bVar10) != 0))) != 0) && ((b((f.bVar12) == (f.bVar8))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar13 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar54)).isNaN)) != 0)) })()) != 0))) != 0) { return 2409 } else { return 2408 }
        case 2411: f.bVar13 = b((0) != 0); return 2410
        case 2412: f.bVar12 = b((b((f.fVar57) < (f.fVar22))) != 0); return 290
        case 2413: f.bVar10 = b((b((f.fVar57) == (f.fVar22))) != 0); return 2412
        case 2414: f.bVar8 = b((b(((b(((f.fVar57)).isNaN)) != 0) || ((b(((f.fVar22)).isNaN)) != 0))) != 0); return 2413
        case 2415: f.fVar57 = f32(((f.fVar70) + (f.param_4))); return 2414
        case 2416: f.fVar22 = f32(3.0); return 289
        case 2417: f.fVar70 = f32(readF32(f.pjVar1)); return 2416
        case 2418: return 316
        case 2419: if ((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) { return 2418 } else { return 2417 }
        case 2420: f.fVar70 = f32(f.fVar54); return 2419
        case 2421: return 283
        case 2422: writeI32(f.param_1.plus(0x168), 1); return 2421
        case 2423: f.dVar39 = 3.3; return 2422
        case 2424: if ((b(((b(((b(((b((f.fVar54) == (0.0))) != 0) && ((b((f.dVar42) < (4.3))) != 0))) != 0) && ((b((DAT_0012cde0) < (f.dVar42))) != 0))) != 0) && ((b((3.0) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0) { return 2423 } else { return 2420 }
        case 2425: f.dVar38 = DAT_0012cdf8; return 2424
        case 2426: f.dVar53 = DAT_0012ce88; return 2425
        case 2427: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2426
        case 2428: if ((b(((b(((b((1.5) <= (f.fVar82))) != 0) || ((b((DAT_0012cc80) <= (f.fVar72))) != 0))) != 0) || ((b(((b((f.iVar14) < (0x37))) != 0) || ((b((8.5) <= (f.fVar52))) != 0))) != 0))) != 0) { return 2427 } else { return 2405 }
        case 2429: if ((f.bVar10) != 0) { return 2400 } else { return 2428 }
        case 2430: return 316
        case 2431: return 216
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep76(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2432: if ((b((((f.fVar70) + (f.param_4))) <= (f.fVar22))) != 0) { return 2431 } else { return 2430 }
        case 2433: f.fVar22 = f32(3.0); return 268
        case 2434: f.fVar70 = f32(readF32(f.pjVar1)); return 2433
        case 2435: return 216
        case 2436: if ((b(((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) || ((b((f.fVar54) != (0.0))) != 0))) != 0) { return 2435 } else { return 2434 }
        case 2437: return 227
        case 2438: f.dVar38 = ((3.3) - (f.dVar42)); return 2437
        case 2439: if ((b((f.dVar42) <= (f.dVar53))) != 0) { return 2438 } else { return 2437 }
        case 2440: writeI32(f.param_1.plus(0x168), 1); return 2439
        case 2441: f.dVar38 = ((((3.3) - (f.dVar42))) * (DAT_0012ccb0)); return 2440
        case 2442: if ((b(((b(((b((DAT_0012cde0) < (f.dVar42))) != 0) && ((b((f.dVar42) < (DAT_0012cca0))) != 0))) != 0) && ((b(((b((f.fVar54) == (0.0))) != 0) && ((b(((b((f.dVar75) < (f.fVar28))) != 0) && ((b((DAT_0012cde0) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0))) != 0) { return 2441 } else { return 2436 }
        case 2443: f.dVar53 = DAT_0012cdf8; return 2442
        case 2444: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2443
        case 2445: return 316
        case 2446: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, f.fVar60, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2445
        case 2447: f.fVar57 = f32(f.fVar78); return 2446
        case 2448: f.fVar60 = f32(0.9); return 2447
        case 2449: return 316
        case 2450: f.fVar70 = f32(0.0); return 2449
        case 2451: writeF32(f.pjVar1, f32(0.0)); return 2450
        case 2452: if ((b(((b(((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) || ((b((((readF32(f.pjVar1)) + (f.param_4))) <= (DAT_0012cde0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(readF32(f.pjVar1)); return f32(readF32(f.pjVar1)) })(); return b((readF32(f.param_1.plus(0x274))) <= (3.0)) })()) != 0))) != 0) { return 2451 } else { return 2449 }
        case 2453: writeF32(f.param_1.plus(0x16c), f32(f.fVar70)); return 2449
        case 2454: f.fVar70 = f32(f32(((ARR_0012d080[Int(b((f.dVar34) < (f.dVar42)))]) * (((3.0) - (f.fVar78)))))); return 2453
        case 2455: writeI32(f.param_1.plus(0x168), 1); return 2454
        case 2456: if ((b(((b(((b((4.5) <= (f.fVar78))) != 0) || ((b(((b((f.dVar42) <= (DAT_0012cde0))) != 0) || ((b((f.dVar39) <= (1.2))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (3.0))) != 0))) != 0) { return 2452 } else { return 2455 }
        case 2457: if ((b(((b((3.9) <= (f.dVar42))) != 0) || ((b((7.0) <= (f.fVar79))) != 0))) != 0) { return 2456 } else { return 2448 }
        case 2458: f.fVar60 = f32(1.5); return 2446
        case 2459: f.fVar57 = f32(3.5); return 2458
        case 2460: f.fVar57 = f32(4.2); return 2458
        case 2461: if ((b(((b(((b((f.dVar42) <= (3.9))) != 0) || ((b((1.0) <= (f.fVar60))) != 0))) != 0) || ((b(((b((5.0) <= (f.fVar23))) != 0) || ((b((f.fVar61) <= (6.5))) != 0))) != 0))) != 0) { return 2459 } else { return 2460 }
        case 2462: if ((b((DAT_0012cca8) <= (f.fVar57))) != 0) { return 2457 } else { return 2461 }
        case 2463: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar78, 0.9, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2445
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep77(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2464: if ((b(((b((f.param_14) < (0x6c1))) != 0) || ((b(((b(((b((f.fVar78) <= (3.5))) != 0) || ((b((DAT_0012ce48) <= (f.dVar42))) != 0))) != 0) || ((b((1.0) <= (f.fVar60))) != 0))) != 0))) != 0) { return 2462 } else { return 2463 }
        case 2465: if ((b(((b((0x1f) < (f.iVar14))) != 0) || ((b((f.fVar72) <= (DAT_0012cc40))) != 0))) != 0) { return 2464 } else { return 2444 }
        case 2466: return 227
        case 2467: f.dVar38 = ((((2.5) - (f.dVar42))) * (f.dVar53)); return 2466
        case 2468: f.dVar53 = f.dVar38; return 2467
        case 2469: if ((b((f.dVar42) <= (2.8))) != 0) { return 2468 } else { return 2467 }
        case 2470: f.dVar53 = 0.5; return 2469
        case 2471: writeI32(f.param_1.plus(0x168), 1); return 2470
        case 2472: return 214
        case 2473: f.fVar70 = f32(readF32(f.pjVar1)); return 2472
        case 2474: return 216
        case 2475: if ((b(((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) || ((b((f.fVar54) != (0.0))) != 0))) != 0) { return 2474 } else { return 2473 }
        case 2476: if ((b(((b(((b(((b((f.dVar42) <= (DAT_0012ce18))) != 0) || ((b((3.5) <= (f.fVar78))) != 0))) != 0) || ((b((f.fVar54) != (0.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (2.3))) != 0))) != 0) { return 2475 } else { return 2471 }
        case 2477: f.dVar38 = DAT_0012ce88; return 2476
        case 2478: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2477
        case 2479: f.fVar57 = f32(2.5); return 2478
        case 2480: if ((b(((f.bVar12) != 0) || ((b((f.bVar8) != (f.bVar10))) != 0))) != 0) { return 2479 } else { return 2478 }
        case 2481: f.bVar10 = b((0) != 0); return 2480
        case 2482: f.bVar12 = b((b((f.fVar78) == (3.5))) != 0); return 2481
        case 2483: f.bVar8 = b((b((f.fVar78) < (3.5))) != 0); return 2482
        case 2484: if ((b(!((b(((f.fVar78)).isNaN)) != 0))) != 0) { return 2483 } else { return 2480 }
        case 2485: f.bVar10 = b((1) != 0); return 2484
        case 2486: f.bVar12 = b((0) != 0); return 2485
        case 2487: f.bVar8 = b((0) != 0); return 2486
        case 2488: if ((b((0x30) < (f.iVar14))) != 0) { return 2487 } else { return 2480 }
        case 2489: f.bVar10 = b((0) != 0); return 2488
        case 2490: f.bVar12 = b((1) != 0); return 2489
        case 2491: f.bVar8 = b((0) != 0); return 2490
        case 2492: f.fVar57 = f32(3.5); return 2491
        case 2493: if ((b(((b(((b((f.iVar14) < (0x48))) != 0) && ((b((0.5) < (readF32(f.param_1.plus(0x1a0))))) != 0))) != 0) && ((b((0.6) < (f.fVar72))) != 0))) != 0) { return 2492 } else { return 2465 }
        case 2494: return 217
        case 2495: f.fVar76 = f32(4.2); return 2494
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep78(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2496: f.fVar57 = f32(0.65); return 2495
        case 2497: if ((b(((b(((b(((b((3.3) < (f.dVar81))) != 0) && ((b((3.3) < (f.dVar59))) != 0))) != 0) && ((b((DAT_0012ce00) < (f.dVar42))) != 0))) != 0) && ((b(((b((3.3) < (f.dVar31))) != 0) && ((b((0x36) < (f.iVar14))) != 0))) != 0))) != 0) { return 2496 } else { return 2493 }
        case 2498: return 270
        case 2499: f.fVar57 = f32(4.7); return 2498
        case 2500: f.fVar60 = f32(0.5); return 2499
        case 2501: return 266
        case 2502: if ((b(((b((f.fVar78) < (4.5))) != 0) && ((b((f.dVar49) < (DAT_0012cfc0))) != 0))) != 0) { return 2501 } else { return 2500 }
        case 2503: return 267
        case 2504: f.fVar60 = f32(0.5); return 2503
        case 2505: if ((b(((b((9.0) < (f.fVar54))) != 0) && ((b((6.5) < (f.fVar52))) != 0))) != 0) { return 2504 } else { return 2500 }
        case 2506: if ((b((f.fVar78) < (4.5))) != 0) { return 266 } else { return 2500 }
        case 2507: if ((b((f.dVar48) <= (0.3))) != 0) { return 2502 } else { return 2506 }
        case 2508: f.fVar57 = f32(4.2); return 2498
        case 2509: f.fVar60 = f32(0.55); return 267
        case 2510: if ((b((f.iVar14) < (0x6d))) != 0) { return 2507 } else { return 2509 }
        case 2511: if ((b(((b(((b((f.fVar82) < (1.0))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) && ((b(((b((0x48) < (f.iVar14))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (5.8))) != 0))) != 0))) != 0) { return 2510 } else { return 2497 }
        case 2512: return 210
        case 2513: f.fVar60 = f32(1.0); return 2512
        case 2514: f.fVar57 = f32(3.0); return 265
        case 2515: f.fVar57 = f32(3.5); return 265
        case 2516: if ((b(((b(((b(((b((11.5) <= (f.fVar54))) != 0) || ((b((f.iVar14) < (0x37))) != 0))) != 0) || ((b((7.5) <= (f.fVar52))) != 0))) != 0) || ((b((1.2) <= (f.dVar39))) != 0))) != 0) { return 2514 } else { return 2515 }
        case 2517: if ((b(!((f.bVar10) != 0))) != 0) { return 2516 } else { return 2511 }
        case 2518: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, f.fVar60, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2430
        case 2519: f.fVar57 = f32(3.0); return 273
        case 2520: f.fVar60 = f32(1.3); return 2519
        case 2521: return 273
        case 2522: f.fVar57 = f32(2.5); return 2521
        case 2523: f.fVar60 = f32(1.3); return 2522
        case 2524: if ((b(((b((0.3) <= (f.dVar48))) != 0) || ((b(((b((7.8) <= (f.dVar33))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0))) != 0) { return 2523 } else { return 2520 }
        case 2525: if ((b(((b((0.3) <= (f.dVar48))) != 0) || ((b((f.dVar49) <= (-(0.3)))) != 0))) != 0) { return 2524 } else { return 2520 }
        case 2526: return 234
        case 2527: f.iVar19 = readI32(f.param_1.plus(0x168)); return 2526
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep79(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2528: return 286
        case 2529: if ((b(((b(((b((f.dVar42) < (4.3))) != 0) && ((b((DAT_0012cde0) < (f.dVar42))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar53 = DAT_0012cdf8; return DAT_0012cdf8 })(); _ = ({ () -> Double in f.dVar38 = DAT_0012cde0; return DAT_0012cde0 })(); return b((DAT_0012cde0) < (readF32(f.param_1.plus(0x274)))) })()) != 0))) != 0) { return 2528 } else { return 272 }
        case 2530: return 316
        case 2531: if ((b((f.fVar70) != (0.0))) != 0) { return 2530 } else { return 2529 }
        case 2532: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2531
        case 2533: f.fVar57 = f32(3.0); return 271
        case 2534: if ((b(((b(((b((f.iVar14) < (0x30))) != 0) && ((b((f.fVar52) < (8.5))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1a0))) < (0.5))) != 0))) != 0) { return 2533 } else { return 2525 }
        case 2535: return 316
        case 2536: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, f.fVar60, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2535
        case 2537: f.fVar57 = f32(3.0); return 270
        case 2538: f.fVar60 = f32(1.2); return 2537
        case 2539: f.fVar57 = f32(2.5); return 270
        case 2540: f.fVar60 = f32(1.2); return 2539
        case 2541: if ((b((f.fVar52) <= (8.5))) != 0) { return 2538 } else { return 2540 }
        case 2542: return 269
        case 2543: if ((b((0x30) < (f.iVar14))) != 0) { return 2542 } else { return 2541 }
        case 2544: return 275
        case 2545: if ((b(((b((f.fVar52) < (7.5))) != 0) && ((b((f.fVar79) < (7.5))) != 0))) != 0) { return 2544 } else { return 2541 }
        case 2546: return 274
        case 2547: f.fVar60 = f32(0.9); return 2546
        case 2548: if ((b((-(0.35)) < (f.dVar49))) != 0) { return 2547 } else { return 269 }
        case 2549: if ((b((f.iVar14) < (0x37))) != 0) { return 2543 } else { return 2548 }
        case 2550: return 270
        case 2551: f.fVar57 = f32(4.5); return 2550
        case 2552: f.fVar60 = f32(0.55); return 2551
        case 2553: if ((b(((b((f.fVar82) < (DAT_0012cc40))) != 0) && ((b(((b((f.fVar72) < (DAT_0012cc40))) != 0) && ((b((0x42) < (f.iVar14))) != 0))) != 0))) != 0) { return 2552 } else { return 2549 }
        case 2554: if ((b(((b((f.fVar82) <= (1.0))) != 0) && ((b((f.fVar72) <= (1.0))) != 0))) != 0) { return 2553 } else { return 2534 }
        case 2555: return 293
        case 2556: f.fVar76 = f32(3.2); return 2555
        case 2557: f.fVar57 = f32(1.1); return 2556
        case 2558: f.fVar76 = f32(3.9); return 2555
        case 2559: f.fVar57 = f32(0.55); return 2558
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep80(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2560: if ((b(((b(((b((1.0) <= (f.fVar82))) != 0) || ((b((DAT_0012cc40) <= (f.fVar72))) != 0))) != 0) || ((b((7.5) <= (f.fVar52))) != 0))) != 0) { return 2557 } else { return 2559 }
        case 2561: if ((b((f.fVar69) <= (2.0))) != 0) { return 2560 } else { return 2554 }
        case 2562: f.fVar70 = f32(f.fVar54); return 2430
        case 2563: writeI64(f.param_1.plus(0x168), Int64((0))); return 2562
        case 2564: if ((b(((b(((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) || ((b((f.fVar54) != (0.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(readF32(f.pjVar1)); return f32(readF32(f.pjVar1)) })(); return b((((readF32(f.pjVar1)) + (f.param_4))) <= (3.0)) })()) != 0))) != 0) { return 2563 } else { return 2430 }
        case 2565: return 288
        case 2566: f.dVar38 = ((f.dVar38) * (f.dVar53)); return 2565
        case 2567: writeI32(f.param_1.plus(0x168), 1); return 2566
        case 2568: f.dVar38 = ((DAT_0012cde0) - (f.dVar42)); return 2567
        case 2569: f.dVar53 = ARR_0012d080[Int(b((DAT_0012cdf8) < (f.dVar42)))]; return 2568
        case 2570: if ((b(((b(((b(((b((f.fVar54) == (0.0))) != 0) && ((b((f.dVar42) < (4.3))) != 0))) != 0) && ((b((DAT_0012cde0) < (f.dVar42))) != 0))) != 0) && ((b(((b((f.dVar75) < (f.fVar28))) != 0) && ((b((DAT_0012cde0) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 2569 } else { return 2564 }
        case 2571: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.2, 1.4, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2570
        case 2572: return 287
        case 2573: f.dVar38 = ((2.5) - (f.dVar42)); return 2572
        case 2574: writeI32(f.param_1.plus(0x168), 1); return 2573
        case 2575: f.dVar53 = ARR_0012d080[Int(b((2.8) < (f.dVar42)))]; return 2574
        case 2576: return 216
        case 2577: return 226
        case 2578: if ((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) { return 2577 } else { return 2576 }
        case 2579: if ((b(((b(((b((DAT_0012cdf8) <= (f.dVar42))) != 0) || ((b((f.fVar54) != (0.0))) != 0))) != 0) || ((b(((b((f.dVar42) <= (DAT_0012ce18))) != 0) || ((b(((b((0x3b) < (f.iVar14))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (2.3))) != 0))) != 0))) != 0))) != 0) { return 2578 } else { return 2575 }
        case 2580: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.5, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2579
        case 2581: if ((b(((b(((b((10.0) < (f.fVar52))) != 0) || ((b((0.5) < (readF32(f.param_1.plus(0x1a0))))) != 0))) != 0) && ((b((f.dVar42) < (2.8))) != 0))) != 0) { return 2580 } else { return 2571 }
        case 2582: return 276
        case 2583: if ((b((0x36) < (f.iVar14))) != 0) { return 2582 } else { return 2581 }
        case 2584: return 273
        case 2585: f.fVar57 = f32(3.5); return 2584
        case 2586: f.fVar60 = f32(1.3); return 2585
        case 2587: if ((b(((b(((b(((b((f.fVar54) < (11.0))) != 0) || ((b((f.fVar60) < (1.5))) != 0))) != 0) && ((b(((b((f.fVar52) < (7.5))) != 0) || ((b((((f.fVar64) - (f.fVar29))) < (DAT_0012cc78))) != 0))) != 0))) != 0) && ((b(((b((f.fVar57) < (2.0))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (9.0))) != 0))) != 0))) != 0) { return 2586 } else { return 2581 }
        case 2588: return 273
        case 2589: f.fVar57 = f32(3.9); return 2588
        case 2590: f.fVar60 = f32(0.6); return 2589
        case 2591: if ((b(((b((f.fVar60) < (1.0))) != 0) && ((b((f.dVar32) < (7.8))) != 0))) != 0) { return 2590 } else { return 276 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep81(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2592: if ((b(((b((0.25) <= (f.fVar45))) != 0) || ((b((f.iVar14) < (0x3d))) != 0))) != 0) { return 2583 } else { return 2591 }
        case 2593: return 217
        case 2594: f.fVar76 = f32(4.5); return 2593
        case 2595: f.fVar57 = f32(0.55); return 2594
        case 2596: if ((b(((b(((b((f.fVar82) < (DAT_0012cc40))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (6.0))) != 0))) != 0) && ((b(((b((f.fVar72) < (DAT_0012cc40))) != 0) && ((b((0x48) < (f.iVar14))) != 0))) != 0))) != 0) { return 2595 } else { return 2592 }
        case 2597: return 293
        case 2598: f.fVar76 = f32(3.5); return 2597
        case 2599: f.fVar57 = f32(1.1); return 2598
        case 2600: f.fVar76 = f32(3.0); return 2597
        case 2601: f.fVar57 = f32(1.1); return 2600
        case 2602: if ((b(((b((DAT_0012cde0) <= (f.dVar42))) != 0) || ((b(((b((f.fVar60) <= (1.5))) != 0) || ((b((f.fVar45) <= (DAT_0012cdf0))) != 0))) != 0))) != 0) { return 2599 } else { return 2601 }
        case 2603: f.fVar76 = f32(4.5); return 2597
        case 2604: f.fVar57 = f32(0.55); return 2603
        case 2605: return 270
        case 2606: f.fVar57 = f32(3.5); return 2605
        case 2607: f.fVar60 = f32(1.0); return 2606
        case 2608: return 270
        case 2609: f.fVar57 = f32(3.9); return 2608
        case 2610: f.fVar60 = f32(0.95); return 274
        case 2611: if ((b(((b(((b((f.dVar48) < (0.3))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (7.0))) != 0))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0) { return 2610 } else { return 275 }
        case 2612: if ((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0) { return 2611 } else { return 2604 }
        case 2613: if ((b(((b((0.5) <= (f.fVar45))) != 0) || ((b((1.0) <= (f.fVar72))) != 0))) != 0) { return 2602 } else { return 2612 }
        case 2614: if ((b((f.param_14) < (0x360))) != 0) { return 2613 } else { return 2596 }
        case 2615: if ((b((f.fVar69) <= (3.0))) != 0) { return 2561 } else { return 2614 }
        case 2616: if ((b((4.0) < (f.fVar69))) != 0) { return 2517 } else { return 2615 }
        case 2617: f.fVar70 = f32(f32(f.dVar38)); return 2430
        case 2618: writeF32(f.param_1.plus(0x16c), f32(f32(f.dVar38))); return 2617
        case 2619: f.dVar38 = ((f.dVar38) * (f.dVar53)); return 288
        case 2620: writeI32(f.param_1.plus(0x168), 1); return 287
        case 2621: f.dVar38 = ((f.dVar38) - (f.dVar42)); return 2620
        case 2622: f.dVar53 = ARR_0012d080[Int(b((f.dVar53) < (f.dVar42)))]; return 2621
        case 2623: return 272
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep82(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2624: if ((b(((b(((b((DAT_0012cdf8) <= (f.dVar42))) != 0) || ((b((f.dVar42) <= (DAT_0012ce18))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar53 = DAT_0012ce10; return DAT_0012ce10 })(); _ = ({ () -> Double in f.dVar38 = DAT_0012ce18; return DAT_0012ce18 })(); return b((readF32(f.param_1.plus(0x274))) <= (DAT_0012ce18)) })()) != 0))) != 0) { return 2623 } else { return 286 }
        case 2625: return 316
        case 2626: if ((b((f.fVar70) != (0.0))) != 0) { return 2625 } else { return 2624 }
        case 2627: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.5, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2626
        case 2628: return 271
        case 2629: f.fVar57 = f32(3.5); return 2628
        case 2630: if ((b(((f.bVar12) != 0) || ((b((f.bVar8) != (f.bVar10))) != 0))) != 0) { return 2629 } else { return 2628 }
        case 2631: f.fVar57 = f32(f.fVar78); return 2630
        case 2632: f.bVar10 = b((0) != 0); return 2631
        case 2633: f.bVar12 = b((b((f.fVar78) == (3.5))) != 0); return 2632
        case 2634: f.bVar8 = b((b((f.fVar78) < (3.5))) != 0); return 2633
        case 2635: if ((b(!((b(((f.fVar78)).isNaN)) != 0))) != 0) { return 2634 } else { return 2631 }
        case 2636: f.bVar10 = b((1) != 0); return 2635
        case 2637: f.bVar12 = b((0) != 0); return 2636
        case 2638: f.bVar8 = b((0) != 0); return 2637
        case 2639: if ((b((f.dVar42) < (3.9))) != 0) { return 2638 } else { return 2631 }
        case 2640: f.bVar10 = b((0) != 0); return 2639
        case 2641: f.bVar12 = b((1) != 0); return 2640
        case 2642: f.bVar8 = b((0) != 0); return 2641
        case 2643: if ((b(((b((0x30) < (f.iVar14))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar57 = f32(3.0); return f32(3.0) })(); return b((f.fVar72) < (DAT_0012cc40)) })()) != 0))) != 0) { return 2642 } else { return 2628 }
        case 2644: f.fVar57 = f32(3.0); return 2643
        case 2645: if ((b((readF32(f.param_1.plus(0x1a0))) <= (0.5))) != 0) { return 2644 } else { return 2627 }
        case 2646: return 270
        case 2647: f.fVar57 = f32(4.3); return 2646
        case 2648: f.fVar60 = f32(0.65); return 2647
        case 2649: f.fVar57 = f32(4.9); return 2646
        case 2650: f.fVar60 = f32(0.65); return 2649
        case 2651: if ((b(((b(((b((f.fVar55) <= (3.9))) != 0) || ((b((f.fVar41) <= (3.9))) != 0))) != 0) || ((b((f.fVar44) <= (3.9))) != 0))) != 0) { return 2648 } else { return 2650 }
        case 2652: if ((b(((b(((b(((b((f.fVar82) < (1.2))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (6.0))) != 0))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) && ((b((0x3c) < (f.iVar14))) != 0))) != 0) { return 2651 } else { return 2645 }
        case 2653: return 217
        case 2654: f.fVar76 = f32(f.fVar78); return 2653
        case 2655: f.fVar57 = f32(0.5); return 2654
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep83(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2656: if ((b(((b((0x6c0) < (f.param_14))) != 0) && ((b((0x3c) < (f.iVar14))) != 0))) != 0) { return 2655 } else { return 2652 }
        case 2657: return 277
        case 2658: if ((b(((b(((b(((b((f.dVar42) < (4.3))) != 0) && ((b((3.3) < (f.fVar44))) != 0))) != 0) && ((b((3.3) < (f.fVar41))) != 0))) != 0) && ((b(((b((3.3) < (f.fVar55))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar76 = f32(f.fVar78); return f32(f.fVar78) })(); return b((0) < (f.iVar21)) })()) != 0))) != 0))) != 0) { return 2657 } else { return 2656 }
        case 2659: return 293
        case 2660: f.fVar57 = f32(0.5); return 2659
        case 2661: f.fVar76 = f32(4.5); return 2660
        case 2662: if ((b(((b(((b((1.0) <= (f.fVar74))) != 0) || ((b((1.0) <= (f.fVar46))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar76 = f32(f.fVar78); return f32(f.fVar78) })(); return b((1.0) <= (f.fVar47)) })()) != 0))) != 0) { return 2661 } else { return 2660 }
        case 2663: if ((b(((b(((b(((b((0x30) < (f.iVar14))) != 0) && ((b((3.9) < (f.fVar44))) != 0))) != 0) && ((b((3.9) < (f.fVar41))) != 0))) != 0) && ((b(((b(((b((3.9) < (f.fVar55))) != 0) && ((b((3.9) < (f.fVar24))) != 0))) != 0) && ((b((f.fVar52) < (8.0))) != 0))) != 0))) != 0) { return 2662 } else { return 2658 }
        case 2664: return 316
        case 2665: f.fVar70 = f32(f32(f.dVar53)); return 2664
        case 2666: writeF32(f.param_1.plus(0x16c), f32(f32(f.dVar53))); return 2665
        case 2667: f.dVar53 = ((f.dVar39) * (f.dVar38)); return 285
        case 2668: f.dVar38 = f.dVar53; return 2667
        case 2669: if ((b(((f.bVar10) != 0) || ((b((f.bVar12) != (f.bVar8))) != 0))) != 0) { return 2668 } else { return 2667 }
        case 2670: f.dVar38 = 0.5; return 2669
        case 2671: f.bVar8 = b((0) != 0); return 284
        case 2672: f.bVar10 = b((b((f.dVar42) == (f.dVar38))) != 0); return 2671
        case 2673: f.bVar12 = b((b((f.dVar42) < (f.dVar38))) != 0); return 2672
        case 2674: if ((b(((b(!((b(((f.dVar42)).isNaN)) != 0))) != 0) && ((b(!((b(((f.dVar38)).isNaN)) != 0))) != 0))) != 0) { return 2673 } else { return 284 }
        case 2675: f.bVar8 = b((1) != 0); return 2674
        case 2676: f.bVar10 = b((0) != 0); return 2675
        case 2677: f.bVar12 = b((0) != 0); return 2676
        case 2678: f.dVar39 = ((f.dVar39) - (f.dVar42)); return 2677
        case 2679: writeI32(f.param_1.plus(0x168), 1); return 283
        case 2680: f.dVar53 = DAT_0012ce88; return 2679
        case 2681: f.dVar38 = DAT_0012cdf8; return 282
        case 2682: f.dVar39 = 3.3; return 2681
        case 2683: return 316
        case 2684: return 278
        case 2685: if ((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) { return 2684 } else { return 2683 }
        case 2686: f.fVar70 = f32(f.fVar54); return 2685
        case 2687: if ((b(((b(((b((f.fVar54) != (0.0))) != 0) || ((b((4.3) <= (f.dVar42))) != 0))) != 0) || ((b(((b((f.dVar42) <= (DAT_0012cde0))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (DAT_0012cde0))) != 0))) != 0))) != 0) { return 280 } else { return 281 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep84(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2688: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.5, 1.1, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2687
        case 2689: return 231
        case 2690: f.fVar57 = f32(4.5); return 2689
        case 2691: f.fVar60 = f32(1.2); return 2690
        case 2692: if ((b((0x2f) < (f.iVar14))) != 0) { return 2691 } else { return 2688 }
        case 2693: return 290
        case 2694: f.bVar12 = b((b((f.dVar53) < (f.dVar38))) != 0); return 2693
        case 2695: f.bVar10 = b((b((f.dVar53) == (f.dVar38))) != 0); return 2694
        case 2696: f.bVar8 = b((b(((b(((f.dVar53)).isNaN)) != 0) || ((b(((f.dVar38)).isNaN)) != 0))) != 0); return 2695
        case 2697: f.dVar53 = ((f.fVar70) + (f.param_4)); return 2696
        case 2698: f.dVar38 = 2.8; return 279
        case 2699: f.fVar70 = f32(readF32(f.pjVar1)); return 2698
        case 2700: return 316
        case 2701: if ((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) { return 2700 } else { return 278 }
        case 2702: f.fVar70 = f32(f.fVar54); return 2701
        case 2703: return 240
        case 2704: if ((b(((b(((b((f.fVar54) == (0.0))) != 0) && ((b((f.dVar42) < (4.3))) != 0))) != 0) && ((b(((b((DAT_0012cde0) < (f.dVar42))) != 0) && ((b((DAT_0012cde0) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 2703 } else { return 2702 }
        case 2705: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2704
        case 2706: if ((b((f.iVar14) < (0x24))) != 0) { return 2705 } else { return 2692 }
        case 2707: return 217
        case 2708: f.fVar57 = f32(0.5); return 2707
        case 2709: f.fVar76 = f32(4.7); return 277
        case 2710: if ((b(((b(((b(((b((f.fVar82) < (DAT_0012cc40))) != 0) && ((b((f.fVar72) < (0.6))) != 0))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (6.0))) != 0))) != 0) && ((b((0x30) < (readI32(f.param_1.plus(0x1f8))))) != 0))) != 0) { return 2709 } else { return 2706 }
        case 2711: if ((b(!((f.bVar10) != 0))) != 0) { return 2710 } else { return 2663 }
        case 2712: if ((b((f.fVar69) <= (4.5))) != 0) { return 2616 } else { return 2711 }
        case 2713: if ((b((f.dVar62) <= (DAT_0012cf18))) != 0) { return 2712 } else { return 2429 }
        case 2714: return 316
        case 2715: return 264
        case 2716: f.dVar62 = ((5.5) - (f.dVar62)); return 2715
        case 2717: if ((b((((f.dVar62) + (-(5.5)))) < (0.6))) != 0) { return 2716 } else { return 2714 }
        case 2718: return 202
        case 2719: f.dVar62 = ((f.dVar62) * (0.5)); return 2718
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep85(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2720: f.dVar62 = ((DAT_0012cf18) - (f.dVar62)); return 264
        case 2721: if ((b((((f.dVar62) + (DAT_0012cf20))) < (0.6))) != 0) { return 2720 } else { return 2714 }
        case 2722: if ((b((11.0) <= (f.fVar54))) != 0) { return 2717 } else { return 2721 }
        case 2723: f.dVar62 = f.fVar22; return 2722
        case 2724: if ((b((f.fVar69) < (7.0))) != 0) { return 2723 } else { return 2714 }
        case 2725: f.fVar70 = f32(0.0); return 2724
        case 2726: f.fVar70 = f32(((((5.0) - (f.fVar69))) * (0.5))); return 2714
        case 2727: f.fVar70 = f32(((((5.0) - (f.fVar22))) * (0.5))); return 2714
        case 2728: if ((b((0.6) <= (((f.fVar22) + (-(5.0)))))) != 0) { return 2726 } else { return 2727 }
        case 2729: return 202
        case 2730: f.dVar62 = ((((f.dVar38) - (f.dVar62))) * (0.5)); return 2729
        case 2731: return 316
        case 2732: return 264
        case 2733: f.dVar62 = ((5.5) - (f.dVar62)); return 2732
        case 2734: if ((b((((f.dVar62) + (-(5.5)))) < (0.5))) != 0) { return 2733 } else { return 2731 }
        case 2735: f.fVar70 = f32(0.0); return 2734
        case 2736: if ((b((0.6) <= (((f.dVar62) + (DAT_0012cf20))))) != 0) { return 2735 } else { return 2730 }
        case 2737: f.dVar38 = DAT_0012cf18; return 2736
        case 2738: f.dVar38 = 5.1; return 2730
        case 2739: if ((b((0.6) <= (((f.dVar62) + (-(5.1)))))) != 0) { return 2737 } else { return 2738 }
        case 2740: if ((b((11.0) <= (f.fVar54))) != 0) { return 2739 } else { return 2728 }
        case 2741: if ((b(((b((1.5) <= (f.fVar56))) != 0) || ((b((DAT_0012cc80) <= (f.fVar72))) != 0))) != 0) { return 2725 } else { return 2740 }
        case 2742: if ((b((6.0) < (f.fVar69))) != 0) { return 2741 } else { return 2713 }
        case 2743: return 270
        case 2744: f.fVar57 = f32(3.5); return 2743
        case 2745: f.fVar60 = f32(0.85); return 2744
        case 2746: return 263
        case 2747: f.fVar60 = f32(0.65); return 2746
        case 2748: if ((b(((b(((b((4.0) <= (f.fVar78))) != 0) || ((b((f.fVar60) <= (0.5))) != 0))) != 0) || ((b(((b((f.fVar52) <= (6.0))) != 0) || ((b(((b((f.fVar57) <= (1.0))) != 0) && ((b((-(0.3)) <= (f.dVar49))) != 0))) != 0))) != 0))) != 0) { return 2747 } else { return 261 }
        case 2749: return 258
        case 2750: if ((b(((b(((b((3.8) < (f.dVar42))) != 0) && ((b((f.dVar48) < (0.3))) != 0))) != 0) && ((b(((b((DAT_0012ced0) < (f.dVar49))) != 0) && ((b((f.fVar65) < (DAT_0012cf60))) != 0))) != 0))) != 0) { return 2749 } else { return 2748 }
        case 2751: f.fVar60 = f32(0.45); return 2744
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep86(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2752: if ((b(((b(((b((f.fVar52) <= (6.0))) != 0) || ((b((DAT_0012cdf8) <= (f.dVar42))) != 0))) != 0) || ((b((((f.fVar64) - (f.fVar29))) <= (DAT_0012cc88))) != 0))) != 0) { return 2750 } else { return 2751 }
        case 2753: return 260
        case 2754: if ((b(((b((f.dVar39) < (DAT_0012cdc0))) != 0) && ((b((((f.fVar64) - (f.fVar29))) < (DAT_0012cc78))) != 0))) != 0) { return 2753 } else { return 2752 }
        case 2755: return 259
        case 2756: return 257
        case 2757: if ((b(((b((f.fVar78) < (4.5))) != 0) && ((b((9.5) < (f.fVar26))) != 0))) != 0) { return 2756 } else { return 2755 }
        case 2758: if ((b((f.dVar39) < (DAT_0012cdc0))) != 0) { return 260 } else { return 2752 }
        case 2759: if ((b((f.dVar49) <= (-(0.3)))) != 0) { return 2754 } else { return 2758 }
        case 2760: if ((b(((b((4.6) < (f.dVar38))) != 0) && ((b((f.dVar48) < (0.3))) != 0))) != 0) { return 2759 } else { return 2752 }
        case 2761: return 293
        case 2762: f.fVar76 = f32(4.8); return 2761
        case 2763: f.fVar57 = f32(0.45); return 2762
        case 2764: return 270
        case 2765: f.fVar57 = f32(4.7); return 2764
        case 2766: f.fVar60 = f32(0.45); return 2765
        case 2767: return 263
        case 2768: f.fVar60 = f32(0.55); return 2767
        case 2769: if ((b(((b(((b(((b((0.5) < (f.fVar60))) != 0) && ((b((DAT_0012d058) < (f.fVar65))) != 0))) != 0) || ((b(((b(((b((7.8) < (f.dVar77))) != 0) && ((b((f.dVar38) < (4.3))) != 0))) != 0) && ((b((DAT_0012cf28) < (f.dVar32))) != 0))) != 0))) != 0) || ((b(((b(((b((f.dVar42) < (DAT_0012ce60))) != 0) && ((b(((b((0.25) < (f.fVar60))) != 0) || ((b((8.5) < (f.fVar26))) != 0))) != 0))) != 0) && ((b(((b((6.0) < (f.fVar52))) != 0) || ((b((6.5) < (f.fVar79))) != 0))) != 0))) != 0))) != 0) { return 2768 } else { return 259 }
        case 2770: if ((b(((b((f.fVar55) <= (3.9))) != 0) || ((b(((b((f.fVar41) <= (3.9))) != 0) || ((b((f.fVar44) <= (3.9))) != 0))) != 0))) != 0) { return 2769 } else { return 2763 }
        case 2771: f.fVar76 = f32(4.2); return 2761
        case 2772: f.fVar57 = f32(0.55); return 2771
        case 2773: f.fVar76 = f32(4.5); return 2761
        case 2774: f.fVar57 = f32(0.45); return 2773
        case 2775: if ((b(((b(((b((f.dVar38) <= (4.8))) != 0) || ((b((f.dVar42) <= (DAT_0012cca0))) != 0))) != 0) || ((b((f.dVar49) <= (DAT_0012cfc0))) != 0))) != 0) { return 2772 } else { return 2774 }
        case 2776: if ((b(((b((4.5) <= (f.fVar78))) != 0) || ((b(((b((f.dVar48) <= (0.3))) != 0) && ((b((-(0.3)) <= (f.dVar49))) != 0))) != 0))) != 0) { return 2770 } else { return 2775 }
        case 2777: if ((b(((b(((b((f.dVar59) <= (DAT_0012ccb0))) != 0) || ((b((f.dVar39) <= (DAT_0012ccb0))) != 0))) != 0) || ((b(((b((DAT_0012cca0) <= (f.dVar42))) != 0) || ((b((f.fVar79) <= (6.0))) != 0))) != 0))) != 0) { return 2776 } else { return 2760 }
        case 2778: f.fVar60 = f32(0.5); return 2744
        case 2779: return 270
        case 2780: f.fVar57 = f32(4.2); return 2779
        case 2781: f.fVar60 = f32(0.5); return 263
        case 2782: if ((b(((b(((b(((b((3.8) <= (f.dVar42))) != 0) || ((b((f.dVar53) <= (4.6))) != 0))) != 0) || ((b((f.fVar45) <= (0.25))) != 0))) != 0) || ((b(((b((f.dVar48) < (0.3))) != 0) && ((b(((b((-(0.3)) < (f.dVar49))) != 0) || ((b((((f.fVar64) - (f.fVar29))) < (DAT_0012cc78))) != 0))) != 0))) != 0))) != 0) { return 2781 } else { return 2778 }
        case 2783: f.fVar60 = f32(1.0); return 2744
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep87(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2784: if ((b((f.fVar72) < (0.7))) != 0) { return 2782 } else { return 2783 }
        case 2785: return 270
        case 2786: f.fVar57 = f32(4.5); return 2785
        case 2787: f.fVar60 = f32(0.4); return 262
        case 2788: return 270
        case 2789: f.fVar57 = f32(3.9); return 2788
        case 2790: f.fVar60 = f32(0.4); return 2789
        case 2791: if ((b(((b((f.fVar23) < (4.0))) != 0) && ((b((0.6) < (f.dVar39))) != 0))) != 0) { return 2790 } else { return 2787 }
        case 2792: if ((b(((b(((b((f.param_12) < (11.0))) != 0) && ((b((f.fVar40) < (5.0))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar27) < (66.0))) != 0) && ((b(((b((DAT_0012ce00) < (f.dVar42))) != 0) && ((b((f.fVar52) < (f.fVar79))) != 0))) != 0))) != 0) || ((b((DAT_0012ce60) < (f.dVar53))) != 0))) != 0) && ((b((f.fVar60) < (0.5))) != 0))) != 0))) != 0) { return 2791 } else { return 2784 }
        case 2793: if ((b(((b(((b(((b(((b((4.5) <= (f.fVar23))) != 0) || ((b((f.fVar57) <= (1.0))) != 0))) != 0) && ((b(((b((DAT_0012ce48) <= (f.dVar38))) != 0) || ((b((f.dVar59) <= (DAT_0012cc40))) != 0))) != 0))) != 0) && ((b(((b((4.3) <= (f.dVar38))) != 0) || ((b((f.dVar59) <= (DAT_0012cdc0))) != 0))) != 0))) != 0) || ((b(((b((f.dVar77) <= (8.2))) != 0) || ((b(((b(((b((DAT_0012ce00) <= (f.dVar42))) != 0) || ((b((f.dVar39) <= (DAT_0012ccb0))) != 0))) != 0) || ((b((f.dVar33) < (DAT_0012ce30))) != 0))) != 0))) != 0))) != 0) { return 2777 } else { return 2792 }
        case 2794: return 293
        case 2795: f.fVar76 = f32(4.7); return 2794
        case 2796: f.fVar57 = f32(0.4); return 2795
        case 2797: return 262
        case 2798: f.fVar60 = f32(0.45); return 2797
        case 2799: return 263
        case 2800: f.fVar60 = f32(0.45); return 2799
        case 2801: if ((b(((b(((b((f.dVar38) <= (DAT_0012ce48))) != 0) || ((b((f.dVar42) <= (3.9))) != 0))) != 0) || ((b(((b((0.3) <= (f.dVar48))) != 0) || ((b((DAT_0012cf60) <= (f.fVar65))) != 0))) != 0))) != 0) { return 257 } else { return 258 }
        case 2802: if ((b(((b(((b((0.25) < (f.fVar45))) != 0) || ((b(((b((f.fVar45) < (f.fVar72))) != 0) && ((b((8.2) < (f.dVar77))) != 0))) != 0))) != 0) || ((b(((b((9.0) < (f.fVar26))) != 0) && ((b((DAT_0012cd18) < (f.dVar33))) != 0))) != 0))) != 0) { return 2801 } else { return 2796 }
        case 2803: if ((b((f.dVar42) < (4.3))) != 0) { return 2802 } else { return 2796 }
        case 2804: return 256
        case 2805: if ((b(((b(((b((f.dVar62) < (4.1))) != 0) && ((b((f.fVar78) < (3.75))) != 0))) != 0) && ((b((7.5) < (f.fVar79))) != 0))) != 0) { return 2804 } else { return 2803 }
        case 2806: return 217
        case 2807: f.fVar76 = f32(3.5); return 2806
        case 2808: f.fVar57 = f32(1.0); return 2807
        case 2809: if ((b((f.dVar62) < (4.1))) != 0) { return 256 } else { return 2803 }
        case 2810: if ((b((DAT_0012cdf8) <= (f.dVar42))) != 0) { return 2805 } else { return 2809 }
        case 2811: if ((b(((b((8.5) < (f.fVar26))) != 0) && ((b(((b((7.0) <= (f.fVar52))) != 0) || ((b(((b((DAT_0012cdc0) < (f.dVar39))) != 0) && ((b((6.0) < (f.fVar52))) != 0))) != 0))) != 0))) != 0) { return 2810 } else { return 2803 }
        case 2812: return 293
        case 2813: f.fVar76 = f32(4.2); return 2812
        case 2814: f.fVar57 = f32(0.5); return 2813
        case 2815: f.fVar76 = f32(4.7); return 2812
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep88(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2816: f.fVar57 = f32(0.4); return 2815
        case 2817: if ((b(((b((6.5) < (f.fVar52))) != 0) || ((b((6.5) < (f.fVar79))) != 0))) != 0) { return 2814 } else { return 2816 }
        case 2818: return 217
        case 2819: f.fVar76 = f32(3.6); return 2818
        case 2820: f.fVar57 = f32(0.4); return 2819
        case 2821: if ((b(((b((f.fVar78) < (3.5))) != 0) && ((b(((b((DAT_0012cc88) < (((f.fVar64) - (f.fVar29))))) != 0) && ((b((f.dVar38) < (DAT_0012cca0))) != 0))) != 0))) != 0) { return 2820 } else { return 2817 }
        case 2822: f.fVar76 = f32(4.2); return 2812
        case 2823: f.fVar57 = f32(0.45); return 2822
        case 2824: f.fVar76 = f32(3.5); return 2812
        case 2825: f.fVar57 = f32(0.75); return 2824
        case 2826: if ((b(((b((3.5) <= (f.fVar78))) != 0) || ((b((f.dVar39) <= (0.85))) != 0))) != 0) { return 2823 } else { return 2825 }
        case 2827: if ((b(((b((f.fVar26) <= (8.0))) != 0) || ((b(((b(((b(((b((0x4d) < (f.iVar14))) != 0) || ((b((f.dVar39) <= (DAT_0012ccb0))) != 0))) != 0) && ((b(((b((f.dVar39) <= (DAT_0012ccb8))) != 0) || ((b((f.fVar52) <= (6.5))) != 0))) != 0))) != 0) || ((b(((b((f.fVar72) <= (f.fVar45))) != 0) && ((b(((b((DAT_0012cde0) <= (f.dVar42))) != 0) || ((b((f.dVar39) <= (DAT_0012cdc0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 2821 } else { return 2826 }
        case 2828: if ((b(((b((1.5) <= (f.fVar45))) != 0) || ((b(((b(((b(((b((0x59) < (f.iVar14))) != 0) && ((b(((b((f.fVar60) <= (0.5))) != 0) || ((b((f.fVar52) <= (7.0))) != 0))) != 0))) != 0) && ((b(((b((f.fVar79) <= (7.0))) != 0) || ((b((f.fVar52) <= (7.0))) != 0))) != 0))) != 0) || ((b(((b(((b((f.dVar77) <= (8.2))) != 0) || ((b((f.dVar33) <= (DAT_0012cf28))) != 0))) != 0) && ((b(((b((f.fVar26) <= (8.5))) != 0) || ((b((f.dVar39) <= (DAT_0012cdf0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 2827 } else { return 2811 }
        case 2829: return 217
        case 2830: f.fVar76 = f32(3.5); return 2829
        case 2831: f.fVar57 = f32(0.75); return 2830
        case 2832: if ((b(((b(((b(((b(((b((f.fVar23) < (4.5))) != 0) && ((b((1.0) < (f.fVar57))) != 0))) != 0) || ((b(((b(((b((f.dVar38) < (DAT_0012ce48))) != 0) && ((b((0.7) < (f.dVar59))) != 0))) != 0) || ((b(((b((f.dVar38) < (DAT_0012cca0))) != 0) && ((b((DAT_0012cdc0) < (f.dVar59))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar42) < (DAT_0012ce00))) != 0) && ((b((8.2) < (f.dVar77))) != 0))) != 0))) != 0) && ((b((DAT_0012ccb0) < (f.dVar39))) != 0))) != 0) { return 2831 } else { return 2828 }
        case 2833: if ((b(((b(((b((DAT_0012cf18) <= (f.dVar38))) != 0) || ((b((f.iVar14) < (0x43))) != 0))) != 0) || ((b((f.dVar59) <= (DAT_0012cdf0))) != 0))) != 0) { return 2832 } else { return 2793 }
        case 2834: f.dVar59 = f.fVar57; return 2833
        case 2835: return 293
        case 2836: f.fVar76 = f32(4.2); return 2835
        case 2837: f.fVar57 = f32(0.5); return 2836
        case 2838: return 255
        case 2839: f.fVar57 = f32(1.1); return 2838
        case 2840: if ((b(((b((7.5) < (f.fVar54))) != 0) && ((b(((b(((b((10.0) < (f.fVar26))) != 0) && ((b((f.fVar78) < (3.0))) != 0))) != 0) && ((b((7.0) < (f.fVar79))) != 0))) != 0))) != 0) { return 2839 } else { return 2837 }
        case 2841: return 261
        case 2842: return 270
        case 2843: f.fVar57 = f32(3.0); return 2842
        case 2844: f.fVar60 = f32(0.85); return 2843
        case 2845: if ((b(((b((f.fVar78) < (3.0))) != 0) && ((b((DAT_0012cf50) < (f.dVar48))) != 0))) != 0) { return 2844 } else { return 2841 }
        case 2846: return 257
        case 2847: if ((b(((b((3.5) <= (f.fVar23))) != 0) || ((b((f.fVar52) <= (6.5))) != 0))) != 0) { return 2846 } else { return 2841 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep89(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2848: if ((b(((b(((b((5.0) <= (f.fVar40))) != 0) || ((b((DAT_0012cca0) <= (f.dVar38))) != 0))) != 0) || ((b((0.85) <= (f.dVar39))) != 0))) != 0) { return 2845 } else { return 2847 }
        case 2849: return 293
        case 2850: f.fVar76 = f32(3.0); return 2849
        case 2851: f.fVar57 = f32(0.55); return 2850
        case 2852: if ((b(((b((f.fVar23) < (4.0))) != 0) && ((b((1.0) < (f.fVar57))) != 0))) != 0) { return 2851 } else { return 2848 }
        case 2853: return 293
        case 2854: f.fVar76 = f32(3.0); return 2853
        case 2855: f.fVar57 = f32(1.2); return 247
        case 2856: return 248
        case 2857: f.fVar57 = f32(0.85); return 2856
        case 2858: if ((b(((b((3.9) <= (f.dVar38))) != 0) || ((b((f.fVar52) <= (7.0))) != 0))) != 0) { return 2857 } else { return 2855 }
        case 2859: return 217
        case 2860: f.fVar76 = f32(3.0); return 2859
        case 2861: f.fVar57 = f32(0.65); return 2860
        case 2862: if ((b(((b((f.dVar49) <= (-(0.3)))) != 0) && ((b(((b((DAT_0012cf08) <= (f.dVar33))) != 0) || ((b((0.3) <= (f.dVar48))) != 0))) != 0))) != 0) { return 2861 } else { return 2858 }
        case 2863: f.fVar76 = f32(3.5); return 2853
        case 2864: f.fVar57 = f32(1.3); return 248
        case 2865: return 247
        case 2866: f.fVar57 = f32(1.3); return 2865
        case 2867: if ((b(((b((f.dVar38) < (3.9))) != 0) && ((b((7.0) < (f.fVar52))) != 0))) != 0) { return 2866 } else { return 2864 }
        case 2868: f.fVar76 = f32(3.9); return 2853
        case 2869: f.fVar57 = f32(1.3); return 2868
        case 2870: if ((b(((b(((b((0.3) <= (f.dVar48))) != 0) || ((b((f.dVar49) <= (-(0.3)))) != 0))) != 0) || ((b((DAT_0012cc88) <= (f.fVar65))) != 0))) != 0) { return 2867 } else { return 2869 }
        case 2871: if ((b(((b(((b((8.2) <= (f.dVar32))) != 0) || ((b((f.iVar14) < (0x31))) != 0))) != 0) || ((b((8.5) <= (f.fVar52))) != 0))) != 0) { return 2862 } else { return 2870 }
        case 2872: return 279
        case 2873: f.dVar38 = DAT_0012ce10; return 2872
        case 2874: f.fVar70 = f32(readF32(f.pjVar1)); return 2873
        case 2875: return 316
        case 2876: if ((b((readI32(f.param_1.plus(0x168))) != (1))) != 0) { return 2875 } else { return 2874 }
        case 2877: f.fVar70 = f32(f.fVar54); return 2876
        case 2878: return 245
        case 2879: if ((b(((b(((b((f.fVar54) == (0.0))) != 0) && ((b((f.dVar42) < (3.8))) != 0))) != 0) && ((b(((b((2.3) < (f.dVar42))) != 0) && ((b(((b((2.3) < (readF32(f.param_1.plus(0x21c))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = DAT_0012ce10; return DAT_0012ce10 })(); return b((2.3) < (readF32(f.param_1.plus(0x274)))) })()) != 0))) != 0))) != 0))) != 0) { return 2878 } else { return 2877 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep90(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2880: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.3, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2879
        case 2881: if ((b(((b(((b((11.0) < (f.fVar54))) != 0) && ((b((8.0) < (f.fVar52))) != 0))) != 0) && ((b((0.5) < (readF32(f.param_1.plus(0x1a0))))) != 0))) != 0) { return 2880 } else { return 2871 }
        case 2882: if ((b(((b(((b(((b((9.0) <= (((f.fVar54) - (f.fVar69))))) != 0) || ((b(((b((1.0) <= (f.fVar72))) != 0) && ((b((f.iVar14) < (0x39))) != 0))) != 0))) != 0) || ((b((8.0) <= (f.fVar52))) != 0))) != 0) || ((b(((b(((b((1.0) <= (f.fVar45))) != 0) || ((b((f.iVar14) < (0x25))) != 0))) != 0) || ((b((8.0) <= (f.fVar79))) != 0))) != 0))) != 0) { return 2881 } else { return 2852 }
        case 2883: return 217
        case 2884: f.fVar76 = f32(3.9); return 2883
        case 2885: f.fVar57 = f32(0.95); return 2884
        case 2886: if ((b(((b(((b(((b((f.fVar45) < (DAT_0012ccb0))) != 0) && ((b((f.dVar39) < (DAT_0012cc40))) != 0))) != 0) && ((b((f.fVar60) < (1.0))) != 0))) != 0) && ((b(((b((((f.fVar54) - (f.fVar69))) < (6.0))) != 0) && ((b((0x30) < (f.iVar14))) != 0))) != 0))) != 0) { return 2885 } else { return 2882 }
        case 2887: if ((b(((b(((b((DAT_0012cdc0) <= (f.fVar72))) != 0) || ((b(((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0) || ((b((f.iVar14) < (0x37))) != 0))) != 0))) != 0) || ((b(((b((0.25) <= (f.fVar45))) != 0) && ((b((DAT_0012cf28) <= (f.dVar33))) != 0))) != 0))) != 0) { return 2886 } else { return 2840 }
        case 2888: f.fVar76 = f32(4.2); return 2835
        case 2889: f.fVar57 = f32(0.45); return 2888
        case 2890: f.fVar76 = f32(3.2); return 2835
        case 2891: f.fVar57 = f32(0.55); return 2890
        case 2892: if ((b(((b(((b((DAT_0012cde0) <= (f.dVar42))) != 0) || ((b((DAT_0012cca0) <= (f.dVar38))) != 0))) != 0) || ((b(((b((f.fVar79) <= (7.0))) != 0) || ((b(((b((f.fVar54) <= (8.0))) != 0) || ((b((f.dVar39) <= (0.6))) != 0))) != 0))) != 0))) != 0) { return 2889 } else { return 2891 }
        case 2893: return 217
        case 2894: f.fVar76 = f32(3.5); return 2893
        case 2895: f.fVar57 = f32(0.45); return 2894
        case 2896: if ((b(((b(((b((f.dVar38) < (3.3))) != 0) && ((b((6.0) < (f.fVar79))) != 0))) != 0) && ((b((42.0) < (f.fVar27))) != 0))) != 0) { return 2895 } else { return 2892 }
        case 2897: if ((b(((b((5.0) <= (f.fVar23))) != 0) || ((b(((b((f.iVar14) < (0x49))) != 0) || ((b((60.0) <= (f.fVar27))) != 0))) != 0))) != 0) { return 2887 } else { return 2896 }
        case 2898: f.fVar76 = f32(3.5); return 2835
        case 2899: f.fVar57 = f32(1.2); return 2898
        case 2900: return 270
        case 2901: f.fVar57 = f32(3.5); return 2900
        case 2902: f.fVar60 = f32(0.8); return 254
        case 2903: return 270
        case 2904: f.fVar57 = f32(4.3); return 2903
        case 2905: f.fVar60 = f32(0.8); return 252
        case 2906: if ((b(((b(((b((0x3b) < (f.iVar14))) != 0) || ((b((3.9) <= (f.dVar42))) != 0))) != 0) || ((b((f.fVar26) <= (11.0))) != 0))) != 0) { return 2905 } else { return 2902 }
        case 2907: return 270
        case 2908: f.fVar57 = f32(4.7); return 2907
        case 2909: f.fVar60 = f32(0.8); return 2908
        case 2910: if ((b(((b(((b((f.dVar48) < (0.3))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar26) < (10.0))) != 0) && ((b((f.fVar79) < (7.0))) != 0))) != 0) && ((b((f.dVar48) < (0.3))) != 0))) != 0) && ((b((f.fVar65) < (DAT_0012cc78))) != 0))) != 0))) != 0) { return 2909 } else { return 2906 }
        case 2911: return 253
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep91(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2912: if ((b(((b((7.0) < (f.fVar54))) != 0) && ((b((9.5) < (f.fVar26))) != 0))) != 0) { return 2911 } else { return 251 }
        case 2913: f.fVar60 = f32(1.0); return 254
        case 2914: return 252
        case 2915: f.fVar60 = f32(0.45); return 2914
        case 2916: return 254
        case 2917: f.fVar60 = f32(0.55); return 2916
        case 2918: if ((b(((b((f.dVar38) < (4.1))) != 0) && ((b(((b((f.iVar14) < (0x48))) != 0) && ((b((7.0) < (f.fVar79))) != 0))) != 0))) != 0) { return 2917 } else { return 2915 }
        case 2919: if ((b(((b(((b((f.fVar26) <= (9.5))) != 0) || ((b((3.5) <= (f.fVar78))) != 0))) != 0) || ((b(((b((f.fVar79) <= (7.0))) != 0) || ((b(((b((3.0) <= (f.fVar78))) != 0) && ((b((f.fVar60) <= (0.75))) != 0))) != 0))) != 0))) != 0) { return 2918 } else { return 2913 }
        case 2920: return 251
        case 2921: if ((b(((b((DAT_0012cde0) <= (f.dVar42))) != 0) && ((b((f.dVar39) <= (DAT_0012cdc0))) != 0))) != 0) { return 2920 } else { return 2919 }
        case 2922: return 251
        case 2923: if ((b((f.fVar54) <= (7.0))) != 0) { return 2922 } else { return 253 }
        case 2924: if ((b((f.fVar52) <= (7.0))) != 0) { return 2912 } else { return 2923 }
        case 2925: return 316
        case 2926: if ((b(((b(((b(((b((8.0) < (f.fVar54))) != 0) && ((b((0x48) < (f.iVar14))) != 0))) != 0) && ((b((3.0) < (f.fVar55))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((f.dVar33) < (DAT_0012cd18)) })()) != 0))) != 0) { return 2925 } else { return 2924 }
        case 2927: return 254
        case 2928: f.fVar60 = f32(0.65); return 2927
        case 2929: return 249
        case 2930: f.fVar60 = f32(0.5); return 2929
        case 2931: if ((b(((b(((b((f.dVar48) < (0.3))) != 0) && ((b(((b((-(0.3)) < (f.dVar49))) != 0) || ((b((f.iVar21) == (1))) != 0))) != 0))) != 0) && ((b((f.fVar65) < (DAT_0012cfa8))) != 0))) != 0) { return 2930 } else { return 2928 }
        case 2932: if ((b(((b(((b(((b((f.fVar23) < (5.0))) != 0) && ((b((0.5) < (f.fVar57))) != 0))) != 0) && ((b((DAT_0012cc98) < (f.dVar53))) != 0))) != 0) && ((b(((b(((b((2.8) < (f.dVar42))) != 0) && ((b((6.8) < (f.fVar54))) != 0))) != 0) && ((b((DAT_0012ccb8) < (f.dVar39))) != 0))) != 0))) != 0) { return 2931 } else { return 2926 }
        case 2933: return 270
        case 2934: f.fVar57 = f32(3.0); return 2933
        case 2935: f.fVar60 = f32(0.5); return 2934
        case 2936: if ((b(((b(((b((f.fVar23) < (3.5))) != 0) && ((b((DAT_0012ccb0) < (f.fVar57))) != 0))) != 0) && ((b(((b((6.8) < (f.fVar54))) != 0) && ((b(((b((0.35) < (f.dVar39))) != 0) && ((b((6.0) < (f.fVar79))) != 0))) != 0))) != 0))) != 0) { return 250 } else { return 2932 }
        case 2937: return 254
        case 2938: f.fVar60 = f32(0.6); return 2937
        case 2939: return 270
        case 2940: f.fVar57 = f32(4.2); return 2939
        case 2941: f.fVar60 = f32(0.6); return 249
        case 2942: if ((b(((b(((b((f.fVar64) < (f.fVar29))) != 0) && ((b((f.dVar48) < (0.3))) != 0))) != 0) && ((b(((b((f.dVar53) < (0.35))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0))) != 0) { return 2941 } else { return 2938 }
        case 2943: return 250
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep92(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2944: if ((b(((b(((b((8.5) < (f.fVar54))) != 0) && ((b((DAT_0012ccb8) < (f.dVar39))) != 0))) != 0) && ((b(((b((f.fVar78) < (3.0))) != 0) || ((b((0.85) < (f.dVar39))) != 0))) != 0))) != 0) { return 2943 } else { return 2942 }
        case 2945: if ((b((f.fVar23) < (3.5))) != 0) { return 2944 } else { return 2942 }
        case 2946: if ((b(((b(((b((DAT_0012cf08) < (f.dVar77))) != 0) && ((b(((b((7.0) < (f.fVar52))) != 0) || ((b((0.7) < (f.dVar39))) != 0))) != 0))) != 0) && ((b((f.dVar42) < (DAT_0012cdf8))) != 0))) != 0) { return 2945 } else { return 2936 }
        case 2947: if ((b(((b(((b(((b(((b((f.fVar52) <= (6.0))) != 0) || ((b((3.9) <= (f.dVar38))) != 0))) != 0) || ((b((3.5) <= (f.fVar78))) != 0))) != 0) || ((b(((b((f.fVar26) <= (8.5))) != 0) || ((b((f.fVar79) <= (6.0))) != 0))) != 0))) != 0) || ((b((f.dVar39) <= (DAT_0012cdc0))) != 0))) != 0) { return 2946 } else { return 2899 }
        case 2948: if ((b(((b(((b((DAT_0012cc40) <= (f.fVar72))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar53 = f.fVar45; return f.fVar45 })(); return b((0.6) <= (f.dVar53)) })()) != 0))) != 0) || ((b(((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0) || ((b(((b(((b((f.fVar26) <= (9.0))) != 0) && ((b((f.iVar14) < (0x3d))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1a0))) != (0.0))) != 0))) != 0))) != 0))) != 0) { return 2897 } else { return 2947 }
        case 2949: f.fVar76 = f32(2.8); return 2835
        case 2950: f.fVar57 = f32(0.45); return 2949
        case 2951: f.fVar76 = f32(3.2); return 2835
        case 2952: f.fVar57 = f32(0.45); return 255
        case 2953: if ((b((11.0) < (f.fVar26))) != 0) { return 2950 } else { return 2952 }
        case 2954: if ((b(((b(((b(((b((DAT_0012cde0) <= (f.dVar38))) != 0) || ((b((0x53) < (f.iVar14))) != 0))) != 0) || ((b((3.0) <= (f.fVar78))) != 0))) != 0) || ((b((f.fVar79) <= (6.0))) != 0))) != 0) { return 2948 } else { return 2953 }
        case 2955: return 217
        case 2956: f.fVar76 = f32(3.5); return 2955
        case 2957: f.fVar57 = f32(0.65); return 2956
        case 2958: if ((b(((b(((b((f.dVar38) < (3.9))) != 0) && ((b((8.0) < (f.fVar26))) != 0))) != 0) && ((b(((b((0.85) < (f.dVar39))) != 0) && ((b((6.0) < (f.fVar79))) != 0))) != 0))) != 0) { return 2957 } else { return 2954 }
        case 2959: return 284
        case 2960: f.bVar12 = b((b((f.dVar42) < (f.dVar38))) != 0); return 2959
        case 2961: f.bVar10 = b((b((f.dVar42) == (f.dVar38))) != 0); return 2960
        case 2962: f.bVar8 = b((b(((b(((f.dVar42)).isNaN)) != 0) || ((b(((f.dVar38)).isNaN)) != 0))) != 0); return 2961
        case 2963: f.dVar39 = ((3.3) - (f.dVar42)); return 2962
        case 2964: writeI32(f.param_1.plus(0x168), 1); return 2963
        case 2965: f.dVar38 = DAT_0012cdf8; return 2964
        case 2966: f.dVar53 = DAT_0012ce88; return 2965
        case 2967: return 280
        case 2968: if ((b(((b(((b(((b((f.fVar54) != (0.0))) != 0) || ((b((4.3) <= (f.dVar42))) != 0))) != 0) || ((b((f.dVar42) <= (DAT_0012cde0))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x21c))) <= (3.3))) != 0) || ((b((readF32(f.param_1.plus(0x274))) <= (DAT_0012cde0))) != 0))) != 0))) != 0) { return 2967 } else { return 246 }
        case 2969: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.2, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 2968
        case 2970: return 231
        case 2971: f.fVar57 = f32(4.7); return 2970
        case 2972: f.fVar60 = f32(0.8); return 2971
        case 2973: if ((b(((b((f.fVar82) < (1.2))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) { return 2972 } else { return 2969 }
        case 2974: return 316
        case 2975: f.fVar70 = f32(f32(((((5.0) - (f.fVar22))) * (DAT_0012cc40)))); return 2974
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep93(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2976: if ((b(((b((((f.fVar22) + (-(5.0)))) < (0.5))) != 0) && ((b((f.fVar37) < (1.0))) != 0))) != 0) { return 2975 } else { return 2974 }
        case 2977: f.fVar70 = f32(0.0); return 2976
        case 2978: return 264
        case 2979: f.dVar62 = ((DAT_0012ce60) - (f.dVar62)); return 2978
        case 2980: if ((b((((f.dVar62) + (DAT_0012ce58))) < (0.5))) != 0) { return 2979 } else { return 2974 }
        case 2981: f.fVar70 = f32(0.0); return 2980
        case 2982: f.fVar70 = f32(f32(((DAT_0012ce60) - (f.dVar38)))); return 2974
        case 2983: f.fVar70 = f32(f32(((((((DAT_0012d008) - (f.dVar38))) - (f.dVar62))) * (0.5)))); return 2974
        case 2984: if ((b((0.5) <= (((f.dVar62) + (DAT_0012ce58))))) != 0) { return 2982 } else { return 2983 }
        case 2985: if ((b((0.5) <= (((f.dVar38) + (DAT_0012ce58))))) != 0) { return 2981 } else { return 2984 }
        case 2986: f.dVar38 = f.fVar22; return 2985
        case 2987: if ((b(((b((1.2) <= (f.fVar82))) != 0) || ((b((1.0) <= (f.fVar72))) != 0))) != 0) { return 2977 } else { return 2986 }
        case 2988: f.fVar70 = f32(((5.0) - (f.fVar69))); return 2974
        case 2989: return 219
        case 2990: f.fVar22 = f32(((((10.0) - (f.fVar69))) - (f.fVar22))); return 2989
        case 2991: if ((b((abs(((f.fVar22) - (f.fVar69)))) < (DAT_0012cc40))) != 0) { return 2990 } else { return 2988 }
        case 2992: if ((b(((b((((f.fVar22) + (-(5.0)))) < (0.5))) != 0) && ((b((((f.fVar69) + (-(5.0)))) < (0.5))) != 0))) != 0) { return 2991 } else { return 2974 }
        case 2993: return 221
        case 2994: f.dVar38 = 4.8; return 2993
        case 2995: if ((b((((f.dVar62) + (-(4.8)))) < (0.5))) != 0) { return 2994 } else { return 2974 }
        case 2996: if ((b((9.0) <= (f.fVar54))) != 0) { return 2992 } else { return 2995 }
        case 2997: if ((b(((b(((b((f.fVar82) < (1.2))) != 0) && ((b((8.0) <= (f.fVar54))) != 0))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) { return 2996 } else { return 2974 }
        case 2998: f.fVar70 = f32(0.0); return 2997
        case 2999: if ((b((7.0) <= (f.fVar69))) != 0) { return 2987 } else { return 2998 }
        case 3000: if ((b((6.0) <= (f.fVar69))) != 0) { return 2999 } else { return 2973 }
        case 3001: return 217
        case 3002: f.fVar76 = f32(3.5); return 3001
        case 3003: f.fVar57 = f32(1.0); return 3002
        case 3004: return 316
        case 3005: if ((b(((b((f.iVar14) < (0x31))) != 0) || ((b((7.8) <= (f.dVar32))) != 0))) != 0) { return 3004 } else { return 3003 }
        case 3006: f.fVar70 = f32(0.0); return 3005
        case 3007: f.fVar76 = f32(f.fVar78); return 3001
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep94(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3008: f.fVar57 = f32(1.0); return 3007
        case 3009: if ((b(((b(((b((DAT_0012ce08) <= (f.fVar46))) != 0) || ((b((DAT_0012ce08) <= (f.fVar47))) != 0))) != 0) || ((b((DAT_0012ce08) <= (f.fVar74))) != 0))) != 0) { return 3006 } else { return 3008 }
        case 3010: f.fVar76 = f32(3.5); return 3001
        case 3011: f.fVar57 = f32(1.0); return 3010
        case 3012: if ((b(((b((f.iVar14) < (0x3d))) != 0) || ((b(((b(((b((DAT_0012cd18) <= (f.dVar33))) != 0) && ((b((DAT_0012cc78) <= (((f.fVar64) - (f.fVar29))))) != 0))) != 0) || ((b((0.85) <= (f.fVar72))) != 0))) != 0))) != 0) { return 3009 } else { return 3011 }
        case 3013: return 282
        case 3014: f.dVar39 = 2.3; return 3013
        case 3015: return 244
        case 3016: if ((b(((b(((b((f.dVar42) <= (2.3))) != 0) || ((b((3.5) <= (f.fVar78))) != 0))) != 0) || ((b(((b((f.fVar54) != (0.0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x21c))) <= (2.3))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = DAT_0012cdf8; return DAT_0012cdf8 })(); return b((readF32(f.param_1.plus(0x274))) <= (2.3)) })()) != 0))) != 0))) != 0))) != 0) { return 3015 } else { return 245 }
        case 3017: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 2.5, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 3016
        case 3018: if ((b(((b(((b((0.5) < (readF32(f.param_1.plus(0x1a0))))) != 0) && ((b((0.6) < (f.fVar72))) != 0))) != 0) && ((b((f.iVar14) < (0x48))) != 0))) != 0) { return 3017 } else { return 3012 }
        case 3019: f.fVar76 = f32(4.2); return 3001
        case 3020: f.fVar57 = f32(0.45); return 3019
        case 3021: if ((b(((b(((b(((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0) || ((b((f.fVar82) <= (0.6))) != 0))) != 0) || ((b((DAT_0012cc40) <= (f.fVar72))) != 0))) != 0) || ((b((f.fVar23) <= (4.5))) != 0))) != 0) { return 3018 } else { return 3020 }
        case 3022: return 316
        case 3023: return 279
        case 3024: f.dVar38 = 2.8; return 3023
        case 3025: f.fVar70 = f32(readF32(f.pjVar1)); return 3024
        case 3026: if ((b((readI32(f.param_1.plus(0x168))) == (1))) != 0) { return 3025 } else { return 3022 }
        case 3027: f.fVar70 = f32(f.fVar54); return 3026
        case 3028: return 246
        case 3029: if ((b(((b(((b(((b((DAT_0012cde0) < (f.dVar42))) != 0) && ((b(((b((f.dVar42) < (4.3))) != 0) && ((b((f.fVar54) == (0.0))) != 0))) != 0))) != 0) && ((b((3.3) < (readF32(f.param_1.plus(0x21c))))) != 0))) != 0) && ((b((DAT_0012cde0) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0) { return 3028 } else { return 244 }
        case 3030: f.fVar54 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, 3.0, 1.3, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 3029
        case 3031: if ((b(((b((7.0) < (((f.fVar54) - (f.fVar69))))) != 0) && ((b((f.iVar14) < (0x24))) != 0))) != 0) { return 3030 } else { return 3021 }
        case 3032: f.fVar76 = f32(4.8); return 3001
        case 3033: f.fVar57 = f32(0.4); return 3032
        case 3034: if ((b(((b((1.2) <= (f.fVar82))) != 0) || ((b(((b(((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0) || ((b((0.6) <= (f.dVar39))) != 0))) != 0) || ((b((f.iVar14) < (0x3d))) != 0))) != 0))) != 0) { return 3031 } else { return 3033 }
        case 3035: f.fVar76 = f32(4.5); return 3001
        case 3036: f.fVar57 = f32(0.4); return 3035
        case 3037: if ((b(((b((5.0) <= (f.fVar23))) != 0) || ((b(((b(((b((f.fVar23) <= (4.5))) != 0) || ((b((DAT_0012cdc0) <= (f.dVar39))) != 0))) != 0) || ((b(((b((f.iVar14) < (0x49))) != 0) && ((b(((b((f.fVar78) <= (4.0))) != 0) || ((b((f.iVar14) < (0x37))) != 0))) != 0))) != 0))) != 0))) != 0) { return 3034 } else { return 3036 }
        case 3038: f.fVar76 = f32(f.fVar78); return 3001
        case 3039: f.fVar57 = f32(0.4); return 3038
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep95(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3040: return 210
        case 3041: f.fVar57 = f32(3.5); return 3040
        case 3042: f.fVar60 = f32(0.8); return 3041
        case 3043: f.fVar57 = f32(4.5); return 3040
        case 3044: f.fVar60 = f32(0.4); return 3043
        case 3045: if ((b(((b(((b((10.0) < (f.fVar26))) != 0) && ((b(((b((f.fVar78) < (4.5))) != 0) && ((b((f.iVar14) < (0x2d))) != 0))) != 0))) != 0) || ((b(((b((f.dVar42) < (DAT_0012cca0))) != 0) && ((b((f.iVar14) < (0x2a))) != 0))) != 0))) != 0) { return 3042 } else { return 3044 }
        case 3046: if ((b(((b(((b((f.dVar32) <= (6.8))) != 0) || ((b((4.6) <= (f.dVar38))) != 0))) != 0) || ((b(((b((4.5) <= (f.fVar78))) != 0) || ((b(((b((f.fVar54) <= (8.5))) != 0) || ((b((f.fVar52) <= (7.0))) != 0))) != 0))) != 0))) != 0) { return 3045 } else { return 3039 }
        case 3047: return 316
        case 3048: if ((b(((b(((b((6.0) < (f.fVar52))) != 0) && ((b((6.5) < (f.fVar79))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(0.0); return f32(0.0) })(); return b((5.5) < (f.fVar23)) })()) != 0))) != 0) { return 3047 } else { return 3046 }
        case 3049: if ((b(((b((f.dVar42) <= (DAT_0012ce00))) != 0) || ((b(((b(((b((0.3) <= (f.dVar48))) != 0) || ((b((f.dVar49) <= (-(0.3)))) != 0))) != 0) && ((b(((b((0.3) <= (f.dVar48))) != 0) || ((b(((b((f.dVar49) <= (DAT_0012ced0))) != 0) || ((b((DAT_0012cc78) <= (f.fVar65))) != 0))) != 0))) != 0))) != 0))) != 0) { return 3037 } else { return 3048 }
        case 3050: if ((b((f.fVar69) < (5.0))) != 0) { return 3049 } else { return 3000 }
        case 3051: if ((b((4.0) <= (f.fVar69))) != 0) { return 3050 } else { return 2958 }
        case 3052: if ((b(((b(((b((1.0) <= (f.fVar82))) != 0) || ((b((f.dVar62) < (DAT_0012cde0))) != 0))) != 0) || ((b(((b((6.0) <= (((f.fVar54) - (f.fVar69))))) != 0) || ((b(((b(((b((DAT_0012cc40) <= (f.fVar72))) != 0) || ((b((f.iVar14) < (0x3d))) != 0))) != 0) || ((b((DAT_0012cc40) <= (f.fVar45))) != 0))) != 0))) != 0))) != 0) { return 3051 } else { return 2834 }
        case 3053: return 217
        case 3054: f.fVar76 = f32(3.5); return 3053
        case 3055: f.fVar57 = f32(0.8); return 3054
        case 3056: if ((b(((b(((b((f.dVar38) < (DAT_0012cca0))) != 0) && ((b(((b(((b(((b((0x48) < (f.iVar14))) != 0) || ((b((1.2) < (f.dVar39))) != 0))) != 0) && ((b((f.fVar78) < (3.5))) != 0))) != 0) && ((b(((b((8.0) < (f.fVar26))) != 0) && ((b((6.8) < (f.dVar32))) != 0))) != 0))) != 0))) != 0) && ((b(((b((0.3) < (f.fVar45))) != 0) || ((b((7.5) < (f.fVar79))) != 0))) != 0))) != 0) { return 3055 } else { return 3052 }
        case 3057: return 293
        case 3058: f.fVar76 = f32(3.5); return 3057
        case 3059: f.fVar57 = f32(0.8); return 3058
        case 3060: f.fVar76 = f32(3.0); return 3057
        case 3061: f.fVar57 = f32(1.0); return 3060
        case 3062: if ((b(((b((2.9) <= (f.dVar42))) != 0) || ((b(((b(((b((2.5) <= (f.fVar55))) != 0) && ((b((2.5) <= (f.fVar41))) != 0))) != 0) && ((b((2.5) <= (f.fVar44))) != 0))) != 0))) != 0) { return 3059 } else { return 3061 }
        case 3063: if ((b(((b(((b(((b((f.fVar36) < (2.5))) != 0) && ((b(((b(((b((6.8) < (f.dVar33))) != 0) || ((b((6.8) < (f.dVar32))) != 0))) != 0) && ((b((f.fVar41) < (3.5))) != 0))) != 0))) != 0) && ((b(((b((f.fVar55) < (3.5))) != 0) && ((b((f.dVar42) < (3.9))) != 0))) != 0))) != 0) && ((b((0x3c) < (f.iVar14))) != 0))) != 0) { return 3062 } else { return 3056 }
        case 3064: if ((b((f.fVar54) < (10.0))) != 0) { return 3063 } else { return 2742 }
        case 3065: f.fVar57 = f32(1.0); return 293
        case 3066: f.fVar76 = f32(3.0); return 3065
        case 3067: return 292
        case 3068: if ((b(((b((0x36) < (f.iVar14))) != 0) && ((b((f.fVar52) < (6.5))) != 0))) != 0) { return 3067 } else { return 291 }
        case 3069: f.fVar76 = f32(3.5); return 3065
        case 3070: return 291
        case 3071: if ((b((f.iVar14) < (0x37))) != 0) { return 3070 } else { return 292 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep96(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3072: if ((b((6.5) <= (f.fVar79))) != 0) { return 3068 } else { return 3071 }
        case 3073: return 217
        case 3074: f.fVar76 = f32(4.7); return 3073
        case 3075: f.fVar57 = f32(0.4); return 3074
        case 3076: if ((b(((b(((b(((b((f.fVar82) < (1.2))) != 0) && ((b((f.fVar72) < (1.0))) != 0))) != 0) && ((b((((f.fVar54) - (f.fVar69))) < (6.0))) != 0))) != 0) && ((b((0x3c) < (readI32(f.param_1.plus(0x1f8))))) != 0))) != 0) { return 3075 } else { return 3072 }
        case 3077: if ((b(((b((0x360) < (f.param_14))) != 0) || ((b((DAT_0012cca8) <= (f.dVar62))) != 0))) != 0) { return 3064 } else { return 3076 }
        case 3078: if ((b((12.0) <= (f.fVar54))) != 0) { return 2393 } else { return 3077 }
        case 3079: if ((b((84.0) <= (f.fVar27))) != 0) { return 1933 } else { return 3078 }
        case 3080: f.dVar81 = f.fVar44; return 3079
        case 3081: if ((b((f.fVar27) <= (0.0))) != 0) { return 1675 } else { return 3080 }
        case 3082: f.dVar77 = f.fVar26; return 3081
        case 3083: f.dVar75 = DAT_0012cc40; return 3082
        case 3084: f.dVar63 = DAT_0012cde0; return 3083
        case 3085: f.dVar34 = DAT_0012cdf8; return 3084
        case 3086: f.fVar70 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar55, f.fVar41, f.fVar44, f.fVar22, f.fVar67, f.fVar43, f.fVar35, f.fVar71, f.fVar25, f.fVar57, f.fVar60, f.param_14, f.param_13, f.fVar78, f.fVar69, f.fVar24, f.fVar54, f.fVar50, f.fVar26, f.fVar52, f.fVar79, f.fVar64, f.fVar58, f.iVar20, f.fVar40, f.fVar61, f.fVar23, f.fVar27))); return 316
        case 3087: f.fVar57 = f32(3.2); return 315
        case 3088: f.fVar60 = f32(1.2); return 3087
        case 3089: return 217
        case 3090: f.fVar57 = f32(1.0); return 3089
        case 3091: f.fVar57 = f32(1.2); return 3089
        case 3092: return 293
        case 3093: f.fVar76 = f32(f32(((f.dVar42) + (0.3)))); return 3092
        case 3094: f.fVar57 = f32(1.0); return 3093
        case 3095: f.fVar76 = f32(3.5); return 3092
        case 3096: f.fVar57 = f32(1.2); return 3095
        case 3097: if ((b((3.0) <= (f.fVar78))) != 0) { return 3094 } else { return 3096 }
        case 3098: if ((b(((b(((b((f.dVar48) <= (DAT_0012cff8))) != 0) || ((b((-(0.3)) <= (f.dVar49))) != 0))) != 0) || ((b((DAT_0012cff0) <= (f.fVar65))) != 0))) != 0) { return 3097 } else { return 3091 }
        case 3099: if ((b(((b((f.fVar51) < (1.5))) != 0) || ((b(((b((f.dVar48) < (0.3))) != 0) && ((b((f.fVar65) < (DAT_0012cc78))) != 0))) != 0))) != 0) { return 3090 } else { return 3098 }
        case 3100: if ((b((3.0) <= (f.fVar76))) != 0) { return 3099 } else { return 3088 }
        case 3101: return 203
        case 3102: if ((b(((b(((b((0.35) <= (f.dVar48))) != 0) || ((b((f.fVar61) <= (7.5))) != 0))) != 0) || ((b((DAT_0012d050) <= (f.fVar61))) != 0))) != 0) { return 3101 } else { return 3100 }
        case 3103: return 293
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep97(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3104: f.fVar76 = f32(3.5); return 3103
        case 3105: f.fVar57 = f32(0.55); return 300
        case 3106: return 293
        case 3107: f.fVar76 = f32(3.2); return 3106
        case 3108: f.fVar57 = f32(0.55); return 3107
        case 3109: if ((b(((b((10.0) <= (f.fVar54))) != 0) || ((b((0.35) <= (f.fVar45))) != 0))) != 0) { return 3108 } else { return 3105 }
        case 3110: return 217
        case 3111: f.fVar76 = f32(f.fVar78); return 3110
        case 3112: f.fVar57 = f32(0.55); return 3111
        case 3113: if ((b((3.0) < (f.fVar78))) != 0) { return 3112 } else { return 3109 }
        case 3114: f.fVar57 = f32(1.0); return 3103
        case 3115: f.fVar76 = f32(f.fVar78); return 3114
        case 3116: return 300
        case 3117: f.fVar57 = f32(1.0); return 3116
        case 3118: if ((b(((b(((b((f.dVar42) <= (DAT_0012cde8))) != 0) || ((b((3.0) <= (f.fVar78))) != 0))) != 0) || ((b((f.fVar60) <= (1.5))) != 0))) != 0) { return 3117 } else { return 303 }
        case 3119: return 309
        case 3120: return 306
        case 3121: if ((b(((b(((b(((b((f.dVar39) <= (1.2))) != 0) && ((b((f.fVar79) <= (8.5))) != 0))) != 0) || ((b(((b((0.0) <= (((f.fVar44) - (f.fVar41))))) != 0) && ((b(((b((f.fVar55) <= (DAT_0012ce18))) != 0) || ((b((abs(((f.fVar55) - (f.fVar41)))) <= (0.5))) != 0))) != 0))) != 0))) != 0) && ((b(((b((3.5) <= (f.fVar78))) != 0) || ((b(((b(((b((f.fVar52) <= (8.0))) != 0) || ((b((f.fVar60) <= (1.5))) != 0))) != 0) || ((b((f.fVar79) <= (8.0))) != 0))) != 0))) != 0))) != 0) { return 3120 } else { return 3119 }
        case 3122: if ((b(((b((DAT_0012cde0) <= (f.dVar75))) != 0) && ((b(((b((DAT_0012cde0) <= (f.dVar42))) != 0) || ((b((f.fVar50) <= (60.0))) != 0))) != 0))) != 0) { return 3121 } else { return 3118 }
        case 3123: return 305
        case 3124: f.fVar76 = f32(2.8); return 3123
        case 3125: return 310
        case 3126: f.fVar76 = f32(3.0); return 3125
        case 3127: return 307
        case 3128: f.fVar57 = f32(1.0); return 3127
        case 3129: if ((b(((b(((b((3.3) <= (f.dVar42))) != 0) || ((b((f.fVar52) <= (8.0))) != 0))) != 0) || ((b(((b((f.dVar39) <= (DAT_0012cca8))) != 0) || ((b((f.fVar79) <= (8.0))) != 0))) != 0))) != 0) { return 3128 } else { return 3126 }
        case 3130: return 210
        case 3131: f.fVar57 = f32(f.fVar78); return 3130
        case 3132: f.fVar60 = f32(1.0); return 3131
        case 3133: if ((b(((b((DAT_0012cde0) <= (f.dVar42))) != 0) || ((b((f.iVar14) < (0x31))) != 0))) != 0) { return 3132 } else { return 3129 }
        case 3134: if ((b((f.dVar42) < (3.9))) != 0) { return 3133 } else { return 3124 }
        case 3135: if ((b(((b(((b(((b((f.fVar74) <= (0.0))) != 0) || ((b((f.fVar46) <= (0.0))) != 0))) != 0) || ((b((f.fVar47) <= (0.0))) != 0))) != 0) || ((b((1.0) <= (f.fVar51))) != 0))) != 0) { return 3134 } else { return 3122 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep98(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3136: return 304
        case 3137: if ((b(((b(((b((f.fVar74) < (0.5))) != 0) && ((b((f.fVar47) < (0.5))) != 0))) != 0) && ((b(((b((f.fVar46) < (0.5))) != 0) && ((b((f.fVar76) < (f.fVar78))) != 0))) != 0))) != 0) { return 3136 } else { return 3135 }
        case 3138: return 303
        case 3139: if ((b(((b(((b(((b((f.dVar42) < (DAT_0012ce20))) != 0) && ((b((9.0) < (f.fVar52))) != 0))) != 0) && ((b((DAT_0012cc98) < (f.fVar45))) != 0))) != 0) && ((b((9.0) < (f.fVar79))) != 0))) != 0) { return 3138 } else { return 3114 }
        case 3140: return 217
        case 3141: f.fVar76 = f32(f.fVar78); return 3140
        case 3142: f.fVar57 = f32(1.0); return 3141
        case 3143: if ((b(((b((3.0) < (f.fVar78))) != 0) && ((b(((b((DAT_0012ccb0) < (f.fVar45))) != 0) || ((b(((b((DAT_0012cca8) < (f.dVar39))) != 0) && ((b((0.35) < (f.fVar45))) != 0))) != 0))) != 0))) != 0) { return 3142 } else { return 3139 }
        case 3144: return 217
        case 3145: f.fVar76 = f32(f.fVar78); return 3144
        case 3146: f.fVar57 = f32(0.85); return 3145
        case 3147: if ((b(((b((f.iVar15) == (1))) != 0) || ((b(((b((f.fVar74) < (0.5))) != 0) && ((b(((b((f.fVar47) < (0.5))) != 0) && ((b(((b((f.fVar46) < (0.5))) != 0) && ((b((f.fVar76) < (f.fVar78))) != 0))) != 0))) != 0))) != 0))) != 0) { return 304 } else { return 3143 }
        case 3148: if ((b(((b(((b((DAT_0012ce38) <= (f.fVar46))) != 0) || ((b((DAT_0012ce38) <= (f.fVar74))) != 0))) != 0) || ((b((DAT_0012ce38) <= (f.fVar47))) != 0))) != 0) { return 3137 } else { return 3147 }
        case 3149: return 217
        case 3150: f.fVar76 = f32(3.5); return 3149
        case 3151: f.fVar57 = f32(0.65); return 3150
        case 3152: return 301
        case 3153: if ((b(((b(((b((f.dVar32) <= (DAT_0012cd18))) != 0) || ((b(((b(((b((f.dVar33) <= (DAT_0012cd18))) != 0) || ((b((3.5) <= (f.fVar78))) != 0))) != 0) || ((b((f.iVar14) < (0x37))) != 0))) != 0))) != 0) || ((b(((b(((b((3.0) <= (f.fVar55))) != 0) && ((b((3.0) <= (f.fVar41))) != 0))) != 0) && ((b((3.0) <= (f.fVar44))) != 0))) != 0))) != 0) { return 3152 } else { return 3151 }
        case 3154: return 302
        case 3155: if ((b(((b((3.8) < (f.dVar42))) != 0) && ((b((1.0) < (f.fVar60))) != 0))) != 0) { return 3154 } else { return 3153 }
        case 3156: f.fVar57 = f32(0.55); return 3150
        case 3157: return 300
        case 3158: f.fVar57 = f32(0.85); return 3157
        case 3159: return 293
        case 3160: f.fVar76 = f32(3.9); return 3159
        case 3161: f.fVar57 = f32(0.55); return 3160
        case 3162: if ((b(((b(((b((f.dVar39) <= (DAT_0012cc80))) != 0) || ((b((3.9) <= (f.dVar42))) != 0))) != 0) || ((b((f.fVar57) <= (DAT_0012cca8))) != 0))) != 0) { return 3161 } else { return 3158 }
        case 3163: if ((b(((b(((b((f.dVar42) <= (3.8))) != 0) || ((b((f.fVar60) <= (1.0))) != 0))) != 0) || ((b((f.fVar79) <= (7.5))) != 0))) != 0) { return 301 } else { return 302 }
        case 3164: if ((b((DAT_0012cd18) < (f.dVar33))) != 0) { return 3155 } else { return 3163 }
        case 3165: return 270
        case 3166: f.fVar60 = f32(0.85); return 3165
        case 3167: f.fVar57 = f32(3.5); return 3166
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep99(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3168: if ((b(((b((60.0) < (f.fVar50))) != 0) && ((b((7.5) < (f.fVar79))) != 0))) != 0) { return 3167 } else { return 3166 }
        case 3169: f.fVar57 = f32(f.fVar78); return 3168
        case 3170: if ((b(((b(((b((3.9) < (f.dVar42))) != 0) && ((b((f.fVar46) < (0.85))) != 0))) != 0) && ((b(((b((f.fVar47) < (0.85))) != 0) && ((b((f.fVar74) < (0.85))) != 0))) != 0))) != 0) { return 3169 } else { return 3164 }
        case 3171: if ((b(((b(((b((3.9) < (f.dVar75))) != 0) && ((b((f.fVar78) < (4.5))) != 0))) != 0) && ((b((0.85) < (f.dVar39))) != 0))) != 0) { return 3170 } else { return 3148 }
        case 3172: if ((b((1.5) < (f.fVar51))) != 0) { return 3113 } else { return 3171 }
        case 3173: f.fVar76 = f32(3.2); return 3103
        case 3174: f.fVar57 = f32(0.65); return 3173
        case 3175: f.fVar76 = f32(3.0); return 3103
        case 3176: f.fVar57 = f32(0.85); return 3175
        case 3177: if ((b(((b(((b((f.dVar32) <= (DAT_0012ce68))) != 0) || ((b((f.fVar60) <= (2.5))) != 0))) != 0) || ((b((f.dVar33) <= (DAT_0012ce68))) != 0))) != 0) { return 3174 } else { return 3176 }
        case 3178: return 217
        case 3179: f.fVar76 = f32(3.6); return 3178
        case 3180: f.fVar57 = f32(1.3); return 3179
        case 3181: if ((b(((b((DAT_0012d068) < (f.dVar49))) != 0) && ((b(((b((f.fVar54) < (10.5))) != 0) || ((b(((b((f.fVar23) < (5.0))) != 0) || ((b((f.dVar48) < (0.3))) != 0))) != 0))) != 0))) != 0) { return 3180 } else { return 3177 }
        case 3182: if ((b((f.fVar65) < (DAT_0012cf60))) != 0) { return 3181 } else { return 3177 }
        case 3183: return 217
        case 3184: f.fVar76 = f32(3.5); return 3183
        case 3185: f.fVar57 = f32(0.8); return 3184
        case 3186: if ((b(((b((f.fVar57) <= (1.0))) != 0) || ((b((DAT_0012cde0) <= (f.dVar42))) != 0))) != 0) { return 3185 } else { return 3182 }
        case 3187: return 304
        case 3188: if ((b(((b(((b((f.fVar74) < (0.5))) != 0) && ((b((f.fVar47) < (0.5))) != 0))) != 0) && ((b(((b((3.5) < (f.fVar78))) != 0) && ((b((f.fVar46) < (0.5))) != 0))) != 0))) != 0) { return 3187 } else { return 3186 }
        case 3189: if ((b(((b(((b(((b((5.3) <= (f.dVar38))) != 0) || ((b((f.fVar57) <= (0.85))) != 0))) != 0) || ((b(((b((0x55) < (f.iVar14))) != 0) || ((b(((b((f.fVar27) <= (66.0))) != 0) || ((b((4.0) <= (f.fVar69))) != 0))) != 0))) != 0))) != 0) || ((b((f.fVar26) <= (10.0))) != 0))) != 0) { return 3172 } else { return 3188 }
        case 3190: f.fVar76 = f32(3.0); return 3103
        case 3191: f.fVar57 = f32(1.0); return 3190
        case 3192: return 303
        case 3193: if ((b(((b(((b((f.fVar50) <= (40.0))) != 0) || ((b((f.fVar27) <= (60.0))) != 0))) != 0) || ((b(((b((3.0) <= (f.fVar78))) != 0) || ((b((DAT_0012ccb0) <= (f.fVar45))) != 0))) != 0))) != 0) { return 3192 } else { return 3191 }
        case 3194: return 217
        case 3195: f.fVar57 = f32(1.0); return 3194
        case 3196: f.fVar76 = f32(3.2); return 305
        case 3197: if ((b(((b((f.dVar38) < (3.9))) != 0) && ((b((9.0) < (f.fVar52))) != 0))) != 0) { return 3196 } else { return 3193 }
        case 3198: if ((b(((b(((b(((b((4.5) <= (f.fVar23))) != 0) || ((b((f.fVar54) <= (10.0))) != 0))) != 0) || ((b((f.fVar52) <= (8.0))) != 0))) != 0) || ((b((f.fVar80) <= (1.0))) != 0))) != 0) { return 3189 } else { return 3197 }
        case 3199: return 217
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep100(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3200: f.fVar76 = f32(f.fVar78); return 3199
        case 3201: f.fVar57 = f32(1.0); return 3200
        case 3202: if ((b(((b(((b((8.0) < (f.fVar79))) != 0) && ((b(((b((3.9) < (f.dVar75))) != 0) && ((b((10.0) < (f.fVar54))) != 0))) != 0))) != 0) && ((b(((b((f.fVar78) < (3.5))) != 0) && ((b((0x3c) < (f.iVar14))) != 0))) != 0))) != 0) { return 299 } else { return 3198 }
        case 3203: f.fVar57 = f32(1.0); return 3103
        case 3204: return 308
        case 3205: if ((b(((b(((b(((b((f.fVar74) < (0.5))) != 0) && ((b((f.fVar47) < (0.5))) != 0))) != 0) && ((b((f.fVar46) < (0.5))) != 0))) != 0) && ((b((f.fVar76) < (f.fVar78))) != 0))) != 0) { return 3204 } else { return 306 }
        case 3206: return 299
        case 3207: if ((b(((b((f.dVar42) < (DAT_0012cca0))) != 0) && ((b((DAT_0012ce40) < (f.dVar39))) != 0))) != 0) { return 3206 } else { return 3205 }
        case 3208: f.fVar76 = f32(3.5); return 3103
        case 3209: f.fVar57 = f32(0.85); return 307
        case 3210: f.fVar76 = f32(f.fVar78); return 3103
        case 3211: f.fVar57 = f32(0.85); return 3210
        case 3212: if ((b(((b(((b((0.5) <= (f.fVar74))) != 0) || ((b((0.5) <= (f.fVar46))) != 0))) != 0) || ((b((0.5) <= (f.fVar47))) != 0))) != 0) { return 3209 } else { return 308 }
        case 3213: if ((b((f.fVar51) < (1.0))) != 0) { return 3207 } else { return 3212 }
        case 3214: if ((b(((b((0x2f) < (f.iVar14))) != 0) || ((b((f.dVar75) <= (3.9))) != 0))) != 0) { return 3202 } else { return 3213 }
        case 3215: f.fVar76 = f32(f.fVar78); return 3103
        case 3216: f.fVar57 = f32(1.0); return 3215
        case 3217: f.fVar57 = f32(1.0); return 3103
        case 3218: f.fVar76 = f32(2.8); return 310
        case 3219: if ((b(((b((DAT_0012cde8) <= (f.dVar42))) != 0) || ((b((2.4) <= (readF32(f.param_1.plus(0x274))))) != 0))) != 0) { return 309 } else { return 3218 }
        case 3220: if ((b(((b(((b((f.fVar60) <= (2.0))) != 0) || ((b(((b(((b((3.5) <= (f.fVar78))) != 0) || ((b((f.fVar78) <= (2.5))) != 0))) != 0) || ((b((f.fVar45) <= (DAT_0012cdf0))) != 0))) != 0))) != 0) || ((b((f.fVar79) <= (7.5))) != 0))) != 0) { return 3214 } else { return 3219 }
        case 3221: f.fVar76 = f32(3.5); return 3103
        case 3222: f.fVar57 = f32(1.0); return 312
        case 3223: f.fVar76 = f32(f.fVar78); return 3103
        case 3224: f.fVar57 = f32(1.0); return 3223
        case 3225: if ((b(((b(((b(((b((DAT_0012cde0) <= (f.dVar42))) != 0) || ((b((DAT_0012cca0) <= (f.dVar38))) != 0))) != 0) || ((b((10.0) <= (f.fVar54))) != 0))) != 0) || ((b(((b(((b((f.dVar39) <= (0.7))) != 0) || ((b((f.fVar79) <= (7.0))) != 0))) != 0) || ((b((60.0) <= (f.fVar27))) != 0))) != 0))) != 0) { return 3222 } else { return 3224 }
        case 3226: return 217
        case 3227: f.fVar76 = f32(f.fVar78); return 3226
        case 3228: f.fVar57 = f32(0.85); return 3227
        case 3229: if ((b(((b(((b((f.fVar74) < (0.5))) != 0) && ((b((f.fVar47) < (0.5))) != 0))) != 0) && ((b(((b((3.5) < (f.fVar78))) != 0) && ((b((f.fVar46) < (0.5))) != 0))) != 0))) != 0) { return 311 } else { return 3225 }
        case 3230: f.fVar57 = f32(0.85); return 3103
        case 3231: return 312
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep101(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3232: f.fVar57 = f32(0.85); return 3231
        case 3233: if ((b((4.1) <= (f.dVar75))) != 0) { return 3232 } else { return 3230 }
        case 3234: return 311
        case 3235: if ((b(((b(((b(((b((f.fVar74) < (0.5))) != 0) && ((b((f.fVar47) < (0.5))) != 0))) != 0) && ((b((f.fVar46) < (0.5))) != 0))) != 0) && ((b((f.fVar76) < (f.fVar78))) != 0))) != 0) { return 3234 } else { return 3233 }
        case 3236: f.fVar57 = f32(1.0); return 3103
        case 3237: return 313
        case 3238: if ((b(((b(((b((f.fVar74) < (0.5))) != 0) && ((b((f.fVar47) < (0.5))) != 0))) != 0) && ((b(((b((f.fVar46) < (0.5))) != 0) && ((b(((b((1.5) < (f.fVar60))) != 0) || ((b((f.fVar76) < (f.fVar78))) != 0))) != 0))) != 0))) != 0) { return 3237 } else { return 3236 }
        case 3239: if ((b(((b(((b((DAT_0012ce38) <= (f.fVar46))) != 0) || ((b((DAT_0012ce38) <= (f.fVar74))) != 0))) != 0) || ((b((DAT_0012ce38) <= (f.fVar47))) != 0))) != 0) { return 3235 } else { return 3238 }
        case 3240: f.fVar76 = f32(3.5); return 3103
        case 3241: f.fVar57 = f32(1.0); return 3240
        case 3242: f.fVar76 = f32(f.fVar78); return 3103
        case 3243: f.fVar57 = f32(0.85); return 3242
        case 3244: if ((b(((b(((b((0.5) <= (f.fVar74))) != 0) || ((b((0.5) <= (f.fVar47))) != 0))) != 0) || ((b(((b((f.fVar78) <= (3.5))) != 0) || ((b((0.5) <= (f.fVar46))) != 0))) != 0))) != 0) { return 3241 } else { return 313 }
        case 3245: if ((b(((b(((b((DAT_0012ce48) <= (f.dVar42))) != 0) || ((b((f.dVar39) <= (1.2))) != 0))) != 0) || ((b((f.dVar75) <= (DAT_0012cca0))) != 0))) != 0) { return 3239 } else { return 3244 }
        case 3246: if ((b(((b(((b((f.dVar49) <= (-(0.35)))) != 0) || ((b((8.0) <= (f.fVar52))) != 0))) != 0) || ((b((1.0) <= (f.fVar51))) != 0))) != 0) { return 3229 } else { return 3245 }
        case 3247: if ((b(((b((f.dVar75) < (3.9))) != 0) || ((b((abs(((f.fVar68) - (f.fVar66)))) < (DAT_0012cc80))) != 0))) != 0) { return 3220 } else { return 3246 }
        case 3248: return 217
        case 3249: f.fVar57 = f32(1.2); return 3248
        case 3250: f.fVar76 = f32(f.fVar78); return 3248
        case 3251: f.fVar57 = f32(1.0); return 3250
        case 3252: return 298
        case 3253: if ((b(((b((f.fVar26) <= (8.0))) != 0) || ((b(((b(((b(((b((3.9) <= (f.fVar23))) != 0) || ((b((9.0) <= (f.fVar54))) != 0))) != 0) || ((b((f.fVar52) <= (6.0))) != 0))) != 0) || ((b(((b((f.dVar39) <= (0.85))) != 0) || ((b((f.iVar14) < (0x47))) != 0))) != 0))) != 0))) != 0) { return 3252 } else { return 3251 }
        case 3254: f.fVar76 = f32(f.fVar78); return 3248
        case 3255: f.fVar57 = f32(1.2); return 3254
        case 3256: if ((b(((b((10.0) <= (f.fVar54))) != 0) || ((b(((b((f.fVar57) <= (1.0))) != 0) || ((b((f.fVar79) <= (7.0))) != 0))) != 0))) != 0) { return 3253 } else { return 3255 }
        case 3257: if ((b(((b((f.fVar78) <= (3.0))) != 0) || ((b((f.fVar76) <= (f.fVar78))) != 0))) != 0) { return 298 } else { return 3256 }
        case 3258: f.fVar76 = f32(f.fVar78); return 3248
        case 3259: f.fVar57 = f32(1.0); return 3258
        case 3260: if ((b(((b(((b(((b((0.5) <= (f.fVar74))) != 0) || ((b((0.5) <= (f.fVar47))) != 0))) != 0) || ((b((0.5) <= (f.fVar46))) != 0))) != 0) || ((b((f.fVar78) <= (f.fVar76))) != 0))) != 0) { return 3257 } else { return 3259 }
        case 3261: return 297
        case 3262: if ((b(((b((0x47) < (f.iVar14))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(4.3); return f32(4.3) })(); return b((f.fVar79) <= (6.0)) })()) != 0))) != 0) { return 3261 } else { return 3260 }
        case 3263: f.fVar36 = f32(4.3); return 3262
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep102(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3264: return 297
        case 3265: f.fVar36 = f32(4.3); return 3264
        case 3266: if ((b((f.fVar57) <= (0.6))) != 0) { return 3265 } else { return 3263 }
        case 3267: return 295
        case 3268: if ((b(((b((4.1) < (f.dVar62))) != 0) && ((b(((b((f.dVar39) < (0.85))) != 0) && ((b((f.dVar33) < (DAT_0012cd18))) != 0))) != 0))) != 0) { return 3267 } else { return 3266 }
        case 3269: return 297
        case 3270: f.fVar36 = f32(4.7); return 3269
        case 3271: if ((b(((b((4.5) < (f.fVar23))) != 0) && ((b((f.dVar38) < (DAT_0012cf18))) != 0))) != 0) { return 3270 } else { return 3266 }
        case 3272: if ((b((f.dVar39) < (0.85))) != 0) { return 295 } else { return 3266 }
        case 3273: if ((b(((b((6.6) <= (f.dVar33))) != 0) || ((b((6.6) <= (f.dVar32))) != 0))) != 0) { return 3268 } else { return 3272 }
        case 3274: return 297
        case 3275: f.fVar36 = f32(4.2); return 3274
        case 3276: if ((b(((b(((b((9.0) < (f.fVar26))) != 0) && ((b((0.35) < (f.dVar39))) != 0))) != 0) && ((b(((b((DAT_0012cf28) < (f.dVar32))) != 0) && ((b(((b((4.5) < (f.fVar23))) != 0) && ((b((0.5) < (f.fVar57))) != 0))) != 0))) != 0))) != 0) { return 3275 } else { return 3273 }
        case 3277: return 297
        case 3278: f.fVar36 = f32(3.5); return 3277
        case 3279: if ((b(((b(((b((f.fVar23) < (4.0))) != 0) && ((b((0.75) < (f.fVar60))) != 0))) != 0) && ((b(((b((0x3c) < (f.iVar14))) != 0) && ((b(((b(((b((84.0) < (f.fVar27))) != 0) && ((b((f.dVar42) < (DAT_0012cde0))) != 0))) != 0) && ((b((8.0) < (f.fVar26))) != 0))) != 0))) != 0))) != 0) { return 3278 } else { return 3276 }
        case 3280: return 297
        case 3281: if ((b(((b(((b(((b(((b((f.dVar38) < (5.3))) != 0) && ((b((0.85) < (f.fVar57))) != 0))) != 0) && ((b((f.iVar14) < (0x4e))) != 0))) != 0) && ((b(((b((84.0) < (f.fVar27))) != 0) && ((b((f.fVar78) < (3.5))) != 0))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(3.5); return f32(3.5) })(); return b((8.0) < (f.fVar26)) })()) != 0))) != 0) { return 3280 } else { return 3279 }
        case 3282: return 297
        case 3283: f.fVar36 = f32(3.9); return 3282
        case 3284: if ((b(((b(((b((f.dVar53) < (5.1))) != 0) && ((b((f.dVar38) < (4.55))) != 0))) != 0) && ((b(((b((9.0) < (f.fVar26))) != 0) && ((b(((b((DAT_0012cc40) < (f.fVar57))) != 0) && ((b((f.iVar14) < (0x48))) != 0))) != 0))) != 0))) != 0) { return 3283 } else { return 3281 }
        case 3285: return 296
        case 3286: if ((b(((b(((b((f.dVar38) < (DAT_0012cca0))) != 0) && ((b((f.fVar78) < (3.5))) != 0))) != 0) && ((b((0.0) < (((f.fVar64) - (f.fVar29))))) != 0))) != 0) { return 3285 } else { return 294 }
        case 3287: writeF32(f.param_1.plus(0x214), f32(f.fVar76)); return 3260
        case 3288: f.fVar76 = f32(f.fVar36); return 3287
        case 3289: f.fVar36 = f32(3.5); return 297
        case 3290: if ((b(!((f.bVar8) != 0))) != 0) { return 3289 } else { return 297 }
        case 3291: f.fVar36 = f32(4.2); return 3290
        case 3292: f.bVar8 = b((b((f.dVar33) < (DAT_0012cf28))) != 0); return 3291
        case 3293: if ((b(((b((DAT_0012cf28) <= (f.dVar32))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar8 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar33)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012cf28)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 3292 } else { return 3291 }
        case 3294: f.bVar8 = b((1) != 0); return 3293
        case 3295: return 294
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep103(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3296: if ((b((3.5) <= (f.fVar78))) != 0) { return 3295 } else { return 296 }
        case 3297: if ((b((((f.fVar64) - (f.fVar29))) <= (DAT_0012cf80))) != 0) { return 3286 } else { return 3296 }
        case 3298: if ((b(((b(((b(((b((f.dVar59) < (DAT_0012cca8))) != 0) && ((b((f.dVar39) < (1.2))) != 0))) != 0) || ((b(((b(((b((f.dVar59) < (2.3))) != 0) || ((b(((b((f.fVar23) < (4.5))) != 0) && ((b((f.fVar61) < (7.0))) != 0))) != 0))) != 0) && ((b((f.fVar45) < (DAT_0012ccb0))) != 0))) != 0))) != 0) && ((b((f.dVar42) < (DAT_0012ce48))) != 0))) != 0) { return 3297 } else { return 3247 }
        case 3299: f.dVar59 = ((f.fVar61) - (f.fVar23)); return 3298
        case 3300: return 314
        case 3301: if ((b(((b(((b(((b((2.5) <= (f.fVar66))) != 0) || ((b((DAT_0012ce10) <= (f.fVar68))) != 0))) != 0) && ((b(((b((9.0) <= (f.fVar54))) != 0) || ((b((DAT_0012ce60) <= (f.dVar75))) != 0))) != 0))) != 0) && ((b(((b(((b((f.iVar14) < (0x37))) != 0) || ((b((2.5) <= (f.fVar68))) != 0))) != 0) || ((b(((b((6.0) <= (f.fVar76))) != 0) || ((b((DAT_0012cde0) <= (f.fVar66))) != 0))) != 0))) != 0))) != 0) { return 3300 } else { return 3299 }
        case 3302: f.fVar68 = f32(((f.fVar76) - (f.fVar55))); return 3301
        case 3303: f.fVar66 = f32(((f.fVar76) - (f.fVar41))); return 3302
        case 3304: if ((b((2.8) < (f.dVar75))) != 0) { return 3303 } else { return 314 }
        case 3305: f.fVar51 = f32(((f.fVar76) - (f.fVar78))); return 3304
        case 3306: f.dVar75 = f.fVar76; return 3305
        case 3307: writeF32(f.param_1.plus(0x214), f32(f.fVar76)); return 3306
        case 3308: f.fVar76 = f32(((((f.fVar78) + (f.fVar69))) * (0.5))); return 3307
        case 3309: if ((b((f.fVar76) < (f.fVar69))) != 0) { return 3308 } else { return 3306 }
        case 3310: f.fVar76 = f32(readF32(f.param_1.plus(0x214))); return 3309
        case 3311: if ((b((f.iVar20) < (2))) != 0) { return 203 } else { return 3310 }
        case 3312: f.fVar29 = f32(abs(f.fVar58)); return 3311
        case 3313: f.fVar65 = f32(((f.fVar64) + (f.fVar58))); return 3312
        case 3314: f.fVar57 = f32(((f.fVar23) - (f.fVar78))); return 3313
        case 3315: f.fVar74 = f32(((f.fVar78) - (f.fVar44))); return 3314
        case 3316: f.fVar47 = f32(((f.fVar78) - (f.fVar41))); return 3315
        case 3317: f.fVar46 = f32(((f.fVar78) - (f.fVar55))); return 3316
        case 3318: f.dVar49 = f.fVar58; return 3317
        case 3319: f.dVar38 = f.fVar23; return 3318
        case 3320: if ((b((f.param_14) < (0x240))) != 0) { return 1590 } else { return 3319 }
        case 3321: f.fVar80 = f32(((f.fVar52) - (f.fVar79))); return 3320
        case 3322: f.fVar82 = f32(((f.fVar71) - (f.fVar67))); return 3321
        case 3323: f.dVar83 = f.fVar67; return 3322
        case 3324: f.fVar70 = f32(((f.fVar79) - (f.fVar52))); return 3323
        case 3325: f.dVar62 = f.fVar69; return 3324
        case 3326: f.fVar73 = f32(abs(((f.fVar79) - (f.fVar52)))); return 3325
        case 3327: f.fVar56 = f32(abs(((f.fVar71) - (f.fVar67)))); return 3326
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep104(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3328: f.dVar48 = f.fVar64; return 3327
        case 3329: f.dVar59 = f.fVar41; return 3328
        case 3330: f.fVar37 = f32(((f.fVar35) - (f.fVar22))); return 3329
        case 3331: f.pjVar1 = f.param_1.plus(0x16c); return 3330
        case 3332: f.fVar45 = f32(((f.fVar69) - (f.fVar78))); return 3331
        case 3333: f.iVar14 = clampToInt32((f.fVar50)); return 3332
        case 3334: f.dVar33 = f.fVar52; return 3333
        case 3335: f.dVar32 = f.fVar79; return 3334
        case 3336: f.fVar72 = f32(((f.fVar24) - (f.fVar69))); return 3335
        case 3337: f.fVar58 = f32(readF32(f.param_1.plus(0x24c))); return 3336
        case 3338: f.fVar43 = f32(readF32(f.param_1.plus(0x160))); return 3337
        case 3339: f.fVar28 = f32(((f.fVar22) - (f.fVar55))); return 3338
        case 3340: f.dVar31 = f.fVar55; return 3339
        case 3341: f.fVar44 = f32(readF32(f.param_1.plus(0x164))); return 3340
        case 3342: f.fVar61 = f32(readF32(f.param_1.plus(0x230))); return 3341
        case 3343: f.fVar64 = f32(readF32(f.param_1.plus(0x248))); return 3342
        case 3344: f.fVar27 = f32(readF32(f.param_1.plus(8))); return 3343
        case 3345: f.fVar41 = f32(readF32(f.param_1.plus(4))); return 3344
        case 3346: f.fVar71 = f32(readF32(f.param_1.plus(0x140))); return 3345
        case 3347: f.fVar67 = f32(readF32(f.param_1.plus(0x158))); return 3346
        case 3348: f.fVar50 = f32(readF32(f.param_1.plus(0x18c))); return 3347
        case 3349: f.fVar26 = f32(readF32(f.param_1.plus(0x22c))); return 3348
        case 3350: f.fVar52 = f32(readF32(f.param_1.plus(0x1d4))); return 3349
        case 3351: f.fVar79 = f32(readF32(f.param_1.plus(0x1d8))); return 3350
        case 3352: f.fVar69 = f32(readF32(f.param_1.plus(0x154))); return 3351
        case 3353: f.fVar25 = f32(readF32(f.param_1.plus(0x15c))); return 3352
        case 3354: f.fVar55 = f32(f.fVar22); return 108
        case 3355: writeI32(f.param_1.plus(0x270), 0); return 3354
        case 3356: f.fVar35 = f32(f.param_7); return 3355
        case 3357: writeF32(f.param_1.plus(0x138), f32(f.param_7)); return 3356
        case 3358: if ((b((0x50) < (f.param_14))) != 0) { return 3357 } else { return 3355 }
        case 3359: writeF32(f.param_1, f32(f.fVar22)); return 3358
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep105(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3360: writeF32(f.param_1.plus(0x134), f32(f.fVar22)); return 3359
        case 3361: f.fVar22 = f32(f32(((f.dVar53) + (1.2)))); return 3360
        case 3362: if ((b((f.fVar40) <= (3.0))) != 0) { return 3361 } else { return 3360 }
        case 3363: f.fVar22 = f32(f.fVar40); return 3362
        case 3364: return 108
        case 3365: if ((b(((b((f.param_4) <= (2.5))) != 0) || ((b((readI32(f.param_1.plus(0x270))) < (6))) != 0))) != 0) { return 3364 } else { return 3363 }
        case 3366: f.fVar22 = f32(((f.fVar40) + (1.0))); return 3360
        case 3367: if ((b((f.fVar40) <= (3.0))) != 0) { return 3366 } else { return 3360 }
        case 3368: f.fVar22 = f32(f.fVar40); return 3367
        case 3369: if ((b(((b((f.param_4) <= (3.5))) != 0) || ((b((readI32(f.param_1.plus(0x270))) < (2))) != 0))) != 0) { return 3365 } else { return 3368 }
        case 3370: if ((b(((b(!((b((((f.bVar7) ^ 1)) != 0)) != 0))) != 0) && ((b((f.fVar36) < (1.5))) != 0))) != 0) { return 3369 } else { return 108 }
        case 3371: f.dVar53 = f.fVar40; return 3370
        case 3372: f.fVar36 = f32(readF32(f.param_1.plus(0x178))); return 3371
        case 3373: f.fVar35 = f32(f.fVar23); return 3372
        case 3374: f.fVar55 = f32(f.fVar23); return 3373
        case 3375: f.fVar22 = f32(f.fVar23); return 3374
        case 3376: writeF32(f.param_1.plus(0x138), f32(f.fVar23)); return 3375
        case 3377: writeF32(f.param_1.plus(0x134), f32(f.fVar23)); return 3376
        case 3378: writeF32(f.param_1, f32(f.fVar23)); return 3377
        case 3379: if ((b(((b(((b(uLt((((~(readI32(f.param_1.plus(0x148))))) &+ (f.param_14)), 0x2f))) != 0) && ((b(((b(!((b((((f.bVar7) ^ 1)) != 0)) != 0))) != 0) && ((b((0x12) < (readI32(f.param_1.plus(0x270))))) != 0))) != 0))) != 0) && ((b((4.5) < (((f.fVar57) - (readF32(f.param_1.plus(0x178))))))) != 0))) != 0) { return 3378 } else { return 3372 }
        case 3380: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) + (0.6))))); return 3379
        case 3381: if ((b(((b((0x1d) < (f.param_14))) != 0) && ((b((readF32(f.param_1.plus(0x22c))) < (((f.dVar38) + (0.6))))) != 0))) != 0) { return 3380 } else { return 3379 }
        case 3382: writeI32(f.pjVar1, 0); return 3381
        case 3383: f.iVar20 = 0; return 3382
        case 3384: if ((b(((b(((b((f.iVar21) == (0))) != 0) && ((b((((f.fVar23) + (((((readF32(f.param_1.plus(0x230))) - (f.fVar40))) - (f.fVar40))))) < (0.0))) != 0))) != 0) && ((b((11.0) < (readF32(f.param_1.plus(0x22c))))) != 0))) != 0) { return 3383 } else { return 3381 }
        case 3385: if ((b((f.iVar20) == (1))) != 0) { return 105 } else { return 3381 }
        case 3386: return 106
        case 3387: if ((b((f.iVar20) == (2))) != 0) { return 3386 } else { return 104 }
        case 3388: f.iVar20 = 2; return 3381
        case 3389: return 107
        case 3390: if ((b(((b((1.5) < (f.fVar60))) != 0) && ((b((DAT_0012cde0) < (f.dVar42))) != 0))) != 0) { return 3389 } else { return 3381 }
        case 3391: f.iVar20 = 2; return 3390
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep106(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3392: if ((b((readF32(f.param_1.plus(0x22c))) <= (11.0))) != 0) { return 3388 } else { return 3391 }
        case 3393: f.iVar20 = 2; return 3381
        case 3394: if ((b((f.iVar21) == (0))) != 0) { return 3392 } else { return 3393 }
        case 3395: writeI32(f.param_1.plus(0x208), readI32(f.param_1.plus(0x20c))); return 3381
        case 3396: f.iVar20 = 1; return 3395
        case 3397: if ((b((f.iVar19) == (0))) != 0) { return 3396 } else { return 3381 }
        case 3398: writeI32(f.pjVar1, 1); return 3397
        case 3399: f.iVar20 = 1; return 3398
        case 3400: if ((b(((b((0.3) <= (f.fVar36))) != 0) || ((b((readF32(f.param_1.plus(0x22c))) <= (11.0))) != 0))) != 0) { return 3394 } else { return 107 }
        case 3401: return 104
        case 3402: writeI32(f.pjVar1, 1); return 3401
        case 3403: f.iVar20 = 1; return 3402
        case 3404: if ((b(((b(((b((f.fVar36) < (0.5))) != 0) && ((b((10.0) < (readF32(f.param_1.plus(0x22c))))) != 0))) != 0) && ((b((f.iVar15) == (1))) != 0))) != 0) { return 3403 } else { return 3400 }
        case 3405: return 105
        case 3406: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (DAT_0012ce88))))); return 3405
        case 3407: f.iVar20 = 1; return 3406
        case 3408: return 104
        case 3409: if ((b((f.iVar15) != (0))) != 0) { return 3408 } else { return 3407 }
        case 3410: writeI32(f.pjVar1, 1); return 3409
        case 3411: f.iVar20 = 1; return 3410
        case 3412: if ((b(((b(((b(((b((f.fVar36) < (0.3))) != 0) && ((b((11.0) < (readF32(f.param_1.plus(0x22c))))) != 0))) != 0) && ((b((DAT_0012ce48) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0) || ((b(((b(((b((f.iVar21) == (0))) != 0) && ((b((11.0) < (readF32(f.param_1.plus(0x22c))))) != 0))) != 0) && ((b(((b((1.5) < (f.fVar60))) != 0) && ((b(((b((DAT_0012cde0) < (f.dVar42))) != 0) && ((b((DAT_0012cca0) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0))) != 0))) != 0) { return 3411 } else { return 3404 }
        case 3413: f.fVar36 = f32(((f.fVar23) + (((((readF32(f.param_1.plus(0x230))) - (f.fVar40))) - (f.fVar40))))); return 3412
        case 3414: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (DAT_0012ce88))))); return 106
        case 3415: if ((b((f.iVar15) == (0))) != 0) { return 3414 } else { return 106 }
        case 3416: writeI32(f.pjVar1, 2); return 3415
        case 3417: if ((b(((b(((b((f.param_14) < (0x5a1))) != 0) || ((b((1.5) <= (f.fVar55))) != 0))) != 0) || ((b((1.5) <= (readF32(f.param_1.plus(4))))) != 0))) != 0) { return 3387 } else { return 3416 }
        case 3418: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (f.dVar53))))); return 3417
        case 3419: writeI32(f.param_1.plus(0x210), 2); return 3418
        case 3420: f.iVar20 = 2; return 3419
        case 3421: if ((b(((b(((b(((b((13.0) < (f.fVar54))) != 0) && ((b((8.5) < (readF32(f.param_1.plus(0x1d8))))) != 0))) != 0) && ((b(((b((8.5) < (readF32(f.param_1.plus(0x1d4))))) != 0) && ((b(((b(((b(((b((f.fVar23) < (DAT_0012cf90))) != 0) && ((b((f.fVar78) < (3.0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x18c))) < (48.0))) != 0))) != 0) && ((b(((b((f.iVar15) == (0))) != 0) && ((b((readF32(f.param_1.plus(0x230))) < (10.5))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b((48.0) < (readF32(f.param_1.plus(8))))) != 0) && ((b((readF32(f.param_1.plus(0x274))) < (2.5))) != 0))) != 0))) != 0) { return 3420 } else { return 3417 }
        case 3422: f.dVar53 = DAT_0012ce88; return 3421
        case 3423: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (DAT_0012ce88))))); return 3422
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep107(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3424: f.iVar20 = 2; return 3423
        case 3425: if ((b((f.iVar15) == (0))) != 0) { return 3424 } else { return 3422 }
        case 3426: writeI32(f.pjVar1, 2); return 3425
        case 3427: f.iVar20 = 2; return 3426
        case 3428: if ((b(((b(((b((11.0) < (f.fVar54))) != 0) && ((b((8.0) < (readF32(f.param_1.plus(0x1d8))))) != 0))) != 0) && ((b(((b(((b((8.0) < (readF32(f.param_1.plus(0x1d4))))) != 0) && ((b(((b(((b((f.fVar23) < (5.0))) != 0) && ((b((f.dVar42) < (DAT_0012ce10))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x18c))) < (48.0))) != 0))) != 0))) != 0) && ((b(((b(((b((f.fVar55) < (DAT_0012ce18))) != 0) && ((b((readF32(f.param_1.plus(4))) < (DAT_0012ce18))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x164))) < (DAT_0012ce18))) != 0))) != 0))) != 0))) != 0) { return 3427 } else { return 3422 }
        case 3429: f.fVar54 = f32(readF32(f.param_1.plus(0x150))); return 3428
        case 3430: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (f.dVar53))))); return 3429
        case 3431: writeI32(f.param_1.plus(0x210), 2); return 3430
        case 3432: f.iVar20 = 2; return 3431
        case 3433: if ((b(((b(((b(((b((f.fVar54) < (1.2))) != 0) && ((b((f.fVar23) < (5.0))) != 0))) != 0) && ((b((((readF32(f.param_1.plus(0x230))) - (f.fVar23))) < (2.5))) != 0))) != 0) && ((b(((b(((b((readF32(f.param_1.plus(0x274))) < (2.0))) != 0) && ((b((readF32(f.param_1.plus(0x18c))) < (60.0))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1d8))) < (6.5))) != 0) && ((b((f.iVar15) == (0))) != 0))) != 0))) != 0))) != 0) { return 3432 } else { return 3429 }
        case 3434: f.dVar53 = DAT_0012ce88; return 3433
        case 3435: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (f.dVar53))))); return 3434
        case 3436: writeI32(f.param_1.plus(0x210), 2); return 3435
        case 3437: f.iVar20 = 2; return 3436
        case 3438: writeI32(f.pjVar1, 1); return 3434
        case 3439: f.iVar20 = 1; return 3438
        case 3440: if ((b(((b((42.0) <= (readF32(f.param_1.plus(8))))) != 0) || ((b(((b((54.0) <= (readF32(f.param_1.plus(0x18c))))) != 0) && ((b((f.dVar42) <= (3.9))) != 0))) != 0))) != 0) { return 3437 } else { return 3439 }
        case 3441: if ((b(((b(((b(((b(((b((f.fVar54) < (1.0))) != 0) && ((b((5.0) < (f.fVar23))) != 0))) != 0) && ((b((((readF32(f.param_1.plus(0x230))) - (f.fVar23))) < (DAT_0012ce18))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x274))) < (4.0))) != 0) && ((b((readF32(f.param_1.plus(0x18c))) < (66.0))) != 0))) != 0))) != 0) && ((b(((b((f.iVar15) == (0))) != 0) && ((b((10.0) < (readF32(f.param_1.plus(0x150))))) != 0))) != 0))) != 0) { return 3440 } else { return 3434 }
        case 3442: f.dVar53 = DAT_0012ce88; return 3441
        case 3443: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (DAT_0012ce88))))); return 3442
        case 3444: f.iVar20 = 2; return 3443
        case 3445: if ((b(((b((readF32(f.param_1.plus(0x18c))) <= (48.0))) != 0) || ((b((f.dVar39) <= (1.2))) != 0))) != 0) { return 3444 } else { return 3442 }
        case 3446: writeI32(f.pjVar1, 2); return 3445
        case 3447: f.iVar20 = 2; return 3446
        case 3448: if ((b(((b(((b(((b(((b((5.5) < (f.fVar23))) != 0) && ((b((f.fVar54) < (1.5))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x274))) < (DAT_0012cde0))) != 0))) != 0) && ((b(((b((54.0) < (readF32(f.param_1.plus(0x18c))))) != 0) && ((b((10.0) < (readF32(f.param_1.plus(0x150))))) != 0))) != 0))) != 0) && ((b(((b((((f.fVar54) + (1.0))) < (((readF32(f.param_1.plus(0x230))) - (f.fVar40))))) != 0) && ((b((readF32(f.param_1.plus(0x1d4))) < (DAT_0012cd18))) != 0))) != 0))) != 0) { return 3447 } else { return 3442 }
        case 3449: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (f.dVar53))))); return 3448
        case 3450: writeI32(f.param_1.plus(0x210), 2); return 3449
        case 3451: f.iVar20 = 2; return 3450
        case 3452: if ((b(((b(((b(((b(((b((f.fVar54) < (1.0))) != 0) && ((b((readF32(f.param_1.plus(0x274))) < (DAT_0012ce18))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(8))) < (48.0))) != 0) && ((b(((b((60.0) < (readF32(f.param_1.plus(0x18c))))) != 0) && ((b((5.3) < (f.fVar23))) != 0))) != 0))) != 0))) != 0) && ((b((f.fVar78) < (3.0))) != 0))) != 0) && ((b((f.iVar15) == (0))) != 0))) != 0) { return 3451 } else { return 3448 }
        case 3453: f.dVar53 = DAT_0012ce88; return 3452
        case 3454: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (DAT_0012ce88))))); return 3453
        case 3455: f.iVar20 = 2; return 3454
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep108(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3456: if ((b((f.iVar15) == (0))) != 0) { return 3455 } else { return 3453 }
        case 3457: writeI32(f.pjVar1, 2); return 3456
        case 3458: f.iVar20 = 2; return 3457
        case 3459: if ((b(((b(((b((f.fVar54) < (2.0))) != 0) && ((b((5.5) < (f.fVar23))) != 0))) != 0) && ((b(((b(((b((((f.fVar54) + (1.0))) < (((readF32(f.param_1.plus(0x230))) - (f.fVar40))))) != 0) && ((b(((b(((b((readF32(f.param_1.plus(0x274))) < (3.3))) != 0) && ((b((readF32(f.param_1.plus(0x18c))) < (54.0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1d8))) < (9.0))) != 0))) != 0))) != 0) && ((b((f.dVar39) <= (DAT_0012ce40))) != 0))) != 0))) != 0) { return 3458 } else { return 3453 }
        case 3460: f.fVar54 = f32(((f.fVar40) - (f.fVar23))); return 3459
        case 3461: f.fVar23 = f32(readF32(f.param_1.plus(0x234))); return 3460
        case 3462: writeI32(f.pjVar1, f.iVar20); return 103
        case 3463: f.iVar20 = 2; return 98
        case 3464: return 86
        case 3465: if ((b(((b((9.0) <= (f.fVar37))) != 0) || ((b((9.0) <= (readF32(f.param_1.plus(0x1d8))))) != 0))) != 0) { return 3464 } else { return 97 }
        case 3466: return 100
        case 3467: writeI32(f.pjVar1, 1); return 3466
        case 3468: if ((b(((b(((b((0.3) <= (f.dVar33))) != 0) || ((b((f.dVar32) <= (DAT_0012cf00))) != 0))) != 0) || ((b((DAT_0012cf60) <= (f.fVar67))) != 0))) != 0) { return 3467 } else { return 3465 }
        case 3469: return 100
        case 3470: writeI32(f.pjVar1, 1); return 3469
        case 3471: writeI32(f.pjVar1, 1); return 3469
        case 3472: return 99
        case 3473: return 102
        case 3474: if ((b(((b(((b((f.dVar32) <= (0.3))) != 0) || ((b((DAT_0012cfe8) <= (f.fVar67))) != 0))) != 0) && ((b((f.dVar59) <= (DAT_0012cf90))) != 0))) != 0) { return 3473 } else { return 3472 }
        case 3475: return 93
        case 3476: if ((b(((b((DAT_0012cfe0) < (f.dVar33))) != 0) && ((b((f.dVar32) < (DAT_0012cfd8))) != 0))) != 0) { return 3475 } else { return 3474 }
        case 3477: if ((b((((readF32(f.param_1.plus(0x1d8))) - (f.fVar25))) <= (1.2))) != 0) { return 3476 } else { return 3471 }
        case 3478: if ((b((f.iVar15) == (1))) != 0) { return 3470 } else { return 3477 }
        case 3479: if ((b(((b(((b(((b((0x240) < (f.iVar2))) != 0) && ((b((f.fVar37) < (8.0))) != 0))) != 0) && ((b((0x240) < (f.param_14))) != 0))) != 0) && ((b((2.0) < (f.fVar41))) != 0))) != 0) { return 3478 } else { return 3468 }
        case 3480: return 100
        case 3481: writeI32(f.pjVar1, 1); return 3480
        case 3482: return 87
        case 3483: if ((b(((b((f.dVar33) < (DAT_0012cfc8))) != 0) && ((b((DAT_0012cf70) < (f.dVar32))) != 0))) != 0) { return 3482 } else { return 96 }
        case 3484: return 96
        case 3485: if ((b((f.iVar15) == (1))) != 0) { return 3484 } else { return 94 }
        case 3486: return 100
        case 3487: f.iVar14 = readI32(f.param_1.plus(0x228)); return 3486
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep109(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3488: return 103
        case 3489: if ((b((f.iVar20) != (1))) != 0) { return 3488 } else { return 3487 }
        case 3490: return 99
        case 3491: if ((b(((b(((b((0x240) < (f.param_14))) != 0) && ((b((f.fVar37) < (5.5))) != 0))) != 0) && ((b(((b((10.0) < (f.fVar69))) != 0) && ((b(((b((f.dVar48) < (DAT_0012cc88))) != 0) && ((b((84.0) < (readF32(f.param_1.plus(8))))) != 0))) != 0))) != 0))) != 0) { return 3490 } else { return 93 }
        case 3492: return 102
        case 3493: if ((b(((b(((b(((b((f.dVar33) < (DAT_0012cf50))) != 0) && ((b((DAT_0012cfc0) < (f.dVar32))) != 0))) != 0) && ((b((f.fVar67) < (DAT_0012cc78))) != 0))) != 0) && ((b((f.fVar37) < (6.0))) != 0))) != 0) { return 3492 } else { return 93 }
        case 3494: return 99
        case 3495: if ((b(((b((f.dVar33) < (DAT_0012cf50))) != 0) && ((b((DAT_0012cf48) < (f.dVar32))) != 0))) != 0) { return 3494 } else { return 3493 }
        case 3496: if ((b(((b(((b((4.1) <= (f.dVar59))) != 0) || ((b(((b((DAT_0012ce20) <= (f.dVar42))) != 0) || ((b((f.fVar27) <= (DAT_0012ce38))) != 0))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x18c))) <= (66.0))) != 0) || ((b(((b((DAT_0012cca0) <= (f.dVar42))) != 0) || ((b(((b((f.fVar25) <= (7.0))) != 0) && ((b((f.fVar26) <= (DAT_0012cdf0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 3495 } else { return 93 }
        case 3497: if ((b(((b(((b((5.0) <= (f.fVar37))) != 0) || ((b((f.param_14) < (0x241))) != 0))) != 0) || ((b((f.fVar69) <= (7.0))) != 0))) != 0) { return 3491 } else { return 3496 }
        case 3498: return 94
        case 3499: return 96
        case 3500: if ((b((0) < (f.iVar15))) != 0) { return 3499 } else { return 3498 }
        case 3501: return 100
        case 3502: writeI32(f.pjVar1, 1); return 3501
        case 3503: if ((b(((b(((b((84.0) < (f.fVar54))) != 0) && ((b(((b((DAT_0012ce88) < (f.fVar27))) != 0) || ((b((DAT_0012cc40) < (((f.fVar25) - (readF32(f.param_1.plus(0x1d8))))))) != 0))) != 0))) != 0) && ((b((f.dVar42) < (3.9))) != 0))) != 0) { return 3502 } else { return 3500 }
        case 3504: if ((b(((b(((b(((b((108.0) < (f.fVar54))) != 0) || ((b(((b((72.0) < (f.fVar54))) != 0) && ((b(((f.bVar8) != 0) || ((b((readF32(f.param_1.plus(0x1d8))) < (7.0))) != 0))) != 0))) != 0))) != 0) && ((b((7.5) < (f.fVar69))) != 0))) != 0) && ((b(((b(((b(((b((f.fVar69) < (10.0))) != 0) && ((b((4.5) < (f.fVar37))) != 0))) != 0) && ((b((f.dVar59) < (DAT_0012cf18))) != 0))) != 0) && ((b(((b((f.fVar60) < (2.0))) != 0) && ((b((f.fVar27) < (1.5))) != 0))) != 0))) != 0))) != 0) { return 3503 } else { return 3497 }
        case 3505: f.fVar54 = f32(readF32(f.param_1.plus(8))); return 3504
        case 3506: if ((b((0x240) < (f.param_14))) != 0) { return 3505 } else { return 93 }
        case 3507: return 90
        case 3508: if ((b(((b((0.3) < (f.dVar62))) != 0) && ((b(((b(((b((0) < (f.iVar14))) != 0) && ((b((f.fVar37) < (4.5))) != 0))) != 0) && ((b((7.0) < (f.fVar69))) != 0))) != 0))) != 0) { return 3507 } else { return 91 }
        case 3509: return 93
        case 3510: return 92
        case 3511: if ((b((f.dVar33) < (DAT_0012cfc8))) != 0) { return 3510 } else { return 3509 }
        case 3512: return 99
        case 3513: return 102
        case 3514: if ((b(((b(((b((f.dVar33) <= (DAT_0012cfc8))) != 0) && ((b((f.iVar15) == (0))) != 0))) != 0) || ((b(((b((DAT_0012cf70) <= (f.dVar32))) != 0) && ((b((f.fVar37) < (6.0))) != 0))) != 0))) != 0) { return 3513 } else { return 3512 }
        case 3515: if ((b((54.0) < (readF32(f.param_1.plus(0x18c))))) != 0) { return 3514 } else { return 3511 }
        case 3516: if ((b((4.3) <= (f.dVar59))) != 0) { return 3515 } else { return 3509 }
        case 3517: if ((b(((b((0) < (f.iVar14))) != 0) && ((b((0.3) < (f.dVar62))) != 0))) != 0) { return 90 } else { return 91 }
        case 3518: if ((b(((b((5.1) <= (f.dVar59))) != 0) || ((b((f.fVar69) <= (6.5))) != 0))) != 0) { return 3508 } else { return 3517 }
        case 3519: f.bVar8 = b((1) != 0); return 89
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep110(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3520: return 88
        case 3521: writeI32(f.param_1.plus(0x210), 2); return 3520
        case 3522: writeF32(f.param_1.plus(0x208), f32(f32(((f.fVar54) * (f.dVar53))))); return 3521
        case 3523: f.dVar53 = DAT_0012ce88; return 3522
        case 3524: f.fVar54 = f32(readF32(f.param_1.plus(0x20c))); return 3523
        case 3525: return 87
        case 3526: if ((b(((b(((b((3.5) <= (f.fVar37))) != 0) || ((b((6.0) <= (readF32(f.param_1.plus(0x1d8))))) != 0))) != 0) || ((b((8.0) <= (readF32(f.param_1.plus(0x22c))))) != 0))) != 0) { return 3525 } else { return 3524 }
        case 3527: f.dVar53 = 0.95; return 3522
        case 3528: f.fVar54 = f32(readF32(f.param_1.plus(0x20c))); return 3527
        case 3529: if ((b(((b((5.0) <= (f.fVar37))) != 0) || ((b((readF32(f.param_1.plus(0x22c))) <= (10.0))) != 0))) != 0) { return 3526 } else { return 3528 }
        case 3530: return 96
        case 3531: if ((b(((b(((b(((b((DAT_0012cfd0) < (f.dVar53))) != 0) && ((b((8.0) < (f.fVar40))) != 0))) != 0) && ((b((f.dVar62) < (DAT_0012cc40))) != 0))) != 0) || ((b(((b((f.dVar32) < (-(0.35)))) != 0) || ((b((6.0) < (f.fVar37))) != 0))) != 0))) != 0) { return 3530 } else { return 3529 }
        case 3532: return 99
        case 3533: if ((b((f.iVar15) == (1))) != 0) { return 3532 } else { return 3531 }
        case 3534: return 89
        case 3535: if ((b(((b((f.dVar62) <= (0.3))) != 0) || ((b((readF32(f.param_1.plus(0x18c))) <= (48.0))) != 0))) != 0) { return 3534 } else { return 3533 }
        case 3536: f.bVar8 = b((1) != 0); return 3535
        case 3537: if ((b((DAT_0012cca8) < (f.fVar41))) != 0) { return 3536 } else { return 3519 }
        case 3538: return 99
        case 3539: if ((b((DAT_0012cf70) < (f.dVar32))) != 0) { return 3538 } else { return 93 }
        case 3540: return 93
        case 3541: if ((b((DAT_0012cfc8) <= (f.dVar33))) != 0) { return 3540 } else { return 92 }
        case 3542: if ((b(((b(((b((f.dVar62) <= (0.3))) != 0) || ((b((f.dVar42) <= (DAT_0012ce00))) != 0))) != 0) || ((b(((b((f.fVar28) <= (0.3))) != 0) || ((b((((readF32(f.param_1.plus(0x164))) - (f.fVar71))) <= (0.3))) != 0))) != 0))) != 0) { return 3537 } else { return 3541 }
        case 3543: if ((b(((b(((b(((b((3.5) <= (f.fVar78))) != 0) || ((b((f.dVar62) <= (DAT_0012cdc8))) != 0))) != 0) || ((b(((b((8.0) <= (f.fVar25))) != 0) || ((b(((b(((b((readF32(f.param_1.plus(0x18c))) <= (60.0))) != 0) || ((b((5.0) <= (f.fVar37))) != 0))) != 0) || ((b((f.fVar36) <= (DAT_0012cde0))) != 0))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x21c))) <= (f.fVar54))) != 0))) != 0) { return 3542 } else { return 3485 }
        case 3544: return 95
        case 3545: if ((b(((b((DAT_0012cfd8) < (f.dVar32))) != 0) && ((b((f.fVar67) < (DAT_0012cc78))) != 0))) != 0) { return 3544 } else { return 96 }
        case 3546: return 87
        case 3547: if ((b((f.fVar37) < (6.0))) != 0) { return 3546 } else { return 96 }
        case 3548: if ((b((DAT_0012cfd8) < (f.dVar32))) != 0) { return 95 } else { return 96 }
        case 3549: if ((b((f.dVar32) <= (-(0.3)))) != 0) { return 3545 } else { return 3548 }
        case 3550: if ((b(((b((f.dVar33) < (0.3))) != 0) && ((b((f.dVar48) < (DAT_0012cfa8))) != 0))) != 0) { return 3549 } else { return 96 }
        case 3551: return 87
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep111(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3552: if ((b((f.dVar39) <= (DAT_0012cdf0))) != 0) { return 3551 } else { return 96 }
        case 3553: if ((b(((b((f.dVar32) < (-(0.3)))) != 0) || ((b(((b((0.3) < (f.dVar33))) != 0) || ((b((f.iVar15) == (1))) != 0))) != 0))) != 0) { return 3550 } else { return 3552 }
        case 3554: if ((b(((b(((b(((b(((b((f.fVar28) <= (0.0))) != 0) || ((b((f.dVar62) <= (DAT_0012cc98))) != 0))) != 0) || ((b((8.0) <= (f.fVar25))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x18c))) <= (54.0))) != 0) || ((b((f.fVar36) <= (DAT_0012cde0))) != 0))) != 0))) != 0) || ((b((((readF32(f.param_1.plus(0x164))) - (f.fVar71))) <= (DAT_0012cdc8))) != 0))) != 0) { return 3543 } else { return 3553 }
        case 3555: return 89
        case 3556: f.bVar8 = b((0) != 0); return 3555
        case 3557: if ((b((f.iVar14) < (1))) != 0) { return 3556 } else { return 3554 }
        case 3558: return 103
        case 3559: f.iVar20 = 2; return 3558
        case 3560: writeI32(f.pjVar1, 2); return 88
        case 3561: return 96
        case 3562: if ((b(((b((6.0) < (f.fVar37))) != 0) || ((b((f.iVar15) == (1))) != 0))) != 0) { return 3561 } else { return 87 }
        case 3563: if ((b(((b(((b(((b((0.15) < (f.fVar28))) != 0) && ((b((f.dVar31) < (8.1))) != 0))) != 0) && ((b((0.15) < (((f.fVar78) - (readF32(f.param_1.plus(0x164))))))) != 0))) != 0) && ((b(((b(((b(((b((DAT_0012cde0) < (f.dVar42))) != 0) && ((b((readF32(f.param_1.plus(0x1d8))) < (8.5))) != 0))) != 0) && ((b(((b((0.15) < (((readF32(f.param_1.plus(0x164))) - (f.fVar71))))) != 0) && ((b(((b((0.3) < (f.dVar62))) != 0) && ((b((0) < (f.iVar14))) != 0))) != 0))) != 0))) != 0) && ((b((48.0) < (readF32(f.param_1.plus(0x18c))))) != 0))) != 0))) != 0) { return 3562 } else { return 3557 }
        case 3564: f.fVar28 = f32(((f.fVar78) - (f.fVar71))); return 3563
        case 3565: return 91
        case 3566: f.bVar8 = b((0) != 0); return 3565
        case 3567: if ((b((f.iVar2) < (0x241))) != 0) { return 3566 } else { return 3564 }
        case 3568: if ((b(((b(((b((f.iVar2) < (0x241))) != 0) || ((b((f.dVar62) <= (DAT_0012cc40))) != 0))) != 0) && ((b(((b((f.param_14) < (0x241))) != 0) || ((b((-(2.0)) <= (f.fVar41))) != 0))) != 0))) != 0) { return 3567 } else { return 3479 }
        case 3569: return 99
        case 3570: return 93
        case 3571: if ((b((f.dVar32) < (-(0.35)))) != 0) { return 3570 } else { return 3569 }
        case 3572: return 100
        case 3573: writeI32(f.pjVar1, 1); return 3572
        case 3574: return 97
        case 3575: if ((b((DAT_0012cfc0) <= (f.dVar32))) != 0) { return 3574 } else { return 86 }
        case 3576: if ((b((((readF32(f.param_1.plus(0x1d8))) - (f.fVar25))) <= (DAT_0012cc40))) != 0) { return 3575 } else { return 3569 }
        case 3577: if ((b(((b(((b((DAT_0012cf68) <= (f.fVar67))) != 0) && ((b(((b((0.3) <= (f.dVar33))) != 0) && ((b(((b((5.5) <= (f.fVar37))) != 0) || ((b((f.fVar69) <= (9.2))) != 0))) != 0))) != 0))) != 0) || ((b((f.dVar32) <= (-(0.35)))) != 0))) != 0) { return 3571 } else { return 3576 }
        case 3578: if ((b(((b(((b((f.dVar33) < (0.35))) != 0) && ((b((0x7e0) < (f.param_14))) != 0))) != 0) && ((b(((b((0x120) < (f.iVar2))) != 0) && ((b(((b((0.15) < (f.dVar62))) != 0) && ((b((f.fVar67) < (DAT_0012cc78))) != 0))) != 0))) != 0))) != 0) { return 3577 } else { return 3568 }
        case 3579: f.fVar67 = f32(((f.fVar67) + (f.fVar28))); return 3578
        case 3580: f.iVar20 = 1; return 103
        case 3581: return 98
        case 3582: f.iVar20 = 1; return 3581
        case 3583: return 97
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep112(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3584: if ((b(((b((f.iVar15) != (1))) != 0) && ((b(((b(((b(((b(((b((readF32(f.param_1.plus(0x1d8))) < (9.0))) != 0) && ((b((((readF32(f.param_1.plus(0x1d8))) - (readF32(f.param_1.plus(0x1d4))))) < (1.5))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x234))) < (9.0))) != 0))) != 0) && ((b(((b((DAT_0012cf70) <= (readF32(f.param_1.plus(0x24c))))) != 0) || ((b((DAT_0012cf80) <= (((readF32(f.param_1.plus(0x248))) - (abs(readF32(f.param_1.plus(0x24c)))))))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x234))) <= (5.8))) != 0))) != 0))) != 0) { return 3583 } else { return 3582 }
        case 3585: if ((b(((b(((b((DAT_0012cc98) < (((f.fVar78) - (readF32(f.param_1.plus(4))))))) != 0) && ((b((60.0) < (readF32(f.param_1.plus(0x18c))))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1d4))) < (8.0))) != 0) && ((b(((b((DAT_0012cde0) < (readF32(f.param_1.plus(0x154))))) != 0) && ((b((DAT_0012cc98) < (((readF32(f.param_1.plus(0x164))) - (readF32(f.param_1.plus(4))))))) != 0))) != 0))) != 0))) != 0) { return 3584 } else { return 3580 }
        case 3586: if ((b(((b(((b((0) < (f.iVar14))) != 0) && ((b((0x240) < (((f.param_14) &- (f.iVar14))))) != 0))) != 0) && ((b((0.5) < (f.fVar23))) != 0))) != 0) { return 3585 } else { return 103 }
        case 3587: f.iVar20 = 1; return 3586
        case 3588: writeI32(f.pjVar1, 1); return 100
        case 3589: return 103
        case 3590: writeI32(f.pjVar1, 2); return 3589
        case 3591: f.iVar20 = 2; return 3590
        case 3592: return 83
        case 3593: if ((b(((b((f.dVar32) <= (DAT_0012cfc0))) != 0) || ((b((6.0) <= (f.fVar37))) != 0))) != 0) { return 3592 } else { return 3591 }
        case 3594: return 100
        case 3595: writeI32(f.pjVar1, 1); return 3594
        case 3596: if ((b((f.iVar15) != (0))) != 0) { return 3595 } else { return 3593 }
        case 3597: if ((b((f.fVar69) <= (10.0))) != 0) { return 3596 } else { return 99 }
        case 3598: return 93
        case 3599: if ((b(((b((0.3) <= (f.dVar33))) != 0) && ((b((f.dVar32) <= (-(0.3)))) != 0))) != 0) { return 3598 } else { return 3597 }
        case 3600: if ((b(((b(((b(((b((f.fVar41) <= (2.4))) != 0) || ((b((9.0) <= (readF32(f.param_1.plus(0x1d8))))) != 0))) != 0) || ((b((8.5) <= (f.fVar25))) != 0))) != 0) || ((b((((f.fVar40) - (f.fVar37))) <= (DAT_0012ccb8))) != 0))) != 0) { return 3579 } else { return 3599 }
        case 3601: f.fVar41 = f32(((((f.fVar69) - (f.fVar40))) / (((f.fVar40) - (f.fVar37))))); return 3600
        case 3602: f.fVar69 = f32(readF32(f.param_1.plus(0x230))); return 3601
        case 3603: return 93
        case 3604: if ((b(((b(((b(((b((f.dVar59) < (4.8))) != 0) && ((b(((b((f.fVar78) < (3.5))) != 0) && ((b((1.2) < (f.fVar27))) != 0))) != 0))) != 0) && ((b((8.5) < (f.fVar25))) != 0))) != 0) && ((b((6.5) < (readF32(f.param_1.plus(0x230))))) != 0))) != 0) { return 3603 } else { return 3602 }
        case 3605: f.fVar27 = f32(((f.fVar37) - (f.fVar78))); return 3604
        case 3606: f.dVar59 = f.fVar37; return 3605
        case 3607: f.fVar37 = f32(readF32(f.param_1.plus(0x234))); return 3606
        case 3608: return 99
        case 3609: if ((b(((b(((b(((b((0x240) < (f.iVar2))) != 0) && ((b((0.15) < (f.dVar62))) != 0))) != 0) && ((b((-(0.3)) < (f.dVar32))) != 0))) != 0) && ((b(((b((f.iVar20) == (0))) != 0) && ((b((f.fVar54) < (readF32(f.param_1.plus(0x21c))))) != 0))) != 0))) != 0) { return 3608 } else { return 3607 }
        case 3610: f.dVar62 = f.fVar23; return 3609
        case 3611: f.iVar2 = ((f.param_14) &- (f.iVar14)); return 3610
        case 3612: return 103
        case 3613: writeI32(f.pjVar1, 0); return 3612
        case 3614: f.iVar20 = 0; return 3613
        case 3615: return 100
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep113(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3616: writeI32(f.pjVar1, 1); return 3615
        case 3617: return 99
        case 3618: return 102
        case 3619: if ((b(((b((f.fVar54) <= (6.0))) != 0) && ((b((8.0) <= (readF32(f.param_1.plus(0x150))))) != 0))) != 0) { return 3618 } else { return 3617 }
        case 3620: return 93
        case 3621: if ((b(((b((DAT_0012cff8) <= (f.dVar33))) != 0) || ((b((f.dVar48) <= (DAT_0012cf80))) != 0))) != 0) { return 3620 } else { return 3619 }
        case 3622: if ((b(((b(((b((0.3) <= (f.dVar33))) != 0) && ((b((f.dVar48) <= (DAT_0012cf80))) != 0))) != 0) || ((b((6.0) <= (f.fVar54))) != 0))) != 0) { return 3621 } else { return 85 }
        case 3623: return 100
        case 3624: writeI32(f.pjVar1, 1); return 3623
        case 3625: writeI32(f.pjVar1, 1); return 3623
        case 3626: return 103
        case 3627: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (f.dVar62))))); return 3626
        case 3628: writeI32(f.param_1.plus(0x210), 2); return 3627
        case 3629: f.iVar20 = 2; return 3628
        case 3630: return 97
        case 3631: if ((b(((b(((b((4.3) < (f.dVar53))) != 0) && ((b((readF32(f.param_1.plus(0x230))) < (6.5))) != 0))) != 0) || ((b((((((readF32(f.param_1.plus(0x230))) - (((f.fVar40) + (f.fVar40))))) - (f.fVar54))) < (DAT_0012cdc0))) != 0))) != 0) { return 3630 } else { return 3629 }
        case 3632: return 86
        case 3633: if ((b(((b((readF32(f.param_1.plus(0x18c))) < (60.0))) != 0) && ((b(((b(((b((3.9) < (f.dVar42))) != 0) && ((b((DAT_0012cf18) < (f.dVar53))) != 0))) != 0) || ((b(((b((3.0) < (f.fVar78))) != 0) && ((b((f.dVar42) < (3.9))) != 0))) != 0))) != 0))) != 0) { return 3632 } else { return 3631 }
        case 3634: if ((b(((b(((b((f.dVar39) <= (DAT_0012cc80))) != 0) || ((b((f.dVar42) <= (DAT_0012cde0))) != 0))) != 0) || ((b((DAT_0012cca0) <= (f.dVar42))) != 0))) != 0) { return 3633 } else { return 3625 }
        case 3635: if ((b(((b((f.dVar48) < (DAT_0012cdd8))) != 0) || ((b(((b(((b((f.dVar33) < (DAT_0012d000))) != 0) && ((b((f.dVar32) < (DAT_0012cc90))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x150))) < (9.5))) != 0))) != 0))) != 0) { return 3624 } else { return 3634 }
        case 3636: if ((b(((b(((b((DAT_0012ccb8) < (f.dVar39))) != 0) && ((b((f.dVar53) < (5.8))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x18c))) < (84.0))) != 0))) != 0) { return 3635 } else { return 3622 }
        case 3637: if ((b(((b(((b((DAT_0012cff0) <= (f.dVar48))) != 0) || ((b((f.dVar33) <= (DAT_0012cf78))) != 0))) != 0) || ((b(((b((f.fVar25) <= (6.5))) != 0) || ((b((4.5) <= (f.fVar54))) != 0))) != 0))) != 0) { return 3636 } else { return 85 }
        case 3638: if ((b(((b((f.dVar53) <= (5.3))) != 0) || ((b((7.5) <= (readF32(f.param_1.plus(0x230))))) != 0))) != 0) { return 3637 } else { return 3614 }
        case 3639: f.dVar53 = f.fVar54; return 3638
        case 3640: f.fVar54 = f32(readF32(f.param_1.plus(0x234))); return 3639
        case 3641: if ((b(((b((0.0) < (((f.fVar67) - (f.fVar27))))) != 0) && ((b((f.fVar27) < (0.3))) != 0))) != 0) { return 3640 } else { return 3611 }
        case 3642: return 102
        case 3643: return 99
        case 3644: if ((b(((b(((b((f.dVar32) <= (DAT_0012cf70))) != 0) && ((b((0.3) <= (f.fVar26))) != 0))) != 0) || ((b((DAT_0012cf90) <= (readF32(f.param_1.plus(0x234))))) != 0))) != 0) { return 3643 } else { return 3642 }
        case 3645: if ((b(((b(((b((f.dVar33) < (DAT_0012cf88))) != 0) && ((b((DAT_0012cfb8) < (((f.fVar27) - (f.fVar67))))) != 0))) != 0) && ((b((DAT_0012ced0) < (f.dVar32))) != 0))) != 0) { return 3644 } else { return 3641 }
        case 3646: writeI32(f.pjVar1, 2); return 103
        case 3647: f.iVar20 = 2; return 3646
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep114(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3648: return 100
        case 3649: writeI32(f.pjVar1, 1); return 3648
        case 3650: if ((b(((b((9.0) < (f.fVar25))) != 0) && ((b((9.0) < (readF32(f.param_1.plus(0x1d8))))) != 0))) != 0) { return 3649 } else { return 3647 }
        case 3651: return 85
        case 3652: if ((b(((b(((b((f.dVar32) <= (DAT_0012cf48))) != 0) && ((b((0.3) <= (f.fVar26))) != 0))) != 0) || ((b((DAT_0012cf90) <= (readF32(f.param_1.plus(0x234))))) != 0))) != 0) { return 3651 } else { return 3650 }
        case 3653: if ((b(((b((f.dVar33) <= (DAT_0012cf88))) != 0) || ((b((f.dVar48) <= (DAT_0012cfb0))) != 0))) != 0) { return 3645 } else { return 3652 }
        case 3654: f.dVar32 = f.fVar28; return 3653
        case 3655: f.dVar48 = ((f.fVar67) - (f.fVar27)); return 3654
        case 3656: f.fVar26 = f32(((f.fVar36) - (f.fVar78))); return 3655
        case 3657: f.dVar33 = f.fVar67; return 3656
        case 3658: f.fVar27 = f32(abs(f.fVar28)); return 3657
        case 3659: f.fVar67 = f32(readF32(f.param_1.plus(0x248))); return 3658
        case 3660: f.fVar28 = f32(readF32(f.param_1.plus(0x24c))); return 3659
        case 3661: writeI32(f.pjVar1, 2); return 103
        case 3662: f.iVar20 = 2; return 3661
        case 3663: return 99
        case 3664: if ((b(((b(((b(((b((6.0) <= (f.fVar54))) != 0) || ((b((readF32(f.param_1.plus(0x24c))) <= (-(0.3)))) != 0))) != 0) || ((b((0.3) <= (readF32(f.param_1.plus(0x248))))) != 0))) != 0) || ((b((DAT_0012cfa8) <= (((readF32(f.param_1.plus(0x248))) - (abs(readF32(f.param_1.plus(0x24c)))))))) != 0))) != 0) { return 3663 } else { return 102 }
        case 3665: return 93
        case 3666: if ((b(((b((5.0) < (f.fVar54))) != 0) && ((b((((readF32(f.param_1.plus(0x230))) - (f.fVar54))) < (2.0))) != 0))) != 0) { return 3665 } else { return 3664 }
        case 3667: f.fVar54 = f32(readF32(f.param_1.plus(0x234))); return 3666
        case 3668: return 84
        case 3669: if ((b(((b((7.8) <= (readF32(f.param_1.plus(0x1d8))))) != 0) || ((b((1.0) <= (f.fVar60))) != 0))) != 0) { return 3668 } else { return 3667 }
        case 3670: return 84
        case 3671: if ((b((7.8) <= (f.dVar31))) != 0) { return 3670 } else { return 101 }
        case 3672: return 84
        case 3673: return 101
        case 3674: if ((b(((b(((b(((b((f.dVar31) < (7.8))) != 0) && ((b((5.5) < (f.fVar78))) != 0))) != 0) && ((b((f.fVar25) < (7.5))) != 0))) != 0) && ((b((48.0) < (readF32(f.param_1.plus(0x18c))))) != 0))) != 0) { return 3673 } else { return 3672 }
        case 3675: if ((b(((b((f.fVar23) <= (0.25))) != 0) || ((b((readF32(f.param_1.plus(0x18c))) <= (60.0))) != 0))) != 0) { return 3674 } else { return 3671 }
        case 3676: if ((b(((b((f.fVar54) <= (1.0))) != 0) || ((b((((((f.bVar8) ^ 1)) | b((((readF32(f.param_1.plus(0x21c))) + (-(0.3)))) <= (f.fVar54)))) != 0)) != 0))) != 0) { return 84 } else { return 3675 }
        case 3677: return 93
        case 3678: if ((b(((b(((b((DAT_0012ce68) < (f.dVar31))) != 0) && ((b((f.fVar78) < (3.5))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(8))) < (72.0))) != 0) && ((b((((f.fVar25) - (readF32(f.param_1.plus(0x1d8))))) < (1.0))) != 0))) != 0))) != 0) { return 3677 } else { return 3676 }
        case 3679: f.dVar31 = f.fVar25; return 3678
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep115(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3680: f.fVar25 = f32(readF32(f.param_1.plus(0x1d4))); return 3679
        case 3681: return 100
        case 3682: writeI32(f.pjVar1, 1); return 3681
        case 3683: if ((b(((b(((b((f.fVar55) < (f.fVar71))) != 0) && ((b((f.fVar71) < (readF32(f.param_1.plus(0x164))))) != 0))) != 0) || ((b((((f.fVar55) / (f.fVar78))) < (0.6))) != 0))) != 0) { return 83 } else { return 3680 }
        case 3684: f.fVar71 = f32(readF32(f.param_1.plus(4))); return 3683
        case 3685: return 86
        case 3686: return 82
        case 3687: if ((b(((b((f.fVar60) <= (3.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar54 = f32(readF32(f.param_1.plus(0x1d4))); return f32(readF32(f.param_1.plus(0x1d4))) })(); return b((f.fVar54) <= (9.0)) })()) != 0))) != 0) { return 3686 } else { return 3685 }
        case 3688: return 97
        case 3689: writeF32(f.param_1.plus(0x208), f32(((readF32(f.param_1.plus(0x20c))) * (0.95)))); return 3688
        case 3690: if ((b((readF32(f.param_1.plus(0x208))) == (readF32(f.param_1.plus(0x20c))))) != 0) { return 3689 } else { return 3688 }
        case 3691: if ((b(((b(((b((f.fVar54) <= (7.0))) != 0) || ((b((3.0) <= (f.fVar78))) != 0))) != 0) || ((b((12.0) <= (readF32(f.param_1.plus(0x150))))) != 0))) != 0) { return 3690 } else { return 3685 }
        case 3692: f.fVar54 = f32(readF32(f.param_1.plus(0x1d4))); return 82
        case 3693: if ((b((f.fVar60) <= (3.5))) != 0) { return 3692 } else { return 3685 }
        case 3694: if ((b((9.0) < (readF32(f.param_1.plus(0x1d8))))) != 0) { return 3687 } else { return 3693 }
        case 3695: return 103
        case 3696: writeI32(f.pjVar1, 0); return 3695
        case 3697: f.iVar20 = 0; return 3696
        case 3698: if ((b(((b(((b(((b((((f.param_14) &- (f.iVar14))) < (0x241))) != 0) || ((b(((b((((f.fVar78) - (f.fVar55))) <= (0.5))) != 0) || ((b((((f.fVar78) - (readF32(f.param_1.plus(4))))) <= (0.5))) != 0))) != 0))) != 0) || ((b((((f.fVar78) - (readF32(f.param_1.plus(0x164))))) <= (0.5))) != 0))) != 0) || ((b((9.5) <= (readF32(f.param_1.plus(0x230))))) != 0))) != 0) { return 3697 } else { return 3694 }
        case 3699: if ((b(((b(((b(((b((0) < (f.iVar14))) != 0) && ((b((400) < (((f.param_14) &- (f.iVar14))))) != 0))) != 0) && ((b((((f.fVar78) - (f.fVar55))) < (DAT_0012ce08))) != 0))) != 0) && ((b(((b((((f.fVar78) - (readF32(f.param_1.plus(4))))) < (DAT_0012ce08))) != 0) && ((b((((f.fVar78) - (readF32(f.param_1.plus(0x164))))) < (DAT_0012ce08))) != 0))) != 0))) != 0) { return 3698 } else { return 3684 }
        case 3700: f.dVar62 = DAT_0012ce88; return 3699
        case 3701: writeF32(f.param_1.plus(0x214), f32(f.fVar36)); return 3700
        case 3702: f.fVar36 = f32(readF32(f.param_1.plus(0x154))); return 3701
        case 3703: f.iVar14 = readI32(f.param_1.plus(0x228)); return 3702
        case 3704: return 93
        case 3705: if ((b(((b(!((f.bVar10) != 0))) != 0) || ((b((1) < (f.iVar20))) != 0))) != 0) { return 3704 } else { return 3703 }
        case 3706: return 103
        case 3707: writeI32(f.pjVar1, 2); return 3706
        case 3708: f.iVar20 = 2; return 3707
        case 3709: if ((b(((b(((b(((b(((b(((b((f.fVar60) < (1.0))) != 0) && ((b((0.35) < (f.fVar23))) != 0))) != 0) && ((b((0x120) < (((f.param_14) &- (readI32(f.param_1.plus(0x228))))))) != 0))) != 0) && ((b(((b((f.fVar54) < (readF32(f.param_1.plus(0x21c))))) != 0) && ((b((f.iVar20) == (0))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1d4))) < (7.8))) != 0))) != 0) && ((b(((b(((b((readF32(f.param_1.plus(0x1d8))) < (7.8))) != 0) && ((b((readF32(f.param_1.plus(0x234))) < (7.5))) != 0))) != 0) && ((b((((f.bVar10) & b((f.iVar15) == (0)))) != 0)) != 0))) != 0))) != 0) { return 3708 } else { return 3705 }
        case 3710: f.fVar23 = f32(((f.fVar23) - (f.fVar40))); return 3709
        case 3711: f.dVar39 = f.fVar60; return 3710
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep116(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3712: f.dVar42 = f.fVar78; return 3711
        case 3713: f.fVar60 = f32(((f.fVar24) - (f.fVar78))); return 3712
        case 3714: f.fVar78 = f32(readF32(f.param_1.plus(0x170))); return 3713
        case 3715: f.fVar24 = f32(readF32(f.param_1.plus(0x13c))); return 3714
        case 3716: f.iVar20 = 2; return 3715
        case 3717: writeI32(f.pjVar1, 1); return 3715
        case 3718: f.iVar20 = 1; return 3717
        case 3719: if ((b(((b((f.iVar15) != (1))) != 0) || ((b((3.5) <= (readF32(f.param_1.plus(0x170))))) != 0))) != 0) { return 3716 } else { return 3718 }
        case 3720: if ((b((f.iVar20) == (2))) != 0) { return 3719 } else { return 3715 }
        case 3721: f.pjVar1 = f.param_1.plus(0x210); return 3720
        case 3722: f.iVar20 = readI32(f.param_1.plus(0x210)); return 3721
        case 3723: writeI64(f.param_1.plus(0x230), Int64((0))); return 3722
        case 3724: f.bVar8 = b((0) != 0); return 3723
        case 3725: f.fVar23 = f32(readF32(f.param_1.plus(0x224))); return 3724
        case 3726: f.fVar40 = f32(readF32(f.param_1.plus(0x1a8))); return 3725
        case 3727: return 81
        case 3728: if ((b((0xc) < (f.param_14))) != 0) { return 3727 } else { return 80 }
        case 3729: writeI32(f.param_1.plus(0x200), 0); return 3728
        case 3730: writeI32(f.param_1.plus(0x204), readI32(f.param_1.plus(0x200))); return 3729
        case 3731: if ((b((readI32(f.param_1.plus(0x204))) < (readI32(f.param_1.plus(0x200))))) != 0) { return 3730 } else { return 3729 }
        case 3732: f.fVar23 = f32(f.fVar40); return 3722
        case 3733: writeI32(f.param_1.plus(0x228), f.param_14); return 3732
        case 3734: writeF32(f.param_1.plus(0x224), f32(f.fVar40)); return 3733
        case 3735: if ((b(((b((0x480) < (f.param_14))) != 0) && ((b((0.0) < (((f.fVar40) - (f.fVar23))))) != 0))) != 0) { return 3734 } else { return 3722 }
        case 3736: f.bVar8 = b((b((0x480) < (f.param_14))) != 0); return 3735
        case 3737: f.fVar23 = f32(readF32(f.param_1.plus(0x224))); return 3736
        case 3738: writeF32(f.param_1.plus(0x234), f32(((((f.fVar23) + (f.param_4))) / (f32(Double((((f.iVar20) &+ (1))))))))); return 3737
        case 3739: writeI32(f.param_1.plus(0x240), ((f.iVar20) &+ (1))); return 3738
        case 3740: writeF32(f.param_1.plus(0x244), f32(((f.fVar23) + (f.param_4)))); return 3739
        case 3741: f.fVar23 = f32(readF32(f.param_1.plus(0x244))); return 3740
        case 3742: f.iVar20 = readI32(f.param_1.plus(0x240)); return 3741
        case 3743: writeF32(f.param_1.plus(0x230), f32(((((f.fVar23) + (f.param_4))) / (f32(Double((((f.iVar20) &+ (1))))))))); return 3737
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep117(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3744: writeI32(f.param_1.plus(0x238), ((f.iVar20) &+ (1))); return 3743
        case 3745: writeF32(f.param_1.plus(0x23c), f32(((f.fVar23) + (f.param_4)))); return 3744
        case 3746: f.fVar23 = f32(readF32(f.param_1.plus(0x23c))); return 3745
        case 3747: f.iVar20 = readI32(f.param_1.plus(0x238)); return 3746
        case 3748: if ((b((f.param_4) <= (f.fVar40))) != 0) { return 3742 } else { return 3747 }
        case 3749: f.fVar40 = f32(readF32(f.param_1.plus(0x1a8))); return 3748
        case 3750: return 80
        case 3751: if ((b((f.param_14) < (0xd))) != 0) { return 3750 } else { return 81 }
        case 3752: writeI32(f.param_1.plus(0x200), ((readI32(f.param_1.plus(0x200))) &+ (1))); return 3751
        case 3753: if ((b((2.8) <= (f.dVar38))) != 0) { return 3731 } else { return 3752 }
        case 3754: f.fVar55 = f32(f.param_5); return 3753
        case 3755: writeF32(f.param_1.plus(600), f32(f.param_5)); return 3754
        case 3756: writeF32(f.param_1, f32(f.param_5)); return 3755
        case 3757: if ((b((f.param_5) < (readF32(f.param_1)))) != 0) { return 3756 } else { return 3753 }
        case 3758: f.fVar55 = f32(readF32(f.param_1)); return 3757
        case 3759: writeF32(f.param_1.plus(0x180), f32(f.param_8)); return 3758
        case 3760: writeF32(f.param_1.plus(0x184), f32(f.param_8)); return 3759
        case 3761: writeI32(f.param_1.plus(0x17c), 0); return 3760
        case 3762: writeI32(f.param_1.plus(0x1f8), f.iVar14); return 3761
        case 3763: if ((b((readI32(f.param_1.plus(0x1f8))) < (f.iVar14))) != 0) { return 3762 } else { return 3761 }
        case 3764: f.iVar14 = f.iVar20; return 3763
        case 3765: writeI32(f.param_1.plus(0x188), f.iVar20); return 3764
        case 3766: if ((b((readI32(f.param_1.plus(0x188))) < (f.iVar20))) != 0) { return 3765 } else { return 3763 }
        case 3767: f.iVar14 = readI32(f.param_1.plus(0x188)); return 3766
        case 3768: f.iVar20 = readI32(f.param_1.plus(0x17c)); return 3767
        case 3769: writeI32(f.param_1.plus(0x17c), ((readI32(f.param_1.plus(0x17c))) &+ (1))); return 3758
        case 3770: if ((b((DAT_0012cc40) <= (((f.fVar40) - (f.fVar55))))) != 0) { return 3768 } else { return 3769 }
        case 3771: f.fVar35 = f32(f.fVar22); return 3770
        case 3772: writeF32(f.param_1.plus(0x138), f32(f.fVar22)); return 3771
        case 3773: writeF32(f.param_1.plus(0x134), f32(f.fVar22)); return 3772
        case 3774: writeF32(f.param_1, f32(f.fVar22)); return 3773
        case 3775: f.fVar22 = f32(readF32(f.param_1.plus(0x1a8))); return 3774
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep118(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3776: f.fVar35 = f32(f.fVar22); return 3770
        case 3777: writeF32(f.param_1.plus(0x138), f32(f.fVar22)); return 3776
        case 3778: writeF32(f.param_1.plus(0x134), f32(f.fVar22)); return 3777
        case 3779: writeF32(f.param_1, f32(f.fVar22)); return 3778
        case 3780: f.fVar22 = f32(f32(((f.dVar39) + (f.dVar42)))); return 79
        case 3781: return 79
        case 3782: f.fVar22 = f32(((f.fVar22) + (-(0.5)))); return 3781
        case 3783: if ((b((f.fVar22) < (3.5))) != 0) { return 3782 } else { return 3780 }
        case 3784: f.dVar42 = DAT_0012cf98; return 3783
        case 3785: f.dVar42 = 0.3; return 3780
        case 3786: if ((b((3.0) <= (f.fVar22))) != 0) { return 3784 } else { return 3785 }
        case 3787: f.dVar42 = 0.7; return 3780
        case 3788: if ((b((2.0) <= (f.fVar22))) != 0) { return 3786 } else { return 3787 }
        case 3789: f.dVar42 = 1.2; return 3780
        case 3790: if ((b((1.0) <= (f.fVar22))) != 0) { return 3788 } else { return 3789 }
        case 3791: f.dVar42 = -(0.7); return 3780
        case 3792: if ((b((f.dVar39) <= (3.9))) != 0) { return 3790 } else { return 3791 }
        case 3793: f.fVar22 = f32(((f.fVar22) + (-(1.0)))); return 79
        case 3794: if ((b((f.dVar39) <= (DAT_0012cf38))) != 0) { return 3792 } else { return 3793 }
        case 3795: f.dVar39 = f.fVar22; return 3794
        case 3796: f.fVar22 = f32(readF32(f.param_1.plus(0x234))); return 3795
        case 3797: if ((b(((b(((b(!((f.bVar7) != 0))) != 0) || ((b((readI32(f.param_1.plus(0x17c))) < (0x1f))) != 0))) != 0) || ((b(((b((10.0) <= (readF32(f.param_1.plus(0x22c))))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar22 = f32(readF32(f.param_1.plus(0x1a8))); return f32(readF32(f.param_1.plus(0x1a8))) })(); return b((((f.fVar22) - (readF32(f.param_1)))) <= (1.5)) })()) != 0))) != 0))) != 0) { return 3796 } else { return 79 }
        case 3798: if ((b(((b(((f.bVar7) != 0) && ((b((0x24) < (readI32(f.param_1.plus(0x17c))))) != 0))) != 0) || ((b(((f.bVar9) != 0) && ((b((0x30) < (readI32(f.param_1.plus(0x17c))))) != 0))) != 0))) != 0) { return 3775 } else { return 3797 }
        case 3799: if ((b(((b(((b(((b((f.param_14) < (0x360))) != 0) && ((b((0x12) < (readI32(f.param_1.plus(0x1f8))))) != 0))) != 0) && ((b((readF32(f.param_1)) < (3.0))) != 0))) != 0) && ((b((0xc) < (readI32(f.param_1.plus(0x204))))) != 0))) != 0) { return 3798 } else { return 3770 }
        case 3800: f.fVar40 = f32(f.param_8); return 3799
        case 3801: writeF32(f.param_1.plus(0x184), f32(f.param_8)); return 3800
        case 3802: if ((b((readF32(f.param_1.plus(0x184))) < (f.param_8))) != 0) { return 3801 } else { return 3799 }
        case 3803: f.fVar40 = f32(readF32(f.param_1.plus(0x184))); return 3802
        case 3804: f.fVar55 = f32(f.param_8); return 3803
        case 3805: writeF32(f.param_1.plus(0x180), f32(f.param_8)); return 3804
        case 3806: if ((b((f.param_8) < (readF32(f.param_1.plus(0x180))))) != 0) { return 3805 } else { return 3803 }
        case 3807: f.fVar55 = f32(readF32(f.param_1.plus(0x180))); return 3806
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep119(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3808: f.fVar55 = f32(f.param_5); return 3753
        case 3809: writeI32(f.param_1.plus(0x188), 0); return 3808
        case 3810: writeF32(f.param_1.plus(0x18c), f32(((((f.fVar55) + (f32(Double((f.iVar20)))))) / (f32(Double((((f.param_14) / (0x120))))))))); return 3809
        case 3811: writeI64(f.param_1.plus(0x180), Int64((Int32(truncatingIfNeeded: (f.uVar6))))); return 3810
        case 3812: writeI32(f.param_1.plus(4), f.uVar30); return 3811
        case 3813: writeF32(f.param_1.plus(600), f32(f.param_5)); return 3812
        case 3814: writeF32(f.param_1, f32(f.param_5)); return 3813
        case 3815: writeI32(f.param_1.plus(0x17c), 0); return 3814
        case 3816: writeI32(f.param_1.plus(0x164), readI32(f.param_1.plus(4))); return 3815
        case 3817: f.uVar6 = Int64((Int32(truncatingIfNeeded: (DAT_0012cfa0)))); return 3816
        case 3818: writeF32(f.param_1.plus(400), f32(((f.fVar55) + (f32(Double((f.iVar20))))))); return 3817
        case 3819: f.uVar30 = readI32(f.param_1); return 3818
        case 3820: f.fVar55 = f32(readF32(f.param_1.plus(400))); return 3819
        case 3821: writeI32(f.param_1.plus(0x1f8), f.iVar20); return 3820
        case 3822: if ((b((readI32(f.param_1.plus(0x1f8))) < (f.iVar20))) != 0) { return 3821 } else { return 3820 }
        case 3823: f.iVar20 = readI32(f.param_1.plus(0x188)); return 3822
        case 3824: if ((b(((b((f.param_14) < (5))) != 0) || ((b((((f.param_14) % (0x120))) != (0))) != 0))) != 0) { return 3807 } else { return 3823 }
        case 3825: writeF32(f.param_1.plus(0x144), f32(f.fVar57)); return 3824
        case 3826: writeI32(f.param_1.plus(0x148), f.param_14); return 3825
        case 3827: f.fVar57 = f32(f32(((f.dVar38) + (0.6)))); return 3826
        case 3828: if ((b(((b((3) < (f.param_14))) != 0) && ((b((f.fVar57) < (f.param_4))) != 0))) != 0) { return 3827 } else { return 3824 }
        case 3829: f.fVar57 = f32(readF32(f.param_1.plus(0x144))); return 3828
        case 3830: f.fVar35 = f32(f.param_7); return 3829
        case 3831: writeF32(f.param_1.plus(0x260), f32(f.param_7)); return 3830
        case 3832: writeF32(f.param_1.plus(0x138), f32(f.param_7)); return 3831
        case 3833: if ((b(((b((0x4f) < (f.param_14))) != 0) && ((b((f.param_7) < (f.fVar35))) != 0))) != 0) { return 3832 } else { return 3829 }
        case 3834: f.fVar35 = f32(readF32(f.param_1.plus(0x138))); return 3833
        case 3835: f.fVar22 = f32(f.param_6); return 3834
        case 3836: writeF32(f.param_1.plus(0x25c), f32(f.param_6)); return 3835
        case 3837: writeF32(f.param_1.plus(0x134), f32(f.param_6)); return 3836
        case 3838: if ((b(((b((0x17) < (f.param_14))) != 0) && ((b((f.param_6) < (f.fVar22))) != 0))) != 0) { return 3837 } else { return 3834 }
        case 3839: f.fVar22 = f32(readF32(f.param_1.plus(0x134))); return 3838
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep120(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3840: writeF32(f.param_1.plus(0x274), f32(f.param_4)); return 3839
        case 3841: if ((b(((b((f.param_4) < (readF32(f.param_1.plus(0x274))))) != 0) && ((b((((f.bVar8) & b((0.0) < (readF32(f.param_1.plus(0x274)))))) != 0)) != 0))) != 0) { return 3840 } else { return 3839 }
        case 3842: writeF32(f.param_1.plus(0x178), f32(f.param_4)); return 3841
        case 3843: if ((b(((b((0.0) < (readF32(f.param_1.plus(0x178))))) != 0) && ((b((((f.bVar7) & b((f.param_4) < (readF32(f.param_1.plus(0x178)))))) != 0)) != 0))) != 0) { return 3842 } else { return 3841 }
        case 3844: f.fVar54 = f32(f.param_4); return 3843
        case 3845: writeF32(f.param_1.plus(0x218), f32(f.param_4)); return 3844
        case 3846: if ((b((f.param_4) < (readF32(f.param_1.plus(0x218))))) != 0) { return 3845 } else { return 3843 }
        case 3847: f.fVar54 = f32(readF32(f.param_1.plus(0x218))); return 3846
        case 3848: return 78
        case 3849: if ((b(((b(!((f.bVar12) != 0))) != 0) && ((b(!((f.bVar13) != 0))) != 0))) != 0) { return 3848 } else { return 76 }
        case 3850: writeF32(f.param_1.plus(500), f32(f.param_4)); return 3849
        case 3851: return 77
        case 3852: writeF32(f.param_1.plus(0x26c), f32(f.fVar22)); return 3851
        case 3853: writeF32(f.param_1.plus(0x268), f32(f.fVar54)); return 3852
        case 3854: if ((b((0xc) < (f.param_14))) != 0) { return 3853 } else { return 75 }
        case 3855: f.fVar35 = f32(f.param_7); return 3824
        case 3856: f.fVar22 = f32(f.param_6); return 3855
        case 3857: writeI32(f.param_1.plus(0x220), f.uVar30); return 3856
        case 3858: f.fVar57 = f32(0.0); return 3857
        case 3859: writeI32(f.param_1.plus(0x218), 0x42480000); return 3858
        case 3860: f.fVar54 = f32(50.0); return 3859
        case 3861: f.uVar30 = readI32(f.param_1.plus(0x218)); return 3860
        case 3862: writeF32(f.param_1.plus(0x21c), f32(readF32(f.param_1.plus(0x220)))); return 3861
        case 3863: if ((b(((b(uLt(((f.param_14) &- (0x480)), 0x6c0))) != 0) && ((b((readF32(f.param_1.plus(0x220))) < (readF32(f.param_1.plus(0x21c))))) != 0))) != 0) { return 3862 } else { return 3861 }
        case 3864: writeF32(f.param_1.plus(0x260), f32(f.param_7)); return 3863
        case 3865: writeI32(f.param_1.plus(0x140), f.uVar30); return 3864
        case 3866: writeI32(f.param_1.plus(0x15c), readI32(f.param_1.plus(0x140))); return 3865
        case 3867: writeF32(f.param_1.plus(0x13c), f32(((f.fVar35) / (f.fVar54)))); return 3866
        case 3868: writeF32(f.param_1.plus(0x154), f32(((f.fVar57) / (f.fVar54)))); return 3867
        case 3869: writeF32(f.param_1.plus(0x170), f32(((f.fVar22) / (f.fVar54)))); return 3868
        case 3870: writeF32(f.param_1.plus(0x138), f32(f.param_7)); return 3869
        case 3871: f.uVar30 = readI32(f.param_1.plus(0x138)); return 3870
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep121(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3872: if ((b(((f.lVar18)) != (0x5c))) != 0) { return 3879 } else { return 3871 }
        case 3873: f.fVar35 = f32(((f.fVar35) + (readF32(f.param_1.plus((f.lVar5)))))); return 3872
        case 3874: f.fVar57 = f32(((f.fVar57) + (readF32(f.param_1.plus((f.lVar4)))))); return 3873
        case 3875: f.fVar22 = f32(((f.fVar22) + (readF32(f.param_1.plus((f.lVar3)))))); return 3874
        case 3876: f.lVar18 = (((f.lVar18)) &+ (4)); return 3875
        case 3877: f.lVar5 = (((f.lVar18)) &+ (0xd8)); return 3876
        case 3878: f.lVar4 = (((f.lVar18)) &+ (0x7c)); return 3877
        case 3879: f.lVar3 = (((f.lVar18)) &+ (0x20)); return 3878
        case 3880: f.lVar18 = 0; return 3879
        case 3881: writeI32(f.param_1.plus(0x158), f.uVar30); return 3880
        case 3882: writeF32(f.param_1.plus(0x25c), f32(f.param_6)); return 3881
        case 3883: writeF32(f.param_1.plus(0x134), f32(f.param_6)); return 3882
        case 3884: writeI32(f.param_1.plus(0x144), 0); return 3883
        case 3885: writeI32(f.param_1.plus(0x130), readI32(f.param_1.plus(0x260))); return 3884
        case 3886: writeI32(f.param_1.plus(0xd4), readI32(f.param_1.plus(0x25c))); return 3885
        case 3887: writeI32(f.param_1.plus(0x78), readI32(f.param_1.plus(600))); return 3886
        case 3888: f.fVar35 = f32(0.0); return 3887
        case 3889: writeF32(f.param_1.plus(0x150), f32(((((f.fVar35) + (readF32(f.param_1.plus(0x144))))) / (f.fVar54)))); return 3888
        case 3890: f.fVar57 = f32(0.0); return 3889
        case 3891: f.fVar22 = f32(0.0); return 3890
        case 3892: writeF32(f.param_1.plus(0x14c), f32(((f.fVar35) + (readF32(f.param_1.plus(0x144)))))); return 3891
        case 3893: f.uVar30 = readI32(f.param_1.plus(0x134)); return 3892
        case 3894: writeI32(f.param_1.plus(0x160), readI32(f.param_1.plus(0x158))); return 3893
        case 3895: f.fVar35 = f32(readF32(f.param_1.plus(0x14c))); return 3894
        case 3896: f.fVar54 = f32(f32(Double((((f.param_14) / (0x120)))))); return 3895
        case 3897: if ((b(((f.lVar18)) != (0))) != 0) { return 3902 } else { return 3896 }
        case 3898: writeI32(f.pjVar1.plus(0xb4), readI32(f.pjVar1.plus(0xb8))); return 3897
        case 3899: writeI32(f.pjVar1.plus(0x58), readI32(f.pjVar1.plus(0x5c))); return 3898
        case 3900: writeI32(f.pjVar1.plus((0 &- (4))), readI32(f.pjVar1)); return 3899
        case 3901: f.lVar18 = (((f.lVar18)) &+ (4)); return 3900
        case 3902: f.pjVar1 = f.param_1.plus((f.lVar18)).plus(0x7c); return 3901
        case 3903: f.lVar18 = (0 &- (0x58)); return 3902
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep122(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3904: return 76
        case 3905: if ((b(((f.bVar12) != 0) || ((f.bVar13) != 0))) != 0) { return 3904 } else { return 78 }
        case 3906: writeF32(f.param_1.plus(500), f32(f.param_4)); return 3905
        case 3907: writeF32(f.param_1.plus(0x1cc), f32(((((f.fVar54) + (readF32(f.param_1.plus(0x1cc))))) - (f.param_4)))); return 3906
        case 3908: writeI32(f.param_1.plus(0x1d0), ((f.iVar20) &+ (1))); return 3907
        case 3909: return 75
        case 3910: writeI64(f.param_1.plus(0x1cc), Int64((0))); return 3909
        case 3911: writeF32(f.param_1.plus(0x1b0), f32(((readF32(f.param_1.plus(0x1b0))) + (readF32(f.param_1.plus(0x1cc)))))); return 3910
        case 3912: writeF32(f.param_1.plus(0x1c0), f32(((readF32(f.param_1.plus(0x1c0))) + (f32(Double((f.iVar20))))))); return 3911
        case 3913: writeI32(f.param_1.plus(0x1e0), f.iVar17); return 3912
        case 3914: f.iVar17 = ((f.iVar17) &+ (1)); return 3913
        case 3915: if ((b((4) < (f.iVar20))) != 0) { return 3914 } else { return 3910 }
        case 3916: if ((b((DAT_0012cdd0) < (((f.fVar54) - (f.param_4))))) != 0) { return 3915 } else { return 3908 }
        case 3917: f.iVar20 = readI32(f.param_1.plus(0x1d0)); return 3916
        case 3918: writeI64(f.param_1.plus(0x1c4), Int64((0))); return 3917
        case 3919: writeF32(f.param_1.plus(0x1bc), f32(((readF32(f.param_1.plus(0x1bc))) + (f32(Double((f.iVar20))))))); return 3918
        case 3920: writeF32(f.param_1.plus(0x1ac), f32(((readF32(f.param_1.plus(0x1ac))) + (readF32(f.param_1.plus(0x1c4)))))); return 3919
        case 3921: writeI32(f.param_1.plus(0x1dc), f.iVar16); return 3920
        case 3922: f.iVar16 = ((f.iVar16) &+ (1)); return 3921
        case 3923: if ((b((4) < (f.iVar20))) != 0) { return 3922 } else { return 3918 }
        case 3924: writeF32(f.param_1.plus(0x1c4), f32(((((f.fVar54) + (readF32(f.param_1.plus(0x1c4))))) - (f.param_4)))); return 3917
        case 3925: writeI32(f.param_1.plus(0x1c8), ((f.iVar20) &+ (1))); return 3924
        case 3926: if ((b((((f.fVar54) - (f.param_4))) <= (DAT_0012cdc8))) != 0) { return 3923 } else { return 3925 }
        case 3927: f.iVar20 = readI32(f.param_1.plus(0x1c8)); return 3926
        case 3928: f.fVar54 = f32(readF32(f.param_1.plus(500))); return 3927
        case 3929: return 75
        case 3930: if ((b((f.param_14) < (0xd))) != 0) { return 3929 } else { return 77 }
        case 3931: writeF32(f.param_1.plus(0x26c), f32(((readF32(f.param_1.plus(0x1f0))) / (f.fVar54)))); return 3930
        case 3932: writeF32(f.param_1.plus(0x268), f32(((readF32(f.param_1.plus(0x1e8))) / (f.fVar54)))); return 3931
        case 3933: f.fVar54 = f32(f32(Double((readI32(f.param_1.plus(0x264)))))); return 3932
        case 3934: if ((b((readI32(f.param_1.plus(0x264))) < (1))) != 0) { return 3854 } else { return 3933 }
        case 3935: f.fVar22 = f32(f.param_4); return 3934
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep123(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3936: writeF32(f.param_1.plus(0x1ec), f32(f.param_4)); return 3935
        case 3937: if ((b((f.fVar22) < (f.param_4))) != 0) { return 3936 } else { return 3934 }
        case 3938: f.fVar22 = f32(readF32(f.param_1.plus(0x1ec))); return 3937
        case 3939: f.fVar54 = f32(f.param_4); return 3938
        case 3940: writeF32(f.param_1.plus(0x1e4), f32(f.param_4)); return 3939
        case 3941: if ((b((f.param_4) < (readF32(f.param_1.plus(0x1e4))))) != 0) { return 3940 } else { return 3938 }
        case 3942: f.fVar54 = f32(readF32(f.param_1.plus(0x1e4))); return 3941
        case 3943: f.fVar22 = f32(0.0); return 3934
        case 3944: writeI32(f.param_1.plus(0x1e4), 0x42c80000); return 3943
        case 3945: writeF32(f.param_1.plus(0x1f0), f32(((readF32(f.param_1.plus(0x1f0))) + (f.fVar22)))); return 3944
        case 3946: writeI32(f.param_1.plus(0x1ec), 0); return 3945
        case 3947: f.fVar54 = f32(100.0); return 3946
        case 3948: writeF32(f.param_1.plus(0x1e8), f32(f.fVar54)); return 3947
        case 3949: f.fVar22 = f32(readF32(f.param_1.plus(0x1ec))); return 3948
        case 3950: f.fVar54 = f32(((readF32(f.param_1.plus(0x1e8))) + (readF32(f.param_1.plus(0x1e4))))); return 3949
        case 3951: f.fVar54 = f32(((readF32(f.param_1.plus(0x1e8))) + (((((readF32(f.param_1.plus(0x1e4))) + (f.fVar54))) * (0.5))))); return 3949
        case 3952: if ((b(((b((0x240) < (f.param_14))) != 0) || ((b((2.5) <= (readF32(f.param_1.plus(0x178))))) != 0))) != 0) { return 3950 } else { return 3951 }
        case 3953: writeF32(f.param_1.plus(0x1b8), f32(((readF32(f.param_1.plus(0x1c0))) / (f32(Double((f.iVar17))))))); return 3952
        case 3954: if ((b((0) < (f.iVar17))) != 0) { return 3953 } else { return 3952 }
        case 3955: writeF32(f.param_1.plus(0x1b4), f32(((readF32(f.param_1.plus(0x1bc))) / (f32(Double((f.iVar16))))))); return 3954
        case 3956: if ((b((0) < (f.iVar16))) != 0) { return 3955 } else { return 3954 }
        case 3957: writeI32(f.param_1.plus(0x264), ((readI32(f.param_1.plus(0x264))) &+ (1))); return 3956
        case 3958: if ((b(((f.bVar12) != 0) || ((f.bVar13) != 0))) != 0) { return 3942 } else { return 3957 }
        case 3959: f.bVar12 = b((b((f.param_14) < (1))) != 0); return 3958
        case 3960: f.bVar13 = b((b((((f.param_14) % (0x120))) != (0))) != 0); return 3959
        case 3961: writeF32(f.param_1.plus(0x24c), f32(((readF32(f.param_1.plus(0x1b0))) / (readF32(f.param_1.plus(0x1c0)))))); return 3960
        case 3962: writeF32(f.param_1.plus(0x1d8), f32(((readF32(f.param_1.plus(0x1c0))) / (f32(Double((f.iVar17))))))); return 3961
        case 3963: if ((b((0) < (f.iVar17))) != 0) { return 3962 } else { return 3960 }
        case 3964: f.iVar17 = readI32(f.param_1.plus(0x1e0)); return 3963
        case 3965: writeF32(f.param_1.plus(0x248), f32(((readF32(f.param_1.plus(0x1ac))) / (readF32(f.param_1.plus(0x1bc)))))); return 3964
        case 3966: writeF32(f.param_1.plus(0x1d4), f32(((readF32(f.param_1.plus(0x1bc))) / (f32(Double((f.iVar16))))))); return 3965
        case 3967: if ((b((0) < (f.iVar16))) != 0) { return 3966 } else { return 3964 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep124(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3968: f.iVar16 = readI32(f.param_1.plus(0x1dc)); return 3967
        case 3969: return 73
        case 3970: if ((b(((b(((b((f.iVar15) == (1))) != 0) && ((b((f.fVar55) < (7.5))) != 0))) != 0) && ((b(((b((12.0) < (readF32(f.param_1.plus(0x230))))) != 0) && ((b((0.6) < (((f.fVar55) + (((((readF32(f.param_1.plus(0x230))) - (f.fVar54))) - (f.fVar54))))))) != 0))) != 0))) != 0) { return 3969 } else { return 74 }
        case 3971: return 73
        case 3972: if ((b(((b(((b((f.dVar39) <= (4.8))) != 0) || ((b((7.8) <= (readF32(f.param_1.plus(0x230))))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x18c))) <= (72.0))) != 0) && ((b(((b((f.dVar39) <= (DAT_0012cf90))) != 0) || ((b((readF32(f.param_1.plus(0x18c))) <= (60.0))) != 0))) != 0))) != 0))) != 0) { return 3971 } else { return 74 }
        case 3973: return 72
        case 3974: if ((b((DAT_0012cf88) <= (f.fVar35))) != 0) { return 3973 } else { return 3972 }
        case 3975: if ((b(((b((f.iVar15) == (1))) != 0) || ((b((f.fVar40) < (f.fVar22))) != 0))) != 0) { return 3974 } else { return 74 }
        case 3976: if ((b((f.dVar42) <= (DAT_0012cf80))) != 0) { return 72 } else { return 3975 }
        case 3977: writeF32(f.param_1.plus(0x208), f32(f.fVar40)); return 74
        case 3978: writeI32(f.param_1.plus(0x174), 0); return 3977
        case 3979: f.iVar15 = 0; return 3978
        case 3980: return 74
        case 3981: f.iVar15 = 1; return 3980
        case 3982: if ((b(((b(((b((5.3) < (f.dVar39))) != 0) && ((b(((b((readF32(f.param_1.plus(0x230))) < (8.2))) != 0) && ((b((readF32(f.param_1.plus(0x18c))) < (60.0))) != 0))) != 0))) != 0) || ((b(((b(((b((6.0) < (f.fVar55))) != 0) && ((b((readF32(f.param_1.plus(0x230))) < (8.6))) != 0))) != 0) || ((b(((b(((b(((b((6.5) < (f.fVar55))) != 0) && ((b((readF32(f.param_1.plus(0x230))) < (11.0))) != 0))) != 0) && ((b((1.2) < (((readF32(f.param_1.plus(0x13c))) - (readF32(f.param_1.plus(0x170))))))) != 0))) != 0) || ((b(((b(((b((5.3) < (f.dVar39))) != 0) && ((b((readF32(f.param_1.plus(0x230))) < (8.0))) != 0))) != 0) && ((b((((readF32(f.param_1.plus(0x13c))) - (readF32(f.param_1.plus(0x170))))) < (DAT_0012ccb8))) != 0))) != 0))) != 0))) != 0))) != 0) { return 3981 } else { return 73 }
        case 3983: if ((b(((b(((b(((b((f.fVar22) < (f.fVar40))) != 0) || ((b((DAT_0012cf78) <= (abs(f.fVar57)))) != 0))) != 0) || ((b((f.dVar42) <= (DAT_0012cdd8))) != 0))) != 0) || ((b((f.iVar15) != (1))) != 0))) != 0) { return 3976 } else { return 3982 }
        case 3984: f.dVar42 = ((f.fVar35) - (abs(f.fVar57))); return 3983
        case 3985: f.fVar22 = f32(f.fVar40); return 3984
        case 3986: writeI32(f.param_1.plus(0x174), 0); return 3985
        case 3987: writeF32(f.param_1.plus(0x208), f32(f.fVar40)); return 3986
        case 3988: f.iVar15 = 0; return 3987
        case 3989: if ((b(((b(((b(((b((f.fVar35) < (0.3))) != 0) && ((b((((f.fVar35) + (f.fVar57))) < (DAT_0012cf60))) != 0))) != 0) || ((b((((f.fVar35) + (f.fVar57))) < (DAT_0012cf68))) != 0))) != 0) && ((b((DAT_0012cf70) < (f.fVar57))) != 0))) != 0) { return 3988 } else { return 3984 }
        case 3990: f.iVar15 = 1; return 3989
        case 3991: f.fVar57 = f32(readF32(f.param_1.plus(0x24c))); return 3990
        case 3992: f.fVar35 = f32(readF32(f.param_1.plus(0x248))); return 3991
        case 3993: writeI32(f.param_1.plus(0x174), 1); return 70
        case 3994: writeF32(f.param_1.plus(0x208), f32(f.fVar22)); return 3993
        case 3995: f.fVar22 = f32(f32(f.dVar31)); return 69
        case 3996: f.dVar31 = ((f.dVar31) + (f.dVar62)); return 3995
        case 3997: f.dVar31 = ((((f.dVar31) + (f.dVar42))) / (f.dVar31)); return 61
        case 3998: return 58
        case 3999: if ((b(((b(((b((f.dVar31) <= (DAT_0012ce60))) != 0) || ((b(((b((5.3) <= (f.dVar31))) != 0) || ((b((f.dVar48) <= (DAT_0012cdc0))) != 0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar42 = DAT_0012ce58; return DAT_0012ce58 })(); return b((((f.fVar55) - (f.fVar78))) <= (1.0)) })()) != 0))) != 0) { return 3998 } else { return 60 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep125(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4000: return 71
        case 4001: f.iVar15 = 0; return 4000
        case 4002: return 47
        case 4003: f.dVar42 = -(5.3); return 4002
        case 4004: return 47
        case 4005: f.dVar42 = -(5.6); return 4004
        case 4006: if ((b((5.6) < (f.dVar39))) != 0) { return 4005 } else { return 55 }
        case 4007: return 46
        case 4008: if ((b((readF32(f.param_1.plus(8))) <= (60.0))) != 0) { return 4007 } else { return 4006 }
        case 4009: if ((b(((b(((b(((b(((b((-(0.3)) <= (f.dVar42))) != 0) || ((b((0.3) <= (readF32(f.param_1.plus(0x248))))) != 0))) != 0) || ((b((DAT_0012cc78) <= (((f.fVar23) + (readF32(f.param_1.plus(0x248))))))) != 0))) != 0) && ((b((3.9) <= (readF32(f.param_1.plus(0x274))))) != 0))) != 0) && ((b(((b(((b((f.fVar57) <= (10.5))) != 0) || ((b((f.fVar35) <= (60.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1d4))) <= (6.5))) != 0))) != 0))) != 0) { return 4008 } else { return 58 }
        case 4010: return 56
        case 4011: return 69
        case 4012: f.fVar22 = f32(((f.fVar40) + (((((f.fVar55) + (-(6.0)))) / (f.fVar55))))); return 4011
        case 4013: if ((b(((b((8.5) <= (f.fVar71))) != 0) || ((b((6.5) <= (f.fVar55))) != 0))) != 0) { return 4012 } else { return 4010 }
        case 4014: if ((b((6.0) < (f.fVar55))) != 0) { return 4013 } else { return 4009 }
        case 4015: if ((b(((b(((b((f.fVar35) <= (60.0))) != 0) || ((b((f.fVar57) <= (11.0))) != 0))) != 0) || ((b(((b((f.fVar36) <= (6.5))) != 0) && ((b((readF32(f.param_1.plus(0x1d4))) <= (6.5))) != 0))) != 0))) != 0) { return 4014 } else { return 58 }
        case 4016: return 64
        case 4017: f.dVar31 = ((((f.dVar39) + (f.dVar42))) / (f.dVar39)); return 4016
        case 4018: f.dVar42 = -(7.3); return 4017
        case 4019: return 58
        case 4020: return 61
        case 4021: f.dVar31 = ((((f.dVar42) + (f.dVar39))) / (f.dVar39)); return 4020
        case 4022: return 58
        case 4023: writeF32(f.param_1.plus(0x208), f32(f.fVar22)); return 4022
        case 4024: f.fVar22 = f32(f32(((((((f.dVar39) + (-(5.5)))) / (f.dVar39))) + (f.dVar62)))); return 4023
        case 4025: if ((b((5.5) < (f.fVar55))) != 0) { return 4024 } else { return 54 }
        case 4026: f.dVar42 = DAT_0012cf20; return 4025
        case 4027: f.dVar42 = -(5.5); return 54
        case 4028: if ((b(((b((f.fVar55) <= (5.5))) != 0) || ((b(((b((f.dVar48) <= (DAT_0012ce68))) != 0) && ((b((readF32(f.param_1.plus(0x18c))) <= (48.0))) != 0))) != 0))) != 0) { return 4026 } else { return 4027 }
        case 4029: if ((b(((b(((b(((b(((b((DAT_0012cc80) < (f.dVar32))) != 0) && ((b((DAT_0012cf18) < (f.dVar39))) != 0))) != 0) && ((b((f.fVar55) < (6.0))) != 0))) != 0) && ((b(((b((7.0) < (readF32(f.param_1.plus(0x1d4))))) != 0) && ((b((f.fVar71) < (8.0))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x22c))) < (10.0))) != 0))) != 0) { return 4028 } else { return 4019 }
        case 4030: return 50
        case 4031: f.dVar42 = -(6.3); return 4030
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep126(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4032: if ((b(((b(((b((1.0) < (f.fVar60))) != 0) || ((b((8.5) < (f.fVar36))) != 0))) != 0) && ((b(((b((f.fVar71) < (11.0))) != 0) && ((b((6.5) < (f.fVar55))) != 0))) != 0))) != 0) { return 4031 } else { return 4029 }
        case 4033: if ((b(((b(((b(((b((f.fVar60) <= (1.0))) != 0) && ((b((f.fVar36) <= (8.5))) != 0))) != 0) || ((b((11.5) <= (f.fVar71))) != 0))) != 0) || ((b((f.fVar55) <= (7.5))) != 0))) != 0) { return 4032 } else { return 4018 }
        case 4034: f.dVar42 = -(6.3); return 4017
        case 4035: return 53
        case 4036: return 50
        case 4037: return 57
        case 4038: if ((b((DAT_0012cf28) <= (f.dVar39))) != 0) { return 4037 } else { return 4036 }
        case 4039: f.dVar42 = -(5.5); return 4036
        case 4040: if ((b((f.fVar55) < (6.5))) != 0) { return 4039 } else { return 4036 }
        case 4041: if ((b((9.0) <= (f.fVar71))) != 0) { return 4038 } else { return 4040 }
        case 4042: f.dVar42 = DAT_0012cf30; return 4041
        case 4043: if ((b(((b(((b(((b((DAT_0012ccb8) < (f.dVar32))) != 0) || ((b((8.5) < (f.fVar36))) != 0))) != 0) && ((b((6.0) < (f.fVar55))) != 0))) != 0) && ((b(((b((DAT_0012cde0) < (readF32(f.param_1.plus(0x274))))) != 0) && ((b((readF32(f.param_1.plus(0x22c))) < (13.0))) != 0))) != 0))) != 0) { return 4042 } else { return 4035 }
        case 4044: if ((b(((b(((b((f.dVar32) <= (DAT_0012ccb8))) != 0) || ((b((f.fVar55) <= (6.5))) != 0))) != 0) || ((b((60.0) <= (readF32(f.param_1.plus(0x18c))))) != 0))) != 0) { return 4043 } else { return 4034 }
        case 4045: if ((b((10.0) <= (f.fVar71))) != 0) { return 53 } else { return 4044 }
        case 4046: return 54
        case 4047: f.dVar42 = -(5.8); return 4046
        case 4048: if ((b((8.5) <= (f.fVar71))) != 0) { return 4047 } else { return 4046 }
        case 4049: f.dVar42 = -(5.5); return 4048
        case 4050: if ((b(((b(((b((1.0) < (f.fVar60))) != 0) && ((b((f.fVar71) < (9.0))) != 0))) != 0) && ((b(((b((6.0) < (f.fVar55))) != 0) && ((b(((b((readF32(f.param_1.plus(0x18c))) < (60.0))) != 0) && ((b((readF32(f.param_1.plus(0x22c))) < (13.0))) != 0))) != 0))) != 0))) != 0) { return 4049 } else { return 4045 }
        case 4051: return 58
        case 4052: return 52
        case 4053: if ((b((f.fVar55) <= (6.0))) != 0) { return 4052 } else { return 4051 }
        case 4054: return 55
        case 4055: return 47
        case 4056: f.dVar42 = -(5.5); return 4055
        case 4057: if ((b((readF32(f.param_1.plus(0x248))) < (0.3))) != 0) { return 4056 } else { return 4054 }
        case 4058: return 46
        case 4059: if ((b(((b(((b(((b((2.0) < (f.fVar60))) != 0) && ((b((f.dVar31) < (DAT_0012cf38))) != 0))) != 0) && ((b((8.0) < (f.fVar36))) != 0))) != 0) && ((b((8.0) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0) { return 4058 } else { return 4057 }
        case 4060: return 63
        case 4061: f.fVar78 = f32(((((f.fVar55) + (-(5.0)))) / (f.fVar55))); return 4060
        case 4062: if ((b((f.fVar55) <= (5.5))) != 0) { return 4061 } else { return 4059 }
        case 4063: if ((b(((b(((b((2.0) <= (f.fVar60))) != 0) || ((b(((b((f.dVar33) <= (8.2))) != 0) || ((b((readF32(f.param_1.plus(0x1d4))) <= (8.2))) != 0))) != 0))) != 0) && ((b(((b((DAT_0012ce68) <= (f.dVar33))) != 0) || ((b(((b((3.5) <= (readF32(f.param_1.plus(0x274))))) != 0) || ((b((readF32(f.param_1.plus(0x18c))) <= (39.0))) != 0))) != 0))) != 0))) != 0) { return 4062 } else { return 4051 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep127(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4064: if ((b(((b((f.fVar55) <= (6.0))) != 0) && ((b(((b((f.dVar42) <= (-(0.35)))) != 0) || ((b((readF32(f.param_1.plus(0x21c))) <= (readF32(f.param_1.plus(0x218))))) != 0))) != 0))) != 0) { return 52 } else { return 4051 }
        case 4065: if ((b((((f.param_14) &- (readI32(f.param_1.plus(0x228))))) < (0x241))) != 0) { return 4053 } else { return 4064 }
        case 4066: if ((b((f.fVar55) <= (7.0))) != 0) { return 4065 } else { return 4051 }
        case 4067: if ((b(((b(((b(((b((DAT_0012cca8) < (f.dVar32))) != 0) && ((b(((b((f.dVar42) < (DAT_0012cf10))) != 0) || ((b((abs(f.fVar23)) < (readF32(f.param_1.plus(0x248))))) != 0))) != 0))) != 0) && ((b((5.1) < (f.dVar39))) != 0))) != 0) && ((b((2.9) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0) { return 4066 } else { return 4050 }
        case 4068: return 68
        case 4069: f.fVar36 = f32(((((f.fVar55) + (-(5.0)))) / (f.fVar55))); return 4068
        case 4070: return 66
        case 4071: f.dVar42 = ((((f.dVar39) + (DAT_0012cf20))) / (f.dVar39)); return 4070
        case 4072: if ((b(((b((f.dVar31) <= (3.3))) != 0) || ((b((54.0) <= (readF32(f.param_1.plus(0x18c))))) != 0))) != 0) { return 4071 } else { return 4069 }
        case 4073: if ((b(((b(((b((f.dVar48) < (DAT_0012cf08))) != 0) && ((b((DAT_0012cc80) < (f.dVar32))) != 0))) != 0) && ((b(((b((5.1) < (f.dVar39))) != 0) && ((b((readF32(f.param_1.plus(0x22c))) < (10.0))) != 0))) != 0))) != 0) { return 4072 } else { return 4067 }
        case 4074: if ((b(((b(((b((DAT_0012ce68) <= (f.dVar48))) != 0) || ((b((f.dVar39) <= (5.3))) != 0))) != 0) || ((b(((b((8.5) <= (f.fVar36))) != 0) || ((b(((({ () -> Int32 in _ = ({ () -> Double in f.fVar35 = f32(readF32(f.param_1.plus(0x18c))); return f32(readF32(f.param_1.plus(0x18c))) })(); return b(((b((f.fVar35) <= (48.0))) != 0) || ((b((DAT_0012cca8) <= (((((f.fVar71) - (f.fVar54))) / (f.fVar25))))) != 0)) })()) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar57 = f32(readF32(f.param_1.plus(0x22c))); return f32(readF32(f.param_1.plus(0x22c))) })(); return b((14.0) <= (f.fVar57)) })()) != 0))) != 0))) != 0))) != 0) { return 4073 } else { return 4015 }
        case 4075: return 54
        case 4076: f.dVar42 = -(5.0); return 4075
        case 4077: if ((b((DAT_0012cd18) <= (f.fVar35))) != 0) { return 4076 } else { return 4075 }
        case 4078: f.dVar42 = DAT_0012cf40; return 4077
        case 4079: return 58
        case 4080: if ((b(((b((f.dVar32) < (DAT_0012ccb8))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar35 = f32(readF32(f.param_1.plus(0x1d4))); return f32(readF32(f.param_1.plus(0x1d4))) })(); return b((f.fVar35) < (7.0)) })()) != 0))) != 0) { return 4079 } else { return 4078 }
        case 4081: f.fVar35 = f32(readF32(f.param_1.plus(0x1d4))); return 4078
        case 4082: if ((b((f.dVar31) < (DAT_0012ce60))) != 0) { return 4080 } else { return 4081 }
        case 4083: return 47
        case 4084: if ((b(((b((f.fVar71) < (6.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar42 = DAT_0012ce58; return DAT_0012ce58 })(); return b((72.0) < (readF32(f.param_1.plus(0x18c)))) })()) != 0))) != 0) { return 4083 } else { return 4082 }
        case 4085: return 69
        case 4086: f.fVar22 = f32(((f.fVar40) + (((((f.fVar55) + (-(5.0)))) / (f.fVar55))))); return 4085
        case 4087: return 67
        case 4088: f.dVar31 = ((((f.dVar39) + (-(5.5)))) / (f.dVar39)); return 4087
        case 4089: if ((b(((b(((b((8.0) <= (f.fVar71))) != 0) && ((b((DAT_0012cf48) <= (f.dVar42))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x248))) <= (DAT_0012cf50))) != 0))) != 0) { return 4088 } else { return 4086 }
        case 4090: if ((b((5.5) < (f.fVar55))) != 0) { return 4089 } else { return 4084 }
        case 4091: if ((b(((b(((b((f.dVar32) <= (0.85))) != 0) || ((b((readF32(f.param_1.plus(0x22c))) <= (10.0))) != 0))) != 0) || ((b((3.5) <= (readF32(f.param_1.plus(0x178))))) != 0))) != 0) { return 4090 } else { return 58 }
        case 4092: return 69
        case 4093: f.fVar22 = f32(f32(((((((f.dVar39) + (-(5.8)))) / (f.dVar39))) + (f.dVar62)))); return 4092
        case 4094: if ((b((6.0) < (f.fVar55))) != 0) { return 56 } else { return 4091 }
        case 4095: if ((b(((b(((b(((b(((b(((b((7.8) <= (f.dVar48))) != 0) || ((b((f.dVar39) <= (5.1))) != 0))) != 0) || ((b((8.0) <= (f.fVar36))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x18c))) <= (48.0))) != 0))) != 0) || ((b(((b((DAT_0012cc40) <= (f.fVar25))) != 0) && ((b((DAT_0012cca8) <= (((((f.fVar71) - (f.fVar54))) / (f.fVar25))))) != 0))) != 0))) != 0) || ((b((11.0) <= (readF32(f.param_1.plus(0x22c))))) != 0))) != 0) { return 4074 } else { return 4094 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep128(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4096: f.dVar48 = f.fVar71; return 4095
        case 4097: return 54
        case 4098: f.dVar42 = -(5.3); return 4097
        case 4099: if ((b(((b(((b(((b((5.0) < (f.fVar55))) != 0) && ((b((f.fVar26) < (2.3))) != 0))) != 0) && ((b((5.5) < (f.fVar55))) != 0))) != 0) && ((b((3.5) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0) { return 4098 } else { return 58 }
        case 4100: return 49
        case 4101: f.fVar22 = f32(((f.fVar55) + (-(6.0)))); return 4100
        case 4102: return 50
        case 4103: f.dVar42 = -(5.6); return 4102
        case 4104: if ((b((f.dVar39) <= (6.3))) != 0) { return 4103 } else { return 57 }
        case 4105: if ((b((6.0) < (f.fVar55))) != 0) { return 4104 } else { return 4099 }
        case 4106: return 51
        case 4107: f.dVar42 = -(6.5); return 4106
        case 4108: if ((b((7.0) < (f.fVar55))) != 0) { return 4107 } else { return 4105 }
        case 4109: if ((b(((b((10.0) <= (f.fVar71))) != 0) || ((b((DAT_0012cf00) <= (f.dVar42))) != 0))) != 0) { return 4096 } else { return 4108 }
        case 4110: if ((b(((b((f.param_12) <= (13.5))) != 0) || ((b(((b((0.6) <= (f.fVar57))) != 0) && ((b((0.6) <= (f.fVar35))) != 0))) != 0))) != 0) { return 4109 } else { return 58 }
        case 4111: return 60
        case 4112: if ((b(((b((f.fVar78) < (4.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar42 = DAT_0012cf58; return DAT_0012cf58 })(); return b((3.9) < (f.dVar31)) })()) != 0))) != 0) { return 4111 } else { return 58 }
        case 4113: if ((b(((b(((b((DAT_0012ce98) <= (f.dVar42))) != 0) || ((b((abs(f.fVar23)) <= (readF32(f.param_1.plus(0x248))))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x248))) <= (DAT_0012ccb0))) != 0))) != 0) { return 4110 } else { return 4112 }
        case 4114: f.dVar42 = f.fVar23; return 4113
        case 4115: f.fVar23 = f32(readF32(f.param_1.plus(0x24c))); return 4114
        case 4116: if ((b(((b((f.fVar24) <= (5.5))) != 0) || ((b(((b(((b((10.5) <= (readF32(f.param_1.plus(0x150))))) != 0) || ((b((5.5) <= (((readF32(f.param_1.plus(0x150))) - (f.fVar78))))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x18c))) <= (66.0))) != 0))) != 0))) != 0) { return 4115 } else { return 59 }
        case 4117: return 62
        case 4118: f.dVar31 = ((((f.dVar39) + (f.dVar42))) / (f.dVar39)); return 4117
        case 4119: if ((b(((b(((b((5.0) < (f.fVar55))) != 0) && ((b((f.fVar26) < (1.5))) != 0))) != 0) && ((b(((b((3.9) < (readF32(f.param_1.plus(0x274))))) != 0) && ((b(((b((f.fVar71) < (7.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar42 = DAT_0012ce58; return DAT_0012ce58 })(); return b((60.0) < (readF32(f.param_1.plus(0x18c)))) })()) != 0))) != 0))) != 0))) != 0) { return 51 } else { return 4116 }
        case 4120: return 58
        case 4121: return 60
        case 4122: f.dVar42 = -(4.5); return 4121
        case 4123: if ((b(((b(((b((4.8) <= (f.dVar31))) != 0) || ((b((readF32(f.param_1.plus(8))) <= (54.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x22c))) <= (10.0))) != 0))) != 0) { return 4122 } else { return 4120 }
        case 4124: if ((b(((b(((b(((b(((b(((b((abs(f.fVar23)) < (1.0))) != 0) && ((b((f.fVar26) < (2.0))) != 0))) != 0) && ((b((72.0) < (readF32(f.param_1.plus(0x18c))))) != 0))) != 0) && ((b(((b((((readF32(f.param_1.plus(0x150))) - (f.fVar24))) < (8.0))) != 0) && ((b((4.5) < (f.fVar78))) != 0))) != 0))) != 0) && ((b(((b((f.fVar26) < (DAT_0012cef8))) != 0) && ((b(((b((5.3) < (f.dVar39))) != 0) && ((b((readF32(f.param_1.plus(8))) < (60.0))) != 0))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x22c))) < (13.0))) != 0))) != 0) { return 4123 } else { return 4119 }
        case 4125: return 54
        case 4126: return 58
        case 4127: return 60
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep129(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4128: f.dVar42 = -(4.3); return 4127
        case 4129: return 59
        case 4130: if ((b((60.0) <= (readF32(f.param_1.plus(8))))) != 0) { return 4129 } else { return 4128 }
        case 4131: if ((b(((b((4.3) <= (f.dVar31))) != 0) && ((b((((readF32(f.param_1.plus(0x150))) - (f.fVar24))) <= (9.0))) != 0))) != 0) { return 4130 } else { return 4126 }
        case 4132: if ((b(((b((DAT_0012cca8) <= (f.fVar26))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar42 = DAT_0012ce58; return DAT_0012ce58 })(); return b((f.dVar39) <= (DAT_0012cf18)) })()) != 0))) != 0) { return 4131 } else { return 4125 }
        case 4133: return 45
        case 4134: f.dVar31 = ((((((f.dVar42) + (f.dVar31))) / (f.dVar31))) + (f.dVar62)); return 4133
        case 4135: f.dVar42 = -(3.5); return 4134
        case 4136: if ((b((f.fVar60) <= (1.0))) != 0) { return 4135 } else { return 4134 }
        case 4137: f.dVar42 = -(3.3); return 4136
        case 4138: if ((b(((b((3.5) < (f.fVar78))) != 0) && ((b(((b((f.dVar31) < (4.3))) != 0) && ((b((DAT_0012cf18) < (f.dVar39))) != 0))) != 0))) != 0) { return 4137 } else { return 4132 }
        case 4139: if ((b(((b(((b(((b(((b(((b((f.dVar48) < (0.6))) != 0) && ((b((abs(f.fVar23)) < (0.7))) != 0))) != 0) && ((b((66.0) < (readF32(f.param_1.plus(0x18c))))) != 0))) != 0) && ((b(((b((f.fVar26) < (3.0))) != 0) && ((b(((b((f.dVar33) < (7.8))) != 0) || ((b((readF32(f.param_1.plus(0x1d4))) < (7.8))) != 0))) != 0))) != 0))) != 0) && ((b((6.5) < (f.fVar71))) != 0))) != 0) && ((b(((b((7.8) < (readF32(f.param_1.plus(0x150))))) != 0) && ((b((readF32(f.param_1.plus(0x22c))) < (11.0))) != 0))) != 0))) != 0) { return 4138 } else { return 4124 }
        case 4140: f.dVar48 = ((f.fVar24) - (f.fVar78)); return 4139
        case 4141: return 65
        case 4142: f.dVar32 = ((((f.dVar39) + (f.dVar42))) / (f.dVar39)); return 4141
        case 4143: f.dVar42 = -(5.3); return 50
        case 4144: return 69
        case 4145: f.fVar22 = f32(((f.fVar40) + (((f.fVar22) / (f.fVar55))))); return 4144
        case 4146: f.fVar22 = f32(((f.fVar55) + (-(5.0)))); return 49
        case 4147: if ((b(((b((f.fVar36) <= (6.0))) != 0) || ((b((f.fVar55) <= (5.5))) != 0))) != 0) { return 48 } else { return 4143 }
        case 4148: return 58
        case 4149: return 69
        case 4150: f.fVar22 = f32(f32(((((((f.dVar39) + (f.dVar42))) / (f.dVar39))) + (f.dVar62)))); return 4149
        case 4151: f.dVar42 = -(5.3); return 47
        case 4152: return 69
        case 4153: f.fVar22 = f32(((f.fVar40) + (((((f.fVar55) + (-(5.0)))) / (f.fVar55))))); return 4152
        case 4154: if ((b((f.fVar55) < (5.5))) != 0) { return 46 } else { return 4151 }
        case 4155: f.dVar42 = -(5.5); return 47
        case 4156: if ((b((5.5) <= (f.fVar55))) != 0) { return 4155 } else { return 47 }
        case 4157: if ((b((readF32(f.param_1.plus(8))) <= (60.0))) != 0) { return 4154 } else { return 4156 }
        case 4158: if ((b(((b(((b(((b((6.0) < (f.fVar36))) != 0) && ((b((6.0) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0) && ((b((5.3) < (f.dVar39))) != 0))) != 0) && ((b(((b(((b((f.fVar26) < (DAT_0012cca8))) != 0) && ((b(((b(((b((f.dVar32) <= (0.85))) != 0) || ((b((f.fVar27) <= (11.0))) != 0))) != 0) || ((b((3.5) <= (readF32(f.param_1.plus(0x178))))) != 0))) != 0))) != 0) && ((b(((b(((b((f.fVar35) <= (60.0))) != 0) || ((b((f.fVar27) <= (10.5))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1d4))) <= (6.5))) != 0))) != 0))) != 0))) != 0) { return 4157 } else { return 4148 }
        case 4159: return 50
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep130(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4160: f.dVar42 = -(4.5); return 4159
        case 4161: return 48
        case 4162: if ((b((DAT_0012cf18) < (f.dVar39))) != 0) { return 4161 } else { return 4160 }
        case 4163: if ((b((f.fVar27) < (10.0))) != 0) { return 4162 } else { return 4158 }
        case 4164: return 54
        case 4165: f.dVar42 = ARR_0012d070[Int(b((f.fVar55) < (5.5)))]; return 4164
        case 4166: if ((b(((b((f.fVar27) <= (10.5))) != 0) || ((b((readF32(f.param_1.plus(0x1d4))) <= (6.5))) != 0))) != 0) { return 4165 } else { return 4148 }
        case 4167: if ((b(((b(((b((DAT_0012ce18) <= (f.fVar26))) != 0) || ((b(((b((f.fVar35) <= (72.0))) != 0) || ((b((1.0) <= (f.fVar25))) != 0))) != 0))) != 0) || ((b((60.0) <= (readF32(f.param_1.plus(8))))) != 0))) != 0) { return 4163 } else { return 4166 }
        case 4168: if ((b(((b((f.fVar55) <= (5.0))) != 0) || ((b((60.0) <= (f.fVar35))) != 0))) != 0) { return 4167 } else { return 4147 }
        case 4169: f.fVar35 = f32(readF32(f.param_1.plus(0x18c))); return 4168
        case 4170: if ((b(((b((f.fVar71) < (8.0))) != 0) && ((b(((b(((b(((b((4.5) < (f.fVar24))) != 0) && ((b((DAT_0012ce60) < (f.dVar39))) != 0))) != 0) && ((b((4.3) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar27 = f32(readF32(f.param_1.plus(0x22c))); return f32(readF32(f.param_1.plus(0x22c))) })(); return b((f.fVar27) < (13.0)) })()) != 0))) != 0))) != 0) { return 4169 } else { return 4140 }
        case 4171: f.fVar25 = f32(((f.fVar54) - (f.fVar55))); return 4170
        case 4172: f.fVar26 = f32(((f.fVar71) - (f.fVar55))); return 4171
        case 4173: f.fVar71 = f32(readF32(f.param_1.plus(0x230))); return 4172
        case 4174: f.dVar31 = ((f.dVar62) * (DAT_0012ce38)); return 3995
        case 4175: return 58
        case 4176: if ((b(((b(((b(((b((8.5) < (f.fVar36))) != 0) && ((b((f.dVar48) < (7.8))) != 0))) != 0) || ((b(((b((f.fVar60) < (2.0))) != 0) && ((b((39.0) < (f.fVar71))) != 0))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar36) < (8.5))) != 0) || ((b((readF32(f.param_1.plus(0x274))) < (3.5))) != 0))) != 0) && ((b((39.0) < (f.fVar71))) != 0))) != 0) || ((b(((b(((b((8.2) < (f.dVar33))) != 0) && ((b((8.2) < (f.dVar48))) != 0))) != 0) && ((b((f.fVar60) < (2.0))) != 0))) != 0))) != 0))) != 0) { return 4175 } else { return 4174 }
        case 4177: if ((b(((b(((b(((b((f.dVar32) <= (DAT_0012ce40))) != 0) || ((b((f.dVar33) <= (DAT_0012cd18))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar48 = readF32(f.param_1.plus(0x1d4)); return readF32(f.param_1.plus(0x1d4)) })(); return b((f.dVar48) <= (DAT_0012cd18)) })()) != 0))) != 0) || ((b(((b(((b((f.fVar78) <= (3.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar71 = f32(readF32(f.param_1.plus(0x18c))); return f32(readF32(f.param_1.plus(0x18c))) })(); return b((48.0) <= (f.fVar71)) })()) != 0))) != 0) || ((b(((b((3.9) <= (f.dVar31))) != 0) || ((b(((b((readF32(f.param_1.plus(0x178))) <= (2.4))) != 0) || ((b((((f.fVar24) - (f.fVar78))) <= (DAT_0012cdf0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 4173 } else { return 4176 }
        case 4178: f.dVar33 = f.fVar36; return 4177
        case 4179: return 69
        case 4180: f.fVar22 = f32(f32(f.dVar31)); return 4179
        case 4181: f.dVar31 = ((f.dVar62) * (DAT_0012ce38)); return 45
        case 4182: if ((b(((b(((b(((b(((b((8.5) < (f.fVar36))) != 0) && ((b((8.5) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0) && ((b(((b((DAT_0012ce40) < (f.dVar32))) != 0) && ((b(((b(((b((7.8) < (f.dVar39))) != 0) && ((b((6.0) < (f.fVar78))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x18c))) < (72.0))) != 0))) != 0))) != 0))) != 0) && ((b((3.9) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0) || ((b(((b(((b(((b((7.5) < (f.fVar36))) != 0) && ((b((7.5) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0) && ((b(((b((8.0) < (f.fVar55))) != 0) && ((b(((b((9.0) < (f.fVar78))) != 0) && ((b((readF32(f.param_1.plus(0x18c))) < (42.0))) != 0))) != 0))) != 0))) != 0) && ((b((4.5) < (readF32(f.param_1.plus(0x274))))) != 0))) != 0))) != 0) { return 4181 } else { return 4178 }
        case 4183: f.fVar36 = f32(readF32(f.param_1.plus(0x1d8))); return 4182
        case 4184: f.fVar22 = f32(f32(((f.dVar31) + (f.dVar62)))); return 69
        case 4185: f.dVar31 = ((((f.dVar31) + (-(3.5)))) / (f.dVar31)); return 64
        case 4186: return 69
        case 4187: f.fVar22 = f32(((f.fVar40) + (f.fVar78))); return 4186
        case 4188: f.fVar78 = f32(((((f.fVar78) + (-(3.0)))) / (f.fVar78))); return 63
        case 4189: return 58
        case 4190: if ((b((f.fVar78) <= (3.0))) != 0) { return 4189 } else { return 4188 }
        case 4191: if ((b((f.fVar78) <= (3.5))) != 0) { return 4190 } else { return 4185 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep131(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4192: return 45
        case 4193: f.dVar31 = ((f.dVar31) + (f.dVar62)); return 4192
        case 4194: f.dVar31 = ((((f.dVar31) + (-(3.9)))) / (f.dVar31)); return 62
        case 4195: if ((b((3.9) < (f.dVar31))) != 0) { return 4194 } else { return 4191 }
        case 4196: return 44
        case 4197: if ((b(((b(((b(((b(((b(((b((84.0) <= (readF32(f.param_1.plus(8))))) != 0) || ((b((readF32(f.param_1.plus(0x1d8))) <= (8.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1d4))) <= (8.0))) != 0))) != 0) || ((b(((b((4.5) <= (f.fVar78))) != 0) || ((b((f.dVar31) <= (2.8))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x178))) <= (DAT_0012cca8))) != 0))) != 0) || ((b((39.0) <= (readF32(f.param_1.plus(0x18c))))) != 0))) != 0) { return 4196 } else { return 4195 }
        case 4198: return 58
        case 4199: return 60
        case 4200: f.dVar42 = -(2.8); return 4199
        case 4201: if ((b(((b((8.5) <= (readF32(f.param_1.plus(0x1d8))))) != 0) || ((b((readF32(f.param_1.plus(0x18c))) <= (39.0))) != 0))) != 0) { return 4200 } else { return 4198 }
        case 4202: if ((b(((b(((b((readF32(f.param_1.plus(8))) < (60.0))) != 0) && ((b((7.8) < (readF32(f.param_1.plus(0x1d8))))) != 0))) != 0) && ((b(((b(((b((f.fVar78) < (3.5))) != 0) && ((b(((b((3.0) < (f.fVar78))) != 0) && ((b((7.8) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0))) != 0) && ((b((2.8) < (readF32(f.param_1.plus(0x178))))) != 0))) != 0))) != 0) { return 4201 } else { return 4197 }
        case 4203: if ((b((f.dVar32) <= (DAT_0012ce18))) != 0) { return 44 } else { return 4202 }
        case 4204: f.dVar31 = f.fVar78; return 4203
        case 4205: f.dVar32 = f.fVar60; return 4204
        case 4206: f.fVar60 = f32(((f.fVar60) - (f.fVar78))); return 4205
        case 4207: f.fVar78 = f32(readF32(f.param_1.plus(0x170))); return 4206
        case 4208: f.fVar22 = f32(f32(((f.dVar32) + (f.dVar62)))); return 69
        case 4209: f.dVar32 = ((((f.dVar32) + (-(3.8)))) / (f.dVar32)); return 65
        case 4210: return 47
        case 4211: return 58
        case 4212: writeF32(f.param_1.plus(0x208), f32(f.fVar22)); return 4211
        case 4213: f.fVar22 = f32(f32(((((((f.dVar39) + (DAT_0012cf40))) / (f.dVar39))) + (f.dVar62)))); return 4212
        case 4214: if ((b((6.8) < (f.fVar78))) != 0) { return 4213 } else { return 4210 }
        case 4215: return 58
        case 4216: if ((b(((b(((b(((b((7.8) <= (f.fVar78))) != 0) || ((b((f.dVar39) <= (DAT_0012cf18))) != 0))) != 0) || ((b(((b((f.fVar25) <= (48.0))) != 0) || ((b(((b((7.8) <= (readF32(f.param_1.plus(0x1d8))))) != 0) || ((b((0.3) < (f.fVar71))) != 0))) != 0))) != 0))) != 0) || ((b((7.0) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0) { return 4215 } else { return 4214 }
        case 4217: if ((b(((b((4.5) <= (f.fVar36))) != 0) || ((b(((b(((b((f.dVar32) <= (3.8))) != 0) || ((b((((f.fVar60) - (f.fVar36))) <= (DAT_0012cc40))) != 0))) != 0) || ((b((66.0) <= (f.fVar25))) != 0))) != 0))) != 0) { return 4216 } else { return 4209 }
        case 4218: f.fVar22 = f32(f32(((f.dVar42) + (f.dVar62)))); return 69
        case 4219: f.dVar42 = ((((f.fVar24) + (-(4.5)))) / (f.fVar24)); return 66
        case 4220: if ((b(((b((f.fVar24) <= (5.0))) != 0) || ((b((f.dVar31) <= (5.6))) != 0))) != 0) { return 4217 } else { return 4219 }
        case 4221: f.fVar22 = f32(f32(((f.dVar31) + (f.dVar62)))); return 69
        case 4222: f.dVar31 = ((((f.dVar42) + (f.dVar31))) / (f.dVar31)); return 67
        case 4223: f.dVar42 = -(5.3); return 4222
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep132(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4224: if ((b(!((f.bVar12) != 0))) != 0) { return 4223 } else { return 4222 }
        case 4225: f.bVar12 = b((b((f.fVar23) < (0.6))) != 0); return 4224
        case 4226: if ((b(((b((f.fVar71) < (0.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar23)).isNaN)) != 0)) })()) != 0))) != 0) { return 4225 } else { return 4224 }
        case 4227: f.bVar12 = b((0) != 0); return 4226
        case 4228: f.dVar42 = -(5.1); return 4227
        case 4229: if ((b((f.fVar54) <= (6.0))) != 0) { return 4228 } else { return 4227 }
        case 4230: f.dVar42 = -(5.5); return 4229
        case 4231: return 58
        case 4232: if ((b(((b((f.fVar36) < (5.0))) != 0) && ((b((7.0) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0) { return 4231 } else { return 4230 }
        case 4233: f.fVar22 = f32(((f.fVar40) + (f.fVar36))); return 69
        case 4234: f.fVar36 = f32(((2.0) / (f.fVar36))); return 68
        case 4235: if ((b(((b((readF32(f.param_1.plus(0x150))) <= (15.0))) != 0) || ((b((f.fVar36) <= (6.0))) != 0))) != 0) { return 4232 } else { return 4234 }
        case 4236: if ((b(((b(((b((f.dVar32) <= (DAT_0012ce60))) != 0) || ((b((0.6) <= (abs(f.fVar71)))) != 0))) != 0) || ((b(((b((8.0) <= (f.fVar78))) != 0) || ((b((f.dVar31) <= (5.6))) != 0))) != 0))) != 0) { return 4220 } else { return 4235 }
        case 4237: f.dVar31 = f.fVar54; return 4236
        case 4238: f.dVar32 = f.fVar36; return 4237
        case 4239: return 43
        case 4240: if ((b(((b(((b((DAT_0012cdc0) <= (f.fVar71))) != 0) || ((b((f.fVar78) <= (6.6))) != 0))) != 0) || ((b(((b((f.fVar60) <= (f.fVar24))) != 0) || ((b(((b(((b((6.0) <= (f.fVar24))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar25 = f32(readF32(f.param_1.plus(0x18c))); return f32(readF32(f.param_1.plus(0x18c))) })(); return b((f.fVar25) <= (66.0)) })()) != 0))) != 0) || ((b((10.0) <= (readF32(f.param_1.plus(0x22c))))) != 0))) != 0))) != 0))) != 0) { return 4239 } else { return 4238 }
        case 4241: f.fVar71 = f32(((f.fVar24) - (f.fVar36))); return 4240
        case 4242: f.fVar36 = f32(readF32(f.param_1.plus(0x170))); return 4241
        case 4243: if ((b(((b(((b((1.0) <= (f.fVar23))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar78 = f32(readF32(f.param_1.plus(0x230))); return f32(readF32(f.param_1.plus(0x230))) })(); return b((2.0) <= (((f.fVar78) - (f.fVar55)))) })()) != 0))) != 0) || ((b((5.5) <= (((readF32(f.param_1.plus(0x150))) - (f.fVar24))))) != 0))) != 0) { return 43 } else { return 4242 }
        case 4244: f.dVar42 = DAT_0012cf20; return 4243
        case 4245: f.dVar62 = f.fVar40; return 4244
        case 4246: f.fVar23 = f32(((f.fVar60) - (f.fVar24))); return 4245
        case 4247: f.fVar24 = f32(readF32(f.param_1.plus(0x154))); return 4246
        case 4248: f.fVar60 = f32(readF32(f.param_1.plus(0x13c))); return 4247
        case 4249: return 58
        case 4250: if ((b(((b(((b((f.dVar53) <= (11.2))) != 0) && ((b((f.param_12) <= (10.5))) != 0))) != 0) || ((b((2) < (readI32(f.param_1.plus(0x210))))) != 0))) != 0) { return 4249 } else { return 4248 }
        case 4251: f.fVar57 = f32(readF32(f.param_1.plus(0x24c))); return 3984
        case 4252: f.fVar35 = f32(readF32(f.param_1.plus(0x248))); return 4251
        case 4253: return 70
        case 4254: if ((b((f.iVar15) == (1))) != 0) { return 4253 } else { return 71 }
        case 4255: if ((b(((b(((b((f.iVar16) == (0))) != 0) && ((b((f.iVar15) == (0))) != 0))) != 0) && ((b(uLt(((f.param_14) &- (0x361)), 0x7e0))) != 0))) != 0) { return 4250 } else { return 4254 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep133(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4256: f.iVar15 = readI32(f.param_1.plus(0x174)); return 4255
        case 4257: f.fVar22 = f32(f.fVar40); return 4256
        case 4258: writeI32(f.param_1.plus(0x210), 1); return 4257
        case 4259: writeF32(f.param_1.plus(0x208), f32(f.fVar40)); return 4258
        case 4260: if ((b(((b(((b((readI32(f.param_1.plus(0x174))) == (0))) != 0) && ((b(((b(((({ () -> Int32 in _ = ({ () -> Double in f.fVar23 = f32(((f.fVar55) + (((((readF32(f.param_1.plus(0x230))) - (f.fVar54))) - (f.fVar54))))); return f32(((f.fVar55) + (((((readF32(f.param_1.plus(0x230))) - (f.fVar54))) - (f.fVar54))))) })(); return b(((b((f.dVar39) < (5.3))) != 0) && ((b((0.5) < (f.fVar23))) != 0)) })()) != 0) && ((b((10.0) < (readF32(f.param_1.plus(0x22c))))) != 0))) != 0) || ((b(((b(((b((f.dVar39) < (5.3))) != 0) && ((b((0.3) < (f.fVar23))) != 0))) != 0) && ((b((12.0) < (readF32(f.param_1.plus(0x22c))))) != 0))) != 0))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x170))) < (3.0))) != 0) && ((b((66.0) < (readF32(f.param_1.plus(0x18c))))) != 0))) != 0))) != 0) { return 4259 } else { return 4256 }
        case 4261: f.fVar22 = f32(f.fVar40); return 4256
        case 4262: writeF32(f.param_1.plus(0x208), f32(f.fVar40)); return 4261
        case 4263: if ((b(((b((readF32(f.param_1.plus(0x1d8))) <= (8.5))) != 0) || ((b(((b((readF32(f.param_1.plus(0x18c))) <= (72.0))) != 0) || ((b((readI32(f.param_1.plus(0x174))) != (0))) != 0))) != 0))) != 0) { return 4260 } else { return 4262 }
        case 4264: if ((b(((b((f.fVar40) < (f.fVar22))) != 0) && ((b((readI32(f.param_1.plus(0x210))) < (2))) != 0))) != 0) { return 4263 } else { return 4256 }
        case 4265: f.dVar39 = f.fVar55; return 4264
        case 4266: f.fVar40 = f32(readF32(f.param_1.plus(0x20c))); return 4265
        case 4267: f.fVar22 = f32(readF32(f.param_1.plus(0x208))); return 4266
        case 4268: f.local_178 = f.param_1.plus(0x1fc); return 4267
        case 4269: return 41
        case 4270: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4269
        case 4271: if ((b(((b((readI32(f.param_1.plus(0x174))) == (0))) != 0) && ((b((f.iVar19) < (1))) != 0))) != 0) { return 8 } else { return 42 }
        case 4272: f.iVar16 = f.iVar21; return 4271
        case 4273: return 18
        case 4274: if ((b((0xb3) < (f.param_14))) != 0) { return 4273 } else { return 7 }
        case 4275: f.bVar10 = b((0) != 0); return 6
        case 4276: f.iVar21 = readI32(f.param_1.plus(0x254)); return 4275
        case 4277: writeF32(f.param_1.plus(0x208), f32(f32(((f.fVar40) * (f.dVar39))))); return 5
        case 4278: f.dVar39 = DAT_0012ce78; return 4
        case 4279: f.bVar7 = b((1) != 0); return 4278
        case 4280: f.fVar40 = f32(readF32(f.param_1.plus(0x20c))); return 4279
        case 4281: return 14
        case 4282: if ((b(((b((0x11f) < (f.param_14))) != 0) || ((b((f.iVar19) != (1))) != 0))) != 0) { return 4281 } else { return 4280 }
        case 4283: f.bVar7 = b((b((f.param_14) < (0x120))) != 0); return 4282
        case 4284: f.bVar12 = b((b((f.iVar19) == (1))) != 0); return 4283
        case 4285: f.iVar19 = readI32(f.param_1.plus(0x1fc)); return 4284
        case 4286: writeI32(f.param_1.plus(0x1fc), 0); return 3
        case 4287: if ((b(((b((3.5) < (f.fVar40))) != 0) && ((b((((readF32(f.param_1.plus(0x1d8))) - (readF32(f.param_1.plus(0x1d4))))) <= (1.0))) != 0))) != 0) { return 4286 } else { return 3 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep134(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4288: return 1
        case 4289: if ((b((0x240) < (f.param_14))) != 0) { return 4288 } else { return 2 }
        case 4290: return 11
        case 4291: if ((b(((b(((b(((b((DAT_0012cca8) < (f.fVar22))) != 0) && ((b((f.param_12) < (11.5))) != 0))) != 0) && ((b((0.0) < (f.param_12))) != 0))) != 0) && ((b((f.param_14) < (0x360))) != 0))) != 0) { return 4290 } else { return 4289 }
        case 4292: return 13
        case 4293: writeI32(f.param_1.plus(0x210), 1); return 4292
        case 4294: writeI32(f.param_1.plus(0x254), 1); return 4293
        case 4295: if ((b(((b((((readF32(f.param_1.plus(0x13c))) - (readF32(f.param_1.plus(0x170))))) <= (2.0))) != 0) || ((b((60.0) <= (f.fVar24))) != 0))) != 0) { return 4294 } else { return 4292 }
        case 4296: writeI32(f.param_1.plus(0x210), 2); return 4292
        case 4297: writeF32(f.param_1.plus(0x208), f32(f32(((((f.dVar39) + (1.0))) * (readF32(f.param_1.plus(0x20c))))))); return 4292
        case 4298: writeI32(f.param_1.plus(0x210), f.uVar30); return 4297
        case 4299: f.dVar39 = ((Double((((f.param_14) / (0x120))))) * (DAT_0012ce70)); return 4298
        case 4300: f.uVar30 = 2; return 4299
        case 4301: f.uVar30 = 1; return 4299
        case 4302: if ((b((36.0) <= (readF32(f.param_1.plus(0x18c))))) != 0) { return 4300 } else { return 4301 }
        case 4303: if ((f.bVar7) != 0) { return 4296 } else { return 4302 }
        case 4304: writeI32(f.param_1.plus(0x254), 1); return 4303
        case 4305: f.bVar7 = b((b((DAT_0012ccb8) <= (((readF32(f.param_1.plus(4))) / (f.fVar40))))) != 0); return 4304
        case 4306: if ((b(((b((0.75) <= (((f.fVar23) / (f.fVar40))))) != 0) || ((b((readI32(f.param_1.plus(0x174))) != (0))) != 0))) != 0) { return 4295 } else { return 4305 }
        case 4307: if ((b(((b(((b(((b(((b((readF32(f.param_1.plus(0x1d8))) <= (8.5))) != 0) && ((b((48.0) <= (f.fVar24))) != 0))) != 0) || ((b((84.0) <= (f.fVar24))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x170))) <= (DAT_0012cde0))) != 0) || ((b((42.0) <= (readF32(f.param_1.plus(0x18c))))) != 0))) != 0))) != 0) && ((b(((b(((b(((b((readF32(f.param_1.plus(0x1d8))) <= (8.0))) != 0) || ((b((60.0) <= (f.fVar24))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x170))) <= (DAT_0012cdf8))) != 0))) != 0) || ((b(((b((48.0) <= (readF32(f.param_1.plus(0x18c))))) != 0) || ((b((((readF32(f.param_1.plus(0x13c))) - (readF32(f.param_1.plus(0x170))))) <= (DAT_0012cca8))) != 0))) != 0))) != 0))) != 0) { return 4306 } else { return 4292 }
        case 4308: f.fVar24 = f32(readF32(f.param_1.plus(8))); return 4307
        case 4309: return 12
        case 4310: return 2
        case 4311: if ((b((f.param_14) < (0x360))) != 0) { return 4310 } else { return 4309 }
        case 4312: if ((b(((b(((b((f.fVar40) <= (f.fVar23))) != 0) || ((b((((f.fVar40) - (f.fVar23))) <= (0.5))) != 0))) != 0) || ((b((((((f.fVar40) - (f.fVar23))) / (f.fVar40))) <= (DAT_0012cc98))) != 0))) != 0) { return 4311 } else { return 4308 }
        case 4313: f.fVar23 = f32(readF32(f.param_1)); return 4312
        case 4314: return 11
        case 4315: if ((b((f.param_14) < (0x360))) != 0) { return 4314 } else { return 1 }
        case 4316: if ((b((f.fVar40) < (3.5))) != 0) { return 4315 } else { return 4291 }
        case 4317: f.fVar40 = f32(readF32(f.param_1.plus(0x178))); return 4316
        case 4318: return 11
        case 4319: if ((b(((b(((b(((b(((f.bVar7) != 0) && ((b((0.0) < (f.fVar55))) != 0))) != 0) && ((b((f.fVar55) < (5.8))) != 0))) != 0) && ((b(((b((13.0) < (readF32(f.param_1.plus(0x22c))))) != 0) && ((b((f.param_14) < (0x360))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1d4))) < (DAT_0012ce68))) != 0))) != 0) { return 4318 } else { return 4317 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep135(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4320: return 10
        case 4321: if ((b(((b((0.7) < (((f.fVar54) - (f.fVar55))))) != 0) && ((b(((b(((b(((b((f.fVar55) < (6.0))) != 0) && ((b((2.0) < (((((readF32(f.param_1.plus(0x230))) - (f.fVar54))) / (((f.fVar54) - (f.fVar55))))))) != 0))) != 0) && ((b((f.param_14) < (0x360))) != 0))) != 0) && ((b((0.0) < (f.fVar55))) != 0))) != 0))) != 0) { return 4320 } else { return 4319 }
        case 4322: f.bVar11 = b((0) != 0); return 0
        case 4323: f.bVar7 = b((0) != 0); return 4322
        case 4324: f.fVar55 = f32(readF32(f.param_1.plus(0x234))); return 4323
        case 4325: return 9
        case 4326: f.bVar11 = b((0) != 0); return 4325
        case 4327: if ((b((5) < (f.param_14))) != 0) { return 4326 } else { return 4324 }
        case 4328: return 9
        case 4329: f.bVar11 = b((1) != 0); return 4328
        case 4330: writeI32(f.param_1.plus(0x1fc), 1); return 4328
        case 4331: writeI32(f.param_1.plus(0x210), 1); return 4330
        case 4332: writeI32(f.param_1.plus(0x254), 1); return 4331
        case 4333: if ((b((42.0) <= (readF32(f.param_1.plus(0x18c))))) != 0) { return 4332 } else { return 4328 }
        case 4334: f.bVar11 = b((1) != 0); return 4333
        case 4335: if ((b(((b(((b((readF32(f.param_1.plus(4))) <= (readF32(f.param_1)))) != 0) || ((b((((readF32(f.param_1.plus(4))) / (readF32(f.param_1)))) <= (1.2))) != 0))) != 0) || ((b((9.0) <= (readF32(f.param_1.plus(0x1d8))))) != 0))) != 0) { return 4329 } else { return 4334 }
        case 4336: if ((b(uLt(((f.param_14) &- (0x121)), 0x11f))) != 0) { return 4335 } else { return 4327 }
        case 4337: f.bVar8 = b((b((0x120) < (f.param_14))) != 0); return 4336
        case 4338: f.bVar9 = b((b((f.param_14) < (0x240))) != 0); return 4337
        case 4339: f.iVar16 = f.iVar21; return 42
        case 4340: writeF32(f.param_1.plus(0x208), f32(f.fVar22)); return 4339
        case 4341: return 42
        case 4342: if ((b((readF32(f.param_1.plus(0x208))) < (f.fVar22))) != 0) { return 4341 } else { return 41 }
        case 4343: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4342
        case 4344: return 8
        case 4345: if ((b((readI32(f.param_1.plus(0x210))) != (2))) != 0) { return 4344 } else { return 4343 }
        case 4346: return 42
        case 4347: if ((b(((b((0) < (f.iVar19))) != 0) || ((b((f.iVar15) != (0))) != 0))) != 0) { return 4346 } else { return 4345 }
        case 4348: return 42
        case 4349: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4348
        case 4350: f.dVar39 = Foundation.exp(((((((f.dVar39) + (-(11.5)))) * (DAT_0012cea0))) * (f.fVar22))); return 4349
        case 4351: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4350
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep136(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4352: return 36
        case 4353: f.dVar39 = f.fVar40; return 4352
        case 4354: f.fVar40 = f32(((f.param_12) + (-(11.0)))); return 40
        case 4355: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4354
        case 4356: return 37
        case 4357: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4356
        case 4358: return 38
        case 4359: if ((b((f.param_12) <= (9.0))) != 0) { return 4358 } else { return 4357 }
        case 4360: if ((b((f.param_12) <= (10.0))) != 0) { return 4359 } else { return 4355 }
        case 4361: if ((b((f.param_12) <= (11.0))) != 0) { return 4360 } else { return 4351 }
        case 4362: if ((b(((b((f.iVar15) == (0))) != 0) && ((b(((b((f.fVar54) <= (8.0))) != 0) || ((b((readF32(f.param_1.plus(0x170))) <= (8.0))) != 0))) != 0))) != 0) { return 4361 } else { return 4348 }
        case 4363: if ((b(((b(((b((f.param_13) == (0.5))) != 0) && ((b((f.param_12) < (11.0))) != 0))) != 0) && ((b((0xc60) < (f.param_14))) != 0))) != 0) { return 4362 } else { return 4347 }
        case 4364: return 42
        case 4365: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4364
        case 4366: f.dVar39 = Foundation.exp(((((f.dVar39) * (DAT_0012cea0))) * (f.fVar22))); return 4365
        case 4367: f.dVar39 = ((f.dVar39) + (-(11.5))); return 39
        case 4368: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4367
        case 4369: f.dVar39 = ((f.param_12) + (-(10.0))); return 39
        case 4370: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4369
        case 4371: return 40
        case 4372: f.fVar40 = f32(((f.param_12) + (-(9.0)))); return 4371
        case 4373: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4372
        case 4374: f.fVar40 = f32(((f.param_12) + (-(8.0)))); return 4371
        case 4375: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4374
        case 4376: return 42
        case 4377: writeI32(f.param_1.plus(0x208), readI32(f.param_1.plus(0x20c))); return 4376
        case 4378: if ((b((f.param_12) <= (7.0))) != 0) { return 4377 } else { return 4375 }
        case 4379: if ((b((8.0) < (f.param_12))) != 0) { return 4373 } else { return 4378 }
        case 4380: if ((b((f.param_12) <= (9.0))) != 0) { return 4379 } else { return 4370 }
        case 4381: return 35
        case 4382: f.fVar40 = f32(((f.param_12) + (-(11.0)))); return 4381
        case 4383: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4382
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep137(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4384: if ((b((10.0) < (f.param_12))) != 0) { return 4383 } else { return 4380 }
        case 4385: if ((b((11.0) < (f.param_12))) != 0) { return 4368 } else { return 4384 }
        case 4386: if ((b(((b(((b(((b((3.0) < (f.fVar22))) != 0) && ((b((f.param_11) < (14.5))) != 0))) != 0) && ((b((f.param_12) < (11.5))) != 0))) != 0) && ((b(((b((f.param_13) == (0.5))) != 0) && ((b((f.iVar15) == (0))) != 0))) != 0))) != 0) { return 4385 } else { return 4363 }
        case 4387: return 42
        case 4388: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4387
        case 4389: f.dVar39 = Foundation.exp(((((f.fVar40) * (DAT_0012cea0))) * (f.fVar22))); return 4388
        case 4390: f.fVar40 = f32(((f.param_12) + (-(8.0)))); return 4389
        case 4391: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4390
        case 4392: return 33
        case 4393: if ((b((f.param_12) <= (7.0))) != 0) { return 4392 } else { return 4391 }
        case 4394: f.fVar40 = f32(((f.param_12) + (-(9.0)))); return 4389
        case 4395: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4394
        case 4396: if ((b((f.param_12) <= (8.0))) != 0) { return 4393 } else { return 4395 }
        case 4397: return 36
        case 4398: f.dVar39 = ((f.param_12) + (-(10.0))); return 4397
        case 4399: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 37
        case 4400: if ((b((9.0) < (f.param_12))) != 0) { return 4399 } else { return 38 }
        case 4401: return 40
        case 4402: f.fVar40 = f32(((f.param_12) + (-(11.0)))); return 4401
        case 4403: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4402
        case 4404: if ((b((10.0) < (f.param_12))) != 0) { return 4403 } else { return 4400 }
        case 4405: return 35
        case 4406: f.fVar40 = f32(((f.param_12) + (-(12.0)))); return 4405
        case 4407: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4406
        case 4408: if ((b((11.0) < (f.param_12))) != 0) { return 4407 } else { return 4404 }
        case 4409: if ((b(((b((f.fVar54) <= (8.0))) != 0) || ((b((readF32(f.param_1.plus(0x170))) <= (8.0))) != 0))) != 0) { return 4408 } else { return 4387 }
        case 4410: if ((b(((b(((b(((b((f.param_12) < (10.5))) != 0) && ((b((DAT_0012ce10) < (f.dVar31))) != 0))) != 0) && ((b((f.param_11) < (14.5))) != 0))) != 0) && ((b(((b(((b((DAT_0012cc98) < (abs(((f.fVar40) + (f.param_12)))))) != 0) && ((b((f.param_13) == (0.5))) != 0))) != 0) && ((b(((b((readI32(f.param_1.plus(0x210))) == (0))) != 0) && ((b((f.iVar15) == (0))) != 0))) != 0))) != 0))) != 0) { return 4409 } else { return 4386 }
        case 4411: return 42
        case 4412: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4411
        case 4413: f.dVar39 = Foundation.exp(((((f.dVar39) * (DAT_0012cea0))) * (f.fVar22))); return 4412
        case 4414: f.dVar39 = ((f.dVar39) + (-(11.5))); return 36
        case 4415: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4414
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep138(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4416: return 40
        case 4417: f.fVar40 = f32(((f.param_12) + (-(11.0)))); return 4416
        case 4418: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4417
        case 4419: if ((b((f.param_12) < (10.5))) != 0) { return 4418 } else { return 4415 }
        case 4420: return 26
        case 4421: f.dVar39 = ((f.dVar39) + (f.dVar42)); return 4420
        case 4422: f.dVar42 = -(9.2); return 4421
        case 4423: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4422
        case 4424: return 33
        case 4425: return 32
        case 4426: f.dVar39 = ((f.dVar39) + (-(8.2))); return 4425
        case 4427: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4426
        case 4428: if ((b((7.0) < (f.param_12))) != 0) { return 4427 } else { return 4424 }
        case 4429: if ((b((f.param_12) <= (8.0))) != 0) { return 4428 } else { return 4423 }
        case 4430: f.dVar42 = -(9.5); return 4421
        case 4431: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4430
        case 4432: return 42
        case 4433: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4432
        case 4434: f.dVar39 = Foundation.exp(((((((f.param_12) + (-(10.0)))) * (DAT_0012cea0))) * (f.fVar22))); return 4433
        case 4435: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4434
        case 4436: return 29
        case 4437: f.dVar39 = ((f.dVar39) + (-(10.2))); return 4436
        case 4438: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4437
        case 4439: if ((b(((b((f.dVar53) <= (DAT_0012cec8))) != 0) && ((b((f.dVar42) <= (DAT_0012ced0))) != 0))) != 0) { return 4438 } else { return 4435 }
        case 4440: if ((b((9.5) <= (f.param_12))) != 0) { return 4439 } else { return 4431 }
        case 4441: if ((b((f.param_12) <= (9.0))) != 0) { return 4429 } else { return 4440 }
        case 4442: if ((b((f.param_12) <= (10.0))) != 0) { return 4441 } else { return 4419 }
        case 4443: return 39
        case 4444: f.dVar39 = f.fVar40; return 4443
        case 4445: f.fVar40 = f32(((f.param_12) + (-(12.0)))); return 35
        case 4446: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4445
        case 4447: if ((b((11.0) < (f.param_12))) != 0) { return 4446 } else { return 4442 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep139(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4448: if ((b(((b((f.fVar54) <= (8.0))) != 0) || ((b((readF32(f.param_1.plus(0x170))) <= (8.0))) != 0))) != 0) { return 4447 } else { return 4411 }
        case 4449: if ((b(((b(((b(((b(((b((f.param_12) < (11.0))) != 0) && ((b((3.0) < (f.fVar22))) != 0))) != 0) && ((b(((b((f.param_11) < (14.5))) != 0) || ((b(((b((f.dVar62) < (6.3))) != 0) && ((b((7.5) < (f.fVar23))) != 0))) != 0))) != 0))) != 0) && ((b((f.param_13) == (0.5))) != 0))) != 0) && ((b((f.iVar15) == (0))) != 0))) != 0) { return 4448 } else { return 4410 }
        case 4450: return 42
        case 4451: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4450
        case 4452: f.dVar39 = Foundation.exp(((((f.dVar39) * (DAT_0012cea0))) * (f.fVar22))); return 4451
        case 4453: f.dVar39 = ((f.param_10) + (-(12.0))); return 29
        case 4454: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4453
        case 4455: return 31
        case 4456: if ((b(((b(((b((f.param_10) <= (11.5))) != 0) && ((b((10.5) <= (f.param_12))) != 0))) != 0) && ((b(((b((5.0) <= (f.fVar55))) != 0) || ((b((f.fVar23) <= (6.5))) != 0))) != 0))) != 0) { return 4455 } else { return 4454 }
        case 4457: return 32
        case 4458: f.dVar39 = ((f.dVar53) + (-(12.2))); return 4457
        case 4459: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4458
        case 4460: if ((b((11.5) <= (f.param_10))) != 0) { return 4459 } else { return 4454 }
        case 4461: return 28
        case 4462: if ((b((11.5) <= (f.param_10))) != 0) { return 4461 } else { return 4454 }
        case 4463: if ((b((10.2) <= (f.dVar39))) != 0) { return 4460 } else { return 4462 }
        case 4464: return 27
        case 4465: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4464
        case 4466: f.dVar42 = DAT_0012cea8; return 28
        case 4467: if ((b(((b((DAT_0012cec0) < (f.dVar53))) != 0) && ((b((f.param_12) < (10.5))) != 0))) != 0) { return 4466 } else { return 28 }
        case 4468: if ((b((12.0) < (f.param_10))) != 0) { return 4467 } else { return 4463 }
        case 4469: if ((b(((b((f.dVar53) <= (DAT_0012ceb8))) != 0) || ((b((abs(((f.fVar40) + (f.param_12)))) <= (0.3))) != 0))) != 0) { return 4456 } else { return 4468 }
        case 4470: return 32
        case 4471: f.dVar39 = ((f.dVar53) + (f.dVar42)); return 4470
        case 4472: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 27
        case 4473: return 30
        case 4474: f.fVar40 = f32(((f.param_10) + (-(12.0)))); return 4473
        case 4475: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4474
        case 4476: if ((b((f.param_10) <= (11.5))) != 0) { return 4475 } else { return 4472 }
        case 4477: if ((b(((b((f.param_12) < (10.5))) != 0) && ((b((((f.fVar55) - (readF32(f.param_1.plus(0x170))))) < (DAT_0012ccb8))) != 0))) != 0) { return 4476 } else { return 4469 }
        case 4478: f.dVar42 = -(12.5); return 4477
        case 4479: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4450
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep140(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4480: f.dVar39 = Foundation.exp(((((f.dVar39) * (DAT_0012cea0))) * (f.fVar22))); return 4479
        case 4481: f.dVar39 = f.fVar40; return 32
        case 4482: f.fVar40 = f32(((f.param_10) + (-(11.0)))); return 30
        case 4483: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4482
        case 4484: f.dVar39 = ((f.dVar53) + (-(11.5))); return 32
        case 4485: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4484
        case 4486: if ((b((f.param_10) <= (10.5))) != 0) { return 4483 } else { return 31 }
        case 4487: writeI32(f.param_1.plus(0x208), readI32(f.param_1.plus(0x20c))); return 4450
        case 4488: return 32
        case 4489: f.dVar39 = ((f.dVar53) + (-(10.5))); return 4488
        case 4490: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4489
        case 4491: f.dVar39 = ((f.param_10) + (-(10.0))); return 4488
        case 4492: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4491
        case 4493: if ((b((9.5) < (f.param_10))) != 0) { return 4490 } else { return 4492 }
        case 4494: if ((b((9.0) < (f.param_10))) != 0) { return 4493 } else { return 33 }
        case 4495: if ((b((10.0) < (f.param_10))) != 0) { return 4486 } else { return 4494 }
        case 4496: if ((b((11.0) < (f.param_10))) != 0) { return 4478 } else { return 4495 }
        case 4497: return 42
        case 4498: if ((b(((b(((b((12.0) < (f.param_10))) != 0) && ((b((10.5) < (f.param_12))) != 0))) != 0) || ((b(((b((8.0) < (f.fVar54))) != 0) && ((b((8.0) < (readF32(f.param_1.plus(0x170))))) != 0))) != 0))) != 0) { return 4497 } else { return 4496 }
        case 4499: return 34
        case 4500: if ((b(((b(((b((14.5) <= (f.param_11))) != 0) || ((b((11.0) <= (f.param_12))) != 0))) != 0) || ((b(((b(((b((13.0) <= (f.param_11))) != 0) && ((b((DAT_0012ceb0) <= (f.dVar39))) != 0))) != 0) || ((b(((b((9.0) <= (f.fVar54))) != 0) || ((b(((b((readI32(f.param_1.plus(0x210))) != (0))) != 0) || ((b(!((f.bVar12) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 4499 } else { return 4498 }
        case 4501: if ((b(((b((2.3) < (f.dVar31))) != 0) && ((b(((b(((b((f.dVar39) < (DAT_0012ceb0))) != 0) || ((b((DAT_0012cdc8) < (((f.fVar40) + (f.param_12))))) != 0))) != 0) || ((b((f.dVar62) < (5.3))) != 0))) != 0))) != 0) { return 4500 } else { return 34 }
        case 4502: return 42
        case 4503: writeI32(f.param_1.plus(0x208), readI32(f.param_1.plus(0x20c))); return 4502
        case 4504: if ((b(((b(((b(((b((5.5) < (f.fVar55))) != 0) && ((b((f.param_12) < (10.5))) != 0))) != 0) && ((b((f.fVar23) < (8.0))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1d4))) < (6.8))) != 0) && ((f.bVar12) != 0))) != 0))) != 0) { return 4503 } else { return 4501 }
        case 4505: return 42
        case 4506: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4505
        case 4507: f.dVar39 = Foundation.exp(((((f.dVar39) * (DAT_0012cea0))) * (f.fVar22))); return 4506
        case 4508: f.dVar39 = ((f.dVar53) + (-(11.5))); return 26
        case 4509: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4508
        case 4510: return 42
        case 4511: writeI32(f.param_1.plus(0x208), readI32(f.param_1.plus(0x20c))); return 4510
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep141(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4512: if ((b((f.param_10) <= (10.0))) != 0) { return 4511 } else { return 4509 }
        case 4513: f.dVar39 = ((f.param_10) + (-(12.0))); return 26
        case 4514: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4513
        case 4515: if ((b((f.param_10) <= (11.0))) != 0) { return 4512 } else { return 4514 }
        case 4516: return 25
        case 4517: f.dVar39 = ((f.param_10) + (-(12.0))); return 4516
        case 4518: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4517
        case 4519: if ((b((12.0) < (f.param_10))) != 0) { return 4518 } else { return 4515 }
        case 4520: return 25
        case 4521: f.dVar39 = ((f.dVar53) + (DAT_0012cea8)); return 4520
        case 4522: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4521
        case 4523: if ((b((13.0) < (f.param_10))) != 0) { return 4522 } else { return 4519 }
        case 4524: return 42
        case 4525: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4524
        case 4526: f.dVar39 = Foundation.exp(((((f.dVar39) * (DAT_0012cea0))) * (f.fVar22))); return 4525
        case 4527: f.dVar39 = ((f.dVar53) + (-(13.5))); return 25
        case 4528: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4527
        case 4529: if ((b((14.0) < (f.param_10))) != 0) { return 4528 } else { return 4523 }
        case 4530: return 42
        case 4531: if ((b((15.0) < (f.param_10))) != 0) { return 4530 } else { return 4529 }
        case 4532: if ((b(((b((4.0) < (f.fVar22))) != 0) && ((b(((b(((b((f.param_11) < (13.2))) != 0) && ((b((0.5) < (((f.fVar40) + (f.param_12))))) != 0))) != 0) && ((f.bVar12) != 0))) != 0))) != 0) { return 4531 } else { return 4504 }
        case 4533: return 24
        case 4534: if ((b(((b(((b((5.6) < (f.dVar62))) != 0) && ((b((f.fVar23) < (8.2))) != 0))) != 0) && ((f.bVar12) != 0))) != 0) { return 4533 } else { return 4532 }
        case 4535: f.fVar23 = f32(readF32(f.param_1.plus(0x230))); return 4534
        case 4536: f.bVar12 = b((b((f.iVar15) == (0))) != 0); return 4535
        case 4537: return 42
        case 4538: writeI32(f.param_1.plus(0x208), readI32(f.param_1.plus(0x20c))); return 4537
        case 4539: if ((b((f.iVar19) == (0))) != 0) { return 4538 } else { return 4537 }
        case 4540: if ((b(((b(((b((f.fVar22) < (1.5))) != 0) && ((b((readF32(f.param_1.plus(0x1d8))) < (7.0))) != 0))) != 0) && ((b((f.iVar15) == (0))) != 0))) != 0) { return 24 } else { return 4536 }
        case 4541: return 42
        case 4542: f.iVar16 = 0; return 4541
        case 4543: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4542
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep142(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4544: f.dVar39 = Foundation.exp(((((f.dVar39) * (DAT_0012cea0))) * (f.fVar22))); return 4543
        case 4545: f.dVar39 = ((f.dVar53) + (-(14.5))); return 4544
        case 4546: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4545
        case 4547: return 23
        case 4548: f.fVar40 = f32(((f.param_10) + (-(14.0)))); return 4547
        case 4549: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4548
        case 4550: return 42
        case 4551: f.iVar16 = 0; return 4550
        case 4552: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4551
        case 4553: f.dVar39 = Foundation.exp(((((f.dVar39) * (DAT_0012cea0))) * (f.fVar22))); return 4552
        case 4554: f.dVar39 = ((f.dVar53) + (f.dVar39)); return 22
        case 4555: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4554
        case 4556: f.dVar39 = DAT_0012ced8; return 4555
        case 4557: if ((b((13.5) < (f.param_10))) != 0) { return 4556 } else { return 4555 }
        case 4558: f.dVar39 = DAT_0012cea8; return 4557
        case 4559: if ((b((f.param_10) <= (14.0))) != 0) { return 4558 } else { return 4549 }
        case 4560: if ((b((f.param_10) <= (14.5))) != 0) { return 4559 } else { return 4546 }
        case 4561: f.dVar39 = f.fVar40; return 4544
        case 4562: f.fVar40 = f32(((f.param_10) + (-(15.0)))); return 23
        case 4563: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4562
        case 4564: if ((b((f.param_10) <= (15.0))) != 0) { return 4560 } else { return 4563 }
        case 4565: return 42
        case 4566: f.iVar16 = 0; return 4565
        case 4567: writeI32(f.param_1.plus(0x208), readI32(f.param_1.plus(0x20c))); return 4566
        case 4568: if ((b(((b(((b((readF32(f.param_1.plus(0x248))) < (0.3))) != 0) && ((b((((readF32(f.param_1.plus(0x24c))) + (readF32(f.param_1.plus(0x248))))) < (0.0))) != 0))) != 0) && ((b(((b(((b((-(0.35)) < (f.dVar42))) != 0) && ((b((readF32(f.param_1.plus(0x1d8))) < (7.3))) != 0))) != 0) || ((b(((b((-(0.35)) < (f.dVar42))) != 0) && ((b((readF32(f.param_1.plus(0x1d8))) < (7.3))) != 0))) != 0))) != 0))) != 0) { return 4567 } else { return 4564 }
        case 4569: return 20
        case 4570: if ((b(((b((f.param_14) < (0x360))) != 0) && ((b((f.iVar19) == (1))) != 0))) != 0) { return 4569 } else { return 4568 }
        case 4571: if ((b(((b(((b(((b(((b((0x240) < (f.param_14))) != 0) && ((b((14.0) < (f.param_11))) != 0))) != 0) && ((b(((b((13.0) < (f.param_10))) != 0) && ((b(((b((f.dVar31) < (2.3))) != 0) && ((b((f.iVar15) == (0))) != 0))) != 0))) != 0))) != 0) && ((b((1.5) < (f.fVar22))) != 0))) != 0) && ((b(((b(((b((f.param_10) < (14.0))) != 0) && ((b((1.2) < (f.dVar31))) != 0))) != 0) && ((b((f.iVar21) == (0))) != 0))) != 0))) != 0) { return 4570 } else { return 4540 }
        case 4572: f.dVar31 = f.fVar22; return 4571
        case 4573: return 42
        case 4574: f.iVar16 = 0; return 4573
        case 4575: return 22
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep143(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4576: f.dVar39 = ((f.param_10) + (-(15.0))); return 4575
        case 4577: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4576
        case 4578: f.dVar39 = ((f.dVar53) + (-(14.5))); return 4575
        case 4579: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4578
        case 4580: return 42
        case 4581: f.iVar16 = 0; return 4580
        case 4582: writeF32(f.param_1.plus(0x208), f32(f32(((f.dVar39) * (f.fVar22))))); return 4581
        case 4583: f.dVar39 = Foundation.exp(((((f.dVar39) * (DAT_0012cea0))) * (f.fVar22))); return 4582
        case 4584: f.dVar39 = ((f.dVar53) + (f.dVar39)); return 4583
        case 4585: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4584
        case 4586: f.dVar39 = DAT_0012cee8; return 4585
        case 4587: if ((b(((b(((b((f.param_10) <= (13.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar39 = DAT_0012cea8; return DAT_0012cea8 })(); return b((f.param_10) <= (13.0)) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar39 = DAT_0012cee0; return DAT_0012cee0 })(); return b((12.5) < (f.param_10)) })()) != 0))) != 0) { return 4586 } else { return 4585 }
        case 4588: f.dVar39 = DAT_0012cef0; return 4587
        case 4589: f.dVar39 = ((f.param_10) + (-(14.0))); return 4583
        case 4590: f.fVar22 = f32(readF32(f.param_1.plus(0x20c))); return 4589
        case 4591: if ((b((f.param_10) <= (14.0))) != 0) { return 4588 } else { return 4590 }
        case 4592: if ((b((f.param_10) <= (14.5))) != 0) { return 4591 } else { return 4579 }
        case 4593: if ((b((15.0) < (f.param_10))) != 0) { return 4577 } else { return 4592 }
        case 4594: if ((b((f.iVar19) != (1))) != 0) { return 4593 } else { return 20 }
        case 4595: return 42
        case 4596: writeF32(f.param_1.plus(0x208), f32(readF32(f.param_1.plus(0x20c)))); return 4595
        case 4597: if ((b((readF32(f.param_1.plus(0x20c))) <= (readF32(f.param_1.plus(0x208))))) != 0) { return 4596 } else { return 4595 }
        case 4598: f.iVar16 = 0; return 4597
        case 4599: if ((b(((b((readF32(f.param_1.plus(0x274))) < (3.5))) != 0) && ((b((48.0) < (readF32(f.param_1.plus(0x18c))))) != 0))) != 0) { return 4598 } else { return 4594 }
        case 4600: return 42
        case 4601: writeF32(f.param_1.plus(0x208), f32(readF32(f.param_1.plus(0x20c)))); return 4600
        case 4602: if ((b((readF32(f.param_1.plus(0x20c))) <= (readF32(f.param_1.plus(0x208))))) != 0) { return 4601 } else { return 4600 }
        case 4603: f.iVar16 = 0; return 4602
        case 4604: if ((b((readF32(f.param_1.plus(0x274))) < (2.8))) != 0) { return 4603 } else { return 4599 }
        case 4605: return 21
        case 4606: if ((b(((b((DAT_0012cc98) <= (((f.fVar40) + (f.param_12))))) != 0) || ((b((f.iVar21) != (0))) != 0))) != 0) { return 4605 } else { return 4604 }
        case 4607: return 21
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep144(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4608: if ((b((f.param_14) < (0x241))) != 0) { return 4607 } else { return 19 }
        case 4609: return 21
        case 4610: return 19
        case 4611: if ((b(((b((0x240) < (f.param_14))) != 0) && ((b((1.0) < (((f.fVar55) - (readF32(f.param_1.plus(0x170))))))) != 0))) != 0) { return 4610 } else { return 4609 }
        case 4612: if ((b((f.iVar19) != (0))) != 0) { return 4611 } else { return 4608 }
        case 4613: if ((b(((b(((b(((b((f.iVar15) == (0))) != 0) && ((b((13.1) < (f.param_11))) != 0))) != 0) && ((b((12.0) < (f.param_10))) != 0))) != 0) && ((b((f.fVar22) < (2.5))) != 0))) != 0) { return 4612 } else { return 21 }
        case 4614: f.fVar40 = f32(((f.fVar57) - (f.param_10))); return 4613
        case 4615: f.iVar15 = readI32(f.param_1.plus(0x174)); return 4614
        case 4616: return 8
        case 4617: return 42
        case 4618: if ((b((readI32(f.param_1.plus(0x210))) < (2))) != 0) { return 4617 } else { return 4616 }
        case 4619: if ((b(((b((13.0) < (f.param_12))) != 0) && ((b(((b((f.fVar57) < (0.6))) != 0) || ((b((f.fVar35) < (0.6))) != 0))) != 0))) != 0) { return 4618 } else { return 4615 }
        case 4620: return 42
        case 4621: if ((b(((b(((b(((b((f.dVar62) < (DAT_0012ce60))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar40 = f32(readF32(f.param_1.plus(0x170))); return f32(readF32(f.param_1.plus(0x170))) })(); return b(((b((f.fVar40) < (3.5))) != 0) && ((b((1.2) < (((f.fVar55) - (f.fVar40))))) != 0)) })()) != 0))) != 0) && ((b((3.0) < (f.fVar40))) != 0))) != 0) && ((b((6.5) < (readF32(f.param_1.plus(0x230))))) != 0))) != 0) { return 4620 } else { return 4619 }
        case 4622: f.iVar16 = f.iVar21; return 4621
        case 4623: f.dVar62 = f.fVar55; return 4622
        case 4624: return 7
        case 4625: if ((b((f.dVar42) <= (DAT_0012ce98))) != 0) { return 4624 } else { return 4623 }
        case 4626: f.dVar42 = readF32(f.param_1.plus(0x24c)); return 4625
        case 4627: return 7
        case 4628: if ((b(((b(((b((DAT_0012ce90) <= (f.dVar39))) != 0) && ((b((9.0) <= (f.fVar54))) != 0))) != 0) || ((b((9.5) <= (f.fVar55))) != 0))) != 0) { return 4627 } else { return 4626 }
        case 4629: f.dVar39 = f.param_12; return 4628
        case 4630: f.iVar21 = 1; return 18
        case 4631: writeF32(f.param_1.plus(0x208), f32(f32(((f.fVar40) * (f.dVar39))))); return 4630
        case 4632: f.dVar39 = DAT_0012ce80; return 17
        case 4633: f.fVar40 = f32(readF32(f.param_1.plus(0x20c))); return 4632
        case 4634: if ((b((readI32(f.param_1.plus(0x174))) == (0))) != 0) { return 4633 } else { return 4630 }
        case 4635: return 17
        case 4636: f.dVar39 = 0.95; return 4635
        case 4637: f.fVar40 = f32(readF32(f.param_1.plus(0x20c))); return 4636
        case 4638: if ((b((readI32(f.param_1.plus(0x174))) == (0))) != 0) { return 4637 } else { return 4630 }
        case 4639: return 18
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep145(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4640: if ((b((f.iVar21) != (1))) != 0) { return 4639 } else { return 4638 }
        case 4641: return 17
        case 4642: f.dVar39 = DAT_0012ce78; return 4641
        case 4643: f.fVar40 = f32(readF32(f.param_1.plus(0x20c))); return 4642
        case 4644: if ((b((readI32(f.param_1.plus(0x174))) == (0))) != 0) { return 4643 } else { return 4630 }
        case 4645: return 6
        case 4646: if ((b(((b((f.param_14) < (0xea1))) != 0) || ((b((f.iVar21) != (1))) != 0))) != 0) { return 4645 } else { return 4644 }
        case 4647: if ((b(uLt(((f.param_14) &- (0xd81)), 0x11f))) != 0) { return 4640 } else { return 4646 }
        case 4648: if ((b(((b(uLt(((f.param_14) &- (0xc61)), 0x11f))) != 0) && ((b((f.iVar21) == (1))) != 0))) != 0) { return 4634 } else { return 4647 }
        case 4649: f.iVar21 = readI32(f.param_1.plus(0x254)); return 4648
        case 4650: writeI32(f.param_1.plus(0x1fc), 1); return 4649
        case 4651: writeF32(f.param_1.plus(0x208), f32(f32(f.dVar39))); return 4650
        case 4652: writeI32(f.param_1.plus(0x210), 2); return 4651
        case 4653: f.dVar39 = ((readF32(f.param_1.plus(0x20c))) * (DAT_0012ce88)); return 4652
        case 4654: f.iVar19 = 1; return 4653
        case 4655: if ((b(((b(((b((f.fVar35) < (0.5))) != 0) && ((b((0x360) < (f.param_14))) != 0))) != 0) && ((b(((b((108.0) < (readF32(f.param_1.plus(8))))) != 0) && ((b((readF32(f.param_1.plus(0x170))) < (3.0))) != 0))) != 0))) != 0) { return 4654 } else { return 4649 }
        case 4656: writeI32(f.param_1.plus(0x208), readI32(f.param_1.plus(0x20c))); return 16
        case 4657: return 5
        case 4658: writeI32(f.param_1.plus(0x208), readI32(f.param_1.plus(0x20c))); return 4657
        case 4659: f.iVar19 = 0; return 4658
        case 4660: return 16
        case 4661: if ((b(((b(((b(((b((f.param_11) <= (13.2))) != 0) || ((b((f.iVar19) != (0))) != 0))) != 0) || ((b((f.param_12) <= (10.5))) != 0))) != 0) || ((b((0x35f) < (f.param_14))) != 0))) != 0) { return 4660 } else { return 4659 }
        case 4662: if ((b(((b((((b((f.param_14) < (0x361))) | ((f.bVar12) ^ 1))) != 0)) != 0) || ((b((readI32(f.param_1.plus(0x174))) != (0))) != 0))) != 0) { return 4661 } else { return 15 }
        case 4663: writeF32(f.param_1.plus(0x208), f32(f32(((readF32(f.param_1.plus(0x20c))) * (DAT_0012ce80))))); return 16
        case 4664: return 15
        case 4665: if ((b(((b((9.0) < (readF32(f.param_1.plus(0x1d8))))) != 0) && ((b((9.0) < (readF32(f.param_1.plus(0x1d4))))) != 0))) != 0) { return 4664 } else { return 4663 }
        case 4666: return 4
        case 4667: f.dVar39 = 0.95; return 4666
        case 4668: f.fVar40 = f32(readF32(f.param_1.plus(0x20c))); return 4667
        case 4669: if ((b((f.param_14) < (0x241))) != 0) { return 4668 } else { return 4665 }
        case 4670: if ((b(((b((0x360) < (f.param_14))) != 0) || ((b((((f.bVar12) ^ 1)) != 0)) != 0))) != 0) { return 4662 } else { return 4669 }
        case 4671: f.bVar10 = b((b((0x360) < (f.param_14))) != 0); return 4670
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep146(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4672: f.bVar12 = b((b((f.iVar19) == (1))) != 0); return 14
        case 4673: f.bVar7 = b((0) != 0); return 4672
        case 4674: f.iVar19 = readI32(f.param_1.plus(0x1fc)); return 4673
        case 4675: writeI32(f.param_1.plus(0x1fc), 0); return 13
        case 4676: return 3
        case 4677: writeI32(f.param_1.plus(0x1fc), 1); return 4676
        case 4678: if ((b(((b(((b(((b(((b((f.param_14) < (0x241))) != 0) || ((b((readF32(f.param_1.plus(0x1d8))) <= (9.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1d4))) <= (9.0))) != 0))) != 0) || ((b(((b((((readF32(f.param_1.plus(0x13c))) - (readF32(f.param_1.plus(0x170))))) <= (2.0))) != 0) || ((b((3.9) <= (readF32(f.param_1.plus(0x170))))) != 0))) != 0))) != 0) || ((b((48.0) <= (readF32(f.param_1.plus(0x18c))))) != 0))) != 0) { return 11 } else { return 12 }
        case 4679: return 0
        case 4680: if ((b(((b((5.0) <= (f.fVar55))) != 0) || ((b((f.fVar55) <= (0.0))) != 0))) != 0) { return 4679 } else { return 10 }
        case 4681: f.bVar7 = b((1) != 0); return 4680
        case 4682: f.fVar55 = f32(readF32(f.param_1.plus(0x234))); return 4681
        case 4683: f.bVar8 = b((1) != 0); return 9
        case 4684: f.bVar9 = b((0) != 0); return 4683
        case 4685: f.bVar11 = b((b(uLt(((f.param_14) &- (0x121)), 0x11f))) != 0); return 4684
        case 4686: writeI32(f.param_1.plus(0x254), 1); return 4685
        case 4687: if ((b(((b((readF32(f.param_1.plus(0x234))) < (5.0))) != 0) || ((b((0.5) < (((((((readF32(f.param_1.plus(0x230))) - (f.fVar54))) - (f.fVar54))) - (readF32(f.param_1.plus(0x234))))))) != 0))) != 0) { return 4686 } else { return 4685 }
        case 4688: if ((b((f.param_14) < (0xc61))) != 0) { return 4338 } else { return 4687 }
        case 4689: writeF32(f.param_1.plus(0x194), f32(f.param_4)); return 4688
        case 4690: f.fVar35 = f32(((f.param_10) - (f.param_12))); return 4689
        case 4691: f.dVar53 = f.param_10; return 4690
        case 4692: f.fVar22 = f32(((f.param_11) - (f.param_12))); return 4691
        case 4693: f.fVar57 = f32(((f.param_11) - (f.param_10))); return 4692
        case 4694: writeI32(f.param_1.plus(0x198), 0); return 4693
        case 4695: writeF32(f.param_1.plus(0x19c), f32(f.param_4)); return 4694
        case 4696: writeF32(f.param_1.plus(0x1a0), f32(f.fVar22)); return 4695
        case 4697: if ((b(((b((6.0) < (((f.fVar22) - (f.fVar35))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar22 = f32(((((readF32(f.param_1.plus(0x19c))) - (f.param_4))) / (f32(Double((readI32(f.param_1.plus(0x198)))))))); return f32(((((readF32(f.param_1.plus(0x19c))) - (f.param_4))) / (f32(Double((readI32(f.param_1.plus(0x198)))))))) })(); return b((readF32(f.param_1.plus(0x1a0))) < (f.fVar22)) })()) != 0))) != 0) { return 4696 } else { return 4695 }
        case 4698: f.fVar35 = f32(readF32(f.param_1.plus(0x134))); return 4697
        case 4699: f.fVar22 = f32(readF32(f.param_1.plus(0x144))); return 4698
        case 4700: f.fVar35 = f32(readF32(f.param_1.plus(0x154))); return 4697
        case 4701: f.fVar22 = f32(readF32(f.param_1.plus(0x150))); return 4700
        case 4702: if ((b((f.param_14) < (0x121))) != 0) { return 4699 } else { return 4701 }
        case 4703: if ((b(((b((f.dVar38) < (DAT_0012cde0))) != 0) && ((b(((b((0.3) < (f.dVar38))) != 0) && ((b((4.5) < (((readF32(f.param_1.plus(0x19c))) - (f.param_4))))) != 0))) != 0))) != 0) { return 4702 } else { return 4695 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep147(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4704: writeI32(f.param_1.plus(0x198), ((readI32(f.param_1.plus(0x198))) &+ (1))); return 4693
        case 4705: if ((b(((b((f.param_14) < (0x1f))) != 0) || ((b((0.0) <= (((f.param_4) - (readF32(f.param_1.plus(0x194))))))) != 0))) != 0) { return 4703 } else { return 4704 }
        case 4706: writeF32(f.param_1.plus(0x1a8), f32(f.fVar54)); return 4705
        case 4707: writeF32(f.param_1.plus(0x1a4), f32(((readF32(f.param_1.plus(0x1a4))) + (f.param_4)))); return 4706
        case 4708: f.fVar54 = f32(((((readF32(f.param_1.plus(0x1a4))) + (f.param_4))) / (f32(Double((((f.param_14) &+ (1)))))))); return 4707
        case 4709: f.dVar38 = f.param_4; return 4708
        default: fatalError("bad C state: \(pc)")
    }
}

private func Clipping_filter(_ param_1: Ptr, _ param_2: Ptr, _ param_3: Ptr, _ param_4: Double, _ param_5: Double, _ param_6: Double, _ param_7: Double, _ param_8: Double, _ param_9: Double, _ param_10: Double, _ param_11: Double, _ param_12: Double, _ param_13: Double, _ param_14: Int32) -> Int32 {
    let f: ClippingfilterFrame = ClippingfilterFrame(param_1, param_2, param_3, f32(param_4), f32(param_5), f32(param_6), f32(param_7), f32(param_8), f32(param_9), f32(param_10), f32(param_11), f32(param_12), f32(param_13), param_14)
    var pc: Int32 = 4709
    while (true) {
        switch pc / 32 {
            case 0: pc = ClippingfilterStep0(f, pc)
            case 1: pc = ClippingfilterStep1(f, pc)
            case 2: pc = ClippingfilterStep2(f, pc)
            case 3: pc = ClippingfilterStep3(f, pc)
            case 4: pc = ClippingfilterStep4(f, pc)
            case 5: pc = ClippingfilterStep5(f, pc)
            case 6: pc = ClippingfilterStep6(f, pc)
            case 7: pc = ClippingfilterStep7(f, pc)
            case 8: pc = ClippingfilterStep8(f, pc)
            case 9: pc = ClippingfilterStep9(f, pc)
            case 10: pc = ClippingfilterStep10(f, pc)
            case 11: pc = ClippingfilterStep11(f, pc)
            case 12: pc = ClippingfilterStep12(f, pc)
            case 13: pc = ClippingfilterStep13(f, pc)
            case 14: pc = ClippingfilterStep14(f, pc)
            case 15: pc = ClippingfilterStep15(f, pc)
            case 16: pc = ClippingfilterStep16(f, pc)
            case 17: pc = ClippingfilterStep17(f, pc)
            case 18: pc = ClippingfilterStep18(f, pc)
            case 19: pc = ClippingfilterStep19(f, pc)
            case 20: pc = ClippingfilterStep20(f, pc)
            case 21: pc = ClippingfilterStep21(f, pc)
            case 22: pc = ClippingfilterStep22(f, pc)
            case 23: pc = ClippingfilterStep23(f, pc)
            case 24: pc = ClippingfilterStep24(f, pc)
            case 25: pc = ClippingfilterStep25(f, pc)
            case 26: pc = ClippingfilterStep26(f, pc)
            case 27: pc = ClippingfilterStep27(f, pc)
            case 28: pc = ClippingfilterStep28(f, pc)
            case 29: pc = ClippingfilterStep29(f, pc)
            case 30: pc = ClippingfilterStep30(f, pc)
            case 31: pc = ClippingfilterStep31(f, pc)
            case 32: pc = ClippingfilterStep32(f, pc)
            case 33: pc = ClippingfilterStep33(f, pc)
            case 34: pc = ClippingfilterStep34(f, pc)
            case 35: pc = ClippingfilterStep35(f, pc)
            case 36: pc = ClippingfilterStep36(f, pc)
            case 37: pc = ClippingfilterStep37(f, pc)
            case 38: pc = ClippingfilterStep38(f, pc)
            case 39: pc = ClippingfilterStep39(f, pc)
            case 40: pc = ClippingfilterStep40(f, pc)
            case 41: pc = ClippingfilterStep41(f, pc)
            case 42: pc = ClippingfilterStep42(f, pc)
            case 43: pc = ClippingfilterStep43(f, pc)
            case 44: pc = ClippingfilterStep44(f, pc)
            case 45: pc = ClippingfilterStep45(f, pc)
            case 46: pc = ClippingfilterStep46(f, pc)
            case 47: pc = ClippingfilterStep47(f, pc)
            case 48: pc = ClippingfilterStep48(f, pc)
            case 49: pc = ClippingfilterStep49(f, pc)
            case 50: pc = ClippingfilterStep50(f, pc)
            case 51: pc = ClippingfilterStep51(f, pc)
            case 52: pc = ClippingfilterStep52(f, pc)
            case 53: pc = ClippingfilterStep53(f, pc)
            case 54: pc = ClippingfilterStep54(f, pc)
            case 55: pc = ClippingfilterStep55(f, pc)
            case 56: pc = ClippingfilterStep56(f, pc)
            case 57: pc = ClippingfilterStep57(f, pc)
            case 58: pc = ClippingfilterStep58(f, pc)
            case 59: pc = ClippingfilterStep59(f, pc)
            case 60: pc = ClippingfilterStep60(f, pc)
            case 61: pc = ClippingfilterStep61(f, pc)
            case 62: pc = ClippingfilterStep62(f, pc)
            case 63: pc = ClippingfilterStep63(f, pc)
            case 64: pc = ClippingfilterStep64(f, pc)
            case 65: pc = ClippingfilterStep65(f, pc)
            case 66: pc = ClippingfilterStep66(f, pc)
            case 67: pc = ClippingfilterStep67(f, pc)
            case 68: pc = ClippingfilterStep68(f, pc)
            case 69: pc = ClippingfilterStep69(f, pc)
            case 70: pc = ClippingfilterStep70(f, pc)
            case 71: pc = ClippingfilterStep71(f, pc)
            case 72: pc = ClippingfilterStep72(f, pc)
            case 73: pc = ClippingfilterStep73(f, pc)
            case 74: pc = ClippingfilterStep74(f, pc)
            case 75: pc = ClippingfilterStep75(f, pc)
            case 76: pc = ClippingfilterStep76(f, pc)
            case 77: pc = ClippingfilterStep77(f, pc)
            case 78: pc = ClippingfilterStep78(f, pc)
            case 79: pc = ClippingfilterStep79(f, pc)
            case 80: pc = ClippingfilterStep80(f, pc)
            case 81: pc = ClippingfilterStep81(f, pc)
            case 82: pc = ClippingfilterStep82(f, pc)
            case 83: pc = ClippingfilterStep83(f, pc)
            case 84: pc = ClippingfilterStep84(f, pc)
            case 85: pc = ClippingfilterStep85(f, pc)
            case 86: pc = ClippingfilterStep86(f, pc)
            case 87: pc = ClippingfilterStep87(f, pc)
            case 88: pc = ClippingfilterStep88(f, pc)
            case 89: pc = ClippingfilterStep89(f, pc)
            case 90: pc = ClippingfilterStep90(f, pc)
            case 91: pc = ClippingfilterStep91(f, pc)
            case 92: pc = ClippingfilterStep92(f, pc)
            case 93: pc = ClippingfilterStep93(f, pc)
            case 94: pc = ClippingfilterStep94(f, pc)
            case 95: pc = ClippingfilterStep95(f, pc)
            case 96: pc = ClippingfilterStep96(f, pc)
            case 97: pc = ClippingfilterStep97(f, pc)
            case 98: pc = ClippingfilterStep98(f, pc)
            case 99: pc = ClippingfilterStep99(f, pc)
            case 100: pc = ClippingfilterStep100(f, pc)
            case 101: pc = ClippingfilterStep101(f, pc)
            case 102: pc = ClippingfilterStep102(f, pc)
            case 103: pc = ClippingfilterStep103(f, pc)
            case 104: pc = ClippingfilterStep104(f, pc)
            case 105: pc = ClippingfilterStep105(f, pc)
            case 106: pc = ClippingfilterStep106(f, pc)
            case 107: pc = ClippingfilterStep107(f, pc)
            case 108: pc = ClippingfilterStep108(f, pc)
            case 109: pc = ClippingfilterStep109(f, pc)
            case 110: pc = ClippingfilterStep110(f, pc)
            case 111: pc = ClippingfilterStep111(f, pc)
            case 112: pc = ClippingfilterStep112(f, pc)
            case 113: pc = ClippingfilterStep113(f, pc)
            case 114: pc = ClippingfilterStep114(f, pc)
            case 115: pc = ClippingfilterStep115(f, pc)
            case 116: pc = ClippingfilterStep116(f, pc)
            case 117: pc = ClippingfilterStep117(f, pc)
            case 118: pc = ClippingfilterStep118(f, pc)
            case 119: pc = ClippingfilterStep119(f, pc)
            case 120: pc = ClippingfilterStep120(f, pc)
            case 121: pc = ClippingfilterStep121(f, pc)
            case 122: pc = ClippingfilterStep122(f, pc)
            case 123: pc = ClippingfilterStep123(f, pc)
            case 124: pc = ClippingfilterStep124(f, pc)
            case 125: pc = ClippingfilterStep125(f, pc)
            case 126: pc = ClippingfilterStep126(f, pc)
            case 127: pc = ClippingfilterStep127(f, pc)
            case 128: pc = ClippingfilterStep128(f, pc)
            case 129: pc = ClippingfilterStep129(f, pc)
            case 130: pc = ClippingfilterStep130(f, pc)
            case 131: pc = ClippingfilterStep131(f, pc)
            case 132: pc = ClippingfilterStep132(f, pc)
            case 133: pc = ClippingfilterStep133(f, pc)
            case 134: pc = ClippingfilterStep134(f, pc)
            case 135: pc = ClippingfilterStep135(f, pc)
            case 136: pc = ClippingfilterStep136(f, pc)
            case 137: pc = ClippingfilterStep137(f, pc)
            case 138: pc = ClippingfilterStep138(f, pc)
            case 139: pc = ClippingfilterStep139(f, pc)
            case 140: pc = ClippingfilterStep140(f, pc)
            case 141: pc = ClippingfilterStep141(f, pc)
            case 142: pc = ClippingfilterStep142(f, pc)
            case 143: pc = ClippingfilterStep143(f, pc)
            case 144: pc = ClippingfilterStep144(f, pc)
            case 145: pc = ClippingfilterStep145(f, pc)
            case 146: pc = ClippingfilterStep146(f, pc)
            case 147: pc = ClippingfilterStep147(f, pc)
            default: fatalError("bad C chunk: \(pc)")
        }
        if (pc == C_DONE) { return f.result }
    }
}

struct SibionicsExactV115GClipResult {
    let initialSensitivity: Float
    let activeSensitivity: Float
    let compensationSize: Float
    let calibrationBaseline: Float
}

/**
* Generated managed port of v1.1.5G's Clipping_filter/adjustment_range/
* Calibration_baseline trio.  The three byte arrays intentionally preserve the
* recovered native layout; do not replace them with field-by-field state.
*/

private let CLIP_SIZE: Int32 = 0x4e4
private let ADJUSTMENT_SIZE: Int32 = 0x400
private let CALIBRATION_SIZE: Int32 = 0x4c
private let HEADER_SIZE: Int32 = 20
private let SNAPSHOT_SIZE: Int32 = HEADER_SIZE &+ CLIP_SIZE &+ ADJUSTMENT_SIZE &+ CALIBRATION_SIZE
private let SNAPSHOT_MAGIC: Int32 = 0x53434c50 // "SCLP" little-endian raw marker
private let SNAPSHOT_VERSION: Int32 = 2

final class SibionicsExactV115GClip {
    private let clip: Ptr = Ptr(ByteBuffer(count: CLIP_SIZE))
    private let adjustment: Ptr = Ptr(ByteBuffer(count: ADJUSTMENT_SIZE))
    private let calibration: Ptr = Ptr(ByteBuffer(count: CALIBRATION_SIZE))
    var initialSensitivity: Float {
        return Float(readF32(clip.plus(0x20c)))
    }
    var activeSensitivity: Float {
        return Float(readF32(clip.plus(0x208)))
    }
    var compensationSize: Float {
        return Float(readF32(clip.plus(0x250)))
    }
    var calibrationBaseline: Float {
        return Float(readF32(clip.plus(0x008)))
    }
    init() {
        initClipContext(clip)
        initCalibrationContext(calibration)
    }
    /** Raw little-endian clipping-context reads for ExactV115G's base branch. */
    func floatAt(_ offset: Int32) -> Float {
        precondition(((0 ... CLIP_SIZE &- 4)).contains(offset), "clip float offset out of range: \(offset)")
        return Float(readF32(clip.plus(offset)))
    }
    func intAt(_ offset: Int32) -> Int32 {
        precondition(((0 ... CLIP_SIZE &- 4)).contains(offset), "clip int offset out of range: \(offset)")
        return readI32(clip.plus(offset))
    }
    func state() -> SibionicsExactV115GClipResult {
        return SibionicsExactV115GClipResult(initialSensitivity: initialSensitivity, activeSensitivity: activeSensitivity, compensationSize: compensationSize, calibrationBaseline: calibrationBaseline)
    }
    func update(_ adjusted: Float, _ filter1: Float, _ filter2: Float, _ filter3: Float, _ filter4: Float, _ filter5: Float, _ tempRunningM20: Float, _ tempUpAverage: Float, _ tempDownAverage: Float, _ base: Float, _ stageCount: Int32) -> SibionicsExactV115GClipResult {
        _ = Clipping_filter(clip, adjustment, calibration, Double(adjusted), Double(filter1), Double(filter2), Double(filter3), Double(filter4), Double(filter5), Double(tempRunningM20), Double(tempUpAverage), Double(tempDownAverage), Double(base), stageCount)
        return state()
    }
    /** Versioned raw state; restore() validates before modifying any context. */
    func snapshot() -> ByteBuffer {
        let out: ByteBuffer = ByteBuffer(count: SNAPSHOT_SIZE)
        let header: Ptr = Ptr(out)
        writeI32(header.plus(0), SNAPSHOT_MAGIC)
        writeI32(header.plus(4), SNAPSHOT_VERSION)
        writeI32(header.plus(8), CLIP_SIZE)
        writeI32(header.plus(12), ADJUSTMENT_SIZE)
        writeI32(header.plus(16), CALIBRATION_SIZE)
        clip.buffer.copyInto(out, HEADER_SIZE)
        adjustment.buffer.copyInto(out, HEADER_SIZE &+ CLIP_SIZE)
        calibration.buffer.copyInto(out, HEADER_SIZE &+ CLIP_SIZE &+ ADJUSTMENT_SIZE)
        return out
    }
    func restore(_ snapshot: ByteBuffer) -> Bool {
        if (snapshot.count != SNAPSHOT_SIZE) { return false }
        let header: Ptr = Ptr(snapshot)
        if (readI32(header.plus(0)) != SNAPSHOT_MAGIC || readI32(header.plus(4)) != SNAPSHOT_VERSION || readI32(header.plus(8)) != CLIP_SIZE || readI32(header.plus(12)) != ADJUSTMENT_SIZE || readI32(header.plus(16)) != CALIBRATION_SIZE) { return false }
        // All checks complete: each copy is now in-bounds, so state changes together.
        snapshot.copyInto(clip.buffer, 0, HEADER_SIZE, HEADER_SIZE &+ CLIP_SIZE)
        snapshot.copyInto(adjustment.buffer, 0, HEADER_SIZE &+ CLIP_SIZE, HEADER_SIZE &+ CLIP_SIZE &+ ADJUSTMENT_SIZE)
        snapshot.copyInto(calibration.buffer, 0, HEADER_SIZE &+ CLIP_SIZE &+ ADJUSTMENT_SIZE, SNAPSHOT_SIZE)
        return true
    }
}
