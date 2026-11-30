// GENERATED — do not edit.
// Source: Common/src/main/java/tk/glucodata/drivers/sibionics/v116a/SibionicsExactV116A.kt @ 86c81f7717610aa7d018043224697e6219020a94, sha256 9a04eafa026c6c75fde62657422992654162b693a54188035149b8d639707949
// Translator: Scripts/port-vendor-cores.py v0.3

import Foundation

private func initClipContext(_ p: Ptr, _ sensitivity: Double) {
    p.buffer.fill(0)
    writeI64(p.plus(0x000), 0x4120000042c80000)
    writeI64(p.plus(0x134), 0x4120000041c80000)
    writeI64(p.plus(0x13c), 0x4120000000000000)
    for off in ([0x158, 0x15c, 0x160, 0x164, 0x178, 0x180, 0x270] as [Int32]) {
        writeF32(p.plus(off), 10.0)
    }
    writeF32(p.plus(0x1e4), 100.0)
    writeF32(p.plus(0x208), sensitivity)
    writeF32(p.plus(0x20c), sensitivity)
    writeI64(p.plus(0x214), 0x4248000000000000)
    writeF32(p.plus(0x21c), 50.0)
    writeF32(p.plus(0x268), 100.0)
}

private func initCalibrationContext(_ p: Ptr) {
    p.buffer.fill(0)
    writeI64(p.plus(0x44), 0x0000000041a00000)
}

private let ARR_0012f2c8: [Double] = ([-5.2, -4.7] as [Double])
private let ARR_0012f2d8: [Double] = ([0.9, 0.4] as [Double])
private let ARR_0012f2e8: [Double] = ([0.8, 0.4] as [Double])
private let DAT_0012ee70: Double = 0.9
private let DAT_0012ee78: Double = 1.1
private let DAT_0012ee80: Double = 1.3
private let DAT_0012ee88: Double = 1.6
private let DAT_0012ee90: Double = 1.8
private let DAT_0012eeb0: Double = 0.93
private let DAT_0012eef8: Double = 0.2
private let DAT_0012ef00: Double = -35.8
private let DAT_0012ef08: Double = -35.2
private let DAT_0012ef10: Double = -34.7
private let DAT_0012ef18: Double = -34.3
private let DAT_0012ef20: Double = -33.7
private let DAT_0012ef28: Double = -32.7
private let DAT_0012ef30: Double = -31.7
private let DAT_0012ef38: Double = 0.4
private let DAT_0012ef40: Double = -35.7
private let DAT_0012ef48: Double = -34.2
private let DAT_0012ef50: Double = -33.2
private let DAT_0012ef58: Double = -32.2
private let DAT_0012ef60: Double = 0.65
private let DAT_0012ef68: Double = 7.2
private let DAT_0012ef70: Double = 0.8
private let DAT_0012ef78: Double = -0.2
private let DAT_0012ef80: Double = 1.35
private let DAT_0012ef88: Double = 0.03
private let DAT_0012ef90: Int64 = (0 &- 4612966458782121984)
private let DAT_0012ef98: Int64 = 4153075059401076675
private let DAT_0012f010: Double = 0.55
private let DAT_0012f018: Double = 0.1
private let DAT_0012f020: Double = -0.1
private let DAT_0012f028: Double = 0.01
private let DAT_0012f030: Double = 3.2
private let DAT_0012f038: Double = 2.7
private let DAT_0012f040: Double = 0.45
private let DAT_0012f048: Double = 4.2
private let DAT_0012f050: Double = 3.6
private let DAT_0012f058: Double = 0.83
private let DAT_0012f060: Double = 3.7
private let DAT_0012f068: Double = 2.6
private let DAT_0012f070: Double = 2.2
private let DAT_0012f078: Double = 4.7
private let DAT_0012f080: Double = 3.1
private let DAT_0012f088: Double = 1.11
private let DAT_0012f090: Double = 5.9
private let DAT_0012f098: Double = 4.4
private let DAT_0012f0a0: Double = -3.2
private let DAT_0012f0a8: Double = -4.7
private let DAT_0012f0b0: Double = 8.8
private let DAT_0012f0b8: Double = -0.01
private let DAT_0012f0c0: Double = 0.97
private let DAT_0012f0c8: Double = 11.8
private let DAT_0012f0d0: Double = -0.4
private let DAT_0012f0d8: Double = 0.065
private let DAT_0012f0e0: Double = -12.8
private let DAT_0012f0e8: Double = 10.8
private let DAT_0012f0f0: Double = 11.3
private let DAT_0012f0f8: Double = 12.3
private let DAT_0012f100: Double = 13.3
private let DAT_0012f108: Double = -0.32
private let DAT_0012f110: Double = -13.4
private let DAT_0012f118: Double = -11.8
private let DAT_0012f120: Double = -12.3
private let DAT_0012f128: Double = -13.3
private let DAT_0012f130: Double = 2.1
private let DAT_0012f138: Double = -0.39
private let DAT_0012f140: Double = 8.3
private let DAT_0012f148: Double = -0.37
private let DAT_0012f150: Double = 5.2
private let DAT_0012f158: Double = -5.2
private let DAT_0012f160: Double = 6.2
private let DAT_0012f168: Double = -5.7
private let DAT_0012f170: Double = 4.9
private let DAT_0012f178: Double = -0.05
private let DAT_0012f180: Double = -4.9
private let DAT_0012f188: Double = -0.29
private let DAT_0012f190: Double = 0.29
private let DAT_0012f198: Double = -3.6
private let DAT_0012f1a0: Double = -0.04
private let DAT_0012f1a8: Double = -0.08
private let DAT_0012f1b0: Double = -0.28
private let DAT_0012f1b8: Double = 0.27
private let DAT_0012f1c0: Double = 0.02
private let DAT_0012f1c8: Double = 0.37
private let DAT_0012f1d0: Double = 5.7
private let DAT_0012f1d8: Int64 = 1092616192
private let DAT_0012f1e0: Double = -0.03
private let DAT_0012f1e8: Double = 0.025
private let DAT_0012f1f0: Double = 0.08
private let DAT_0012f1f8: Double = -0.33
private let DAT_0012f200: Double = 0.28
private let DAT_0012f208: Double = 12.8
private let DAT_0012f210: Double = -0.34
private let DAT_0012f218: Double = 0.33
private let DAT_0012f220: Double = -0.06
private let DAT_0012f228: Double = 0.05
private let DAT_0012f230: Double = 0.32
private let DAT_0012f238: Double = 0.31
private let DAT_0012f240: Double = -0.27
private let DAT_0012f248: Double = 0.04
private let DAT_0012f250: Double = -0.45
private let DAT_0012f258: Double = 9.4
private let DAT_0012f260: Double = 6.4
private let DAT_0012f268: Double = -2.2
private let DAT_0012f270: Double = -2.7
private let DAT_0012f278: Double = 5.4
private let DAT_0012f280: Double = -0.8
private let DAT_0012f288: Double = -3.7
private let DAT_0012f290: Double = 7.4
private let DAT_0012f298: Double = -4.2
private let DAT_0012f2a0: Double = 8.4
private let DAT_0012f2a8: Double = 9.8
private let DAT_0012f2b0: Double = -0.02
private let DAT_0012f2b8: Double = -0.36
private let DAT_0012f2c0: Double = -0.032
private let _DAT_0012efb0: Int64 = 4595870030058487808
private let _DAT_0012efc0: Int64 = (0 &- 4619661647076655104)
private let _DAT_0012efd0: Int64 = (0 &- 4618074106904969216)
private let _DAT_0012efe0: Int64 = (0 &- 4627502006796288000)
private let _UNK_0012efb8: Int64 = 4561288392199122845
private let _UNK_0012efc8: Int64 = 4302520619822285159
private let _UNK_0012efd8: Int64 = 4282177455685783945
private let _UNK_0012efe8: Int64 = 4369764740929695645

private final class algorithmconvertprocessFrame {
    var param_1: Ptr
    var param_2: Double
    var param_3: Double
    var param_4: Double
    var param_5: Int32
    var param_6: Ptr
    var param_7: Double
    var param_8: Double
    var iVar1: Int32 = 0
    var iVar2: Int32 = 0
    var fVar3: Double = 0.0
    var uVar4: Int64 = 0
    var uVar5: Int64 = 0
    var uVar6: Int32 = 0
    var uVar7: Int32 = 0
    var uVar8: Int64 = 0
    var pjVar9: Ptr = Ptr(ByteBuffer(count: 0), 0)
    var fVar10: Double = 0.0
    var fVar11: Double = 0.0
    var fVar12: Double = 0.0
    var fVar13: Double = 0.0
    var dVar14: Double = 0.0
    var dVar15: Double = 0.0
    var fVar16: Double = 0.0
    var fVar17: Double = 0.0
    var fVar18: Double = 0.0
    var fVar19: Double = 0.0
    var fVar20: Double = 0.0
    var result: Double = 0.0
    init(_ param_1: Ptr, _ param_2: Double, _ param_3: Double, _ param_4: Double, _ param_5: Int32, _ param_6: Ptr, _ param_7: Double, _ param_8: Double) {
        self.param_1 = param_1
        self.param_2 = param_2
        self.param_3 = param_3
        self.param_4 = param_4
        self.param_5 = param_5
        self.param_6 = param_6
        self.param_7 = param_7
        self.param_8 = param_8
    }
}

private func algorithmconvertprocessStep0(_ f: algorithmconvertprocessFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 0: return 277
        case 1: return 276
        case 2: return 290
        case 3: return 287
        case 4: return 164
        case 5: return 117
        case 6: return 116
        case 7: return 150
        case 8: return 144
        case 9: return 143
        case 10: return 139
        case 11: return 138
        case 12: return 114
        case 13: return 238
        case 14: return 236
        case 15: return 225
        case 16: return 220
        case 17: return 209
        case 18: return 203
        case 19: return 201
        case 20: return 196
        case 21: return 191
        case 22: return 174
        case 23: return 181
        case 24: return 113
        case 25: return 100
        case 26: return 32
        case 27: f.result = f32(f.fVar11); return C_DONE
        case 28: f.fVar11 = f32(0.0); return 27
        case 29: if ((b((f.fVar11) <= (0.0))) != 0) { return 28 } else { return 27 }
        case 30: f.fVar11 = f32(f.fVar18); return 29
        case 31: if ((b((f.fVar10) != (-(1.0)))) != 0) { return 30 } else { return 29 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func algorithmconvertprocessStep1(_ f: algorithmconvertprocessFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 32: f.fVar11 = f32(0.0); return 31
        case 33: writeI32(f.param_1.plus(0x30), 2); return 26
        case 34: writeI32(f.param_1.plus(0x30), 0); return 26
        case 35: if ((b((f.param_8) <= (readF32(f.param_1.plus(0x28))))) != 0) { return 33 } else { return 34 }
        case 36: writeI32(f.param_1.plus(0x30), 1); return 26
        case 37: if ((b((f.param_7) <= (readF32(f.param_1.plus(0x28))))) != 0) { return 35 } else { return 36 }
        case 38: writeI32(f.param_1.plus(0x3c), f.uVar7); return 37
        case 39: writeI32(f.param_1.plus(0x950), f.uVar7); return 38
        case 40: f.uVar7 = Arrow_direction(f.param_1.plus(0x950), f.fVar11, f.iVar1); return 39
        case 41: writeF32(f.param_1.plus(0x5b4), f32(f.fVar18)); return 40
        case 42: f.fVar18 = f32(((f32(Double((clampToInt32((((((f.fVar18) * (10.0))) + (0.5)))))))) / (10.0))); return 41
        case 43: f.fVar18 = f32(f32((f.fVar11) + (readF32(f.param_1.plus(0x40))))); return 42
        case 44: f.fVar18 = f32(f32((f.fVar11) + (readF32(f.param_1.plus(0x40))))); return 42
        case 45: f.fVar18 = f32(f32((f.fVar10) + (readF32(f.param_1.plus(0x40))))); return 42
        case 46: if ((b((readI32(f.param_1.plus(0x57c))) == (1))) != 0) { return 44 } else { return 45 }
        case 47: if ((b((readI32(f.param_1.plus(0x57c))) == (0))) != 0) { return 43 } else { return 46 }
        case 48: writeF32(f.param_1.plus(0x5ac), f32(f.fVar12)); return 47
        case 49: writeF32(f.param_1.plus(0x28), f32(f.fVar11)); return 48
        case 50: f.fVar11 = f32(f32(Regular_deconvolution(f.param_1.plus(0x858), f.fVar11, f.iVar1))); return 49
        case 51: writeF32(f.param_1.plus(0x28), f32(f.fVar11)); return 50
        case 52: f.fVar11 = f32(f32(ESA_Compensate(f.param_1.plus(0x538), f.fVar10, readF32(f.param_1.plus(0x510)), f.iVar1))); return 51
        case 53: writeF32(f.pjVar9, f32(f.fVar11)); return 52
        case 54: if ((b(((b((f.fVar11) != (0.0))) != 0) && ((b((f.fVar11) != (readF32(f.pjVar9)))) != 0))) != 0) { return 53 } else { return 52 }
        case 55: f.fVar11 = f32(readF32(f.param_1.plus(0x4c8))); return 54
        case 56: _ = Clipping_filter(f.param_1.plus(0x29c), f.param_1.plus(0x9ac), f.param_1.plus(0x250), f.fVar10, f.fVar11, f.fVar16, f.fVar17, f.fVar12, f.fVar13, f.fVar18, f.fVar19, f.fVar20, f.fVar3, f.iVar1); return 55
        case 57: writeI32(f.param_1.plus(0x4c8), readI32(f.param_1.plus(0xdc))); return 56
        case 58: if ((b((readF32(f.param_1.plus(0x4c8))) == (0.0))) != 0) { return 57 } else { return 56 }
        case 59: f.fVar13 = f32(f32(functionFilter(f.fVar10, f.param_1.plus(0x224), f.param_1.plus(0x230), f.param_1.plus(0x238), f.param_1.plus(0x244), f.iVar1))); return 58
        case 60: writeI64(f.param_1.plus(0x248), 4369764740896163294); return 59
        case 61: writeI64(f.param_1.plus(0x238), f.uVar4); return 60
        case 62: writeI64(f.param_1.plus(0x240), _UNK_0012efe8); return 61
        case 63: f.uVar4 = _DAT_0012efe0; return 62
        default: fatalError("bad C state: \(pc)")
    }
}

private func algorithmconvertprocessStep2(_ f: algorithmconvertprocessFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 64: f.fVar12 = f32(f32(functionFilter(f.fVar10, f.param_1.plus(0x1f8), f.param_1.plus(0x204), f.param_1.plus(0x20c), f.param_1.plus(0x218), f.iVar1))); return 63
        case 65: writeI64(f.param_1.plus(0x21c), 4282177455628573109); return 64
        case 66: writeI64(f.param_1.plus(0x20c), f.uVar4); return 65
        case 67: writeI64(f.param_1.plus(0x214), _UNK_0012efd8); return 66
        case 68: f.uVar4 = _DAT_0012efd0; return 67
        case 69: f.fVar17 = f32(f32(functionFilter(f.fVar10, f.param_1.plus(0x1cc), f.param_1.plus(0x1d8), f.param_1.plus(0x1e0), f.param_1.plus(0x1ec), f.iVar1))); return 68
        case 70: writeI32(f.param_1.plus(500), 0x3922afc3); return 69
        case 71: writeI64(f.param_1.plus(0x1ec), f.uVar5); return 70
        case 72: writeI64(f.param_1.plus(0x1e0), f.uVar4); return 71
        case 73: writeI32(f.param_1.plus(0x1e8), 0x3f770f8f); return 72
        case 74: f.uVar4 = DAT_0012ef90; return 73
        case 75: f.uVar5 = DAT_0012ef98; return 74
        case 76: f.fVar16 = f32(f32(functionFilter(f.fVar10, f.param_1.plus(0x1a0), f.param_1.plus(0x1ac), f.param_1.plus(0x1b4), f.param_1.plus(0x1c0), f.iVar1))); return 75
        case 77: writeI64(f.param_1.plus(0x1c4), 4302520619770421162); return 76
        case 78: writeI64(f.param_1.plus(0x1b4), f.uVar4); return 77
        case 79: writeI64(f.param_1.plus(0x1bc), _UNK_0012efc8); return 78
        case 80: f.uVar4 = _DAT_0012efc0; return 79
        case 81: f.fVar11 = f32(f32(functionFilter(f.fVar10, f.param_1.plus(0x174), f.param_1.plus(0x180), f.param_1.plus(0x188), f.param_1.plus(0x194), f.iVar1))); return 80
        case 82: writeI64(f.param_1.plus(0x198), 4561288392210183072); return 81
        case 83: writeI64(f.param_1.plus(0x188), f.uVar4); return 82
        case 84: writeI64(f.param_1.plus(400), f.uVar5); return 83
        case 85: writeF32(f.param_1.plus(0x5b0), f32(f.fVar10)); return 84
        case 86: f.uVar4 = _DAT_0012efb0; return 85
        case 87: f.uVar5 = _UNK_0012efb8; return 86
        case 88: f.fVar10 = f32(f32(((f.fVar10) - (((((((1.0) / (((f.dVar15) + (1.0))))) + (-(0.5)))) * (f.fVar10)))))); return 87
        case 89: f.dVar15 = Foundation.exp(((((14.0) - (f.fVar10))) * (DAT_0012ef88))); return 88
        case 90: if ((b((14.0) < (f.fVar10))) != 0) { return 89 } else { return 87 }
        case 91: f.fVar10 = f32(f32((f32((f.fVar11) - (f.fVar3))) / (f.fVar10))); return 90
        case 92: f.fVar10 = f32(f32((f32((f.fVar11) - (f.fVar3))) / (f.fVar10))); return 90
        case 93: return 25
        case 94: f.dVar15 = f32((f.fVar11) - (f.fVar3)); return 93
        case 95: f.dVar14 = 1.45; return 94
        default: fatalError("bad C state: \(pc)")
    }
}

private func algorithmconvertprocessStep3(_ f: algorithmconvertprocessFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 96: if ((b(((b((2.5) <= (f.fVar10))) != 0) || ((b((f.fVar10) <= (0.7))) != 0))) != 0) { return 95 } else { return 92 }
        case 97: f.fVar10 = f32(readF32(f.param_1.plus(700))); return 96
        case 98: if ((b(((b(((b((2.5) > (f.fVar10))) != 0) && ((b((f.dVar15) > (0.7))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar10 = f32(readF32(f.pjVar9)); return f32(readF32(f.pjVar9)) })(); return b(((b((f.fVar10) < (2.5))) != 0) && ((b((0.7) < (f.fVar10))) != 0)) })()) != 0))) != 0) { return 91 } else { return 97 }
        case 99: f.fVar10 = f32(f32(f.dVar15)); return 90
        case 100: f.dVar15 = ((f.dVar15) / (f.dVar14)); return 99
        case 101: f.dVar14 = DAT_0012ef80; return 25
        case 102: if ((b(((b((2.5) <= (readF32(f.param_1.plus(700))))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar14 = readF32(f.param_1.plus(700)); return readF32(f.param_1.plus(700)) })(); return b((f.dVar14) <= (0.7)) })()) != 0))) != 0) { return 101 } else { return 25 }
        case 103: f.dVar15 = ((f.fVar11) + (DAT_0012ef78)); return 102
        case 104: f.dVar15 = ((((f.fVar11) + (DAT_0012ef78))) / (f.dVar15)); return 99
        case 105: if ((b(((b((2.5) <= (f.fVar10))) != 0) || ((b((f.dVar15) <= (0.7))) != 0))) != 0) { return 103 } else { return 104 }
        case 106: if ((b(((b((0.0) <= (f.fVar3))) != 0) || ((b((((readF32(f.param_1.plus(0x4cc))) * (0.95))) <= (f.dVar15))) != 0))) != 0) { return 98 } else { return 105 }
        case 107: writeF32(f.param_1.plus(0x54), f32(f.fVar3)); return 106
        case 108: f.dVar15 = f.fVar10; return 107
        case 109: f.fVar10 = f32(readF32(f.param_1.plus(0x4c8))); return 108
        case 110: writeF32(f.param_1.plus(0x4c8), f32(f.fVar10)); return 109
        case 111: writeF32(f.param_1.plus(700), f32(f.fVar10)); return 110
        case 112: writeF32(f.param_1.plus(0x4cc), f32(f.fVar10)); return 111
        case 113: if ((b(((b((f.iVar2) == (4))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar10 = f32(readF32(f.pjVar9)); return f32(readF32(f.pjVar9)) })(); return b((DAT_0012ef70) < (f.fVar10)) })()) != 0))) != 0) { return 112 } else { return 109 }
        case 114: f.fVar3 = f32(f32(((f.dVar15) + (0.3)))); return 24
        case 115: f.dVar15 = ((f.dVar15) * (DAT_0012eef8)); return 12
        case 116: f.dVar15 = ((((f.fVar18) + (20.0))) + (f.dVar15)); return 115
        case 117: f.dVar15 = -(36.5); return 6
        case 118: return 22
        case 119: if ((b((15.5) <= (f.fVar18))) != 0) { return 118 } else { return 5 }
        case 120: return 11
        case 121: f.fVar10 = f32(-(36.0)); return 120
        case 122: if ((b((f.fVar18) < (14.5))) != 0) { return 121 } else { return 119 }
        case 123: return 9
        case 124: f.uVar8 = 211106232532992; return 123
        case 125: if ((b((f.fVar18) < (14.0))) != 0) { return 124 } else { return 122 }
        case 126: return 10
        case 127: if ((b((f.fVar18) < (13.0))) != 0) { return 126 } else { return 125 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func algorithmconvertprocessStep4(_ f: algorithmconvertprocessFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 128: return 8
        case 129: if ((b((f.fVar18) < (12.0))) != 0) { return 128 } else { return 127 }
        case 130: return 16
        case 131: if ((b((f.fVar18) < (11.0))) != 0) { return 130 } else { return 129 }
        case 132: return 11
        case 133: f.fVar10 = f32(-(33.0)); return 132
        case 134: if ((b((f.fVar18) < (10.0))) != 0) { return 133 } else { return 131 }
        case 135: return 11
        case 136: f.fVar10 = f32(-(32.0)); return 135
        case 137: if ((b((f.fVar18) < (9.0))) != 0) { return 136 } else { return 134 }
        case 138: f.dVar15 = ((((f.fVar18) + (20.0))) + (f.fVar10)); return 115
        case 139: f.fVar10 = f32(-(35.0)); return 11
        case 140: return 22
        case 141: if ((b(((b(((b(((b((12.0) <= (f.fVar18))) != 0) && ((b((13.0) <= (f.fVar18))) != 0))) != 0) && ((b((14.0) <= (f.fVar18))) != 0))) != 0) && ((b((15.0) <= (f.fVar18))) != 0))) != 0) { return 140 } else { return 10 }
        case 142: return 6
        case 143: f.dVar15 = Double(bitPattern: UInt64(bitPattern: ((f.uVar8) | (0 &- 4593390144941195264)))); return 142
        case 144: f.uVar8 = 70368744177664; return 9
        case 145: if ((b((f.fVar18) < (11.0))) != 0) { return 8 } else { return 141 }
        case 146: return 7
        case 147: f.uVar8 = 211106232532992; return 146
        case 148: if ((b((f.fVar18) < (10.0))) != 0) { return 147 } else { return 145 }
        case 149: return 6
        case 150: f.dVar15 = Double(bitPattern: UInt64(bitPattern: ((f.uVar8) | (0 &- 4593671619917905920)))); return 149
        case 151: f.uVar8 = 70368744177664; return 7
        case 152: if ((b((f.fVar18) < (9.0))) != 0) { return 151 } else { return 148 }
        case 153: if ((b(((b((11.0) <= (f.fVar20))) != 0) || ((b((5.0) < (f.fVar10))) != 0))) != 0) { return 137 } else { return 152 }
        case 154: return 24
        case 155: if ((b(((b((15.0) < (readF32(f.param_1.plus(0x4ec))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar3 = f32(0.3); return f32(0.3) })(); return b(((b((8.0) < (f.fVar17))) != 0) || ((b((8.0) < (f.fVar16))) != 0)) })()) != 0))) != 0) { return 154 } else { return 153 }
        case 156: return 22
        case 157: if ((b(((b((f.fVar20) < (10.5))) != 0) && ((b((8.5) < (f.fVar16))) != 0))) != 0) { return 156 } else { return 155 }
        case 158: return 14
        case 159: if ((b(((b((8.6) < (f.fVar17))) != 0) && ((b(((b(((b((9.0) < (f.fVar16))) != 0) || ((b((f32((f.fVar17) - (f.fVar16))) < (2.0))) != 0))) != 0) && ((b((10.0) < (readF32(f.param_1.plus(0x4ec))))) != 0))) != 0))) != 0) { return 158 } else { return 157 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func algorithmconvertprocessStep5(_ f: algorithmconvertprocessFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 160: f.fVar16 = f32(readF32(f.param_1.plus(0x498))); return 159
        case 161: f.fVar17 = f32(readF32(f.param_1.plus(0x494))); return 160
        case 162: return 22
        case 163: if ((b(((b((DAT_0012ef68) <= (f.fVar10))) != 0) && ((b(((b(((b((11.0) <= (f.fVar20))) != 0) || ((b((f.fVar10) <= (7.8))) != 0))) != 0) && ((b((DAT_0012ef70) <= (f32((readF32(f.param_1.plus(0x468))) - (f.fVar10))))) != 0))) != 0))) != 0) { return 162 } else { return 161 }
        case 164: f.fVar10 = f32(readF32(f.param_1.plus(0x4f4))); return 163
        case 165: writeF32(f.param_1.plus(0x4c8), f32(f.fVar10)); return 4
        case 166: f.fVar10 = f32(readF32(f.param_1.plus(0x4cc))); return 165
        case 167: return 4
        case 168: if ((b((readI32(f.param_1.plus(0x2a8))) != (1))) != 0) { return 167 } else { return 166 }
        case 169: if ((b(((b((readI32(f.param_1.plus(0x4bc))) != (0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar10 = f32(readF32(f.param_1.plus(0x4cc))); return f32(readF32(f.param_1.plus(0x4cc))) })(); return b((f.fVar10) == (0.0)) })()) != 0))) != 0) { return 168 } else { return 165 }
        case 170: writeF32(f.param_1.plus(0x4c8), f32(((((1.0) - (((((((f.fVar18) / (11.0))) * (((11.0) - (f.fVar18))))) / (11.0))))) * (readF32(f.param_1.plus(0x4cc)))))); return 4
        case 171: if ((b(((b(((b((11.0) <= (f.fVar18))) != 0) || ((b((f.fVar18) <= (9.0))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x438))) <= (3.5))) != 0) || ((b((readI32(f.param_1.plus(0x2a8))) != (0))) != 0))) != 0))) != 0) { return 169 } else { return 170 }
        case 172: return 13
        case 173: if ((b((18.5) <= (readF32(f.param_1.plus(0x404))))) != 0) { return 172 } else { return 171 }
        case 174: f.fVar3 = f32(0.3); return 24
        case 175: return 18
        case 176: return 17
        case 177: if ((b(((b(((b(((b(((b(((b((10.0) <= (f.fVar18))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar15 = DAT_0012ef50; return DAT_0012ef50 })(); return b((11.0) <= (f.fVar18)) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar15 = DAT_0012ef20; return DAT_0012ef20 })(); return b((12.0) <= (f.fVar18)) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar15 = DAT_0012ef48; return DAT_0012ef48 })(); return b(((b((13.0) <= (f.fVar18))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar15 = DAT_0012ef10; return DAT_0012ef10 })(); return b((14.0) <= (f.fVar18)) })()) != 0)) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar15 = DAT_0012ef10; return DAT_0012ef10 })(); return b((14.5) <= (f.fVar18)) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar15 = DAT_0012ef08; return DAT_0012ef08 })(); _ = ({ () -> Double in f.dVar14 = DAT_0012ef40; return DAT_0012ef40 })(); return b((15.0) <= (f.fVar18)) })()) != 0))) != 0) { return 176 } else { return 175 }
        case 178: f.dVar15 = DAT_0012ef58; return 177
        case 179: return 6
        case 180: f.dVar15 = -(31.2); return 179
        case 181: if ((b((f.fVar18) < (9.0))) != 0) { return 180 } else { return 178 }
        case 182: return 24
        case 183: if ((b(((b((16.0) < (f.fVar16))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar3 = f32(0.3); return f32(0.3) })(); return b(((b((f.fVar10) <= (1.0))) != 0) && ((b((DAT_0012ef38) <= (f.fVar10))) != 0)) })()) != 0))) != 0) { return 182 } else { return 23 }
        case 184: f.fVar3 = f32(0.3); return 183
        case 185: f.fVar10 = f32(f32((readF32(f.param_1.plus(0x414))) - (readF32(f.param_1.plus(0x430))))); return 184
        case 186: return 22
        case 187: if ((b((16.0) < (f.fVar16))) != 0) { return 186 } else { return 23 }
        case 188: if ((b((DAT_0012ef60) <= (f32((readF32(f.param_1.plus(0x3fc))) - (readF32(f.param_1.plus(0x414))))))) != 0) { return 185 } else { return 187 }
        case 189: if ((b(((b((f.fVar10) < (9.0))) != 0) && ((b((readF32(f.param_1.plus(0x534))) < (3.9))) != 0))) != 0) { return 188 } else { return 24 }
        case 190: f.fVar3 = f32(0.3); return 189
        case 191: if ((b(((b(((b((readI32(f.param_1.plus(0x4bc))) != (1))) != 0) || ((b((72.0) <= (readF32(f.param_1.plus(0x44c))))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar16 = f32(readF32(f.param_1.plus(0x4ec))); return f32(readF32(f.param_1.plus(0x4ec))) })(); return b((f.fVar16) <= (9.5)) })()) != 0))) != 0) { return 22 } else { return 190 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func algorithmconvertprocessStep6(_ f: algorithmconvertprocessFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 192: return 20
        case 193: if ((b(((b(((b((readI32(f.param_1.plus(0x4bc))) == (1))) != 0) && ((b((f.fVar10) < (9.0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x44c))) < (42.0))) != 0))) != 0) { return 192 } else { return 21 }
        case 194: return 23
        case 195: return 21
        case 196: if ((b(((b(((b((f32((readF32(f.param_1.plus(0x414))) - (readF32(f.param_1.plus(0x430))))) <= (1.0))) != 0) && ((b((DAT_0012ef38) <= (f32((readF32(f.param_1.plus(0x414))) - (readF32(f.param_1.plus(0x430))))))) != 0))) != 0) || ((b((16.0) < (readF32(f.param_1.plus(0x4ec))))) != 0))) != 0) { return 195 } else { return 194 }
        case 197: return 21
        case 198: if ((b((9.0) <= (f.fVar10))) != 0) { return 197 } else { return 20 }
        case 199: if ((b((readF32(f.param_1.plus(0x4f4))) < (5.3))) != 0) { return 198 } else { return 193 }
        case 200: return 22
        case 201: if ((b((6.0) <= (readF32(f.param_1.plus(0x468))))) != 0) { return 200 } else { return 199 }
        case 202: return 12
        case 203: f.dVar15 = ((((((f.fVar18) + (20.0))) + (f.dVar15))) * (DAT_0012eef8)); return 202
        case 204: return 24
        case 205: return 5
        case 206: if ((b((f.fVar18) < (16.5))) != 0) { return 205 } else { return 204 }
        case 207: f.fVar3 = f32(0.0); return 206
        case 208: if ((b((15.5) <= (f.fVar18))) != 0) { return 207 } else { return 18 }
        case 209: f.dVar15 = f.dVar14; return 208
        case 210: return 18
        case 211: if ((b((f.fVar18) < (15.0))) != 0) { return 210 } else { return 17 }
        case 212: f.dVar14 = DAT_0012ef00; return 211
        case 213: f.dVar15 = DAT_0012ef08; return 212
        case 214: return 10
        case 215: if ((b((f.fVar18) < (14.5))) != 0) { return 214 } else { return 213 }
        case 216: return 18
        case 217: if ((b(((b((f.fVar18) < (13.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar15 = DAT_0012ef10; return DAT_0012ef10 })(); return b((f.fVar18) < (14.0)) })()) != 0))) != 0) { return 216 } else { return 215 }
        case 218: f.dVar15 = DAT_0012ef18; return 217
        case 219: return 11
        case 220: f.fVar10 = f32(-(34.0)); return 219
        case 221: if ((b((f.fVar18) < (12.0))) != 0) { return 16 } else { return 218 }
        case 222: if ((b(((b(((b((9.0) <= (f.fVar18))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar15 = DAT_0012ef28; return DAT_0012ef28 })(); return b((10.0) <= (f.fVar18)) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar15 = DAT_0012ef20; return DAT_0012ef20 })(); return b((11.0) <= (f.fVar18)) })()) != 0))) != 0) { return 221 } else { return 18 }
        case 223: f.dVar15 = DAT_0012ef30; return 222
        default: fatalError("bad C state: \(pc)")
    }
}

private func algorithmconvertprocessStep7(_ f: algorithmconvertprocessFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 224: return 19
        case 225: if ((b((16.0) < (readF32(f.param_1.plus(0x4ec))))) != 0) { return 224 } else { return 223 }
        case 226: return 19
        case 227: if ((b((9.0) <= (f.fVar10))) != 0) { return 226 } else { return 15 }
        case 228: return 19
        case 229: return 15
        case 230: if ((b(((b((f.fVar10) < (9.0))) != 0) && ((b((readI32(f.param_1.plus(0x4bc))) == (1))) != 0))) != 0) { return 229 } else { return 228 }
        case 231: if ((b(((b((11.5) <= (f.fVar20))) != 0) && ((b((5.3) <= (readF32(f.param_1.plus(0x4f4))))) != 0))) != 0) { return 230 } else { return 227 }
        case 232: if ((b((f.param_5) < (0x5a5))) != 0) { return 231 } else { return 19 }
        case 233: return 22
        case 234: if ((b(((b((f.fVar20) < (10.5))) != 0) && ((b((8.5) < (f.fVar10))) != 0))) != 0) { return 233 } else { return 232 }
        case 235: return 24
        case 236: f.fVar3 = f32(0.2); return 235
        case 237: if ((b(((b((8.6) < (readF32(f.param_1.plus(0x494))))) != 0) && ((b(((b(((b((9.0) < (f.fVar10))) != 0) || ((b((f32((readF32(f.param_1.plus(0x494))) - (f.fVar10))) < (2.0))) != 0))) != 0) && ((b((10.0) < (readF32(f.param_1.plus(0x4ec))))) != 0))) != 0))) != 0) { return 14 } else { return 234 }
        case 238: f.fVar10 = f32(readF32(f.param_1.plus(0x498))); return 237
        case 239: return 22
        case 240: return 24
        case 241: f.fVar3 = f32(0.5); return 240
        case 242: if ((b((readI32(f.param_1.plus(0x514))) != (1))) != 0) { return 241 } else { return 240 }
        case 243: f.fVar3 = f32(0.3); return 242
        case 244: if ((b((readI32(f.param_1.plus(0x4d0))) < (1))) != 0) { return 243 } else { return 239 }
        case 245: if ((b((0x1684) < (f.param_5))) != 0) { return 244 } else { return 13 }
        case 246: if ((b((f.param_5) < (0x442))) != 0) { return 173 } else { return 245 }
        case 247: return 24
        case 248: f.fVar3 = f32(0.5); return 247
        case 249: if ((b((f.iVar1) < (5))) != 0) { return 248 } else { return 246 }
        case 250: f.iVar1 = ((((f.param_5) / (5))) &- (1)); return 249
        case 251: f.fVar20 = f32(f32((readF32(f.param_1.plus(0x4c))) / (f32(Double((readI32(f.param_1.plus(0x48)))))))); return 250
        case 252: if ((b((0) < (readI32(f.param_1.plus(0x48))))) != 0) { return 251 } else { return 250 }
        case 253: f.fVar19 = f32(f32((readF32(f.param_1.plus(0x50))) / (f32(Double((readI32(f.param_1.plus(0x44)))))))); return 252
        case 254: if ((b((0) < (readI32(f.param_1.plus(0x44))))) != 0) { return 253 } else { return 252 }
        case 255: f.fVar19 = f32(0.0); return 254
        default: fatalError("bad C state: \(pc)")
    }
}

private func algorithmconvertprocessStep8(_ f: algorithmconvertprocessFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 256: f.fVar20 = f32(0.0); return 255
        case 257: writeF32(f.param_1.plus(0x50), f32(f32((f.fVar10) + (readF32(f.param_1.plus(0x50)))))); return 256
        case 258: writeI32(f.param_1.plus(0x44), ((readI32(f.param_1.plus(0x44))) &+ (1))); return 257
        case 259: if ((b((0.0) < (f32((f.fVar10) - (f.fVar18))))) != 0) { return 258 } else { return 256 }
        case 260: writeF32(f.param_1.plus(0x4c), f32(f32((f.fVar10) + (readF32(f.param_1.plus(0x4c)))))); return 256
        case 261: writeI32(f.param_1.plus(0x48), ((readI32(f.param_1.plus(0x48))) &+ (1))); return 260
        case 262: if ((b((0.0) <= (f32((f.fVar10) - (f.fVar18))))) != 0) { return 259 } else { return 261 }
        case 263: f.fVar18 = f32(((readF32(f.param_1.plus(0x9a4))) + (-(20.0)))); return 262
        case 264: f.fVar10 = f32(((readF32(f.param_1.plus(0x9a0))) + (-(20.0)))); return 263
        case 265: return 26
        case 266: if ((b((f.param_5) != (((((f.param_5) / (5))) &* (5))))) != 0) { return 265 } else { return 264 }
        case 267: writeI32(f.param_1.plus(0x2c), readI32(f.param_1.plus(0x28))); return 266
        case 268: f.fVar18 = f32(0.0); return 267
        case 269: f.fVar10 = f32(-(1.0)); return 268
        case 270: if ((b((readI32(f.param_1.plus(0x34))) != (0))) != 0) { return 269 } else { return 268 }
        case 271: f.fVar10 = f32(0.0); return 270
        case 272: f.fVar11 = f32(f32(temperature_compensation(f.param_1.plus(0x974), f.param_3, f.fVar10, f.iVar2))); return 271
        case 273: f.fVar10 = f32(f32(Kalman_Filter(f.param_1.plus(0x158), f.fVar10, f.param_5))); return 272
        case 274: f.fVar10 = f32(f32(Abnormal_Value_Correction(f.pjVar9, readF32(f.param_1.plus(0xdc)), f.param_2, f.iVar2))); return 273
        case 275: f.pjVar9 = f.param_1.plus(0xdc); return 274
        case 276: writeI32(f.param_1.plus(0x34), f.uVar7); return 275
        case 277: f.uVar7 = 1; return 1
        case 278: return 3
        case 279: if ((b((((Int32(bitPattern: UInt32(bitPattern: (f.uVar6)) >> UInt32((4 & 31)))) & 1)) == (0))) != 0) { return 278 } else { return 0 }
        case 280: writeI32(f.param_1.plus(0x38), 0); return 279
        case 281: return 2
        case 282: f.uVar7 = 2; return 281
        case 283: if ((b((((Int32(bitPattern: UInt32(bitPattern: (f.uVar6)) >> UInt32((1 & 31)))) & 1)) != (0))) != 0) { return 282 } else { return 280 }
        case 284: writeI32(f.param_1.plus(0x34), 0); return 275
        case 285: return 1
        case 286: f.uVar7 = 2; return 285
        case 287: if ((b((((Int32(bitPattern: UInt32(bitPattern: (f.uVar6)) >> UInt32((5 & 31)))) & 1)) != (0))) != 0) { return 286 } else { return 284 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func algorithmconvertprocessStep9(_ f: algorithmconvertprocessFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 288: return 0
        case 289: if ((b((((Int32(bitPattern: UInt32(bitPattern: (f.uVar6)) >> UInt32((4 & 31)))) & 1)) != (0))) != 0) { return 288 } else { return 3 }
        case 290: writeI32(f.param_1.plus(0x38), f.uVar7); return 289
        case 291: f.uVar7 = 1; return 2
        case 292: if ((b((((f.uVar6) & 1)) == (0))) != 0) { return 283 } else { return 291 }
        case 293: f.uVar6 = Abnormal_Judgement(f.param_1.plus(0x78), f.param_2, f.param_3, f.iVar2); return 292
        case 294: f.result = f32(0.0); return C_DONE
        case 295: if ((b((0) == 0 && (f.param_1).buffer.isEmpty)) != 0) { return 294 } else { return 293 }
        case 296: f.result = f32(-(1.0)); return C_DONE
        case 297: if ((b((f.param_5) < (1))) != 0) { return 296 } else { return 295 }
        case 298: f.iVar2 = ((f.param_5) &+ ((0 &- (1)))); return 297
        default: fatalError("bad C state: \(pc)")
    }
}

private func algorithm_convert_process(_ param_1: Ptr, _ param_2: Double, _ param_3: Double, _ param_4: Double, _ param_5: Int32, _ param_6: Ptr, _ param_7: Double, _ param_8: Double) -> Double {
    let f: algorithmconvertprocessFrame = algorithmconvertprocessFrame(param_1, f32(param_2), f32(param_3), f32(param_4), param_5, param_6, f32(param_7), f32(param_8))
    var pc: Int32 = 298
    while (true) {
        switch pc / 32 {
            case 0: pc = algorithmconvertprocessStep0(f, pc)
            case 1: pc = algorithmconvertprocessStep1(f, pc)
            case 2: pc = algorithmconvertprocessStep2(f, pc)
            case 3: pc = algorithmconvertprocessStep3(f, pc)
            case 4: pc = algorithmconvertprocessStep4(f, pc)
            case 5: pc = algorithmconvertprocessStep5(f, pc)
            case 6: pc = algorithmconvertprocessStep6(f, pc)
            case 7: pc = algorithmconvertprocessStep7(f, pc)
            case 8: pc = algorithmconvertprocessStep8(f, pc)
            case 9: pc = algorithmconvertprocessStep9(f, pc)
            default: fatalError("bad C chunk: \(pc)")
        }
        if (pc == C_DONE) { return f.result }
    }
}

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
        case 19: f.fVar6 = f32(f32((f.param_4) - (readF32(f.param_1.plus(0x20))))); return 18
        case 20: if ((b(((b((0x11f) < (f.param_9))) != 0) && ((b((4.0) < (f32((readF32(f.param_1.plus(0x3c))) - (readF32(f.param_1.plus(0x38))))))) != 0))) != 0) { return 19 } else { return 17 }
        case 21: return 2
        case 22: writeI64(f.param_1.plus(0x30), Int64((0))); return 21
        case 23: writeI32(f.param_1.plus(8), 1); return 22
        case 24: if ((b((f.fVar6) < (1.0))) != 0) { return 23 } else { return 17 }
        case 25: f.fVar6 = f32(f32((f.param_3) - (readF32(f.param_1.plus(0x20))))); return 1
        case 26: if ((b(((b((0x11f) < (f.param_9))) != 0) || ((b((f32((readF32(f.param_1.plus(0x3c))) - (readF32(f.param_1.plus(0x38))))) <= (4.0))) != 0))) != 0) { return 20 } else { return 25 }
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
        case 46: writeF32(f.param_1.plus(0x28), f32(f32((f.fVar4) / (f32(Double((((f.iVar1) &+ (1))))))))); return 45
        case 47: writeI32(f.param_1.plus(0xc), ((f.iVar1) &+ (1))); return 46
        case 48: writeI32(f.param_1.plus(8), 0); return 47
        case 49: writeF32(f.param_1.plus(0x1c), f32(f.fVar6)); return 48
        case 50: writeF32(f.param_1.plus(0x10), f32(f.fVar4)); return 49
        case 51: f.fVar4 = f32(f32((f32((readF32(f.param_1.plus(0x10))) + (f32(Double((((f.param_9) &+ ((0 &- (1)))))))))) - (f32(Double((readI32(f.param_1.plus(0x18)))))))); return 50
        case 52: writeI32(f.param_1.plus(0x14), ((f.param_9) &+ ((0 &- (1))))); return 51
        case 53: f.iVar1 = readI32(f.param_1.plus(0xc)); return 52
        case 54: if ((b(((b(((b((f.fVar4) < (-(5.0)))) != 0) || ((b((abs(f32((f.fVar6) - (readF32(f.param_1.plus(0x20)))))) < (2.0))) != 0))) != 0) && ((b((f.fVar6) < (((f.param_6) * (DAT_0012ef70))))) != 0))) != 0) { return 53 } else { return 11 }
        case 55: writeF32(f.param_1.plus(0x28), f32(f32((f.fVar6) / (f32(Double((((f.iVar1) &+ (1))))))))); return 11
        case 56: writeI32(f.param_1.plus(0xc), ((f.iVar1) &+ (1))); return 55
        case 57: writeI32(f.param_1.plus(8), 0); return 56
        case 58: writeF32(f.param_1.plus(0x10), f32(f.fVar6)); return 57
        case 59: f.fVar6 = f32(f32((f32((readF32(f.param_1.plus(0x10))) + (f32(Double((((f.param_9) &+ ((0 &- (1)))))))))) - (f32(Double((readI32(f.param_1.plus(0x18)))))))); return 58
        case 60: writeF32(f.param_1.plus(0x1c), f32(f.fVar6)); return 59
        case 61: writeI32(f.param_1.plus(0x14), ((f.param_9) &+ ((0 &- (1))))); return 60
        case 62: f.iVar1 = readI32(f.param_1.plus(0xc)); return 61
        case 63: if ((b(((b(((b((f.fVar4) < (-(5.0)))) != 0) || ((b((abs(f32((f.fVar6) - (readF32(f.param_1.plus(0x20)))))) < (1.5))) != 0))) != 0) && ((b(((b(((b((f.fVar4) < (-(2.0)))) != 0) && ((b((f.fVar6) < (((f.param_7) * (0.7))))) != 0))) != 0) || ((b(((b(((b((f.fVar4) < (-(5.0)))) != 0) && ((b((f.fVar4) < (-(2.0)))) != 0))) != 0) && ((b((f32((f.fVar6) - (readF32(f.param_1.plus(0x20))))) < (1.5))) != 0))) != 0))) != 0))) != 0) { return 62 } else { return 11 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func CalibrationbaselineStep2(_ f: CalibrationbaselineFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 64: if ((b((f.param_9) < (0x240))) != 0) { return 54 } else { return 63 }
        case 65: f.fVar4 = f32(f32((readF32(f.param_1.plus(0x30))) - (f.fVar3))); return 64
        case 66: if ((b(((b((0.0) <= (f.fVar5))) != 0) || ((b((readI32(f.param_1.plus(8))) != (1))) != 0))) != 0) { return 42 } else { return 65 }
        case 67: f.fVar5 = f32(readF32(f.param_1.plus(4))); return 66
        case 68: if ((b((f.fVar3) <= (0.0))) != 0) { return 31 } else { return 67 }
        case 69: return 3
        case 70: if ((b((f.param_9) < (6))) != 0) { return 69 } else { return 68 }
        case 71: writeF32(f.param_1, f32(f.fVar3)); return 70
        case 72: f.fVar3 = f32(f32((f.param_2) - (f.fVar6))); return 71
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
    var param_31: Double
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
    var dVar11: Double = 0.0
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
    var fVar24: Double = 0.0
    var fVar25: Double = 0.0
    var fVar26: Double = 0.0
    var fVar27: Double = 0.0
    var fVar28: Double = 0.0
    var fVar29: Double = 0.0
    var fVar30: Double = 0.0
    var dVar31: Double = 0.0
    var dVar32: Double = 0.0
    var dVar33: Double = 0.0
    var fVar34: Double = 0.0
    var dVar35: Double = 0.0
    var fVar36: Double = 0.0
    var fVar37: Double = 0.0
    var dVar38: Double = 0.0
    var fVar39: Double = 0.0
    var fVar40: Double = 0.0
    var fVar41: Double = 0.0
    var dVar42: Double = 0.0
    var fVar43: Double = 0.0
    var dVar44: Double = 0.0
    var dVar45: Double = 0.0
    var dVar46: Double = 0.0
    var dVar47: Double = 0.0
    var dVar48: Double = 0.0
    var fVar49: Double = 0.0
    var dVar50: Double = 0.0
    var fVar51: Double = 0.0
    var fVar52: Double = 0.0
    var dVar53: Double = 0.0
    var fVar54: Double = 0.0
    var fVar55: Double = 0.0
    var fVar56: Double = 0.0
    var dVar57: Double = 0.0
    var fVar58: Double = 0.0
    var dVar59: Double = 0.0
    var result: Double = 0.0
    init(_ param_1: Ptr, _ param_2: Double, _ param_3: Double, _ param_4: Double, _ param_5: Double, _ param_6: Double, _ param_7: Double, _ param_8: Double, _ param_9: Double, _ param_10: Double, _ param_11: Double, _ param_12: Double, _ param_13: Double, _ param_14: Int32, _ param_15: Double, _ param_16: Double, _ param_17: Double, _ param_18: Double, _ param_19: Double, _ param_20: Double, _ param_21: Double, _ param_22: Double, _ param_23: Double, _ param_24: Double, _ param_25: Double, _ param_26: Int32, _ param_27: Double, _ param_28: Double, _ param_29: Double, _ param_30: Double, _ param_31: Double) {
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
        self.param_31 = param_31
    }
}

private func adjustmentrangeStep0(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 0: return 1572
        case 1: return 1581
        case 2: return 1571
        case 3: return 1567
        case 4: return 1320
        case 5: return 1414
        case 6: return 1413
        case 7: return 1412
        case 8: return 1125
        case 9: return 1145
        case 10: return 1187
        case 11: return 1165
        case 12: return 1162
        case 13: return 1154
        case 14: return 1193
        case 15: return 1225
        case 16: return 1246
        case 17: return 1259
        case 18: return 1263
        case 19: return 1273
        case 20: return 1270
        case 21: return 1288
        case 22: return 1297
        case 23: return 1295
        case 24: return 1099
        case 25: return 1077
        case 26: return 1064
        case 27: return 1032
        case 28: return 1031
        case 29: return 1000
        case 30: return 998
        case 31: return 950
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep1(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 32: return 949
        case 33: return 948
        case 34: return 947
        case 35: return 880
        case 36: return 864
        case 37: return 862
        case 38: return 699
        case 39: return 652
        case 40: return 638
        case 41: return 620
        case 42: return 591
        case 43: return 590
        case 44: return 532
        case 45: return 531
        case 46: return 530
        case 47: return 420
        case 48: return 409
        case 49: return 369
        case 50: return 368
        case 51: return 362
        case 52: return 299
        case 53: return 298
        case 54: return 665
        case 55: return 231
        case 56: return 228
        case 57: return 809
        case 58: return 174
        case 59: return 172
        case 60: return 76
        case 61: return 67
        case 62: return 65
        case 63: return 64
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep2(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 64: f.result = f32(f32(f.dVar31)); return C_DONE
        case 65: f.result = f32(f32(((f.dVar57) * (0.25)))); return C_DONE
        case 66: if ((b(((b((f.param_4) < (3.0))) != 0) || ((b(((b((f.param_5) < (3.0))) != 0) && ((b(((b(!((f.bVar6) != 0))) != 0) && ((b((f.bVar4) == (f.bVar2))) != 0))) != 0))) != 0))) != 0) { return 62 } else { return 63 }
        case 67: f.dVar31 = ((f.dVar57) * (0.5)); return 66
        case 68: f.bVar2 = b((0) != 0); return 61
        case 69: f.bVar6 = b((b((f.dVar57) == (DAT_0012ee78))) != 0); return 68
        case 70: f.bVar4 = b((b((f.dVar57) < (DAT_0012ee78))) != 0); return 69
        case 71: if ((b(((b(!((b(((f.dVar57)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ee78)).isNaN)) != 0))) != 0))) != 0) { return 70 } else { return 61 }
        case 72: f.bVar2 = b((1) != 0); return 71
        case 73: f.bVar6 = b((0) != 0); return 72
        case 74: f.bVar4 = b((0) != 0); return 73
        case 75: return 35
        case 76: if ((b((f.dVar35) < (3.9))) != 0) { return 75 } else { return 74 }
        case 77: return 62
        case 78: if ((b(((b((((f.dVar48) + (f.dVar46))) < (DAT_0012f050))) != 0) && ((b(((b(((b((((f.dVar48) + (f.dVar46))) < (3.0))) != 0) || ((b((((f.dVar48) + (f.dVar38))) < (3.9))) != 0))) != 0) || ((b((((f.dVar48) + (f.dVar53))) < (3.9))) != 0))) != 0))) != 0) { return 77 } else { return 60 }
        case 79: f.dVar48 = ((f.dVar57) * (0.25)); return 78
        case 80: return 63
        case 81: if ((b(((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f050))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar46))) < (3.0))) != 0) || ((b((((f.dVar31) + (f.dVar38))) < (3.9))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (3.9))) != 0))) != 0))) != 0) { return 80 } else { return 79 }
        case 82: f.dVar31 = ((f.dVar57) * (0.5)); return 81
        case 83: return 63
        case 84: if ((b(((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f050))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar46))) < (3.0))) != 0) || ((b((((f.dVar31) + (f.dVar38))) < (3.9))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (3.9))) != 0))) != 0))) != 0) { return 83 } else { return 82 }
        case 85: f.dVar31 = ((f.dVar57) * (0.75)); return 84
        case 86: f.result = f32(f.fVar54); return C_DONE
        case 87: if ((b((f.fVar30) < (3.9))) != 0) { return 86 } else { return 85 }
        case 88: f.result = f32(f.fVar54); return C_DONE
        case 89: if ((b((f.fVar58) < (3.0))) != 0) { return 88 } else { return 87 }
        case 90: f.result = f32(f.fVar54); return C_DONE
        case 91: if ((b((f.fVar24) < (3.5))) != 0) { return 90 } else { return 89 }
        case 92: if ((b((f.fVar58) < (DAT_0012f050))) != 0) { return 91 } else { return 85 }
        case 93: return 36
        case 94: f.bVar2 = b((0) != 0); return 93
        case 95: f.bVar6 = b((b((f.dVar57) == (DAT_0012ee78))) != 0); return 94
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep3(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 96: f.bVar4 = b((b((f.dVar57) < (DAT_0012ee78))) != 0); return 95
        case 97: if ((b(((b(!((b(((f.dVar57)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ee78)).isNaN)) != 0))) != 0))) != 0) { return 96 } else { return 93 }
        case 98: f.bVar2 = b((1) != 0); return 97
        case 99: f.bVar6 = b((0) != 0); return 98
        case 100: f.bVar4 = b((0) != 0); return 99
        case 101: return 37
        case 102: if ((b((f.dVar35) < (3.9))) != 0) { return 101 } else { return 100 }
        case 103: return 30
        case 104: if ((b((((f.dVar32) + (f.dVar46))) < (3.5))) != 0) { return 103 } else { return 102 }
        case 105: f.dVar32 = ((f.dVar57) * (0.25)); return 104
        case 106: return 63
        case 107: if ((b(((b((((f.dVar31) + (f.dVar46))) < (3.5))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.5)); return ((f.dVar57) * (0.5)) })(); return b((((f.dVar31) + (f.dVar46))) < (3.5)) })()) != 0))) != 0) { return 106 } else { return 105 }
        case 108: f.dVar31 = ((f.dVar57) * (0.75)); return 107
        case 109: if ((b(((b(((b((f.param_16) <= (f.param_5))) != 0) || ((b((f.param_16) <= (f.param_3))) != 0))) != 0) || ((b((f.param_16) <= (f.param_4))) != 0))) != 0) { return 108 } else { return 92 }
        case 110: return 30
        case 111: return 62
        case 112: return 30
        case 113: return 62
        case 114: if ((b(((b((f.param_4) < (3.0))) != 0) || ((b(((b((f.param_5) < (3.0))) != 0) && ((b((DAT_0012ee78) < (f.dVar57))) != 0))) != 0))) != 0) { return 113 } else { return 112 }
        case 115: return 62
        case 116: if ((b((DAT_0012ee78) <= (f.dVar57))) != 0) { return 115 } else { return 112 }
        case 117: if ((b((3.9) <= (f.dVar35))) != 0) { return 114 } else { return 116 }
        case 118: if ((b(((b((DAT_0012f030) <= (((f.dVar48) + (f.dVar46))))) != 0) || ((b(((b(((b((3.5) <= (((f.dVar48) + (f.dVar38))))) != 0) && ((b((DAT_0012f030) <= (((f.dVar48) + (f.dVar53))))) != 0))) != 0) && ((b((3.0) <= (((f.dVar48) + (f.dVar46))))) != 0))) != 0))) != 0) { return 117 } else { return 111 }
        case 119: f.dVar48 = ((f.dVar57) * (0.25)); return 118
        case 120: return 30
        case 121: if ((b(((b((f.dVar31) < (DAT_0012f030))) != 0) && ((b(((b(((b((((f.dVar32) + (f.dVar38))) < (3.5))) != 0) || ((b((((f.dVar32) + (f.dVar53))) < (DAT_0012f030))) != 0))) != 0) || ((b((f.dVar31) < (3.0))) != 0))) != 0))) != 0) { return 120 } else { return 119 }
        case 122: f.result = f32(f32(f.dVar42)); return C_DONE
        case 123: if ((b(((b(((b(((b((f.fVar28) <= (DAT_0012ee78))) != 0) && ((b((f.fVar27) <= (DAT_0012ee78))) != 0))) != 0) && ((b(((b((f.fVar23) <= (DAT_0012ee78))) != 0) || ((b(((b((f.fVar22) <= (2.0))) != 0) || ((b((3.9) <= (f.dVar48))) != 0))) != 0))) != 0))) != 0) || ((b(((b((f.dVar50) < (DAT_0012f030))) != 0) && ((b(((b(((b((((f.dVar42) + (f.dVar38))) < (3.5))) != 0) || ((b((((f.dVar42) + (f.dVar53))) < (DAT_0012f030))) != 0))) != 0) || ((b((f.dVar50) < (3.0))) != 0))) != 0))) != 0))) != 0) { return 122 } else { return 121 }
        case 124: f.result = f32(f.fVar54); return C_DONE
        case 125: if ((b(((b((f.dVar50) < (f.dVar48))) != 0) && ((b((((f.dVar42) + (f.dVar53))) < (f.dVar48))) != 0))) != 0) { return 124 } else { return 123 }
        case 126: f.dVar50 = ((f.dVar42) + (f.dVar46)); return 125
        case 127: f.dVar42 = ((f.dVar57) * (0.75)); return 126
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep4(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 128: if ((b(((b((f.dVar31) < (f.dVar48))) != 0) || ((b((((f.dVar32) + (f.dVar53))) < (f.dVar48))) != 0))) != 0) { return 127 } else { return 110 }
        case 129: f.dVar31 = ((f.dVar32) + (f.dVar46)); return 128
        case 130: f.dVar32 = ((f.dVar57) * (0.5)); return 129
        case 131: return 59
        case 132: if ((b(((b(((b((2.5) <= (f.param_3))) != 0) && ((b((2.5) <= (f.param_4))) != 0))) != 0) && ((b((2.5) <= (f.param_5))) != 0))) != 0) { return 131 } else { return 130 }
        case 133: return 30
        case 134: f.result = f32(f.fVar54); return C_DONE
        case 135: if ((b((f.dVar57) < (DAT_0012ef38))) != 0) { return 134 } else { return 133 }
        case 136: f.result = f32(f.fVar54); return C_DONE
        case 137: if ((b((((f.dVar32) + (f.dVar46))) < (3.0))) != 0) { return 136 } else { return 133 }
        case 138: f.dVar32 = ((f.dVar57) * (0.75)); return 137
        case 139: return 63
        case 140: if ((b((3.0) <= (((f.dVar31) + (f.dVar46))))) != 0) { return 139 } else { return 138 }
        case 141: f.dVar31 = ((f.dVar57) * (0.5)); return 140
        case 142: if ((b((DAT_0012f030) <= (((f.dVar32) + (f.dVar46))))) != 0) { return 135 } else { return 141 }
        case 143: f.dVar32 = ((f.dVar57) * (0.25)); return 142
        case 144: f.result = f32(f.fVar54); return C_DONE
        case 145: if ((b(((b(((b((f.fVar28) <= (0.7))) != 0) && ((b((f.fVar27) <= (0.7))) != 0))) != 0) && ((b((f.fVar23) <= (0.7))) != 0))) != 0) { return 144 } else { return 143 }
        case 146: f.result = f32(f.fVar54); return C_DONE
        case 147: if ((b((3.9) <= (f.dVar48))) != 0) { return 146 } else { return 145 }
        case 148: f.result = f32(f.fVar54); return C_DONE
        case 149: if ((b((f.dVar44) <= (1.2))) != 0) { return 148 } else { return 147 }
        case 150: f.result = f32(f.fVar54); return C_DONE
        case 151: if ((b((f.dVar48) <= (2.8))) != 0) { return 150 } else { return 149 }
        case 152: return 33
        case 153: if ((b(((b(((b(((b(((b((60.0) < (f.param_20))) != 0) && ((b((3.0) < (f.param_16))) != 0))) != 0) && ((b(((b((DAT_0012f058) < (f.dVar57))) != 0) && ((b(((b(((b((f.param_3) < (2.0))) != 0) || ((b((f.param_4) < (2.0))) != 0))) != 0) || ((b(((b((f.param_5) < (2.0))) != 0) && ((b((3.0) < (f.fVar36))) != 0))) != 0))) != 0))) != 0))) != 0) || ((b(((b((4.5) < (f.param_16))) != 0) && ((b(((b(((b((60.0) < (f.param_20))) != 0) && ((b(((b(((b((f.dVar46) < (2.8))) != 0) || ((b((f.dVar53) < (2.8))) != 0))) != 0) || ((b((f.dVar38) < (2.8))) != 0))) != 0))) != 0) && ((b((3.0) < (f.fVar36))) != 0))) != 0))) != 0))) != 0) || ((b(((b((3.0) < (f.param_16))) != 0) && ((b(((b(((b(((b((9.0) < (f.param_23))) != 0) || ((b(((b((DAT_0012f070) < (f.dVar44))) != 0) && ((b((7.8) < (f.dVar59))) != 0))) != 0))) != 0) && ((b((f.dVar48) < (3.8))) != 0))) != 0) && ((b((DAT_0012ee90) < (f.dVar44))) != 0))) != 0))) != 0))) != 0) { return 152 } else { return 151 }
        case 154: if ((b(((b(((b((3.9) <= (f.dVar46))) != 0) || ((b((f.dVar57) <= (DAT_0012f058))) != 0))) != 0) || ((b(((b((DAT_0012f048) <= (f.dVar48))) != 0) || ((b(((b(((b((f.fVar22) <= (1.5))) != 0) || ((b(((b(((b((3.5) <= (f.param_3))) != 0) && ((b((3.5) <= (f.param_4))) != 0))) != 0) && ((b((3.5) <= (f.param_5))) != 0))) != 0))) != 0) || ((b((f.fVar36) <= (3.0))) != 0))) != 0))) != 0))) != 0) { return 153 } else { return 132 }
        case 155: return 63
        case 156: return 32
        case 157: if ((b((((f.dVar31) + (f.dVar46))) <= (3.5))) != 0) { return 156 } else { return 155 }
        case 158: f.dVar31 = ((f.dVar57) * (0.25)); return 157
        case 159: f.result = f32(f.fVar54); return C_DONE
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep5(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 160: if ((b((f.fVar58) <= (3.5))) != 0) { return 159 } else { return 158 }
        case 161: f.result = f32(0.0); return C_DONE
        case 162: if ((b(((b((3.5) <= (f.fVar58))) != 0) && ((b((3.5) <= (f.fVar24))) != 0))) != 0) { return 161 } else { return 160 }
        case 163: if ((b(((b((DAT_0012f048) < (f.dVar31))) != 0) && ((b(((b((DAT_0012f058) < (f.dVar57))) != 0) && ((b(((b(((b((f.dVar46) < (3.3))) != 0) || ((b((f.dVar53) < (3.3))) != 0))) != 0) || ((b((f.dVar38) < (3.3))) != 0))) != 0))) != 0))) != 0) { return 162 } else { return 154 }
        case 164: return 30
        case 165: f.result = f32(f.fVar54); return C_DONE
        case 166: if ((b((((f.dVar32) + (f.dVar46))) <= (3.0))) != 0) { return 165 } else { return 164 }
        case 167: f.dVar32 = ((f.dVar57) * (0.75)); return 166
        case 168: f.result = f32(f.fVar54); return C_DONE
        case 169: if ((b((f32((f.fVar54) + (f.param_16))) <= (DAT_0012f098))) != 0) { return 168 } else { return 167 }
        case 170: if ((b(((b((0.35) < (f.dVar47))) != 0) && ((b((f.fVar36) < (4.0))) != 0))) != 0) { return 169 } else { return 163 }
        case 171: if ((b(((b(((b((3.9) <= (f.dVar38))) != 0) || ((b((3.9) <= (f.dVar46))) != 0))) != 0) || ((b(((b((3.9) <= (f.dVar53))) != 0) || ((b((f.dVar31) <= (3.9))) != 0))) != 0))) != 0) { return 170 } else { return 109 }
        case 172: f.result = f32(((f.fVar54) * (0.75))); return C_DONE
        case 173: f.result = f32(f.fVar54); return C_DONE
        case 174: if ((b((f32((f.fVar54) + (f.param_16))) <= (4.8))) != 0) { return 173 } else { return 59 }
        case 175: return 60
        case 176: return 62
        case 177: if ((b(((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (DAT_0012f030))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (DAT_0012f030))) != 0))) != 0) || ((b((f.dVar48) < (2.8))) != 0))) != 0))) != 0) { return 176 } else { return 175 }
        case 178: f.dVar31 = ((f.dVar57) * (0.25)); return 177
        case 179: return 63
        case 180: if ((b(((b((f.dVar48) < (DAT_0012f030))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (DAT_0012f030))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (DAT_0012f030))) != 0))) != 0) || ((b((f.dVar48) < (2.8))) != 0))) != 0))) != 0) { return 179 } else { return 178 }
        case 181: f.dVar48 = ((f.dVar31) + (f.dVar46)); return 180
        case 182: f.dVar31 = ((f.dVar57) * (0.5)); return 181
        case 183: return 63
        case 184: if ((b(((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (DAT_0012f030))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (DAT_0012f030))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (2.8))) != 0))) != 0))) != 0) { return 183 } else { return 182 }
        case 185: f.dVar31 = ((f.dVar57) * (0.75)); return 184
        case 186: return 31
        case 187: return 33
        case 188: return 32
        case 189: if ((b((f.dVar57) < (DAT_0012ee78))) != 0) { return 188 } else { return 187 }
        case 190: if ((b((f.dVar35) < (3.9))) != 0) { return 189 } else { return 186 }
        case 191: return 63
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep6(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 192: if ((b(((b((((f.dVar31) + (f.dVar46))) < (3.5))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.5))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (3.5))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (3.0))) != 0))) != 0))) != 0) { return 191 } else { return 190 }
        case 193: f.dVar31 = ((f.dVar57) * (0.25)); return 192
        case 194: return 63
        case 195: if ((b(((b((((f.dVar31) + (f.dVar46))) < (3.5))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.5))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (3.5))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (3.0))) != 0))) != 0))) != 0) { return 194 } else { return 193 }
        case 196: f.dVar31 = ((f.dVar57) * (0.5)); return 195
        case 197: return 63
        case 198: if ((b(((b((((f.dVar31) + (f.dVar46))) < (3.5))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.5))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (3.5))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (3.0))) != 0))) != 0))) != 0) { return 197 } else { return 196 }
        case 199: f.dVar31 = ((f.dVar57) * (0.75)); return 198
        case 200: if ((b(((b((f.dVar46) < (DAT_0012f038))) != 0) || ((b((f.param_16) < (2.5))) != 0))) != 0) { return 199 } else { return 190 }
        case 201: f.result = f32(f.fVar54); return C_DONE
        case 202: if ((b((((((f.dVar57) * (0.75))) + (f.dVar46))) < (3.0))) != 0) { return 201 } else { return 200 }
        case 203: f.result = f32(f.fVar54); return C_DONE
        case 204: if ((b((f.fVar30) < (3.5))) != 0) { return 203 } else { return 202 }
        case 205: f.result = f32(f.fVar54); return C_DONE
        case 206: if ((b((f.fVar24) < (3.5))) != 0) { return 205 } else { return 204 }
        case 207: if ((b(((b(((b((f.dVar46) < (DAT_0012f038))) != 0) || ((b((f.param_16) < (2.5))) != 0))) != 0) && ((b((f.fVar58) < (3.5))) != 0))) != 0) { return 206 } else { return 200 }
        case 208: if ((b((6.0) < (f.param_23))) != 0) { return 207 } else { return 190 }
        case 209: f.result = f32(f.fVar54); return C_DONE
        case 210: if ((b((f32((f.fVar54) + (f.param_16))) <= (DAT_0012f038))) != 0) { return 209 } else { return 208 }
        case 211: f.result = f32(f.fVar54); return C_DONE
        case 212: if ((b((f.fVar58) <= (DAT_0012f030))) != 0) { return 211 } else { return 210 }
        case 213: return 32
        case 214: if ((b(((b(((b(((b((2.3) < (f.param_17))) != 0) && ((b((f.dVar48) < (DAT_0012f070))) != 0))) != 0) && ((b((1.0) < (f.fVar22))) != 0))) != 0) && ((b((f.dVar47) < (0.3))) != 0))) != 0) { return 213 } else { return 212 }
        case 215: if ((b(((b((f.fVar58) < (3.5))) != 0) || ((b((f.fVar30) < (3.5))) != 0))) != 0) { return 214 } else { return 185 }
        case 216: f.result = f32(f.fVar54); return C_DONE
        case 217: if ((b((f.dVar57) <= (0.7))) != 0) { return 216 } else { return 215 }
        case 218: f.result = f32(f.fVar54); return C_DONE
        case 219: if ((b((f.param_23) <= (7.0))) != 0) { return 218 } else { return 217 }
        case 220: f.result = f32(f.fVar54); return C_DONE
        case 221: if ((b((DAT_0012f070) <= (f.dVar32))) != 0) { return 220 } else { return 219 }
        case 222: f.result = f32(f.fVar54); return C_DONE
        case 223: if ((b((f.dVar44) <= (DAT_0012ef38))) != 0) { return 222 } else { return 221 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep7(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 224: if ((b((f.dVar44) <= (0.7))) != 0) { return 223 } else { return 217 }
        case 225: f.result = f32(f.fVar54); return C_DONE
        case 226: if ((b((3.9) <= (f.dVar48))) != 0) { return 225 } else { return 224 }
        case 227: if ((b(((b((f.param_20) <= (60.0))) != 0) || ((b((f.dVar47) <= (0.3))) != 0))) != 0) { return 226 } else { return 58 }
        case 228: f.result = f32(f32(f.dVar31)); return C_DONE
        case 229: return 55
        case 230: if ((b(((b((f.param_4) < (3.0))) != 0) || ((b(((b((f.param_5) < (3.0))) != 0) && ((b((DAT_0012ee78) < (f.dVar57))) != 0))) != 0))) != 0) { return 229 } else { return 56 }
        case 231: f.result = f32(f32(f.dVar48)); return C_DONE
        case 232: if ((b((DAT_0012ee78) <= (f.dVar57))) != 0) { return 55 } else { return 56 }
        case 233: if ((b((3.9) <= (f.dVar35))) != 0) { return 230 } else { return 232 }
        case 234: f.dVar31 = ((f.dVar57) * (0.5)); return 233
        case 235: f.dVar48 = ((f.dVar57) * (0.25)); return 234
        case 236: return 55
        case 237: if ((b(((b((f.dVar46) < (3.5))) != 0) && ((b(((b((f.dVar53) < (3.9))) != 0) || ((b((f.dVar46) < (3.3))) != 0))) != 0))) != 0) { return 236 } else { return 235 }
        case 238: f.dVar48 = ((f.dVar57) * (0.25)); return 237
        case 239: return 56
        case 240: if ((b(((b((f.dVar53) < (3.9))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar46 = ((((f.dVar57) * (0.25))) + (f.dVar46)); return ((((f.dVar57) * (0.25))) + (f.dVar46)) })(); return b((f.dVar46) < (3.3)) })()) != 0))) != 0) { return 239 } else { return 238 }
        case 241: f.dVar46 = ((((f.dVar57) * (0.25))) + (f.dVar46)); return 238
        case 242: if ((b((((f.dVar31) + (f.dVar46))) < (3.5))) != 0) { return 240 } else { return 241 }
        case 243: return 55
        case 244: if ((b(((b((((f.dVar48) + (f.dVar46))) < (3.5))) != 0) && ((b(((b((f.dVar53) < (3.9))) != 0) || ((b((((((f.dVar57) * (0.25))) + (f.dVar46))) < (3.3))) != 0))) != 0))) != 0) { return 243 } else { return 242 }
        case 245: f.dVar53 = ((f.dVar31) + (f.dVar53)); return 244
        case 246: f.dVar31 = ((f.dVar57) * (0.5)); return 245
        case 247: f.dVar48 = ((f.dVar57) * (0.75)); return 246
        case 248: f.result = f32(f.fVar54); return C_DONE
        case 249: if ((b((f.fVar58) < (3.3))) != 0) { return 248 } else { return 247 }
        case 250: f.result = f32(f.fVar54); return C_DONE
        case 251: if ((b((f.fVar30) < (3.9))) != 0) { return 250 } else { return 249 }
        case 252: if ((b((f.fVar58) < (3.5))) != 0) { return 251 } else { return 247 }
        case 253: return 52
        case 254: return 56
        case 255: return 52
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep8(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 256: if ((b((DAT_0012ee78) <= (f.dVar57))) != 0) { return 255 } else { return 254 }
        case 257: return 52
        case 258: return 56
        case 259: if ((b(((b((3.0) <= (f.param_4))) != 0) && ((b(((b((3.0) <= (f.param_5))) != 0) || ((b((f.dVar57) <= (DAT_0012ee78))) != 0))) != 0))) != 0) { return 258 } else { return 257 }
        case 260: if ((b((3.9) <= (f.dVar35))) != 0) { return 259 } else { return 256 }
        case 261: if ((b(((b((DAT_0012f050) <= (f.dVar38))) != 0) || ((b((3.9) <= (((f.dVar32) + (f.dVar53))))) != 0))) != 0) { return 260 } else { return 253 }
        case 262: f.dVar32 = ((f.dVar57) * (0.25)); return 261
        case 263: return 56
        case 264: if ((b(((b(((b((f.dVar48) < (DAT_0012f050))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = ((((f.dVar57) * (0.25))) + (f.dVar46)); return ((((f.dVar57) * (0.25))) + (f.dVar46)) })(); return b((f.dVar38) < (DAT_0012f030)) })()) != 0))) != 0) && ((b(((b((((f.dVar31) + (f.dVar53))) < (3.9))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = ((((f.dVar57) * (0.25))) + (f.dVar46)); return ((((f.dVar57) * (0.25))) + (f.dVar46)) })(); return b((f.dVar38) < (3.0)) })()) != 0))) != 0))) != 0) { return 263 } else { return 262 }
        case 265: return 52
        case 266: if ((b(((b(((b((f.dVar38) < (DAT_0012f050))) != 0) || ((b((f.dVar48) < (DAT_0012f030))) != 0))) != 0) && ((b(((b((((f.dVar31) + (f.dVar53))) < (3.9))) != 0) || ((b((f.dVar48) < (3.0))) != 0))) != 0))) != 0) { return 265 } else { return 264 }
        case 267: f.dVar48 = ((f.dVar31) + (f.dVar46)); return 266
        case 268: f.dVar31 = ((f.dVar57) * (0.5)); return 267
        case 269: f.dVar32 = ((f.dVar57) * (0.75)); return 268
        case 270: f.result = f32(f.fVar54); return C_DONE
        case 271: if ((b((f.dVar38) < (3.0))) != 0) { return 270 } else { return 269 }
        case 272: f.dVar38 = ((((f.dVar57) * (0.75))) + (f.dVar46)); return 271
        case 273: f.result = f32(f.fVar54); return C_DONE
        case 274: if ((b((((((f.dVar57) * (0.5))) + (f.dVar53))) < (3.9))) != 0) { return 273 } else { return 272 }
        case 275: if ((b(((b((f.fVar58) < (DAT_0012f050))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = ((((f.dVar57) * (0.75))) + (f.dVar46)); return ((((f.dVar57) * (0.75))) + (f.dVar46)) })(); return b((f.dVar38) < (DAT_0012f030)) })()) != 0))) != 0) { return 274 } else { return 269 }
        case 276: if ((b(((b(((b((f.param_5) < (f.param_16))) != 0) && ((b((f.param_3) < (f.param_16))) != 0))) != 0) && ((b((f.param_4) < (f.param_16))) != 0))) != 0) { return 275 } else { return 252 }
        case 277: return 45
        case 278: f.result = f32(f32(f.dVar57)); return C_DONE
        case 279: f.result = f32(f.fVar54); return C_DONE
        case 280: if ((f.bVar2) != 0) { return 279 } else { return 278 }
        case 281: f.bVar2 = b((b((f.fVar58) < (3.5))) != 0); return 280
        case 282: if ((b(((b((f.fVar30) < (3.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar58)).isNaN)) != 0)) })()) != 0))) != 0) { return 281 } else { return 280 }
        case 283: f.bVar2 = b((0) != 0); return 282
        case 284: if ((b(((b((f.dVar48) <= (2.9))) != 0) || ((b(((b((f.dVar45) <= (DAT_0012f058))) != 0) && ((b(((b((f.dVar50) <= (DAT_0012f058))) != 0) && ((b((f.dVar11) <= (DAT_0012f058))) != 0))) != 0))) != 0))) != 0) { return 283 } else { return 277 }
        case 285: return 46
        case 286: if ((b(((b(((b(((b((2.5) <= (f.param_3))) != 0) && ((b((2.5) <= (f.param_4))) != 0))) != 0) && ((b((2.5) <= (f.param_5))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar57 = ((f.dVar57) * (0.75)); return ((f.dVar57) * (0.75)) })(); return b(((b((3.5) <= (((f.dVar57) + (f.dVar46))))) != 0) || ((b((4.0) <= (((f.dVar57) + (f.dVar53))))) != 0)) })()) != 0))) != 0) { return 285 } else { return 284 }
        case 287: if ((b(((b((f.dVar48) <= (4.1))) != 0) || ((b(((b(((b((3.4) <= (f.dVar53))) != 0) && ((b((3.4) <= (f.dVar38))) != 0))) != 0) && ((b((3.4) <= (f.dVar48))) != 0))) != 0))) != 0) { return 286 } else { return 277 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep9(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 288: return 46
        case 289: if ((b((f.fVar58) < (DAT_0012f050))) != 0) { return 288 } else { return 277 }
        case 290: f.result = f32(((f.fVar54) * (0.5))); return C_DONE
        case 291: f.result = f32(f.fVar54); return C_DONE
        case 292: if ((b(((b((f.dVar44) <= (1.2))) != 0) || ((b((f.dVar48) >= (3.9))) != 0))) != 0) { return 291 } else { return 290 }
        case 293: f.result = f32(f.fVar54); return C_DONE
        case 294: if ((b(((b((f.fVar23) <= (DAT_0012f058))) != 0) && ((b((f.fVar12) <= (DAT_0012f058))) != 0))) != 0) { return 293 } else { return 292 }
        case 295: if ((b(((b(((b(((b((2.5) <= (f.param_3))) != 0) || ((b((f.dVar57) <= (DAT_0012ee78))) != 0))) != 0) && ((b(((b((2.5) <= (f.param_4))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar58 = f32(f.fVar30); return f32(f.fVar30) })(); return b((f.dVar57) <= (DAT_0012ee78)) })()) != 0))) != 0))) != 0) && ((b(((b((2.5) <= (f.param_5))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar58 = f32(f.fVar24); return f32(f.fVar24) })(); return b((f.dVar57) <= (DAT_0012ee78)) })()) != 0))) != 0))) != 0) { return 294 } else { return 289 }
        case 296: if ((b(((b((2.8) <= (f.dVar46))) != 0) || ((b(((b(((b(((b((f.param_4) <= (f.param_3))) != 0) || ((b((f.param_5) <= (f.param_4))) != 0))) != 0) || ((b((3.5) <= (f.param_31))) != 0))) != 0) || ((b(((b((3.5) <= (f.fVar58))) != 0) || ((b((f32((f.param_18) - (f.param_17))) <= (DAT_0012f040))) != 0))) != 0))) != 0))) != 0) { return 287 } else { return 295 }
        case 297: if ((b(((b((3.9) <= (f.dVar46))) != 0) || ((b(((b((3.9) <= (f.dVar53))) != 0) || ((b((3.9) <= (f.dVar38))) != 0))) != 0))) != 0) { return 296 } else { return 276 }
        case 298: f.result = f32(((f.fVar54) * (0.25))); return C_DONE
        case 299: f.result = f32(f32(f.dVar32)); return C_DONE
        case 300: if ((b(((b(((b((f.dVar38) < (3.9))) != 0) && ((b((f.param_16) < (4.5))) != 0))) != 0) && ((b(((b((3.0) <= (f.param_5))) != 0) || ((b((f.dVar42) <= (6.3))) != 0))) != 0))) != 0) { return 52 } else { return 53 }
        case 301: return 43
        case 302: f.fVar49 = f32(f32(f.dVar31)); return 301
        case 303: f.bVar3 = b((0) != 0); return 302
        case 304: f.bVar6 = b((b((f.param_16) == (3.0))) != 0); return 303
        case 305: f.bVar2 = b((b((f.param_16) < (3.0))) != 0); return 304
        case 306: if ((b(!((b(((f.param_16)).isNaN)) != 0))) != 0) { return 305 } else { return 302 }
        case 307: f.bVar3 = b((1) != 0); return 306
        case 308: f.bVar6 = b((0) != 0); return 307
        case 309: f.bVar2 = b((0) != 0); return 308
        case 310: if ((b(((b(!((f.bVar5) != 0))) != 0) && ((b((f.bVar4) == (f.bVar7))) != 0))) != 0) { return 309 } else { return 302 }
        case 311: f.bVar3 = b((0) != 0); return 310
        case 312: f.bVar6 = b((1) != 0); return 311
        case 313: f.bVar2 = b((0) != 0); return 312
        case 314: f.bVar7 = b((0) != 0); return 313
        case 315: f.bVar5 = b((b((f.fVar22) == (1.5))) != 0); return 314
        case 316: f.bVar4 = b((b((f.fVar22) < (1.5))) != 0); return 315
        case 317: if ((b(!((b(((f.fVar22)).isNaN)) != 0))) != 0) { return 316 } else { return 313 }
        case 318: f.bVar7 = b((1) != 0); return 317
        case 319: f.bVar5 = b((0) != 0); return 318
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep10(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 320: f.bVar4 = b((0) != 0); return 319
        case 321: if ((b((f.param_20) < (42.0))) != 0) { return 320 } else { return 313 }
        case 322: f.bVar7 = b((0) != 0); return 321
        case 323: f.bVar5 = b((1) != 0); return 322
        case 324: f.bVar4 = b((0) != 0); return 323
        case 325: return 51
        case 326: if ((b(((b(((b(((b((3.5) < (f.param_3))) != 0) && ((b((3.5) < (f.param_4))) != 0))) != 0) && ((b(((b((f.param_5) < (3.0))) != 0) && ((b((0.5) < (((abs(f.fVar39)) - (abs(f.fVar13)))))) != 0))) != 0))) != 0) || ((b(((b(((b((f.param_5) < (3.0))) != 0) && ((b((0.5) < (f.fVar49))) != 0))) != 0) && ((b(((b(((b((f.fVar12) < (0.3))) != 0) && ((b(((b((f.param_16) < (3.0))) != 0) && ((b((DAT_0012ef38) < (f.fVar18))) != 0))) != 0))) != 0) || ((b(((b(((b((3.0) < (f.param_3))) != 0) && ((b((2.3) < (f.dVar48))) != 0))) != 0) && ((b(((b(((b((1.2) < (f.dVar44))) != 0) || ((b((0.35) < (f.fVar18))) != 0))) != 0) || ((b((8.5) < (f.param_22))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 325 } else { return 324 }
        case 327: f.result = f32(f.fVar54); return C_DONE
        case 328: if ((b((-(0.5)) <= (f.fVar39))) != 0) { return 327 } else { return 326 }
        case 329: return 49
        case 330: f.result = f32(0.0); return C_DONE
        case 331: if ((b(((b((3.5) < (f.param_16))) != 0) && ((b((2.0) < (f.fVar22))) != 0))) != 0) { return 330 } else { return 329 }
        case 332: return 52
        case 333: if ((b(((b(((b((2.4) <= (f.dVar53))) != 0) && ((b(((b((2.4) <= (f.dVar46))) != 0) && ((b((2.4) <= (f.dVar38))) != 0))) != 0))) != 0) || ((b((f.dVar48) <= (2.9))) != 0))) != 0) { return 332 } else { return 331 }
        case 334: if ((b(((b(((b(((b(((b((f.dVar48) < (3.9))) != 0) && ((b((10.0) < (f.param_19))) != 0))) != 0) && ((b((DAT_0012ee90) < (f.dVar44))) != 0))) != 0) && ((b((7.5) < (f.param_23))) != 0))) != 0) && ((b(((b(((b((f.param_4) < (3.0))) != 0) || ((b((f.param_3) < (3.0))) != 0))) != 0) || ((b((f.param_5) < (3.0))) != 0))) != 0))) != 0) { return 333 } else { return 324 }
        case 335: return 52
        case 336: f.result = f32(f.fVar54); return C_DONE
        case 337: if ((b((f.param_19) < (10.0))) != 0) { return 336 } else { return 335 }
        case 338: return 51
        case 339: if ((b(((b(((b((f.param_4) <= (f.param_3))) != 0) || ((b((f.param_5) <= (f.param_4))) != 0))) != 0) || ((b((7.5) <= (f.param_22))) != 0))) != 0) { return 338 } else { return 337 }
        case 340: if ((b(((b(((b((f.dVar53) < (2.8))) != 0) && ((b((0.5) < (f.fVar39))) != 0))) != 0) && ((b(((b((0.6) < (f.fVar39))) != 0) && ((b(((b(((b((60.0) < (f.param_20))) != 0) && ((b((f.param_19) < (11.0))) != 0))) != 0) && ((b(((b((3.9) < (f.dVar48))) != 0) && ((b((6.0) < (f.param_22))) != 0))) != 0))) != 0))) != 0))) != 0) { return 339 } else { return 334 }
        case 341: return 51
        case 342: if ((b(((b(((b(((b((0.6) < (f.fVar39))) != 0) && ((b((f.param_16) < (3.0))) != 0))) != 0) && ((b((11.0) < (f.param_19))) != 0))) != 0) && ((b((8.6) < (f.dVar42))) != 0))) != 0) { return 341 } else { return 340 }
        case 343: return 52
        case 344: if ((b(((b(((b((f.param_19) < (9.0))) != 0) && ((b((0.6) < (f.fVar13))) != 0))) != 0) && ((b(((b((f.param_16) < (3.0))) != 0) && ((b((6.0) < (f.param_22))) != 0))) != 0))) != 0) { return 343 } else { return 342 }
        case 345: if ((b((0.5) < (f.fVar39))) != 0) { return 344 } else { return 340 }
        case 346: return 52
        case 347: return 51
        case 348: if ((b(((b((11.0) <= (f.param_19))) != 0) || ((b((7.5) <= (f.param_22))) != 0))) != 0) { return 347 } else { return 346 }
        case 349: if ((b(((b(((b((DAT_0012f058) < (f.fVar39))) != 0) && ((b((0.6) < (f.fVar13))) != 0))) != 0) && ((b((3.0) < (f.param_16))) != 0))) != 0) { return 348 } else { return 345 }
        case 350: if ((b((f.param_4) < (2.5))) != 0) { return 349 } else { return 340 }
        case 351: return 52
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep11(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 352: return 51
        case 353: if ((b((10.5) <= (f.param_19))) != 0) { return 352 } else { return 351 }
        case 354: f.result = f32(f.fVar54); return C_DONE
        case 355: if ((b((f.fVar49) <= (1.0))) != 0) { return 354 } else { return 351 }
        case 356: if ((b(((b((f.param_5) <= (f.param_4))) != 0) || ((b((2.4) <= (f.dVar38))) != 0))) != 0) { return 353 } else { return 355 }
        case 357: if ((b(((b(((b((f.param_4) < (3.0))) != 0) && ((b((f.param_5) < (3.0))) != 0))) != 0) && ((b(((b((0.5) < (f.fVar49))) != 0) && ((b(((b((f.param_16) < (3.0))) != 0) && ((b((DAT_0012ef38) < (f.fVar18))) != 0))) != 0))) != 0))) != 0) { return 356 } else { return 350 }
        case 358: return 51
        case 359: if ((b(((b(((b(((b(((b((3.5) < (f.param_3))) != 0) && ((b((3.5) < (f.param_5))) != 0))) != 0) && ((b((f.param_4) < (3.0))) != 0))) != 0) && ((b((0.5) < (f32((f.fVar49) - (f.fVar27))))) != 0))) != 0) || ((b(((b(((b((DAT_0012ef60) < (f.fVar49))) != 0) && ((b((3.5) < (f.param_3))) != 0))) != 0) && ((b(((b((3.5) < (f.param_5))) != 0) && ((b(((b(((b((f.dVar53) < (DAT_0012f080))) != 0) && ((b((DAT_0012ee88) < (f.dVar44))) != 0))) != 0) && ((b((8.5) < (f.param_23))) != 0))) != 0))) != 0))) != 0))) != 0) { return 358 } else { return 357 }
        case 360: if ((b((-(0.5)) <= (f.fVar14))) != 0) { return 328 } else { return 359 }
        case 361: f.fVar49 = f32(abs(f.fVar14)); return 360
        case 362: f.result = f32(f32(f.dVar31)); return C_DONE
        case 363: f.result = f32(f32(f.dVar32)); return C_DONE
        case 364: f.result = f32(f.fVar54); return C_DONE
        case 365: if ((f.bVar2) != 0) { return 364 } else { return 363 }
        case 366: f.bVar2 = b((b((f.param_5) < (2.5))) != 0); return 365
        case 367: if ((b(((b((f.param_20) <= (60.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_5)).isNaN)) != 0)) })()) != 0))) != 0) { return 366 } else { return 365 }
        case 368: f.bVar2 = b((1) != 0); return 367
        case 369: if ((b(((b((f.param_3) < (f.param_4))) != 0) && ((b(((b((f.param_4) < (f.param_5))) != 0) && ((b(((b((f.param_5) < (2.5))) != 0) || ((b((f.param_22) < (7.5))) != 0))) != 0))) != 0))) != 0) { return 50 } else { return 51 }
        case 370: return 52
        case 371: return 50
        case 372: return 52
        case 373: return 51
        case 374: if ((b(((b((2.8) <= (f.dVar48))) != 0) || ((b((DAT_0012f030) <= (f.dVar33))) != 0))) != 0) { return 373 } else { return 372 }
        case 375: if ((b(((b(((b((f.param_4) <= (f.param_3))) != 0) || ((b((f.param_5) <= (f.param_4))) != 0))) != 0) || ((b(((b((2.5) <= (f.param_5))) != 0) && ((b((7.5) <= (f.param_22))) != 0))) != 0))) != 0) { return 374 } else { return 371 }
        case 376: f.result = f32(0.0); return C_DONE
        case 377: if ((b(((b((3.5) < (f.param_16))) != 0) && ((b((2.0) < (f.fVar22))) != 0))) != 0) { return 376 } else { return 375 }
        case 378: if ((b(((b(((b((f.dVar53) < (2.4))) != 0) || ((b((f.dVar46) < (2.4))) != 0))) != 0) || ((b((f.dVar38) < (2.4))) != 0))) != 0) { return 377 } else { return 370 }
        case 379: f.result = f32(f.fVar54); return C_DONE
        case 380: if ((b(((b(((b((DAT_0012f038) <= (f.dVar53))) != 0) && ((b((DAT_0012f038) <= (f.dVar46))) != 0))) != 0) && ((b((DAT_0012f038) <= (f.dVar38))) != 0))) != 0) { return 379 } else { return 378 }
        case 381: f.result = f32(f.fVar54); return C_DONE
        case 382: if ((b((f.param_23) <= (7.5))) != 0) { return 381 } else { return 380 }
        case 383: f.result = f32(f.fVar54); return C_DONE
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep12(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 384: if ((b((f.dVar44) <= (DAT_0012ef70))) != 0) { return 383 } else { return 382 }
        case 385: f.result = f32(f.fVar54); return C_DONE
        case 386: if ((b((f.param_19) <= (10.0))) != 0) { return 385 } else { return 384 }
        case 387: f.result = f32(f.fVar54); return C_DONE
        case 388: if ((b((3.9) <= (f.dVar48))) != 0) { return 387 } else { return 386 }
        case 389: return 51
        case 390: if ((b(((b(((b(((b(((b(((b((DAT_0012f098) < (f.dVar53))) != 0) && ((b((f.dVar46) < (3.9))) != 0))) != 0) && ((b((DAT_0012f098) < (f.dVar38))) != 0))) != 0) && ((b((3.9) < (f.dVar48))) != 0))) != 0) || ((b(((b(((b((3.9) < (f.dVar53))) != 0) && ((b((f.dVar46) < (DAT_0012f050))) != 0))) != 0) && ((b(((b((3.9) < (f.dVar38))) != 0) && ((b((3.9) < (f.dVar48))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b((3.0) < (f.param_16))) != 0) && ((b((1.5) < (f.fVar22))) != 0))) != 0) && ((b((f.param_20) < (42.0))) != 0))) != 0))) != 0) { return 389 } else { return 388 }
        case 391: if ((b(((b(((b((f.param_4) <= (3.5))) != 0) || ((b((f.param_5) <= (3.5))) != 0))) != 0) || ((b(((b((3.0) <= (f.param_3))) != 0) || ((b((((abs(f.fVar13)) - (f.fVar23))) <= (0.5))) != 0))) != 0))) != 0) { return 390 } else { return 49 }
        case 392: if ((b((f.fVar13) < (-(0.5)))) != 0) { return 391 } else { return 361 }
        case 393: return 51
        case 394: return 52
        case 395: if ((b(((b(((b((2.0) < (f.fVar22))) != 0) && ((b((f.dVar48) < (2.8))) != 0))) != 0) && ((b((42.0) < (f.param_20))) != 0))) != 0) { return 394 } else { return 393 }
        case 396: f.result = f32(f.fVar54); return C_DONE
        case 397: if ((b(((b(((b((f.param_16) < (3.5))) != 0) && ((b(((b(((b((f.param_3) < (2.5))) != 0) && ((b((f.param_4) < (2.5))) != 0))) != 0) && ((b((f.param_19) < (12.0))) != 0))) != 0))) != 0) && ((b(((b((54.0) < (f.param_20))) != 0) || ((b((((f.dVar31) + (f.dVar35))) < (3.0))) != 0))) != 0))) != 0) { return 396 } else { return 395 }
        case 398: return 53
        case 399: if ((b(((b(((b((f.param_20) <= (42.0))) != 0) || ((b((DAT_0012f030) <= (f.dVar48))) != 0))) != 0) || ((b((f.param_19) <= (11.0))) != 0))) != 0) { return 398 } else { return 393 }
        case 400: if ((b(((b((f.dVar46) <= (2.4))) != 0) || ((b((f.param_21) <= (11.0))) != 0))) != 0) { return 397 } else { return 399 }
        case 401: f.result = f32(f.fVar54); return C_DONE
        case 402: if ((b((f.dVar57) <= (DAT_0012f058))) != 0) { return 401 } else { return 400 }
        case 403: f.result = f32(f.fVar54); return C_DONE
        case 404: if ((b((48.0) < (f.param_20))) != 0) { return 403 } else { return 402 }
        case 405: if ((b(((b((60.0) < (f.param_20))) != 0) || ((b((f.dVar57) <= (DAT_0012ee78))) != 0))) != 0) { return 404 } else { return 400 }
        case 406: if ((b((f.param_20) <= (60.0))) != 0) { return 405 } else { return 393 }
        case 407: if ((b(((b(((b(((b((DAT_0012f058) < (f.dVar45))) != 0) || ((b((DAT_0012f058) < (f.dVar50))) != 0))) != 0) || ((b((DAT_0012f058) < (f.dVar11))) != 0))) != 0) && ((b(((b(((b((f.dVar46) < (DAT_0012f070))) != 0) || ((b((f.dVar53) < (DAT_0012f070))) != 0))) != 0) || ((b(((b((f.dVar38) < (DAT_0012f070))) != 0) && ((b((2.4) < (f.dVar48))) != 0))) != 0))) != 0))) != 0) { return 406 } else { return 392 }
        case 408: return 53
        case 409: f.result = f32(((f.fVar54) * (0.0))); return C_DONE
        case 410: if ((b(((b((1.2) < (f.dVar50))) != 0) && ((b((7.0) < (f.param_22))) != 0))) != 0) { return 48 } else { return 408 }
        case 411: return 51
        case 412: if ((b(((b((f.dVar48) <= (4.3))) != 0) || ((b((f.param_19) <= (8.0))) != 0))) != 0) { return 411 } else { return 410 }
        case 413: if ((b(((b(((b(((b((5.0) < (f.param_29))) != 0) && ((b(((b(((b((0.6) < (f.dVar45))) != 0) || ((b((0.6) < (f.dVar50))) != 0))) != 0) || ((b((0.6) < (f.dVar11))) != 0))) != 0))) != 0) && ((b(((b(((b((f.dVar46) < (3.9))) != 0) || ((b((f.dVar53) < (3.9))) != 0))) != 0) || ((b((f.dVar38) < (3.9))) != 0))) != 0))) != 0) && ((b(((b(((b((4.1) < (f.dVar48))) != 0) || ((b(((b((DAT_0012f050) < (f.dVar48))) != 0) && ((b((8.0) < (f.param_23))) != 0))) != 0))) != 0) && ((b((60.0) < (f.param_20))) != 0))) != 0))) != 0) { return 412 } else { return 407 }
        case 414: return 47
        case 415: if ((b(((b(((b(((b((f.dVar53) < (2.8))) != 0) && ((b((15.0) < (f.param_21))) != 0))) != 0) && ((b((DAT_0012ee90) < (f.dVar44))) != 0))) != 0) && ((b((8.0) < (f.param_22))) != 0))) != 0) { return 414 } else { return 413 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep13(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 416: return 52
        case 417: return 53
        case 418: return 51
        case 419: if ((b(((b(((b(((b((f.dVar48) < (4.3))) != 0) && ((b((f.dVar46) < (2.8))) != 0))) != 0) && ((b((f.param_19) < (11.0))) != 0))) != 0) || ((b(((b((f.fVar30) < (3.8))) != 0) && ((b((f.fVar58) < (3.8))) != 0))) != 0))) != 0) { return 418 } else { return 417 }
        case 420: if ((b((3.5) < (f.param_16))) != 0) { return 419 } else { return 416 }
        case 421: if ((b((f.dVar53) < (2.8))) != 0) { return 47 } else { return 413 }
        case 422: if ((b((f.dVar48) <= (3.3))) != 0) { return 415 } else { return 421 }
        case 423: if ((b((48.0) < (f.param_20))) != 0) { return 422 } else { return 413 }
        case 424: return 51
        case 425: if ((b(((b((8.5) < (f.param_21))) != 0) && ((b(((b((f.dVar53) < (DAT_0012f030))) != 0) && ((b(((b((7.0) < (f.param_22))) != 0) || ((b((7.0) < (f.param_23))) != 0))) != 0))) != 0))) != 0) { return 424 } else { return 423 }
        case 426: return 51
        case 427: return 53
        case 428: if ((b(((b((3.0) <= (f.param_3))) != 0) || ((b((3.0) <= (f.param_5))) != 0))) != 0) { return 427 } else { return 426 }
        case 429: if ((b(((b((8.5) < (f.param_21))) != 0) && ((b(((b(((b(((b((6.0) < (f.param_22))) != 0) && ((b((f.dVar53) < (3.3))) != 0))) != 0) && ((b((6.0) < (f.param_23))) != 0))) != 0) && ((b(((b((2.0) < (f32((f.fVar26) / (f.fVar22))))) != 0) || ((b((DAT_0012ef60) < (f.dVar44))) != 0))) != 0))) != 0))) != 0) { return 428 } else { return 425 }
        case 430: if ((b(((b((3.0) < (f.param_16))) != 0) && ((b((72.0) < (f.param_20))) != 0))) != 0) { return 429 } else { return 423 }
        case 431: if ((b(((b(((b(((b((f.dVar48) <= (DAT_0012f048))) != 0) || ((b((f.param_20) <= (60.0))) != 0))) != 0) || ((b(((b(((b((3.5) <= (f.param_3))) != 0) && ((b((3.5) <= (f.param_4))) != 0))) != 0) && ((b((3.5) <= (f.param_5))) != 0))) != 0))) != 0) || ((b(((b(((b((0.25) <= (f.fVar18))) != 0) || ((b((10.0) <= (f.param_19))) != 0))) != 0) || ((b(((b((f.dVar59) <= (6.8))) != 0) || ((b((f.dVar42) <= (6.8))) != 0))) != 0))) != 0))) != 0) { return 430 } else { return 300 }
        case 432: if ((b(((b((f.dVar48) <= (3.9))) != 0) || ((b(((b(((b((f.param_20) <= (60.0))) != 0) || ((b(((b(((b((DAT_0012f030) <= (f.dVar46))) != 0) && ((b((DAT_0012f030) <= (f.dVar53))) != 0))) != 0) && ((b((DAT_0012f030) <= (f.dVar38))) != 0))) != 0))) != 0) || ((b((0.25) <= (f.fVar18))) != 0))) != 0))) != 0) { return 431 } else { return 300 }
        case 433: return 52
        case 434: return 51
        case 435: if ((b(((b((DAT_0012f070) <= (f.dVar46))) != 0) || ((b((3.5) <= (f.fVar58))) != 0))) != 0) { return 434 } else { return 433 }
        case 436: f.result = f32(f.fVar54); return C_DONE
        case 437: if ((b((f.fVar18) <= (0.35))) != 0) { return 436 } else { return 435 }
        case 438: if ((b(((b((f.dVar48) < (DAT_0012f030))) != 0) && ((b(((b(((b(((b((f.dVar38) < (DAT_0012f030))) != 0) && ((b((f.dVar46) < (DAT_0012f030))) != 0))) != 0) && ((b((f.dVar53) < (DAT_0012f030))) != 0))) != 0) && ((b(((b((f.param_19) < (11.0))) != 0) && ((b(((b((54.0) < (f.param_20))) != 0) || ((b((((f.dVar31) + (f.dVar35))) < (3.9))) != 0))) != 0))) != 0))) != 0))) != 0) { return 437 } else { return 432 }
        case 439: f.dVar31 = ((f.dVar57) * (0.5)); return 438
        case 440: return 45
        case 441: f.result = f32(((f.fVar54) * (0.5))); return C_DONE
        case 442: f.result = f32(f.fVar54); return C_DONE
        case 443: if ((f.bVar2) != 0) { return 442 } else { return 441 }
        case 444: f.bVar2 = b((b((f.fVar58) < (3.5))) != 0); return 443
        case 445: if ((b(((b((f.fVar30) < (3.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar58)).isNaN)) != 0)) })()) != 0))) != 0) { return 444 } else { return 443 }
        case 446: f.bVar2 = b((0) != 0); return 445
        case 447: f.result = f32(f.fVar54); return C_DONE
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep14(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 448: if ((b(((b((f.fVar22) <= (2.0))) != 0) && ((b((f.param_23) <= (9.0))) != 0))) != 0) { return 447 } else { return 446 }
        case 449: f.result = f32(f.fVar54); return C_DONE
        case 450: if ((b((DAT_0012f030) <= (f.dVar48))) != 0) { return 449 } else { return 448 }
        case 451: if ((b((f.fVar58) < (3.9))) != 0) { return 450 } else { return 440 }
        case 452: f.result = f32(f.fVar54); return C_DONE
        case 453: if ((b(((b(((b((f.param_23) < (8.5))) != 0) && ((b(((b((f.param_19) < (8.0))) != 0) || ((b((f.param_30) < (54.0))) != 0))) != 0))) != 0) && ((b(((b((72.0) < (f.param_20))) != 0) || ((b((f.fVar58) < (4.5))) != 0))) != 0))) != 0) { return 452 } else { return 451 }
        case 454: if ((b(((b((f.dVar46) < (DAT_0012f070))) != 0) && ((b(((b((f.dVar53) < (DAT_0012f070))) != 0) && ((b((f.dVar38) < (DAT_0012f070))) != 0))) != 0))) != 0) { return 453 } else { return 439 }
        case 455: return 53
        case 456: return 45
        case 457: return 52
        case 458: if ((b(((b((12.0) < (f.param_19))) != 0) && ((b((f.param_23) < (8.0))) != 0))) != 0) { return 457 } else { return 456 }
        case 459: if ((b(((b(((b((f.dVar53) < (DAT_0012ee90))) != 0) || ((b((f.dVar46) < (DAT_0012ee90))) != 0))) != 0) || ((b(((b((f.dVar38) < (DAT_0012ee90))) != 0) || ((b((f.dVar48) < (2.8))) != 0))) != 0))) != 0) { return 458 } else { return 455 }
        case 460: if ((b(((b(((b((f.param_20) < (42.0))) != 0) && ((b((2.0) < (f.fVar22))) != 0))) != 0) && ((b(((b((0.5) < (f.fVar54))) != 0) && ((b(((b((3.0) < (f.param_16))) != 0) || ((b(((b((2.4) < (f.dVar48))) != 0) && ((b((3.0) < (f.fVar22))) != 0))) != 0))) != 0))) != 0))) != 0) { return 459 } else { return 454 }
        case 461: f.fVar49 = f32(f.fVar43); return 460
        case 462: return 46
        case 463: if ((b(((b(((b(((b(((b((7.0) < (f.param_22))) != 0) && ((b((f.param_16) < (3.5))) != 0))) != 0) && ((b(((b((f.param_19) < (12.0))) != 0) && ((b(((b((3.0) < (f.param_16))) != 0) && ((b((1.0) < (f.fVar22))) != 0))) != 0))) != 0))) != 0) && ((b((abs(f32((f.param_23) - (f.param_22)))) < (0.3))) != 0))) != 0) || ((b(((b(((b((5.0) < (f.fVar58))) != 0) && ((b((f.dVar46) < (4.1))) != 0))) != 0) && ((b((DAT_0012f058) < (f.dVar57))) != 0))) != 0))) != 0) { return 462 } else { return 461 }
        case 464: return 52
        case 465: f.result = f32(f.fVar54); return C_DONE
        case 466: if ((b(((b((f.fVar58) < (3.5))) != 0) && ((b(((b(((b((f.dVar53) < (DAT_0012f070))) != 0) && ((b((f.dVar46) < (DAT_0012f070))) != 0))) != 0) && ((b((f.fVar30) < (3.9))) != 0))) != 0))) != 0) { return 465 } else { return 464 }
        case 467: if ((b(((b((f.param_16) < (3.5))) != 0) && ((b((((f.dVar32) + (f.dVar46))) < (3.5))) != 0))) != 0) { return 466 } else { return 463 }
        case 468: f.dVar32 = ((f.dVar57) * (0.75)); return 467
        case 469: f.result = f32(((f.fVar54) * (0.75))); return C_DONE
        case 470: f.result = f32(f.fVar54); return C_DONE
        case 471: if ((f.bVar2) != 0) { return 470 } else { return 469 }
        case 472: f.bVar2 = b((b((f.dVar53) < (DAT_0012f070))) != 0); return 471
        case 473: if ((b(((f.bVar4) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar53)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012f070)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 472 } else { return 471 }
        case 474: f.bVar2 = b((0) != 0); return 473
        case 475: f.bVar4 = b((b((f.dVar46) < (DAT_0012f070))) != 0); return 474
        case 476: if ((b(((f.bVar2) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar4 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar46)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012f070)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 475 } else { return 474 }
        case 477: f.bVar4 = b((0) != 0); return 476
        case 478: f.bVar2 = b((b((f.fVar58) < (3.5))) != 0); return 477
        case 479: if ((b(((b((f.fVar30) < (3.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar58)).isNaN)) != 0)) })()) != 0))) != 0) { return 478 } else { return 477 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep15(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 480: f.bVar2 = b((0) != 0); return 479
        case 481: f.result = f32(f.fVar54); return C_DONE
        case 482: if ((b((f.dVar48) < (2.8))) != 0) { return 481 } else { return 480 }
        case 483: if ((b(((b(((b((f.fVar58) < (3.9))) != 0) && ((b((f.fVar30) < (3.9))) != 0))) != 0) && ((b((f.fVar24) < (3.9))) != 0))) != 0) { return 482 } else { return 468 }
        case 484: return 56
        case 485: f.result = f32(f.fVar54); return C_DONE
        case 486: f.result = f32(f32(f.dVar57)); return C_DONE
        case 487: if ((f.bVar2) != 0) { return 486 } else { return 485 }
        case 488: f.bVar2 = b((b((f.dVar46) < (3.0))) != 0); return 487
        case 489: if ((b(((b((DAT_0012f030) <= (((f.dVar57) + (f.dVar53))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar46)).isNaN)) != 0)) })()) != 0))) != 0) { return 488 } else { return 487 }
        case 490: f.bVar2 = b((1) != 0); return 489
        case 491: f.result = f32(f.fVar54); return C_DONE
        case 492: if ((b((f.dVar46) <= (DAT_0012f030))) != 0) { return 491 } else { return 490 }
        case 493: f.dVar46 = ((f.dVar57) + (f.dVar46)); return 492
        case 494: f.dVar57 = ((f.dVar57) * (0.25)); return 493
        case 495: if ((b(((b((((f.dVar31) + (f.dVar46))) <= (DAT_0012f030))) != 0) || ((b(((b((3.0) <= (((f.dVar31) + (f.dVar46))))) != 0) && ((b((DAT_0012f030) <= (((f.dVar31) + (f.dVar53))))) != 0))) != 0))) != 0) { return 494 } else { return 484 }
        case 496: f.dVar31 = ((f.dVar57) * (0.5)); return 495
        case 497: if ((b(((b((((f.dVar31) + (f.dVar46))) <= (DAT_0012f030))) != 0) || ((b(((b((3.0) <= (((f.dVar31) + (f.dVar46))))) != 0) && ((b((DAT_0012f030) <= (((f.dVar31) + (f.dVar53))))) != 0))) != 0))) != 0) { return 496 } else { return 484 }
        case 498: f.dVar31 = ((f.dVar57) * (0.75)); return 497
        case 499: f.result = f32(f.fVar54); return C_DONE
        case 500: if ((b((f.fVar30) < (DAT_0012f030))) != 0) { return 499 } else { return 498 }
        case 501: f.result = f32(f.fVar54); return C_DONE
        case 502: if ((b((f.fVar58) < (3.0))) != 0) { return 501 } else { return 500 }
        case 503: if ((b((DAT_0012f030) < (f.fVar58))) != 0) { return 502 } else { return 498 }
        case 504: if ((b(((b(((b(((b((f.dVar38) < (DAT_0012ee90))) != 0) && ((b((f.dVar46) < (DAT_0012ee90))) != 0))) != 0) && ((b((7.5) < (f.param_22))) != 0))) != 0) && ((b(((b(((b((7.5) < (f.param_23))) != 0) && ((b((f.dVar53) < (DAT_0012ee90))) != 0))) != 0) && ((b((2.0) < (f.fVar54))) != 0))) != 0))) != 0) { return 503 } else { return 483 }
        case 505: return 45
        case 506: return 46
        case 507: if ((b((f.fVar58) < (4.5))) != 0) { return 506 } else { return 505 }
        case 508: if ((b(((b(((b(((b(((b((f.dVar46) < (3.9))) != 0) && ((b((f.dVar38) < (2.8))) != 0))) != 0) && ((b(((b((DAT_0012f058) < (f.fVar10))) != 0) && ((b((f.param_16) < (3.5))) != 0))) != 0))) != 0) && ((b((7.0) < (f.param_23))) != 0))) != 0) && ((b((3.8) < (f.fVar58))) != 0))) != 0) { return 507 } else { return 504 }
        case 509: return 45
        case 510: return 46
        case 511: if ((b(((b((f.fVar58) < (4.5))) != 0) && ((b((3.3) <= (f.dVar46))) != 0))) != 0) { return 510 } else { return 509 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep16(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 512: if ((b(((b(((b(((b(((b((f.dVar46) < (3.9))) != 0) && ((b((f.dVar53) < (2.8))) != 0))) != 0) && ((b((DAT_0012f058) < (f.fVar13))) != 0))) != 0) && ((b((f.param_16) < (3.5))) != 0))) != 0) && ((b(((b((7.0) < (f.param_23))) != 0) && ((b((3.8) < (f.fVar58))) != 0))) != 0))) != 0) { return 511 } else { return 508 }
        case 513: f.result = f32(f.fVar54); return C_DONE
        case 514: if ((b((1) < (f.bVar9))) != 0) { return 513 } else { return 512 }
        case 515: f.result = f32(f.fVar54); return C_DONE
        case 516: if ((b((((((f.dVar57) + (0.3))) - (f.param_15))) <= (0.5))) != 0) { return 515 } else { return 514 }
        case 517: f.result = f32(f.fVar54); return C_DONE
        case 518: if ((b((f.param_14) < (0x241))) != 0) { return 517 } else { return 516 }
        case 519: return 46
        case 520: f.result = f32(f.fVar54); return C_DONE
        case 521: if ((b(((b((f.param_17) < (2.5))) != 0) && ((b((f.fVar58) < (3.9))) != 0))) != 0) { return 520 } else { return 519 }
        case 522: if ((b(((b(((b(((b(((b((f.dVar46) < (DAT_0012ee90))) != 0) && ((b((f.dVar48) < (DAT_0012f070))) != 0))) != 0) && ((b((6.5) < (f.param_22))) != 0))) != 0) && ((b(((b((60.0) <= (f.param_20))) != 0) && ((b((6.5) < (f.param_23))) != 0))) != 0))) != 0) && ((b((DAT_0012ee78) < (f.dVar57))) != 0))) != 0) { return 521 } else { return 518 }
        case 523: if ((b(((b(((b(((b(((b((f.param_20) < (48.0))) != 0) || ((b(((b(((b((DAT_0012f070) <= (f.dVar53))) != 0) && ((b((DAT_0012f070) <= (f.dVar46))) != 0))) != 0) && ((b((f.param_16) <= (3.0))) != 0))) != 0))) != 0) || ((b(((b(((b((3.9) <= (f.dVar46))) != 0) && ((b((3.9) <= (f.dVar53))) != 0))) != 0) && ((b((3.9) <= (f.dVar38))) != 0))) != 0))) != 0) || ((b(((b((f.param_21) <= (8.5))) != 0) || ((b(((b((f.dVar42) <= (5.8))) != 0) && ((b((f.dVar59) <= (5.8))) != 0))) != 0))) != 0))) != 0) || ((b(((b((f.fVar23) <= (DAT_0012ef38))) != 0) && ((b((f.fVar12) <= (DAT_0012ef38))) != 0))) != 0))) != 0) { return 522 } else { return 297 }
        case 524: return 44
        case 525: if ((b(((b(((b(((b((f.param_20) < (45.0))) != 0) && ((b((f.param_16) < (2.5))) != 0))) != 0) && ((b(((b((2.0) < (f.param_16))) != 0) && ((b(((b((0.5) < (f.fVar22))) != 0) && ((b((1.0) < (f.fVar54))) != 0))) != 0))) != 0))) != 0) && ((b(((b((9.0) < (f.param_22))) != 0) || ((b((9.0) < (f.param_23))) != 0))) != 0))) != 0) { return 524 } else { return 523 }
        case 526: return 48
        case 527: return 46
        case 528: if ((b((1.5) <= (f.param_3))) != 0) { return 527 } else { return 526 }
        case 529: if ((b(((b(((b(((b((f.param_20) < (42.0))) != 0) && ((b(((b((0.85) < (f.dVar44))) != 0) && ((b((10.0) < (f.param_23))) != 0))) != 0))) != 0) && ((b((f.param_16) < (3.0))) != 0))) != 0) && ((b(((b(((b((10.0) < (f.param_22))) != 0) && ((b((2.0) < (f.param_16))) != 0))) != 0) && ((b((0.5) < (f.fVar54))) != 0))) != 0))) != 0) { return 528 } else { return 525 }
        case 530: f.result = f32(((f.fVar54) * (0.5))); return C_DONE
        case 531: f.result = f32(f32((f.fVar54) * (f.fVar49))); return C_DONE
        case 532: if ((b((1.5) <= (f.param_3))) != 0) { return 45 } else { return 46 }
        case 533: if ((b(((b(((b(((b(((b((DAT_0012f038) < (f.dVar48))) != 0) && ((b((2.5) < (f.fVar22))) != 0))) != 0) && ((b((f.param_20) < (42.0))) != 0))) != 0) && ((b(((b((0.3) < (f.dVar57))) != 0) && ((b(((b((9.0) < (f.param_22))) != 0) || ((b((9.0) < (f.param_23))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b((f.param_20) < (39.0))) != 0) && ((b(((b(((b((DAT_0012ee78) < (f.dVar44))) != 0) && ((b((0.3) < (f.dVar57))) != 0))) != 0) && ((b((f.dVar48) < (DAT_0012f050))) != 0))) != 0))) != 0) && ((b(((b((DAT_0012f038) < (f.dVar48))) != 0) && ((b((7.0) < (f.param_22))) != 0))) != 0))) != 0))) != 0) { return 44 } else { return 529 }
        case 534: return 46
        case 535: if ((b(((b(((b(((b(((b((f.param_20) < (48.0))) != 0) && ((b((f.param_16) < (4.5))) != 0))) != 0) && ((b((7.0) < (f.param_23))) != 0))) != 0) && ((b(((b((f.param_30) < (60.0))) != 0) && ((b((f.param_29) < (4.6))) != 0))) != 0))) != 0) && ((b(((b((3.0) < (f.param_16))) != 0) && ((b((DAT_0012f058) < (f.dVar57))) != 0))) != 0))) != 0) { return 534 } else { return 533 }
        case 536: return 38
        case 537: f.dVar46 = ((f.dVar48) + (f.dVar53)); return 536
        case 538: f.dVar38 = 3.9; return 537
        case 539: return 46
        case 540: if ((b(((b((3.9) <= (((f.dVar48) + (f.dVar38))))) != 0) || ((b((3.9) <= (((f.dVar48) + (f.dVar46))))) != 0))) != 0) { return 539 } else { return 538 }
        case 541: f.dVar48 = ((f.dVar57) * (0.75)); return 540
        case 542: return 45
        case 543: if ((b(((b((f.dVar48) < (DAT_0012f030))) != 0) && ((b(((b((2.4) < (f.dVar46))) != 0) && ((b((1.2) < (f.dVar44))) != 0))) != 0))) != 0) { return 542 } else { return 541 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep17(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 544: return 56
        case 545: return 55
        case 546: if ((b(((b(((b((3.0) <= (((f.dVar31) + (f.dVar46))))) != 0) || ((b((3.9) <= (f.dVar53))) != 0))) != 0) && ((b(((b((3.9) <= (((f.dVar48) + (f.dVar38))))) != 0) || ((b(((b((3.5) <= (((f.dVar48) + (f.dVar46))))) != 0) || ((b((3.9) <= (f.dVar53))) != 0))) != 0))) != 0))) != 0) { return 545 } else { return 544 }
        case 547: f.dVar31 = ((f.dVar57) * (0.75)); return 546
        case 548: f.result = f32(f.fVar54); return C_DONE
        case 549: if ((b(((b(((b((((f.dVar48) + (f.dVar38))) < (DAT_0012f030))) != 0) && ((b((((f.dVar48) + (f.dVar46))) < (3.0))) != 0))) != 0) && ((b((f.dVar53) < (DAT_0012f030))) != 0))) != 0) { return 548 } else { return 547 }
        case 550: f.dVar53 = ((f.dVar48) + (f.dVar53)); return 549
        case 551: f.dVar48 = ((f.dVar57) * (0.5)); return 550
        case 552: if ((b(((b(((b((f.param_3) < (2.5))) != 0) || ((b((f.param_4) < (2.5))) != 0))) != 0) || ((b((f.param_5) < (2.5))) != 0))) != 0) { return 551 } else { return 543 }
        case 553: if ((b(((b(((b((f.param_30) < (60.0))) != 0) && ((b(((b((f.param_19) < (10.0))) != 0) || ((b((f.param_30) < (54.0))) != 0))) != 0))) != 0) && ((b(((b((DAT_0012f068) < (f.dVar48))) != 0) && ((b((DAT_0012ef60) < (f.dVar57))) != 0))) != 0))) != 0) { return 552 } else { return 535 }
        case 554: if ((b(((b(((b((f.dVar48) < (3.9))) != 0) && ((b((f.param_20) < (60.0))) != 0))) != 0) && ((b((6.5) < (f.param_23))) != 0))) != 0) { return 553 } else { return 535 }
        case 555: return 42
        case 556: f.bVar3 = b((0) != 0); return 555
        case 557: f.bVar6 = b((b((f.dVar44) == (DAT_0012ee80))) != 0); return 556
        case 558: f.bVar2 = b((b((f.dVar44) < (DAT_0012ee80))) != 0); return 557
        case 559: if ((b(((b(!((b(((f.dVar44)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ee80)).isNaN)) != 0))) != 0))) != 0) { return 558 } else { return 555 }
        case 560: f.bVar3 = b((1) != 0); return 559
        case 561: f.bVar6 = b((0) != 0); return 560
        case 562: f.bVar2 = b((0) != 0); return 561
        case 563: if ((b((f.param_20) < (42.0))) != 0) { return 562 } else { return 555 }
        case 564: f.bVar3 = b((0) != 0); return 563
        case 565: f.bVar6 = b((1) != 0); return 564
        case 566: f.bVar2 = b((0) != 0); return 565
        case 567: f.result = f32(f.fVar54); return C_DONE
        case 568: if ((b((f.fVar58) <= (3.5))) != 0) { return 567 } else { return 566 }
        case 569: f.result = f32(f.fVar54); return C_DONE
        case 570: if ((b(((b((f.param_22) <= (7.0))) != 0) && ((b((f.param_23) <= (7.0))) != 0))) != 0) { return 569 } else { return 568 }
        case 571: f.result = f32(f.fVar54); return C_DONE
        case 572: if ((b(((b((3.9) <= (f.dVar53))) != 0) && ((b(((b(((b((3.9) <= (f.dVar46))) != 0) && ((b((DAT_0012f030) <= (f.dVar48))) != 0))) != 0) && ((b((DAT_0012f048) <= (f.dVar48))) != 0))) != 0))) != 0) { return 571 } else { return 570 }
        case 573: return 46
        case 574: return 56
        case 575: if ((b(((b((48.0) < (f.param_20))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.75)); return ((f.dVar57) * (0.75)) })(); return b((((f.dVar31) + (f.dVar46))) < (3.9)) })()) != 0))) != 0) { return 574 } else { return 573 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep18(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 576: f.result = f32(f.fVar54); return C_DONE
        case 577: if ((b((f.fVar58) <= (3.5))) != 0) { return 576 } else { return 575 }
        case 578: f.result = f32(f.fVar54); return C_DONE
        case 579: if ((b(((b((f.param_22) <= (7.0))) != 0) && ((b((f.param_23) <= (7.0))) != 0))) != 0) { return 578 } else { return 577 }
        case 580: f.result = f32(f.fVar54); return C_DONE
        case 581: if ((b((f.dVar44) <= (DAT_0012ee80))) != 0) { return 580 } else { return 579 }
        case 582: f.result = f32(f.fVar54); return C_DONE
        case 583: if ((b(((b(((b((3.9) <= (f.dVar53))) != 0) && ((b(((b((3.9) <= (f.dVar46))) != 0) && ((b((DAT_0012f030) <= (f.dVar48))) != 0))) != 0))) != 0) && ((b((DAT_0012f048) <= (f.dVar48))) != 0))) != 0) { return 582 } else { return 581 }
        case 584: if ((b(((b((0x59f) < (f.param_14))) != 0) || ((b(((b(((b(((b(((b((3.9) <= (f.dVar53))) != 0) && ((b((3.9) <= (f.dVar46))) != 0))) != 0) && ((b((DAT_0012f030) <= (f.dVar48))) != 0))) != 0) && ((b((DAT_0012f048) <= (f.dVar48))) != 0))) != 0) || ((b(((b(((b((f.param_22) <= (7.0))) != 0) && ((b((f.param_23) <= (7.0))) != 0))) != 0) || ((b((f.fVar58) <= (3.0))) != 0))) != 0))) != 0))) != 0) { return 583 } else { return 573 }
        case 585: if ((b(((b(((b((f32((f.param_11) - (f.param_5))) <= (f.dVar38))) != 0) && ((b((f.fVar26) <= (f.dVar38))) != 0))) != 0) && ((b((f32((f.param_9) - (f.param_3))) <= (f.dVar38))) != 0))) != 0) { return 584 } else { return 572 }
        case 586: f.dVar38 = ((f.dVar44) + (0.75)); return 585
        case 587: if ((b(((b(((b(((b(((b(((b((f.param_16) < (3.5))) != 0) && ((b((f.param_20) < (60.0))) != 0))) != 0) && ((b((DAT_0012f058) < (f.dVar57))) != 0))) != 0) && ((b(((b((0x360) < (f.param_14))) != 0) && ((b((1.5) < (f.fVar22))) != 0))) != 0))) != 0) && ((b(((b((f.param_3) < (3.5))) != 0) || ((b((f.param_4) < (3.5))) != 0))) != 0))) != 0) && ((b((3.9) < (f.fVar58))) != 0))) != 0) { return 586 } else { return 554 }
        case 588: f.result = f32(f.fVar54); return C_DONE
        case 589: f.result = f32(f.fVar49); return C_DONE
        case 590: if ((b(((b(!((f.bVar6) != 0))) != 0) && ((b((f.bVar2) == (f.bVar3))) != 0))) != 0) { return 589 } else { return 588 }
        case 591: f.fVar49 = f32(((f.fVar54) * (0.5))); return 43
        case 592: f.bVar3 = b((0) != 0); return 42
        case 593: f.bVar6 = b((b((f.fVar22) == (0.5))) != 0); return 592
        case 594: f.bVar2 = b((b((f.fVar22) < (0.5))) != 0); return 593
        case 595: if ((b(!((b(((f.fVar22)).isNaN)) != 0))) != 0) { return 594 } else { return 42 }
        case 596: f.bVar3 = b((1) != 0); return 595
        case 597: f.bVar6 = b((0) != 0); return 596
        case 598: f.bVar2 = b((0) != 0); return 597
        case 599: if ((f.bVar4) != 0) { return 598 } else { return 42 }
        case 600: f.bVar3 = b((0) != 0); return 599
        case 601: f.bVar6 = b((1) != 0); return 600
        case 602: f.bVar2 = b((0) != 0); return 601
        case 603: f.bVar4 = b((b((f.dVar46) < (3.3))) != 0); return 602
        case 604: if ((b(((b(!((f.bVar2) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar4 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar46)).isNaN)) != 0)) })()) != 0))) != 0) { return 603 } else { return 602 }
        case 605: f.bVar4 = b((1) != 0); return 604
        case 606: f.bVar2 = b((b((f.dVar53) < (3.3))) != 0); return 605
        case 607: if ((b(((b((3.3) <= (f.dVar38))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar53)).isNaN)) != 0)) })()) != 0))) != 0) { return 606 } else { return 605 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep19(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 608: f.bVar2 = b((1) != 0); return 607
        case 609: f.result = f32(f.fVar54); return C_DONE
        case 610: if ((b(((b(((b((f.fVar12) <= (DAT_0012f058))) != 0) && ((b((abs(f32((f.param_5) - (f.param_3)))) <= (DAT_0012f058))) != 0))) != 0) && ((b((f.fVar25) <= (DAT_0012f058))) != 0))) != 0) { return 609 } else { return 608 }
        case 611: return 46
        case 612: if ((b(((b(((b((f.fVar17) < (0.0))) != 0) || ((b((f.fVar15) < (0.0))) != 0))) != 0) || ((b((f.fVar16) < (0.0))) != 0))) != 0) { return 611 } else { return 610 }
        case 613: f.result = f32(f.fVar54); return C_DONE
        case 614: if ((b(((b(((b((f.param_6) < (f.param_7))) != 0) && ((b((f.param_7) < (f.param_8))) != 0))) != 0) && ((b(((b((0.0) < (f.fVar19))) != 0) && ((b(((b((0.0) < (f.fVar20))) != 0) && ((b((0.0) < (f.fVar21))) != 0))) != 0))) != 0))) != 0) { return 613 } else { return 612 }
        case 615: f.result = f32(f.fVar54); return C_DONE
        case 616: if ((b(((b(((b((6.0) < (f.param_3))) != 0) && ((b((6.0) < (f.param_4))) != 0))) != 0) && ((b((6.0) < (f.param_5))) != 0))) != 0) { return 615 } else { return 614 }
        case 617: return 46
        case 618: if ((b(((b(((b((f.fVar17) <= (0.0))) != 0) || ((b((f.fVar15) <= (0.0))) != 0))) != 0) || ((b((f.fVar16) <= (0.0))) != 0))) != 0) { return 617 } else { return 616 }
        case 619: if ((b(((b(((b(((b((1.0) < (f.fVar54))) != 0) && ((b((f.dVar46) < (3.9))) != 0))) != 0) && ((b((f.param_20) < (48.0))) != 0))) != 0) && ((b(((b(((b((4.5) < (f.param_16))) != 0) && ((b(((b((DAT_0012f058) < (f.dVar45))) != 0) || ((b(((b((DAT_0012f058) < (f.dVar50))) != 0) || ((b((DAT_0012f058) < (f.dVar11))) != 0))) != 0))) != 0))) != 0) && ((b(((b((0x240) < (f.param_14))) != 0) && ((b((3.5) < (f.fVar36))) != 0))) != 0))) != 0))) != 0) { return 618 } else { return 587 }
        case 620: f.result = f32(((f.fVar54) * (0.75))); return C_DONE
        case 621: return 56
        case 622: if ((b((3.9) <= (((f.dVar31) + (f.dVar46))))) != 0) { return 621 } else { return 41 }
        case 623: return 45
        case 624: if ((b(((b((DAT_0012f070) <= (f.dVar48))) != 0) || ((b((f.param_20) <= (60.0))) != 0))) != 0) { return 623 } else { return 41 }
        case 625: if ((b(((b((f.fVar58) < (4.5))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (3.9))) != 0))) != 0) { return 622 } else { return 624 }
        case 626: f.dVar31 = ((f.dVar57) * (0.5)); return 625
        case 627: if ((b(((b(((b(((b((f.dVar46) < (3.9))) != 0) && ((b((f.dVar38) < (2.8))) != 0))) != 0) && ((b(((b(((b((0.7) < (f.fVar10))) != 0) && ((b((f.param_16) < (3.5))) != 0))) != 0) && ((b((6.5) < (f.param_23))) != 0))) != 0))) != 0) && ((b(((b((3.8) < (f.fVar58))) != 0) || ((b(((b((1.0) < (f.fVar22))) != 0) && ((b((3.5) < (f.fVar58))) != 0))) != 0))) != 0))) != 0) { return 626 } else { return 619 }
        case 628: return 45
        case 629: return 46
        case 630: if ((b(((b(((b((f.fVar58) < (4.5))) != 0) || ((b((((((f.dVar57) * (0.5))) + (f.dVar46))) < (3.9))) != 0))) != 0) && ((b(((b((3.3) <= (f.dVar46))) != 0) || ((b((((((f.dVar57) * (0.5))) + (f.dVar46))) <= (3.9))) != 0))) != 0))) != 0) { return 629 } else { return 628 }
        case 631: if ((b(((b(((b(((b(((b((f.dVar46) < (3.9))) != 0) && ((b((f.dVar53) < (2.8))) != 0))) != 0) && ((b(((b((DAT_0012f058) < (f.fVar13))) != 0) && ((b((f.param_16) < (3.5))) != 0))) != 0))) != 0) && ((b((7.0) < (f.param_23))) != 0))) != 0) && ((b(((b((3.8) < (f.fVar58))) != 0) || ((b(((b((1.5) < (f.fVar22))) != 0) && ((b((3.5) < (f.fVar58))) != 0))) != 0))) != 0))) != 0) { return 630 } else { return 627 }
        case 632: return 54
        case 633: return 56
        case 634: if ((b(((b(((b(((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (DAT_0012f030))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.5)); return ((f.dVar57) * (0.5)) })(); return b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030)) })()) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (DAT_0012f030))) != 0))) != 0) { return 633 } else { return 632 }
        case 635: f.dVar31 = ((f.dVar57) * (0.75)); return 634
        case 636: f.result = f32(f.fVar54); return C_DONE
        case 637: f.result = f32(((f.fVar54) * (0.5))); return C_DONE
        case 638: if ((f.bVar2) != 0) { return 637 } else { return 636 }
        case 639: f.bVar2 = b((b((f.dVar48) < (DAT_0012f070))) != 0); return 40
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep20(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 640: if ((b(((b(((b(!((f.bVar6) != 0))) != 0) && ((b((f.bVar4) == (f.bVar3))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar48)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012f070)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 639 } else { return 40 }
        case 641: f.bVar2 = b((0) != 0); return 640
        case 642: f.bVar3 = b((0) != 0); return 641
        case 643: f.bVar6 = b((b((f.dVar44) == (DAT_0012ef60))) != 0); return 642
        case 644: f.bVar4 = b((b((f.dVar44) < (DAT_0012ef60))) != 0); return 643
        case 645: if ((b(((b(!((b(((f.dVar44)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ef60)).isNaN)) != 0))) != 0))) != 0) { return 644 } else { return 641 }
        case 646: f.bVar3 = b((1) != 0); return 645
        case 647: f.bVar6 = b((0) != 0); return 646
        case 648: f.bVar4 = b((0) != 0); return 647
        case 649: if ((b((f.dVar47) < (0.3))) != 0) { return 648 } else { return 641 }
        case 650: f.bVar3 = b((0) != 0); return 649
        case 651: f.bVar6 = b((1) != 0); return 650
        case 652: f.bVar4 = b((0) != 0); return 651
        case 653: if ((b(((b((f.fVar58) < (3.5))) != 0) || ((b((f.fVar30) < (3.5))) != 0))) != 0) { return 39 } else { return 635 }
        case 654: return 58
        case 655: if ((b(((b((60.0) < (f.param_20))) != 0) && ((b((0.3) < (f.dVar47))) != 0))) != 0) { return 654 } else { return 653 }
        case 656: f.result = f32(f.fVar54); return C_DONE
        case 657: if ((b((f.dVar57) <= (0.7))) != 0) { return 656 } else { return 655 }
        case 658: f.result = f32(f.fVar54); return C_DONE
        case 659: if ((b((f.dVar44) <= (0.7))) != 0) { return 658 } else { return 657 }
        case 660: f.result = f32(f.fVar54); return C_DONE
        case 661: if ((b((3.9) <= (f.dVar48))) != 0) { return 660 } else { return 659 }
        case 662: if ((b(((b(((b(((b((3.5) < (f.param_3))) != 0) && ((b((f.param_19) < (9.0))) != 0))) != 0) && ((b((f.fVar51) < (0.5))) != 0))) != 0) && ((b(((b((3.5) < (f.param_4))) != 0) && ((b((3.5) < (f.param_5))) != 0))) != 0))) != 0) { return 661 } else { return 631 }
        case 663: return 55
        case 664: if ((b(((b((((f.dVar48) + (f.dVar46))) < (DAT_0012f030))) != 0) || ((b((((f.dVar48) + (f.dVar53))) < (DAT_0012f030))) != 0))) != 0) { return 663 } else { return 235 }
        case 665: f.dVar48 = ((f.dVar57) * (0.25)); return 664
        case 666: return 63
        case 667: if ((b(((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030))) != 0) || ((b(((b(((b((((f.dVar31) + (f.dVar53))) < (DAT_0012f030))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.5)); return ((f.dVar57) * (0.5)) })(); return b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030)) })()) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (DAT_0012f030))) != 0))) != 0))) != 0) { return 666 } else { return 54 }
        case 668: f.dVar31 = ((f.dVar57) * (0.75)); return 667
        case 669: return 39
        case 670: if ((b(((b((f.fVar58) < (3.5))) != 0) || ((b((f.fVar30) < (3.5))) != 0))) != 0) { return 669 } else { return 668 }
        case 671: return 57
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep21(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 672: f.bVar2 = b((b((f.dVar46) < (3.9))) != 0); return 671
        case 673: if ((b(((f.bVar4) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar46)).isNaN)) != 0)) })()) != 0))) != 0) { return 672 } else { return 671 }
        case 674: f.bVar2 = b((0) != 0); return 673
        case 675: f.bVar4 = b((b((f.dVar53) < (3.9))) != 0); return 674
        case 676: if ((b(((f.bVar2) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar4 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar53)).isNaN)) != 0)) })()) != 0))) != 0) { return 675 } else { return 674 }
        case 677: f.bVar4 = b((0) != 0); return 676
        case 678: f.bVar2 = b((b((f.dVar38) < (3.9))) != 0); return 677
        case 679: if ((b(((b((((((f.dVar57) * (0.75))) + (f.dVar46))) < (f.dVar31))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar38)).isNaN)) != 0)) })()) != 0))) != 0) { return 678 } else { return 677 }
        case 680: f.bVar2 = b((0) != 0); return 679
        case 681: f.result = f32(f.fVar54); return C_DONE
        case 682: if ((b((f32((f.fVar54) + (f.param_16))) <= (4.8))) != 0) { return 681 } else { return 680 }
        case 683: if ((b(((b((60.0) < (f.param_20))) != 0) && ((b((0.3) < (f.dVar47))) != 0))) != 0) { return 682 } else { return 670 }
        case 684: return 40
        case 685: f.bVar2 = b((b((f.fVar15) < (0.5))) != 0); return 684
        case 686: if ((b(((b((0.5) <= (f.fVar16))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar15)).isNaN)) != 0)) })()) != 0))) != 0) { return 685 } else { return 684 }
        case 687: f.bVar2 = b((1) != 0); return 686
        case 688: f.result = f32(f.fVar54); return C_DONE
        case 689: if ((b((f.dVar57) <= (0.7))) != 0) { return 688 } else { return 687 }
        case 690: f.result = f32(f.fVar54); return C_DONE
        case 691: if ((b((0.3) <= (f.dVar44))) != 0) { return 690 } else { return 689 }
        case 692: f.result = f32(f.fVar54); return C_DONE
        case 693: if ((b((f.dVar48) < (3.9))) != 0) { return 692 } else { return 691 }
        case 694: if ((b(((b(((b((3.9) <= (f.dVar48))) != 0) || ((b((f.dVar44) <= (0.7))) != 0))) != 0) || ((b((f.dVar57) <= (0.7))) != 0))) != 0) { return 693 } else { return 683 }
        case 695: if ((b(((b(((b(((b((f.fVar36) <= (f.param_31))) != 0) || ((b(((b((4.0) <= (f.fVar36))) != 0) && ((b((DAT_0012f058) <= (f32((f.fVar36) - (f.param_31))))) != 0))) != 0))) != 0) || ((b((9.0) <= (f.param_19))) != 0))) != 0) || ((b((f.dVar31) <= (3.3))) != 0))) != 0) { return 662 } else { return 694 }
        case 696: return 46
        case 697: return 56
        case 698: if ((b((f.dVar46) < (f.dVar38))) != 0) { return 697 } else { return 696 }
        case 699: f.dVar31 = ((f.dVar57) * (0.75)); return 698
        case 700: f.dVar46 = ((((f.dVar57) * (0.75))) + (f.dVar46)); return 38
        case 701: f.dVar38 = 3.3; return 700
        case 702: f.result = f32(f.fVar54); return C_DONE
        case 703: f.result = f32(((f.fVar54) * (0.75))); return C_DONE
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep22(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 704: if ((f.bVar3) != 0) { return 703 } else { return 702 }
        case 705: f.bVar3 = b((b((f.dVar48) < (DAT_0012f068))) != 0); return 704
        case 706: if ((b(((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar3 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar48)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012f068)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 705 } else { return 704 }
        case 707: f.bVar3 = b((0) != 0); return 706
        case 708: f.bVar6 = b((0) != 0); return 707
        case 709: f.bVar4 = b((b((f.dVar44) == (1.2))) != 0); return 708
        case 710: f.bVar2 = b((b((f.dVar44) < (1.2))) != 0); return 709
        case 711: if ((b(!((b(((f.dVar44)).isNaN)) != 0))) != 0) { return 710 } else { return 707 }
        case 712: f.bVar6 = b((1) != 0); return 711
        case 713: f.bVar4 = b((0) != 0); return 712
        case 714: f.bVar2 = b((0) != 0); return 713
        case 715: if ((b((DAT_0012f030) < (f.dVar31))) != 0) { return 714 } else { return 707 }
        case 716: f.bVar6 = b((0) != 0); return 715
        case 717: f.bVar4 = b((1) != 0); return 716
        case 718: f.bVar2 = b((0) != 0); return 717
        case 719: if ((b((f.dVar31) < (3.3))) != 0) { return 718 } else { return 701 }
        case 720: f.result = f32(f.fVar54); return C_DONE
        case 721: if ((b((f.dVar57) <= (DAT_0012f058))) != 0) { return 720 } else { return 719 }
        case 722: f.result = f32(f.fVar54); return C_DONE
        case 723: if ((b((f.param_23) <= (6.5))) != 0) { return 722 } else { return 721 }
        case 724: f.result = f32(f.fVar54); return C_DONE
        case 725: if ((b(((b((2.5) <= (f.param_16))) != 0) && ((b((f.dVar44) <= (DAT_0012f058))) != 0))) != 0) { return 724 } else { return 723 }
        case 726: f.result = f32(f.fVar54); return C_DONE
        case 727: if ((b((f.param_22) <= (6.5))) != 0) { return 726 } else { return 725 }
        case 728: return 56
        case 729: return 45
        case 730: if ((b(((b(((b(((b(((b((3.5) <= (((f.dVar31) + (f.dVar38))))) != 0) && ((b((3.5) <= (((f.dVar31) + (f.dVar53))))) != 0))) != 0) && ((b((DAT_0012f030) <= (((f.dVar31) + (f.dVar46))))) != 0))) != 0) || ((b((3.5) <= (((f.dVar31) + (f.dVar46))))) != 0))) != 0) && ((b(((b(((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.5)); return ((f.dVar57) * (0.5)) })(); return b(((b((3.5) <= (((f.dVar31) + (f.dVar38))))) != 0) && ((b((3.5) <= (((f.dVar31) + (f.dVar53))))) != 0)) })()) != 0) && ((b((DAT_0012f030) <= (((f.dVar31) + (f.dVar46))))) != 0))) != 0) || ((b((3.5) <= (((f.dVar31) + (f.dVar46))))) != 0))) != 0))) != 0) { return 729 } else { return 728 }
        case 731: f.dVar31 = ((f.dVar57) * (0.75)); return 730
        case 732: f.result = f32(f.fVar54); return C_DONE
        case 733: if ((b(((b((f.fVar58) < (3.5))) != 0) && ((b(((b((f.dVar31) < (DAT_0012f030))) != 0) || ((b(((b((f.fVar24) < (3.5))) != 0) || ((b((f.fVar30) < (3.5))) != 0))) != 0))) != 0))) != 0) { return 732 } else { return 731 }
        case 734: if ((b(((b((f.fVar58) >= (3.5))) != 0) || ((b(((b((3.0) <= (f.fVar58))) != 0) && ((b(((b((f.fVar24) >= (3.5))) != 0) && ((b((f.fVar30) >= (3.5))) != 0))) != 0))) != 0))) != 0) { return 733 } else { return 727 }
        case 735: f.dVar31 = f.fVar58; return 734
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep23(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 736: f.result = f32(f32(((f.dVar57) * (0.75)))); return C_DONE
        case 737: f.result = f32(f.fVar54); return C_DONE
        case 738: if ((f.bVar4) != 0) { return 737 } else { return 736 }
        case 739: f.bVar4 = b((b((f.dVar46) < (3.0))) != 0); return 738
        case 740: if ((b(((b(!((f.bVar2) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar4 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar46)).isNaN)) != 0)) })()) != 0))) != 0) { return 739 } else { return 738 }
        case 741: f.bVar4 = b((1) != 0); return 740
        case 742: f.bVar2 = b((b((f.param_19) < (10.0))) != 0); return 741
        case 743: if ((b(((b((f.dVar46) < (DAT_0012f030))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_19)).isNaN)) != 0)) })()) != 0))) != 0) { return 742 } else { return 741 }
        case 744: f.bVar2 = b((0) != 0); return 743
        case 745: f.result = f32(f.fVar54); return C_DONE
        case 746: if ((b((f.dVar46) <= (DAT_0012f068))) != 0) { return 745 } else { return 744 }
        case 747: f.dVar46 = ((((f.dVar57) * (0.75))) + (f.dVar46)); return 746
        case 748: f.result = f32(f.fVar54); return C_DONE
        case 749: if ((b((f.fVar18) <= (0.35))) != 0) { return 748 } else { return 747 }
        case 750: f.result = f32(f.fVar54); return C_DONE
        case 751: if ((b((DAT_0012f030) <= (f.param_17))) != 0) { return 750 } else { return 749 }
        case 752: f.result = f32(f32(((f.dVar57) * (0.25)))); return C_DONE
        case 753: if ((b(((b(((b((DAT_0012f038) < (f.param_17))) != 0) && ((b((DAT_0012f040) < (f.fVar18))) != 0))) != 0) && ((b((DAT_0012f038) < (((((f.dVar57) * (0.25))) + (f.dVar46))))) != 0))) != 0) { return 752 } else { return 751 }
        case 754: if ((b(((b(((b((f.dVar44) <= (DAT_0012ef60))) != 0) || ((b(((b((DAT_0012f070) <= (f.dVar48))) != 0) && ((b((f.dVar44) <= (DAT_0012ee90))) != 0))) != 0))) != 0) || ((b((0.35) <= (f.dVar47))) != 0))) != 0) { return 753 } else { return 735 }
        case 755: return 55
        case 756: f.result = f32(f32(f.dVar31)); return C_DONE
        case 757: return 55
        case 758: f.result = f32(f.fVar54); return C_DONE
        case 759: if ((b(((b((f.fVar30) <= (DAT_0012f030))) != 0) && ((b((f.fVar24) <= (DAT_0012f030))) != 0))) != 0) { return 758 } else { return 757 }
        case 760: if ((b(((b((DAT_0012f030) <= (((f.dVar31) + (f.dVar46))))) != 0) || ((b(((b(((b((3.5) <= (((f.dVar31) + (f.dVar38))))) != 0) && ((b((DAT_0012f030) <= (((f.dVar31) + (f.dVar53))))) != 0))) != 0) && ((b((3.0) <= (((f.dVar31) + (f.dVar46))))) != 0))) != 0))) != 0) { return 759 } else { return 756 }
        case 761: f.dVar31 = ((f.dVar57) * (0.25)); return 760
        case 762: if ((b(((b((DAT_0012f030) <= (((f.dVar31) + (f.dVar46))))) != 0) || ((b(((b(((b((3.5) <= (((f.dVar31) + (f.dVar38))))) != 0) && ((b((DAT_0012f030) <= (((f.dVar31) + (f.dVar53))))) != 0))) != 0) && ((b((3.0) <= (((f.dVar31) + (f.dVar46))))) != 0))) != 0))) != 0) { return 761 } else { return 756 }
        case 763: f.dVar31 = ((f.dVar57) * (0.5)); return 762
        case 764: if ((b(((b((DAT_0012f030) <= (((f.dVar48) + (f.dVar46))))) != 0) || ((b(((b(((b((3.5) <= (((f.dVar48) + (f.dVar38))))) != 0) && ((b((DAT_0012f030) <= (((f.dVar48) + (f.dVar53))))) != 0))) != 0) && ((b((3.0) <= (((f.dVar48) + (f.dVar46))))) != 0))) != 0))) != 0) { return 763 } else { return 755 }
        case 765: f.dVar48 = ((f.dVar57) * (0.75)); return 764
        case 766: if ((b((3.5) <= (f.fVar30))) != 0) { return 765 } else { return 754 }
        case 767: f.result = f32(f.fVar54); return C_DONE
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep24(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 768: if ((b(((b(((b((f.dVar44) < (1.2))) != 0) && ((b((f.fVar30) < (3.5))) != 0))) != 0) && ((b((f.fVar58) < (3.5))) != 0))) != 0) { return 767 } else { return 754 }
        case 769: if ((b((3.5) <= (f.fVar58))) != 0) { return 766 } else { return 768 }
        case 770: return 41
        case 771: f.result = f32(f.fVar54); return C_DONE
        case 772: if ((b((f32((f.fVar54) + (f.param_16))) <= (4.8))) != 0) { return 771 } else { return 770 }
        case 773: if ((b(((b((60.0) < (f.param_20))) != 0) && ((b((0.35) < (f.dVar47))) != 0))) != 0) { return 772 } else { return 769 }
        case 774: f.result = f32(f.fVar54); return C_DONE
        case 775: if ((b((f.fVar54) <= (0.5))) != 0) { return 774 } else { return 773 }
        case 776: f.result = f32(f.fVar54); return C_DONE
        case 777: if ((b((f.dVar44) <= (0.7))) != 0) { return 776 } else { return 775 }
        case 778: f.result = f32(f.fVar54); return C_DONE
        case 779: if ((b((3.9) <= (f.dVar48))) != 0) { return 778 } else { return 777 }
        case 780: if ((b(((b(((b((f.dVar33) <= (DAT_0012f030))) != 0) && ((b((f.param_31) < (f.fVar36))) != 0))) != 0) && ((b(((b((f.dVar31) < (2.8))) != 0) || ((b(((b((f.dVar31) < (DAT_0012f030))) != 0) && ((b(((b(((b((f.dVar53) < (DAT_0012f070))) != 0) || ((b((f.dVar46) < (DAT_0012f070))) != 0))) != 0) || ((b((f.dVar38) < (DAT_0012f070))) != 0))) != 0))) != 0))) != 0))) != 0) { return 779 } else { return 695 }
        case 781: if ((b(((b(((b((f.fVar36) <= (f.param_31))) != 0) || ((b((3.9) <= (f.dVar33))) != 0))) != 0) || ((b(((b((9.0) <= (f.param_19))) != 0) || ((b((2.8) <= (f.dVar31))) != 0))) != 0))) != 0) { return 780 } else { return 227 }
        case 782: return 37
        case 783: return 36
        case 784: f.bVar4 = b((b((f.dVar57) < (DAT_0012ee78))) != 0); return 783
        case 785: f.bVar6 = b((b((f.dVar57) == (DAT_0012ee78))) != 0); return 784
        case 786: f.bVar2 = b((b(((b(((f.dVar57)).isNaN)) != 0) || ((b(((DAT_0012ee78)).isNaN)) != 0))) != 0); return 785
        case 787: if ((b((3.9) <= (f.dVar35))) != 0) { return 786 } else { return 782 }
        case 788: return 30
        case 789: if ((b(((b((f.dVar48) < (3.5))) != 0) && ((b(((b(((b((((f.dVar32) + (f.dVar38))) < (3.5))) != 0) || ((b((((f.dVar32) + (f.dVar53))) < (3.5))) != 0))) != 0) || ((b((f.dVar48) < (3.3))) != 0))) != 0))) != 0) { return 788 } else { return 787 }
        case 790: f.dVar32 = ((f.dVar57) * (0.25)); return 789
        case 791: return 63
        case 792: if ((b(((b(((b((f.dVar42) < (3.5))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar48 = ((((f.dVar57) * (0.25))) + (f.dVar46)); return ((((f.dVar57) * (0.25))) + (f.dVar46)) })(); return b((f.dVar48) < (3.0)) })()) != 0))) != 0) && ((b(((b((((f.dVar31) + (f.dVar38))) < (3.5))) != 0) || ((b(((b(((b((((f.dVar31) + (f.dVar53))) < (3.5))) != 0) || ((b((f.dVar42) < (3.3))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar48 = ((((f.dVar57) * (0.25))) + (f.dVar46)); return ((((f.dVar57) * (0.25))) + (f.dVar46)) })(); return b((f.dVar48) < (3.0)) })()) != 0))) != 0))) != 0))) != 0) { return 791 } else { return 790 }
        case 793: f.dVar31 = ((f.dVar57) * (0.5)); return 792
        case 794: return 30
        case 795: if ((b(((b(((b((f.dVar48) < (3.5))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar42 = ((((f.dVar57) * (0.5))) + (f.dVar46)); return ((((f.dVar57) * (0.5))) + (f.dVar46)) })(); return b((f.dVar42) < (3.0)) })()) != 0))) != 0) && ((b(((b((((f.dVar32) + (f.dVar38))) < (3.5))) != 0) || ((b(((b(((b((((f.dVar32) + (f.dVar53))) < (3.5))) != 0) || ((b((f.dVar48) < (3.3))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar42 = ((((f.dVar57) * (0.5))) + (f.dVar46)); return ((((f.dVar57) * (0.5))) + (f.dVar46)) })(); return b((f.dVar42) < (3.0)) })()) != 0))) != 0))) != 0))) != 0) { return 794 } else { return 793 }
        case 796: f.dVar32 = ((f.dVar57) * (0.75)); return 795
        case 797: f.result = f32(f.fVar54); return C_DONE
        case 798: if ((b((f.dVar48) < (3.0))) != 0) { return 797 } else { return 796 }
        case 799: f.dVar48 = ((((f.dVar57) * (0.75))) + (f.dVar46)); return 798
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep25(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 800: f.result = f32(f.fVar54); return C_DONE
        case 801: if ((b((f.fVar58) < (3.3))) != 0) { return 800 } else { return 799 }
        case 802: f.result = f32(f.fVar54); return C_DONE
        case 803: if ((b((f.fVar30) < (3.5))) != 0) { return 802 } else { return 801 }
        case 804: f.result = f32(f.fVar54); return C_DONE
        case 805: if ((b((f.fVar24) < (3.5))) != 0) { return 804 } else { return 803 }
        case 806: if ((b(((b((f.fVar58) < (3.5))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar48 = ((((f.dVar57) * (0.75))) + (f.dVar46)); return ((((f.dVar57) * (0.75))) + (f.dVar46)) })(); return b((f.dVar48) < (3.0)) })()) != 0))) != 0) { return 805 } else { return 796 }
        case 807: f.result = f32(f32(((f.dVar57) * (0.75)))); return C_DONE
        case 808: f.result = f32(f.fVar54); return C_DONE
        case 809: if ((f.bVar2) != 0) { return 808 } else { return 807 }
        case 810: f.bVar2 = b((b((f.dVar48) < (3.9))) != 0); return 57
        case 811: if ((b(((b((((f.dVar31) + (f.dVar46))) < (f.dVar48))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar48)).isNaN)) != 0)) })()) != 0))) != 0) { return 810 } else { return 57 }
        case 812: f.bVar2 = b((0) != 0); return 811
        case 813: if ((b(((b(((b(((b(((b((f.dVar38) < (3.9))) != 0) && ((b((f.dVar46) < (3.9))) != 0))) != 0) && ((b((f.dVar53) < (3.9))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.75)); return ((f.dVar57) * (0.75)) })(); return b(((b((((f.dVar31) + (f.dVar38))) < (4.0))) != 0) && ((b((((f.dVar31) + (f.dVar46))) < (3.5))) != 0)) })()) != 0))) != 0) && ((b((((f.dVar31) + (f.dVar53))) < (3.9))) != 0))) != 0) { return 812 } else { return 806 }
        case 814: f.result = f32(((f.fVar54) * (0.75))); return C_DONE
        case 815: f.result = f32(f.fVar54); return C_DONE
        case 816: if ((f.bVar4) != 0) { return 815 } else { return 814 }
        case 817: f.bVar4 = b((b((f.fVar58) < (3.0))) != 0); return 816
        case 818: if ((b(((b(!((f.bVar2) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar4 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar58)).isNaN)) != 0)) })()) != 0))) != 0) { return 817 } else { return 816 }
        case 819: f.bVar4 = b((1) != 0); return 818
        case 820: f.bVar2 = b((b((f.dVar44) < (0.6))) != 0); return 819
        case 821: if ((b(((b((60.0) < (f.param_20))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar44)).isNaN)) != 0)) })()) != 0))) != 0) { return 820 } else { return 819 }
        case 822: f.bVar2 = b((0) != 0); return 821
        case 823: if ((b(((b(((b((f.dVar53) < (3.9))) != 0) && ((b(((b(((b((f.dVar38) < (3.9))) != 0) && ((b((f.param_5) < (f.param_31))) != 0))) != 0) && ((b((f.param_4) < (f.param_31))) != 0))) != 0))) != 0) && ((b(((b((f.param_3) < (f.param_31))) != 0) && ((b((f.dVar47) < (DAT_0012ef38))) != 0))) != 0))) != 0) { return 822 } else { return 813 }
        case 824: if ((b(((b((f.dVar47) <= (0.35))) != 0) || ((b((4.0) <= (f.fVar36))) != 0))) != 0) { return 823 } else { return 58 }
        case 825: if ((b(((b(((b(((b((f.param_20) <= (48.0))) != 0) || ((b((f.dVar48) <= (2.8))) != 0))) != 0) || ((b(((b((f.dVar57) <= (0.6))) != 0) || ((b(((b(((b((f.fVar28) <= (0.6))) != 0) && ((b((f.fVar27) <= (0.6))) != 0))) != 0) && ((b((f.fVar23) <= (0.6))) != 0))) != 0))) != 0))) != 0) || ((b((f.fVar36) <= (3.0))) != 0))) != 0) { return 781 } else { return 824 }
        case 826: if ((b(((b(((b((f.param_31) < (f.fVar36))) != 0) || ((b((3.9) <= (f.dVar33))) != 0))) != 0) || ((b((f.fVar54) <= (0.5))) != 0))) != 0) { return 825 } else { return 171 }
        case 827: f.bVar4 = b((b((f.dVar57) < (DAT_0012ee78))) != 0); return 61
        case 828: f.bVar6 = b((b((f.dVar57) == (DAT_0012ee78))) != 0); return 827
        case 829: f.bVar2 = b((b(((b(((f.dVar57)).isNaN)) != 0) || ((b(((DAT_0012ee78)).isNaN)) != 0))) != 0); return 828
        case 830: return 35
        case 831: if ((b((f.dVar35) < (3.9))) != 0) { return 830 } else { return 829 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep26(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 832: return 62
        case 833: if ((b(((b((((f.dVar48) + (f.dVar46))) < (DAT_0012f030))) != 0) && ((b(((b(((b((((f.dVar48) + (f.dVar38))) < (3.5))) != 0) || ((b((((f.dVar48) + (f.dVar53))) < (3.5))) != 0))) != 0) || ((b((((f.dVar48) + (f.dVar46))) < (2.8))) != 0))) != 0))) != 0) { return 832 } else { return 831 }
        case 834: f.dVar48 = ((f.dVar57) * (0.25)); return 833
        case 835: return 63
        case 836: if ((b(((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.5))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (3.5))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (2.8))) != 0))) != 0))) != 0) { return 835 } else { return 834 }
        case 837: f.dVar31 = ((f.dVar57) * (0.5)); return 836
        case 838: return 63
        case 839: if ((b(((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.5))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (3.5))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (2.8))) != 0))) != 0))) != 0) { return 838 } else { return 837 }
        case 840: f.dVar31 = ((f.dVar57) * (0.75)); return 839
        case 841: f.result = f32(f.fVar54); return C_DONE
        case 842: if ((b((f.fVar58) < (2.8))) != 0) { return 841 } else { return 840 }
        case 843: f.result = f32(f.fVar54); return C_DONE
        case 844: if ((b((f.fVar30) < (3.5))) != 0) { return 843 } else { return 842 }
        case 845: f.result = f32(f.fVar54); return C_DONE
        case 846: if ((b((f.fVar24) < (3.5))) != 0) { return 845 } else { return 844 }
        case 847: if ((b((f.fVar58) < (DAT_0012f030))) != 0) { return 846 } else { return 840 }
        case 848: return 32
        case 849: return 63
        case 850: if ((b((((f.dVar31) + (f.dVar48))) <= (2.8))) != 0) { return 849 } else { return 848 }
        case 851: f.dVar31 = ((f.dVar57) * (0.75)); return 850
        case 852: if ((b(((b(((b((DAT_0012ef60) < (f.dVar44))) != 0) && ((b((8.0) < (f.param_21))) != 0))) != 0) && ((b(((b((6.0) < (f.param_22))) != 0) && ((b(((b(((b((6.0) < (f.param_23))) != 0) && ((b((DAT_0012f030) < (f.dVar33))) != 0))) != 0) && ((b((DAT_0012ee78) < (f.dVar57))) != 0))) != 0))) != 0))) != 0) { return 851 } else { return 847 }
        case 853: if ((b(((b(((b(((b((2.5) <= (f.param_31))) != 0) || ((b(((b((7.8) <= (f.param_19))) != 0) || ((b((11.0) <= (f.param_21))) != 0))) != 0))) != 0) || ((b((7.0) <= (f.param_22))) != 0))) != 0) || ((b(((b(((b((7.0) <= (f.param_23))) != 0) || ((b((f.param_20) <= (60.0))) != 0))) != 0) || ((b((3.9) <= (f.dVar33))) != 0))) != 0))) != 0) { return 826 } else { return 852 }
        case 854: f.fVar24 = f32(f32((f.fVar54) + (f.param_5))); return 853
        case 855: f.dVar33 = f.fVar36; return 854
        case 856: return 33
        case 857: if ((b(((b((DAT_0012f098) < (f.dVar48))) != 0) && ((b(((b(((b(((b((DAT_0012f098) < (f.dVar31))) != 0) && ((b(((b(((b((f.dVar46) < (DAT_0012f050))) != 0) || ((b((f.dVar53) < (DAT_0012f050))) != 0))) != 0) || ((b((f.dVar38) < (DAT_0012f050))) != 0))) != 0))) != 0) && ((b((DAT_0012f058) < (f.dVar57))) != 0))) != 0) && ((b(((b((7.0) < (f.param_22))) != 0) || ((b((7.0) < (f.param_23))) != 0))) != 0))) != 0))) != 0) { return 856 } else { return 855 }
        case 858: return 30
        case 859: return 63
        case 860: if ((b((f.dVar57) < (DAT_0012ee78))) != 0) { return 859 } else { return 858 }
        case 861: f.dVar31 = ((f.dVar57) * (0.5)); return 860
        case 862: f.dVar32 = ((f.dVar57) * (0.25)); return 861
        case 863: return 29
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep27(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 864: f.bVar2 = b((b(((b(!((f.bVar6) != 0))) != 0) && ((b((f.bVar4) == (f.bVar2))) != 0))) != 0); return 863
        case 865: f.bVar4 = b((b((f.dVar57) < (DAT_0012ee78))) != 0); return 36
        case 866: f.bVar6 = b((b((f.dVar57) == (DAT_0012ee78))) != 0); return 865
        case 867: f.bVar2 = b((b(((b(((f.dVar57)).isNaN)) != 0) || ((b(((DAT_0012ee78)).isNaN)) != 0))) != 0); return 866
        case 868: if ((b((3.9) <= (f.dVar35))) != 0) { return 867 } else { return 37 }
        case 869: return 30
        case 870: if ((b(((b((((f.dVar32) + (f.dVar46))) < (3.5))) != 0) && ((b(((b(((b((((f.dVar32) + (f.dVar38))) < (3.9))) != 0) || ((b((((f.dVar32) + (f.dVar53))) < (3.9))) != 0))) != 0) || ((b((((f.dVar32) + (f.dVar46))) < (DAT_0012f030))) != 0))) != 0))) != 0) { return 869 } else { return 868 }
        case 871: f.dVar32 = ((f.dVar57) * (0.25)); return 870
        case 872: return 63
        case 873: if ((b(((b((((f.dVar31) + (f.dVar46))) < (3.5))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.9))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (3.9))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030))) != 0))) != 0))) != 0) { return 872 } else { return 871 }
        case 874: f.dVar31 = ((f.dVar57) * (0.5)); return 873
        case 875: return 63
        case 876: if ((b(((b((f.dVar48) < (3.5))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.9))) != 0) || ((b((((f.dVar31) + (f.dVar53))) < (3.9))) != 0))) != 0) || ((b((f.dVar48) < (DAT_0012f030))) != 0))) != 0))) != 0) { return 875 } else { return 874 }
        case 877: return 63
        case 878: return 62
        case 879: if ((b((DAT_0012ee78) <= (f.dVar57))) != 0) { return 878 } else { return 877 }
        case 880: f.dVar31 = ((f.dVar57) * (0.5)); return 879
        case 881: return 61
        case 882: f.bVar4 = b((b((f.dVar57) < (DAT_0012ee78))) != 0); return 881
        case 883: f.bVar6 = b((b((f.dVar57) == (DAT_0012ee78))) != 0); return 882
        case 884: f.bVar2 = b((b(((b(((f.dVar57)).isNaN)) != 0) || ((b(((DAT_0012ee78)).isNaN)) != 0))) != 0); return 883
        case 885: if ((b((3.9) <= (f.dVar35))) != 0) { return 884 } else { return 35 }
        case 886: return 62
        case 887: if ((b(((b((f.dVar46) < (3.0))) != 0) && ((b(((b(((b((((((f.dVar57) * (0.25))) + (f.dVar38))) < (3.5))) != 0) || ((b((f.fVar30) < (3.9))) != 0))) != 0) || ((b((f.dVar46) < (2.8))) != 0))) != 0))) != 0) { return 886 } else { return 885 }
        case 888: f.dVar46 = ((((f.dVar57) * (0.25))) + (f.dVar46)); return 887
        case 889: return 63
        case 890: if ((b(((b((((f.dVar31) + (f.dVar46))) < (3.0))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.5))) != 0) || ((b((f.fVar30) < (3.9))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (2.8))) != 0))) != 0))) != 0) { return 889 } else { return 888 }
        case 891: f.dVar31 = ((f.dVar57) * (0.5)); return 890
        case 892: return 63
        case 893: if ((b(((b((f.dVar48) < (3.0))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.5))) != 0) || ((b((f.fVar30) < (3.9))) != 0))) != 0) || ((b((f.dVar48) < (2.8))) != 0))) != 0))) != 0) { return 892 } else { return 891 }
        case 894: if ((b((f.param_16) <= (3.5))) != 0) { return 893 } else { return 876 }
        case 895: f.dVar48 = ((f.dVar31) + (f.dVar46)); return 894
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep28(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 896: f.dVar31 = ((f.dVar57) * (0.75)); return 895
        case 897: return 30
        case 898: if ((b((((f.dVar32) + (f.dVar46))) < (f.dVar48))) != 0) { return 897 } else { return 868 }
        case 899: f.dVar32 = ((f.dVar57) * (0.25)); return 898
        case 900: return 63
        case 901: if ((b(((b((((f.dVar31) + (f.dVar46))) < (f.dVar48))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.5)); return ((f.dVar57) * (0.5)) })(); return b((((f.dVar31) + (f.dVar46))) < (f.dVar48)) })()) != 0))) != 0) { return 900 } else { return 899 }
        case 902: f.dVar31 = ((f.dVar57) * (0.75)); return 901
        case 903: if ((b(((b(((b((3.9) <= (f.dVar46))) != 0) || ((b((f.param_20) <= (48.0))) != 0))) != 0) || ((b(((b((3.9) <= (f.dVar53))) != 0) || ((b(((b((3.9) <= (f.dVar38))) != 0) || ((b((0.6) <= (f.fVar24))) != 0))) != 0))) != 0))) != 0) { return 896 } else { return 902 }
        case 904: f.result = f32(f.fVar54); return C_DONE
        case 905: if ((b((f.fVar58) < (2.8))) != 0) { return 904 } else { return 903 }
        case 906: f.result = f32(f.fVar54); return C_DONE
        case 907: if ((b((f.fVar30) < (3.9))) != 0) { return 906 } else { return 905 }
        case 908: if ((b((f.fVar58) < (3.0))) != 0) { return 907 } else { return 903 }
        case 909: f.result = f32(f.fVar54); return C_DONE
        case 910: if ((b((f.fVar36) <= (3.0))) != 0) { return 909 } else { return 908 }
        case 911: f.result = f32(f.fVar54); return C_DONE
        case 912: if ((b(((b(((b((f.fVar28) <= (0.7))) != 0) && ((b((f.fVar27) <= (0.7))) != 0))) != 0) && ((b((f.fVar23) <= (0.7))) != 0))) != 0) { return 911 } else { return 910 }
        case 913: f.result = f32(f.fVar54); return C_DONE
        case 914: if ((b((f.dVar57) <= (DAT_0012f040))) != 0) { return 913 } else { return 912 }
        case 915: f.result = f32(f.fVar54); return C_DONE
        case 916: if ((b((f.param_16) <= (3.0))) != 0) { return 915 } else { return 914 }
        case 917: f.result = f32(f32(((f.dVar57) * (0.75)))); return C_DONE
        case 918: f.result = f32(f.fVar54); return C_DONE
        case 919: if ((f.bVar2) != 0) { return 918 } else { return 917 }
        case 920: f.bVar2 = b((b((f.dVar44) < (DAT_0012ef60))) != 0); return 919
        case 921: if ((b(((b((f.dVar48) <= (((((f.dVar57) * (0.75))) + (f.dVar46))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar44)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ef60)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 920 } else { return 919 }
        case 922: f.bVar2 = b((1) != 0); return 921
        case 923: f.result = f32(f.fVar54); return C_DONE
        case 924: if ((b((f32((f.fVar54) + (f.param_16))) <= (DAT_0012f098))) != 0) { return 923 } else { return 922 }
        case 925: if ((b(((b((0.35) < (f.dVar47))) != 0) && ((b((f.fVar36) < (4.0))) != 0))) != 0) { return 924 } else { return 916 }
        case 926: return 36
        case 927: f.bVar4 = b((b((f.dVar57) < (DAT_0012ee78))) != 0); return 926
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep29(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 928: f.bVar6 = b((b((f.dVar57) == (DAT_0012ee78))) != 0); return 927
        case 929: f.bVar2 = b((b(((b(((f.dVar57)).isNaN)) != 0) || ((b(((DAT_0012ee78)).isNaN)) != 0))) != 0); return 928
        case 930: if ((b((3.9) <= (f.dVar35))) != 0) { return 929 } else { return 37 }
        case 931: return 30
        case 932: if ((b(((b((((f.dVar32) + (f.dVar46))) < (3.5))) != 0) && ((b(((b(((b((((f.dVar32) + (f.dVar38))) < (3.9))) != 0) || ((b((f.fVar30) < (3.9))) != 0))) != 0) || ((b((((f.dVar32) + (f.dVar46))) < (DAT_0012f030))) != 0))) != 0))) != 0) { return 931 } else { return 930 }
        case 933: f.dVar32 = ((f.dVar57) * (0.25)); return 932
        case 934: return 63
        case 935: if ((b(((b((((f.dVar31) + (f.dVar46))) < (3.5))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.9))) != 0) || ((b((f.fVar30) < (3.9))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030))) != 0))) != 0))) != 0) { return 934 } else { return 933 }
        case 936: f.dVar31 = ((f.dVar57) * (0.5)); return 935
        case 937: return 63
        case 938: if ((b(((b((((f.dVar31) + (f.dVar46))) < (3.5))) != 0) && ((b(((b(((b((((f.dVar31) + (f.dVar38))) < (3.9))) != 0) || ((b((f.fVar30) < (3.9))) != 0))) != 0) || ((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030))) != 0))) != 0))) != 0) { return 937 } else { return 936 }
        case 939: f.dVar31 = ((f.dVar57) * (0.75)); return 938
        case 940: return 33
        case 941: if ((b((f.param_16) <= (3.5))) != 0) { return 940 } else { return 939 }
        case 942: return 59
        case 943: if ((b(((b(((b(((b(((b((f.param_19) < (9.0))) != 0) && ((b((48.0) < (f.param_20))) != 0))) != 0) && ((b((0.3) < (f.dVar50))) != 0))) != 0) && ((b(((b((0.3) < (f.dVar11))) != 0) && ((b((0.3) < (f.dVar45))) != 0))) != 0))) != 0) && ((b(((b((f.dVar46) < (4.1))) != 0) || ((b(((b((f.dVar53) < (4.1))) != 0) || ((b((f.dVar38) < (4.1))) != 0))) != 0))) != 0))) != 0) { return 942 } else { return 941 }
        case 944: if ((b(((b(((b(((b((f.dVar48) <= (DAT_0012f048))) != 0) || ((b((f.dVar31) <= (DAT_0012f048))) != 0))) != 0) || ((b(((b(((b((DAT_0012f050) <= (f.dVar46))) != 0) && ((b(((b((DAT_0012f050) <= (f.dVar53))) != 0) && ((b((DAT_0012f050) <= (f.dVar38))) != 0))) != 0))) != 0) || ((b((f.dVar57) <= (0.7))) != 0))) != 0))) != 0) || ((b(((b((f.param_22) <= (6.5))) != 0) && ((b((f.param_23) <= (6.5))) != 0))) != 0))) != 0) { return 925 } else { return 943 }
        case 945: if ((b(((b((f.fVar51) < (DAT_0012ee78))) != 0) && ((b(((b((0.0) <= (f.fVar51))) != 0) && ((b((DAT_0012f060) < (f.dVar31))) != 0))) != 0))) != 0) { return 944 } else { return 857 }
        case 946: f.fVar30 = f32(f32((f.fVar54) + (f.param_4))); return 945
        case 947: f.fVar51 = f32(f32((f.param_31) - (f.fVar36))); return 946
        case 948: f.result = f32(((f.fVar54) * (0.25))); return C_DONE
        case 949: f.result = f32(((f.fVar54) * (0.5))); return C_DONE
        case 950: if ((b(((b((3.0) <= (f.param_4))) != 0) && ((b(((b((3.0) <= (f.param_5))) != 0) || ((b((f.dVar57) <= (DAT_0012ee78))) != 0))) != 0))) != 0) { return 32 } else { return 33 }
        case 951: return 32
        case 952: return 33
        case 953: if ((b(((b((DAT_0012ee78) <= (f.dVar57))) != 0) && ((b((3.9) <= (((((f.dVar57) * (0.5))) + (f.dVar35))))) != 0))) != 0) { return 952 } else { return 951 }
        case 954: if ((b((f.dVar35) < (3.9))) != 0) { return 953 } else { return 31 }
        case 955: return 59
        case 956: if ((b((f.dVar44) < (0.6))) != 0) { return 955 } else { return 954 }
        case 957: return 63
        case 958: if ((b(((b(((b((((f.dVar31) + (f.dVar48))) < (3.9))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.5)); return ((f.dVar57) * (0.5)) })(); return b((((f.dVar31) + (f.dVar48))) < (3.9)) })()) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.25)); return ((f.dVar57) * (0.25)) })(); return b((((f.dVar31) + (f.dVar48))) < (3.9)) })()) != 0))) != 0) { return 957 } else { return 956 }
        case 959: f.dVar31 = ((f.dVar57) * (0.75)); return 958
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep30(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 960: f.result = f32(f.fVar54); return C_DONE
        case 961: if ((b((f32((f.fVar54) + (f.param_16))) < (3.9))) != 0) { return 960 } else { return 959 }
        case 962: if ((b(((b((f.dVar48) < (DAT_0012f060))) != 0) && ((b((DAT_0012ef60) < (f.dVar44))) != 0))) != 0) { return 961 } else { return 956 }
        case 963: return 32
        case 964: if ((b(((b((3.5) <= (f.param_3))) != 0) && ((b(((b((3.5) <= (f.param_4))) != 0) && ((b((3.5) <= (f.param_5))) != 0))) != 0))) != 0) { return 963 } else { return 962 }
        case 965: return 34
        case 966: if ((b(((b((DAT_0012f030) <= (f.dVar53))) != 0) || ((b(((b((f.param_21) <= (8.5))) != 0) || ((b(((b((f.param_22) <= (7.0))) != 0) && ((b((f.param_23) <= (7.0))) != 0))) != 0))) != 0))) != 0) { return 965 } else { return 964 }
        case 967: return 32
        case 968: return 33
        case 969: if ((b(((b((3.0) <= (f.param_3))) != 0) || ((b((3.0) <= (f.param_5))) != 0))) != 0) { return 968 } else { return 967 }
        case 970: f.result = f32(f.fVar54); return C_DONE
        case 971: if ((b(((b((f.dVar46) < (3.9))) != 0) && ((b(((b((f.dVar53) < (3.9))) != 0) && ((b((f.dVar38) < (3.9))) != 0))) != 0))) != 0) { return 970 } else { return 969 }
        case 972: if ((b(((b(((b((8.5) < (f.param_21))) != 0) && ((b((6.0) < (f.param_22))) != 0))) != 0) && ((b(((b((f.dVar53) < (3.3))) != 0) && ((b(((b((6.0) < (f.param_23))) != 0) && ((b(((b((2.0) < (f32((f.fVar26) / (f.fVar22))))) != 0) || ((b((DAT_0012ef60) < (f.dVar44))) != 0))) != 0))) != 0))) != 0))) != 0) { return 971 } else { return 966 }
        case 973: if ((b(((b(((b((3.0) < (f.param_16))) != 0) && ((b((72.0) < (f.param_20))) != 0))) != 0) && ((b((f.dVar47) < (0.35))) != 0))) != 0) { return 972 } else { return 34 }
        case 974: f.fVar26 = f32(f32((f.param_10) - (f.param_4))); return 973
        case 975: return 59
        case 976: return 33
        case 977: if ((b(((b(((b((3.9) <= (f.dVar38))) != 0) || ((b((4.5) <= (f.param_16))) != 0))) != 0) || ((b(((b((f.param_5) < (3.0))) != 0) && ((b((6.3) < (f.dVar42))) != 0))) != 0))) != 0) { return 976 } else { return 975 }
        case 978: f.result = f32(f.fVar54); return C_DONE
        case 979: if ((b(((b(((b((f.dVar46) < (3.9))) != 0) && ((b((f.dVar53) < (3.9))) != 0))) != 0) && ((b((f.dVar38) < (3.9))) != 0))) != 0) { return 978 } else { return 977 }
        case 980: if ((b(((b(((b(((b((DAT_0012f048) < (f.dVar48))) != 0) && ((b(((b((60.0) < (f.param_20))) != 0) && ((b((f.dVar47) < (0.35))) != 0))) != 0))) != 0) && ((b(((b(((b((f.param_3) < (3.5))) != 0) || ((b((f.param_4) < (3.5))) != 0))) != 0) || ((b((f.param_5) < (3.5))) != 0))) != 0))) != 0) && ((b(((b((f.fVar18) < (0.25))) != 0) && ((b(((b(((b((f.param_19) < (10.0))) != 0) && ((b((6.8) < (f.dVar59))) != 0))) != 0) && ((b((6.8) < (f.dVar42))) != 0))) != 0))) != 0))) != 0) { return 979 } else { return 974 }
        case 981: return 33
        case 982: return 63
        case 983: return 32
        case 984: if ((b((((f.dVar31) + (f.dVar46))) < (DAT_0012f030))) != 0) { return 983 } else { return 982 }
        case 985: f.dVar31 = ((f.dVar57) * (0.25)); return 984
        case 986: return 59
        case 987: if ((b(((b(((b((3.5) <= (f.param_3))) != 0) && ((b(((b((3.5) <= (f.param_4))) != 0) && ((b((3.5) <= (f.param_5))) != 0))) != 0))) != 0) || ((b(((b((f.param_22) <= (6.0))) != 0) && ((b((f.param_23) <= (6.0))) != 0))) != 0))) != 0) { return 986 } else { return 985 }
        case 988: if ((b(((b(((b((f.dVar53) < (3.9))) != 0) || ((b((f.dVar38) < (3.9))) != 0))) != 0) && ((b((f.param_16) < (4.5))) != 0))) != 0) { return 987 } else { return 981 }
        case 989: f.result = f32(f.fVar54); return C_DONE
        case 990: if ((b(((b(((b((f.dVar46) < (3.9))) != 0) && ((b((f.dVar53) < (3.9))) != 0))) != 0) && ((b((f.dVar38) < (3.9))) != 0))) != 0) { return 989 } else { return 988 }
        case 991: if ((b(((b(((b((3.9) < (f.dVar48))) != 0) && ((b(((b((60.0) < (f.param_20))) != 0) && ((b((f.dVar47) < (0.35))) != 0))) != 0))) != 0) && ((b(((b(((b((f.param_3) < (3.5))) != 0) || ((b((f.param_4) < (3.5))) != 0))) != 0) || ((b(((b((f.param_5) < (3.5))) != 0) && ((b((f.fVar18) < (0.25))) != 0))) != 0))) != 0))) != 0) { return 990 } else { return 980 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep31(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 992: f.dVar47 = f.fVar26; return 991
        case 993: return 63
        case 994: return 30
        case 995: if ((b((((b((f.param_5) < (3.0))) & f.bVar2)) != 0)) != 0) { return 994 } else { return 993 }
        case 996: f.dVar31 = ((f.dVar57) * (0.5)); return 995
        case 997: f.dVar32 = ((f.dVar57) * (0.25)); return 996
        case 998: f.result = f32(f32(f.dVar32)); return C_DONE
        case 999: if ((b((f.param_4) < (3.0))) != 0) { return 30 } else { return 997 }
        case 1000: f.dVar32 = ((f.dVar57) * (0.25)); return 999
        case 1001: f.bVar2 = b((b((DAT_0012ee78) < (f.dVar57))) != 0); return 29
        case 1002: return 37
        case 1003: if ((b((f.dVar35) < (3.9))) != 0) { return 1002 } else { return 1001 }
        case 1004: return 30
        case 1005: if ((b((((f.dVar32) + (f.dVar46))) < (3.0))) != 0) { return 1004 } else { return 1003 }
        case 1006: f.dVar32 = ((f.dVar57) * (0.25)); return 1005
        case 1007: return 63
        case 1008: if ((b(((b((((f.dVar31) + (f.dVar46))) < (3.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.5)); return ((f.dVar57) * (0.5)) })(); return b((((f.dVar31) + (f.dVar46))) < (3.0)) })()) != 0))) != 0) { return 1007 } else { return 1006 }
        case 1009: f.dVar31 = ((f.dVar57) * (0.75)); return 1008
        case 1010: f.result = f32(f.fVar54); return C_DONE
        case 1011: if ((b((f.fVar58) < (3.0))) != 0) { return 1010 } else { return 1009 }
        case 1012: if ((b(((b((3.0) < (f.param_16))) != 0) && ((b(((b(((b(((b(((b((9.0) < (f.param_23))) != 0) || ((b(((b((DAT_0012f070) < (f.dVar44))) != 0) && ((b((7.8) < (f.dVar59))) != 0))) != 0))) != 0) && ((b((DAT_0012ee90) < (f.dVar44))) != 0))) != 0) && ((b(((b(((b((f.dVar48) < (3.8))) != 0) && ((b((f.param_20) < (42.0))) != 0))) != 0) && ((b((13.0) < (f.param_21))) != 0))) != 0))) != 0) && ((b((0.5) < (f.fVar54))) != 0))) != 0))) != 0) { return 1011 } else { return 992 }
        case 1013: f.fVar58 = f32(f32((f.fVar54) + (f.param_3))); return 1012
        case 1014: return 63
        case 1015: return 32
        case 1016: if ((b((3.9) <= (((f.dVar31) + (f.dVar35))))) != 0) { return 1015 } else { return 1014 }
        case 1017: f.dVar31 = ((f.dVar57) * (0.75)); return 1016
        case 1018: if ((b(((b(((b(((b(((b((f.dVar48) < (2.8))) != 0) && ((b((DAT_0012f058) < (f.dVar44))) != 0))) != 0) && ((b((10.0) < (f.param_21))) != 0))) != 0) && ((b(((b(((b((6.0) < (f.param_22))) != 0) || ((b(((b((6.0) < (f.param_23))) != 0) && ((b((f.fVar26) < (0.35))) != 0))) != 0))) != 0) && ((b((0.6) < (f.dVar57))) != 0))) != 0))) != 0) && ((b(((b(((b((f.dVar35) < (3.9))) != 0) || ((b(((b((f.param_2) < (4.5))) != 0) && ((b((f.param_16) < (2.5))) != 0))) != 0))) != 0) && ((b((3.9) < (f.fVar58))) != 0))) != 0))) != 0) { return 1017 } else { return 1013 }
        case 1019: return 63
        case 1020: return 33
        case 1021: if ((b(((b((3.9) <= (((f.dVar31) + (f.dVar35))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar31 = ((f.dVar57) * (0.5)); return ((f.dVar57) * (0.5)) })(); return b((3.9) <= (((f.dVar31) + (f.dVar35)))) })()) != 0))) != 0) { return 1020 } else { return 1019 }
        case 1022: f.dVar31 = ((f.dVar57) * (0.75)); return 1021
        case 1023: f.result = f32(f.fVar54); return C_DONE
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep32(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1024: if ((b((f.fVar58) < (3.9))) != 0) { return 1023 } else { return 1022 }
        case 1025: if ((b(((b(((b(((b(((b(((b(((b((f.dVar48) < (3.9))) != 0) && ((b((DAT_0012ef60) < (f.dVar44))) != 0))) != 0) && ((b((8.0) < (f.param_21))) != 0))) != 0) && ((b(((b((6.0) < (f.param_22))) != 0) || ((b(((b((6.0) < (f.param_23))) != 0) && ((b((f.fVar26) < (DAT_0012ef38))) != 0))) != 0))) != 0))) != 0) && ((b(((b((1.5) < (f.fVar54))) != 0) || ((b(((b((f.dVar48) < (DAT_0012f030))) != 0) && ((b((DAT_0012f058) < (f.dVar57))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar35) < (DAT_0012f050))) != 0) || ((b(((b((f.param_2) < (4.5))) != 0) && ((b((DAT_0012ee78) < (f.dVar44))) != 0))) != 0))) != 0))) != 0) && ((b((3.9) < (f.fVar58))) != 0))) != 0) { return 1024 } else { return 1018 }
        case 1026: f.fVar58 = f32(f32((f.fVar54) + (f.param_2))); return 1025
        case 1027: f.dVar35 = f.param_2; return 1026
        case 1028: f.dVar57 = f.fVar54; return 1027
        case 1029: f.dVar44 = f.fVar22; return 1028
        case 1030: f.result = f32(f.fVar54); return C_DONE
        case 1031: if ((b((f.param_14) < (0x241))) != 0) { return 1030 } else { return 1029 }
        case 1032: f.bVar9 = 1; return 28
        case 1033: f.bVar9 = 1; return 28
        case 1034: if ((b(((b(!((f.bVar5) != 0))) != 0) && ((b((f.bVar3) == (f.bVar7))) != 0))) != 0) { return 1033 } else { return 28 }
        case 1035: f.bVar7 = b((0) != 0); return 1034
        case 1036: f.bVar5 = b((b((f.fVar22) == (1.0))) != 0); return 1035
        case 1037: f.bVar3 = b((b((f.fVar22) < (1.0))) != 0); return 1036
        case 1038: if ((b(!((b(((f.fVar22)).isNaN)) != 0))) != 0) { return 1037 } else { return 1034 }
        case 1039: f.bVar7 = b((1) != 0); return 1038
        case 1040: f.bVar5 = b((0) != 0); return 1039
        case 1041: f.bVar3 = b((0) != 0); return 1040
        case 1042: if ((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) { return 1041 } else { return 1034 }
        case 1043: f.bVar7 = b((0) != 0); return 1042
        case 1044: f.bVar5 = b((1) != 0); return 1043
        case 1045: f.bVar3 = b((0) != 0); return 1044
        case 1046: f.bVar6 = b((0) != 0); return 1045
        case 1047: f.bVar4 = b((b((f.param_19) == (10.0))) != 0); return 1046
        case 1048: f.bVar2 = b((b((f.param_19) < (10.0))) != 0); return 1047
        case 1049: if ((b(!((b(((f.param_19)).isNaN)) != 0))) != 0) { return 1048 } else { return 1045 }
        case 1050: f.bVar6 = b((1) != 0); return 1049
        case 1051: f.bVar4 = b((0) != 0); return 1050
        case 1052: f.bVar2 = b((0) != 0); return 1051
        case 1053: if ((b((6.5) < (f.param_23))) != 0) { return 1052 } else { return 1045 }
        case 1054: f.bVar6 = b((0) != 0); return 1053
        case 1055: f.bVar4 = b((1) != 0); return 1054
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep33(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1056: f.bVar2 = b((0) != 0); return 1055
        case 1057: if ((b(((b(((b(((b(((b((f.param_3) < (3.5))) != 0) && ((b((3.9) < (f.dVar48))) != 0))) != 0) && ((b(((b((0.7) < (f.fVar12))) != 0) || ((b((0.7) < (f.fVar23))) != 0))) != 0))) != 0) && ((b(((b((0.35) < (f.fVar18))) != 0) && ((b((f.param_20) < (48.0))) != 0))) != 0))) != 0) && ((b((6.5) < (f.param_22))) != 0))) != 0) { return 1056 } else { return 28 }
        case 1058: return 28
        case 1059: if ((b((f.bVar9) < (2))) != 0) { return 1058 } else { return 1057 }
        case 1060: return 27
        case 1061: if ((b(((b(((b((2.5) < (f.param_3))) != 0) && ((b((DAT_0012f090) < (f.dVar42))) != 0))) != 0) && ((b((6.0) < (f.param_23))) != 0))) != 0) { return 1060 } else { return 1057 }
        case 1062: if ((b(((b(((b(((b((f.param_16) <= (4.0))) != 0) || ((b((f.bVar9) < (2))) != 0))) != 0) || ((b(((b((DAT_0012f030) <= (f.dVar46))) != 0) && ((b(((b((DAT_0012f030) <= (f.dVar53))) != 0) && ((b((DAT_0012f030) <= (f.dVar38))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b((f.fVar12) <= (DAT_0012f058))) != 0) && ((b((f.fVar23) <= (DAT_0012f058))) != 0))) != 0) || ((b(((b((DAT_0012f040) <= (f.fVar18))) != 0) || ((b((f.param_20) <= (60.0))) != 0))) != 0))) != 0))) != 0) { return 1059 } else { return 1061 }
        case 1063: if ((b(((b(((b(((b((f.dVar46) < (3.9))) != 0) && ((b((1) < (f.bVar9))) != 0))) != 0) && ((b(((b(((b((0.7) < (f.fVar13))) != 0) && ((b(((b(((b((f.param_4) < (2.5))) != 0) && ((b((0.7) < (f.fVar39))) != 0))) != 0) && ((b((f.dVar48) < (DAT_0012f050))) != 0))) != 0))) != 0) || ((b(((b(((b((0.7) < (f.fVar14))) != 0) && ((b((f.param_5) < (2.5))) != 0))) != 0) && ((b((0.7) < (f.fVar10))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b((f.param_3) < (3.0))) != 0) && ((b((1) < (f.bVar9))) != 0))) != 0) && ((b(((b((DAT_0012f058) < (f.fVar24))) != 0) && ((b(((b(((b((f.param_4) < (2.5))) != 0) && ((b((DAT_0012f058) < (f32((f.param_5) - (f.param_3))))) != 0))) != 0) && ((b((f.fVar25) < (0.7))) != 0))) != 0))) != 0))) != 0))) != 0) { return 27 } else { return 1062 }
        case 1064: f.bVar9 = ((f.bVar9) &+ (b(((b((f.fVar22) < (1.0))) != 0) && ((b(((b((f.dVar48) < (3.3))) != 0) && ((b(((b((60.0) < (f.param_20))) != 0) && ((b((f.param_21) < (12.0))) != 0))) != 0))) != 0)))); return 1063
        case 1065: f.bVar9 = 0; return 26
        case 1066: f.bVar9 = 0; return 26
        case 1067: if ((b(!((f.bVar2) != 0))) != 0) { return 1066 } else { return 26 }
        case 1068: f.bVar2 = b((b((f.fVar18) < (0.25))) != 0); return 1067
        case 1069: if ((b(((b((f.param_19) < (9.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar18)).isNaN)) != 0)) })()) != 0))) != 0) { return 1068 } else { return 1067 }
        case 1070: f.bVar2 = b((0) != 0); return 1069
        case 1071: if ((b(((b(((b((DAT_0012f080) < (f.dVar48))) != 0) && ((b(((b(((b((f.dVar48) < (DAT_0012f050))) != 0) && ((b((4.0) < (f.fVar36))) != 0))) != 0) && ((b(((b(((b((f.param_3) < (2.5))) != 0) || ((b((f.param_4) < (2.5))) != 0))) != 0) || ((b((f.param_5) < (2.5))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b((60.0) < (f.param_20))) != 0) && ((b((f.fVar22) < (1.2))) != 0))) != 0) && ((b((6.3) < (f.dVar59))) != 0))) != 0))) != 0) { return 1070 } else { return 26 }
        case 1072: f.bVar9 = f.bVar8; return 1071
        case 1073: return 25
        case 1074: if ((b(((b(((b((f.param_16) < (3.0))) != 0) && ((b((f.dVar48) < (2.8))) != 0))) != 0) && ((b((1.2) < (f.fVar22))) != 0))) != 0) { return 1073 } else { return 1072 }
        case 1075: return 26
        case 1076: if ((b(((b((f.dVar46) < (2.8))) != 0) || ((b((f.dVar53) < (2.8))) != 0))) != 0) { return 1075 } else { return 1072 }
        case 1077: f.bVar9 = 0; return 1076
        case 1078: if ((b((f.param_16) < (3.0))) != 0) { return 25 } else { return 1072 }
        case 1079: if ((b((f.fVar22) <= (1.5))) != 0) { return 1074 } else { return 1078 }
        case 1080: if ((b(((b(((b((60.0) < (f.param_20))) != 0) && ((b((6.5) < (f.param_22))) != 0))) != 0) && ((b((f.param_30) < (48.0))) != 0))) != 0) { return 1079 } else { return 1072 }
        case 1081: if ((b(((b(((b((f.param_4) < (2.5))) != 0) && ((b((((f.fVar27) + (DAT_0012f088))) < (f.fVar23))) != 0))) != 0) || ((b(((b(((b((f.param_5) < (2.5))) != 0) && ((b((((f.fVar12) + (DAT_0012f088))) < (f.fVar25))) != 0))) != 0) || ((b(((b((f.param_3) < (2.5))) != 0) && ((b((((f.fVar23) + (DAT_0012f088))) < (f.fVar28))) != 0))) != 0))) != 0))) != 0) { return 1065 } else { return 1080 }
        case 1082: if ((b((1) < (f.bVar8))) != 0) { return 1081 } else { return 26 }
        case 1083: f.bVar9 = f.bVar8; return 1082
        case 1084: f.bVar8 = ((f.bVar8) &+ (1)); return 1083
        case 1085: if ((b(((b(((b(((b(((b((f.param_5) < (3.5))) != 0) && ((b((0.3) < (f.dVar45))) != 0))) != 0) && ((b(((b((f.fVar22) <= (1.5))) != 0) || ((b(((b(((b((f.param_16) <= (2.5))) != 0) || ((b((2.8) <= (f.dVar38))) != 0))) != 0) || ((b((f.param_30) <= (60.0))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar42) <= (DAT_0012ef68))) != 0) || ((b(((b(((b(((b((3.0) <= (f.param_16))) != 0) || ((b((f.dVar59) <= (DAT_0012ef68))) != 0))) != 0) || ((b(((b((2.8) <= (f.dVar46))) != 0) || ((b((f.param_30) <= (60.0))) != 0))) != 0))) != 0) && ((b(((b(((b(((b(((b((DAT_0012f060) <= (f.param_16))) != 0) || ((b((f.dVar59) <= (DAT_0012ef68))) != 0))) != 0) || ((b((2.4) <= (f.dVar38))) != 0))) != 0) || ((b((72.0) <= (f.param_20))) != 0))) != 0) || ((b(((b((f.param_30) <= (60.0))) != 0) && ((b(((b((DAT_0012f070) <= (f.dVar38))) != 0) || ((b((f.param_22) <= (7.0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b((f.param_16) <= (3.3))) != 0) || ((b((f.param_23) <= (9.0))) != 0))) != 0) && ((b(((b(((b(((b(((b((f.param_16) <= (DAT_0012f060))) != 0) || ((b((f.param_20) <= (54.0))) != 0))) != 0) || ((b((1.2) <= (f.fVar22))) != 0))) != 0) || ((b(((b((f.param_23) <= (7.0))) != 0) || ((b((DAT_0012f080) <= (f.dVar38))) != 0))) != 0))) != 0) || ((b((f.param_30) <= (56.0))) != 0))) != 0))) != 0))) != 0) { return 1084 } else { return 1083 }
        case 1086: f.dVar45 = f.fVar17; return 1085
        case 1087: f.bVar8 = ((f.bVar8) &+ (1)); return 1086
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep34(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1088: if ((b(((b(((b(((b(((b((f.param_4) < (3.5))) != 0) && ((b((0.3) < (f.dVar11))) != 0))) != 0) && ((b(((b((f.fVar22) <= (1.5))) != 0) || ((b(((b(((b((f.param_16) <= (2.5))) != 0) || ((b((2.8) <= (f.dVar53))) != 0))) != 0) || ((b((f.param_30) <= (60.0))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar42) <= (DAT_0012ef68))) != 0) || ((b(((b(((b(((b((3.0) < (f.param_16))) != 0) || ((b((f.dVar59) <= (DAT_0012ef68))) != 0))) != 0) || ((b(((b((2.8) <= (f.dVar46))) != 0) || ((b((f.param_30) <= (60.0))) != 0))) != 0))) != 0) && ((b(((b(((b((f.dVar59) <= (DAT_0012ef68))) != 0) || ((b((f.param_16) <= (3.0))) != 0))) != 0) || ((b(((b((DAT_0012f060) <= (f.param_16))) != 0) || ((b(((b(((b((2.4) <= (f.dVar53))) != 0) || ((b((72.0) <= (f.param_20))) != 0))) != 0) || ((b(((b((f.param_30) <= (60.0))) != 0) && ((b(((b((DAT_0012f070) <= (f.dVar53))) != 0) || ((b((f.param_22) <= (7.0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b((f.param_16) <= (3.3))) != 0) || ((b((f.param_23) <= (9.0))) != 0))) != 0) && ((b(((b(((b(((b(((b((f.param_16) <= (DAT_0012f060))) != 0) || ((b((f.param_20) <= (54.0))) != 0))) != 0) || ((b((1.2) <= (f.fVar22))) != 0))) != 0) || ((b(((b((f.param_23) <= (7.0))) != 0) || ((b((DAT_0012f080) <= (f.dVar53))) != 0))) != 0))) != 0) || ((b((f.param_30) <= (56.0))) != 0))) != 0))) != 0))) != 0) { return 1087 } else { return 1086 }
        case 1089: f.dVar11 = f.fVar16; return 1088
        case 1090: f.bVar8 = 0; return 1089
        case 1091: f.bVar8 = 1; return 1089
        case 1092: if ((b(((b(((b(((b(((b((1.5) < (f.fVar22))) != 0) && ((b(((b(((b((2.5) < (f.param_16))) != 0) && ((b((f.dVar46) < (2.8))) != 0))) != 0) && ((b((60.0) < (f.param_30))) != 0))) != 0))) != 0) || ((b(((b((DAT_0012ef68) < (f.dVar42))) != 0) && ((b(((b(((b(((b((f.param_16) <= (3.0))) != 0) && ((b((DAT_0012ef68) < (f.dVar59))) != 0))) != 0) && ((b(((b((f.dVar46) < (2.8))) != 0) && ((b((60.0) < (f.param_30))) != 0))) != 0))) != 0) || ((b(((b(((b((DAT_0012ef68) < (f.dVar59))) != 0) && ((b((3.0) < (f.param_16))) != 0))) != 0) && ((b(((b((f.param_16) < (DAT_0012f060))) != 0) && ((b(((b(((b((f.dVar46) < (2.4))) != 0) && ((b((f.param_20) < (72.0))) != 0))) != 0) && ((b(((b((60.0) < (f.param_30))) != 0) || ((b(((b((f.dVar46) < (DAT_0012f070))) != 0) && ((b((7.0) < (f.param_22))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) || ((b(((b((3.3) < (f.param_16))) != 0) && ((b((9.0) < (f.param_23))) != 0))) != 0))) != 0) || ((b(((b(((b(((b(((b((DAT_0012f060) < (f.param_16))) != 0) && ((b((54.0) < (f.param_20))) != 0))) != 0) && ((b((f.fVar22) < (1.2))) != 0))) != 0) && ((b(((b((7.0) < (f.param_23))) != 0) && ((b((f.dVar46) < (DAT_0012f080))) != 0))) != 0))) != 0) && ((b((56.0) < (f.param_30))) != 0))) != 0))) != 0) { return 1090 } else { return 1091 }
        case 1093: if ((b(((b((f.param_3) < (3.5))) != 0) && ((b((0.3) < (f.dVar50))) != 0))) != 0) { return 1092 } else { return 1089 }
        case 1094: f.dVar59 = f.param_23; return 1093
        case 1095: f.dVar50 = f.fVar15; return 1094
        case 1096: f.dVar42 = f.param_22; return 1095
        case 1097: f.bVar8 = 0; return 1096
        case 1098: f.fVar43 = f32(0.5); return 1097
        case 1099: f.fVar49 = f32(0.25); return 1098
        case 1100: return 13
        case 1101: f.fVar49 = f32(((((((((f.fVar36) * (3.0))) - (f.param_7))) - (f.param_4))) + (f.param_3))); return 1100
        case 1102: return 12
        case 1103: f.fVar49 = f32(f32((f32((f.fVar51) - (f.param_7))) - (f.param_4))); return 1102
        case 1104: if ((b((f.param_4) <= (f.param_3))) != 0) { return 1103 } else { return 1101 }
        case 1105: return 21
        case 1106: if ((b(((b((0.5) < (f.fVar13))) != 0) && ((b((f.param_14) < (0x360))) != 0))) != 0) { return 1105 } else { return 1104 }
        case 1107: return 10
        case 1108: if ((b((f.param_13) <= (f.fVar56))) != 0) { return 1107 } else { return 1106 }
        case 1109: return 11
        case 1110: if ((b(((b((f.param_16) <= (f.param_4))) != 0) && ((b((1.0) < (f.param_16))) != 0))) != 0) { return 1109 } else { return 1108 }
        case 1111: if ((b(((b((1.0) < (f.param_4))) != 0) && ((b((f.fVar34) < (0.5))) != 0))) != 0) { return 1110 } else { return 24 }
        case 1112: f.fVar54 = f32(((f32((f.fVar49) - (f.param_16))) * (0.5))); return 24
        case 1113: return 24
        case 1114: f.fVar54 = f32(((f.fVar43) * (0.5))); return 1113
        case 1115: if ((b((f.param_4) <= (f.param_16))) != 0) { return 1114 } else { return 1112 }
        case 1116: f.fVar49 = f32(f.fVar36); return 1115
        case 1117: return 8
        case 1118: if ((b(((b((f.fVar13) <= (0.5))) != 0) || ((b((0x35f) < (f.param_14))) != 0))) != 0) { return 1117 } else { return 1116 }
        case 1119: f.fVar30 = f32(f.param_4); return 1118
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep35(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1120: f.fVar49 = f32(f.fVar43); return 1119
        case 1121: f.fVar49 = f32(f32((f.fVar51) - (f.param_4))); return 1112
        case 1122: if ((b(((b((0.5) <= (f.fVar58))) != 0) || ((b((f.fVar16) <= (DAT_0012ef70))) != 0))) != 0) { return 1120 } else { return 1121 }
        case 1123: f.fVar54 = f32(f32((f.fVar36) - (f.param_16))); return 24
        case 1124: if ((b((f.param_16) < (f.fVar30))) != 0) { return 1123 } else { return 24 }
        case 1125: f.fVar54 = f32(f.fVar49); return 1124
        case 1126: f.fVar54 = f32(((f32((f32((f.fVar51) - (f.param_3))) - (f.param_16))) * (0.5))); return 24
        case 1127: if ((b(((b((0.5) <= (f.fVar58))) != 0) || ((b((f.fVar15) <= (DAT_0012ef70))) != 0))) != 0) { return 8 } else { return 1126 }
        case 1128: f.fVar30 = f32(f.param_3); return 1127
        case 1129: if ((b((f.param_4) < (f.param_3))) != 0) { return 1122 } else { return 1128 }
        case 1130: if ((b(((b((f.param_4) <= (1.0))) != 0) || ((b((f.fVar34) < (0.5))) != 0))) != 0) { return 1111 } else { return 1129 }
        case 1131: if ((b((f.fVar37) < (0.5))) != 0) { return 1130 } else { return 24 }
        case 1132: return 9
        case 1133: f.fVar51 = f32(f32((f.fVar51) - (f.param_3))); return 1132
        case 1134: if ((b((f.param_2) < (f.fVar36))) != 0) { return 1133 } else { return 24 }
        case 1135: f.fVar54 = f32(((f32((f32((f.fVar49) - (f.param_16))) - (f.param_2))) / (3.0))); return 24
        case 1136: return 23
        case 1137: f.fVar49 = f32(f32((f.fVar49) - (f.param_2))); return 1136
        case 1138: if ((b((f.param_3) < (f.fVar36))) != 0) { return 1137 } else { return 1135 }
        case 1139: f.fVar49 = f32(((((f.fVar36) * (3.0))) - (f.param_3))); return 1138
        case 1140: return 16
        case 1141: f.fVar49 = f32(f32((f32((f.fVar51) - (f.param_3))) - (f.param_16))); return 1140
        case 1142: if ((b((f.fVar36) <= (f.param_2))) != 0) { return 1141 } else { return 1139 }
        case 1143: if ((b(((b((f.param_16) <= (1.0))) != 0) || ((b((0.5) <= (f.fVar58))) != 0))) != 0) { return 1134 } else { return 1142 }
        case 1144: if ((b(((b(((b((0.5) <= (f.fVar52))) != 0) || ((b((f.param_3) <= (1.0))) != 0))) != 0) || ((b((f.fVar40) < (0.5))) != 0))) != 0) { return 1131 } else { return 1143 }
        case 1145: f.fVar54 = f32(((f32((f.fVar51) - (f.fVar30))) * (0.5))); return 24
        case 1146: f.fVar30 = f32(f.param_8); return 9
        case 1147: f.fVar51 = f32(f32((f.fVar51) - (f.param_11))); return 1146
        case 1148: if ((b((f32((f.param_11) - (f.fVar36))) < (0.5))) != 0) { return 1147 } else { return 24 }
        case 1149: return 14
        case 1150: f.iVar1 = ((f.param_14) &+ ((0 &- (0x360)))); return 1149
        case 1151: f.bVar2 = b((b(sBorrow4(f.param_14, 0x360))) != 0); return 1150
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep36(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1152: if ((b(((b((f.fVar29) < (f.param_13))) != 0) && ((b((f32((f.param_5) - (f.fVar36))) < (0.5))) != 0))) != 0) { return 1151 } else { return 1148 }
        case 1153: if ((b(((b(((b((f.param_3) <= (f.param_5))) != 0) || ((b((f.param_4) <= (f.param_5))) != 0))) != 0) || ((b((0.5) <= (f.fVar41))) != 0))) != 0) { return 1144 } else { return 1152 }
        case 1154: f.fVar54 = f32(((f.fVar49) / (3.0))); return 24
        case 1155: f.fVar49 = f32(f32((f.fVar49) - (f.param_16))); return 13
        case 1156: f.fVar49 = f32(((((((f.fVar36) * (3.0))) - (f.param_10))) - (f.param_7))); return 1155
        case 1157: return 12
        case 1158: f.fVar49 = f32(f32((f32((f.fVar51) - (f.param_7))) - (f.param_16))); return 1157
        case 1159: if ((b((0.5) <= (f.fVar55))) != 0) { return 1158 } else { return 1156 }
        case 1160: f.fVar49 = f32(((((((f.fVar36) * (3.0))) - (f.param_7))) - (f.param_4))); return 1155
        case 1161: return 24
        case 1162: f.fVar54 = f32(((f.fVar49) * (0.5))); return 1161
        case 1163: f.fVar49 = f32(((f32((f32((f.fVar51) - (f.param_7))) - (f.param_4))) * (0.5))); return 12
        case 1164: if ((b((f.param_14) < (0x360))) != 0) { return 1163 } else { return 1160 }
        case 1165: if ((b((f.param_13) <= (f.fVar56))) != 0) { return 1159 } else { return 1164 }
        case 1166: return 24
        case 1167: f.fVar54 = f32(f.fVar49); return 1166
        case 1168: if ((b(((f.bVar4) != 0) || ((b((f.bVar2) != (f.bVar6))) != 0))) != 0) { return 1167 } else { return 1166 }
        case 1169: f.fVar54 = f32(((f.fVar49) * (0.5))); return 1168
        case 1170: f.bVar6 = b((0) != 0); return 1169
        case 1171: f.bVar4 = b((b((f.fVar13) == (0.5))) != 0); return 1170
        case 1172: f.bVar2 = b((b((f.fVar13) < (0.5))) != 0); return 1171
        case 1173: if ((b(!((b(((f.fVar13)).isNaN)) != 0))) != 0) { return 1172 } else { return 1169 }
        case 1174: f.bVar6 = b((1) != 0); return 1173
        case 1175: f.bVar4 = b((0) != 0); return 1174
        case 1176: f.bVar2 = b((0) != 0); return 1175
        case 1177: if ((b((f.param_14) < (0x360))) != 0) { return 1176 } else { return 1169 }
        case 1178: f.bVar6 = b((0) != 0); return 1177
        case 1179: f.bVar4 = b((1) != 0); return 1178
        case 1180: f.bVar2 = b((0) != 0); return 1179
        case 1181: f.fVar49 = f32(((f32((f32((f.fVar51) - (f.param_7))) - (f.param_4))) * (0.5))); return 1180
        case 1182: f.fVar54 = f32(f.fVar49); return 1166
        case 1183: if ((b((0x35f) < (f.param_14))) != 0) { return 1182 } else { return 1166 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep37(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1184: f.fVar54 = f32(((f.fVar49) * (0.5))); return 1183
        case 1185: f.fVar49 = f32(((f32((f32((f.fVar51) - (f.param_10))) - (f.param_7))) * (0.5))); return 1184
        case 1186: if ((b((f.fVar55) < (0.5))) != 0) { return 1185 } else { return 1166 }
        case 1187: f.fVar54 = f32(f32((f.fVar36) - (f.param_7))); return 1186
        case 1188: if ((b((f.fVar56) < (f.param_13))) != 0) { return 1181 } else { return 10 }
        case 1189: if ((b(((b((f.param_4) < (f.param_16))) != 0) || ((b((f.param_16) <= (1.0))) != 0))) != 0) { return 1188 } else { return 11 }
        case 1190: f.fVar54 = f32(f.fVar49); return 24
        case 1191: if ((b((b((f.iVar1) < (0))) == (f.bVar2))) != 0) { return 1190 } else { return 24 }
        case 1192: f.fVar54 = f32(((f.fVar49) * (0.5))); return 1191
        case 1193: f.fVar49 = f32(((f32((f32((f.fVar51) - (f.param_8))) - (f.param_5))) * (0.5))); return 1192
        case 1194: f.iVar1 = ((f.param_14) &+ ((0 &- (0x480)))); return 14
        case 1195: f.bVar2 = b((b(sBorrow4(f.param_14, 0x480))) != 0); return 1194
        case 1196: if ((b(((b(((b(((b((f.param_4) <= (f.param_5))) != 0) || ((b((f.param_13) <= (f.fVar29))) != 0))) != 0) || ((b((f.param_7) <= (f.param_8))) != 0))) != 0) || ((b((0.5) <= (f.fVar41))) != 0))) != 0) { return 1189 } else { return 1195 }
        case 1197: if ((b(((b(((b((f.param_3) <= (f.param_4))) != 0) || ((b((0.5) <= (f.fVar34))) != 0))) != 0) || ((b((0.5) <= (f.fVar37))) != 0))) != 0) { return 1153 } else { return 1196 }
        case 1198: f.fVar54 = f32(f32((f.fVar36) - (f.param_6))); return 24
        case 1199: return 18
        case 1200: if ((b((0.5) < (f.fVar13))) != 0) { return 1199 } else { return 24 }
        case 1201: f.fVar54 = f32(((f32((f32((f.fVar51) - (f.param_3))) - (f.param_2))) * (0.5))); return 1200
        case 1202: return 9
        case 1203: f.fVar51 = f32(f32((f.fVar51) - (f.param_6))); return 1202
        case 1204: if ((b((f.fVar36) <= (f.param_3))) != 0) { return 1203 } else { return 1201 }
        case 1205: if ((b((f.fVar36) <= (f.param_2))) != 0) { return 1198 } else { return 1204 }
        case 1206: f.fVar54 = f32(((f.fVar49) / (3.0))); return 24
        case 1207: if ((b((f.bVar2) == (f.bVar4))) != 0) { return 1206 } else { return 24 }
        case 1208: f.fVar54 = f32(((((f.fVar49) / (3.0))) * (0.5))); return 1207
        case 1209: f.fVar49 = f32(((((((((f.fVar36) * (3.0))) - (f.param_6))) - (f.param_16))) - (f.param_2))); return 1208
        case 1210: f.bVar2 = b((b((((f.param_14) &+ ((0 &- (0x360))))) < (0))) != 0); return 1209
        case 1211: f.bVar4 = b((b(sBorrow4(f.param_14, 0x360))) != 0); return 1210
        case 1212: f.bVar2 = b((b(((b((f.param_16) < (f.param_3))) != 0) && ((b((((f.param_14) &+ ((0 &- (0x360))))) < (0))) != 0))) != 0); return 1208
        case 1213: f.bVar4 = b((b(((b((f.param_16) < (f.param_3))) != 0) && ((b(sBorrow4(f.param_14, 0x360))) != 0))) != 0); return 1212
        case 1214: f.fVar49 = f32(((((((((f.fVar36) * (3.0))) - (f.param_3))) - (f.param_2))) - (f.param_16))); return 1213
        case 1215: if ((b((f.fVar36) <= (f.param_3))) != 0) { return 1211 } else { return 1214 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep38(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1216: return 20
        case 1217: f.iVar1 = ((f.param_14) &+ ((0 &- (0x360)))); return 1216
        case 1218: f.bVar2 = b((b(sBorrow4(f.param_14, 0x360))) != 0); return 1217
        case 1219: f.fVar49 = f32(((f32((f32((f.fVar51) - (f.param_6))) - (f.param_16))) * (0.5))); return 1218
        case 1220: if ((b((f.fVar36) <= (f.param_2))) != 0) { return 1219 } else { return 1215 }
        case 1221: if ((b(((b(((b((0.5) <= (f.fVar58))) != 0) || ((b((f.param_16) <= (1.0))) != 0))) != 0) || ((b((f.param_13) <= (f.fVar18))) != 0))) != 0) { return 1205 } else { return 1220 }
        case 1222: f.fVar54 = f32(((f.fVar54) * (0.5))); return 24
        case 1223: if ((b((DAT_0012f058) < (f.fVar10))) != 0) { return 1222 } else { return 24 }
        case 1224: f.fVar54 = f32(((f32((f32((f.fVar51) - (f.param_8))) - (f.param_5))) * (0.5))); return 1223
        case 1225: f.fVar54 = f32(((f32((f32((f.fVar51) - (f.param_8))) - (f.param_5))) * (0.5))); return 24
        case 1226: f.fVar54 = f32(((((((((((f.fVar36) * (3.0))) - (f.param_8))) - (f.param_5))) - (f.param_3))) / (3.0))); return 24
        case 1227: if ((b((f.param_5) <= (f.param_3))) != 0) { return 15 } else { return 1226 }
        case 1228: if ((b((f.param_14) < (0x480))) != 0) { return 1224 } else { return 1227 }
        case 1229: if ((b(((b(((b((0.5) <= (f32((f.param_5) - (f.fVar36))))) != 0) || ((b((f.param_13) <= (f.fVar29))) != 0))) != 0) || ((b(((b((f.param_6) <= (f.param_8))) != 0) || ((b((0.5) <= (f.fVar41))) != 0))) != 0))) != 0) { return 1221 } else { return 1228 }
        case 1230: f.fVar54 = f32(f.fVar49); return 24
        case 1231: if ((b(((f.bVar4) != 0) || ((b((f.bVar2) != (f.bVar6))) != 0))) != 0) { return 1230 } else { return 24 }
        case 1232: f.fVar54 = f32(((f.fVar49) * (0.5))); return 1231
        case 1233: f.bVar6 = b((0) != 0); return 1232
        case 1234: f.bVar4 = b((b((f.fVar13) == (0.5))) != 0); return 1233
        case 1235: f.bVar2 = b((b((f.fVar13) < (0.5))) != 0); return 1234
        case 1236: if ((b(!((b(((f.fVar13)).isNaN)) != 0))) != 0) { return 1235 } else { return 1232 }
        case 1237: f.bVar6 = b((1) != 0); return 1236
        case 1238: f.bVar4 = b((0) != 0); return 1237
        case 1239: f.bVar2 = b((0) != 0); return 1238
        case 1240: if ((b((f.param_14) < (0x480))) != 0) { return 1239 } else { return 1232 }
        case 1241: f.bVar6 = b((0) != 0); return 1240
        case 1242: f.bVar4 = b((1) != 0); return 1241
        case 1243: f.bVar2 = b((0) != 0); return 1242
        case 1244: f.fVar49 = f32(((f32((f32((f.fVar51) - (f.param_7))) - (f.param_4))) * (0.5))); return 1243
        case 1245: if ((b(((b(((b((f.param_6) <= (f.param_7))) != 0) || ((b(((b(((b((0.5) <= (f.fVar37))) != 0) || ((b((f.param_13) <= (f.fVar56))) != 0))) != 0) || ((b((f.param_8) <= (f.param_7))) != 0))) != 0))) != 0) || ((b((0.5) <= (f.fVar34))) != 0))) != 0) { return 1229 } else { return 1244 }
        case 1246: f.fVar54 = f32(((f.fVar49) * (0.5))); return 24
        case 1247: f.fVar49 = f32(f32((f32((f.fVar51) - (f.param_6))) - (f.param_3))); return 16
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep39(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1248: if ((b(((b((f.param_6) <= (3.9))) != 0) || ((b(((b((f.fVar40) <= (0.0))) != 0) || ((b((0.0) <= (f.fVar52))) != 0))) != 0))) != 0) { return 1247 } else { return 16 }
        case 1249: f.fVar54 = f32(f.fVar49); return 24
        case 1250: if ((b((0x47f) < (f.param_14))) != 0) { return 1249 } else { return 24 }
        case 1251: f.fVar54 = f32(((f.fVar49) * (0.5))); return 1250
        case 1252: f.fVar49 = f32(((((((((((f.fVar36) * (3.0))) - (f.param_16))) - (f.param_6))) - (f.param_3))) / (3.0))); return 1251
        case 1253: if ((b(((b((f.param_3) <= (f.param_16))) != 0) || ((b((f.param_16) <= (1.0))) != 0))) != 0) { return 1248 } else { return 1252 }
        case 1254: f.fVar54 = f32(((f.fVar49) * (0.5))); return 24
        case 1255: f.fVar49 = f32(f32((f32((f.fVar51) - (f.param_8))) - (f.param_5))); return 1254
        case 1256: f.fVar49 = f32(((f32((f32((f.fVar51) - (f.param_8))) - (f.param_5))) * (0.5))); return 1254
        case 1257: if ((b(((b((0x47f) < (f.param_14))) != 0) || ((b((f.fVar10) <= (0.3))) != 0))) != 0) { return 1255 } else { return 1256 }
        case 1258: if ((b(((b((f.param_16) <= (f.param_5))) != 0) || ((b(((b(((b((f.param_13) <= (f.fVar29))) != 0) || ((b((f.param_3) <= (f.param_5))) != 0))) != 0) || ((b((0.5) <= (f.fVar41))) != 0))) != 0))) != 0) { return 1253 } else { return 1257 }
        case 1259: f.fVar54 = f32(((f32((f32((f.fVar51) - (f.param_6))) - (f.param_3))) * (0.5))); return 24
        case 1260: return 19
        case 1261: f.fVar49 = f32(((((((f.fVar36) * (3.0))) - (f.param_6))) - (f.param_3))); return 1260
        case 1262: if ((b(((b((f.param_16) < (f.param_3))) != 0) && ((b((1.0) < (f.param_16))) != 0))) != 0) { return 1261 } else { return 17 }
        case 1263: f.fVar54 = f32(((f.fVar54) * (0.5))); return 24
        case 1264: if ((b((0.5) <= (f32((f.param_6) - (f.param_8))))) != 0) { return 18 } else { return 24 }
        case 1265: f.fVar54 = f32(((f32((f32((f.fVar51) - (f.param_8))) - (f.param_5))) * (0.5))); return 1264
        case 1266: return 15
        case 1267: if ((b((0x47f) < (f.param_14))) != 0) { return 1266 } else { return 1265 }
        case 1268: f.fVar54 = f32(f.fVar49); return 24
        case 1269: if ((b((b((f.iVar1) < (0))) == (f.bVar2))) != 0) { return 1268 } else { return 24 }
        case 1270: f.fVar54 = f32(((f.fVar49) * (0.5))); return 1269
        case 1271: f.iVar1 = ((f.param_14) &+ ((0 &- (0x480)))); return 20
        case 1272: f.bVar2 = b((b(sBorrow4(f.param_14, 0x480))) != 0); return 1271
        case 1273: f.fVar49 = f32(((f32((f.fVar49) - (f.param_16))) / (3.0))); return 1272
        case 1274: f.fVar49 = f32(((((((f.fVar36) * (3.0))) - (f.param_8))) - (f.param_5))); return 19
        case 1275: if ((b(((b((f.param_5) <= (f.param_16))) != 0) || ((b((f.param_16) <= (1.0))) != 0))) != 0) { return 1267 } else { return 1274 }
        case 1276: if ((b(((b((f.param_13) <= (f.fVar29))) != 0) || ((b(((b((f.param_4) <= (f.param_5))) != 0) || ((b((0.5) <= (f.fVar41))) != 0))) != 0))) != 0) { return 1262 } else { return 1275 }
        case 1277: f.fVar54 = f32(((f.fVar54) * (0.6))); return 24
        case 1278: if ((b((f.param_14) < (0x360))) != 0) { return 1277 } else { return 24 }
        case 1279: f.fVar54 = f32(((f32((f32((f.fVar51) - (f.param_10))) - (f.param_7))) * (0.5))); return 1278
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep40(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1280: f.fVar54 = f32(((((((((((f.fVar36) * (3.0))) - (f.param_6))) - (f.param_3))) - (f.param_16))) / (3.0))); return 24
        case 1281: return 17
        case 1282: if ((b(((b((f.param_3) <= (f.param_16))) != 0) || ((b((f.param_16) <= (0.0))) != 0))) != 0) { return 1281 } else { return 1280 }
        case 1283: if ((b((f.fVar55) < (0.5))) != 0) { return 1279 } else { return 1282 }
        case 1284: f.fVar54 = f32(((f.fVar49) * (0.5))); return 24
        case 1285: f.fVar54 = f32(((f.fVar49) * (0.75))); return 24
        case 1286: if ((b((0.6) <= (f.fVar13))) != 0) { return 1284 } else { return 1285 }
        case 1287: f.fVar49 = f32(((f32((f32((f.fVar51) - (f.param_7))) - (f.param_4))) * (0.5))); return 1286
        case 1288: f.fVar54 = f32(((((f32((f32((f.fVar51) - (f.param_7))) - (f.param_4))) * (0.5))) * (0.5))); return 24
        case 1289: f.fVar54 = f32(((((((((((((f.fVar36) * (3.0))) - (f.param_7))) - (f.param_4))) - (f.param_16))) / (3.0))) * (0.5))); return 24
        case 1290: if ((b(((b((f.param_4) <= (f.param_16))) != 0) || ((b((f.param_16) <= (1.0))) != 0))) != 0) { return 21 } else { return 1289 }
        case 1291: return 22
        case 1292: if ((b(((b((0x35f) < (f.param_14))) != 0) || ((b((f32((f.param_6) - (f.param_7))) <= (DAT_0012ef38))) != 0))) != 0) { return 1291 } else { return 1290 }
        case 1293: if ((b((DAT_0012eef8) < (f32((f.param_6) - (f.param_7))))) != 0) { return 1287 } else { return 1292 }
        case 1294: f.fVar54 = f32(((f32((f32((f.fVar51) - (f.param_7))) - (f.param_4))) * (0.5))); return 24
        case 1295: f.fVar54 = f32(((f32((f.fVar49) - (f.param_16))) / (3.0))); return 24
        case 1296: f.fVar49 = f32(((((((f.fVar36) * (3.0))) - (f.param_7))) - (f.param_4))); return 23
        case 1297: if ((b(((b((f.param_4) <= (f.param_16))) != 0) || ((b((f.param_16) <= (1.0))) != 0))) != 0) { return 1294 } else { return 1296 }
        case 1298: if ((b((f.param_14) < (0x480))) != 0) { return 1293 } else { return 22 }
        case 1299: if ((b(((b((f.param_13) <= (f.fVar56))) != 0) || ((b((0.5) <= (f.fVar37))) != 0))) != 0) { return 1283 } else { return 1298 }
        case 1300: if ((b(((b((f.param_5) <= (f.param_4))) != 0) || ((b((f.param_6) <= (f.param_7))) != 0))) != 0) { return 1276 } else { return 1299 }
        case 1301: if ((b(((b((0.5) <= (f.fVar34))) != 0) || ((b(((b((f.param_3) <= (f.param_4))) != 0) && ((b((f.param_6) <= (f.param_7))) != 0))) != 0))) != 0) { return 1258 } else { return 1300 }
        case 1302: if ((b(((b((f.param_13) <= (f32((f.param_6) - (f.param_3))))) != 0) || ((b((0.5) <= (f.fVar52))) != 0))) != 0) { return 1245 } else { return 1301 }
        case 1303: if ((b((0.5) <= (f.fVar40))) != 0) { return 1197 } else { return 1302 }
        case 1304: f.fVar30 = f32(f.param_2); return 1303
        case 1305: f.fVar55 = f32(f32((f.param_10) - (f.fVar36))); return 1304
        case 1306: f.fVar51 = f32(f32((f.fVar36) + (f.fVar36))); return 1305
        case 1307: f.fVar29 = f32(f32((f.param_8) - (f.param_5))); return 1306
        case 1308: f.fVar41 = f32(f32((f.param_8) - (f.fVar36))); return 1307
        case 1309: f.fVar37 = f32(f32((f.param_4) - (f.fVar36))); return 1308
        case 1310: f.fVar56 = f32(f32((f.param_7) - (f.param_4))); return 1309
        case 1311: f.fVar34 = f32(f32((f.param_7) - (f.fVar36))); return 1310
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep41(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1312: f.fVar52 = f32(f32((f.param_3) - (f.fVar36))); return 1311
        case 1313: f.fVar40 = f32(f32((f.param_6) - (f.fVar36))); return 1312
        case 1314: return 24
        case 1315: if ((b(((b(((b((5.5) < (f.fVar36))) != 0) && ((b(((b((1.5) < (f32((f.fVar36) - (f.param_5))))) != 0) || ((b(((b((1.5) < (f.fVar49))) != 0) || ((b((1.5) < (f.fVar43))) != 0))) != 0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar58 = f32(f32((f.param_16) - (f.fVar36))); return f32(f32((f.param_16) - (f.fVar36))) })(); return b(((b((f.param_16) < (0.0))) != 0) && ((b((2.0) < (f.fVar58))) != 0)) })()) != 0))) != 0) { return 1314 } else { return 1313 }
        case 1316: f.fVar10 = f32(f32((f.param_3) - (f.param_5))); return 1315
        case 1317: f.fVar54 = f32(0.0); return 1316
        case 1318: f.fVar43 = f32(f32((f.fVar36) - (f.param_4))); return 1317
        case 1319: f.fVar49 = f32(f32((f.fVar36) - (f.param_3))); return 1318
        case 1320: f.fVar36 = f32(((f32((f.fVar49) + (f.param_31))) * (0.5))); return 1319
        case 1321: return 4
        case 1322: if ((b(((b(((b((f.dVar48) <= (4.1))) != 0) || ((b(((b(((b(((b(((b((4.5) <= (f.param_3))) != 0) && ((b((4.5) <= (f.param_4))) != 0))) != 0) && ((b((4.5) <= (f.param_5))) != 0))) != 0) || ((b((f.dVar31) <= (4.1))) != 0))) != 0) || ((b(((b((f.fVar28) <= (1.0))) != 0) && ((b(((b((f.fVar27) <= (1.0))) != 0) && ((b((f.fVar23) <= (1.0))) != 0))) != 0))) != 0))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.param_31); return f32(f.param_31) })(); return b(((b((8.5) < (f.param_22))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.param_31); return f32(f.param_31) })(); return b(((b((2.0) < (f.fVar22))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.param_31); return f32(f.param_31) })(); return b((8.5) < (f.param_23)) })()) != 0)) })()) != 0)) })()) != 0))) != 0) { return 1321 } else { return 1319 }
        case 1323: if ((b(((b(((b((f.dVar48) <= (4.1))) != 0) || ((b((f.dVar31) <= (4.1))) != 0))) != 0) || ((b(((b((DAT_0012f050) <= (f.dVar46))) != 0) && ((b(((b((DAT_0012f050) <= (f.dVar53))) != 0) && ((b((DAT_0012f050) <= (f.dVar38))) != 0))) != 0))) != 0))) != 0) { return 1322 } else { return 1319 }
        case 1324: if ((b((0.5) <= (f.fVar26))) != 0) { return 4 } else { return 1323 }
        case 1325: f.fVar36 = f32(f.param_31); return 1319
        case 1326: if ((b((f.dVar31) < (DAT_0012f030))) != 0) { return 1325 } else { return 1319 }
        case 1327: f.fVar36 = f32(f.fVar49); return 1319
        case 1328: if ((f.bVar2) != 0) { return 1327 } else { return 1319 }
        case 1329: f.fVar36 = f32(f.param_31); return 1328
        case 1330: f.bVar2 = b((b((f.param_5) < (3.5))) != 0); return 1329
        case 1331: if ((b(((b((f.param_31) < (5.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_5)).isNaN)) != 0)) })()) != 0))) != 0) { return 1330 } else { return 1329 }
        case 1332: f.bVar2 = b((1) != 0); return 1331
        case 1333: if ((b(((b((3.5) <= (f.param_3))) != 0) && ((b((3.5) <= (f.param_4))) != 0))) != 0) { return 1332 } else { return 1319 }
        case 1334: if ((b(((b((f.dVar31) < (3.9))) != 0) || ((b((3.9) <= (f.dVar42))) != 0))) != 0) { return 1326 } else { return 1333 }
        case 1335: if ((b(((b(((b((f.param_22) <= (7.0))) != 0) || ((b((54.0) <= (f.param_20))) != 0))) != 0) || ((b(((b((f.param_23) <= (7.0))) != 0) || ((b((f.fVar22) <= (DAT_0012f058))) != 0))) != 0))) != 0) { return 1324 } else { return 1334 }
        case 1336: if ((b(((b((f.param_3) < (f.param_31))) != 0) && ((b(((b(((b((0x870) < (f.param_14))) != 0) && ((b((f.fVar49) < (f.param_31))) != 0))) != 0) && ((b((f.fVar26) < (DAT_0012ee78))) != 0))) != 0))) != 0) { return 1335 } else { return 1319 }
        case 1337: f.fVar36 = f32(f.fVar49); return 1336
        case 1338: f.fVar36 = f32(3.2); return 1319
        case 1339: if ((b(!((f.bVar3) != 0))) != 0) { return 1338 } else { return 1319 }
        case 1340: f.fVar36 = f32(f.fVar49); return 1339
        case 1341: f.bVar3 = b((b((f.param_30) < (48.0))) != 0); return 1340
        case 1342: if ((b(((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar3 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_30)).isNaN)) != 0)) })()) != 0))) != 0) { return 1341 } else { return 1340 }
        case 1343: f.bVar3 = b((0) != 0); return 1342
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep42(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1344: f.bVar6 = b((0) != 0); return 1343
        case 1345: f.bVar4 = b((b((f.param_22) == (9.0))) != 0); return 1344
        case 1346: f.bVar2 = b((b((f.param_22) < (9.0))) != 0); return 1345
        case 1347: if ((b(!((b(((f.param_22)).isNaN)) != 0))) != 0) { return 1346 } else { return 1343 }
        case 1348: f.bVar6 = b((1) != 0); return 1347
        case 1349: f.bVar4 = b((0) != 0); return 1348
        case 1350: f.bVar2 = b((0) != 0); return 1349
        case 1351: if ((b((f.param_23) <= (9.0))) != 0) { return 1350 } else { return 1343 }
        case 1352: f.bVar6 = b((0) != 0); return 1351
        case 1353: f.bVar4 = b((0) != 0); return 1352
        case 1354: f.bVar2 = b((0) != 0); return 1353
        case 1355: if ((b(((b(((b(((b((f.param_16) <= (2.5))) != 0) || ((b((f.fVar22) <= (2.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b(((b((f.param_22) <= (9.0))) != 0) && ((b((f.param_23) <= (9.0))) != 0)) })()) != 0))) != 0) && ((b(((b(((b(((b((f.dVar48) <= (DAT_0012f070))) != 0) || ((b((3.0) <= (f.param_16))) != 0))) != 0) || ((b((48.0) <= (f.param_20))) != 0))) != 0) || ((b(((b((f.param_22) <= (10.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((f.param_23) <= (10.0)) })()) != 0))) != 0))) != 0))) != 0) { return 1354 } else { return 1319 }
        case 1356: if ((b(((b((f.param_20) <= (42.0))) != 0) || ((b((2.8) <= (f.dVar42))) != 0))) != 0) { return 1337 } else { return 1355 }
        case 1357: f.fVar36 = f32(3.2); return 1319
        case 1358: f.fVar36 = f32(3.0); return 1319
        case 1359: if ((b(!((f.bVar2) != 0))) != 0) { return 1358 } else { return 1319 }
        case 1360: f.fVar36 = f32(3.2); return 1359
        case 1361: f.bVar2 = b((b((f.dVar48) < (DAT_0012f068))) != 0); return 1360
        case 1362: if ((b(((b((3.9) <= (f.dVar32))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar48)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012f068)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 1361 } else { return 1360 }
        case 1363: f.bVar2 = b((1) != 0); return 1362
        case 1364: f.fVar36 = f32(2.7); return 1319
        case 1365: if ((b(((b(((b(((b((f.dVar48) <= (DAT_0012f070))) != 0) || ((b((DAT_0012f038) <= (f.dVar48))) != 0))) != 0) || ((b((f.param_22) <= (9.0))) != 0))) != 0) || ((b(((b((f.fVar22) <= (2.0))) != 0) || ((b((f.param_23) <= (9.0))) != 0))) != 0))) != 0) { return 1363 } else { return 1364 }
        case 1366: f.fVar36 = f32(2.8); return 1319
        case 1367: if ((b((f.param_20) <= (42.0))) != 0) { return 1366 } else { return 1319 }
        case 1368: f.fVar36 = f32(3.0); return 1367
        case 1369: if ((b(((b((DAT_0012f070) <= (f.dVar48))) != 0) || ((b(((b(((b((f.dVar48) <= (2.4))) != 0) || ((b((f.dVar32) <= (3.9))) != 0))) != 0) && ((b(((b((f.dVar50) <= (DAT_0012ee80))) != 0) || ((b((f.param_23) <= (7.0))) != 0))) != 0))) != 0))) != 0) { return 1365 } else { return 1368 }
        case 1370: if ((b((72.0) < (f.param_20))) != 0) { return 1357 } else { return 1369 }
        case 1371: if ((b(((b(((b((f.param_20) <= (42.0))) != 0) || ((b((0x23f) < (f.param_14))) != 0))) != 0) || ((b((9.5) <= (f.param_19))) != 0))) != 0) { return 1370 } else { return 1319 }
        case 1372: if ((b(((b(((b((2.9) <= (f.dVar53))) != 0) || ((b((f.fVar49) < (3.0))) != 0))) != 0) || ((b(((b(((b((DAT_0012f068) <= (f.dVar46))) != 0) && ((b((DAT_0012f068) <= (f.dVar38))) != 0))) != 0) || ((b(((({ () -> Int32 in _ = ({ () -> Double in f.dVar50 = f.fVar22; return f.fVar22 })(); return b(((b((DAT_0012f038) <= (f.dVar48))) != 0) && ((b(((b((3.3) <= (f.dVar48))) != 0) || ((b((f.dVar50) <= (DAT_0012ee80))) != 0))) != 0)) })()) != 0) || ((b(((b((f.dVar50) <= (0.85))) != 0) || ((b((f.param_23) <= (6.5))) != 0))) != 0))) != 0))) != 0))) != 0) { return 1356 } else { return 1371 }
        case 1373: if ((b(((b(((b(((b(((b((f.fVar49) <= (3.5))) != 0) || ((b(((b(((b((2.9) <= (f.dVar46))) != 0) && ((b((2.9) <= (f.dVar53))) != 0))) != 0) && ((b((2.9) <= (f.dVar38))) != 0))) != 0))) != 0) || ((b(((b(((b((f.param_19) <= (10.0))) != 0) || ((b((45.0) <= (f.param_20))) != 0))) != 0) || ((b((f.param_22) <= (7.0))) != 0))) != 0))) != 0) || ((b((f.param_23) <= (7.0))) != 0))) != 0) || ((b(((b(((b((f.fVar12) <= (DAT_0012f058))) != 0) && ((b((abs(f32((f.param_5) - (f.param_3)))) <= (DAT_0012f058))) != 0))) != 0) && ((b((f.fVar25) <= (DAT_0012f058))) != 0))) != 0))) != 0) { return 1372 } else { return 1319 }
        case 1374: return 7
        case 1375: f.dVar42 = ((f.dVar31) + (3.5)); return 1374
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep43(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1376: return 4
        case 1377: if ((b((f.dVar50) < (DAT_0012ef60))) != 0) { return 1376 } else { return 1375 }
        case 1378: if ((b(((b(((b(((b(((b(((b((2.4) <= (f.dVar46))) != 0) && ((b((2.4) <= (f.dVar53))) != 0))) != 0) && ((b((2.4) <= (f.dVar38))) != 0))) != 0) && ((b((f.dVar48) <= (DAT_0012f050))) != 0))) != 0) || ((b(((b((f.param_20) <= (54.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((7.0) <= (f.param_23)) })()) != 0))) != 0))) != 0) && ((b(((b(((b(((b(((b((f.dVar46) <= (3.4))) != 0) && ((b(((b((f.dVar53) <= (3.4))) != 0) && ((b((f.dVar38) <= (3.4))) != 0))) != 0))) != 0) || ((b(((b((f.param_20) <= (84.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((4.5) <= (f.fVar49)) })()) != 0))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(3.5); return f32(3.5) })(); return b((3.5) < (f.param_31)) })()) != 0))) != 0) && ((b((f.dVar31) <= (DAT_0012f078))) != 0))) != 0))) != 0) { return 1377 } else { return 1319 }
        case 1379: return 6
        case 1380: if ((b(((b(((b(((b(((b((3.9) <= (f.dVar48))) != 0) || ((b(((b((f.dVar48) <= (DAT_0012f030))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.param_16); return f32(f.param_16) })(); return b((6.5) <= (f.param_23)) })()) != 0))) != 0))) != 0) && ((b(((b((0.5) <= (f.fVar18))) != 0) || ((b(((b((f.param_20) <= (45.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((DAT_0012f060) <= (f.dVar42)) })()) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.param_16) <= (3.5))) != 0) || ((b(((b((f.param_20) <= (48.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((4.3) <= (f.dVar42)) })()) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b(((b((3.9) <= (f.dVar38))) != 0) || ((b(((b(((b(((b((3.9) <= (f.dVar53))) != 0) || ((b((3.9) <= (f.dVar46))) != 0))) != 0) || ((b((DAT_0012f040) <= (f.dVar59))) != 0))) != 0) || ((b(((b((f.param_20) <= (60.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((DAT_0012f058) <= (f32((f.fVar49) - (f.param_16)))) })()) != 0))) != 0))) != 0))) != 0) && ((b(((b((3.9) <= (f.dVar38))) != 0) || ((b(((b(((b(((b((3.9) <= (f.dVar53))) != 0) || ((b((3.9) <= (f.dVar46))) != 0))) != 0) || ((b(((b((f.param_20) <= (60.0))) != 0) || ((b(((b(((b((1.2) <= (f.dVar50))) != 0) || ((b((3.5) < (f.fVar49))) != 0))) != 0) || ((b((11.0) <= (f.param_19))) != 0))) != 0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((DAT_0012f058) <= (f32((f.fVar49) - (f.param_16)))) })()) != 0))) != 0))) != 0))) != 0) && ((b(((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(3.2); return f32(3.2) })(); return b(((b((4.3) <= (f.dVar42))) != 0) && ((b((3.5) < (f.param_16))) != 0)) })()) != 0) && ((b(((b((48.0) < (f.param_20))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar59 = DAT_0012f030; return DAT_0012f030 })(); _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((0.6) <= (f.dVar50)) })()) != 0))) != 0))) != 0))) != 0))) != 0) { return 1379 } else { return 1319 }
        case 1381: f.fVar36 = f32(3.5); return 1319
        case 1382: if ((f.bVar2) != 0) { return 1381 } else { return 1319 }
        case 1383: f.fVar36 = f32(f.fVar49); return 1382
        case 1384: f.bVar2 = b((b((f.dVar48) < (DAT_0012f030))) != 0); return 1383
        case 1385: if ((b(((b((DAT_0012f010) < (f.dVar50))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar48)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012f030)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 1384 } else { return 1383 }
        case 1386: f.bVar2 = b((0) != 0); return 1385
        case 1387: if ((b(((b((0.35) <= (f.dVar59))) != 0) || ((b(((b((2.8) < (f.dVar48))) != 0) && ((b((1.5) < (f.fVar22))) != 0))) != 0))) != 0) { return 1380 } else { return 1386 }
        case 1388: if ((b(((b(((b((0.25) < (f.fVar18))) != 0) && ((b((f.dVar59) <= (0.35))) != 0))) != 0) || ((b(((b((f.param_16) < (3.5))) != 0) && ((b((f.param_19) < (10.0))) != 0))) != 0))) != 0) { return 1378 } else { return 1387 }
        case 1389: f.dVar59 = f.fVar18; return 1388
        case 1390: if ((b(((b(((b(((b((f.dVar42) <= (3.4))) != 0) || ((b(((b(((b(((b((f.fVar23) <= (0.6))) != 0) && ((b((f.fVar24) <= (0.6))) != 0))) != 0) || ((b(((b((3.3) <= (f.dVar46))) != 0) && ((b(((b((3.3) <= (f.dVar53))) != 0) && ((b((3.3) <= (f.dVar38))) != 0))) != 0))) != 0))) != 0) && ((b(((b((DAT_0012f060) <= (f.dVar46))) != 0) || ((b(((b((DAT_0012f060) <= (f.dVar53))) != 0) || ((b((DAT_0012f060) <= (f.dVar38))) != 0))) != 0))) != 0))) != 0))) != 0) || ((b(((b((DAT_0012f048) <= (f.dVar48))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar50 = f.fVar22; return f.fVar22 })(); return b(((b((f.dVar50) <= (DAT_0012f010))) != 0) && ((b((39.0) <= (f.param_20))) != 0)) })()) != 0))) != 0))) != 0) || ((b(((b((f.param_22) < (6.0))) != 0) && ((b((f.param_23) < (6.0))) != 0))) != 0))) != 0) { return 1373 } else { return 1389 }
        case 1391: f.fVar36 = f32(2.8); return 1319
        case 1392: return 5
        case 1393: if ((b((f.param_19) < (10.0))) != 0) { return 1392 } else { return 1391 }
        case 1394: return 6
        case 1395: f.dVar59 = 2.5; return 1394
        case 1396: if ((b(((b((10.0) <= (f.param_19))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((3.5) < (f.fVar49)) })()) != 0))) != 0) { return 1395 } else { return 1319 }
        case 1397: if ((b(((b((f.param_20) <= (38.0))) != 0) || ((b((48.0) <= (f.param_20))) != 0))) != 0) { return 1393 } else { return 1396 }
        case 1398: f.fVar36 = f32(f.fVar49); return 1319
        case 1399: if ((b(((f.bVar4) != 0) || ((b((f.bVar2) != (f.bVar6))) != 0))) != 0) { return 1398 } else { return 1319 }
        case 1400: f.fVar36 = f32(3.2); return 1399
        case 1401: f.bVar6 = b((0) != 0); return 1400
        case 1402: f.bVar4 = b((b((f.param_20) == (42.0))) != 0); return 1401
        case 1403: f.bVar2 = b((b((f.param_20) < (42.0))) != 0); return 1402
        case 1404: if ((b(!((b(((f.param_20)).isNaN)) != 0))) != 0) { return 1403 } else { return 1400 }
        case 1405: f.bVar6 = b((1) != 0); return 1404
        case 1406: f.bVar4 = b((0) != 0); return 1405
        case 1407: f.bVar2 = b((0) != 0); return 1406
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep44(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1408: if ((b((f.fVar49) < (3.0))) != 0) { return 1407 } else { return 1400 }
        case 1409: f.bVar6 = b((0) != 0); return 1408
        case 1410: f.bVar4 = b((1) != 0); return 1409
        case 1411: f.bVar2 = b((0) != 0); return 1410
        case 1412: f.fVar36 = f32(f32(((f.dVar42) * (0.5)))); return 1319
        case 1413: f.dVar42 = ((f.dVar42) + (f.dVar59)); return 7
        case 1414: f.dVar59 = 2.8; return 6
        case 1415: if ((b((f.fVar49) < (3.5))) != 0) { return 1411 } else { return 5 }
        case 1416: if ((b(((b((f.dVar48) <= (DAT_0012ee90))) != 0) || ((b((10.0) <= (f.param_19))) != 0))) != 0) { return 1397 } else { return 1415 }
        case 1417: if ((b(((b(((b((2.4) <= (f.dVar48))) != 0) || ((b(((b(((b((72.0) <= (f.param_20))) != 0) || ((b((f.param_22) <= (7.0))) != 0))) != 0) || ((b((f.fVar22) <= (DAT_0012ef60))) != 0))) != 0))) != 0) || ((b(((b((f.param_23) <= (7.0))) != 0) || ((b((f.fVar49) <= (2.5))) != 0))) != 0))) != 0) { return 1390 } else { return 1416 }
        case 1418: f.fVar36 = f32(3.5); return 1319
        case 1419: if ((b(((f.bVar6) != 0) || ((b((f.bVar4) != (f.bVar3))) != 0))) != 0) { return 1418 } else { return 1319 }
        case 1420: f.fVar36 = f32(f.param_16); return 1419
        case 1421: f.bVar3 = b((0) != 0); return 1420
        case 1422: f.bVar6 = b((b((f.param_5) == (3.5))) != 0); return 1421
        case 1423: f.bVar4 = b((b((f.param_5) < (3.5))) != 0); return 1422
        case 1424: if ((b(!((b(((f.param_5)).isNaN)) != 0))) != 0) { return 1423 } else { return 1420 }
        case 1425: f.bVar3 = b((1) != 0); return 1424
        case 1426: f.bVar6 = b((0) != 0); return 1425
        case 1427: f.bVar4 = b((0) != 0); return 1426
        case 1428: if ((b(((b(!((f.bVar5) != 0))) != 0) && ((b((f.bVar2) == (f.bVar7))) != 0))) != 0) { return 1427 } else { return 1420 }
        case 1429: f.bVar3 = b((0) != 0); return 1428
        case 1430: f.bVar6 = b((1) != 0); return 1429
        case 1431: f.bVar4 = b((0) != 0); return 1430
        case 1432: f.bVar7 = b((0) != 0); return 1431
        case 1433: f.bVar5 = b((b((f.param_4) == (3.5))) != 0); return 1432
        case 1434: f.bVar2 = b((b((f.param_4) < (3.5))) != 0); return 1433
        case 1435: if ((b(!((b(((f.param_4)).isNaN)) != 0))) != 0) { return 1434 } else { return 1431 }
        case 1436: f.bVar7 = b((1) != 0); return 1435
        case 1437: f.bVar5 = b((0) != 0); return 1436
        case 1438: f.bVar2 = b((0) != 0); return 1437
        case 1439: if ((b(((b(!((f.bVar6) != 0))) != 0) && ((b((f.bVar4) == (f.bVar3))) != 0))) != 0) { return 1438 } else { return 1431 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep45(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1440: f.bVar7 = b((0) != 0); return 1439
        case 1441: f.bVar5 = b((1) != 0); return 1440
        case 1442: f.bVar2 = b((0) != 0); return 1441
        case 1443: f.bVar3 = b((0) != 0); return 1442
        case 1444: f.bVar6 = b((b((f.param_3) == (3.5))) != 0); return 1443
        case 1445: f.bVar4 = b((b((f.param_3) < (3.5))) != 0); return 1444
        case 1446: if ((b(!((b(((f.param_3)).isNaN)) != 0))) != 0) { return 1445 } else { return 1442 }
        case 1447: f.bVar3 = b((1) != 0); return 1446
        case 1448: f.bVar6 = b((0) != 0); return 1447
        case 1449: f.bVar4 = b((0) != 0); return 1448
        case 1450: if ((f.bVar2) != 0) { return 1449 } else { return 1442 }
        case 1451: f.bVar3 = b((0) != 0); return 1450
        case 1452: f.bVar6 = b((1) != 0); return 1451
        case 1453: f.bVar4 = b((0) != 0); return 1452
        case 1454: f.bVar2 = b((b((f.param_16) < (4.5))) != 0); return 1453
        case 1455: if ((b(((b((3.5) < (f.param_16))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar2 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_16)).isNaN)) != 0)) })()) != 0))) != 0) { return 1454 } else { return 1453 }
        case 1456: f.bVar2 = b((0) != 0); return 1455
        case 1457: if ((b(((b((4.0) <= (f.param_16))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.param_16); return f32(f.param_16) })(); return b((f.param_16) <= (3.5)) })()) != 0))) != 0) { return 1456 } else { return 1319 }
        case 1458: f.fVar36 = f32(4.2); return 1319
        case 1459: if ((b(((b(((b(((b((f.param_5) <= (3.5))) != 0) || ((b((f.param_4) <= (3.5))) != 0))) != 0) || ((b((f.param_3) <= (3.5))) != 0))) != 0) || ((b((0.25) <= (f.fVar18))) != 0))) != 0) { return 1457 } else { return 1458 }
        case 1460: if ((b(((b(((b(((b(((b(((b((f.dVar46) <= (2.9))) != 0) || ((b((f.dVar53) <= (2.9))) != 0))) != 0) || ((b((f.dVar38) <= (2.9))) != 0))) != 0) || ((b((7.5) <= (f.param_22))) != 0))) != 0) && ((b(((b(((b((f.dVar46) <= (3.3))) != 0) || ((b((f.dVar53) <= (3.3))) != 0))) != 0) || ((b((f.dVar38) <= (3.3))) != 0))) != 0))) != 0) || ((b(((b((f.param_20) <= (42.0))) != 0) || ((b((3.9) <= (f.dVar42))) != 0))) != 0))) != 0) { return 1417 } else { return 1459 }
        case 1461: f.dVar42 = f.fVar49; return 1460
        case 1462: f.fVar36 = f32(4.2); return 1319
        case 1463: if ((b((0.6) <= (f.fVar22))) != 0) { return 1462 } else { return 1319 }
        case 1464: f.fVar36 = f32(4.7); return 1463
        case 1465: if ((b(((b(((b(((b(((b((DAT_0012f048) <= (f.dVar42))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((f.fVar22) <= (2.0)) })()) != 0))) != 0) && ((b(((b((DAT_0012f048) <= (f.dVar42))) != 0) || ((b(((b(((b((f.fVar22) <= (0.85))) != 0) || ((b((10.0) <= (f.param_19))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((f.param_23) <= (6.5)) })()) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b((54.0) <= (f.param_20))) != 0) || ((b((5.0) <= (f.param_16))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.param_16); return f32(f.param_16) })(); return b((f.dVar42) <= (3.9)) })()) != 0))) != 0))) != 0) && ((b(((b(((b((0x23f) < (f.param_14))) != 0) || ((b((f.param_22) <= (8.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar36 = f32(f.fVar49); return f32(f.fVar49) })(); return b((f.param_23) <= (8.0)) })()) != 0))) != 0))) != 0) { return 1464 } else { return 1319 }
        case 1466: f.dVar42 = f.param_16; return 1465
        case 1467: if ((b(((b(((b((f.dVar46) <= (DAT_0012f060))) != 0) || ((b((f.dVar53) <= (DAT_0012f060))) != 0))) != 0) || ((b(((b((f.dVar38) <= (DAT_0012f060))) != 0) || ((b(((b(((b((f.param_20) <= (54.0))) != 0) && ((b(((b((f.param_16) <= (DAT_0012f060))) != 0) || ((b((f.param_20) <= (42.0))) != 0))) != 0))) != 0) || ((b((4.0) <= (f.fVar49))) != 0))) != 0))) != 0))) != 0) { return 1461 } else { return 1466 }
        case 1468: f.fVar28 = f32(abs(f32((f.param_3) - (f.param_4)))); return 1467
        case 1469: f.dVar32 = f.param_18; return 1468
        case 1470: f.fVar27 = f32(abs(f32((f.param_3) - (f.param_5)))); return 1469
        case 1471: f.dVar31 = f.param_31; return 1470
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep46(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1472: f.fVar26 = f32(f32((f.param_31) - (f.param_16))); return 1471
        case 1473: f.fVar25 = f32(abs(f32((f.param_5) - (f.param_4)))); return 1472
        case 1474: f.fVar24 = f32(f32((f.param_4) - (f.param_3))); return 1473
        case 1475: f.fVar23 = f32(abs(f32((f.param_4) - (f.param_5)))); return 1474
        case 1476: f.fVar49 = f32(2.7); return 1475
        case 1477: if ((b((DAT_0012f038) <= (f.fVar49))) != 0) { return 1476 } else { return 1475 }
        case 1478: f.fVar49 = f32(((f32((f.param_12) + (f.param_16))) * (0.5))); return 1477
        case 1479: if ((b((15.0) < (f.param_21))) != 0) { return 1478 } else { return 1475 }
        case 1480: f.fVar49 = f32(3.0); return 1475
        case 1481: if ((b(((b((f.param_12) <= (3.5))) != 0) || ((b((f.param_12) <= (f.param_16))) != 0))) != 0) { return 1479 } else { return 1480 }
        case 1482: if ((b(((b((f.dVar48) < (DAT_0012f030))) != 0) && ((b(((b(((b(((b((1.5) < (f.fVar17))) != 0) || ((b((1.5) < (f.fVar15))) != 0))) != 0) || ((b((1.5) < (f.fVar16))) != 0))) != 0) && ((b(((b((f.param_4) < (f.param_3))) != 0) || ((b(((b((f.param_5) < (f.param_4))) != 0) && ((b((8.0) < (f.param_22))) != 0))) != 0))) != 0))) != 0))) != 0) { return 1481 } else { return 1475 }
        case 1483: f.fVar49 = f32(f.param_12); return 1475
        case 1484: if ((b(((f.bVar5) != 0) || ((b((f.bVar3) != (f.bVar7))) != 0))) != 0) { return 1483 } else { return 1475 }
        case 1485: f.bVar7 = b((0) != 0); return 1484
        case 1486: f.bVar5 = b((b((f.param_3) == (6.0))) != 0); return 1485
        case 1487: f.bVar3 = b((b((f.param_3) < (6.0))) != 0); return 1486
        case 1488: if ((b(!((b(((f.param_3)).isNaN)) != 0))) != 0) { return 1487 } else { return 1484 }
        case 1489: f.bVar7 = b((1) != 0); return 1488
        case 1490: f.bVar5 = b((0) != 0); return 1489
        case 1491: f.bVar3 = b((0) != 0); return 1490
        case 1492: if ((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) { return 1491 } else { return 1484 }
        case 1493: f.bVar7 = b((0) != 0); return 1492
        case 1494: f.bVar5 = b((1) != 0); return 1493
        case 1495: f.bVar3 = b((0) != 0); return 1494
        case 1496: f.bVar6 = b((0) != 0); return 1495
        case 1497: f.bVar4 = b((b((f.param_4) == (6.0))) != 0); return 1496
        case 1498: f.bVar2 = b((b((f.param_4) < (6.0))) != 0); return 1497
        case 1499: if ((b(!((b(((f.param_4)).isNaN)) != 0))) != 0) { return 1498 } else { return 1495 }
        case 1500: f.bVar6 = b((1) != 0); return 1499
        case 1501: f.bVar4 = b((0) != 0); return 1500
        case 1502: f.bVar2 = b((0) != 0); return 1501
        case 1503: if ((b((6.0) < (f.param_5))) != 0) { return 1502 } else { return 1495 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep47(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1504: f.bVar6 = b((0) != 0); return 1503
        case 1505: f.bVar4 = b((1) != 0); return 1504
        case 1506: f.bVar2 = b((0) != 0); return 1505
        case 1507: f.fVar49 = f32(f.fVar23); return 1475
        case 1508: if ((b(!((f.bVar3) != 0))) != 0) { return 1507 } else { return 1475 }
        case 1509: f.fVar49 = f32(2.7); return 1508
        case 1510: f.bVar3 = b((b((f.param_16) < (DAT_0012f038))) != 0); return 1509
        case 1511: if ((b(((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar3 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.param_16)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012f038)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 1510 } else { return 1509 }
        case 1512: f.bVar3 = b((0) != 0); return 1511
        case 1513: f.bVar6 = b((0) != 0); return 1512
        case 1514: f.bVar4 = b((b((f.param_21) == (15.0))) != 0); return 1513
        case 1515: f.bVar2 = b((b((f.param_21) < (15.0))) != 0); return 1514
        case 1516: if ((b(!((b(((f.param_21)).isNaN)) != 0))) != 0) { return 1515 } else { return 1512 }
        case 1517: f.bVar6 = b((1) != 0); return 1516
        case 1518: f.bVar4 = b((0) != 0); return 1517
        case 1519: f.bVar2 = b((0) != 0); return 1518
        case 1520: if ((b((f32((f.param_24) + (f.param_25))) < (0.0))) != 0) { return 1519 } else { return 1512 }
        case 1521: f.bVar6 = b((0) != 0); return 1520
        case 1522: f.bVar4 = b((1) != 0); return 1521
        case 1523: f.bVar2 = b((0) != 0); return 1522
        case 1524: return 3
        case 1525: if ((b(((b((f.param_26) < (1))) != 0) && ((b(((b(((b((60.0) < (f.param_20))) != 0) && ((b((f.param_16) < (f.fVar23))) != 0))) != 0) && ((b((3.0) < (f.fVar23))) != 0))) != 0))) != 0) { return 1524 } else { return 1523 }
        case 1526: if ((b(((b((f.fVar39) <= (0.5))) != 0) || ((b((f32((f.param_5) - (f.param_3))) <= (0.5))) != 0))) != 0) { return 1525 } else { return 1475 }
        case 1527: if ((b((abs(f32((f.fVar12) - (f.fVar39)))) <= (0.5))) != 0) { return 1506 } else { return 1526 }
        case 1528: f.fVar49 = f32(f.fVar23); return 1475
        case 1529: if ((b(((f.bVar4) != 0) || ((b((f.bVar2) != (f.bVar6))) != 0))) != 0) { return 1528 } else { return 1475 }
        case 1530: f.fVar49 = f32(2.8); return 1529
        case 1531: f.bVar6 = b((0) != 0); return 1530
        case 1532: f.bVar4 = b((b((f.dVar46) == (2.8))) != 0); return 1531
        case 1533: f.bVar2 = b((b((f.dVar46) < (2.8))) != 0); return 1532
        case 1534: if ((b(!((b(((f.dVar46)).isNaN)) != 0))) != 0) { return 1533 } else { return 1530 }
        case 1535: f.bVar6 = b((1) != 0); return 1534
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep48(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1536: f.bVar4 = b((0) != 0); return 1535
        case 1537: f.bVar2 = b((0) != 0); return 1536
        case 1538: if ((b(((b(!((f.bVar5) != 0))) != 0) && ((b((f.bVar3) == (f.bVar7))) != 0))) != 0) { return 1537 } else { return 1530 }
        case 1539: f.bVar6 = b((0) != 0); return 1538
        case 1540: f.bVar4 = b((1) != 0); return 1539
        case 1541: f.bVar2 = b((0) != 0); return 1540
        case 1542: f.bVar7 = b((0) != 0); return 1541
        case 1543: f.bVar5 = b((b((f.dVar53) == (2.8))) != 0); return 1542
        case 1544: f.bVar3 = b((b((f.dVar53) < (2.8))) != 0); return 1543
        case 1545: if ((b(!((b(((f.dVar53)).isNaN)) != 0))) != 0) { return 1544 } else { return 1541 }
        case 1546: f.bVar7 = b((1) != 0); return 1545
        case 1547: f.bVar5 = b((0) != 0); return 1546
        case 1548: f.bVar3 = b((0) != 0); return 1547
        case 1549: if ((b(((b(!((f.bVar4) != 0))) != 0) && ((b((f.bVar2) == (f.bVar6))) != 0))) != 0) { return 1548 } else { return 1541 }
        case 1550: f.bVar7 = b((0) != 0); return 1549
        case 1551: f.bVar5 = b((1) != 0); return 1550
        case 1552: f.bVar3 = b((0) != 0); return 1551
        case 1553: f.bVar6 = b((0) != 0); return 1552
        case 1554: f.bVar4 = b((b((f.param_16) == (3.3))) != 0); return 1553
        case 1555: f.bVar2 = b((b((f.param_16) < (3.3))) != 0); return 1554
        case 1556: if ((b(!((b(((f.param_16)).isNaN)) != 0))) != 0) { return 1555 } else { return 1552 }
        case 1557: f.bVar6 = b((1) != 0); return 1556
        case 1558: f.bVar4 = b((0) != 0); return 1557
        case 1559: f.bVar2 = b((0) != 0); return 1558
        case 1560: if ((b((7.5) < (f.param_19))) != 0) { return 1559 } else { return 1552 }
        case 1561: f.bVar6 = b((0) != 0); return 1560
        case 1562: f.bVar4 = b((1) != 0); return 1561
        case 1563: f.bVar2 = b((0) != 0); return 1562
        case 1564: if ((b(((b((72.0) < (f.param_20))) != 0) && ((b(((b(((b((1.2) < (f.fVar16))) != 0) || ((b((1.2) < (f.fVar17))) != 0))) != 0) || ((b((1.2) < (f.fVar15))) != 0))) != 0))) != 0) { return 1563 } else { return 1475 }
        case 1565: f.fVar49 = f32(2.7); return 1475
        case 1566: if ((b(((b(((b((f.param_21) <= (15.0))) != 0) || ((b((DAT_0012f030) <= (f.param_16))) != 0))) != 0) || ((b((1.0) <= (f32((f32((f32((f.param_28) - (f.param_27))) - (f.param_27))) + (f.param_29))))) != 0))) != 0) { return 1564 } else { return 1565 }
        case 1567: f.fVar49 = f32(2.7); return 1475
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep49(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1568: if ((b(((b(((b((f.param_5) <= (4.0))) != 0) || ((b((f.fVar23) <= (f.param_16))) != 0))) != 0) || ((b((f.fVar23) <= (3.0))) != 0))) != 0) { return 1566 } else { return 3 }
        case 1569: if ((b(((b(((b((f.param_3) <= (f.param_4))) != 0) && ((b((f.param_4) <= (f.param_5))) != 0))) != 0) || ((b(((b((f.fVar13) <= (0.5))) != 0) && ((b((f.fVar14) <= (0.5))) != 0))) != 0))) != 0) { return 1527 } else { return 1568 }
        case 1570: if ((b(((b(((b((1.5) < (f.fVar17))) != 0) || ((b((1.5) < (f.fVar15))) != 0))) != 0) || ((b((1.5) < (f.fVar16))) != 0))) != 0) { return 1569 } else { return 1475 }
        case 1571: f.fVar49 = f32(f.fVar23); return 1570
        case 1572: f.fVar23 = f32(((f32((f.param_12) + (f.param_16))) * (0.5))); return 2
        case 1573: return 0
        case 1574: return 1
        case 1575: f.dVar32 = ((f.dVar32) * (0.25)); return 1574
        case 1576: if ((b((DAT_0012f058) < (f.dVar32))) != 0) { return 1575 } else { return 1573 }
        case 1577: if ((b(((b((f.dVar31) <= (DAT_0012f050))) != 0) || ((b(((b((f.fVar22) <= (2.0))) != 0) && ((b((42.0) <= (f.param_20))) != 0))) != 0))) != 0) { return 1576 } else { return 2 }
        case 1578: return 0
        case 1579: if ((b(((b(((b(((b(((b((f.param_16) < (f.param_5))) != 0) && ((b((f.dVar53) < (((f.dVar31) + (0.3))))) != 0))) != 0) && ((b((f.param_3) < (f.param_16))) != 0))) != 0) && ((b((42.0) < (f.param_20))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar17) < (1.0))) != 0) && ((b((f.fVar16) < (1.0))) != 0))) != 0) && ((b(((b((0.0) < (f.fVar15))) != 0) && ((b(((b((0.0) < (f.fVar16))) != 0) && ((b((f.fVar15) < (1.0))) != 0))) != 0))) != 0))) != 0) && ((b((0.0) < (f.fVar17))) != 0))) != 0))) != 0) { return 1578 } else { return 2 }
        case 1580: if ((b(((b((f.dVar31) <= (DAT_0012f048))) != 0) || ((b(((b((f.param_17) <= (f.param_18))) != 0) && ((b(((b((f.fVar18) <= (0.25))) != 0) || ((b((f.fVar22) <= (1.0))) != 0))) != 0))) != 0))) != 0) { return 1577 } else { return 1579 }
        case 1581: f.fVar23 = f32(f32(((f.dVar32) + (f.dVar42)))); return 2
        case 1582: f.dVar32 = ((f.dVar32) * (0.75)); return 1
        case 1583: if ((b(((b(((b((3.4) < (f.dVar46))) != 0) && ((b(((b((3.4) < (f.dVar53))) != 0) && ((b((3.4) < (f.dVar38))) != 0))) != 0))) != 0) && ((b(((b((f.param_16) <= (5.5))) != 0) || ((b(((b(((b((3.9) <= (f.dVar53))) != 0) && ((b((3.9) <= (f.dVar46))) != 0))) != 0) && ((b((3.9) <= (f.dVar38))) != 0))) != 0))) != 0))) != 0) { return 1582 } else { return 2 }
        case 1584: f.fVar23 = f32(f32(((((f.dVar32) * (0.75))) + (f.dVar42)))); return 2
        case 1585: if ((b(((b((f.dVar46) <= (3.8))) != 0) || ((b((0x35f) < (f.param_14))) != 0))) != 0) { return 1583 } else { return 1584 }
        case 1586: if ((b(((b(((b((f32((f.param_16) - (f.param_12))) <= (1.5))) != 0) || ((b((f.dVar31) <= (3.9))) != 0))) != 0) || ((b((3.9) <= (f.dVar42))) != 0))) != 0) { return 1580 } else { return 1585 }
        case 1587: f.dVar42 = f.param_12; return 1586
        case 1588: f.dVar32 = f32((f.param_16) - (f.param_12)); return 1587
        case 1589: if ((b((f.param_12) < (f.param_16))) != 0) { return 1588 } else { return 2 }
        case 1590: return 0
        case 1591: if ((b(((b((f.param_16) <= (3.0))) != 0) || ((b((f.fVar22) <= (DAT_0012ee90))) != 0))) != 0) { return 1590 } else { return 2 }
        case 1592: if ((b(((b(((b(((b((f.fVar17) <= (0.0))) != 0) || ((b((f.fVar16) <= (0.0))) != 0))) != 0) || ((b((f.param_16) <= (f.param_12))) != 0))) != 0) || ((b((DAT_0012f048) <= (f.dVar31))) != 0))) != 0) { return 1589 } else { return 1591 }
        case 1593: f.dVar31 = f.param_16; return 1592
        case 1594: if ((b(((b(((b(((b(((b(((b((f.param_12) < (f.param_16))) != 0) && ((b((f.fVar18) < (0.5))) != 0))) != 0) && ((b(((b((f.fVar19) < (0.5))) != 0) && ((b(((b(((b((f.fVar20) < (0.5))) != 0) && ((b((0.0) < (f.fVar21))) != 0))) != 0) && ((b((0.0) < (f.fVar20))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.fVar21) < (0.5))) != 0) && ((b((0.0) < (f.fVar19))) != 0))) != 0))) != 0) || ((b(((b((f.fVar21) < (2.0))) != 0) && ((b(((b(((b((f.fVar20) < (2.0))) != 0) && ((b((f.fVar19) < (2.0))) != 0))) != 0) && ((b(((b((5.0) < (f.param_8))) != 0) && ((b(((b(((b((5.0) < (f.param_7))) != 0) && ((b((5.0) < (f.param_6))) != 0))) != 0) && ((b((f.fVar18) < (0.5))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar18) < (DAT_0012f040))) != 0) && ((b((f.fVar19) < (1.0))) != 0))) != 0) && ((b((f.fVar21) < (1.0))) != 0))) != 0) && ((b(((b(((b((f.fVar20) < (1.0))) != 0) && ((b((f.param_12) < (f.param_16))) != 0))) != 0) && ((b(((b((f.param_12) < (f.param_17))) != 0) && ((b((f.param_17) < (4.0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 0 } else { return 1593 }
        case 1595: return 2
        case 1596: if ((b((2.0) < (((abs(f.param_16)) - (f.param_12))))) != 0) { return 1595 } else { return 1594 }
        case 1597: f.fVar23 = f32(f.param_12); return 1596
        case 1598: if ((b((f.param_14) < (0x241))) != 0) { return 1482 } else { return 1597 }
        case 1599: f.fVar49 = f32(f.param_12); return 1598
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustmentrangeStep50(_ f: adjustmentrangeFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1600: f.fVar22 = f32(f32((f.param_18) - (f.param_16))); return 1599
        case 1601: f.dVar48 = f.param_16; return 1600
        case 1602: f.fVar39 = f32(f32((f.param_5) - (f.param_4))); return 1601
        case 1603: f.dVar38 = f.param_5; return 1602
        case 1604: f.dVar46 = f.param_3; return 1603
        case 1605: f.dVar53 = f.param_4; return 1604
        case 1606: f.fVar36 = f32(3.5); return 1605
        case 1607: f.fVar21 = f32(f32((f.param_17) - (f.param_8))); return 1606
        case 1608: f.fVar20 = f32(f32((f.param_17) - (f.param_7))); return 1607
        case 1609: f.fVar19 = f32(f32((f.param_17) - (f.param_6))); return 1608
        case 1610: f.fVar18 = f32(f32((f.param_17) - (f.param_16))); return 1609
        case 1611: f.fVar17 = f32(f32((f.param_16) - (f.param_5))); return 1610
        case 1612: f.fVar16 = f32(f32((f.param_16) - (f.param_4))); return 1611
        case 1613: f.fVar15 = f32(f32((f.param_16) - (f.param_3))); return 1612
        case 1614: f.fVar14 = f32(f32((f.param_4) - (f.param_5))); return 1613
        case 1615: f.fVar13 = f32(f32((f.param_3) - (f.param_4))); return 1614
        case 1616: f.fVar12 = f32(abs(f32((f.param_4) - (f.param_3)))); return 1615
        default: fatalError("bad C state: \(pc)")
    }
}

private func adjustment_range(_ param_1: Ptr, _ param_2: Double, _ param_3: Double, _ param_4: Double, _ param_5: Double, _ param_6: Double, _ param_7: Double, _ param_8: Double, _ param_9: Double, _ param_10: Double, _ param_11: Double, _ param_12: Double, _ param_13: Double, _ param_14: Int32, _ param_15: Double, _ param_16: Double, _ param_17: Double, _ param_18: Double, _ param_19: Double, _ param_20: Double, _ param_21: Double, _ param_22: Double, _ param_23: Double, _ param_24: Double, _ param_25: Double, _ param_26: Int32, _ param_27: Double, _ param_28: Double, _ param_29: Double, _ param_30: Double, _ param_31: Double) -> Double {
    let f: adjustmentrangeFrame = adjustmentrangeFrame(param_1, f32(param_2), f32(param_3), f32(param_4), f32(param_5), f32(param_6), f32(param_7), f32(param_8), f32(param_9), f32(param_10), f32(param_11), f32(param_12), f32(param_13), param_14, f32(param_15), f32(param_16), f32(param_17), f32(param_18), f32(param_19), f32(param_20), f32(param_21), f32(param_22), f32(param_23), f32(param_24), f32(param_25), param_26, f32(param_27), f32(param_28), f32(param_29), f32(param_30), f32(param_31))
    var pc: Int32 = 1616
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
            case 31: pc = adjustmentrangeStep31(f, pc)
            case 32: pc = adjustmentrangeStep32(f, pc)
            case 33: pc = adjustmentrangeStep33(f, pc)
            case 34: pc = adjustmentrangeStep34(f, pc)
            case 35: pc = adjustmentrangeStep35(f, pc)
            case 36: pc = adjustmentrangeStep36(f, pc)
            case 37: pc = adjustmentrangeStep37(f, pc)
            case 38: pc = adjustmentrangeStep38(f, pc)
            case 39: pc = adjustmentrangeStep39(f, pc)
            case 40: pc = adjustmentrangeStep40(f, pc)
            case 41: pc = adjustmentrangeStep41(f, pc)
            case 42: pc = adjustmentrangeStep42(f, pc)
            case 43: pc = adjustmentrangeStep43(f, pc)
            case 44: pc = adjustmentrangeStep44(f, pc)
            case 45: pc = adjustmentrangeStep45(f, pc)
            case 46: pc = adjustmentrangeStep46(f, pc)
            case 47: pc = adjustmentrangeStep47(f, pc)
            case 48: pc = adjustmentrangeStep48(f, pc)
            case 49: pc = adjustmentrangeStep49(f, pc)
            case 50: pc = adjustmentrangeStep50(f, pc)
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
    var bVar1: Int32 = 0
    var pjVar2: Ptr = Ptr(ByteBuffer(count: 0), 0)
    var pjVar3: Ptr = Ptr(ByteBuffer(count: 0), 0)
    var pjVar4: Ptr = Ptr(ByteBuffer(count: 0), 0)
    var iVar5: Int32 = 0
    var uVar6: Int32 = 0
    var iVar7: Int32 = 0
    var lVar8: Int64 = 0
    var lVar9: Int64 = 0
    var lVar10: Int64 = 0
    var uVar11: Int64 = 0
    var bVar12: Int32 = 0
    var bVar13: Int32 = 0
    var bVar14: Int32 = 0
    var bVar15: Int32 = 0
    var bVar16: Int32 = 0
    var bVar17: Int32 = 0
    var lVar18: Int64 = 0
    var iVar19: Int32 = 0
    var iVar20: Int32 = 0
    var iVar21: Int32 = 0
    var iVar22: Int32 = 0
    var iVar23: Int32 = 0
    var iVar24: Int32 = 0
    var fVar25: Double = 0.0
    var fVar26: Double = 0.0
    var uVar27: Int32 = 0
    var dVar28: Double = 0.0
    var dVar29: Double = 0.0
    var dVar30: Double = 0.0
    var fVar31: Double = 0.0
    var fVar32: Double = 0.0
    var fVar33: Double = 0.0
    var fVar34: Double = 0.0
    var fVar35: Double = 0.0
    var dVar36: Double = 0.0
    var fVar37: Double = 0.0
    var dVar38: Double = 0.0
    var dVar39: Double = 0.0
    var fVar40: Double = 0.0
    var dVar41: Double = 0.0
    var fVar42: Double = 0.0
    var fVar43: Double = 0.0
    var fVar44: Double = 0.0
    var dVar45: Double = 0.0
    var fVar46: Double = 0.0
    var fVar47: Double = 0.0
    var fVar48: Double = 0.0
    var dVar49: Double = 0.0
    var auVar50: Double = 0.0
    var dVar51: Double = 0.0
    var dVar52: Double = 0.0
    var auVar53: Double = 0.0
    var auVar54: Double = 0.0
    var auVar55: Double = 0.0
    var auVar56: Double = 0.0
    var auVar57: Double = 0.0
    var auVar58: Double = 0.0
    var auVar59: Double = 0.0
    var auVar60: Double = 0.0
    var fVar61: Double = 0.0
    var fVar62: Double = 0.0
    var fVar63: Double = 0.0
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
    var fVar77: Double = 0.0
    var dVar78: Double = 0.0
    var fVar79: Double = 0.0
    var fVar80: Double = 0.0
    var fVar81: Double = 0.0
    var dVar82: Double = 0.0
    var fVar83: Double = 0.0
    var fVar84: Double = 0.0
    var fVar85: Double = 0.0
    var fVar86: Double = 0.0
    var dVar87: Double = 0.0
    var fVar88: Double = 0.0
    var dVar89: Double = 0.0
    var fVar90: Double = 0.0
    var fVar91: Double = 0.0
    var fVar93: Double = 0.0
    var fVar94: Double = 0.0
    var local_1a0: Ptr = Ptr(ByteBuffer(count: 0), 0)
    var local_17c: Double = 0.0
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
        case 0: return 4828
        case 1: return 4824
        case 2: return 4799
        case 3: return 4798
        case 4: return 4789
        case 5: return 4784
        case 6: return 4782
        case 7: return 4775
        case 8: return 4774
        case 9: return 4773
        case 10: return 4771
        case 11: return 4769
        case 12: return 4768
        case 13: return 5159
        case 14: return 5156
        case 15: return 5149
        case 16: return 5148
        case 17: return 5145
        case 18: return 5135
        case 19: return 5127
        case 20: return 5126
        case 21: return 5114
        case 22: return 5090
        case 23: return 5088
        case 24: return 5077
        case 25: return 5074
        case 26: return 5059
        case 27: return 5057
        case 28: return 5048
        case 29: return 5039
        case 30: return 5018
        case 31: return 5010
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep1(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 32: return 5007
        case 33: return 4972
        case 34: return 4967
        case 35: return 4954
        case 36: return 4950
        case 37: return 4947
        case 38: return 4945
        case 39: return 4942
        case 40: return 4930
        case 41: return 4901
        case 42: return 4883
        case 43: return 4876
        case 44: return 4845
        case 45: return 4767
        case 46: return 4758
        case 47: return 4749
        case 48: return 4407
        case 49: return 4385
        case 50: return 4383
        case 51: return 4379
        case 52: return 4733
        case 53: return 4699
        case 54: return 4687
        case 55: return 4686
        case 56: return 4683
        case 57: return 4672
        case 58: return 4673
        case 59: return 4671
        case 60: return 4645
        case 61: return 4644
        case 62: return 4643
        case 63: return 4641
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep2(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 64: return 4639
        case 65: return 4610
        case 66: return 4599
        case 67: return 4576
        case 68: return 4569
        case 69: return 4558
        case 70: return 4545
        case 71: return 4536
        case 72: return 4535
        case 73: return 4531
        case 74: return 4527
        case 75: return 4526
        case 76: return 4513
        case 77: return 4495
        case 78: return 4453
        case 79: return 4595
        case 80: return 4604
        case 81: return 4603
        case 82: return 4443
        case 83: return 4705
        case 84: return 4711
        case 85: return 4707
        case 86: return 4724
        case 87: return 4721
        case 88: return 4376
        case 89: return 4743
        case 90: return 4344
        case 91: return 4348
        case 92: return 4355
        case 93: return 4340
        case 94: return 4221
        case 95: return 4218
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep3(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 96: return 4300
        case 97: return 4275
        case 98: return 4129
        case 99: return 4146
        case 100: return 4108
        case 101: return 4073
        case 102: return 4005
        case 103: return 4004
        case 104: return 3980
        case 105: return 3974
        case 106: return 3972
        case 107: return 3961
        case 108: return 3923
        case 109: return 3920
        case 110: return 3990
        case 111: return 3986
        case 112: return 3985
        case 113: return 3894
        case 114: return 3893
        case 115: return 4099
        case 116: return 4089
        case 117: return 4085
        case 118: return 4084
        case 119: return 3885
        case 120: return 3808
        case 121: return 3807
        case 122: return 3837
        case 123: return 3822
        case 124: return 3790
        case 125: return 3745
        case 126: return 3744
        case 127: return 3695
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep4(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 128: return 3708
        case 129: return 3675
        case 130: return 3647
        case 131: return 3629
        case 132: return 3628
        case 133: return 3660
        case 134: return 3658
        case 135: return 3669
        case 136: return 3668
        case 137: return 3667
        case 138: return 3619
        case 139: return 3588
        case 140: return 3557
        case 141: return 3548
        case 142: return 3612
        case 143: return 3596
        case 144: return 3543
        case 145: return 1303
        case 146: return 1293
        case 147: return 1252
        case 148: return 1210
        case 149: return 1194
        case 150: return 1282
        case 151: return 1155
        case 152: return 1154
        case 153: return 1140
        case 154: return 1151
        case 155: return 1128
        case 156: return 1119
        case 157: return 1115
        case 158: return 1110
        case 159: return 1099
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep5(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 160: return 1095
        case 161: return 1090
        case 162: return 1085
        case 163: return 1074
        case 164: return 1072
        case 165: return 1071
        case 166: return 1064
        case 167: return 1060
        case 168: return 1046
        case 169: return 1036
        case 170: return 1010
        case 171: return 933
        case 172: return 852
        case 173: return 834
        case 174: return 850
        case 175: return 847
        case 176: return 898
        case 177: return 859
        case 178: return 874
        case 179: return 935
        case 180: return 934
        case 181: return 998
        case 182: return 967
        case 183: return 969
        case 184: return 968
        case 185: return 966
        case 186: return 958
        case 187: return 956
        case 188: return 950
        case 189: return 949
        case 190: return 947
        case 191: return 792
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep6(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 192: return 1013
        case 193: return 1011
        case 194: return 775
        case 195: return 780
        case 196: return 779
        case 197: return 608
        case 198: return 604
        case 199: return 623
        case 200: return 622
        case 201: return 603
        case 202: return 695
        case 203: return 675
        case 204: return 661
        case 205: return 657
        case 206: return 644
        case 207: return 632
        case 208: return 765
        case 209: return 757
        case 210: return 752
        case 211: return 750
        case 212: return 746
        case 213: return 716
        case 214: return 722
        case 215: return 594
        case 216: return 584
        case 217: return 583
        case 218: return 591
        case 219: return 574
        case 220: return 572
        case 221: return 563
        case 222: return 562
        case 223: return 545
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep7(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 224: return 544
        case 225: return 540
        case 226: return 539
        case 227: return 538
        case 228: return 531
        case 229: return 526
        case 230: return 525
        case 231: return 1644
        case 232: return 1629
        case 233: return 1611
        case 234: return 1609
        case 235: return 1604
        case 236: return 1593
        case 237: return 1569
        case 238: return 1542
        case 239: return 1486
        case 240: return 1484
        case 241: return 1426
        case 242: return 1409
        case 243: return 1397
        case 244: return 1382
        case 245: return 1359
        case 246: return 1356
        case 247: return 1347
        case 248: return 1332
        case 249: return 3266
        case 250: return 1780
        case 251: return 1772
        case 252: return 1738
        case 253: return 1743
        case 254: return 1712
        case 255: return 1879
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep8(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 256: return 1894
        case 257: return 1906
        case 258: return 1959
        case 259: return 1822
        case 260: return 2051
        case 261: return 2010
        case 262: return 2038
        case 263: return 2035
        case 264: return 2033
        case 265: return 1805
        case 266: return 3008
        case 267: return 2953
        case 268: return 2952
        case 269: return 3021
        case 270: return 2786
        case 271: return 2823
        case 272: return 2829
        case 273: return 2862
        case 274: return 2858
        case 275: return 2942
        case 276: return 3093
        case 277: return 3092
        case 278: return 3088
        case 279: return 3107
        case 280: return 3145
        case 281: return 3141
        case 282: return 3214
        case 283: return 3171
        case 284: return 3204
        case 285: return 3203
        case 286: return 2751
        case 287: return 2739
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep9(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 288: return 2736
        case 289: return 2713
        case 290: return 2700
        case 291: return 2702
        case 292: return 2638
        case 293: return 2631
        case 294: return 2617
        case 295: return 2625
        case 296: return 2554
        case 297: return 2530
        case 298: return 2606
        case 299: return 2587
        case 300: return 2525
        case 301: return 2502
        case 302: return 2446
        case 303: return 2438
        case 304: return 2423
        case 305: return 2268
        case 306: return 2262
        case 307: return 2279
        case 308: return 2259
        case 309: return 2295
        case 310: return 2200
        case 311: return 2193
        case 312: return 2182
        case 313: return 2174
        case 314: return 2167
        case 315: return 2144
        case 316: return 2116
        case 317: return 2104
        case 318: return 2385
        case 319: return 2379
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep10(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 320: return 2377
        case 321: return 2362
        case 322: return 2359
        case 323: return 2416
        case 324: return 2358
        case 325: return 2353
        case 326: return 2333
        case 327: return 2326
        case 328: return 2324
        case 329: return 2323
        case 330: return 2318
        case 331: return 2315
        case 332: return 2074
        case 333: return 2068
        case 334: return 2058
        case 335: return 2061
        case 336: return 1789
        case 337: return 3475
        case 338: return 3462
        case 339: return 3485
        case 340: return 3479
        case 341: return 3440
        case 342: return 3382
        case 343: return 3349
        case 344: return 3344
        case 345: return 3328
        case 346: return 3322
        case 347: return 3303
        case 348: return 3306
        case 349: return 3285
        case 350: return 3283
        case 351: return 3267
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep11(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 352: return 524
        case 353: return 429
        case 354: return 449
        case 355: return 424
        case 356: return 423
        case 357: return 492
        case 358: return 478
        case 359: return 461
        case 360: return 514
        case 361: return 516
        case 362: return 515
        case 363: return 422
        case 364: return 419
        case 365: return C_DONE
        case 366: writeF32(f.param_1.plus(0x274), f32(f.fVar61)); return 365
        case 367: writeF32(f.param_3.plus(0x24), f32(f.param_9)); return 366
        case 368: writeI32(f.param_1.plus(0x2c), f.uVar27); return 367
        case 369: f.uVar27 = Calibration_baseline(f.param_3, f.param_9, f.fVar37, f.fVar71, readF32(f.param_1.plus(0x19c)), readF32(f.param_1.plus(0x168)), readF32(f.param_1.plus(0x174)), f.fVar26, f.param_14); return 368
        case 370: writeF32(f.pjVar2, f32(((f.fVar42) / (3.0)))); return 369
        case 371: if ((b(((b((readI32(f.param_1.plus(0x198))) == (1))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar42 = f32(((((((f.fVar42) + (0.0))) + (f.fVar34))) + (readF32(f.param_1.plus(0x22c))))); return f32(((((((f.fVar42) + (0.0))) + (f.fVar34))) + (readF32(f.param_1.plus(0x22c))))) })(); return b((2.5) < (f.fVar42)) })()) != 0))) != 0) { return 370 } else { return 369 }
        case 372: writeF32(f.param_1.plus(8), f32(readF32(f.param_1.plus(0x22c)))); return 371
        case 373: writeF32(f.param_1.plus(4), f32(f.fVar34)); return 372
        case 374: writeF32(f.param_1, f32(f.fVar42)); return 373
        case 375: f.fVar34 = f32(readF32(f.param_1.plus(8))); return 374
        case 376: f.fVar42 = f32(readF32(f.param_1.plus(4))); return 375
        case 377: writeI32(f.param_1.plus(0x294), f.iVar24); return 376
        case 378: f.iVar24 = ((readI32(f.param_1.plus(0x294))) &+ (1)); return 377
        case 379: if ((b(((b((f.param_5) < (7.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(((((((((((((f.fVar42) + (0.0))) + (f.fVar25))) + (f.fVar34))) + (f.fVar31))) + (f.param_7))) / (5.0))); return f32(((((((((((((f.fVar42) + (0.0))) + (f.fVar25))) + (f.fVar34))) + (f.fVar31))) + (f.param_7))) / (5.0))) })(); return b((((((((((((((((((f32((f32((f.fVar42) - (f.fVar70))) * (f32((f.fVar42) - (f.fVar70))))) + (0.0))) + (f32((f32((f.fVar25) - (f.fVar70))) * (f32((f.fVar25) - (f.fVar70))))))) + (f32((f32((f.fVar34) - (f.fVar70))) * (f32((f.fVar34) - (f.fVar70))))))) + (f32((f32((f.fVar31) - (f.fVar70))) * (f32((f.fVar31) - (f.fVar70))))))) + (f32((f32((f.param_7) - (f.fVar70))) * (f32((f.param_7) - (f.fVar70))))))) / (5.0))) * (100.0))) + (5.0))) <= (5.1)) })()) != 0))) != 0) { return 378 } else { return 377 }
        case 380: writeF32(f.param_1.plus(0x40), f32(f.param_7)); return 379
        case 381: writeF32(f.param_1.plus(0x3c), f32(f.fVar31)); return 380
        case 382: writeF32(f.param_1.plus(0x38), f32(f.fVar34)); return 381
        case 383: writeF32(f.param_1.plus(0x34), f32(f.fVar25)); return 382
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep12(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 384: writeF32(f.param_1.plus(0x30), f32(f.fVar42)); return 383
        case 385: f.iVar24 = 0; return 384
        case 386: f.fVar31 = f32(readF32(f.param_1.plus(0x40))); return 385
        case 387: f.fVar34 = f32(readF32(f.param_1.plus(0x3c))); return 386
        case 388: f.fVar25 = f32(readF32(f.param_1.plus(0x38))); return 387
        case 389: f.fVar42 = f32(readF32(f.param_1.plus(0x34))); return 388
        case 390: f.fVar61 = f32(((f.fVar61) + (0.5))); return 389
        case 391: if ((b(((f.bVar1) != 0) && ((b((f32((f.fVar61) + (f.param_4))) < (2.8))) != 0))) != 0) { return 390 } else { return 389 }
        case 392: f.fVar61 = f32(f.fVar42); return 391
        case 393: if ((b(((f.bVar13) != 0) || ((b((f.bVar16) != (f.bVar17))) != 0))) != 0) { return 392 } else { return 391 }
        case 394: f.fVar61 = f32(((f.fVar42) * (0.75))); return 393
        case 395: f.bVar17 = b((0) != 0); return 394
        case 396: f.bVar13 = b((b((f.dVar41) == (DAT_0012ef70))) != 0); return 395
        case 397: f.bVar16 = b((b((f.dVar41) < (DAT_0012ef70))) != 0); return 396
        case 398: if ((b(((b(!((b(((f.dVar41)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012ef70)).isNaN)) != 0))) != 0))) != 0) { return 397 } else { return 394 }
        case 399: f.bVar17 = b((1) != 0); return 398
        case 400: f.bVar13 = b((0) != 0); return 399
        case 401: f.bVar16 = b((0) != 0); return 400
        case 402: if ((b(((b(!((f.bVar15) != 0))) != 0) && ((b((f.bVar12) == (f.bVar14))) != 0))) != 0) { return 401 } else { return 394 }
        case 403: f.bVar17 = b((0) != 0); return 402
        case 404: f.bVar13 = b((1) != 0); return 403
        case 405: f.bVar16 = b((0) != 0); return 404
        case 406: f.bVar14 = b((0) != 0); return 405
        case 407: f.bVar15 = b((b((f.param_4) == (3.0))) != 0); return 406
        case 408: f.bVar12 = b((b((f.param_4) < (3.0))) != 0); return 407
        case 409: if ((b(!((b(((f.param_4)).isNaN)) != 0))) != 0) { return 408 } else { return 405 }
        case 410: f.bVar14 = b((1) != 0); return 409
        case 411: f.bVar15 = b((0) != 0); return 410
        case 412: f.bVar12 = b((0) != 0); return 411
        case 413: if ((b((6.0) < (readF32(f.param_1.plus(0x250))))) != 0) { return 412 } else { return 405 }
        case 414: f.bVar14 = b((0) != 0); return 413
        case 415: f.bVar15 = b((1) != 0); return 414
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep13(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 416: f.bVar12 = b((0) != 0); return 415
        case 417: f.dVar41 = f.fVar42; return 416
        case 418: if ((b(((f.bVar14) != 0) && ((b((readF32(f.param_1.plus(0x19c))) < (1.0))) != 0))) != 0) { return 417 } else { return 391 }
        case 419: f.fVar61 = f32(f.fVar42); return 418
        case 420: f.fVar42 = f32(f.fVar66); return 364
        case 421: if ((b(((b(((b((3.5) < (f.param_4))) != 0) && ((b((1.5) < (f.fVar66))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar42 = f32(((f.fVar66) * (0.5))); return f32(((f.fVar66) * (0.5))) })(); return b(!((b((((f.bVar1) & b((5.5) < (f32((f.fVar66) + (readF32(f.param_1.plus(0x1cc)))))))) != 0)) != 0)) })()) != 0))) != 0) { return 420 } else { return 364 }
        case 422: f.fVar42 = f32(f.fVar66); return 421
        case 423: f.fVar66 = f32(f32(f.dVar28)); return 363
        case 424: if ((b((3.0) <= (f.dVar41))) != 0) { return 356 } else { return 363 }
        case 425: f.dVar28 = ((f.dVar28) * (0.75)); return 355
        case 426: f.dVar41 = ((((f.dVar28) * (0.75))) + (f.dVar89)); return 425
        case 427: return 360
        case 428: if ((b((3.0) <= (((((f.dVar28) * (0.5))) + (f.dVar89))))) != 0) { return 427 } else { return 426 }
        case 429: f.dVar38 = ((f.dVar28) * (0.5)); return 428
        case 430: return 364
        case 431: if ((b((f.dVar28) < (0.3))) != 0) { return 430 } else { return 353 }
        case 432: f.fVar42 = f32(0.0); return 431
        case 433: return 363
        case 434: if ((b(((b(((b(((b((DAT_0012f030) <= (f.dVar75))) != 0) || ((b((39.0) <= (f.fVar48))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1fc))) <= (6.8))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) <= (6.8))) != 0))) != 0))) != 0) || ((b(((b(((b(!((f.bVar15) != 0))) != 0) || ((b((f.fVar66) <= (0.0))) != 0))) != 0) || ((b((readI32(f.local_1a0)) != (1))) != 0))) != 0))) != 0) { return 433 } else { return 432 }
        case 435: f.dVar41 = ((f.dVar28) + (f.dVar89)); return 355
        case 436: f.dVar28 = ((f.dVar41) * (0.75)); return 435
        case 437: return 356
        case 438: if ((b((3.0) <= (((f.dVar28) + (f.dVar89))))) != 0) { return 437 } else { return 436 }
        case 439: f.dVar28 = ((f.dVar41) * (0.5)); return 438
        case 440: return 363
        case 441: return 357
        case 442: if ((b(((b(((b(((b(((b((0x11f) < (f.param_14))) != 0) && ((b((f.dVar89) < (DAT_0012f038))) != 0))) != 0) && ((b((1.5) < (f.fVar66))) != 0))) != 0) && ((b((3.9) < (f.fVar61))) != 0))) != 0) && ((b(((b((6.8) < (f.fVar34))) != 0) || ((b((6.8) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0))) != 0) { return 441 } else { return 440 }
        case 443: if ((b(((b(((b((1.0) <= (f.fVar37))) != 0) || ((b(((b((f.param_14) < (0x120))) != 0) || ((b((36.0) <= (f.fVar48))) != 0))) != 0))) != 0) || ((b((f.dVar41) <= (DAT_0012ee90))) != 0))) != 0) { return 442 } else { return 439 }
        case 444: return 359
        case 445: if ((b(((b((f.fVar37) < (3.5))) != 0) && ((b(((b(((b((0x11f) < (f.param_14))) != 0) && ((b((36.0) > (f.fVar48))) != 0))) != 0) && ((b((3.9) < (f.fVar61))) != 0))) != 0))) != 0) { return 444 } else { return 443 }
        case 446: return 354
        case 447: if ((b(((b((6.8) < (readF32(f.param_1.plus(0x1f8))))) != 0) && ((b(!((b((((f.bVar14) ^ 1)) != 0)) != 0))) != 0))) != 0) { return 446 } else { return 445 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep14(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 448: return 357
        case 449: if ((b(((b((0.7) < (f.dVar41))) != 0) && ((b((7.8) < (readF32(f.param_1.plus(0x250))))) != 0))) != 0) { return 448 } else { return 445 }
        case 450: if ((f.bVar14) != 0) { return 354 } else { return 445 }
        case 451: if ((b((f.fVar34) <= (6.8))) != 0) { return 447 } else { return 450 }
        case 452: if ((b(((b((f.dVar89) < (2.8))) != 0) && ((b((2.9) < (f.fVar61))) != 0))) != 0) { return 451 } else { return 445 }
        case 453: f.dVar41 = f.fVar66; return 452
        case 454: return 359
        case 455: if ((b(((b(((b((f.dVar89) < (3.3))) != 0) && ((b((3.9) < (f.fVar61))) != 0))) != 0) && ((b(((b((6.6) < (f.fVar34))) != 0) || ((b((6.6) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0))) != 0) { return 454 } else { return 453 }
        case 456: f.fVar61 = f32(f32((f.fVar37) + (f.fVar66))); return 455
        case 457: f.fVar66 = f32(((f.fVar66) * (0.5))); return 456
        case 458: if ((b(((b(((b(((b((7.0) < (f.fVar34))) != 0) || ((b((7.0) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) && ((b((3.5) < (f.fVar61))) != 0))) != 0) && ((b(((b((5.0) < (f.fVar42))) != 0) && ((b((readF32(f.param_1.plus(0x19c))) < (DAT_0012f030))) != 0))) != 0))) != 0) { return 457 } else { return 456 }
        case 459: f.fVar34 = f32(readF32(f.param_1.plus(0x1fc))); return 458
        case 460: if ((b(((b((((f.bVar1) ^ 1)) != 0)) != 0) || ((b((f.dVar28) <= (DAT_0012ef38))) != 0))) != 0) { return 434 } else { return 459 }
        case 461: f.fVar66 = f32(((f.fVar66) * (0.5))); return 363
        case 462: return 357
        case 463: return 363
        case 464: return 361
        case 465: if ((b(((b(((b(((b((f.fVar37) < (3.5))) != 0) && ((b(((b((0x11f) < (f.param_14))) != 0) && ((b((3.5) < (f.fVar61))) != 0))) != 0))) != 0) && ((b(((b((DAT_0012f160) < (readF32(f.param_1.plus(0x1fc))))) != 0) || ((b((DAT_0012f160) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0))) != 0) && ((b(((b((0.35) < (f.fVar76))) != 0) && ((b((6.0) < (readF32(f.param_1.plus(0x1cc))))) != 0))) != 0))) != 0) { return 464 } else { return 463 }
        case 466: if ((b(((b(((b(((b(((b((f.param_14) < (0x120))) != 0) || ((b((DAT_0012f038) <= (f.dVar89))) != 0))) != 0) || ((b((f.fVar66) <= (1.5))) != 0))) != 0) || ((b((f.dVar38) <= (3.9))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1fc))) <= (6.8))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) <= (6.8))) != 0))) != 0))) != 0) { return 465 } else { return 462 }
        case 467: return 353
        case 468: if ((b(((b(((b((f.fVar37) < (1.0))) != 0) && ((b(((b((0x11f) < (f.param_14))) != 0) && ((b((f.fVar48) < (36.0))) != 0))) != 0))) != 0) && ((b((DAT_0012ee90) < (f.dVar28))) != 0))) != 0) { return 467 } else { return 466 }
        case 469: if ((b(((b(((b((3.5) <= (f.fVar37))) != 0) || ((b(((b((f.param_14) < (0x120))) != 0) || ((b((f.fVar48) >= (36.0))) != 0))) != 0))) != 0) || ((b((f.dVar38) <= (3.9))) != 0))) != 0) { return 468 } else { return 359 }
        case 470: return 358
        case 471: if ((b(((b((0.7) < (f.dVar28))) != 0) && ((b((((f.bVar14) & b((6.8) < (readF32(f.param_1.plus(0x1f8)))))) != 0)) != 0))) != 0) { return 470 } else { return 469 }
        case 472: return 363
        case 473: return 356
        case 474: if ((b((DAT_0012f030) < (((f.dVar28) + (f.dVar41))))) != 0) { return 473 } else { return 472 }
        case 475: f.dVar28 = ((f.dVar28) * (0.5)); return 474
        case 476: return 360
        case 477: if ((b(((b(((b((9.0) < (readF32(f.param_1.plus(0x1fc))))) != 0) && ((b((readF32(f.pjVar2)) < (readF32(f.pjVar3)))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = ((f.dVar28) * (0.25)); return ((f.dVar28) * (0.25)) })(); return b((3.0) < (((f.dVar38) + (f.dVar89)))) })()) != 0))) != 0) { return 476 } else { return 475 }
        case 478: if ((b((DAT_0012f0b0) < (readF32(f.param_1.plus(0x250))))) != 0) { return 477 } else { return 469 }
        case 479: if ((b(((f.bVar14) != 0) && ((b((0.7) < (f.dVar28))) != 0))) != 0) { return 358 } else { return 469 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep15(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 480: if ((b((readF32(f.param_1.plus(0x1fc))) <= (6.8))) != 0) { return 471 } else { return 479 }
        case 481: if ((b(((b(((b((2.8) < (f.dVar38))) != 0) || ((b(((b((DAT_0012f038) < (f.dVar38))) != 0) && ((b((9.0) < (readF32(f.param_1.plus(0x1fc))))) != 0))) != 0))) != 0) && ((b((f.dVar89) < (2.8))) != 0))) != 0) { return 480 } else { return 469 }
        case 482: if ((b(((b(((b(((b((2.8) <= (f.dVar89))) != 0) || ((b((f.dVar38) <= (3.9))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1fc))) <= (DAT_0012f160))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) <= (DAT_0012f160))) != 0))) != 0))) != 0) || ((b((f.fVar76) <= (0.35))) != 0))) != 0) { return 481 } else { return 359 }
        case 483: return 356
        case 484: if ((b((((f.dVar28) + (f.dVar41))) < (3.5))) != 0) { return 483 } else { return 359 }
        case 485: f.dVar28 = ((f.dVar28) * (0.75)); return 484
        case 486: if ((b(((b(((b((3.3) <= (f.dVar89))) != 0) || ((b((f.dVar38) <= (3.9))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1fc))) <= (DAT_0012ef68))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) <= (DAT_0012ef68))) != 0))) != 0))) != 0) { return 482 } else { return 485 }
        case 487: f.dVar38 = f.fVar61; return 486
        case 488: if ((b(((b(((b((f.param_4) <= (4.5))) != 0) || ((b((readF32(f.param_1.plus(0x250))) <= (8.0))) != 0))) != 0) || ((b(((b((f.dVar28) <= (DAT_0012f058))) != 0) || ((b((1.0) <= (readF32(f.param_1.plus(0x19c))))) != 0))) != 0))) != 0) { return 487 } else { return 359 }
        case 489: return 363
        case 490: if ((b((f.dVar28) <= (DAT_0012ef38))) != 0) { return 489 } else { return 488 }
        case 491: return 362
        case 492: f.fVar61 = f32(0.75); return 491
        case 493: return 355
        case 494: f.dVar41 = ((f.dVar28) + (f.dVar41)); return 493
        case 495: f.dVar28 = ((f.dVar28) * (0.25)); return 494
        case 496: return 360
        case 497: if ((b(((b((f.fVar47) < (1.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar38 = ((f.dVar28) * (0.5)); return ((f.dVar28) * (0.5)) })(); return b((((f.dVar38) + (f.dVar41))) < (3.5)) })()) != 0))) != 0) { return 496 } else { return 495 }
        case 498: if ((b(((b((0.6) <= (f.dVar38))) != 0) || ((b((5.8) <= (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) { return 497 } else { return 357 }
        case 499: if ((b(((b(((b((DAT_0012ee78) < (f.dVar28))) != 0) && ((b((readF32(f.param_1.plus(0x250))) < (7.8))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x19c))) < (DAT_0012f070))) != 0))) != 0) { return 498 } else { return 490 }
        case 500: return 364
        case 501: if ((b((f.fVar66) < (0.0))) != 0) { return 500 } else { return 499 }
        case 502: f.fVar42 = f32(0.0); return 501
        case 503: return 363
        case 504: return 359
        case 505: return 356
        case 506: if ((b((((f.dVar28) + (f.dVar89))) < (3.0))) != 0) { return 505 } else { return 504 }
        case 507: if ((b(((b((DAT_0012f030) <= (f.fVar61))) != 0) || ((b((3.5) <= (((f.dVar28) + (f.dVar89))))) != 0))) != 0) { return 506 } else { return 503 }
        case 508: f.dVar28 = ((f.dVar28) * (0.75)); return 507
        case 509: if ((b(((b(((b(((b((f.dVar75) < (DAT_0012f030))) != 0) && ((b((f.fVar48) < (36.0))) != 0))) != 0) && ((b(((b((6.8) < (readF32(f.param_1.plus(0x1fc))))) != 0) || ((b((6.8) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0))) != 0) && ((b(((b((3.5) <= (f.fVar61))) != 0) || ((b((7.8) <= (readF32(f.param_1.plus(0x1fc))))) != 0))) != 0))) != 0) { return 508 } else { return 503 }
        case 510: if ((b(((b(((b((f.dVar75) < (DAT_0012f048))) != 0) && ((b((f.fVar48) < (60.0))) != 0))) != 0) && ((b(((b((4.5) < (f.fVar42))) != 0) && ((b((DAT_0012ef70) < (f32((f.fVar42) - (f.fVar71))))) != 0))) != 0))) != 0) { return 509 } else { return 502 }
        case 511: if ((b(((b(((b((10.5) <= (f.param_12))) != 0) && ((b((4.3) <= (f.fVar42))) != 0))) != 0) || ((b((((f.bVar1) ^ 1)) != 0)) != 0))) != 0) { return 460 } else { return 510 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep16(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 512: f.fVar61 = f32(f32((f.fVar37) + (f.fVar66))); return 511
        case 513: f.fVar42 = f32(readF32(f.param_1.plus(600))); return 512
        case 514: f.fVar66 = f32(f32(f.dVar38)); return 363
        case 515: f.fVar66 = f32(f32((f.fVar66) * (f.fVar61))); return 363
        case 516: f.fVar61 = f32(0.25); return 362
        case 517: return 356
        case 518: if ((b((((f.dVar28) + (f.dVar41))) < (3.9))) != 0) { return 517 } else { return 361 }
        case 519: f.dVar28 = ((f.dVar28) * (0.5)); return 518
        case 520: if ((b((((f.dVar38) + (f.dVar41))) < (3.9))) != 0) { return 360 } else { return 519 }
        case 521: f.dVar38 = ((f.dVar28) * (0.75)); return 520
        case 522: if ((b((3.9) <= (f32((f.fVar66) + (f.param_4))))) != 0) { return 521 } else { return 363 }
        case 523: if ((b(((b(((b(((b(((b(((b((3.9) <= (f.dVar75))) != 0) || ((b((f.dVar38) <= (DAT_0012ef60))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1fc))) <= (6.0))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) <= (6.0))) != 0))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x250))) <= (7.0))) != 0) || ((b((f.dVar28) <= (DAT_0012ef70))) != 0))) != 0))) != 0) || ((b(((b((3.9) <= (f.dVar41))) != 0) && ((b((f32((f.fVar71) + (f.fVar66))) <= (3.5))) != 0))) != 0))) != 0) || ((b(((b((((f.bVar15) ^ 1)) != 0)) != 0) || ((b((f32((f.fVar66) + (f.param_4))) <= (3.9))) != 0))) != 0))) != 0) { return 513 } else { return 522 }
        case 524: f.dVar28 = f.fVar66; return 523
        case 525: f.fVar66 = f32(f32(f.dVar30)); return 352
        case 526: f.dVar30 = ((f.dVar78) - (f.dVar87)); return 230
        case 527: return 352
        case 528: if ((b(((b(((b((f.fVar26) <= (f.param_6))) != 0) || ((b((0.0) <= (((f.dVar89) + (DAT_0012f0a8))))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar78 = DAT_0012f078; return DAT_0012f078 })(); return b((DAT_0012f040) <= (f.fVar76)) })()) != 0))) != 0) { return 527 } else { return 229 }
        case 529: f.fVar66 = f32(0.0); return 528
        case 530: return 230
        case 531: f.dVar30 = ((((f.dVar30) - (f.dVar89))) * (0.5)); return 530
        case 532: f.dVar30 = ((DAT_0012f258) - (f.dVar30)); return 228
        case 533: return 230
        case 534: f.dVar30 = ((DAT_0012f078) - (f.dVar30)); return 533
        case 535: if ((b((0.0) <= (((f.dVar89) + (DAT_0012f0a8))))) != 0) { return 534 } else { return 532 }
        case 536: if ((b(((b((f.param_6) < (f.fVar26))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar30 = f.param_6; return f.param_6 })(); return b((((f.dVar30) + (DAT_0012f0a8))) < (0.0)) })()) != 0))) != 0) { return 535 } else { return 529 }
        case 537: return 266
        case 538: f.fVar42 = f32(f32((f.fVar42) - (f.fVar37))); return 537
        case 539: f.fVar42 = f32(f32((f.fVar42) - (f.param_6))); return 227
        case 540: f.fVar42 = f32(9.0); return 226
        case 541: return 150
        case 542: if ((b((0.0) <= (((f.dVar89) + (-(4.5)))))) != 0) { return 541 } else { return 225 }
        case 543: return 352
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep17(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 544: f.fVar66 = f32(f32((f.fVar61) - (f.fVar37))); return 543
        case 545: f.fVar61 = f32(4.5); return 224
        case 546: return 352
        case 547: if ((b((0.0) <= (((f.dVar89) + (-(4.5)))))) != 0) { return 546 } else { return 223 }
        case 548: f.fVar66 = f32(0.0); return 547
        case 549: if ((b((0.0) <= (((f.param_6) + (-(4.5)))))) != 0) { return 548 } else { return 542 }
        case 550: return 352
        case 551: f.fVar66 = f32(((5.0) - (f.fVar37))); return 550
        case 552: if ((b((((f.fVar37) + (-(5.0)))) < (0.0))) != 0) { return 551 } else { return 550 }
        case 553: f.fVar66 = f32(0.0); return 552
        case 554: f.fVar66 = f32(((5.0) - (f.param_6))); return 550
        case 555: return 226
        case 556: f.fVar42 = f32(10.0); return 555
        case 557: if ((b((((f.fVar37) + (-(5.0)))) < (0.0))) != 0) { return 556 } else { return 554 }
        case 558: if ((b((0.0) <= (((f.param_6) + (-(5.0)))))) != 0) { return 553 } else { return 557 }
        case 559: if ((b((readI32(f.local_1a0)) == (1))) != 0) { return 558 } else { return 549 }
        case 560: if ((b(((b(((b(((b((6.0) <= (f.fVar61))) != 0) || ((b((readI32(f.param_1.plus(0x21c))) < (0xd))) != 0))) != 0) || ((b((DAT_0012ef70) <= (f.fVar76))) != 0))) != 0) || ((b((f.local_17c) <= (8.0))) != 0))) != 0) { return 559 } else { return 536 }
        case 561: return 352
        case 562: f.fVar66 = f32(((f32((f.fVar61) - (f.param_6))) * (0.5))); return 561
        case 563: f.fVar61 = f32(((9.0) - (f.fVar26))); return 222
        case 564: return 219
        case 565: if ((b((f.fVar26) <= (f.param_6))) != 0) { return 564 } else { return 221 }
        case 566: f.fVar61 = f32(((9.0) - (f.fVar37))); return 222
        case 567: return 221
        case 568: if ((b((f.fVar37) <= (1.0))) != 0) { return 567 } else { return 566 }
        case 569: if ((b((DAT_0012f040) <= (f.fVar76))) != 0) { return 565 } else { return 568 }
        case 570: return 196
        case 571: return 195
        case 572: f.dVar30 = 3.9; return 571
        case 573: if ((b((1.0) < (f.dVar30))) != 0) { return 220 } else { return 570 }
        case 574: f.dVar30 = ((4.5) - (f.dVar29)); return 573
        case 575: if ((b((0.5) <= (((f.dVar49) + (-(4.5)))))) != 0) { return 219 } else { return 569 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep18(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 576: return 266
        case 577: f.fVar42 = f32(((((9.0) - (f.param_6))) - (f.fVar37))); return 576
        case 578: if ((b(((b(((b((f.fVar37) < (f.param_6))) != 0) && ((b((((f.dVar89) + (-(4.5)))) < (0.0))) != 0))) != 0) && ((b(((b((f.fVar76) < (DAT_0012ef60))) != 0) && ((b((f.fVar35) < (1.0))) != 0))) != 0))) != 0) { return 577 } else { return 575 }
        case 579: return 352
        case 580: if ((b((0.0) <= (((f.dVar29) + (-(4.5)))))) != 0) { return 579 } else { return 578 }
        case 581: f.fVar66 = f32(0.0); return 580
        case 582: return 230
        case 583: f.dVar30 = ((((f.dVar49) - (f.dVar29))) * (0.5)); return 582
        case 584: f.dVar49 = ((7.8) - (f.dVar49)); return 217
        case 585: return 220
        case 586: if ((b((0.5) <= (((f.dVar49) + (-(3.9)))))) != 0) { return 585 } else { return 216 }
        case 587: f.dVar49 = ((7.8) - (f.dVar89)); return 217
        case 588: return 216
        case 589: if ((b((f.fVar37) <= (1.0))) != 0) { return 588 } else { return 587 }
        case 590: if ((b(((b((1.0) <= (f.fVar76))) != 0) || ((b((0.5) <= (((f.dVar49) + (-(3.9)))))) != 0))) != 0) { return 586 } else { return 589 }
        case 591: f.dVar30 = ((((((7.8) - (f.dVar29))) - (f.dVar89))) * (0.5)); return 582
        case 592: if ((b(((b(((b(((b((f.param_6) <= (f.fVar37))) != 0) || ((b((0.0) <= (((f.dVar89) + (-(3.9)))))) != 0))) != 0) || ((b((0.85) <= (f.fVar76))) != 0))) != 0) || ((b((1.0) <= (f.fVar35))) != 0))) != 0) { return 590 } else { return 218 }
        case 593: return 229
        case 594: f.dVar78 = 3.9; return 593
        case 595: return 352
        case 596: if ((b((0.0) <= (((f.dVar89) + (-(3.9)))))) != 0) { return 595 } else { return 215 }
        case 597: f.fVar66 = f32(0.0); return 596
        case 598: if ((b((0.0) <= (((f.dVar29) + (-(3.9)))))) != 0) { return 597 } else { return 592 }
        case 599: if ((b(((b((6.5) <= (f.fVar63))) != 0) || ((b((6.5) <= (f.fVar93))) != 0))) != 0) { return 598 } else { return 581 }
        case 600: return 352
        case 601: return 229
        case 602: if ((b((f.dVar28) < (0.0))) != 0) { return 601 } else { return 600 }
        case 603: f.fVar66 = f32(0.0); return 602
        case 604: f.dVar28 = ((f.dVar89) + (DAT_0012f0a0)); return 201
        case 605: return 195
        case 606: return 286
        case 607: f.dVar30 = ((((f.dVar51) - (f.dVar29))) - (f.dVar89)); return 606
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep19(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 608: if ((b((f.dVar28) < (0.0))) != 0) { return 607 } else { return 605 }
        case 609: if ((b((((f.dVar29) + (DAT_0012f0a0))) < (0.0))) != 0) { return 197 } else { return 198 }
        case 610: f.dVar51 = DAT_0012f260; return 609
        case 611: f.dVar30 = DAT_0012f030; return 610
        case 612: f.dVar28 = ((f.dVar89) + (DAT_0012f0a0)); return 611
        case 613: return 201
        case 614: return 197
        case 615: if ((b((((f.dVar29) + (DAT_0012f270))) < (0.0))) != 0) { return 614 } else { return 613 }
        case 616: f.dVar78 = DAT_0012f038; return 615
        case 617: f.dVar51 = DAT_0012f278; return 616
        case 618: f.dVar30 = DAT_0012f038; return 617
        case 619: f.dVar28 = ((f.dVar89) + (DAT_0012f270)); return 618
        case 620: if ((b((1.5) <= (f.fVar37))) != 0) { return 619 } else { return 612 }
        case 621: return 230
        case 622: f.dVar30 = ((((f.dVar51) - (f.dVar89))) * (0.5)); return 621
        case 623: f.dVar51 = ((f.dVar51) - (f.dVar29)); return 200
        case 624: return 195
        case 625: if ((b((0.0) <= (f.dVar28))) != 0) { return 624 } else { return 199 }
        case 626: f.dVar30 = DAT_0012f070; return 625
        case 627: f.dVar51 = DAT_0012f098; return 626
        case 628: if ((b((((f.dVar29) + (DAT_0012f268))) < (0.0))) != 0) { return 627 } else { return 201 }
        case 629: f.dVar78 = DAT_0012f070; return 628
        case 630: f.dVar28 = ((f.dVar89) + (DAT_0012f268)); return 629
        case 631: if ((b(((b((f.fVar63) <= (7.5))) != 0) || ((b((f.fVar93) <= (7.5))) != 0))) != 0) { return 620 } else { return 630 }
        case 632: f.fVar66 = f32(((3.0) - (f.param_6))); return 600
        case 633: return 352
        case 634: f.fVar66 = f32(((((((6.0) - (f.param_6))) - (f.fVar37))) * (0.5))); return 633
        case 635: if ((b(((b((((f.fVar37) + (-(3.0)))) < (0.0))) != 0) && ((b((f.fVar76) < (DAT_0012ef60))) != 0))) != 0) { return 634 } else { return 207 }
        case 636: return 211
        case 637: return 210
        case 638: return 352
        case 639: if ((b((3.0) <= (((f.param_4) + (0.0))))) != 0) { return 638 } else { return 637 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep20(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 640: f.fVar66 = f32(0.0); return 639
        case 641: if ((b((0.0) <= (((f.fVar37) + (-(3.0)))))) != 0) { return 640 } else { return 636 }
        case 642: if ((b((0.0) <= (((f.param_6) + (-(3.0)))))) != 0) { return 641 } else { return 635 }
        case 643: return 352
        case 644: f.fVar66 = f32(((3.5) - (f.param_4))); return 643
        case 645: return 229
        case 646: if ((b((2.0) <= (f.fVar37))) != 0) { return 645 } else { return 206 }
        case 647: return 352
        case 648: if ((b((3.5) <= (f.param_4))) != 0) { return 647 } else { return 646 }
        case 649: f.fVar66 = f32(0.0); return 648
        case 650: return 230
        case 651: f.dVar30 = ((DAT_0012f030) - (f.dVar89)); return 650
        case 652: if ((b(((b((((f.dVar89) + (DAT_0012f0a0))) < (0.0))) != 0) && ((b((f.fVar76) < (1.0))) != 0))) != 0) { return 651 } else { return 649 }
        case 653: return 230
        case 654: return 204
        case 655: if ((b(((b((0.0) <= (((f.dVar89) + (DAT_0012f0a0))))) != 0) || ((b((0.5) <= (f.fVar76))) != 0))) != 0) { return 654 } else { return 653 }
        case 656: f.dVar30 = ((((((DAT_0012f260) - (f.dVar29))) - (f.dVar89))) * (0.5)); return 655
        case 657: if ((b((((f.dVar29) + (DAT_0012f0a0))) < (0.0))) != 0) { return 656 } else { return 652 }
        case 658: return 203
        case 659: if ((b((f.fVar80) < (5.5))) != 0) { return 658 } else { return 205 }
        case 660: return 230
        case 661: f.dVar30 = ((f.dVar30) * (0.5)); return 660
        case 662: f.dVar30 = ((((((DAT_0012ef68) - (f.dVar29))) - (f.dVar89))) * (0.5)); return 204
        case 663: return 230
        case 664: f.dVar30 = ((((((DAT_0012ef68) - (f.dVar29))) - (f.dVar89))) * (0.5)); return 663
        case 665: if ((b(((b((((f.dVar89) + (DAT_0012f198))) < (0.0))) != 0) && ((b((f.fVar76) < (DAT_0012f040))) != 0))) != 0) { return 664 } else { return 662 }
        case 666: return 181
        case 667: return 230
        case 668: f.dVar30 = ((DAT_0012f050) - (f.dVar41)); return 667
        case 669: return 229
        case 670: if ((b((f.fVar37) < (2.0))) != 0) { return 669 } else { return 668 }
        case 671: return 352
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep21(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 672: if ((b(((b((DAT_0012f050) <= (f.dVar41))) != 0) || ((b((7.5) <= (f.fVar63))) != 0))) != 0) { return 671 } else { return 670 }
        case 673: f.fVar66 = f32(0.0); return 672
        case 674: if ((b(((b((0.0) <= (((f.dVar89) + (DAT_0012f198))))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = DAT_0012f030; return DAT_0012f030 })(); return b((1.0) <= (f.fVar76)) })()) != 0))) != 0) { return 673 } else { return 666 }
        case 675: if ((b((0.0) <= (((f.dVar29) + (DAT_0012f198))))) != 0) { return 674 } else { return 665 }
        case 676: return 205
        case 677: if ((b(((b(((b((5.5) <= (f.fVar80))) != 0) || ((b((7.0) <= (f.fVar63))) != 0))) != 0) || ((b((7.0) <= (f.fVar93))) != 0))) != 0) { return 676 } else { return 203 }
        case 678: if ((b((6.0) <= (f.fVar93))) != 0) { return 677 } else { return 659 }
        case 679: f.dVar87 = f.dVar41; return 678
        case 680: if ((b(((b((f.fVar63) <= (8.0))) != 0) || ((b((f.fVar76) <= (DAT_0012ef70))) != 0))) != 0) { return 679 } else { return 642 }
        case 681: return 352
        case 682: return 230
        case 683: f.dVar30 = ((DAT_0012f070) - (f.dVar49)); return 682
        case 684: return 229
        case 685: if ((b(((b((1.0) <= (f.fVar37))) != 0) || ((b((0.0) <= (((f.dVar49) + (DAT_0012f268))))) != 0))) != 0) { return 684 } else { return 683 }
        case 686: f.dVar78 = DAT_0012f070; return 685
        case 687: if ((b((((f.dVar89) + (DAT_0012f268))) < (0.0))) != 0) { return 686 } else { return 681 }
        case 688: f.fVar66 = f32(0.0); return 687
        case 689: if ((b(((b(((b(((b((0) < (f.iVar23))) != 0) && ((b((8.0) < (f.fVar63))) != 0))) != 0) && ((b((0) < (f.iVar22))) != 0))) != 0) && ((b(((b(((b((8.0) < (f.fVar93))) != 0) && ((b((f.fVar93) < (f.fVar63))) != 0))) != 0) && ((b((12.5) < (f.local_17c))) != 0))) != 0))) != 0) { return 688 } else { return 680 }
        case 690: return 352
        case 691: f.fVar66 = f32(((3.8) - (readF32(f.param_1.plus(0x19c))))); return 690
        case 692: if ((b(((b((f.dVar41) < (3.8))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(0.0); return f32(0.0) })(); return b((((f.param_4) + (0.0))) < (3.8)) })()) != 0))) != 0) { return 691 } else { return 690 }
        case 693: f.fVar66 = f32(0.0); return 692
        case 694: return 230
        case 695: f.dVar30 = ((((((7.6) - (f.dVar28))) - (f.dVar49))) * (0.5)); return 694
        case 696: return 200
        case 697: f.dVar51 = 3.8; return 696
        case 698: return 230
        case 699: f.dVar30 = ((((((7.6) - (f.dVar29))) - (f.dVar29))) * (0.5)); return 698
        case 700: if ((b((((f.dVar29) + (-(3.8)))) < (0.5))) != 0) { return 699 } else { return 697 }
        case 701: if ((b((0.0) <= (((f.dVar49) + (-(3.8)))))) != 0) { return 700 } else { return 202 }
        case 702: f.dVar28 = f.dVar89; return 701
        case 703: if ((b((((f.dVar89) + (-(3.8)))) < (0.0))) != 0) { return 702 } else { return 693 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep22(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 704: return 195
        case 705: f.dVar30 = 3.8; return 704
        case 706: return 202
        case 707: if ((b((((f.dVar49) + (-(3.8)))) < (0.5))) != 0) { return 706 } else { return 705 }
        case 708: f.dVar28 = f.dVar29; return 707
        case 709: return 199
        case 710: f.dVar51 = 7.6; return 709
        case 711: if ((b((f.fVar76) < (1.0))) != 0) { return 710 } else { return 708 }
        case 712: if ((b(((b((((f.dVar89) + (-(3.8)))) < (0.0))) != 0) && ((b(((b((0.5) < (f.fVar37))) != 0) || ((b((f.fVar76) < (0.85))) != 0))) != 0))) != 0) { return 711 } else { return 705 }
        case 713: if ((b((((f.dVar29) + (-(3.8)))) < (0.0))) != 0) { return 712 } else { return 703 }
        case 714: if ((b(((b(((b(((b((f.fVar63) < (8.0))) != 0) && ((b((readI32(f.local_1a0)) == (1))) != 0))) != 0) && ((b((f.fVar63) < (7.0))) != 0))) != 0) && ((b((f32((f.fVar79) - (readF32(f.param_1.plus(0x28c))))) < (4.0))) != 0))) != 0) { return 713 } else { return 689 }
        case 715: if ((b((0.35) < (readF32(f.param_1.plus(0x1c4))))) != 0) { return 631 } else { return 714 }
        case 716: f.fVar66 = f32(((3.0) - (f.param_6))); return 600
        case 717: if ((b((((f.param_6) + (-(3.0)))) < (0.0))) != 0) { return 213 } else { return 600 }
        case 718: f.fVar66 = f32(0.0); return 717
        case 719: return 224
        case 720: f.fVar61 = f32(3.5); return 719
        case 721: if ((b((((f.dVar89) + (-(3.5)))) < (0.0))) != 0) { return 720 } else { return 600 }
        case 722: f.fVar66 = f32(0.0); return 721
        case 723: f.fVar66 = f32(((((((7.0) - (f.fVar61))) - (f.param_6))) * (0.5))); return 600
        case 724: f.fVar61 = f32(f.fVar37); return 723
        case 725: if ((b((1.0) < (f.fVar37))) != 0) { return 724 } else { return 723 }
        case 726: f.fVar61 = f32(f.fVar26); return 725
        case 727: return 190
        case 728: if ((b(((b((f.dVar28) <= (DAT_0012ef60))) != 0) || ((b((0.5) <= (((f.dVar49) + (-(3.5)))))) != 0))) != 0) { return 727 } else { return 726 }
        case 729: return 194
        case 730: f.fVar61 = f32(((7.0) - (f.param_6))); return 729
        case 731: if ((b(((b(((b(((b((f.fVar35) < (1.0))) != 0) && ((b((f.fVar37) < (f.param_6))) != 0))) != 0) && ((b((((f.dVar89) + (-(3.5)))) < (0.0))) != 0))) != 0) && ((b((f.dVar28) < (DAT_0012ef60))) != 0))) != 0) { return 730 } else { return 728 }
        case 732: if ((b((0.0) <= (((f.dVar29) + (-(3.5)))))) != 0) { return 214 } else { return 731 }
        case 733: return 215
        case 734: if ((b((((f.dVar89) + (-(3.9)))) < (0.0))) != 0) { return 733 } else { return 600 }
        case 735: f.fVar66 = f32(0.0); return 734
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep23(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 736: return 218
        case 737: return 217
        case 738: f.dVar49 = ((7.8) - (f.dVar89)); return 737
        case 739: return 216
        case 740: if ((b((f.fVar37) <= (1.0))) != 0) { return 739 } else { return 738 }
        case 741: return 220
        case 742: if ((b(((b((f.dVar28) <= (DAT_0012ef60))) != 0) || ((b((0.5) <= (((f.dVar49) + (-(3.9)))))) != 0))) != 0) { return 741 } else { return 740 }
        case 743: if ((b(((b(((b((1.0) <= (f.fVar35))) != 0) || ((b((f.param_6) <= (f.fVar37))) != 0))) != 0) || ((b(((b((0.0) <= (((f.dVar89) + (-(3.9)))))) != 0) || ((b((DAT_0012ef60) <= (f.dVar28))) != 0))) != 0))) != 0) { return 742 } else { return 736 }
        case 744: if ((b((((f.dVar29) + (-(3.9)))) < (0.0))) != 0) { return 743 } else { return 735 }
        case 745: if ((b(((b((6.0) <= (f.fVar93))) != 0) || ((b((9.0) <= (f.local_17c))) != 0))) != 0) { return 732 } else { return 744 }
        case 746: if ((b((1.0) <= (f.fVar76))) != 0) { return 718 } else { return 745 }
        case 747: return 208
        case 748: if ((b((f.fVar37) < (2.0))) != 0) { return 747 } else { return 212 }
        case 749: return 352
        case 750: f.fVar66 = f32(((3.0) - (f.fVar37))); return 749
        case 751: return 352
        case 752: f.fVar66 = f32(((3.0) - (readF32(f.param_1.plus(0x19c))))); return 751
        case 753: if ((b((((f.param_4) + (0.0))) < (3.0))) != 0) { return 210 } else { return 751 }
        case 754: f.fVar66 = f32(0.0); return 753
        case 755: if ((b((0.0) <= (((f.fVar37) + (-(3.0)))))) != 0) { return 754 } else { return 211 }
        case 756: return 352
        case 757: f.fVar66 = f32(((3.0) - (f.fVar26))); return 756
        case 758: return 207
        case 759: if ((b((0.0) <= (((f.fVar26) + (-(3.0)))))) != 0) { return 758 } else { return 209 }
        case 760: return 194
        case 761: f.fVar61 = f32(((6.0) - (f.param_6))); return 760
        case 762: if ((b(((b((((f.fVar37) + (-(3.0)))) < (0.0))) != 0) && ((b(((b((f.param_4) < (1.0))) != 0) || ((b((f.dVar28) < (DAT_0012f040))) != 0))) != 0))) != 0) { return 761 } else { return 759 }
        case 763: if ((b((((f.param_6) + (-(3.0)))) < (0.0))) != 0) { return 762 } else { return 755 }
        case 764: return 212
        case 765: if ((b(((b((f.dVar39) <= (DAT_0012f160))) != 0) || ((b((1.0) <= (f.fVar85))) != 0))) != 0) { return 764 } else { return 763 }
        case 766: if ((b(((b((f.fVar37) < (2.0))) != 0) && ((b((7.0) < (f.fVar93))) != 0))) != 0) { return 208 } else { return 212 }
        case 767: if ((b((7.0) < (f.fVar63))) != 0) { return 748 } else { return 766 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep24(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 768: if ((b(((b((10.0) <= (f.fVar61))) != 0) || ((b(((b((readI32(f.param_1.plus(0x21c))) < (0xd))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = f.fVar76; return f.fVar76 })(); return b((1.2) <= (f.dVar28)) })()) != 0))) != 0))) != 0) { return 715 } else { return 767 }
        case 769: if ((b(((b(((b((4.5) <= (f.fVar80))) != 0) || ((b((readI32(f.param_1.plus(0x1ac))) < (0x19))) != 0))) != 0) || ((b(((b(((b((10.0) <= (f.fVar25))) != 0) || ((b((readI32(f.param_1.plus(0x21c))) < (0x37))) != 0))) != 0) && ((b(((b((DAT_0012ef68) <= (f.dVar39))) != 0) || ((b((1.2) <= (f.fVar76))) != 0))) != 0))) != 0))) != 0) { return 768 } else { return 599 }
        case 770: return 352
        case 771: f.fVar66 = f32(((4.0) - (f.fVar37))); return 770
        case 772: if ((b((((f.dVar89) + (-(4.0)))) < (0.0))) != 0) { return 771 } else { return 770 }
        case 773: f.fVar66 = f32(0.0); return 772
        case 774: f.fVar66 = f32(((4.0) - (f.param_6))); return 770
        case 775: f.fVar66 = f32(((f32((f.fVar61) - (f.fVar37))) * (0.5))); return 770
        case 776: f.fVar61 = f32(((8.0) - (f.param_6))); return 194
        case 777: if ((b((0.0) <= (((f.dVar89) + (-(4.0)))))) != 0) { return 774 } else { return 776 }
        case 778: if ((b(((b((f.param_6) <= (1.0))) != 0) || ((b((0.5) <= (((f.dVar29) + (-(4.0)))))) != 0))) != 0) { return 773 } else { return 777 }
        case 779: f.fVar66 = f32(f32(f.dVar30)); return 770
        case 780: f.dVar30 = ((f.dVar30) - (f.dVar29)); return 196
        case 781: return 199
        case 782: if ((b((f.dVar28) < (0.0))) != 0) { return 781 } else { return 195 }
        case 783: f.dVar30 = DAT_0012f078; return 782
        case 784: f.dVar51 = DAT_0012f258; return 783
        case 785: return 201
        case 786: if ((b(((b((f.param_6) <= (1.0))) != 0) || ((b((0.5) <= (((f.dVar29) + (DAT_0012f0a8))))) != 0))) != 0) { return 785 } else { return 784 }
        case 787: f.dVar78 = DAT_0012f078; return 786
        case 788: f.dVar28 = ((f.dVar89) + (DAT_0012f0a8)); return 787
        case 789: if ((b((DAT_0012ef60) <= (f.fVar76))) != 0) { return 778 } else { return 788 }
        case 790: if ((b(((b(((b(((b(((b((f.fVar61) < (6.0))) != 0) && ((b((0x18) < (readI32(f.param_1.plus(0x21c))))) != 0))) != 0) && ((b((f.fVar35) < (0.7))) != 0))) != 0) && ((b(((b((f.dVar39) < (6.8))) != 0) && ((b((f.fVar81) < (0.5))) != 0))) != 0))) != 0) && ((b((f32((f.fVar79) - (readF32(f.param_1.plus(0x28c))))) < (3.0))) != 0))) != 0) { return 789 } else { return 769 }
        case 791: return 230
        case 792: f.dVar30 = ((DAT_0012f048) - (f.dVar49)); return 791
        case 793: return 352
        case 794: if ((b((0.5) <= (((f.dVar49) + (DAT_0012f298))))) != 0) { return 793 } else { return 191 }
        case 795: f.fVar66 = f32(0.0); return 794
        case 796: return 192
        case 797: if ((b((f.fVar76) < (DAT_0012f040))) != 0) { return 796 } else { return 795 }
        case 798: f.dVar28 = DAT_0012f2a0; return 797
        case 799: return 169
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep25(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 800: if ((b((0.0) <= (((f.dVar89) + (DAT_0012f298))))) != 0) { return 799 } else { return 798 }
        case 801: return 146
        case 802: if ((b((0.5) <= (((f.dVar29) + (DAT_0012f298))))) != 0) { return 801 } else { return 800 }
        case 803: return 352
        case 804: return 230
        case 805: f.dVar30 = ((((f.dVar29) - (f.dVar89))) * (0.5)); return 804
        case 806: f.dVar29 = 4.1; return 805
        case 807: f.dVar29 = ((8.2) - (f.dVar29)); return 805
        case 808: if ((b((0.5) <= (((f.dVar29) + (-(4.1)))))) != 0) { return 806 } else { return 807 }
        case 809: if ((b((((f.dVar89) + (-(4.1)))) < (0.0))) != 0) { return 808 } else { return 803 }
        case 810: f.fVar66 = f32(0.0); return 809
        case 811: return 173
        case 812: f.dVar28 = 8.2; return 811
        case 813: return 176
        case 814: f.dVar30 = 4.1; return 813
        case 815: if ((b((0.0) <= (((f.dVar89) + (-(4.1)))))) != 0) { return 814 } else { return 812 }
        case 816: if ((b((((f.dVar29) + (-(4.1)))) < (0.0))) != 0) { return 815 } else { return 810 }
        case 817: return 175
        case 818: if ((b((10.0) <= (f.fVar25))) != 0) { return 817 } else { return 816 }
        case 819: f.fVar66 = f32(((2.5) - (f.fVar37))); return 803
        case 820: if ((b((((f.dVar89) + (-(2.5)))) < (0.0))) != 0) { return 819 } else { return 803 }
        case 821: f.fVar66 = f32(0.0); return 820
        case 822: return 178
        case 823: if ((b((((f.dVar29) + (-(2.5)))) < (0.0))) != 0) { return 822 } else { return 821 }
        case 824: return 174
        case 825: if ((b((f.fVar25) < (10.0))) != 0) { return 824 } else { return 823 }
        case 826: if ((b((readI32(f.local_1a0)) == (1))) != 0) { return 818 } else { return 825 }
        case 827: return 286
        case 828: f.dVar30 = ((3.5) - (f.dVar89)); return 827
        case 829: if ((b((((f.dVar89) + (-(3.5)))) < (0.0))) != 0) { return 828 } else { return 803 }
        case 830: f.fVar66 = f32(0.0); return 829
        case 831: return 188
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep26(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 832: if ((b((((f.dVar29) + (-(3.5)))) < (0.0))) != 0) { return 831 } else { return 830 }
        case 833: return 286
        case 834: f.dVar30 = ((((f.dVar28) - (f.dVar29))) - (f.dVar89)); return 833
        case 835: return 230
        case 836: f.dVar30 = ((DAT_0012f030) - (f.dVar29)); return 835
        case 837: if ((b((0.0) <= (((f.dVar89) + (DAT_0012f0a0))))) != 0) { return 836 } else { return 173 }
        case 838: f.dVar28 = DAT_0012f260; return 837
        case 839: return 198
        case 840: if ((b((0.0) <= (((f.dVar29) + (DAT_0012f0a0))))) != 0) { return 839 } else { return 838 }
        case 841: if ((b(((b((f.fVar37) <= (2.5))) != 0) || ((b((3.5) <= (f.fVar37))) != 0))) != 0) { return 840 } else { return 832 }
        case 842: if ((b(((b((7.5) <= (f.fVar93))) != 0) || ((b((9.0) <= (f.local_17c))) != 0))) != 0) { return 826 } else { return 841 }
        case 843: return 186
        case 844: if ((b((((f.fVar37) + (-(3.0)))) < (0.0))) != 0) { return 843 } else { return 803 }
        case 845: f.fVar66 = f32(0.0); return 844
        case 846: return 187
        case 847: if ((b((((f.param_6) + (-(3.0)))) < (0.0))) != 0) { return 846 } else { return 845 }
        case 848: return 188
        case 849: return 214
        case 850: if ((b((0.0) <= (((f.dVar29) + (-(3.5)))))) != 0) { return 849 } else { return 848 }
        case 851: if ((b(((b((f.fVar37) < (3.5))) != 0) && ((b((f.dVar45) < (0.3))) != 0))) != 0) { return 174 } else { return 175 }
        case 852: if ((b(((b((7.5) <= (f.fVar93))) != 0) || ((b((f.fVar81) <= (DAT_0012ee90))) != 0))) != 0) { return 842 } else { return 851 }
        case 853: return 185
        case 854: return 184
        case 855: if ((b((1.0) <= (f.fVar76))) != 0) { return 854 } else { return 853 }
        case 856: f.dVar49 = ((3.5) - (f.dVar89)); return 855
        case 857: if ((b(((b((((f.dVar89) + (-(3.5)))) < (0.0))) != 0) && ((b((DAT_0012f280) < (((f.dVar89) + (DAT_0012f0a0))))) != 0))) != 0) { return 856 } else { return 803 }
        case 858: f.fVar66 = f32(0.0); return 857
        case 859: f.fVar66 = f32(((3.5) - (f.fVar37))); return 803
        case 860: if ((b(((b((0.0) <= (((f.dVar89) + (-(3.5)))))) != 0) || ((b((1.0) <= (f.fVar76))) != 0))) != 0) { return 858 } else { return 177 }
        case 861: return 188
        case 862: if ((b((((f.dVar29) + (-(3.5)))) < (0.0))) != 0) { return 861 } else { return 860 }
        case 863: f.fVar66 = f32(((f.fVar66) * (0.5))); return 803
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep27(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 864: if ((b(((b((((f.fVar37) + (-(3.0)))) < (0.0))) != 0) && ((b(((b((DAT_0012f280) < (((f.dVar89) + (DAT_0012f0a0))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(((3.0) - (f.fVar37))); return f32(((3.0) - (f.fVar37))) })(); return b((1.0) <= (f.fVar76)) })()) != 0))) != 0))) != 0) { return 863 } else { return 803 }
        case 865: f.fVar66 = f32(0.0); return 864
        case 866: return 211
        case 867: if ((b(((b((((f.fVar37) + (-(3.0)))) < (0.0))) != 0) && ((b((f.fVar76) < (1.0))) != 0))) != 0) { return 866 } else { return 865 }
        case 868: return 187
        case 869: if ((b((((f.param_6) + (-(3.0)))) < (0.0))) != 0) { return 868 } else { return 867 }
        case 870: if ((b(((b(((b((f.fVar63) <= (8.5))) != 0) && ((b((f.fVar93) <= (8.5))) != 0))) != 0) || ((b((60.0) <= (f.fVar31))) != 0))) != 0) { return 862 } else { return 869 }
        case 871: f.fVar66 = f32(((2.5) - (f.param_6))); return 803
        case 872: return 180
        case 873: f.fVar61 = f32(((5.0) - (f.param_6))); return 872
        case 874: if ((b((((f.dVar89) + (-(2.5)))) < (0.0))) != 0) { return 873 } else { return 871 }
        case 875: f.fVar66 = f32(0.0); return 803
        case 876: if ((b(!((f.bVar12) != 0))) != 0) { return 875 } else { return 803 }
        case 877: f.fVar66 = f32(((2.5) - (f.fVar37))); return 876
        case 878: f.bVar12 = b((b((f.dVar28) < (0.0))) != 0); return 877
        case 879: if ((b(((b((DAT_0012f280) < (f.dVar28))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar28)).isNaN)) != 0)) })()) != 0))) != 0) { return 878 } else { return 877 }
        case 880: f.bVar12 = b((0) != 0); return 879
        case 881: f.fVar66 = f32(((2.5) - (f.fVar37))); return 803
        case 882: if ((b(((b((0.0) <= (f.dVar28))) != 0) || ((b((1.0) <= (f.fVar76))) != 0))) != 0) { return 880 } else { return 881 }
        case 883: if ((b((((f.dVar29) + (-(2.5)))) < (0.0))) != 0) { return 178 } else { return 882 }
        case 884: f.dVar28 = ((f.dVar89) + (-(2.5))); return 883
        case 885: if ((b(((b((f.fVar63) <= (8.5))) != 0) || ((b((f.fVar93) <= (8.5))) != 0))) != 0) { return 870 } else { return 884 }
        case 886: return 189
        case 887: return 177
        case 888: if ((b((0.5) <= (((f.dVar29) + (-(3.5)))))) != 0) { return 887 } else { return 886 }
        case 889: return 352
        case 890: return 206
        case 891: if ((b((((f.param_4) + (0.0))) < (3.5))) != 0) { return 890 } else { return 889 }
        case 892: f.fVar66 = f32(0.0); return 891
        case 893: if ((b(((b((0.0) <= (((f.dVar89) + (-(3.5)))))) != 0) || ((b((1.0) <= (f.fVar76))) != 0))) != 0) { return 892 } else { return 888 }
        case 894: return 190
        case 895: if ((b(((b((0.0) <= (((f.dVar89) + (-(3.5)))))) != 0) || ((b((1.2) <= (f.fVar76))) != 0))) != 0) { return 894 } else { return 886 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep28(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 896: if ((b(((b((0.0) <= (((f.dVar29) + (-(3.5)))))) != 0) || ((b((7.5) <= (f.fVar93))) != 0))) != 0) { return 893 } else { return 895 }
        case 897: return 230
        case 898: f.dVar30 = ((f.dVar30) - (f.dVar29)); return 897
        case 899: f.dVar30 = 3.9; return 176
        case 900: return 286
        case 901: f.dVar30 = ((((7.8) - (f.dVar29))) - (f.dVar89)); return 900
        case 902: if ((b(((b((((f.dVar89) + (-(3.9)))) < (0.0))) != 0) && ((b((f.fVar76) < (0.85))) != 0))) != 0) { return 901 } else { return 899 }
        case 903: return 149
        case 904: f.bVar12 = b((b((f.fVar76) < (1.0))) != 0); return 903
        case 905: f.fVar61 = f32(3.5); return 904
        case 906: f.dVar28 = ((f.dVar89) + (-(3.5))); return 905
        case 907: if ((b((0.0) <= (((f.dVar29) + (-(3.9)))))) != 0) { return 906 } else { return 902 }
        case 908: return 352
        case 909: f.fVar66 = f32(0.0); return 908
        case 910: if ((b(!((f.bVar12) != 0))) != 0) { return 909 } else { return 908 }
        case 911: f.fVar66 = f32(((3.0) - (f.fVar37))); return 910
        case 912: f.bVar12 = b((b((f.fVar61) < (0.0))) != 0); return 911
        case 913: if ((b(((b((f.fVar76) < (1.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar61)).isNaN)) != 0)) })()) != 0))) != 0) { return 912 } else { return 911 }
        case 914: f.bVar12 = b((0) != 0); return 913
        case 915: return 207
        case 916: return 266
        case 917: f.fVar42 = f32(((((6.0) - (f.param_6))) - (f.fVar37))); return 916
        case 918: if ((b(((b((f.fVar61) < (0.0))) != 0) && ((b((f.fVar76) < (0.85))) != 0))) != 0) { return 917 } else { return 915 }
        case 919: if ((b((((f.param_6) + (-(3.0)))) < (0.0))) != 0) { return 918 } else { return 914 }
        case 920: f.fVar61 = f32(((f.fVar37) + (-(3.0)))); return 919
        case 921: if ((b(((b((6.5) <= (f.fVar93))) != 0) && ((b((f.iVar24) < (0x25))) != 0))) != 0) { return 920 } else { return 907 }
        case 922: if ((b((11.0) <= (readF32(f.param_1.plus(0x290))))) != 0) { return 921 } else { return 896 }
        case 923: if ((b((f.fVar63) < (7.5))) != 0) { return 922 } else { return 885 }
        case 924: return 190
        case 925: return 167
        case 926: if ((b(((b((((f.dVar89) + (-(3.5)))) < (0.0))) != 0) && ((b((f.fVar76) < (DAT_0012f010))) != 0))) != 0) { return 925 } else { return 924 }
        case 927: return 214
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep29(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 928: if ((b((0.0) <= (((f.dVar29) + (-(3.5)))))) != 0) { return 927 } else { return 926 }
        case 929: return 172
        case 930: if ((b(((b(((b((4.0) <= (f.fVar79))) != 0) || ((b((f.iVar24) < (0x1f))) != 0))) != 0) || ((b(((b((7.8) < (f.dVar39))) != 0) && ((b(((b((f.iVar24) < (0x31))) != 0) || ((b((0.35) <= (f.fVar76))) != 0))) != 0))) != 0))) != 0) { return 929 } else { return 928 }
        case 931: if ((b(((b(((b((f.fVar25) <= (11.0))) != 0) || ((b((f.fVar93) <= (f.fVar63))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1c4))) != (0.0))) != 0))) != 0) { return 930 } else { return 923 }
        case 932: if ((b((f.iVar24) < (0xc))) != 0) { return 172 } else { return 931 }
        case 933: f.iVar24 = readI32(f.param_1.plus(0x21c)); return 932
        case 934: f.fVar66 = f32(((f32((f.fVar61) - (f.fVar37))) * (0.5))); return 803
        case 935: f.fVar61 = f32(f32((f.fVar61) - (f.param_6))); return 180
        case 936: f.fVar61 = f32(9.0); return 179
        case 937: return 352
        case 938: f.fVar66 = f32(((4.5) - (f.fVar26))); return 937
        case 939: return 150
        case 940: if ((b((0.5) <= (((f.dVar49) + (-(4.5)))))) != 0) { return 939 } else { return 938 }
        case 941: if ((b(((b((0.0) <= (((f.dVar89) + (-(4.5)))))) != 0) || ((b((0.5) <= (f.fVar76))) != 0))) != 0) { return 940 } else { return 936 }
        case 942: return 214
        case 943: if ((b((0.0) <= (((f.dVar29) + (-(4.5)))))) != 0) { return 942 } else { return 941 }
        case 944: return 171
        case 945: if ((b(((b((f.fVar66) <= (2.0))) != 0) && ((b(((b((DAT_0012ef68) <= (f.dVar39))) != 0) || ((b((DAT_0012ef68) <= (f.dVar36))) != 0))) != 0))) != 0) { return 944 } else { return 943 }
        case 946: if ((b(((b(((b((4.5) <= (f.fVar79))) != 0) || ((b((readI32(f.param_1.plus(0x1ac))) < (0x25))) != 0))) != 0) || ((b((f.param_6) <= (3.5))) != 0))) != 0) { return 171 } else { return 945 }
        case 947: f.fVar66 = f32(((3.5) - (f.param_6))); return 803
        case 948: return 179
        case 949: f.fVar61 = f32(7.0); return 948
        case 950: if ((b((((f.dVar89) + (-(3.5)))) < (0.0))) != 0) { return 189 } else { return 190 }
        case 951: return 214
        case 952: if ((b(((b((0.0) <= (((f.dVar29) + (-(3.5)))))) != 0) || ((b((DAT_0012ef60) <= (f.dVar28))) != 0))) != 0) { return 951 } else { return 188 }
        case 953: return 180
        case 954: f.fVar61 = f32(((6.0) - (f.param_6))); return 953
        case 955: return 207
        case 956: if ((b((0.0) <= (((f.fVar37) + (-(3.0)))))) != 0) { return 955 } else { return 954 }
        case 957: return 224
        case 958: f.fVar61 = f32(3.0); return 957
        case 959: return 352
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep30(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 960: if ((b((0.0) <= (((f.fVar37) + (-(3.0)))))) != 0) { return 959 } else { return 186 }
        case 961: f.fVar66 = f32(0.0); return 960
        case 962: if ((b((0.0) <= (((f.param_6) + (-(3.0)))))) != 0) { return 961 } else { return 187 }
        case 963: if ((b(((b((f.dVar28) < (0.35))) != 0) && ((b((8.0) < (f.local_17c))) != 0))) != 0) { return 962 } else { return 952 }
        case 964: return 174
        case 965: return 352
        case 966: f.fVar66 = f32(f32(f.dVar49)); return 965
        case 967: f.dVar49 = ((f.dVar30) - (f.dVar29)); return 185
        case 968: f.dVar49 = ((f.dVar49) * (0.5)); return 185
        case 969: f.dVar49 = ((((f.dVar28) - (f.dVar29))) - (f.dVar89)); return 184
        case 970: return 185
        case 971: f.dVar49 = ((DAT_0012f030) - (f.dVar49)); return 970
        case 972: return 182
        case 973: if ((b((0.5) <= (((f.dVar49) + (DAT_0012f0a0))))) != 0) { return 972 } else { return 971 }
        case 974: if ((b(((b((f.param_6) <= (f.fVar37))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = DAT_0012f260; return DAT_0012f260 })(); return b((0.5) <= (abs(f.fVar76))) })()) != 0))) != 0) { return 973 } else { return 183 }
        case 975: if ((b((0.0) <= (f.dVar28))) != 0) { return 182 } else { return 974 }
        case 976: f.dVar30 = DAT_0012f030; return 975
        case 977: return 201
        case 978: if ((b((0.0) <= (((f.dVar29) + (DAT_0012f0a0))))) != 0) { return 977 } else { return 976 }
        case 979: f.dVar28 = ((f.dVar89) + (DAT_0012f0a0)); return 978
        case 980: return 201
        case 981: return 182
        case 982: return 185
        case 983: f.dVar49 = ((DAT_0012f060) - (f.dVar49)); return 982
        case 984: if ((b((((f.dVar49) + (DAT_0012f288))) < (0.5))) != 0) { return 983 } else { return 981 }
        case 985: return 183
        case 986: if ((b(((b((f.fVar37) < (f.param_6))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = DAT_0012f290; return DAT_0012f290 })(); return b((abs(f.fVar76)) < (0.5)) })()) != 0))) != 0) { return 985 } else { return 984 }
        case 987: if ((b((f.dVar28) < (0.0))) != 0) { return 986 } else { return 981 }
        case 988: f.dVar30 = DAT_0012f060; return 987
        case 989: if ((b((((f.dVar29) + (DAT_0012f288))) < (0.0))) != 0) { return 988 } else { return 980 }
        case 990: f.dVar78 = DAT_0012f060; return 989
        case 991: f.dVar28 = ((f.dVar89) + (DAT_0012f288)); return 990
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep31(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 992: if ((b((f.dVar36) < (6.8))) != 0) { return 991 } else { return 979 }
        case 993: if ((b(((b((f.local_17c) <= (10.0))) != 0) || ((b((f.fVar61) <= (8.0))) != 0))) != 0) { return 992 } else { return 964 }
        case 994: return 352
        case 995: f.fVar66 = f32(f32(((DAT_0012f048) - (f.dVar49)))); return 994
        case 996: if ((b((((f.dVar49) + (DAT_0012f298))) < (0.0))) != 0) { return 995 } else { return 994 }
        case 997: f.fVar66 = f32(0.0); return 996
        case 998: f.fVar66 = f32(f32(((f.dVar28) - (f.dVar89)))); return 994
        case 999: if ((b(((b((f.param_6) <= (f.fVar37))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = DAT_0012f048; return DAT_0012f048 })(); return b((0.0) <= (((f.dVar89) + (DAT_0012f298)))) })()) != 0))) != 0) { return 997 } else { return 181 }
        case 1000: return 169
        case 1001: return 230
        case 1002: f.dVar30 = ((((DAT_0012f048) - (f.dVar29))) * (0.5)); return 1001
        case 1003: f.dVar30 = ((((((DAT_0012f2a0) - (f.dVar29))) - (f.dVar89))) * (0.5)); return 1001
        case 1004: if ((b((1.0) <= (f.fVar35))) != 0) { return 1002 } else { return 1003 }
        case 1005: if ((b(((b((((f.dVar89) + (DAT_0012f298))) < (0.0))) != 0) && ((b((f.dVar28) < (DAT_0012ef60))) != 0))) != 0) { return 1004 } else { return 1000 }
        case 1006: if ((b((((f.dVar29) + (DAT_0012f298))) < (0.0))) != 0) { return 1005 } else { return 999 }
        case 1007: if ((b(((b(((b((f.dVar28) < (DAT_0012f040))) != 0) && ((b((f.fVar63) < (6.5))) != 0))) != 0) && ((b((f.fVar93) < (6.5))) != 0))) != 0) { return 1006 } else { return 993 }
        case 1008: if ((b((f.fVar63) <= (f.fVar93))) != 0) { return 1007 } else { return 963 }
        case 1009: if ((b(((b(((b(((b((6.0) <= (f32((f.fVar25) - (f.param_6))))) != 0) || ((b(((b((readI32(f.param_1.plus(0x21c))) < (0x21))) != 0) || ((b((7.5) <= (f.fVar63))) != 0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = f.fVar76; return f.fVar76 })(); return b((0.6) <= (f.dVar28)) })()) != 0))) != 0) || ((b((7.5) <= (f.fVar93))) != 0))) != 0) { return 946 } else { return 1008 }
        case 1010: if ((b(((b(((b(((b((2.0) <= (f.fVar79))) != 0) || ((b((7.5) <= (f.fVar63))) != 0))) != 0) || ((b((0.5) <= (f.fVar76))) != 0))) != 0) || ((b(((b((7.5) <= (f.fVar93))) != 0) || ((b((readI32(f.param_1.plus(0x1ac))) < (0x3d))) != 0))) != 0))) != 0) { return 1009 } else { return 802 }
        case 1011: f.dVar30 = ((DAT_0012f078) - (f.dVar29)); return 791
        case 1012: return 230
        case 1013: f.dVar30 = ((((((f.dVar28) - (f.dVar29))) - (f.dVar89))) * (0.5)); return 1012
        case 1014: return 352
        case 1015: return 158
        case 1016: if ((b((((f.dVar49) + (DAT_0012f0a8))) < (0.5))) != 0) { return 1015 } else { return 1014 }
        case 1017: f.fVar66 = f32(0.0); return 1016
        case 1018: if ((b(((b((0.35) <= (f.fVar76))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = DAT_0012f258; return DAT_0012f258 })(); return b((0.85) <= (f.fVar35)) })()) != 0))) != 0) { return 1017 } else { return 192 }
        case 1019: if ((b((f.dVar28) < (0.0))) != 0) { return 1018 } else { return 193 }
        case 1020: return 201
        case 1021: if ((b((0.5) <= (((f.dVar29) + (DAT_0012f0a8))))) != 0) { return 1020 } else { return 1019 }
        case 1022: f.dVar78 = DAT_0012f078; return 1021
        case 1023: f.dVar28 = ((f.dVar89) + (DAT_0012f0a8)); return 1022
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep32(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1024: return 170
        case 1025: if ((b(((b((f.fVar48) <= (72.0))) != 0) || ((b((abs(f32((f.fVar63) - (f.fVar93)))) <= (2.0))) != 0))) != 0) { return 1024 } else { return 1023 }
        case 1026: return 170
        case 1027: if ((b((f.fVar48) <= (72.0))) != 0) { return 1026 } else { return 1023 }
        case 1028: if ((b(((b((7.5) <= (f.fVar63))) != 0) || ((b((7.5) <= (f.fVar93))) != 0))) != 0) { return 1025 } else { return 1027 }
        case 1029: if ((b(((b((DAT_0012f068) <= (f.fVar79))) != 0) || ((b((0.6) <= (f.fVar76))) != 0))) != 0) { return 170 } else { return 1028 }
        case 1030: f.fVar79 = f32(f32((f.fVar79) - (readF32(f.param_1.plus(0x28c))))); return 1029
        case 1031: if ((b((2.0) < (f.fVar37))) != 0) { return 1030 } else { return 790 }
        case 1032: f.dVar78 = DAT_0012f030; return 1031
        case 1033: return 286
        case 1034: f.dVar30 = ((((DAT_0012f2a0) - (f.dVar29))) - (f.dVar89)); return 1033
        case 1035: return 230
        case 1036: f.dVar30 = ((DAT_0012f048) - (f.dVar29)); return 1035
        case 1037: return 191
        case 1038: if ((b((((f.dVar49) + (DAT_0012f0a8))) < (0.0))) != 0) { return 1037 } else { return 169 }
        case 1039: if ((b(((b((0.0) <= (f.dVar28))) != 0) || ((b((DAT_0012ef38) <= (f.fVar76))) != 0))) != 0) { return 1038 } else { return 1034 }
        case 1040: return 168
        case 1041: if ((b((0.0) <= (((f.dVar29) + (DAT_0012f298))))) != 0) { return 1040 } else { return 1039 }
        case 1042: f.dVar28 = ((f.dVar89) + (DAT_0012f298)); return 1041
        case 1043: return 229
        case 1044: return 352
        case 1045: if ((b(((b((0.0) <= (f.dVar28))) != 0) || ((b(((b((f.param_6) != (25.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(0.0); return f32(0.0) })(); return b((0.85) <= (f.fVar76)) })()) != 0))) != 0))) != 0) { return 1044 } else { return 1043 }
        case 1046: f.fVar66 = f32(0.0); return 1045
        case 1047: return 159
        case 1048: return 193
        case 1049: return 158
        case 1050: if ((b((((f.dVar49) + (DAT_0012f0a8))) < (0.0))) != 0) { return 1049 } else { return 1048 }
        case 1051: if ((b(((b((f.fVar37) <= (3.5))) != 0) || ((b((f.dVar29) <= (DAT_0012f060))) != 0))) != 0) { return 1050 } else { return 1047 }
        case 1052: return 228
        case 1053: f.dVar30 = ((DAT_0012f258) - (f.dVar29)); return 1052
        case 1054: if ((b(((b((f.dVar28) < (0.0))) != 0) && ((b((f.fVar76) < (DAT_0012ef38))) != 0))) != 0) { return 1053 } else { return 1051 }
        case 1055: if ((b((((f.dVar29) + (DAT_0012f0a8))) < (0.0))) != 0) { return 1054 } else { return 168 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep33(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1056: f.dVar78 = DAT_0012f078; return 1055
        case 1057: f.dVar28 = ((f.dVar89) + (DAT_0012f0a8)); return 1056
        case 1058: if ((b((f.fVar93) < (6.0))) != 0) { return 1057 } else { return 1042 }
        case 1059: return 226
        case 1060: f.fVar42 = f32(7.0); return 1059
        case 1061: return 164
        case 1062: if ((b(((b((0.0) <= (((f.dVar89) + (-(3.5)))))) != 0) || ((b((DAT_0012ef38) <= (f.fVar76))) != 0))) != 0) { return 1061 } else { return 167 }
        case 1063: return 162
        case 1064: if ((b((0.0) <= (((f.dVar29) + (-(3.5)))))) != 0) { return 1063 } else { return 1062 }
        case 1065: if ((b(((b(((b(((b((9.0) <= (f.fVar25))) != 0) || ((b((f.fVar37) <= (3.5))) != 0))) != 0) || ((b((f.dVar29) <= (DAT_0012f060))) != 0))) != 0) || ((b((6.5) <= (f.fVar93))) != 0))) != 0) { return 166 } else { return 1058 }
        case 1066: return 166
        case 1067: if ((b((9.0) <= (f.fVar25))) != 0) { return 1066 } else { return 1058 }
        case 1068: if ((b((f.iVar24) < (0x31))) != 0) { return 1065 } else { return 1067 }
        case 1069: return 190
        case 1070: return 352
        case 1071: f.fVar66 = f32(((3.5) - (f.fVar26))); return 1070
        case 1072: if ((b((((f.dVar49) + (-(3.5)))) < (0.0))) != 0) { return 165 } else { return 1069 }
        case 1073: return 352
        case 1074: f.fVar66 = f32(((f32((f.fVar61) - (f.fVar37))) * (0.5))); return 1073
        case 1075: f.fVar61 = f32(((7.0) - (f.param_6))); return 163
        case 1076: if ((b(((b((((f.dVar89) + (-(3.5)))) < (0.0))) != 0) && ((b((f.fVar76) < (DAT_0012ef38))) != 0))) != 0) { return 1075 } else { return 164 }
        case 1077: return 352
        case 1078: f.fVar66 = f32(0.0); return 1077
        case 1079: if ((b(!((f.bVar12) != 0))) != 0) { return 1078 } else { return 1077 }
        case 1080: f.fVar66 = f32(((3.5) - (f.fVar37))); return 1079
        case 1081: f.bVar12 = b((b((f.param_6) == (25.0))) != 0); return 1080
        case 1082: if ((b(((b((0.85) <= (f.fVar76))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_6)).isNaN)) != 0)) })()) != 0))) != 0) { return 1081 } else { return 1080 }
        case 1083: f.bVar12 = b((1) != 0); return 1082
        case 1084: if ((b((((f.dVar89) + (-(3.5)))) < (0.0))) != 0) { return 1083 } else { return 1077 }
        case 1085: f.fVar66 = f32(0.0); return 1084
        case 1086: if ((b((0.0) <= (((f.param_6) + (-(3.5)))))) != 0) { return 162 } else { return 1076 }
        case 1087: if ((b((DAT_0012ef70) < (f.dVar38))) != 0) { return 1086 } else { return 1068 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep34(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1088: return 169
        case 1089: return 230
        case 1090: f.dVar30 = ((((f.dVar29) - (f.dVar51))) * (0.5)); return 1089
        case 1091: f.dVar51 = f.dVar89; return 161
        case 1092: f.dVar29 = ((DAT_0012f2a0) - (f.dVar29)); return 1091
        case 1093: if ((b((((f.dVar89) + (DAT_0012f298))) < (0.0))) != 0) { return 1092 } else { return 1088 }
        case 1094: return 201
        case 1095: f.dVar28 = ((f.dVar89) + (DAT_0012f298)); return 1094
        case 1096: if ((b((0.5) <= (((f.dVar29) + (DAT_0012f298))))) != 0) { return 160 } else { return 1093 }
        case 1097: if ((b(((b((f.fVar26) <= (f.param_6))) != 0) || ((b((f.fVar34) <= (1.0))) != 0))) != 0) { return 1096 } else { return 1087 }
        case 1098: return 230
        case 1099: f.dVar30 = ((DAT_0012f078) - (f.dVar89)); return 1098
        case 1100: return 352
        case 1101: return 266
        case 1102: f.fVar42 = f32(((((7.0) - (f.fVar42))) - (f.fVar71))); return 1101
        case 1103: if ((b(((b(((b((((f.dVar75) + (-(3.5)))) < (0.0))) != 0) && ((b((((f.dVar30) + (-(3.5)))) < (0.0))) != 0))) != 0) && ((b((f.fVar32) < (0.85))) != 0))) != 0) { return 1102 } else { return 1100 }
        case 1104: f.fVar66 = f32(f32(((((((DAT_0012f258) - (f.dVar30))) - (f.dVar75))) * (0.5)))); return 1100
        case 1105: if ((b(((b(((b((0.0) <= (((f.dVar75) + (DAT_0012f0a8))))) != 0) || ((b((0.0) <= (((f.dVar30) + (DAT_0012f0a8))))) != 0))) != 0) || ((b((0.6) <= (f.fVar32))) != 0))) != 0) { return 1103 } else { return 1104 }
        case 1106: if ((b((0.0) < (f.fVar71))) != 0) { return 1105 } else { return 1100 }
        case 1107: f.fVar66 = f32(0.0); return 1106
        case 1108: if ((b(((b((0.0) <= (((f.dVar89) + (DAT_0012f0a8))))) != 0) || ((b(((b((f.param_6) != (25.0))) != 0) && ((b((0.85) <= (f.fVar76))) != 0))) != 0))) != 0) { return 1107 } else { return 159 }
        case 1109: return 230
        case 1110: f.dVar30 = ((DAT_0012f078) - (f.dVar49)); return 1109
        case 1111: return 230
        case 1112: f.dVar30 = ((DAT_0012f078) - (f.dVar29)); return 1111
        case 1113: if ((b(((b((f.fVar26) <= (f.fVar37))) != 0) || ((b((0.0) <= (((f.dVar49) + (DAT_0012f0a8))))) != 0))) != 0) { return 1112 } else { return 158 }
        case 1114: return 228
        case 1115: f.dVar30 = ((f.dVar30) - (f.dVar29)); return 1114
        case 1116: if ((b(((b((((f.dVar89) + (DAT_0012f0a8))) < (0.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar30 = DAT_0012f258; return DAT_0012f258 })(); return b((f.fVar76) < (DAT_0012f040)) })()) != 0))) != 0) { return 157 } else { return 1113 }
        case 1117: if ((b((((f.dVar29) + (DAT_0012f0a8))) < (0.0))) != 0) { return 1116 } else { return 1108 }
        case 1118: return 230
        case 1119: f.dVar30 = ((DAT_0012f048) - (f.dVar29)); return 1118
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep35(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1120: return 286
        case 1121: f.dVar30 = ((((DAT_0012f2a0) - (f.dVar29))) - (f.dVar89)); return 1120
        case 1122: if ((b((((f.dVar89) + (DAT_0012f298))) < (0.0))) != 0) { return 1121 } else { return 156 }
        case 1123: return 160
        case 1124: if ((b((0.0) <= (((f.dVar29) + (DAT_0012f298))))) != 0) { return 1123 } else { return 1122 }
        case 1125: if ((b(((b((6.8) <= (f.dVar36))) != 0) || ((b((readF32(f.param_1.plus(0x28c))) <= (1.0))) != 0))) != 0) { return 1124 } else { return 1117 }
        case 1126: return 352
        case 1127: f.fVar66 = f32(0.0); return 1126
        case 1128: if ((b(!((f.bVar12) != 0))) != 0) { return 1127 } else { return 1126 }
        case 1129: f.bVar12 = b((b((f.param_12) < (11.5))) != 0); return 155
        case 1130: if ((b(((b((f.fVar37) < (4.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_12)).isNaN)) != 0)) })()) != 0))) != 0) { return 1129 } else { return 155 }
        case 1131: f.bVar12 = b((0) != 0); return 1130
        case 1132: f.fVar66 = f32(f32((f.fVar66) - (f.fVar37))); return 1131
        case 1133: f.fVar66 = f32(4.0); return 1132
        case 1134: return 177
        case 1135: if ((b((((f.dVar89) + (-(3.5)))) < (0.0))) != 0) { return 1134 } else { return 1133 }
        case 1136: return 152
        case 1137: f.fVar61 = f32(7.0); return 1136
        case 1138: return 190
        case 1139: if ((b((0.0) <= (((f.dVar89) + (-(3.5)))))) != 0) { return 1138 } else { return 1137 }
        case 1140: if ((b((((f.dVar29) + (-(3.5)))) < (0.0))) != 0) { return 1139 } else { return 1135 }
        case 1141: f.fVar66 = f32(4.5); return 1132
        case 1142: return 230
        case 1143: f.dVar30 = ((DAT_0012f048) - (f.dVar89)); return 1142
        case 1144: if ((b((((f.dVar89) + (DAT_0012f298))) < (0.0))) != 0) { return 1143 } else { return 1141 }
        case 1145: return 156
        case 1146: return 157
        case 1147: if ((b((((f.dVar89) + (DAT_0012f298))) < (0.0))) != 0) { return 1146 } else { return 1145 }
        case 1148: f.dVar30 = DAT_0012f2a0; return 1147
        case 1149: if ((b((((f.dVar29) + (DAT_0012f298))) < (0.0))) != 0) { return 1148 } else { return 1144 }
        case 1150: return 153
        case 1151: if ((b(((b(((b((9.0) <= (f.local_17c))) != 0) || ((b((f.param_6) == (f.fVar37))) != 0))) != 0) || ((b(((b((0.35) <= (f.fVar76))) != 0) || ((b(((b((7.5) <= (f.fVar63))) != 0) || ((b((7.5) <= (f.fVar93))) != 0))) != 0))) != 0))) != 0) { return 1150 } else { return 1149 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep36(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1152: if ((b((f.iVar24) < (0x2b))) != 0) { return 153 } else { return 154 }
        case 1153: return 163
        case 1154: f.fVar61 = f32(f32((f.fVar61) - (f.param_6))); return 1153
        case 1155: f.fVar61 = f32(9.0); return 152
        case 1156: return 150
        case 1157: if ((b((0.0) <= (((f.dVar89) + (-(4.5)))))) != 0) { return 1156 } else { return 151 }
        case 1158: return 352
        case 1159: f.fVar66 = f32(f.fVar61); return 1158
        case 1160: if ((b(!((f.bVar12) != 0))) != 0) { return 1159 } else { return 1158 }
        case 1161: f.fVar66 = f32(((4.5) - (f.fVar37))); return 1160
        case 1162: f.bVar12 = b((b((f.param_12) < (11.5))) != 0); return 1161
        case 1163: if ((b(((b((f.fVar37) < (4.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_12)).isNaN)) != 0)) })()) != 0))) != 0) { return 1162 } else { return 1161 }
        case 1164: f.bVar12 = b((0) != 0); return 1163
        case 1165: f.fVar66 = f32(((4.5) - (f.fVar37))); return 1158
        case 1166: if ((b((0.0) <= (((f.dVar89) + (DAT_0012f298))))) != 0) { return 1164 } else { return 1165 }
        case 1167: if ((b((0.0) <= (((f.dVar29) + (-(4.5)))))) != 0) { return 1166 } else { return 1157 }
        case 1168: f.fVar61 = f32(f32(((3.9) - (f.dVar89)))); return 1167
        case 1169: if ((b(((b(((b((f.param_6) == (f.fVar37))) != 0) && ((b((1.0) < (((4.5) - (f.dVar89))))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar61 = f32(0.0); return f32(0.0) })(); return b((((f.dVar89) + (-(4.5)))) < (0.0)) })()) != 0))) != 0) { return 1168 } else { return 1167 }
        case 1170: f.fVar61 = f32(0.0); return 1169
        case 1171: return 154
        case 1172: if ((b(((b((7.5) <= (f.fVar63))) != 0) || ((b((7.5) <= (f.fVar93))) != 0))) != 0) { return 1171 } else { return 1170 }
        case 1173: if ((b(((b((0x2e) < (f.iVar24))) != 0) && ((b((f.local_17c) < (9.5))) != 0))) != 0) { return 1172 } else { return 1152 }
        case 1174: return 352
        case 1175: return 286
        case 1176: f.dVar30 = ((3.5) - (f.dVar51)); return 1175
        case 1177: if ((b((((f.dVar51) + (-(3.5)))) < (0.0))) != 0) { return 1176 } else { return 1174 }
        case 1178: f.fVar66 = f32(0.0); return 1177
        case 1179: f.fVar66 = f32(((((((((7.0) - (f.fVar68))) - (f.fVar40))) * (0.5))) * (0.5))); return 1174
        case 1180: return 230
        case 1181: f.dVar30 = ((((3.5) - (f.dVar52))) * (0.5)); return 1180
        case 1182: if ((b((0.0) <= (((f.dVar51) + (-(3.5)))))) != 0) { return 1181 } else { return 1179 }
        case 1183: if ((b((0.0) <= (((f.dVar52) + (-(3.5)))))) != 0) { return 1178 } else { return 1182 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep37(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1184: if ((b(((b((f.fVar68) < (f.param_6))) != 0) && ((b((0.0) < (f.fVar68))) != 0))) != 0) { return 1183 } else { return 1173 }
        case 1185: return 145
        case 1186: if ((b(((b((5.3) <= (f.dVar28))) != 0) || ((b(((b((f.iVar24) < (0x25))) != 0) || ((b((6.0) <= (f.fVar61))) != 0))) != 0))) != 0) { return 1185 } else { return 1184 }
        case 1187: if ((b(((b(((b((f.iVar24) < (0x1e))) != 0) || ((b((f.dVar89) <= (DAT_0012f030))) != 0))) != 0) || ((b(((b(((b((5.5) <= (f.fVar61))) != 0) || ((b(((b(((b((DAT_0012f130) <= (f32((f.fVar91) - (f.fVar80))))) != 0) || ((b((6.6) <= (f.dVar28))) != 0))) != 0) || ((b((4.5) <= (f32((readF32(f.param_1.plus(0x290))) - (f.fVar79))))) != 0))) != 0))) != 0) || ((b(((b((f.fVar63) <= (0.0))) != 0) || ((b((f.fVar93) < (f.fVar63))) != 0))) != 0))) != 0))) != 0) { return 1186 } else { return 1125 }
        case 1188: return 352
        case 1189: f.fVar66 = f32(0.0); return 1188
        case 1190: if ((b(!((f.bVar16) != 0))) != 0) { return 1189 } else { return 1188 }
        case 1191: f.fVar66 = f32(f32((f.fVar61) - (f.fVar37))); return 1190
        case 1192: f.bVar16 = b((b((f.dVar28) < (0.0))) != 0); return 1191
        case 1193: if ((b(((f.bVar12) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar16 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar28)).isNaN)) != 0)) })()) != 0))) != 0) { return 1192 } else { return 1191 }
        case 1194: f.bVar16 = b((0) != 0); return 1193
        case 1195: f.bVar12 = b((b((f.fVar37) < (f.param_4))) != 0); return 149
        case 1196: if ((b(((b((f.fVar25) < (8.0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.fVar37)).isNaN)) != 0))) != 0) && ((b(!((b(((f.param_4)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 1195 } else { return 149 }
        case 1197: f.bVar12 = b((0) != 0); return 1196
        case 1198: f.fVar61 = f32(4.5); return 1197
        case 1199: f.dVar28 = ((f.dVar89) + (-(4.5))); return 1198
        case 1200: return 352
        case 1201: f.fVar66 = f32(f32(((3.9) - (f.dVar89)))); return 1200
        case 1202: if ((b(((b((f.fVar37) < (f.param_4))) != 0) && ((b((((f.dVar89) + (-(3.9)))) < (0.0))) != 0))) != 0) { return 1201 } else { return 1199 }
        case 1203: return 352
        case 1204: f.fVar66 = f32(((3.5) - (f.param_4))); return 1203
        case 1205: return 147
        case 1206: if ((b((f.fVar37) < (f.param_4))) != 0) { return 1205 } else { return 1204 }
        case 1207: f.fVar61 = f32(3.5); return 1206
        case 1208: if ((b((((f.dVar41) + (-(3.5)))) < (0.0))) != 0) { return 1207 } else { return 1202 }
        case 1209: return 161
        case 1210: f.dVar29 = 3.5; return 1209
        case 1211: if ((b(((b(((b((0.0) < (f.fVar40))) != 0) && ((b(((b((f32((f.fVar37) - (f.fVar40))) < (1.0))) != 0) && ((b((((f.dVar51) + (-(3.5)))) < (0.0))) != 0))) != 0))) != 0) || ((b(((b((0.0) < (f.fVar71))) != 0) && ((b(((b((3.0) < (f.fVar71))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar51 = f.dVar75; return f.dVar75 })(); return b((((f.dVar75) + (-(3.5)))) < (0.0)) })()) != 0))) != 0))) != 0))) != 0) { return 148 } else { return 1208 }
        case 1212: return 177
        case 1213: return 148
        case 1214: if ((b(((b((0.0) < (f.fVar40))) != 0) && ((b(((b((f32((f.fVar37) - (f.fVar40))) < (1.0))) != 0) && ((b((((f.dVar51) + (-(3.5)))) < (0.0))) != 0))) != 0))) != 0) { return 1213 } else { return 1212 }
        case 1215: if ((b(((b((f.dVar28) < (0.0))) != 0) && ((b((f.local_17c) < (8.0))) != 0))) != 0) { return 1214 } else { return 1211 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep38(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1216: return 177
        case 1217: return 286
        case 1218: f.dVar30 = ((3.5) - (f.dVar49)); return 1217
        case 1219: if ((b((f.fVar26) < (f.fVar37))) != 0) { return 1218 } else { return 1216 }
        case 1220: return 352
        case 1221: f.fVar66 = f32(0.0); return 1220
        case 1222: if ((b(!((f.bVar12) != 0))) != 0) { return 1221 } else { return 1220 }
        case 1223: f.fVar66 = f32(((3.5) - (f.param_4))); return 1222
        case 1224: f.bVar12 = b((b((f.param_4) < (3.5))) != 0); return 1223
        case 1225: if ((b(((b((((f.param_4) + (0.0))) < (3.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.param_4)).isNaN)) != 0)) })()) != 0))) != 0) { return 1224 } else { return 1223 }
        case 1226: f.bVar12 = b((0) != 0); return 1225
        case 1227: return 190
        case 1228: if ((b((f32((f.fVar37) - (f.param_6))) < (0.85))) != 0) { return 1227 } else { return 1226 }
        case 1229: if ((b((0.0) <= (f.dVar28))) != 0) { return 1228 } else { return 1219 }
        case 1230: return 165
        case 1231: if ((b(((b((f.fVar37) < (f.fVar26))) != 0) && ((b((((f.dVar49) + (-(3.5)))) < (0.0))) != 0))) != 0) { return 1230 } else { return 1229 }
        case 1232: return 227
        case 1233: f.fVar42 = f32(((7.0) - (f.param_6))); return 1232
        case 1234: if ((b(((b((f.fVar37) < (f.param_6))) != 0) && ((b((f.dVar28) < (0.0))) != 0))) != 0) { return 1233 } else { return 1231 }
        case 1235: if ((b((((f.dVar29) + (-(3.5)))) < (0.0))) != 0) { return 1234 } else { return 1215 }
        case 1236: f.dVar28 = ((f.dVar89) + (-(3.5))); return 1235
        case 1237: return 155
        case 1238: f.bVar12 = b((b((f.dVar89) < (3.9))) != 0); return 1237
        case 1239: if ((b(((b((((f.dVar89) + (-(4.5)))) < (0.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar89)).isNaN)) != 0)) })()) != 0))) != 0) { return 1238 } else { return 1237 }
        case 1240: f.bVar12 = b((0) != 0); return 1239
        case 1241: f.fVar66 = f32(((4.5) - (f.fVar37))); return 1240
        case 1242: return 150
        case 1243: return 151
        case 1244: if ((b((((f.dVar89) + (-(4.5)))) < (0.5))) != 0) { return 1243 } else { return 1242 }
        case 1245: if ((b(((b((f.fVar76) < (0.5))) != 0) && ((b((((f.dVar29) + (-(4.5)))) < (0.5))) != 0))) != 0) { return 1244 } else { return 1241 }
        case 1246: if ((b(((b(((b(((b((3.5) < (f.fVar37))) != 0) && ((b((f.fVar25) < (10.0))) != 0))) != 0) && ((b((3.5) < (f.param_6))) != 0))) != 0) && ((b((f.fVar93) < (7.0))) != 0))) != 0) { return 1245 } else { return 1236 }
        case 1247: return 213
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep39(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1248: return 352
        case 1249: if ((b((DAT_0012ef70) <= (abs(f32((f.param_6) - (f.fVar37)))))) != 0) { return 1248 } else { return 1247 }
        case 1250: f.fVar66 = f32(0.0); return 1249
        case 1251: return 352
        case 1252: f.fVar66 = f32(f32((f.fVar61) - (f.fVar37))); return 1251
        case 1253: f.fVar66 = f32(((3.0) - (f.fVar26))); return 1251
        case 1254: if ((b((f.fVar37) <= (f.fVar26))) != 0) { return 147 } else { return 1253 }
        case 1255: f.fVar61 = f32(3.0); return 1254
        case 1256: if ((b((f.fVar61) < (0.0))) != 0) { return 1255 } else { return 1250 }
        case 1257: return 209
        case 1258: if ((b(((b((f.fVar37) < (f.fVar26))) != 0) && ((b((((f.dVar49) + (-(3.5)))) < (0.0))) != 0))) != 0) { return 1257 } else { return 1256 }
        case 1259: return 227
        case 1260: f.fVar42 = f32(((6.0) - (f.param_6))); return 1259
        case 1261: if ((b(((b((f.fVar61) < (0.0))) != 0) && ((b((f.fVar37) < (f.param_6))) != 0))) != 0) { return 1260 } else { return 1258 }
        case 1262: return 352
        case 1263: f.fVar66 = f32(0.0); return 1262
        case 1264: if ((b(!((f.bVar12) != 0))) != 0) { return 1263 } else { return 1262 }
        case 1265: f.fVar66 = f32(((3.0) - (f.fVar37))); return 1264
        case 1266: f.bVar12 = b((b((f.fVar61) < (0.0))) != 0); return 1265
        case 1267: if ((b(((b((-(1.0)) < (f.fVar61))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar61)).isNaN)) != 0)) })()) != 0))) != 0) { return 1266 } else { return 1265 }
        case 1268: f.bVar12 = b((0) != 0); return 1267
        case 1269: if ((b((0.0) <= (((f.param_6) + (-(3.0)))))) != 0) { return 1268 } else { return 1261 }
        case 1270: f.fVar61 = f32(((f.fVar37) + (-(3.0)))); return 1269
        case 1271: if ((b(((b((7.8) < (f.dVar36))) != 0) && ((b((readI32(f.param_1.plus(0x1ac))) < (0x36))) != 0))) != 0) { return 1270 } else { return 1246 }
        case 1272: return 230
        case 1273: f.dVar30 = ((DAT_0012f030) - (f.dVar89)); return 1272
        case 1274: if ((b(((b((f.dVar89) < (DAT_0012f050))) != 0) && ((b((((f.dVar89) + (DAT_0012f0a0))) < (0.5))) != 0))) != 0) { return 1273 } else { return 1188 }
        case 1275: f.fVar66 = f32(0.0); return 1274
        case 1276: f.fVar66 = f32(f32(((DAT_0012f030) - (f.dVar29)))); return 1188
        case 1277: return 230
        case 1278: f.dVar30 = ((((((DAT_0012f260) - (f.dVar29))) - (f.dVar89))) * (0.5)); return 1277
        case 1279: if ((b((((f.dVar89) + (DAT_0012f0a0))) < (0.5))) != 0) { return 1278 } else { return 1276 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep40(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1280: if ((b((0.5) <= (((f.dVar29) + (DAT_0012f0a0))))) != 0) { return 1275 } else { return 1279 }
        case 1281: if ((b(((b(((b((f.fVar63) <= (8.0))) != 0) || ((b((f.fVar93) <= (8.0))) != 0))) != 0) || ((b(((b((f.fVar81) <= (-(0.5)))) != 0) || ((b(((b((0x41) < (readI32(f.param_1.plus(0x1ac))))) != 0) || ((b((DAT_0012f030) <= (readF32(f.param_1.plus(0x28c))))) != 0))) != 0))) != 0))) != 0) { return 1271 } else { return 1280 }
        case 1282: f.fVar66 = f32(((4.5) - (f.param_6))); return 1188
        case 1283: return 225
        case 1284: if ((b(((b((((f.dVar89) + (-(4.5)))) < (0.0))) != 0) && ((b((f.fVar76) < (DAT_0012ef70))) != 0))) != 0) { return 1283 } else { return 150 }
        case 1285: return 352
        case 1286: return 223
        case 1287: if ((b((((f.dVar89) + (-(4.5)))) < (0.0))) != 0) { return 1286 } else { return 1285 }
        case 1288: f.fVar66 = f32(0.0); return 1287
        case 1289: if ((b((0.0) <= (((f.dVar29) + (-(4.5)))))) != 0) { return 1288 } else { return 1284 }
        case 1290: if ((b(((b(((b(((b(((b((f.iVar24) < (0x25))) != 0) || ((b((f.dVar29) <= (((f.dVar89) + (DAT_0012f020))))) != 0))) != 0) || ((b((4.0) <= (f32((readF32(f.param_1.plus(0x290))) - (f.fVar79))))) != 0))) != 0) || ((b(((b((7.3) <= (f.dVar36))) != 0) || ((b((DAT_0012ef68) <= (f.dVar39))) != 0))) != 0))) != 0) || ((b((5.0) <= (f.fVar79))) != 0))) != 0) { return 1281 } else { return 1289 }
        case 1291: return 201
        case 1292: f.dVar78 = DAT_0012f048; return 1291
        case 1293: f.dVar28 = ((f.dVar89) + (DAT_0012f298)); return 1292
        case 1294: return 156
        case 1295: return 230
        case 1296: f.dVar30 = ((3.9) - (f.dVar29)); return 1295
        case 1297: if ((b(((b((f.dVar29) < (3.9))) != 0) && ((b((5.3) < (f.dVar28))) != 0))) != 0) { return 1296 } else { return 1294 }
        case 1298: return 352
        case 1299: f.fVar66 = f32(f32(((((((DAT_0012f2a0) - (f.dVar29))) - (f.dVar89))) * (0.5)))); return 1298
        case 1300: if ((b(((b((3.5) < (f.fVar37))) != 0) && ((b((5.3) < (f.dVar28))) != 0))) != 0) { return 1299 } else { return 1297 }
        case 1301: if ((b((((f.dVar89) + (DAT_0012f298))) < (0.0))) != 0) { return 1300 } else { return 1294 }
        case 1302: if ((b((((f.dVar29) + (DAT_0012f298))) < (0.0))) != 0) { return 1301 } else { return 146 }
        case 1303: if ((b(((b(((b((f.fVar37) <= (f.param_6))) != 0) && ((b(((b(((b((f.fVar76) < (1.0))) != 0) && ((b((0x1d) < (f.iVar24))) != 0))) != 0) && ((b((f.local_17c) < (8.5))) != 0))) != 0))) != 0) && ((b(((b((f.fVar61) < (6.0))) != 0) && ((b((f.dVar28) < (5.8))) != 0))) != 0))) != 0) { return 1302 } else { return 1290 }
        case 1304: if ((b((f.param_6) <= (f.fVar37))) != 0) { return 145 } else { return 1187 }
        case 1305: if ((b(((b(((b((f.param_6) <= (f.fVar37))) != 0) || ((b((f.iVar24) < (0x19))) != 0))) != 0) || ((b(((b((5.5) <= (f.fVar61))) != 0) || ((b(((b(((({ () -> Int32 in _ = ({ () -> Double in f.fVar34 = f32(readF32(f.param_1.plus(0x28c))); return f32(readF32(f.param_1.plus(0x28c))) })(); return b(((b((3.5) <= (f32((f.fVar79) - (f.fVar34))))) != 0) || ((b((f.fVar93) < (f.fVar63))) != 0)) })()) != 0) || ((b((0.5) <= (f32((f.fVar37) - (f.fVar34))))) != 0))) != 0) || ((b(((b((6.6) <= (f.dVar28))) != 0) || ((b((4.0) <= (f32((readF32(f.param_1.plus(0x290))) - (f.fVar79))))) != 0))) != 0))) != 0))) != 0))) != 0) { return 1304 } else { return 1097 }
        case 1306: f.iVar24 = readI32(f.param_1.plus(0x21c)); return 1305
        case 1307: if ((b((3.0) < (f.fVar37))) != 0) { return 1306 } else { return 1032 }
        case 1308: f.dVar78 = DAT_0012f048; return 1307
        case 1309: if ((b(((b(((b(((b((f.fVar37) <= (4.0))) != 0) || ((b((f.fVar63) <= (0.0))) != 0))) != 0) || ((b((f.fVar93) <= (0.0))) != 0))) != 0) || ((b(((b(((b((7.5) <= (f.fVar63))) != 0) || ((b((7.5) <= (f.fVar93))) != 0))) != 0) || ((b((2.5) <= (f32((f.fVar79) - (readF32(f.param_1.plus(0x28c))))))) != 0))) != 0))) != 0) { return 1308 } else { return 560 }
        case 1310: f.dVar87 = f.dVar89; return 1309
        case 1311: f.fVar61 = f32(f32((f.local_17c) - (f.param_6))); return 1310
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep41(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1312: return 352
        case 1313: f.fVar66 = f32(((3.0) - (f.fVar37))); return 1312
        case 1314: return 266
        case 1315: f.fVar42 = f32(((((6.0) - (f.fVar68))) - (f.fVar40))); return 1314
        case 1316: if ((b(((b(((b((((f.fVar40) + (-(3.0)))) < (0.5))) != 0) && ((b((((f.fVar68) + (-(3.0)))) < (0.5))) != 0))) != 0) && ((b((f32((f.fVar68) - (f.fVar40))) < (0.85))) != 0))) != 0) { return 1315 } else { return 1312 }
        case 1317: f.fVar66 = f32(0.0); return 1316
        case 1318: if ((b((((f.fVar37) + (-(3.0)))) < (0.5))) != 0) { return 1313 } else { return 1317 }
        case 1319: return 230
        case 1320: f.dVar30 = ((((((((DAT_0012f258) - (f.dVar52))) - (f.dVar51))) * (0.5))) * (0.5)); return 1319
        case 1321: if ((b(((b((((f.dVar51) + (DAT_0012f0a8))) < (0.5))) != 0) && ((b((((f.dVar52) + (DAT_0012f0a8))) < (0.5))) != 0))) != 0) { return 1320 } else { return 1312 }
        case 1322: f.fVar66 = f32(0.0); return 1321
        case 1323: f.fVar66 = f32(f32(((DAT_0012f078) - (f.dVar89)))); return 1312
        case 1324: if ((b((0.5) <= (((f.dVar89) + (DAT_0012f0a8))))) != 0) { return 1322 } else { return 1323 }
        case 1325: if ((b(((b(((b(((b((7.5) <= (f.fVar63))) != 0) || ((b((7.5) <= (f.fVar93))) != 0))) != 0) || ((b((5.5) <= (f.fVar79))) != 0))) != 0) || ((b((readI32(f.param_1.plus(0x1ac))) < (0x25))) != 0))) != 0) { return 1318 } else { return 1324 }
        case 1326: if ((b((5.0) <= (f.fVar37))) != 0) { return 1325 } else { return 1311 }
        case 1327: f.fVar66 = f32(f.fVar61); return 352
        case 1328: if ((b(!((f.bVar12) != 0))) != 0) { return 1327 } else { return 352 }
        case 1329: f.fVar66 = f32(readF32(f.pjVar4)); return 1328
        case 1330: f.bVar12 = b((b((f.fVar61) == (0.0))) != 0); return 1329
        case 1331: if ((b(((b((3.0) < (f32((readF32(f.pjVar4)) + (f.param_4))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar61)).isNaN)) != 0)) })()) != 0))) != 0) { return 1330 } else { return 1329 }
        case 1332: f.bVar12 = b((0) != 0); return 1331
        case 1333: return 352
        case 1334: if ((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) { return 1333 } else { return 248 }
        case 1335: return 352
        case 1336: writeF32(f.pjVar4, f32(f32(f.dVar28))); return 1335
        case 1337: f.dVar28 = ((((2.5) - (f.dVar89))) * (DAT_0012ee70)); return 1336
        case 1338: f.dVar28 = ((((2.8) - (f.dVar89))) * (0.5)); return 1336
        case 1339: if ((b((f.dVar89) <= (2.8))) != 0) { return 1337 } else { return 1338 }
        case 1340: writeI32(f.param_1.plus(0x18c), 1); return 1339
        case 1341: if ((b(((b(((b((f.fVar37) < (3.5))) != 0) && ((b((2.5) < (f.fVar37))) != 0))) != 0) && ((b(((b((f.fVar61) == (0.0))) != 0) && ((b((2.5) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0) { return 1340 } else { return 1334 }
        case 1342: f.fVar66 = f32(f.fVar61); return 1341
        case 1343: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.6, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1342
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep42(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1344: return 254
        case 1345: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 1344
        case 1346: return 246
        case 1347: f.dVar29 = ((f.dVar29) * (f.dVar30)); return 1346
        case 1348: return 245
        case 1349: if ((b((f.dVar28) < (f.dVar51))) != 0) { return 1348 } else { return 247 }
        case 1350: f.dVar30 = DAT_0012ee70; return 1349
        case 1351: writeI32(f.param_1.plus(0x18c), 1); return 1350
        case 1352: f.dVar29 = ((DAT_0012f030) - (f.dVar51)); return 1351
        case 1353: if ((b(((b(((b((DAT_0012f030) < (f.dVar51))) != 0) && ((b((f.dVar51) < (DAT_0012f048))) != 0))) != 0) && ((b((DAT_0012f030) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) { return 1352 } else { return 1345 }
        case 1354: return 352
        case 1355: f.fVar66 = f32(f.fVar61); return 1354
        case 1356: writeF32(f.pjVar4, f32(f32(f.dVar29))); return 1355
        case 1357: f.dVar29 = ((((3.3) - (f.dVar89))) * (DAT_0012ee70)); return 246
        case 1358: return 247
        case 1359: f.dVar30 = 0.5; return 1358
        case 1360: f.dVar29 = ((f.dVar28) - (f.dVar89)); return 245
        case 1361: if ((b((f.dVar28) < (f.dVar89))) != 0) { return 1360 } else { return 1357 }
        case 1362: writeI32(f.param_1.plus(0x18c), 1); return 1361
        case 1363: if ((b(((b((f.fVar37) < (4.5))) != 0) && ((b(((b(((b((3.3) < (f.dVar89))) != 0) && ((b((f.fVar61) == (0.0))) != 0))) != 0) && ((b((3.3) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0) { return 1362 } else { return 1353 }
        case 1364: f.dVar28 = DAT_0012f050; return 1363
        case 1365: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.2, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1364
        case 1366: if ((b(((b((f.dVar39) <= (7.8))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0) && ((b(((b((f.dVar39) <= (DAT_0012f0b0))) != 0) || ((b((f.dVar36) <= (DAT_0012f0b0))) != 0))) != 0))) != 0))) != 0) { return 1365 } else { return 1343 }
        case 1367: return 352
        case 1368: f.fVar66 = f32(f.fVar61); return 1367
        case 1369: writeF32(f.pjVar4, f32(0.0)); return 1368
        case 1370: if ((b(((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) || ((b(((b((f.fVar61) != (0.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(readF32(f.pjVar4)); return f32(readF32(f.pjVar4)) })(); return b((f32((readF32(f.pjVar4)) + (f.param_4))) <= (3.0)) })()) != 0))) != 0))) != 0) { return 1369 } else { return 1367 }
        case 1371: f.fVar26 = f32(f.fVar67); return 1370
        case 1372: f.fVar66 = f32(f.fVar61); return 1367
        case 1373: writeF32(f.pjVar4, f32(f32(f.dVar28))); return 1372
        case 1374: f.dVar28 = ((((3.3) - (f.dVar89))) * (DAT_0012ee70)); return 1373
        case 1375: f.dVar28 = ((((f.dVar28) - (f.dVar89))) * (0.5)); return 1373
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep43(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1376: if ((b((f.dVar89) <= (f.dVar28))) != 0) { return 1374 } else { return 1375 }
        case 1377: writeI32(f.param_1.plus(0x18c), 1); return 1376
        case 1378: if ((b(((b(((b((4.5) <= (f.fVar32))) != 0) || ((b((f.dVar89) <= (3.3))) != 0))) != 0) || ((b(((b((f.fVar61) != (0.0))) != 0) || ((b(((b((f.fVar76) <= (DAT_0012ef70))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (DAT_0012f030))) != 0))) != 0))) != 0))) != 0) { return 1371 } else { return 1377 }
        case 1379: f.dVar28 = DAT_0012f050; return 1378
        case 1380: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.5, 1.0, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1379
        case 1381: f.fVar67 = f32(f.fVar26); return 1380
        case 1382: if ((b(((b(((b((f.fVar85) < (8.0))) != 0) && ((b(((b((36.0) < (f.fVar48))) != 0) || ((b((f.fVar63) < (6.5))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1c4))) < (0.3))) != 0))) != 0) { return 1381 } else { return 1366 }
        case 1383: return 243
        case 1384: f.fVar67 = f32(f.fVar71); return 1383
        case 1385: f.fVar32 = f32(1.0); return 1384
        case 1386: return 244
        case 1387: if ((b(((b((6.5) < (f.fVar93))) != 0) || ((b(((b(((b((4.8) <= (f.dVar75))) != 0) || ((b((f.fVar71) <= (3.5))) != 0))) != 0) || ((b((DAT_0012f160) <= (f.dVar39))) != 0))) != 0))) != 0) { return 1386 } else { return 1385 }
        case 1388: f.fVar67 = f32(4.3); return 1383
        case 1389: f.fVar32 = f32(0.9); return 1388
        case 1390: if ((b(((b(((b(((b((f.fVar48) < (60.0))) != 0) && ((b(((b((5.0) <= (f.fVar80))) != 0) || ((b((7.0) <= (f.fVar63))) != 0))) != 0))) != 0) || ((b((DAT_0012ef70) <= (f.fVar67))) != 0))) != 0) || ((b(((b((7.0) <= (f.fVar63))) != 0) || ((b((7.5) <= (f.fVar93))) != 0))) != 0))) != 0) { return 1387 } else { return 1389 }
        case 1391: if ((f.bVar1) != 0) { return 1390 } else { return 244 }
        case 1392: return 243
        case 1393: f.fVar67 = f32(4.2); return 1392
        case 1394: f.fVar32 = f32(0.8); return 1393
        case 1395: if ((b(((b(((b((3.5) < (f.fVar37))) != 0) && ((b((3.5) < (f.fVar40))) != 0))) != 0) && ((b(((b((3.5) < (f.fVar83))) != 0) && ((b(((b(((b((3.5) < (f.fVar61))) != 0) && ((b((54.0) < (f.fVar48))) != 0))) != 0) && ((b((f.fVar63) < (9.0))) != 0))) != 0))) != 0))) != 0) { return 1394 } else { return 1391 }
        case 1396: return 352
        case 1397: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, f.fVar32, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1396
        case 1398: f.fVar67 = f32(4.7); return 243
        case 1399: f.fVar32 = f32(0.8); return 1398
        case 1400: if ((b(((b(((b(((b((f.fVar84) < (1.0))) != 0) && ((b((f.fVar67) < (1.0))) != 0))) != 0) && ((b((f.local_17c) < (12.0))) != 0))) != 0) && ((b(((b(((b((f.fVar85) < (6.0))) != 0) && ((b((72.0) < (f.fVar48))) != 0))) != 0) && ((b((f.fVar93) < (7.0))) != 0))) != 0))) != 0) { return 1399 } else { return 1395 }
        case 1401: return 333
        case 1402: f.auVar50 = f32(f.param_5); return 1401
        case 1403: f.fVar81 = f32(3.0); return 1402
        case 1404: f.fVar67 = f32(1.2); return 1403
        case 1405: return 352
        case 1406: if ((b(((b((f.param_6) <= (f.fVar68))) != 0) || ((b((((f.dVar52) + (DAT_0012f0a0))) == (0.0))) != 0))) != 0) { return 1405 } else { return 1404 }
        case 1407: return 324
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep44(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1408: f.fVar62 = f32(3.2); return 1407
        case 1409: f.fVar67 = f32(1.2); return 1408
        case 1410: if ((b((((f.dVar29) + (DAT_0012f0a0))) < (0.5))) != 0) { return 242 } else { return 1406 }
        case 1411: return 324
        case 1412: f.fVar62 = f32(3.0); return 1411
        case 1413: f.fVar67 = f32(1.2); return 1412
        case 1414: return 242
        case 1415: if ((b((((f.dVar29) + (DAT_0012f0a0))) < (0.5))) != 0) { return 1414 } else { return 1413 }
        case 1416: if ((b((f.fVar48) <= (24.0))) != 0) { return 1415 } else { return 1410 }
        case 1417: return 324
        case 1418: f.fVar62 = f32(2.2); return 1417
        case 1419: f.fVar67 = f32(1.3); return 1418
        case 1420: if ((b((13.0) <= (readF32(f.param_1.plus(0x168))))) != 0) { return 1419 } else { return 1416 }
        case 1421: return 241
        case 1422: f.fVar67 = f32(3.5); return 1421
        case 1423: f.fVar62 = f32(1.0); return 1422
        case 1424: if ((b((f.fVar72) < (10.0))) != 0) { return 1423 } else { return 1420 }
        case 1425: return 352
        case 1426: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar32, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, f.fVar62, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1425
        case 1427: f.fVar67 = f32(3.0); return 241
        case 1428: f.fVar62 = f32(1.2); return 1427
        case 1429: f.fVar67 = f32(2.5); return 241
        case 1430: f.fVar62 = f32(1.3); return 1429
        case 1431: if ((b(((b((f.fVar76) <= (0.5))) != 0) || ((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0))) != 0) { return 1428 } else { return 1430 }
        case 1432: f.fVar67 = f32(3.9); return 241
        case 1433: f.fVar62 = f32(0.95); return 1432
        case 1434: if ((b(((b((DAT_0012ef70) <= (f.fVar62))) != 0) || ((b((7.0) <= (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) { return 1431 } else { return 1433 }
        case 1435: if ((b((48.0) < (f.fVar48))) != 0) { return 1434 } else { return 1424 }
        case 1436: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 4.7, 0.5, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1435
        case 1437: if ((b(((b(((b(((b((3.0) < (f.fVar80))) != 0) && ((b((f.fVar85) < (6.0))) != 0))) != 0) && ((b((48.0) < (f.fVar48))) != 0))) != 0) && ((b(((b((f.fVar72) < (11.0))) != 0) && ((b((f32((f.fVar33) - (f.fVar42))) < (1.2))) != 0))) != 0))) != 0) { return 1436 } else { return 1435 }
        case 1438: f.fVar66 = f32(0.0); return 1437
        case 1439: return 185
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep45(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1440: f.dVar49 = ((2.3) - (f.dVar49)); return 1439
        case 1441: return 352
        case 1442: f.fVar66 = f32(f32(((f.dVar29) + (-(2.3))))); return 1441
        case 1443: if ((b((0.5) <= (((f.dVar49) + (-(2.3)))))) != 0) { return 1442 } else { return 1440 }
        case 1444: f.dVar49 = ((((((4.6) - (f.dVar29))) - (f.dVar89))) * (0.5)); return 1439
        case 1445: if ((b(((b((0.5) <= (((f.dVar89) + (-(2.3)))))) != 0) || ((b((DAT_0012ef70) <= (f.fVar76))) != 0))) != 0) { return 1443 } else { return 1444 }
        case 1446: return 352
        case 1447: if ((b((0.5) <= (((f.dVar29) + (-(2.3)))))) != 0) { return 1446 } else { return 1445 }
        case 1448: return 324
        case 1449: f.fVar67 = f32(1.2); return 1448
        case 1450: f.fVar62 = f32(3.0); return 1449
        case 1451: f.fVar62 = f32(3.5); return 1449
        case 1452: if ((b((readI32(f.param_1.plus(0x21c))) < (0x19))) != 0) { return 1450 } else { return 1451 }
        case 1453: f.fVar62 = f32(3.9); return 1449
        case 1454: if ((b((readI32(f.param_1.plus(0x21c))) < (0x25))) != 0) { return 1452 } else { return 1453 }
        case 1455: if ((b(((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0) || ((b(((b((72.0) <= (f.fVar48))) != 0) && ((b((f.fVar67) <= (0.6))) != 0))) != 0))) != 0) { return 1454 } else { return 1447 }
        case 1456: return 241
        case 1457: f.fVar62 = f32(1.2); return 1456
        case 1458: f.fVar67 = f32(3.2); return 1457
        case 1459: f.fVar67 = f32(3.0); return 1457
        case 1460: if ((b((f.local_17c) <= (12.0))) != 0) { return 1458 } else { return 1459 }
        case 1461: if ((b(((b((f.fVar33) < (f.param_6))) != 0) && ((b((f.fVar48) < (60.0))) != 0))) != 0) { return 1460 } else { return 1455 }
        case 1462: if ((b((f.fVar42) <= (1.0))) != 0) { return 1461 } else { return 1438 }
        case 1463: return 243
        case 1464: f.fVar67 = f32(3.0); return 1463
        case 1465: f.fVar32 = f32(1.2); return 1464
        case 1466: f.fVar67 = f32(4.5); return 1463
        case 1467: f.fVar32 = f32(0.5); return 1466
        case 1468: return 324
        case 1469: f.fVar62 = f32(3.5); return 1468
        case 1470: f.fVar67 = f32(0.55); return 1469
        case 1471: return 324
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep46(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1472: f.fVar62 = f32(3.2); return 1471
        case 1473: f.fVar67 = f32(0.55); return 1472
        case 1474: if ((b(((b((f.dVar75) < (DAT_0012f030))) != 0) && ((b((f.fVar48) < (36.0))) != 0))) != 0) { return 1473 } else { return 1470 }
        case 1475: return 239
        case 1476: f.fVar67 = f32(0.55); return 1475
        case 1477: if ((b(((b((8.0) <= (f.fVar63))) != 0) || ((b(((b((7.0) <= (f.fVar63))) != 0) && ((b((8.0) <= (f.fVar93))) != 0))) != 0))) != 0) { return 1476 } else { return 1474 }
        case 1478: return 240
        case 1479: return 324
        case 1480: f.fVar62 = f32(4.0); return 1479
        case 1481: f.fVar67 = f32(1.0); return 1480
        case 1482: if ((b((1.5) < (f.fVar81))) != 0) { return 1481 } else { return 1478 }
        case 1483: if ((b(((b((30.0) < (f.fVar48))) != 0) && ((b((f.fVar25) < (10.5))) != 0))) != 0) { return 1482 } else { return 1477 }
        case 1484: f.fVar67 = f32(1.0); return 1469
        case 1485: return 324
        case 1486: f.fVar62 = f32(3.0); return 1485
        case 1487: f.fVar67 = f32(1.2); return 239
        case 1488: if ((b(((b((1.5) < (f.fVar86))) != 0) && ((b((7.0) < (f.fVar63))) != 0))) != 0) { return 1487 } else { return 240 }
        case 1489: if ((b(((b((8.0) <= (f.fVar85))) != 0) || ((b((f.fVar86) <= (1.0))) != 0))) != 0) { return 1483 } else { return 1488 }
        case 1490: return 241
        case 1491: f.fVar67 = f32(4.2); return 1490
        case 1492: f.fVar62 = f32(0.55); return 1491
        case 1493: if ((b(((b(((b((f.fVar35) < (1.0))) != 0) && ((b((f.fVar85) < (6.5))) != 0))) != 0) && ((b(((b((60.0) < (f.fVar48))) != 0) && ((b((f.fVar25) < (9.0))) != 0))) != 0))) != 0) { return 1492 } else { return 1489 }
        case 1494: if ((b(((b(((b(((b((6.5) <= (f.fVar85))) != 0) || ((b((1.0) <= (f.fVar84))) != 0))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0) || ((b((DAT_0012ef68) <= (f.dVar39))) != 0))) != 0) { return 1493 } else { return 1467 }
        case 1495: if ((b((12.0) < (f.local_17c))) != 0) { return 1465 } else { return 1494 }
        case 1496: if ((b((2.0) < (f.fVar42))) != 0) { return 1495 } else { return 1462 }
        case 1497: return 241
        case 1498: f.fVar62 = f32(1.0); return 1497
        case 1499: f.fVar67 = f32(3.5); return 1498
        case 1500: f.fVar67 = f32(3.0); return 1498
        case 1501: if ((b(((b(((b((f.fVar63) <= (9.0))) != 0) || ((b((3.0) <= (f.fVar71))) != 0))) != 0) || ((b((f.fVar72) <= (14.5))) != 0))) != 0) { return 1499 } else { return 1500 }
        case 1502: return 243
        case 1503: f.fVar67 = f32(3.2); return 1502
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep47(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1504: f.fVar32 = f32(1.2); return 1503
        case 1505: if ((b(((b(((b((f.fVar48) < (48.0))) != 0) && ((b((6.5) < (f.fVar63))) != 0))) != 0) && ((b(((b((8.0) < (f.fVar72))) != 0) || ((b((7.0) < (f.fVar93))) != 0))) != 0))) != 0) { return 1504 } else { return 1501 }
        case 1506: f.fVar67 = f32(3.5); return 1498
        case 1507: f.fVar67 = f32(4.5); return 1498
        case 1508: if ((b(((b(((b((5.0) <= (f.fVar80))) != 0) || ((b((7.0) <= (f.fVar63))) != 0))) != 0) || ((b(((b((f.fVar48) <= (72.0))) != 0) || ((b((60.0) <= (f.fVar31))) != 0))) != 0))) != 0) { return 1506 } else { return 1507 }
        case 1509: return 352
        case 1510: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.5, 1.0, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1509
        case 1511: if ((b((10.0) <= (f.local_17c))) != 0) { return 1510 } else { return 1508 }
        case 1512: return 324
        case 1513: f.fVar62 = f32(4.3); return 1512
        case 1514: f.fVar67 = f32(0.55); return 1513
        case 1515: f.fVar62 = f32(4.7); return 1512
        case 1516: f.fVar67 = f32(0.5); return 1515
        case 1517: if ((b(((b(((b((DAT_0012f160) < (f.dVar39))) != 0) || ((b((f.fVar48) < (66.0))) != 0))) != 0) || ((b((DAT_0012f160) < (f.dVar36))) != 0))) != 0) { return 1514 } else { return 1516 }
        case 1518: if ((b(((b(((b((f.fVar72) < (8.0))) != 0) && ((b((f.fVar63) < (7.5))) != 0))) != 0) && ((b((f.fVar93) < (7.5))) != 0))) != 0) { return 1517 } else { return 1511 }
        case 1519: if ((b(((b(((b((1.0) <= (f32((f.fVar68) - (f.fVar40))))) != 0) || ((b((6.0) <= (f.fVar85))) != 0))) != 0) || ((b((f.fVar48) < (48.0))) != 0))) != 0) { return 1505 } else { return 1518 }
        case 1520: if ((b((3.0) < (f.fVar42))) != 0) { return 1519 } else { return 1496 }
        case 1521: if ((b((f.fVar42) <= (4.0))) != 0) { return 1520 } else { return 1400 }
        case 1522: return 243
        case 1523: f.fVar67 = f32(3.2); return 1522
        case 1524: f.fVar32 = f32(1.2); return 1523
        case 1525: return 241
        case 1526: f.fVar62 = f32(1.2); return 1525
        case 1527: f.fVar67 = f32(3.5); return 1526
        case 1528: f.fVar67 = f32(3.9); return 1526
        case 1529: if ((b(((b((f.dVar75) <= (DAT_0012f038))) != 0) || ((b((f.fVar48) <= (48.0))) != 0))) != 0) { return 1527 } else { return 1528 }
        case 1530: if ((b(((b(((b((42.0) < (f.fVar48))) != 0) && ((b((f.fVar72) < (9.0))) != 0))) != 0) && ((b((f.dVar36) < (7.8))) != 0))) != 0) { return 1529 } else { return 1524 }
        case 1531: f.fVar67 = f32(5.0); return 1522
        case 1532: f.fVar32 = f32(0.75); return 1531
        case 1533: return 238
        case 1534: if ((b((f.fVar72) < (13.0))) != 0) { return 1533 } else { return 1532 }
        case 1535: f.fVar67 = f32(4.2); return 1522
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep48(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1536: f.fVar32 = f32(0.9); return 1535
        case 1537: if ((b((12.0) <= (f.fVar72))) != 0) { return 1534 } else { return 1536 }
        case 1538: if ((b(((b(((b((DAT_0012ef68) <= (f.dVar39))) != 0) || ((b((DAT_0012ef70) <= (f.fVar62))) != 0))) != 0) || ((b(((b((f.fVar48) <= (36.0))) != 0) || ((b((DAT_0012ef68) <= (f.dVar36))) != 0))) != 0))) != 0) { return 1530 } else { return 1537 }
        case 1539: f.fVar67 = f32(5.0); return 1522
        case 1540: f.fVar32 = f32(0.75); return 1539
        case 1541: return 230
        case 1542: f.dVar30 = ((DAT_0012f150) - (f.dVar30)); return 1541
        case 1543: if ((b((f.fVar72) < (13.0))) != 0) { return 238 } else { return 1540 }
        case 1544: return 241
        case 1545: f.fVar67 = f32(4.7); return 1544
        case 1546: f.fVar62 = f32(1.0); return 1545
        case 1547: f.fVar67 = f32(4.3); return 1544
        case 1548: f.fVar62 = f32(0.9); return 1547
        case 1549: if ((b((f.fVar63) <= (6.0))) != 0) { return 1546 } else { return 1548 }
        case 1550: if ((b((f.fVar72) < (12.0))) != 0) { return 1549 } else { return 1543 }
        case 1551: if ((b(((b(((b(((b((6.0) <= (f.fVar85))) != 0) || ((b((DAT_0012ef70) <= (f.fVar67))) != 0))) != 0) || ((b((f.fVar48) <= (48.0))) != 0))) != 0) || ((b((7.5) <= (f.fVar63))) != 0))) != 0) { return 1538 } else { return 1550 }
        case 1552: if ((b((5.0) < (f.fVar42))) != 0) { return 1551 } else { return 1521 }
        case 1553: return 230
        case 1554: f.dVar30 = ((DAT_0012f078) - (f.dVar28)); return 1553
        case 1555: return 352
        case 1556: if ((b((0.5) <= (((f.dVar28) + (DAT_0012f0a8))))) != 0) { return 1555 } else { return 1554 }
        case 1557: f.dVar30 = ((DAT_0012f078) - (f.dVar29)); return 1553
        case 1558: f.dVar30 = ((((((DAT_0012f258) - (f.dVar29))) - (f.dVar89))) * (0.5)); return 1553
        case 1559: if ((b((0.5) <= (((f.dVar89) + (DAT_0012f0a8))))) != 0) { return 1557 } else { return 1558 }
        case 1560: if ((b((0.6) <= (((f.dVar29) + (DAT_0012f0a8))))) != 0) { return 1556 } else { return 1559 }
        case 1561: return 352
        case 1562: f.fVar66 = f32(((5.5) - (f.param_6))); return 1561
        case 1563: if ((b(((b((f.fVar72) < (12.0))) != 0) && ((b((((f.dVar29) + (-(5.5)))) < (0.6))) != 0))) != 0) { return 1562 } else { return 1561 }
        case 1564: return 237
        case 1565: f.dVar30 = 5.3; return 1564
        case 1566: if ((b((((f.dVar29) + (-(5.3)))) < (0.6))) != 0) { return 1565 } else { return 1561 }
        case 1567: if ((b((11.0) <= (f.fVar72))) != 0) { return 1563 } else { return 1566 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep49(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1568: return 230
        case 1569: f.dVar30 = ((f.dVar30) - (f.dVar29)); return 1568
        case 1570: f.dVar30 = 5.1; return 237
        case 1571: if ((b((((f.dVar29) + (-(5.1)))) < (0.6))) != 0) { return 1570 } else { return 1561 }
        case 1572: if ((b((10.0) <= (f.fVar72))) != 0) { return 1567 } else { return 1571 }
        case 1573: f.fVar66 = f32(((5.5) - (f.fVar42))); return 1561
        case 1574: return 230
        case 1575: f.dVar30 = ((DAT_0012f170) - (f.dVar29)); return 1574
        case 1576: if ((b((((f.dVar29) + (DAT_0012f180))) < (0.6))) != 0) { return 1575 } else { return 1573 }
        case 1577: if ((b((9.0) <= (f.fVar72))) != 0) { return 1572 } else { return 1576 }
        case 1578: if ((b((8.0) <= (f.fVar72))) != 0) { return 1577 } else { return 1560 }
        case 1579: return 235
        case 1580: f.fVar67 = f32(3.9); return 1579
        case 1581: return 241
        case 1582: f.fVar62 = f32(1.2); return 1581
        case 1583: f.fVar67 = f32(3.0); return 1582
        case 1584: f.fVar67 = f32(3.5); return 1582
        case 1585: if ((b(((b((8.0) <= (f.fVar93))) != 0) || ((b((readI32(f.param_1.plus(0x21c))) < (0x31))) != 0))) != 0) { return 1583 } else { return 1584 }
        case 1586: if ((b(((b(((b(((b((7.0) <= (f.fVar63))) != 0) || ((b((7.0) <= (f.fVar93))) != 0))) != 0) || ((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0) || ((b((readI32(f.param_1.plus(0x21c))) < (0x31))) != 0))) != 0) { return 1585 } else { return 1580 }
        case 1587: if ((b(((b((DAT_0012ef70) <= (f.fVar62))) != 0) || ((b(((b(((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0) || ((b((readI32(f.param_1.plus(0x21c))) < (0x31))) != 0))) != 0) || ((b((f.dVar89) <= (3.9))) != 0))) != 0))) != 0) { return 1586 } else { return 1578 }
        case 1588: if ((b(((b((6.0) < (f.fVar42))) != 0) && ((b((f.fVar42) < (7.0))) != 0))) != 0) { return 1587 } else { return 1552 }
        case 1589: return 352
        case 1590: return 236
        case 1591: if ((b((((f.dVar29) + (f.dVar28))) < (0.6))) != 0) { return 1590 } else { return 1589 }
        case 1592: return 286
        case 1593: f.dVar30 = ((f.dVar30) - (f.dVar29)); return 1592
        case 1594: f.dVar30 = 5.1; return 236
        case 1595: if ((b(((b((f.fVar72) < (12.0))) != 0) && ((b((((f.dVar29) + (-(5.1)))) < (0.6))) != 0))) != 0) { return 1594 } else { return 1589 }
        case 1596: if ((b(((b((f.fVar72) < (10.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar30 = DAT_0012f170; return DAT_0012f170 })(); _ = ({ () -> Double in f.dVar28 = DAT_0012f180; return DAT_0012f180 })(); return b((f.fVar72) < (11.0)) })()) != 0))) != 0) { return 1591 } else { return 1595 }
        case 1597: f.dVar28 = DAT_0012f0a8; return 1596
        case 1598: f.dVar30 = DAT_0012f078; return 1597
        case 1599: return 236
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep50(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1600: f.dVar30 = 4.5; return 1599
        case 1601: if ((b((((f.dVar29) + (-(4.5)))) < (0.6))) != 0) { return 1600 } else { return 1589 }
        case 1602: if ((b((9.0) <= (f.fVar72))) != 0) { return 1598 } else { return 1601 }
        case 1603: return 243
        case 1604: f.fVar32 = f32(1.2); return 1603
        case 1605: f.fVar67 = f32(3.0); return 235
        case 1606: if ((b(((b((1.0) <= (f.fVar84))) != 0) || ((b((readI32(f.param_1.plus(0x21c))) < (0x31))) != 0))) != 0) { return 1605 } else { return 1602 }
        case 1607: if ((b((7.0) < (f.fVar42))) != 0) { return 1606 } else { return 1588 }
        case 1608: return 230
        case 1609: f.dVar30 = ((f.dVar30) * (f.dVar28)); return 1608
        case 1610: f.dVar30 = ((f.dVar30) - (f.dVar29)); return 234
        case 1611: f.dVar28 = 0.7; return 1610
        case 1612: f.dVar30 = 4.5; return 233
        case 1613: return 352
        case 1614: if ((b((0.5) <= (((f.dVar29) + (-(4.5)))))) != 0) { return 1613 } else { return 1612 }
        case 1615: return 352
        case 1616: return 233
        case 1617: f.dVar30 = 3.5; return 1616
        case 1618: if ((b((((f.dVar29) + (-(3.5)))) < (0.5))) != 0) { return 1617 } else { return 1615 }
        case 1619: if ((b((1.2) <= (abs(f32((f.fVar33) - (f.fVar42)))))) != 0) { return 1618 } else { return 1614 }
        case 1620: return 352
        case 1621: return 266
        case 1622: f.fVar42 = f32(((((9.0) - (f.fVar33))) - (f.fVar68))); return 1621
        case 1623: return 352
        case 1624: f.fVar66 = f32(((3.0) - (f.fVar33))); return 1623
        case 1625: if ((b((f.fVar33) < (3.0))) != 0) { return 1624 } else { return 1623 }
        case 1626: if ((b((0.5) <= (((f.dVar52) + (-(4.5)))))) != 0) { return 1625 } else { return 1622 }
        case 1627: if ((b((f.fVar84) < (1.2))) != 0) { return 1626 } else { return 1620 }
        case 1628: return 231
        case 1629: f.dVar28 = 9.6; return 1628
        case 1630: if ((b((((f.dVar30) + (-(4.8)))) < (0.5))) != 0) { return 232 } else { return 1620 }
        case 1631: if ((b(((b((5.5) <= (f.param_6))) != 0) || ((b((f.fVar42) <= (0.0))) != 0))) != 0) { return 1627 } else { return 1630 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep51(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1632: return 230
        case 1633: f.dVar30 = ((((((((7.8) - (f.dVar29))) - (f.dVar28))) * (0.5))) * (DAT_0012ef70)); return 1632
        case 1634: f.dVar30 = ((((((((DAT_0012f258) - (f.dVar29))) - (f.dVar28))) * (0.5))) * (DAT_0012ef70)); return 1632
        case 1635: return 352
        case 1636: return 286
        case 1637: f.dVar30 = ((((DAT_0012f258) - (f.dVar29))) - (f.dVar89)); return 1636
        case 1638: if ((b((((f.dVar29) + (DAT_0012f0a8))) < (0.5))) != 0) { return 1637 } else { return 1635 }
        case 1639: if ((b((f.fVar33) < (1.0))) != 0) { return 1638 } else { return 1634 }
        case 1640: if ((b((1.0) <= (abs(f32((f.fVar42) - (f.fVar33)))))) != 0) { return 1633 } else { return 1639 }
        case 1641: if ((b((f.param_6) < (4.5))) != 0) { return 1640 } else { return 1631 }
        case 1642: return 352
        case 1643: return 286
        case 1644: f.dVar30 = ((((f.dVar28) - (f.dVar29))) - (f.dVar30)); return 1643
        case 1645: f.dVar28 = 10.6; return 231
        case 1646: return 352
        case 1647: if ((b((6.5) <= (f.param_6))) != 0) { return 1646 } else { return 1645 }
        case 1648: f.dVar28 = 10.2; return 231
        case 1649: if ((b((6.0) <= (f.param_6))) != 0) { return 1647 } else { return 1648 }
        case 1650: return 232
        case 1651: if ((b((f.param_6) < (5.5))) != 0) { return 1650 } else { return 1649 }
        case 1652: if ((b(((b((0.0) < (f.fVar42))) != 0) && ((b((abs(f32((f.fVar42) - (f.param_6)))) < (DAT_0012ef70))) != 0))) != 0) { return 1651 } else { return 1642 }
        case 1653: return 266
        case 1654: f.fVar42 = f32(((6.0) - (f.param_6))); return 1653
        case 1655: if ((b((((f.param_6) + (-(3.0)))) < (0.5))) != 0) { return 1654 } else { return 1642 }
        case 1656: return 230
        case 1657: f.dVar30 = ((((3.9) - (f.dVar29))) * (0.5)); return 1656
        case 1658: if ((b(((b(((b((((f.dVar29) + (-(3.9)))) < (0.5))) != 0) && ((b((f.local_17c) < (12.0))) != 0))) != 0) && ((b((((f.dVar89) + (-(3.9)))) < (0.5))) != 0))) != 0) { return 1657 } else { return 1655 }
        case 1659: if ((b((1.2) < (abs(f32((f.fVar42) - (f.fVar33)))))) != 0) { return 1658 } else { return 1642 }
        case 1660: if ((b((4.5) <= (f.param_6))) != 0) { return 1652 } else { return 1659 }
        case 1661: if ((b(((b((7.0) <= (f.fVar33))) != 0) || ((b((f.dVar28) <= (DAT_0012f018))) != 0))) != 0) { return 1660 } else { return 1641 }
        case 1662: if ((b(((b(((b((3.9) <= (f.dVar28))) != 0) || ((b((f.local_17c) <= (8.0))) != 0))) != 0) || ((b(((b((f.fVar33) <= (2.0))) != 0) && ((b((f.fVar42) <= (2.0))) != 0))) != 0))) != 0) { return 1661 } else { return 1619 }
        case 1663: return 230
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep52(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1664: f.dVar30 = ((((3.9) - (f.dVar28))) * (0.5)); return 1663
        case 1665: f.dVar30 = ((((((DAT_0012f258) - (f.dVar29))) - (f.dVar49))) * (0.5)); return 1663
        case 1666: if ((b(((b((1.0) <= (f.fVar33))) != 0) || ((b((1.5) <= (f.fVar86))) != 0))) != 0) { return 1664 } else { return 1665 }
        case 1667: if ((b(((b(((b((readF32(f.param_1.plus(0xa0))) < (4.0))) != 0) && ((b((1.2) < (readF32(f.param_1.plus(0xa0))))) != 0))) != 0) && ((b(((b((6.0) < (f.local_17c))) != 0) && ((b((f.dVar28) < (3.9))) != 0))) != 0))) != 0) { return 1666 } else { return 1662 }
        case 1668: if ((b((7.5) <= (f.fVar42))) != 0) { return 1667 } else { return 1607 }
        case 1669: f.dVar28 = f.fVar33; return 1668
        case 1670: return 243
        case 1671: f.fVar67 = f32(4.5); return 1670
        case 1672: f.fVar32 = f32(0.5); return 1671
        case 1673: return 241
        case 1674: f.fVar62 = f32(1.2); return 1673
        case 1675: f.fVar67 = f32(3.0); return 1674
        case 1676: f.fVar67 = f32(3.5); return 1674
        case 1677: if ((b(((b((8.0) <= (f.fVar63))) != 0) || ((b((8.0) <= (f.fVar93))) != 0))) != 0) { return 1675 } else { return 1676 }
        case 1678: if ((b(((b((8.0) <= (f.fVar72))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0) { return 1677 } else { return 1672 }
        case 1679: return 352
        case 1680: return 230
        case 1681: f.dVar30 = ((4.8) - (f.dVar29)); return 1680
        case 1682: if ((b((((f.dVar29) + (-(4.8)))) < (0.0))) != 0) { return 1681 } else { return 1679 }
        case 1683: if ((b((4.5) <= (f.param_6))) != 0) { return 1682 } else { return 1678 }
        case 1684: f.fVar67 = f32(4.7); return 1670
        case 1685: f.fVar32 = f32(0.5); return 1684
        case 1686: return 241
        case 1687: f.fVar67 = f32(3.0); return 1686
        case 1688: f.fVar62 = f32(1.2); return 1687
        case 1689: f.fVar67 = f32(2.5); return 1686
        case 1690: f.fVar62 = f32(1.3); return 1689
        case 1691: if ((b(((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0) || ((b(((b((f.fVar67) <= (1.0))) != 0) && ((b((f.fVar85) <= (8.0))) != 0))) != 0))) != 0) { return 1688 } else { return 1690 }
        case 1692: f.fVar67 = f32(3.2); return 1686
        case 1693: f.fVar62 = f32(1.2); return 1692
        case 1694: f.fVar67 = f32(3.5); return 1686
        case 1695: f.fVar62 = f32(1.0); return 1694
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep53(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1696: if ((b((10.0) <= (f.local_17c))) != 0) { return 1693 } else { return 1695 }
        case 1697: if ((b((readI32(f.param_1.plus(0x21c))) < (0x19))) != 0) { return 1691 } else { return 1696 }
        case 1698: if ((b(((b(((b((1.2) <= (f32((f.fVar33) - (f.fVar42))))) != 0) || ((b((11.0) <= (f.local_17c))) != 0))) != 0) || ((b((readI32(f.param_1.plus(0x21c))) < (0x31))) != 0))) != 0) { return 1697 } else { return 1685 }
        case 1699: if ((b((f.local_17c) <= (12.0))) != 0) { return 1683 } else { return 1698 }
        case 1700: if ((b((100.0) <= (f.fVar31))) != 0) { return 1699 } else { return 1669 }
        case 1701: f.fVar32 = f32(f.fVar37); return 1700
        case 1702: f.fVar85 = f32(f32((f.fVar72) - (f.fVar42))); return 1701
        case 1703: return 352
        case 1704: if ((b((f.param_14) < (0x120))) != 0) { return 1703 } else { return 1702 }
        case 1705: f.fVar66 = f32(0.0); return 1704
        case 1706: if ((b(uLt(((f.param_14) &- (6)), 0x11a))) != 0) { return 1326 } else { return 1705 }
        case 1707: f.fVar35 = f32(f32((f.fVar26) - (f.fVar37))); return 1706
        case 1708: f.dVar49 = f.fVar26; return 1707
        case 1709: f.dVar29 = f.param_6; return 1708
        case 1710: return 248
        case 1711: if ((b((f.iVar24) == (1))) != 0) { return 1710 } else { return 352 }
        case 1712: f.fVar66 = f32(f.fVar61); return 1711
        case 1713: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 254
        case 1714: return 352
        case 1715: writeI32(f.param_1.plus(0x18c), 1); return 1714
        case 1716: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 1715
        case 1717: f.fVar66 = f32(f32(((((DAT_0012f030) - (f.dVar28))) * (ARR_0012f2d8[Int(b((DAT_0012f050) < (f.dVar28)))])))); return 1716
        case 1718: if ((b(((b(((b(((b((f.fVar61) == (0.0))) != 0) && ((b((DAT_0012f030) < (f.dVar28))) != 0))) != 0) && ((b((f.dVar28) < (4.3))) != 0))) != 0) && ((b((DAT_0012f030) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) { return 1717 } else { return 1713 }
        case 1719: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1718
        case 1720: f.dVar28 = f.dVar75; return 1719
        case 1721: f.fVar67 = f32(3.2); return 1720
        case 1722: if ((b(!((f.bVar12) != 0))) != 0) { return 1721 } else { return 1720 }
        case 1723: f.fVar67 = f32(2.8); return 1722
        case 1724: f.bVar12 = b((b((f.dVar75) < (2.8))) != 0); return 1723
        case 1725: if ((b(((b((12.0) < (f.fVar72))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar75)).isNaN)) != 0)) })()) != 0))) != 0) { return 1724 } else { return 1723 }
        case 1726: f.bVar12 = b((0) != 0); return 1725
        case 1727: return 336
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep54(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1728: f.auVar53 = f32(f.param_5); return 1727
        case 1729: f.fVar77 = f32(4.7); return 1728
        case 1730: f.fVar67 = f32(0.5); return 1729
        case 1731: return 253
        case 1732: f.fVar67 = f32(0.5); return 1731
        case 1733: if ((b(((b(((b((f.dVar29) < (4.3))) != 0) && ((b((7.0) < (f.fVar25))) != 0))) != 0) && ((b(((b((0.35) < (f.dVar38))) != 0) || ((b((5.8) <= (f.dVar36))) != 0))) != 0))) != 0) { return 1732 } else { return 1730 }
        case 1734: return 252
        case 1735: if ((b(((b(((b((f.fVar71) < (4.0))) != 0) && ((b((0.5) < (f.fVar47))) != 0))) != 0) && ((b((7.0) < (f.fVar63))) != 0))) != 0) { return 1734 } else { return 1733 }
        case 1736: return 260
        case 1737: f.fVar81 = f32(4.2); return 1736
        case 1738: f.fVar67 = f32(0.5); return 1737
        case 1739: if ((b((f.fVar71) < (4.0))) != 0) { return 252 } else { return 1733 }
        case 1740: if ((b((f.dVar38) <= (DAT_0012ef60))) != 0) { return 1735 } else { return 1739 }
        case 1741: f.fVar77 = f32(3.2); return 1728
        case 1742: f.fVar67 = f32(0.55); return 1741
        case 1743: f.fVar77 = f32(4.2); return 1728
        case 1744: f.fVar67 = f32(0.55); return 253
        case 1745: if ((b(((b((f.fVar48) <= (72.0))) != 0) || ((b((f.dVar49) <= (DAT_0012f240))) != 0))) != 0) { return 1742 } else { return 1744 }
        case 1746: if ((b(((b(((b((3.9) <= (f.dVar29))) != 0) || ((b((f.fVar25) <= (7.5))) != 0))) != 0) || ((b((f.fVar63) <= (6.5))) != 0))) != 0) { return 1740 } else { return 1745 }
        case 1747: return 336
        case 1748: f.fVar77 = f32(3.9); return 1747
        case 1749: f.fVar67 = f32(0.45); return 1748
        case 1750: f.fVar77 = f32(3.5); return 1747
        case 1751: f.fVar67 = f32(0.5); return 1750
        case 1752: if ((b(((b((DAT_0012f050) <= (f.dVar75))) != 0) || ((b(((b((3.9) <= (f.dVar29))) != 0) && ((b((f.dVar38) <= (DAT_0012ef60))) != 0))) != 0))) != 0) { return 1749 } else { return 1751 }
        case 1753: f.auVar53 = f32(f.param_5); return 1752
        case 1754: if ((b(((b(((b(((b(((b(((b((f.fVar80) < (4.5))) != 0) && ((b((1.0) < (f.fVar35))) != 0))) != 0) || ((b(((b((f.dVar29) < (DAT_0012f098))) != 0) && ((b((0.7) < (f.fVar35))) != 0))) != 0))) != 0) || ((b(((b((f.dVar29) < (DAT_0012f048))) != 0) && ((b((0.6) < (f.fVar35))) != 0))) != 0))) != 0) && ((b((8.2) < (f.dVar78))) != 0))) != 0) && ((b(((b((f.dVar75) < (DAT_0012f060))) != 0) && ((b((DAT_0012ef38) < (f.dVar38))) != 0))) != 0))) != 0) { return 1753 } else { return 1746 }
        case 1755: return 260
        case 1756: f.fVar81 = f32(3.0); return 1755
        case 1757: f.fVar67 = f32(0.45); return 1756
        case 1758: if ((b(((b(((b((f.fVar80) < (3.5))) != 0) && ((b((5.0) <= (f.fVar93))) != 0))) != 0) && ((b(((b((f.fVar48) < (72.0))) != 0) && ((b((7.0) < (f.fVar25))) != 0))) != 0))) != 0) { return 1757 } else { return 1754 }
        case 1759: if ((b(((b(((b((f.fVar67) < (1.2))) != 0) && ((b((f.dVar29) < (DAT_0012f150))) != 0))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (5.5))) != 0))) != 0) { return 1758 } else { return 1726 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep55(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1760: return 260
        case 1761: f.fVar67 = f32(1.0); return 1760
        case 1762: f.fVar81 = f32(3.5); return 1761
        case 1763: return 336
        case 1764: f.auVar53 = f32(f.param_5); return 1763
        case 1765: f.fVar77 = f32(4.2); return 1764
        case 1766: f.fVar67 = f32(0.55); return 1765
        case 1767: return 251
        case 1768: f.fVar67 = f32(0.55); return 1767
        case 1769: if ((b((7.8) < (f.dVar39))) != 0) { return 1768 } else { return 1766 }
        case 1770: return 250
        case 1771: if ((b(((b(((b((f.fVar72) < (9.5))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (6.0))) != 0))) != 0) && ((b((f.fVar63) < (6.5))) != 0))) != 0) { return 1770 } else { return 1769 }
        case 1772: f.fVar77 = f32(3.5); return 1764
        case 1773: f.fVar67 = f32(1.0); return 251
        case 1774: f.fVar77 = f32(3.0); return 1764
        case 1775: f.fVar67 = f32(1.0); return 1774
        case 1776: if ((b(((b((8.5) <= (f.fVar72))) != 0) || ((b((f.fVar93) <= (8.0))) != 0))) != 0) { return 1773 } else { return 1775 }
        case 1777: if ((b(((b(((b((3.0) <= (f.fVar80))) != 0) || ((b((f.dVar38) <= (DAT_0012f010))) != 0))) != 0) || ((b((f.fVar63) <= (6.0))) != 0))) != 0) { return 1771 } else { return 1776 }
        case 1778: return 260
        case 1779: f.fVar81 = f32(4.7); return 1778
        case 1780: f.fVar67 = f32(0.5); return 1779
        case 1781: if ((b((0.5) <= (((f.param_6) + (-(3.5)))))) != 0) { return 250 } else { return 1777 }
        case 1782: if ((b(((b(((b((4.3) <= (f.dVar29))) != 0) || ((b(((b((f.fVar63) <= (6.0))) != 0) && ((b((f.fVar93) <= (6.0))) != 0))) != 0))) != 0) || ((b(((b((f.fVar80) <= (2.0))) != 0) || ((b(((b((f.dVar38) <= (DAT_0012f040))) != 0) || ((b((f.fVar72) <= (6.8))) != 0))) != 0))) != 0))) != 0) { return 1781 } else { return 1762 }
        case 1783: f.fVar81 = f32(3.0); return 1761
        case 1784: if ((b(((b(((b(((b((3.0) <= (f.fVar80))) != 0) || ((b(((b((f.fVar63) <= (6.0))) != 0) && ((b((f.fVar93) <= (6.0))) != 0))) != 0))) != 0) || ((b((f.dVar38) <= (0.3))) != 0))) != 0) || ((b(((b(((b((f.dVar78) <= (6.8))) != 0) || ((b((f.fVar71) <= (2.5))) != 0))) != 0) || ((b((f.dVar29) <= (DAT_0012ee90))) != 0))) != 0))) != 0) { return 1782 } else { return 1783 }
        case 1785: if ((b(((b(((b((f.fVar33) < (3.0))) != 0) && ((b((f.fVar42) < (3.0))) != 0))) != 0) && ((b((f.fVar63) < (8.5))) != 0))) != 0) { return 1784 } else { return 1759 }
        case 1786: if ((b((f.fVar68) <= (8.0))) != 0) { return 1785 } else { return 352 }
        case 1787: f.fVar66 = f32(0.0); return 1786
        case 1788: f.param_5 = f32(f.auVar53); return 352
        case 1789: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar77, f.fVar67, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1788
        case 1790: f.fVar77 = f32(3.2); return 336
        case 1791: f.fVar67 = f32(1.2); return 1790
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep56(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1792: f.fVar77 = f32(2.5); return 336
        case 1793: f.fVar67 = f32(1.3); return 1792
        case 1794: if ((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0) { return 1791 } else { return 1793 }
        case 1795: f.auVar53 = f32(f.param_5); return 1794
        case 1796: f.fVar67 = f32(0.5); return 336
        case 1797: f.fVar77 = f32(4.5); return 1796
        case 1798: f.fVar77 = f32(4.2); return 1796
        case 1799: if ((b(((b((f.fVar25) <= (10.0))) != 0) || ((b((f.dVar38) <= (0.6))) != 0))) != 0) { return 1797 } else { return 1798 }
        case 1800: f.auVar53 = f32(f.param_5); return 1799
        case 1801: if ((b(((b(((b(((b((DAT_0012ef60) <= (f.fVar32))) != 0) || ((b((DAT_0012ef70) <= (f.fVar67))) != 0))) != 0) || ((b((f.fVar48) <= (36.0))) != 0))) != 0) || ((b(((b((f.dVar29) <= (4.6))) != 0) && ((b((8.5) <= (f.fVar72))) != 0))) != 0))) != 0) { return 1795 } else { return 1800 }
        case 1802: return 352
        case 1803: if ((b((f.fVar31) < (200.0))) != 0) { return 1802 } else { return 1801 }
        case 1804: f.fVar66 = f32(0.0); return 1803
        case 1805: f.auVar53 = f32(f.param_5); return 336
        case 1806: f.fVar77 = f32(3.0); return 265
        case 1807: f.fVar67 = f32(1.2); return 1806
        case 1808: f.fVar77 = f32(2.5); return 265
        case 1809: f.fVar67 = f32(1.3); return 1808
        case 1810: if ((b(((b(((b((f.fVar35) <= (1.2))) != 0) || ((b((DAT_0012f030) <= (f.dVar75))) != 0))) != 0) || ((b(((b((48.0) <= (f.fVar48))) != 0) || ((b(((b((4.5) <= (f.fVar80))) != 0) || ((b((f.fVar25) <= (13.0))) != 0))) != 0))) != 0))) != 0) { return 1807 } else { return 1809 }
        case 1811: return 352
        case 1812: if ((b((f.fVar62) <= (1.0))) != 0) { return 1811 } else { return 1810 }
        case 1813: f.fVar66 = f32(0.0); return 1812
        case 1814: f.fVar67 = f32(0.5); return 336
        case 1815: f.fVar77 = f32(4.2); return 1814
        case 1816: f.fVar77 = f32(4.7); return 1814
        case 1817: if ((b(((b(((b((0.3) < (f.dVar45))) != 0) && ((b((f.dVar49) < (-(0.3)))) != 0))) != 0) || ((b(((b((DAT_0012f200) < (f.dVar45))) != 0) && ((b((f.fVar44) < (f.fVar64))) != 0))) != 0))) != 0) { return 1815 } else { return 1816 }
        case 1818: f.auVar53 = f32(f.param_5); return 1817
        case 1819: if ((b(((b(((b((5.5) <= (f32((f.fVar72) - (f.fVar42))))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0) { return 1813 } else { return 1818 }
        case 1820: if ((b(((b((f.fVar31) <= (180.0))) != 0) || ((b((200.0) <= (f.fVar31))) != 0))) != 0) { return 1804 } else { return 1819 }
        case 1821: return 352
        case 1822: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar81, f.fVar67, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1821
        case 1823: f.fVar67 = f32(0.65); return 259
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep57(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1824: f.fVar81 = f32(4.2); return 1823
        case 1825: f.fVar81 = f32(4.5); return 1823
        case 1826: if ((b(((b(((b((f.dVar89) <= (DAT_0012f060))) != 0) || ((b((f.dVar51) <= (DAT_0012f060))) != 0))) != 0) || ((b((f.dVar82) <= (DAT_0012f060))) != 0))) != 0) { return 1824 } else { return 1825 }
        case 1827: return 352
        case 1828: return 336
        case 1829: f.auVar53 = f32(f.param_5); return 1828
        case 1830: f.fVar77 = f32(3.5); return 1829
        case 1831: f.fVar67 = f32(1.0); return 1830
        case 1832: return 324
        case 1833: f.fVar67 = f32(0.55); return 1832
        case 1834: f.fVar62 = f32(3.9); return 1833
        case 1835: f.fVar62 = f32(3.5); return 1833
        case 1836: if ((b(((b(((b((f.fVar31) <= (84.0))) != 0) || ((b((f.dVar38) <= (DAT_0012ef60))) != 0))) != 0) || ((b(((b((DAT_0012f060) <= (f.dVar75))) != 0) || ((b((f.fVar63) <= (6.5))) != 0))) != 0))) != 0) { return 1834 } else { return 1835 }
        case 1837: if ((b(((b(((b((4.5) <= (f.fVar80))) != 0) || ((b((f.fVar35) <= (DAT_0012ef70))) != 0))) != 0) || ((b((f.dVar38) <= (DAT_0012ef60))) != 0))) != 0) { return 1836 } else { return 1831 }
        case 1838: return 260
        case 1839: f.fVar81 = f32(4.7); return 1838
        case 1840: f.fVar67 = f32(0.4); return 1839
        case 1841: return 352
        case 1842: if ((b(((b((8.0) <= (f.fVar25))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(0.0); return f32(0.0) })(); return b((DAT_0012ef68) <= (f.dVar36)) })()) != 0))) != 0) { return 1841 } else { return 1840 }
        case 1843: f.fVar81 = f32(4.2); return 1838
        case 1844: f.fVar67 = f32(0.55); return 1843
        case 1845: if ((b(((b((f.fVar47) <= (1.0))) != 0) || ((b(((b((f.fVar93) <= (7.0))) != 0) && ((b(((b((f.fVar72) <= (8.0))) != 0) || ((b((f.fVar63) <= (6.5))) != 0))) != 0))) != 0))) != 0) { return 1842 } else { return 1844 }
        case 1846: if ((b(((b(((b((5.3) <= (f.dVar29))) != 0) || ((b(((b((f.dVar38) <= (0.7))) != 0) && ((b((f.fVar93) <= (7.0))) != 0))) != 0))) != 0) || ((b((f.fVar25) <= (9.5))) != 0))) != 0) { return 1845 } else { return 1837 }
        case 1847: f.fVar67 = f32(1.2); return 1829
        case 1848: f.fVar77 = f32(3.0); return 1847
        case 1849: f.fVar77 = f32(3.5); return 1847
        case 1850: if ((b(((b((DAT_0012f230) <= (f.dVar45))) != 0) || ((b((f.dVar49) <= (-(0.3)))) != 0))) != 0) { return 1848 } else { return 1849 }
        case 1851: if ((b(((b(((b((3.0) <= (f.fVar71))) != 0) || ((b((f.fVar25) <= (9.0))) != 0))) != 0) || ((b((f.dVar38) <= (DAT_0012f010))) != 0))) != 0) { return 1846 } else { return 1850 }
        case 1852: return 352
        case 1853: writeI32(f.param_1.plus(0x18c), 1); return 1852
        case 1854: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 1853
        case 1855: f.fVar66 = f32(f32(((((f.dVar28) - (f.dVar75))) * (ARR_0012f2d8[Int(b((DAT_0012f050) < (f.dVar75)))])))); return 1854
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep58(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1856: return 254
        case 1857: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 1856
        case 1858: if ((b(((b(((b((4.3) <= (f.dVar75))) != 0) || ((b((f.dVar75) <= (f.dVar28))) != 0))) != 0) || ((b(((b((f.fVar61) != (0.0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.0))) != 0))) != 0))) != 0) { return 1857 } else { return 1855 }
        case 1859: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.2, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1858
        case 1860: f.dVar28 = DAT_0012f030; return 1859
        case 1861: return 257
        case 1862: f.fVar67 = f32(3.5); return 1861
        case 1863: f.fVar32 = f32(1.0); return 1862
        case 1864: if ((b(((b(((b(((b((f.fVar72) < (12.0))) != 0) && ((b((3.5) < (f.fVar80))) != 0))) != 0) && ((b(((b((f.fVar72) < (10.0))) != 0) || ((b((54.0) < (f.fVar48))) != 0))) != 0))) != 0) && ((b((f.fVar63) < (7.5))) != 0))) != 0) { return 1863 } else { return 1860 }
        case 1865: return 303
        case 1866: f.bVar16 = b((b((f.fVar42) < (3.0))) != 0); return 1865
        case 1867: f.bVar13 = b((b((f.fVar42) == (3.0))) != 0); return 1866
        case 1868: f.bVar12 = b((b(((f.fVar42)).isNaN)) != 0); return 1867
        case 1869: f.fVar42 = f32(f32((f.fVar66) + (f.param_4))); return 1868
        case 1870: f.fVar66 = f32(readF32(f.pjVar4)); return 1869
        case 1871: if ((b((readI32(f.param_1.plus(0x18c))) == (1))) != 0) { return 1870 } else { return 1852 }
        case 1872: f.fVar66 = f32(f.fVar61); return 1871
        case 1873: return 256
        case 1874: f.dVar28 = ((ARR_0012f2d8[Int(b((3.3) < (f.dVar75)))]) * (((3.0) - (f.fVar67)))); return 1873
        case 1875: if ((b(((b(((b(((b((f.dVar75) < (4.6))) != 0) && ((b((3.0) < (f.fVar67))) != 0))) != 0) && ((b((f.fVar61) == (0.0))) != 0))) != 0) && ((b((3.0) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) { return 1874 } else { return 1872 }
        case 1876: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1875
        case 1877: f.fVar67 = f32(f.fVar71); return 1876
        case 1878: if ((b(((b(((b((f.fVar93) <= (8.0))) != 0) || ((b(((b((f.fVar35) <= (DAT_0012ee90))) != 0) && ((b((f.dVar39) <= (DAT_0012f0b0))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.0))) != 0))) != 0) { return 1864 } else { return 1877 }
        case 1879: if ((b(((b(((b(((b(((b(((b((f.fVar35) <= (1.5))) != 0) || ((b((f.dVar82) <= (DAT_0012f070))) != 0))) != 0) || ((b((f.dVar51) <= (DAT_0012f070))) != 0))) != 0) || ((b(((b((0.75) <= (f.fVar32))) != 0) || ((b((f.fVar71) <= (2.5))) != 0))) != 0))) != 0) || ((b((3.0) <= (f.fVar71))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(0.0); return f32(0.0) })(); return b((f.dVar38) <= (DAT_0012ee90)) })()) != 0))) != 0) { return 1878 } else { return 1852 }
        case 1880: return 257
        case 1881: f.fVar32 = f32(1.2); return 1880
        case 1882: f.fVar67 = f32(3.2); return 1881
        case 1883: f.fVar67 = f32(2.5); return 1881
        case 1884: if ((b(((b(((b((f.dVar45) < (0.3))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0) || ((b(((b((f.dVar45) < (0.35))) != 0) && ((b((f.fVar69) < (DAT_0012f178))) != 0))) != 0))) != 0) { return 1882 } else { return 1883 }
        case 1885: return 255
        case 1886: if ((b(((b(((b((54.0) <= (f.fVar48))) != 0) || ((b((f.dVar39) <= (8.2))) != 0))) != 0) || ((b((f.dVar38) <= (1.2))) != 0))) != 0) { return 1885 } else { return 1884 }
        case 1887: f.fVar67 = f32(3.0); return 1881
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep59(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1888: f.fVar67 = f32(3.5); return 1881
        case 1889: if ((b(((b((f.fVar48) <= (60.0))) != 0) || ((b((DAT_0012ef68) <= (f.dVar39))) != 0))) != 0) { return 1887 } else { return 1888 }
        case 1890: if ((b(((b((f.fVar47) <= (1.0))) != 0) || ((b(((b((f.fVar48) <= (60.0))) != 0) && ((b((8.2) <= (f.dVar39))) != 0))) != 0))) != 0) { return 1886 } else { return 1889 }
        case 1891: if ((b(((b((f.fVar71) < (3.0))) != 0) && ((b((9.0) < (f.fVar25))) != 0))) != 0) { return 1890 } else { return 255 }
        case 1892: f.fVar66 = f32(f32(f.dVar28)); return 1852
        case 1893: writeI32(f.param_1.plus(0x18c), 1); return 1892
        case 1894: writeF32(f.param_1.plus(400), f32(f32(f.dVar28))); return 1893
        case 1895: f.dVar28 = ((((2.5) - (f.dVar75))) * (ARR_0012f2e8[Int(b((2.8) < (f.dVar75)))])); return 256
        case 1896: return 262
        case 1897: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 1896
        case 1898: if ((b(((b(((b((3.8) <= (f.dVar75))) != 0) || ((b((f.fVar71) <= (2.5))) != 0))) != 0) || ((b(((b((f.fVar61) != (0.0))) != 0) || ((b(((b((f.fVar76) <= (DAT_0012ef70))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (2.5))) != 0))) != 0))) != 0))) != 0) { return 1897 } else { return 1895 }
        case 1899: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.5, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1898
        case 1900: if ((b(((b(((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0) || ((b((60.0) <= (f.fVar48))) != 0))) != 0) || ((b(((b((f.fVar62) <= (6.0))) != 0) && ((b((f.fVar32) <= (0.6))) != 0))) != 0))) != 0) { return 1891 } else { return 1899 }
        case 1901: return 352
        case 1902: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.5, 0.75, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1901
        case 1903: if ((b(((b(((b(((b((4.3) <= (f.dVar29))) != 0) || ((b((3.5) <= (f.fVar71))) != 0))) != 0) || ((b((f.fVar71) <= (3.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(0.0); return f32(0.0) })(); return b((f.fVar35) <= (1.2)) })()) != 0))) != 0) { return 1902 } else { return 1901 }
        case 1904: if ((b(((b((0.75) < (f.fVar47))) != 0) && ((b(((b((66.0) < (f.fVar48))) != 0) || ((b(((b((f.fVar72) < (10.0))) != 0) || ((b((f.fVar63) < (7.0))) != 0))) != 0))) != 0))) != 0) { return 1903 } else { return 1900 }
        case 1905: if ((b(((b((f.fVar62) < (7.0))) != 0) && ((b(((b((f.fVar67) < (1.0))) != 0) || ((b((f.fVar72) < (10.0))) != 0))) != 0))) != 0) { return 1904 } else { return 1900 }
        case 1906: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, f.fVar32, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1852
        case 1907: f.fVar67 = f32(4.2); return 257
        case 1908: f.fVar32 = f32(0.5); return 1907
        case 1909: if ((b(((b(((b((f.fVar71) <= (3.5))) != 0) && ((b((6.5) <= (f.fVar62))) != 0))) != 0) || ((b(((b((0.5) <= (f.fVar32))) != 0) || ((b(((b((DAT_0012ef60) <= (f.fVar67))) != 0) || ((b((f.fVar48) <= (54.0))) != 0))) != 0))) != 0))) != 0) { return 1905 } else { return 1908 }
        case 1910: f.fVar62 = f32(f32((f.fVar72) - (f.fVar42))); return 1909
        case 1911: if ((b(((b(((b(((b((5.1) <= (f.dVar29))) != 0) || ((b((0.85) <= (f.fVar32))) != 0))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0) { return 1910 } else { return 1851 }
        case 1912: return 260
        case 1913: f.fVar81 = f32(4.5); return 1912
        case 1914: f.fVar67 = f32(0.55); return 1913
        case 1915: f.fVar81 = f32(3.5); return 1912
        case 1916: f.fVar67 = f32(0.55); return 1915
        case 1917: return 336
        case 1918: f.fVar67 = f32(0.55); return 1917
        case 1919: f.fVar77 = f32(3.5); return 1918
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep60(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1920: if ((b(((b((f.fVar71) <= (3.5))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar77 = f32(f.fVar71); return f32(f.fVar71) })(); return b((4.5) <= (f.fVar71)) })()) != 0))) != 0) { return 1919 } else { return 1918 }
        case 1921: f.auVar53 = f32(f.param_5); return 1920
        case 1922: if ((b((DAT_0012f108) <= (f.dVar49))) != 0) { return 1921 } else { return 1916 }
        case 1923: if ((b(((b((f.dVar38) <= (0.85))) != 0) || ((b((f.dVar39) <= (6.8))) != 0))) != 0) { return 1914 } else { return 1922 }
        case 1924: return 352
        case 1925: if ((b(((b((5.5) < (f.fVar80))) != 0) && ((b(((b((6.0) < (f.fVar63))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(0.0); return f32(0.0) })(); return b((6.5) < (f.fVar93)) })()) != 0))) != 0))) != 0) { return 1924 } else { return 1923 }
        case 1926: if ((b(((b(((b((DAT_0012f060) < (f.dVar75))) != 0) && ((b((4.55) < (f.dVar29))) != 0))) != 0) && ((b(((b((54.0) < (f.fVar48))) != 0) || ((b(((b((f.dVar45) < (0.3))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0))) != 0))) != 0) { return 1925 } else { return 1911 }
        case 1927: f.fVar67 = f32(1.0); return 1829
        case 1928: f.fVar77 = f32(3.5); return 1927
        case 1929: f.fVar77 = f32(3.0); return 1927
        case 1930: if ((b(((b(((b((3.3) <= (f.dVar29))) != 0) || ((b(((b((f.fVar63) <= (6.0))) != 0) && ((b((f.fVar93) <= (6.0))) != 0))) != 0))) != 0) || ((b((f.dVar38) <= (DAT_0012f010))) != 0))) != 0) { return 1928 } else { return 1929 }
        case 1931: return 265
        case 1932: f.fVar77 = f32(4.2); return 1931
        case 1933: f.fVar67 = f32(0.4); return 1932
        case 1934: return 265
        case 1935: f.fVar77 = f32(4.7); return 1934
        case 1936: f.fVar67 = f32(0.45); return 1935
        case 1937: if ((b(((b(((b(((b((f.fVar71) <= (3.0))) != 0) || ((b((f.fVar25) <= (8.5))) != 0))) != 0) || ((b((4.0) <= (f.fVar71))) != 0))) != 0) || ((b(((b((f.fVar47) <= (0.5))) != 0) || ((b((DAT_0012f1f8) <= (f.dVar49))) != 0))) != 0))) != 0) { return 1936 } else { return 1933 }
        case 1938: f.fVar67 = f32(0.45); return 1932
        case 1939: return 324
        case 1940: f.fVar67 = f32(0.45); return 1939
        case 1941: f.fVar62 = f32(4.7); return 1940
        case 1942: f.fVar62 = f32(4.2); return 1940
        case 1943: if ((b(((b((f.dVar38) <= (DAT_0012f040))) != 0) || ((b((f.fVar69) <= (DAT_0012f2b0))) != 0))) != 0) { return 1941 } else { return 1942 }
        case 1944: if ((b(((b(((b((f.dVar45) <= (0.3))) != 0) || ((b((-(0.3)) <= (f.dVar49))) != 0))) != 0) && ((b(((b((f.dVar45) <= (DAT_0012f200))) != 0) || ((b((f.fVar64) <= (f.fVar44))) != 0))) != 0))) != 0) { return 1943 } else { return 1938 }
        case 1945: f.fVar67 = f32(0.5); return 1932
        case 1946: if ((b(((b(((b((f.fVar47) <= (0.5))) != 0) && ((b(((b((DAT_0012f050) <= (f.dVar75))) != 0) || ((b((f.dVar38) <= (DAT_0012f040))) != 0))) != 0))) != 0) || ((b((f.dVar36) <= (DAT_0012f160))) != 0))) != 0) { return 1944 } else { return 1945 }
        case 1947: return 258
        case 1948: f.fVar67 = f32(1.0); return 1947
        case 1949: if ((b(((b(((b(((b((f.fVar80) < (4.5))) != 0) && ((b((1.0) < (f.fVar35))) != 0))) != 0) || ((b(((b(((b((f.dVar29) < (DAT_0012f098))) != 0) && ((b((0.7) < (f.fVar35))) != 0))) != 0) || ((b(((b((f.dVar29) < (DAT_0012f048))) != 0) && ((b((DAT_0012f010) < (f.fVar35))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar75) < (DAT_0012f060))) != 0) && ((b(((b((8.2) < (f.dVar78))) != 0) && ((b((0.35) < (f.dVar38))) != 0))) != 0))) != 0))) != 0) { return 1948 } else { return 1946 }
        case 1950: if ((b(((b(((b((5.0) <= (f.fVar80))) != 0) || ((b((f.fVar25) <= (8.0))) != 0))) != 0) || ((b(((b(((b((f.fVar35) <= (0.5))) != 0) && ((b((f.fVar63) <= (7.0))) != 0))) != 0) && ((b((f.dVar36) <= (DAT_0012ef68))) != 0))) != 0))) != 0) { return 1937 } else { return 1949 }
        case 1951: if ((b(((b(((b(((b((f.fVar25) <= (8.5))) != 0) || ((b((4.6) <= (f.dVar29))) != 0))) != 0) || ((b((f.fVar63) < (6.0))) != 0))) != 0) || ((b(((b((3.9) <= (f.dVar75))) != 0) || ((b((f.fVar31) <= (84.0))) != 0))) != 0))) != 0) { return 1950 } else { return 1930 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep61(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1952: if ((b(((b(((b((0.6) <= (f.fVar32))) != 0) || ((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0) || ((b(((b((DAT_0012ef70) <= (f.fVar67))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0))) != 0) { return 1926 } else { return 1951 }
        case 1953: return 260
        case 1954: f.fVar81 = f32(3.2); return 1953
        case 1955: f.fVar67 = f32(0.45); return 1954
        case 1956: if ((b(((b(((b((f.dVar29) < (DAT_0012f030))) != 0) && ((b((f.fVar71) < (3.0))) != 0))) != 0) && ((b((6.5) < (f.fVar93))) != 0))) != 0) { return 1955 } else { return 1952 }
        case 1957: if ((b(((b(((b((f.fVar71) <= (4.0))) != 0) || ((b((f.fVar43) <= (0.3))) != 0))) != 0) || ((b(((b((-(0.7)) <= (f.fVar90))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(0.0); return f32(0.0) })(); return b((-(0.7)) <= (f.fVar73)) })()) != 0))) != 0))) != 0) { return 1956 } else { return 1827 }
        case 1958: return 260
        case 1959: f.fVar81 = f32(3.5); return 1958
        case 1960: f.fVar67 = f32(0.65); return 258
        case 1961: if ((b(((b((f.fVar72) < (9.0))) != 0) && ((b((60.0) < (f.fVar48))) != 0))) != 0) { return 1960 } else { return 1827 }
        case 1962: f.fVar66 = f32(0.0); return 1961
        case 1963: if ((b(((b((f.dVar75) <= (DAT_0012f048))) != 0) || ((b(((b(((b((f.fVar43) <= (1.2))) != 0) && ((b((f.fVar90) <= (1.2))) != 0))) != 0) && ((b((f.fVar73) <= (1.2))) != 0))) != 0))) != 0) { return 1957 } else { return 1962 }
        case 1964: if ((b(((b((f.dVar75) <= (DAT_0012f060))) != 0) || ((b(((b(((b(((b((f.fVar48) <= (54.0))) != 0) || ((b((f.dVar89) <= (3.3))) != 0))) != 0) || ((b((f.dVar51) <= (3.3))) != 0))) != 0) || ((b((f.dVar82) <= (3.3))) != 0))) != 0))) != 0) { return 1963 } else { return 1826 }
        case 1965: f.fVar67 = f32(0.55); return 259
        case 1966: f.fVar81 = f32(4.7); return 1965
        case 1967: if ((b(((b(((b(((b((f.dVar75) < (DAT_0012f078))) != 0) && ((b((3.9) < (f.dVar89))) != 0))) != 0) && ((b((3.9) < (f.dVar51))) != 0))) != 0) && ((b((3.9) < (f.dVar82))) != 0))) != 0) { return 1966 } else { return 1965 }
        case 1968: return 260
        case 1969: f.fVar81 = f32(3.0); return 1968
        case 1970: f.fVar67 = f32(0.85); return 1969
        case 1971: if ((b((f.fVar71) < (2.5))) != 0) { return 1970 } else { return 1967 }
        case 1972: if ((b(((b(((b((readI32(f.param_1.plus(0x24c))) < (1))) != 0) || ((b((((f.param_14) &- (readI32(f.param_1.plus(0x24c))))) < (0x241))) != 0))) != 0) || ((b(((b((DAT_0012f058) <= (f.fVar43))) != 0) || ((b(((b((DAT_0012f058) <= (f.fVar90))) != 0) || ((b((DAT_0012f058) <= (f.fVar73))) != 0))) != 0))) != 0))) != 0) { return 1964 } else { return 1971 }
        case 1973: return 264
        case 1974: if ((b(((b(((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) || ((b((f.fVar61) != (0.0))) != 0))) != 0) || ((b(((b((f32((readF32(f.pjVar4)) + (f.param_4))) <= (3.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(readF32(f.pjVar4)); return f32(readF32(f.pjVar4)) })(); return b((0.5) <= (f32((f32((readF32(f.param_1.plus(0x254))) - (readF32(f.param_1.plus(0x1cc))))) - (f32((readF32(f.param_1.plus(0x1cc))) - (readF32(f.param_1.plus(600)))))))) })()) != 0))) != 0))) != 0) { return 1973 } else { return 1821 }
        case 1975: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 1821
        case 1976: writeI32(f.param_1.plus(0x18c), 1); return 1975
        case 1977: f.fVar66 = f32(f32(((((3.3) - (f.dVar75))) * (f.dVar28)))); return 1976
        case 1978: f.dVar28 = DAT_0012ee70; return 1977
        case 1979: if ((b((f.dVar75) <= (DAT_0012f050))) != 0) { return 1978 } else { return 1977 }
        case 1980: f.dVar28 = 0.5; return 1979
        case 1981: if ((b(((b(((b(((b(((b((f.fVar61) != (0.0))) != 0) || ((b((f.dVar75) <= (3.3))) != 0))) != 0) || ((b((DAT_0012f098) <= (f.dVar75))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x26c))) <= (DAT_0012f218))) != 0) || ((b((((readF32(f.param_1.plus(0x26c))) - (abs(readF32(f.param_1.plus(0x270)))))) <= (DAT_0012f1a8))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.3))) != 0))) != 0) { return 1974 } else { return 1980 }
        case 1982: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 1.0, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 1981
        case 1983: f.fVar67 = f32(3.0); return 1982
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep62(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 1984: if ((b(((b((DAT_0012f1c8) <= (f.dVar45))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar67 = f32(3.5); return f32(3.5) })(); return b(((b((1.5) <= (f.fVar47))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar67 = f32(3.5); return f32(3.5) })(); return b((DAT_0012ef68) <= (f.dVar39)) })()) != 0)) })()) != 0))) != 0) { return 1983 } else { return 1982 }
        case 1985: f.fVar67 = f32(3.0); return 1982
        case 1986: if ((b(((f.bVar13) != 0) || ((b((f.bVar16) != (f.bVar17))) != 0))) != 0) { return 1985 } else { return 1982 }
        case 1987: f.fVar67 = f32(3.5); return 1986
        case 1988: f.bVar17 = b((0) != 0); return 1987
        case 1989: f.bVar13 = b((b((f.dVar75) == (DAT_0012f080))) != 0); return 1988
        case 1990: f.bVar16 = b((b((f.dVar75) < (DAT_0012f080))) != 0); return 1989
        case 1991: if ((b(((b(!((b(((f.dVar75)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012f080)).isNaN)) != 0))) != 0))) != 0) { return 1990 } else { return 1987 }
        case 1992: f.bVar17 = b((1) != 0); return 1991
        case 1993: f.bVar13 = b((0) != 0); return 1992
        case 1994: f.bVar16 = b((0) != 0); return 1993
        case 1995: if ((f.bVar12) != 0) { return 1994 } else { return 1987 }
        case 1996: f.bVar17 = b((0) != 0); return 1995
        case 1997: f.bVar13 = b((1) != 0); return 1996
        case 1998: f.bVar16 = b((0) != 0); return 1997
        case 1999: f.bVar12 = b((b((f.dVar45) < (0.35))) != 0); return 1998
        case 2000: if ((b(((b((f.fVar69) < (DAT_0012f178))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.dVar45)).isNaN)) != 0)) })()) != 0))) != 0) { return 1999 } else { return 1998 }
        case 2001: f.bVar12 = b((0) != 0); return 2000
        case 2002: if ((b(((b(((b((f.dVar28) <= (DAT_0012ee90))) != 0) && ((b((-(0.35)) <= (f.dVar49))) != 0))) != 0) || ((b((DAT_0012f080) <= (f.dVar75))) != 0))) != 0) { return 1984 } else { return 2001 }
        case 2003: if ((b(((b((84.0) < (f.fVar31))) != 0) && ((b(((b((f.fVar63) < (8.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar67 = f32(3.0); return f32(3.0) })(); return b((f.fVar93) < (8.0)) })()) != 0))) != 0))) != 0) { return 2002 } else { return 1982 }
        case 2004: f.fVar67 = f32(3.0); return 2003
        case 2005: return 261
        case 2006: if ((b(((b((54.0) < (f.fVar48))) != 0) && ((b((f.dVar39) < (8.2))) != 0))) != 0) { return 2005 } else { return 2004 }
        case 2007: return 259
        case 2008: f.fVar67 = f32(1.0); return 2007
        case 2009: f.fVar81 = f32(3.5); return 2008
        case 2010: if ((b(((b(((b(((b((f.fVar71) <= (6.0))) != 0) || ((b((DAT_0012ee80) <= (f.fVar43))) != 0))) != 0) || ((b((DAT_0012ee80) <= (f.fVar90))) != 0))) != 0) || ((b(((b((DAT_0012ee80) <= (f.fVar73))) != 0) || ((b((0.3) <= (f.fVar32))) != 0))) != 0))) != 0) { return 2009 } else { return 2008 }
        case 2011: if ((b((54.0) < (f.fVar48))) != 0) { return 261 } else { return 2004 }
        case 2012: if ((b((DAT_0012ef38) <= (f.dVar28))) != 0) { return 2006 } else { return 2011 }
        case 2013: return 259
        case 2014: f.fVar67 = f32(1.0); return 2013
        case 2015: f.fVar81 = f32(2.5); return 2014
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep63(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2016: f.fVar81 = f32(3.0); return 2014
        case 2017: if ((b((f.fVar71) <= (2.5))) != 0) { return 2015 } else { return 2016 }
        case 2018: return 275
        case 2019: f.fVar62 = f32(3.2); return 2018
        case 2020: f.fVar67 = f32(1.0); return 2019
        case 2021: if ((b((f.fVar69) < (DAT_0012f178))) != 0) { return 2020 } else { return 2017 }
        case 2022: f.fVar81 = f32(3.5); return 2014
        case 2023: f.fVar81 = f32(3.2); return 2014
        case 2024: if ((b((f.fVar63) <= (f.fVar93))) != 0) { return 2022 } else { return 2023 }
        case 2025: if ((b(((b(((b((8.0) <= (f.fVar63))) != 0) || ((b((f.fVar31) <= (84.0))) != 0))) != 0) || ((b(((b((f.dVar75) <= (2.8))) != 0) || ((b((f.fVar48) <= (48.0))) != 0))) != 0))) != 0) { return 2021 } else { return 2024 }
        case 2026: if ((b(((b(((b(((b((1.2) < (f.dVar28))) != 0) && ((b((DAT_0012ee88) < (f.dVar38))) != 0))) != 0) && ((b((f.dVar75) < (DAT_0012f080))) != 0))) != 0) && ((b((f.dVar29) < (4.6))) != 0))) != 0) { return 2025 } else { return 2012 }
        case 2027: f.dVar28 = f.fVar35; return 2026
        case 2028: return 260
        case 2029: f.fVar81 = f32(2.7); return 2028
        case 2030: f.fVar67 = f32(1.0); return 2029
        case 2031: if ((b(((b((f.dVar49) < (DAT_0012f2b8))) != 0) && ((b(((b((f.dVar75) < (DAT_0012f080))) != 0) && ((b((0.35) < (f.dVar45))) != 0))) != 0))) != 0) { return 2030 } else { return 2027 }
        case 2032: f.fVar66 = f32(f.fVar61); return 1821
        case 2033: writeF32(f.pjVar4, f32(0.0)); return 2032
        case 2034: return 352
        case 2035: if ((b((2.5) < (f32((f.fVar66) + (f.param_4))))) != 0) { return 2034 } else { return 264 }
        case 2036: f.fVar66 = f32(readF32(f.pjVar4)); return 263
        case 2037: return 264
        case 2038: if ((b(((b((f.iVar24) != (1))) != 0) || ((b((f.fVar61) != (0.0))) != 0))) != 0) { return 2037 } else { return 2036 }
        case 2039: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 262
        case 2040: return 352
        case 2041: writeI32(f.param_1.plus(0x18c), 1); return 2040
        case 2042: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 2041
        case 2043: f.fVar66 = f32(f32(((((2.8) - (f.dVar75))) * (ARR_0012f2d8[Int(b((3.0) < (f.fVar32)))])))); return 2042
        case 2044: if ((b(((b(((b((f.fVar61) == (0.0))) != 0) && ((b((2.5) < (f.fVar32))) != 0))) != 0) && ((b(((b((f.fVar32) < (3.5))) != 0) && ((b(((b((DAT_0012ef70) < (f.fVar76))) != 0) && ((b((2.8) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0))) != 0) { return 2043 } else { return 2039 }
        case 2045: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2044
        case 2046: f.fVar32 = f32(f.fVar71); return 2045
        case 2047: f.fVar67 = f32(2.5); return 2046
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep64(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2048: if ((b(((b(((b(((b(((b((9.0) <= (f.fVar93))) != 0) || ((b((f.dVar49) <= (DAT_0012f0d0))) != 0))) != 0) || ((b((f.fVar71) <= (2.0))) != 0))) != 0) || ((b((f.fVar31) <= (90.0))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar67 = f32(2.8); return f32(2.8) })(); return b((f.fVar85) <= (2.0)) })()) != 0))) != 0) { return 2047 } else { return 2046 }
        case 2049: if ((b(((b(((b((f.fVar63) <= (8.0))) != 0) || ((b(((b((f.fVar47) <= (1.5))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) <= (8.0))) != 0))) != 0))) != 0) || ((b(((b((f.fVar93) <= (8.5))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar67 = f32(3.0); return f32(3.0) })(); return b(((b((3.0) <= (f.fVar71))) != 0) && ((b((f.fVar31) <= (108.0))) != 0)) })()) != 0))) != 0))) != 0) { return 2031 } else { return 2048 }
        case 2050: return 333
        case 2051: f.auVar50 = f32(f.param_5); return 2050
        case 2052: f.fVar81 = f32(4.2); return 260
        case 2053: f.fVar67 = f32(0.55); return 2052
        case 2054: if ((b(((b(((b((f.fVar62) < (1.0))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (8.0))) != 0))) != 0) && ((b(((b((f.fVar67) < (1.0))) != 0) && ((b((60.0) <= (f.fVar48))) != 0))) != 0))) != 0) { return 2053 } else { return 2049 }
        case 2055: if ((b((f.fVar72) <= (12.0))) != 0) { return 1972 } else { return 2054 }
        case 2056: if ((b(((b((84.0) <= (f.fVar31))) != 0) && ((b((f.fVar31) <= (180.0))) != 0))) != 0) { return 2055 } else { return 1820 }
        case 2057: f.fVar67 = f32(1.0); return 336
        case 2058: f.fVar77 = f32(3.5); return 2057
        case 2059: return 335
        case 2060: if ((b(((b((f.fVar48) <= (54.0))) != 0) || ((b((6.5) <= (f.fVar63))) != 0))) != 0) { return 2059 } else { return 334 }
        case 2061: f.fVar77 = f32(3.0); return 2057
        case 2062: return 334
        case 2063: if ((b((54.0) < (f.fVar48))) != 0) { return 2062 } else { return 335 }
        case 2064: if ((b((6.5) <= (f.fVar93))) != 0) { return 2060 } else { return 2063 }
        case 2065: f.auVar53 = f32(f.param_5); return 2064
        case 2066: return 352
        case 2067: f.param_5 = f32(f.auVar50); return 2066
        case 2068: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar81, f.fVar67, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2067
        case 2069: f.auVar50 = f32(f.param_5); return 333
        case 2070: f.fVar81 = f32(4.7); return 2069
        case 2071: f.fVar67 = f32(0.4); return 2070
        case 2072: if ((b(((b(((b(((b((f.fVar84) < (1.2))) != 0) && ((b((f.fVar67) < (1.0))) != 0))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (6.0))) != 0))) != 0) && ((b((0x3c) < (readI32(f.param_1.plus(0x21c))))) != 0))) != 0) { return 2071 } else { return 2065 }
        case 2073: return 352
        case 2074: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar32, f.fVar67, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2073
        case 2075: f.fVar32 = f32(f.fVar71); return 332
        case 2076: f.fVar67 = f32(1.0); return 2075
        case 2077: return 352
        case 2078: return 316
        case 2079: f.fVar67 = f32(3.5); return 2078
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep65(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2080: f.fVar32 = f32(1.0); return 2079
        case 2081: if ((b(((b((48.0) < (f.fVar48))) != 0) && ((b((f.dVar36) < (7.8))) != 0))) != 0) { return 2080 } else { return 2077 }
        case 2082: f.fVar66 = f32(0.0); return 2081
        case 2083: if ((b(((b(((b((DAT_0012f058) <= (f.fVar43))) != 0) || ((b((DAT_0012f058) <= (f.fVar90))) != 0))) != 0) || ((b((DAT_0012f058) <= (f.fVar73))) != 0))) != 0) { return 2082 } else { return 2076 }
        case 2084: f.fVar32 = f32(3.5); return 332
        case 2085: f.fVar67 = f32(1.0); return 2084
        case 2086: if ((b(((b((f.fVar48) <= (60.0))) != 0) || ((b(((b(((b((DAT_0012ef68) <= (f.dVar39))) != 0) && ((b((DAT_0012f178) <= (f32((f.fVar64) - (f.fVar44))))) != 0))) != 0) || ((b((0.85) <= (f.fVar67))) != 0))) != 0))) != 0) { return 2083 } else { return 2085 }
        case 2087: return 317
        case 2088: return 314
        case 2089: f.bVar16 = b((b((f.dVar75) < (f.dVar28))) != 0); return 2088
        case 2090: f.bVar13 = b((b((f.dVar75) == (f.dVar28))) != 0); return 2089
        case 2091: f.bVar12 = b((b(((b(((f.dVar75)).isNaN)) != 0) || ((b(((f.dVar28)).isNaN)) != 0))) != 0); return 2090
        case 2092: f.dVar30 = ((2.3) - (f.dVar75)); return 2091
        case 2093: writeI32(f.param_1.plus(0x18c), 1); return 2092
        case 2094: if ((b(((b(((b((2.3) < (f.dVar30))) != 0) && ((b((f.fVar71) < (3.5))) != 0))) != 0) && ((b(((b((f.fVar61) == (0.0))) != 0) && ((b(((b((2.3) < (readF32(f.param_1.plus(0x240))))) != 0) && ((b((2.3) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0))) != 0) { return 2093 } else { return 2087 }
        case 2095: f.dVar29 = DAT_0012ee70; return 2094
        case 2096: f.dVar28 = DAT_0012f050; return 2095
        case 2097: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.5, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2096
        case 2098: f.dVar30 = f.dVar75; return 2097
        case 2099: if ((b(((b(((b((0.5) < (readF32(f.param_1.plus(0x1c4))))) != 0) && ((b((0.6) < (f.fVar67))) != 0))) != 0) && ((b((f.fVar48) < (72.0))) != 0))) != 0) { return 2098 } else { return 2086 }
        case 2100: f.fVar32 = f32(4.2); return 332
        case 2101: f.fVar67 = f32(0.45); return 2100
        case 2102: if ((b(((b(((b(((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0) || ((b((f.fVar84) <= (0.6))) != 0))) != 0) || ((b((DAT_0012ef70) <= (f.fVar67))) != 0))) != 0) || ((b((f.fVar80) <= (4.5))) != 0))) != 0) { return 2099 } else { return 2101 }
        case 2103: return 302
        case 2104: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 2103
        case 2105: return 313
        case 2106: if ((b(((b((DAT_0012f030) < (f.dVar28))) != 0) && ((b(((b((f.dVar28) < (4.3))) != 0) && ((b((f.fVar61) == (0.0))) != 0))) != 0))) != 0) { return 2105 } else { return 317 }
        case 2107: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2106
        case 2108: if ((b(((b((f.fVar48) < (36.0))) != 0) && ((b((7.0) < (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0) { return 2107 } else { return 2102 }
        case 2109: f.fVar32 = f32(4.8); return 332
        case 2110: f.fVar67 = f32(0.4); return 2109
        case 2111: if ((b(((b(((b((1.2) <= (f.fVar84))) != 0) || ((b(((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0) || ((b((0.6) <= (f.dVar38))) != 0))) != 0))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0) { return 2108 } else { return 2110 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep66(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2112: f.fVar32 = f32(4.5); return 332
        case 2113: f.fVar67 = f32(0.4); return 2112
        case 2114: if ((b(((b(((b(((b((5.0) <= (f.fVar80))) != 0) || ((b((f.fVar80) <= (4.5))) != 0))) != 0) || ((b((DAT_0012f010) <= (f.dVar38))) != 0))) != 0) || ((b(((b((f.fVar48) <= (72.0))) != 0) && ((b(((b((f.fVar71) <= (4.0))) != 0) || ((b((f.fVar48) <= (54.0))) != 0))) != 0))) != 0))) != 0) { return 2111 } else { return 2113 }
        case 2115: return 352
        case 2116: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, f.fVar32, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2115
        case 2117: f.fVar67 = f32(f.fVar71); return 316
        case 2118: f.fVar32 = f32(0.4); return 2117
        case 2119: return 312
        case 2120: f.fVar67 = f32(3.5); return 2119
        case 2121: f.fVar32 = f32(0.8); return 2120
        case 2122: f.fVar67 = f32(4.5); return 2119
        case 2123: f.fVar32 = f32(0.4); return 2122
        case 2124: if ((b(((b(((b(((b((f.fVar71) < (4.5))) != 0) && ((b((f.fVar48) < (45.0))) != 0))) != 0) && ((b((10.0) < (f.fVar25))) != 0))) != 0) || ((b(((b((f.dVar75) < (DAT_0012f048))) != 0) && ((b((f.fVar48) < (42.0))) != 0))) != 0))) != 0) { return 2121 } else { return 2123 }
        case 2125: if ((b(((b(((b((f.dVar36) <= (6.8))) != 0) || ((b(((b(((b((4.6) <= (f.dVar29))) != 0) || ((b((4.5) <= (f.fVar71))) != 0))) != 0) || ((b((f.fVar72) <= (8.5))) != 0))) != 0))) != 0) || ((b((f.fVar63) <= (7.0))) != 0))) != 0) { return 2124 } else { return 2118 }
        case 2126: if ((b(((b((f.fVar80) <= (5.5))) != 0) || ((b(((b((f.fVar63) <= (6.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(0.0); return f32(0.0) })(); return b((f.fVar93) <= (6.5)) })()) != 0))) != 0))) != 0) { return 2125 } else { return 2115 }
        case 2127: if ((b(((b((DAT_0012f060) < (f.dVar75))) != 0) && ((b(((b(((b((f.dVar45) < (0.3))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0) || ((b(((b((f.dVar45) < (0.3))) != 0) && ((b(((b((DAT_0012f108) < (f.dVar49))) != 0) && ((b((f.fVar69) < (DAT_0012f178))) != 0))) != 0))) != 0))) != 0))) != 0) { return 2126 } else { return 2114 }
        case 2128: return 352
        case 2129: f.fVar66 = f32(f32(((((5.0) - (f.param_6))) * (DAT_0012ef70)))); return 2128
        case 2130: if ((b((f.fVar86) < (1.0))) != 0) { return 2129 } else { return 2128 }
        case 2131: f.fVar66 = f32(0.0); return 2130
        case 2132: return 315
        case 2133: if ((b((0.5) <= (((f.param_6) + (-(5.0)))))) != 0) { return 2132 } else { return 2131 }
        case 2134: return 286
        case 2135: f.dVar30 = ((DAT_0012f078) - (f.dVar30)); return 2134
        case 2136: if ((b((((f.dVar30) + (DAT_0012f0a8))) < (0.5))) != 0) { return 2135 } else { return 2128 }
        case 2137: f.fVar66 = f32(0.0); return 2136
        case 2138: f.fVar66 = f32(f32(((DAT_0012f078) - (f.dVar28)))); return 2128
        case 2139: f.fVar66 = f32(f32(((((((DAT_0012f258) - (f.dVar28))) - (f.dVar30))) * (0.5)))); return 2128
        case 2140: if ((b((0.5) <= (((f.dVar30) + (DAT_0012f0a8))))) != 0) { return 2138 } else { return 2139 }
        case 2141: if ((b((0.5) <= (((f.dVar28) + (DAT_0012f0a8))))) != 0) { return 2137 } else { return 2140 }
        case 2142: f.dVar28 = f.param_6; return 2141
        case 2143: if ((b(((b((1.2) <= (f.fVar84))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) { return 2133 } else { return 2142 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep67(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2144: f.fVar66 = f32(0.0); return 2128
        case 2145: f.fVar66 = f32(((5.0) - (f.fVar42))); return 2128
        case 2146: f.fVar66 = f32(((((((10.0) - (f.fVar42))) - (f.param_6))) * (0.5))); return 2128
        case 2147: if ((b((DAT_0012ef70) <= (abs(f32((f.param_6) - (f.fVar42)))))) != 0) { return 2145 } else { return 2146 }
        case 2148: if ((b((((f.fVar42) + (-(5.0)))) < (0.5))) != 0) { return 2147 } else { return 2128 }
        case 2149: return 315
        case 2150: if ((b((0.5) <= (((f.param_6) + (-(5.0)))))) != 0) { return 2149 } else { return 2148 }
        case 2151: return 270
        case 2152: f.dVar28 = 4.8; return 2151
        case 2153: if ((b((((f.dVar30) + (-(4.8)))) < (0.5))) != 0) { return 2152 } else { return 2128 }
        case 2154: if ((b((9.0) <= (f.fVar72))) != 0) { return 2150 } else { return 2153 }
        case 2155: f.fVar66 = f32(0.0); return 2154
        case 2156: if ((b(((b(((b((1.2) <= (f.fVar84))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) || ((b((f.fVar72) < (8.0))) != 0))) != 0) { return 315 } else { return 2155 }
        case 2157: if ((b((7.0) <= (f.fVar42))) != 0) { return 2143 } else { return 2156 }
        case 2158: return 312
        case 2159: f.fVar67 = f32(4.7); return 2158
        case 2160: f.fVar32 = f32(0.8); return 2159
        case 2161: return 317
        case 2162: return 352
        case 2163: f.fVar66 = f32(f32(((f.dVar30) * (f.dVar28)))); return 2162
        case 2164: writeF32(f.param_1.plus(400), f32(f32(((f.dVar30) * (f.dVar28))))); return 2163
        case 2165: f.dVar28 = f.dVar29; return 2164
        case 2166: if ((b(((f.bVar13) != 0) || ((b((f.bVar16) != (f.bVar12))) != 0))) != 0) { return 2165 } else { return 2164 }
        case 2167: f.dVar28 = 0.5; return 2166
        case 2168: writeI32(f.param_1.plus(0x18c), 1); return 314
        case 2169: f.bVar16 = b((b((f.dVar28) < (DAT_0012f050))) != 0); return 2168
        case 2170: f.bVar13 = b((b((f.dVar28) == (DAT_0012f050))) != 0); return 2169
        case 2171: f.bVar12 = b((b(((b(((f.dVar28)).isNaN)) != 0) || ((b(((DAT_0012f050)).isNaN)) != 0))) != 0); return 2170
        case 2172: f.dVar30 = ((3.3) - (f.dVar28)); return 2171
        case 2173: if ((b(((b((3.3) < (readF32(f.param_1.plus(0x240))))) != 0) && ((b((DAT_0012f030) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) { return 2172 } else { return 2161 }
        case 2174: f.dVar29 = DAT_0012ee70; return 2173
        case 2175: if ((b(((b((f.fVar61) == (0.0))) != 0) && ((b(((b((f.dVar28) < (4.3))) != 0) && ((b((DAT_0012f030) < (f.dVar28))) != 0))) != 0))) != 0) { return 313 } else { return 2161 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep68(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2176: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2175
        case 2177: if ((b(((b((1.2) <= (f.fVar84))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) { return 2176 } else { return 2160 }
        case 2178: if ((b((f.fVar42) < (6.0))) != 0) { return 2177 } else { return 2157 }
        case 2179: if ((b((5.0) <= (f.fVar42))) != 0) { return 2178 } else { return 2127 }
        case 2180: f.dVar28 = f.dVar75; return 2179
        case 2181: return 352
        case 2182: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, f.fVar32, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2181
        case 2183: f.fVar67 = f32(4.2); return 312
        case 2184: f.fVar32 = f32(0.5); return 2183
        case 2185: f.fVar67 = f32(3.2); return 312
        case 2186: f.fVar32 = f32(1.1); return 2185
        case 2187: if ((b(((b(((b(((b((f.fVar72) <= (7.5))) != 0) || ((b((f.fVar25) <= (10.0))) != 0))) != 0) || ((b((3.0) <= (f.fVar71))) != 0))) != 0) || ((b((f.fVar93) <= (7.0))) != 0))) != 0) { return 2184 } else { return 2186 }
        case 2188: return 324
        case 2189: f.fVar67 = f32(0.85); return 2188
        case 2190: f.fVar62 = f32(3.0); return 2189
        case 2191: return 311
        case 2192: if ((b(((b((3.0) <= (f.fVar71))) != 0) || ((b((f.dVar45) <= (DAT_0012f190))) != 0))) != 0) { return 2191 } else { return 2190 }
        case 2193: f.fVar62 = f32(3.5); return 2189
        case 2194: return 324
        case 2195: f.fVar62 = f32(4.2); return 2194
        case 2196: f.fVar67 = f32(0.45); return 2195
        case 2197: if ((b(((b((3.5) <= (f.fVar80))) != 0) || ((b((f.fVar63) <= (6.5))) != 0))) != 0) { return 2196 } else { return 311 }
        case 2198: if ((b(((b(((b((DAT_0012f048) <= (f.dVar29))) != 0) || ((b((5.0) <= (f.fVar79))) != 0))) != 0) || ((b((0.85) <= (f.dVar38))) != 0))) != 0) { return 2192 } else { return 2197 }
        case 2199: return 312
        case 2200: f.fVar67 = f32(3.0); return 2199
        case 2201: f.fVar32 = f32(0.55); return 310
        case 2202: if ((b(((b((f.fVar80) < (4.0))) != 0) && ((b((1.0) < (f.fVar35))) != 0))) != 0) { return 2201 } else { return 2198 }
        case 2203: return 352
        case 2204: return 303
        case 2205: f.bVar16 = b((b((f.dVar28) < (DAT_0012f068))) != 0); return 2204
        case 2206: f.bVar13 = b((b((f.dVar28) == (DAT_0012f068))) != 0); return 2205
        case 2207: f.bVar12 = b((b(((b(((f.dVar28)).isNaN)) != 0) || ((b(((DAT_0012f068)).isNaN)) != 0))) != 0); return 2206
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep69(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2208: f.dVar28 = f32((f.fVar66) + (f.param_4)); return 2207
        case 2209: f.fVar66 = f32(readF32(f.pjVar4)); return 2208
        case 2210: if ((b((readI32(f.param_1.plus(0x18c))) == (1))) != 0) { return 2209 } else { return 2203 }
        case 2211: f.fVar66 = f32(f.fVar61); return 2210
        case 2212: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 2203
        case 2213: writeI32(f.param_1.plus(0x18c), 1); return 2212
        case 2214: f.fVar66 = f32(f32(((((2.3) - (f.dVar28))) * (f.dVar29)))); return 2213
        case 2215: f.dVar29 = DAT_0012ee70; return 2214
        case 2216: if ((b((f.dVar28) <= (DAT_0012f068))) != 0) { return 2215 } else { return 2214 }
        case 2217: f.dVar29 = 0.5; return 2216
        case 2218: if ((b(((b(((b((f.fVar61) != (0.0))) != 0) || ((b((3.8) <= (f.dVar28))) != 0))) != 0) || ((b(((b((f.dVar28) <= (2.3))) != 0) || ((b(((b((readF32(f.param_1.plus(0x240))) <= (2.3))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (2.3))) != 0))) != 0))) != 0))) != 0) { return 2211 } else { return 2217 }
        case 2219: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.3, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2218
        case 2220: f.dVar28 = f.dVar75; return 2219
        case 2221: return 312
        case 2222: f.fVar67 = f32(3.5); return 2221
        case 2223: f.fVar32 = f32(0.85); return 2222
        case 2224: return 310
        case 2225: f.fVar32 = f32(1.2); return 2224
        case 2226: if ((b(((b((f.dVar29) < (3.9))) != 0) && ((b((7.0) < (f.fVar63))) != 0))) != 0) { return 2225 } else { return 2223 }
        case 2227: return 332
        case 2228: f.fVar32 = f32(3.0); return 2227
        case 2229: f.fVar67 = f32(0.65); return 2228
        case 2230: if ((b(((b((f.dVar49) <= (-(0.3)))) != 0) && ((b(((b((DAT_0012f140) <= (f.dVar39))) != 0) || ((b((0.3) <= (f.dVar45))) != 0))) != 0))) != 0) { return 2229 } else { return 2226 }
        case 2231: f.fVar32 = f32(1.3); return 2221
        case 2232: f.fVar67 = f32(3.5); return 2231
        case 2233: f.fVar67 = f32(3.0); return 2231
        case 2234: if ((b(((b((3.9) <= (f.dVar29))) != 0) || ((b((f.fVar63) <= (7.0))) != 0))) != 0) { return 2232 } else { return 2233 }
        case 2235: f.fVar67 = f32(3.9); return 2231
        case 2236: if ((b(((b(((b((0.3) <= (f.dVar45))) != 0) || ((b((f.dVar49) <= (-(0.3)))) != 0))) != 0) || ((b((DAT_0012ef88) <= (f.fVar69))) != 0))) != 0) { return 2234 } else { return 2235 }
        case 2237: if ((b(((b(((b((8.2) <= (f.dVar36))) != 0) || ((b((f.fVar48) <= (48.0))) != 0))) != 0) || ((b((8.5) <= (f.fVar63))) != 0))) != 0) { return 2230 } else { return 2236 }
        case 2238: if ((b(((b(((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0) || ((b((f.fVar72) <= (11.0))) != 0))) != 0) || ((b((f.fVar63) <= (8.0))) != 0))) != 0) { return 2237 } else { return 2220 }
        case 2239: if ((b(((b(((b((9.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0) || ((b(((b(((b((1.0) <= (f.fVar67))) != 0) && ((b((f.fVar48) <= (56.0))) != 0))) != 0) || ((b((8.0) <= (f.fVar63))) != 0))) != 0))) != 0) || ((b(((b(((b((1.0) <= (f.fVar32))) != 0) || ((b((f.fVar48) <= (36.0))) != 0))) != 0) || ((b((8.0) <= (f.fVar93))) != 0))) != 0))) != 0) { return 2238 } else { return 2202 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep70(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2240: return 332
        case 2241: f.fVar32 = f32(3.9); return 2240
        case 2242: f.fVar67 = f32(0.95); return 2241
        case 2243: if ((b(((b(((b(((b((f.fVar32) < (DAT_0012ef38))) != 0) && ((b(((b((f.dVar38) < (DAT_0012ef70))) != 0) && ((b((f.fVar47) < (1.0))) != 0))) != 0))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (6.0))) != 0))) != 0) && ((b((48.0) < (f.fVar48))) != 0))) != 0) { return 2242 } else { return 2239 }
        case 2244: if ((b(((b(((b(((b((DAT_0012f010) <= (f.fVar67))) != 0) || ((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0) || ((b((f.fVar48) <= (54.0))) != 0))) != 0) || ((b(((b((0.25) <= (f.fVar32))) != 0) && ((b((DAT_0012f160) <= (f.dVar39))) != 0))) != 0))) != 0) { return 2243 } else { return 2187 }
        case 2245: f.fVar67 = f32(4.2); return 312
        case 2246: f.fVar32 = f32(0.45); return 2245
        case 2247: f.fVar67 = f32(3.2); return 312
        case 2248: f.fVar32 = f32(0.55); return 2247
        case 2249: if ((b(((b(((b((DAT_0012f030) <= (f.dVar75))) != 0) || ((b((DAT_0012f048) <= (f.dVar29))) != 0))) != 0) || ((b(((b((f.fVar93) <= (7.0))) != 0) || ((b(((b((f.fVar72) <= (8.0))) != 0) || ((b((f.dVar38) <= (0.6))) != 0))) != 0))) != 0))) != 0) { return 2246 } else { return 2248 }
        case 2250: return 332
        case 2251: f.fVar32 = f32(3.5); return 2250
        case 2252: f.fVar67 = f32(0.45); return 2251
        case 2253: if ((b(((b(((b((f.dVar29) < (3.3))) != 0) && ((b((6.0) < (f.fVar93))) != 0))) != 0) && ((b((42.0) < (f.fVar31))) != 0))) != 0) { return 2252 } else { return 2249 }
        case 2254: if ((b(((b(((b((5.0) <= (f.fVar80))) != 0) || ((b((f.fVar48) <= (72.0))) != 0))) != 0) || ((b((60.0) <= (f.fVar31))) != 0))) != 0) { return 2244 } else { return 2253 }
        case 2255: return 324
        case 2256: f.fVar62 = f32(3.0); return 2255
        case 2257: f.fVar67 = f32(0.5); return 2256
        case 2258: return 324
        case 2259: f.fVar62 = f32(3.5); return 2258
        case 2260: f.fVar67 = f32(0.8); return 308
        case 2261: return 324
        case 2262: f.fVar62 = f32(4.3); return 2261
        case 2263: f.fVar67 = f32(0.8); return 306
        case 2264: if ((b(((b(((b((60.0) <= (f.fVar48))) != 0) || ((b((3.9) <= (f.dVar75))) != 0))) != 0) || ((b((f.fVar25) <= (11.0))) != 0))) != 0) { return 2263 } else { return 2260 }
        case 2265: return 324
        case 2266: f.fVar62 = f32(4.7); return 2265
        case 2267: f.fVar67 = f32(0.8); return 2266
        case 2268: if ((b(((b(((b((f.dVar45) < (0.3))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar25) < (10.0))) != 0) && ((b((f.fVar93) < (7.0))) != 0))) != 0) && ((b((f.dVar45) < (0.3))) != 0))) != 0) && ((b((f.fVar69) < (DAT_0012f178))) != 0))) != 0))) != 0) { return 2267 } else { return 2264 }
        case 2269: return 307
        case 2270: if ((b(((b((7.0) < (f.fVar72))) != 0) && ((b((9.5) < (f.fVar25))) != 0))) != 0) { return 2269 } else { return 305 }
        case 2271: f.fVar67 = f32(1.0); return 308
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep71(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2272: return 306
        case 2273: f.fVar67 = f32(0.45); return 2272
        case 2274: return 308
        case 2275: f.fVar67 = f32(0.55); return 2274
        case 2276: if ((b(((b((f.dVar29) < (4.1))) != 0) && ((b(((b((f.fVar48) < (72.0))) != 0) && ((b((7.0) < (f.fVar93))) != 0))) != 0))) != 0) { return 2275 } else { return 2273 }
        case 2277: if ((b(((b(((b((f.fVar25) <= (9.5))) != 0) || ((b((3.5) <= (f.fVar71))) != 0))) != 0) || ((b(((b((f.fVar93) <= (7.0))) != 0) || ((b(((b((3.0) <= (f.fVar71))) != 0) && ((b((f.fVar47) <= (0.75))) != 0))) != 0))) != 0))) != 0) { return 2276 } else { return 2271 }
        case 2278: return 305
        case 2279: if ((b(((b((DAT_0012f030) <= (f.dVar75))) != 0) && ((b((f.dVar38) <= (DAT_0012f010))) != 0))) != 0) { return 2278 } else { return 2277 }
        case 2280: return 305
        case 2281: if ((b((f.fVar72) <= (7.0))) != 0) { return 2280 } else { return 307 }
        case 2282: if ((b((f.fVar63) <= (7.0))) != 0) { return 2270 } else { return 2281 }
        case 2283: return 352
        case 2284: if ((b(((b(((b(((b((8.0) < (f.fVar72))) != 0) && ((b((72.0) < (f.fVar48))) != 0))) != 0) && ((b((3.0) < (f.fVar37))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(0.0); return f32(0.0) })(); return b((f.dVar39) < (DAT_0012ef68)) })()) != 0))) != 0) { return 2283 } else { return 2282 }
        case 2285: return 308
        case 2286: f.fVar67 = f32(0.65); return 2285
        case 2287: return 309
        case 2288: f.fVar67 = f32(0.5); return 2287
        case 2289: if ((b(((b(((b((-(0.3)) < (f.dVar49))) != 0) || ((b((readI32(f.param_1.plus(0x278))) == (1))) != 0))) != 0) && ((b(((b((3.9) < (f.fVar70))) != 0) || ((b(((b((f.dVar45) < (0.3))) != 0) && ((b((f.fVar69) < (DAT_0012f1e0))) != 0))) != 0))) != 0))) != 0) { return 2288 } else { return 2286 }
        case 2290: if ((b(((b((f.fVar80) < (5.0))) != 0) && ((b(((b(((b(((b((0.5) < (f.fVar35))) != 0) && ((b((DAT_0012eef8) < (f.dVar28))) != 0))) != 0) && ((b((2.8) < (f.dVar75))) != 0))) != 0) && ((b(((b((DAT_0012ef60) < (f.dVar38))) != 0) && ((b((6.8) < (f.fVar72))) != 0))) != 0))) != 0))) != 0) { return 2289 } else { return 2284 }
        case 2291: if ((b(((b(((b((3.5) <= (f.fVar80))) != 0) || ((b((f.fVar35) <= (DAT_0012ef38))) != 0))) != 0) || ((b(((b((f.dVar38) <= (DAT_0012ef60))) != 0) || ((b(((b((f.fVar72) <= (6.8))) != 0) || ((b((f.fVar93) <= (6.0))) != 0))) != 0))) != 0))) != 0) { return 2290 } else { return 2257 }
        case 2292: return 308
        case 2293: f.fVar67 = f32(1.2); return 2292
        case 2294: return 324
        case 2295: f.fVar62 = f32(4.2); return 2294
        case 2296: f.fVar67 = f32(0.6); return 309
        case 2297: if ((b(((b(((b((f.fVar64) < (f.fVar44))) != 0) && ((b((f.dVar45) < (0.3))) != 0))) != 0) && ((b(((b((f.dVar28) < (0.35))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0))) != 0) { return 2296 } else { return 2293 }
        case 2298: if ((b(((b(((b(((b((3.5) <= (f.fVar80))) != 0) || ((b((f.fVar72) <= (8.5))) != 0))) != 0) || ((b((f.dVar38) <= (DAT_0012ef60))) != 0))) != 0) || ((b(((b((3.0) <= (f.fVar71))) != 0) && ((b((f.dVar38) <= (0.85))) != 0))) != 0))) != 0) { return 2297 } else { return 2257 }
        case 2299: if ((b(((b(((b((f.dVar78) <= (DAT_0012f140))) != 0) || ((b(((b((f.fVar63) <= (7.0))) != 0) && ((b((f.dVar38) <= (0.7))) != 0))) != 0))) != 0) || ((b((DAT_0012f050) <= (f.dVar75))) != 0))) != 0) { return 2291 } else { return 2298 }
        case 2300: return 312
        case 2301: f.fVar67 = f32(3.5); return 2300
        case 2302: f.fVar32 = f32(1.2); return 2301
        case 2303: if ((b(((b(((b((6.0) < (f.fVar63))) != 0) && ((b(((b((f.fVar71) < (3.5))) != 0) && ((b((f.dVar29) < (3.9))) != 0))) != 0))) != 0) && ((b(((b((8.5) < (f.fVar25))) != 0) && ((b(((b((6.0) < (f.fVar93))) != 0) && ((b((DAT_0012f010) < (f.dVar38))) != 0))) != 0))) != 0))) != 0) { return 2302 } else { return 2299 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep72(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2304: if ((b(((b(((b(((b((f.fVar67) < (DAT_0012ef70))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = f.fVar32; return f.fVar32 })(); return b((f.dVar28) < (0.6)) })()) != 0))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (6.0))) != 0))) != 0) && ((b(((b((60.0) < (f.fVar48))) != 0) || ((b(((b((9.0) < (f.fVar25))) != 0) && ((b((readF32(f.param_1.plus(0x1c4))) == (0.0))) != 0))) != 0))) != 0))) != 0) { return 2303 } else { return 2254 }
        case 2305: return 312
        case 2306: f.fVar32 = f32(0.45); return 2305
        case 2307: f.fVar67 = f32(3.2); return 2306
        case 2308: f.fVar67 = f32(2.8); return 2306
        case 2309: if ((b((f.fVar25) <= (11.0))) != 0) { return 2307 } else { return 2308 }
        case 2310: if ((b(((b(((b((f.dVar29) < (DAT_0012f030))) != 0) && ((b((f.fVar48) < (84.0))) != 0))) != 0) && ((b(((b((f.fVar71) < (3.0))) != 0) && ((b((6.0) < (f.fVar93))) != 0))) != 0))) != 0) { return 2309 } else { return 2304 }
        case 2311: return 304
        case 2312: f.fVar67 = f32(0.65); return 2311
        case 2313: if ((b(((b(((b((f.dVar29) < (3.9))) != 0) && ((b((8.0) < (f.fVar25))) != 0))) != 0) && ((b(((b((DAT_0012ef70) < (f.dVar38))) != 0) && ((b((6.0) < (f.fVar93))) != 0))) != 0))) != 0) { return 2312 } else { return 2310 }
        case 2314: if ((b((f.fVar42) < (4.0))) != 0) { return 2313 } else { return 2180 }
        case 2315: f.fVar32 = f32(3.5); return 332
        case 2316: f.fVar67 = f32(0.75); return 331
        case 2317: return 325
        case 2318: if ((b(((b(((b((DAT_0012f060) <= (f.dVar75))) != 0) || ((b((f.dVar78) <= (8.2))) != 0))) != 0) || ((b((f.dVar38) <= (DAT_0012ef38))) != 0))) != 0) { return 2317 } else { return 2316 }
        case 2319: return 312
        case 2320: f.fVar67 = f32(4.7); return 2319
        case 2321: f.fVar32 = f32(0.4); return 2320
        case 2322: return 324
        case 2323: f.fVar62 = f32(4.2); return 2322
        case 2324: f.fVar67 = f32(0.45); return 329
        case 2325: return 322
        case 2326: f.fVar62 = f32(4.5); return 2325
        case 2327: if ((b(((b(((b((3.9) < (f.dVar75))) != 0) && ((b((DAT_0012f098) < (f.dVar29))) != 0))) != 0) && ((b(((b((f.dVar45) < (0.3))) != 0) && ((b((f.fVar69) < (DAT_0012f1a0))) != 0))) != 0))) != 0) { return 327 } else { return 328 }
        case 2328: if ((b(((b(((b((0.25) < (f.fVar32))) != 0) || ((b(((b((f.fVar32) < (f.fVar67))) != 0) && ((b((8.2) < (f.dVar78))) != 0))) != 0))) != 0) || ((b(((b((9.0) < (f.fVar25))) != 0) && ((b((DAT_0012ef68) < (f.dVar39))) != 0))) != 0))) != 0) { return 2327 } else { return 2321 }
        case 2329: if ((b((f.dVar75) < (4.3))) != 0) { return 2328 } else { return 2321 }
        case 2330: return 326
        case 2331: if ((b(((b(((b((f.dVar30) < (4.1))) != 0) && ((b((f.fVar71) < (3.75))) != 0))) != 0) && ((b((7.5) < (f.fVar93))) != 0))) != 0) { return 2330 } else { return 2329 }
        case 2332: return 331
        case 2333: f.fVar67 = f32(1.0); return 2332
        case 2334: if ((b((f.dVar30) < (4.1))) != 0) { return 326 } else { return 2329 }
        case 2335: if ((b((DAT_0012f050) <= (f.dVar75))) != 0) { return 2331 } else { return 2334 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep73(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2336: if ((b(((b((8.5) < (f.fVar25))) != 0) && ((b(((b((7.0) <= (f.fVar63))) != 0) || ((b(((b((DAT_0012f010) < (f.dVar38))) != 0) && ((b((6.0) < (f.fVar63))) != 0))) != 0))) != 0))) != 0) { return 2335 } else { return 2329 }
        case 2337: return 312
        case 2338: f.fVar67 = f32(4.2); return 2337
        case 2339: f.fVar32 = f32(0.5); return 2338
        case 2340: f.fVar67 = f32(4.7); return 2337
        case 2341: f.fVar32 = f32(0.4); return 2340
        case 2342: if ((b(((b((6.5) < (f.fVar63))) != 0) || ((b((6.5) < (f.fVar93))) != 0))) != 0) { return 2339 } else { return 2341 }
        case 2343: return 332
        case 2344: f.fVar32 = f32(3.6); return 2343
        case 2345: f.fVar67 = f32(0.4); return 2344
        case 2346: if ((b(((b((f.fVar71) < (3.5))) != 0) && ((b(((b((DAT_0012ef88) < (f32((f.fVar64) - (f.fVar44))))) != 0) && ((b((f.dVar29) < (DAT_0012f048))) != 0))) != 0))) != 0) { return 2345 } else { return 2342 }
        case 2347: f.fVar67 = f32(4.2); return 2337
        case 2348: f.fVar32 = f32(0.45); return 2347
        case 2349: f.fVar67 = f32(3.5); return 2337
        case 2350: f.fVar32 = f32(0.75); return 2349
        case 2351: if ((b(((b((3.5) <= (f.fVar71))) != 0) || ((b((f.dVar38) <= (0.85))) != 0))) != 0) { return 2348 } else { return 2350 }
        case 2352: if ((b(((b(((b((f.fVar25) <= (8.0))) != 0) || ((b(((b(((b((78.0) <= (f.fVar48))) != 0) || ((b((f.dVar38) <= (DAT_0012ef38))) != 0))) != 0) && ((b(((b((f.dVar38) <= (DAT_0012ef60))) != 0) || ((b((f.fVar63) <= (6.5))) != 0))) != 0))) != 0))) != 0) || ((b(((b((f.fVar67) <= (f.fVar32))) != 0) && ((b(((b((DAT_0012f030) <= (f.dVar75))) != 0) || ((b((f.dVar38) <= (DAT_0012f010))) != 0))) != 0))) != 0))) != 0) { return 2346 } else { return 2351 }
        case 2353: if ((b(((b((1.5) <= (f.fVar32))) != 0) || ((b(((b(((b(((b((90.0) <= (f.fVar48))) != 0) && ((b(((b((f.fVar47) <= (0.5))) != 0) || ((b((f.fVar63) <= (7.0))) != 0))) != 0))) != 0) && ((b(((b((f.fVar93) <= (7.0))) != 0) || ((b((f.fVar63) <= (7.0))) != 0))) != 0))) != 0) || ((b(((b(((b((f.dVar78) <= (8.2))) != 0) || ((b((f.dVar39) <= (DAT_0012f160))) != 0))) != 0) && ((b(((b((f.fVar25) <= (8.5))) != 0) || ((b((f.dVar38) <= (DAT_0012f040))) != 0))) != 0))) != 0))) != 0))) != 0) { return 2352 } else { return 2336 }
        case 2354: return 330
        case 2355: if ((b(((b(((b((f.dVar29) < (DAT_0012f098))) != 0) && ((b((0.7) < (f.dVar51))) != 0))) != 0) || ((b(((b((f.dVar29) < (DAT_0012f048))) != 0) && ((b((DAT_0012f010) < (f.dVar51))) != 0))) != 0))) != 0) { return 2354 } else { return 325 }
        case 2356: if ((b(((b((4.5) <= (f.fVar80))) != 0) || ((b((f.fVar35) <= (1.0))) != 0))) != 0) { return 2355 } else { return 330 }
        case 2357: return 352
        case 2358: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar62, f.fVar67, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2357
        case 2359: f.fVar67 = f32(0.45); return 324
        case 2360: f.fVar62 = f32(4.7); return 322
        case 2361: return 328
        case 2362: if ((b(((b((f.fVar71) < (4.5))) != 0) && ((b((9.5) < (f.fVar25))) != 0))) != 0) { return 2361 } else { return 2360 }
        case 2363: return 319
        case 2364: if ((b((DAT_0012f010) <= (f.dVar38))) != 0) { return 2363 } else { return 321 }
        case 2365: return 319
        case 2366: return 321
        case 2367: if ((b(((b((f.dVar38) < (DAT_0012f010))) != 0) && ((b((f32((f.fVar64) - (f.fVar44))) < (DAT_0012f178))) != 0))) != 0) { return 2366 } else { return 2365 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep74(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2368: if ((b((f.dVar49) <= (-(0.3)))) != 0) { return 2367 } else { return 2364 }
        case 2369: return 329
        case 2370: f.fVar67 = f32(0.65); return 2369
        case 2371: return 320
        case 2372: f.fVar67 = f32(0.85); return 2371
        case 2373: if ((b(((b(((b((f.fVar71) < (4.0))) != 0) && ((b((0.5) < (f.fVar47))) != 0))) != 0) && ((b(((b((6.0) < (f.fVar63))) != 0) && ((b(((b((1.0) < (f.fVar35))) != 0) || ((b((f.dVar49) < (-(0.3)))) != 0))) != 0))) != 0))) != 0) { return 2372 } else { return 2370 }
        case 2374: return 327
        case 2375: if ((b(((b(((b((3.8) < (f.dVar75))) != 0) && ((b((f.dVar45) < (0.3))) != 0))) != 0) && ((b(((b((DAT_0012f108) < (f.dVar49))) != 0) && ((b((f.fVar69) < (DAT_0012f1a0))) != 0))) != 0))) != 0) { return 2374 } else { return 2373 }
        case 2376: return 324
        case 2377: f.fVar62 = f32(3.5); return 2376
        case 2378: f.fVar67 = f32(0.45); return 320
        case 2379: if ((b(((b(((b((6.0) < (f.fVar63))) != 0) && ((b((f.dVar75) < (DAT_0012f050))) != 0))) != 0) && ((b((DAT_0012ef88) < (f32((f.fVar64) - (f.fVar44))))) != 0))) != 0) { return 2378 } else { return 2375 }
        case 2380: if ((b(((b((f.dVar29) <= (4.6))) != 0) || ((b((0.3) <= (f.dVar45))) != 0))) != 0) { return 319 } else { return 2368 }
        case 2381: return 312
        case 2382: f.fVar67 = f32(4.8); return 2381
        case 2383: f.fVar32 = f32(0.45); return 2382
        case 2384: return 324
        case 2385: f.fVar62 = f32(4.2); return 2384
        case 2386: f.fVar67 = f32(0.55); return 318
        case 2387: return 324
        case 2388: f.fVar62 = f32(4.7); return 2387
        case 2389: f.fVar67 = f32(0.45); return 2388
        case 2390: if ((b(((b(((b(((b((f.fVar47) <= (0.5))) != 0) || ((b((f.fVar69) <= (DAT_0012f2b0))) != 0))) != 0) && ((b(((b(((b((f.dVar78) <= (7.8))) != 0) || ((b((4.3) <= (f.dVar29))) != 0))) != 0) || ((b((f.dVar36) <= (DAT_0012f160))) != 0))) != 0))) != 0) && ((b(((b(((b((DAT_0012f078) <= (f.dVar75))) != 0) || ((b(((b((f.fVar47) <= (0.25))) != 0) && ((b((f.fVar25) <= (8.5))) != 0))) != 0))) != 0) || ((b(((b((f.fVar63) <= (6.0))) != 0) && ((b((f.fVar93) <= (6.5))) != 0))) != 0))) != 0))) != 0) { return 2389 } else { return 2386 }
        case 2391: if ((b(((b((f.fVar37) <= (3.9))) != 0) || ((b(((b((f.fVar40) <= (3.9))) != 0) || ((b((f.fVar61) <= (3.9))) != 0))) != 0))) != 0) { return 2390 } else { return 2383 }
        case 2392: f.fVar67 = f32(4.2); return 2381
        case 2393: f.fVar32 = f32(0.55); return 2392
        case 2394: f.fVar67 = f32(4.5); return 2381
        case 2395: f.fVar32 = f32(0.45); return 2394
        case 2396: if ((b(((b(((b((f.dVar75) <= (DAT_0012f048))) != 0) || ((b((f.dVar29) <= (4.8))) != 0))) != 0) || ((b((f.dVar49) <= (DAT_0012f1f8))) != 0))) != 0) { return 2393 } else { return 2395 }
        case 2397: if ((b(((b(((b((-(0.3)) <= (f.dVar49))) != 0) && ((b((f.dVar45) <= (0.3))) != 0))) != 0) || ((b((4.5) <= (f.fVar71))) != 0))) != 0) { return 2391 } else { return 2396 }
        case 2398: if ((b(((b(((b((f.dVar51) <= (DAT_0012ef38))) != 0) || ((b((f.dVar38) <= (DAT_0012ef38))) != 0))) != 0) || ((b(((b((DAT_0012f048) <= (f.dVar75))) != 0) || ((b((f.fVar93) <= (6.0))) != 0))) != 0))) != 0) { return 2397 } else { return 2380 }
        case 2399: f.fVar62 = f32(3.5); return 324
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep75(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2400: f.fVar67 = f32(1.0); return 2399
        case 2401: f.fVar67 = f32(0.5); return 2399
        case 2402: return 318
        case 2403: f.fVar67 = f32(0.5); return 2402
        case 2404: if ((b(((b(((b(((b((3.8) <= (f.dVar75))) != 0) || ((b((f.fVar32) <= (0.25))) != 0))) != 0) || ((b((f.dVar28) <= (4.6))) != 0))) != 0) || ((b(((b((f.dVar45) < (0.3))) != 0) && ((b(((b((-(0.3)) < (f.dVar49))) != 0) || ((b((f32((f.fVar64) - (f.fVar44))) < (DAT_0012f178))) != 0))) != 0))) != 0))) != 0) { return 2403 } else { return 2401 }
        case 2405: if ((b((0.7) <= (f.fVar67))) != 0) { return 2400 } else { return 2404 }
        case 2406: return 323
        case 2407: if ((b(((b((f.fVar47) < (0.5))) != 0) && ((b((DAT_0012f078) < (f.dVar28))) != 0))) != 0) { return 2406 } else { return 2405 }
        case 2408: return 323
        case 2409: if ((b((f.fVar47) < (0.5))) != 0) { return 2408 } else { return 2405 }
        case 2410: if ((b(((b((66.0) <= (f.fVar31))) != 0) || ((b(((b((f.dVar75) <= (DAT_0012f060))) != 0) || ((b((f.fVar93) <= (f.fVar63))) != 0))) != 0))) != 0) { return 2407 } else { return 2409 }
        case 2411: return 324
        case 2412: f.fVar62 = f32(4.5); return 2411
        case 2413: f.fVar67 = f32(0.4); return 2412
        case 2414: f.fVar62 = f32(3.9); return 2411
        case 2415: f.fVar67 = f32(0.4); return 2414
        case 2416: if ((b(((b((4.0) <= (f.fVar80))) != 0) || ((b((f.dVar38) <= (0.6))) != 0))) != 0) { return 2413 } else { return 2415 }
        case 2417: if ((b(((b((f.param_12) < (11.0))) != 0) && ((b((f.fVar79) < (5.0))) != 0))) != 0) { return 323 } else { return 2410 }
        case 2418: if ((b(((b(((b(((b((4.5) <= (f.fVar80))) != 0) || ((b((f.fVar35) <= (1.0))) != 0))) != 0) && ((b(((b(((b((DAT_0012f098) <= (f.dVar29))) != 0) || ((b((f.dVar51) <= (DAT_0012ef70))) != 0))) != 0) && ((b(((b((4.3) <= (f.dVar29))) != 0) || ((b((f.dVar51) <= (DAT_0012f010))) != 0))) != 0))) != 0))) != 0) || ((b(((b((f.dVar78) <= (8.2))) != 0) || ((b(((b(((b((DAT_0012f060) <= (f.dVar75))) != 0) || ((b((f.dVar38) <= (DAT_0012ef38))) != 0))) != 0) || ((b((f.dVar39) < (DAT_0012f090))) != 0))) != 0))) != 0))) != 0) { return 2398 } else { return 2417 }
        case 2419: if ((b(((b(((b((f.dVar29) < (DAT_0012f150))) != 0) && ((b((66.0) < (f.fVar48))) != 0))) != 0) && ((b((DAT_0012f040) < (f.dVar51))) != 0))) != 0) { return 2418 } else { return 2356 }
        case 2420: f.dVar51 = f.fVar35; return 2419
        case 2421: if ((b(((b(((b((1.0) <= (f.fVar84))) != 0) || ((b((f.dVar30) < (DAT_0012f030))) != 0))) != 0) || ((b(((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0) || ((b(((b(((b((DAT_0012ef70) <= (f.fVar67))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0) || ((b((DAT_0012ef70) <= (f.fVar32))) != 0))) != 0))) != 0))) != 0) { return 2314 } else { return 2420 }
        case 2422: return 332
        case 2423: f.fVar32 = f32(3.5); return 2422
        case 2424: f.fVar67 = f32(0.8); return 304
        case 2425: if ((b(((b(((b(((b((f.dVar29) < (DAT_0012f048))) != 0) && ((b(((b(((b((72.0) < (f.fVar48))) != 0) || ((b((1.2) < (f.dVar38))) != 0))) != 0) && ((b((f.fVar71) < (3.5))) != 0))) != 0))) != 0) && ((b(((b((8.0) < (f.fVar25))) != 0) && ((b((6.8) < (f.dVar36))) != 0))) != 0))) != 0) && ((b(((b((0.3) < (f.fVar32))) != 0) || ((b((7.5) < (f.fVar93))) != 0))) != 0))) != 0) { return 2424 } else { return 2421 }
        case 2426: return 259
        case 2427: f.fVar81 = f32(3.5); return 2426
        case 2428: f.fVar67 = f32(0.8); return 2427
        case 2429: f.fVar81 = f32(3.0); return 2426
        case 2430: f.fVar67 = f32(1.0); return 2429
        case 2431: if ((b(((b((2.9) <= (f.dVar75))) != 0) || ((b(((b(((b((2.5) <= (f.fVar37))) != 0) && ((b((2.5) <= (f.fVar40))) != 0))) != 0) && ((b((2.5) <= (f.fVar61))) != 0))) != 0))) != 0) { return 2428 } else { return 2430 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep76(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2432: if ((b(((b(((b((readF32(f.param_1.plus(0x19c))) < (2.5))) != 0) && ((b(((b(((b((6.8) < (f.dVar39))) != 0) || ((b((6.8) < (f.dVar36))) != 0))) != 0) && ((b((f.fVar40) < (3.5))) != 0))) != 0))) != 0) && ((b(((b(((b((f.fVar37) < (3.5))) != 0) && ((b((f.dVar75) < (3.9))) != 0))) != 0) && ((b((60.0) < (f.fVar48))) != 0))) != 0))) != 0) { return 2431 } else { return 2425 }
        case 2433: return 352
        case 2434: f.fVar66 = f32(f.fVar61); return 2433
        case 2435: if ((b(!((f.bVar17) != 0))) != 0) { return 2434 } else { return 2433 }
        case 2436: f.bVar17 = b((b((f.fVar61) == (0.0))) != 0); return 2435
        case 2437: if ((b(((b(((b(!((f.bVar13) != 0))) != 0) && ((b((f.bVar16) == (f.bVar12))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar17 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar61)).isNaN)) != 0)) })()) != 0))) != 0) { return 2436 } else { return 2435 }
        case 2438: f.bVar17 = b((0) != 0); return 2437
        case 2439: f.bVar16 = b((b((f.fVar42) < (2.8))) != 0); return 303
        case 2440: f.bVar13 = b((b((f.fVar42) == (2.8))) != 0); return 2439
        case 2441: f.bVar12 = b((b(((f.fVar42)).isNaN)) != 0); return 2440
        case 2442: f.fVar42 = f32(f32((f.fVar66) + (f.param_4))); return 2441
        case 2443: f.fVar66 = f32(readF32(f.pjVar4)); return 2442
        case 2444: return 352
        case 2445: if ((b((f.iVar24) != (1))) != 0) { return 2444 } else { return 2443 }
        case 2446: f.fVar66 = f32(f.fVar61); return 2445
        case 2447: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 302
        case 2448: return 352
        case 2449: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 2448
        case 2450: f.fVar66 = f32(f32(((((3.3) - (f.dVar75))) * (ARR_0012f2d8[Int(b((f.dVar28) < (f.dVar75)))])))); return 2449
        case 2451: writeI32(f.param_1.plus(0x18c), 1); return 2450
        case 2452: if ((b(((b(((b(((b((f.fVar61) == (0.0))) != 0) && ((b((f.dVar75) < (4.3))) != 0))) != 0) && ((b((DAT_0012f030) < (f.dVar75))) != 0))) != 0) && ((b((DAT_0012f030) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) { return 2451 } else { return 2447 }
        case 2453: f.param_5 = f32(f.auVar57); return 2452
        case 2454: f.dVar28 = DAT_0012f050; return 2453
        case 2455: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2454
        case 2456: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 302
        case 2457: return 272
        case 2458: f.dVar28 = ((((3.3) - (f.dVar75))) * (f.dVar28)); return 2457
        case 2459: f.dVar28 = DAT_0012ee70; return 2458
        case 2460: if ((b((f.dVar75) <= (DAT_0012f050))) != 0) { return 2459 } else { return 2458 }
        case 2461: f.dVar28 = 0.5; return 2460
        case 2462: if ((b(((b(((b((f.fVar61) == (0.0))) != 0) && ((b((f.dVar75) < (4.3))) != 0))) != 0) && ((b(((b((DAT_0012f030) < (f.dVar75))) != 0) && ((b((DAT_0012f030) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0) { return 2461 } else { return 2456 }
        case 2463: f.param_5 = f32(f.auVar57); return 2462
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep77(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2464: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.5, 1.1, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2463
        case 2465: return 300
        case 2466: f.fVar77 = f32(4.5); return 2465
        case 2467: f.fVar67 = f32(1.2); return 2466
        case 2468: if ((b((48.0) <= (f.fVar48))) != 0) { return 2467 } else { return 2464 }
        case 2469: if ((b((f.fVar48) < (36.0))) != 0) { return 2455 } else { return 2468 }
        case 2470: f.auVar57 = f32(f.param_5); return 2469
        case 2471: return 288
        case 2472: f.fVar81 = f32(4.7); return 2471
        case 2473: if ((b(((b(((b((f.fVar84) < (DAT_0012ef70))) != 0) && ((b((f.fVar67) < (0.6))) != 0))) != 0) && ((b(((b((f32((f.fVar72) - (f.fVar42))) < (6.0))) != 0) && ((b((0x30) < (readI32(f.param_1.plus(0x21c))))) != 0))) != 0))) != 0) { return 2472 } else { return 2470 }
        case 2474: return 260
        case 2475: f.fVar67 = f32(0.5); return 2474
        case 2476: return 352
        case 2477: return 301
        case 2478: return 281
        case 2479: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 2478
        case 2480: if ((b(((b(((b((4.3) <= (f.dVar75))) != 0) || ((b((f.dVar75) <= (DAT_0012f030))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = DAT_0012f050; return DAT_0012f050 })(); _ = ({ () -> Double in f.dVar29 = DAT_0012f030; return DAT_0012f030 })(); return b((readF32(f.param_1.plus(0x298))) <= (DAT_0012f030)) })()) != 0))) != 0) { return 2479 } else { return 2477 }
        case 2481: if ((b((f.fVar66) == (0.0))) != 0) { return 2480 } else { return 2476 }
        case 2482: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar32, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2481
        case 2483: f.fVar32 = f32(3.5); return 2482
        case 2484: if ((b(((f.bVar16) != 0) || ((b((f.bVar12) != (f.bVar13))) != 0))) != 0) { return 2483 } else { return 2482 }
        case 2485: f.fVar32 = f32(f.fVar71); return 2484
        case 2486: f.bVar13 = b((0) != 0); return 2485
        case 2487: f.bVar16 = b((b((f.fVar71) == (3.5))) != 0); return 2486
        case 2488: f.bVar12 = b((b((f.fVar71) < (3.5))) != 0); return 2487
        case 2489: if ((b(!((b(((f.fVar71)).isNaN)) != 0))) != 0) { return 2488 } else { return 2485 }
        case 2490: f.bVar13 = b((1) != 0); return 2489
        case 2491: f.bVar16 = b((0) != 0); return 2490
        case 2492: f.bVar12 = b((0) != 0); return 2491
        case 2493: if ((b((f.dVar75) < (3.9))) != 0) { return 2492 } else { return 2485 }
        case 2494: f.bVar13 = b((0) != 0); return 2493
        case 2495: f.bVar16 = b((1) != 0); return 2494
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep78(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2496: f.bVar12 = b((0) != 0); return 2495
        case 2497: if ((b(((b((48.0) < (f.fVar48))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar32 = f32(3.0); return f32(3.0) })(); return b((f.fVar67) < (DAT_0012ef70)) })()) != 0))) != 0) { return 2496 } else { return 2482 }
        case 2498: f.fVar32 = f32(3.0); return 2497
        case 2499: return 296
        case 2500: writeI32(f.param_1.plus(0x18c), 1); return 2499
        case 2501: f.dVar29 = ((f.dVar29) - (f.dVar75)); return 2500
        case 2502: f.dVar28 = ARR_0012f2d8[Int(b((f.dVar28) < (f.dVar75)))]; return 2501
        case 2503: return 281
        case 2504: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 2503
        case 2505: if ((b(((b(((b((DAT_0012f050) <= (f.dVar75))) != 0) || ((b((f.dVar75) <= (DAT_0012f070))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = DAT_0012f068; return DAT_0012f068 })(); _ = ({ () -> Double in f.dVar29 = DAT_0012f070; return DAT_0012f070 })(); return b((readF32(f.param_1.plus(0x298))) <= (DAT_0012f070)) })()) != 0))) != 0) { return 2504 } else { return 301 }
        case 2506: if ((b((f.fVar66) == (0.0))) != 0) { return 2505 } else { return 2476 }
        case 2507: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.5, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2506
        case 2508: if ((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0) { return 2498 } else { return 2507 }
        case 2509: return 324
        case 2510: f.fVar67 = f32(0.65); return 2509
        case 2511: f.fVar62 = f32(4.3); return 2510
        case 2512: f.fVar62 = f32(4.9); return 2510
        case 2513: if ((b(((b(((b((f.fVar37) <= (3.9))) != 0) || ((b((f.fVar40) <= (3.9))) != 0))) != 0) || ((b((f.fVar61) <= (3.9))) != 0))) != 0) { return 2511 } else { return 2512 }
        case 2514: if ((b(((b(((b(((b((f.fVar84) < (1.2))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (6.0))) != 0))) != 0) && ((b((f.fVar67) < (1.0))) != 0))) != 0) && ((b((60.0) < (f.fVar48))) != 0))) != 0) { return 2513 } else { return 2508 }
        case 2515: if ((b(((b((f.param_14) < (0x6c1))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0) { return 2514 } else { return 2475 }
        case 2516: f.fVar67 = f32(0.5); return 2474
        case 2517: if ((b(((b(((b((4.3) <= (f.dVar75))) != 0) || ((b((f.fVar61) <= (3.3))) != 0))) != 0) || ((b(((b((f.fVar40) <= (3.3))) != 0) || ((b(((b((f.fVar37) <= (3.3))) != 0) || ((b((readI32(f.param_1.plus(0x278))) < (1))) != 0))) != 0))) != 0))) != 0) { return 2515 } else { return 2516 }
        case 2518: return 287
        case 2519: f.fVar67 = f32(0.5); return 2518
        case 2520: f.fVar77 = f32(4.5); return 2519
        case 2521: if ((b(((b(((b((1.0) <= (f.fVar43))) != 0) || ((b((1.0) <= (f.fVar90))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar77 = f32(f.fVar71); return f32(f.fVar71) })(); return b((1.0) <= (f.fVar73)) })()) != 0))) != 0) { return 2520 } else { return 2519 }
        case 2522: if ((b(((b(((b(((b((48.0) < (f.fVar48))) != 0) && ((b((3.9) < (f.fVar61))) != 0))) != 0) && ((b(((b((3.9) < (f.fVar40))) != 0) && ((b(((b((3.9) < (f.fVar37))) != 0) && ((b((3.9) < (f.fVar83))) != 0))) != 0))) != 0))) != 0) && ((b((f.fVar63) < (8.0))) != 0))) != 0) { return 2521 } else { return 2517 }
        case 2523: if ((f.bVar16) != 0) { return 2522 } else { return 2473 }
        case 2524: return 336
        case 2525: f.auVar53 = f32(f.param_5); return 2524
        case 2526: f.fVar77 = f32(4.5); return 300
        case 2527: f.fVar67 = f32(0.55); return 2526
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep79(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2528: return 324
        case 2529: f.fVar62 = f32(3.5); return 2528
        case 2530: f.fVar67 = f32(1.0); return 2529
        case 2531: return 298
        case 2532: f.fVar67 = f32(0.95); return 2531
        case 2533: if ((b(((b(((b((f.dVar45) < (0.3))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (7.0))) != 0))) != 0) && ((b((-(0.3)) < (f.dVar49))) != 0))) != 0) { return 2532 } else { return 297 }
        case 2534: if ((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0) { return 2533 } else { return 2527 }
        case 2535: return 291
        case 2536: f.fVar67 = f32(1.1); return 2535
        case 2537: return 290
        case 2538: f.fVar67 = f32(1.1); return 2537
        case 2539: if ((b(((b((f.dVar75) < (DAT_0012f030))) != 0) && ((b(((b((1.5) < (f.fVar47))) != 0) && ((b((DAT_0012f040) < (f.fVar32))) != 0))) != 0))) != 0) { return 2538 } else { return 2536 }
        case 2540: if ((b(((b((0.5) <= (f.fVar32))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) { return 2539 } else { return 2534 }
        case 2541: return 352
        case 2542: f.fVar66 = f32(f.fVar61); return 2541
        case 2543: writeI64(f.param_1.plus(0x18c), Int64((0))); return 2542
        case 2544: if ((b(((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) || ((b(((b((f.fVar61) != (0.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(readF32(f.pjVar4)); return f32(readF32(f.pjVar4)) })(); return b((f32((readF32(f.pjVar4)) + (f.param_4))) <= (f.fVar62)) })()) != 0))) != 0))) != 0) { return 2543 } else { return 2541 }
        case 2545: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 2541
        case 2546: f.fVar66 = f32(f32(((f.dVar29) * (f.dVar28)))); return 2545
        case 2547: writeI32(f.param_1.plus(0x18c), 1); return 2546
        case 2548: f.dVar28 = ARR_0012f2d8[Int(b((DAT_0012f050) < (f.dVar28)))]; return 2547
        case 2549: f.dVar29 = ((DAT_0012f030) - (f.dVar28)); return 2548
        case 2550: if ((b(((b(((b((f.fVar61) != (0.0))) != 0) || ((b((4.3) <= (f.dVar28))) != 0))) != 0) || ((b(((b((f.dVar28) <= (DAT_0012f030))) != 0) || ((b(((b((f.fVar76) <= (f.dVar87))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (DAT_0012f030))) != 0))) != 0))) != 0))) != 0) { return 2544 } else { return 2549 }
        case 2551: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.2, 1.4, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2550
        case 2552: f.dVar28 = f.dVar75; return 2551
        case 2553: f.fVar66 = f32(f32(((f.dVar29) * (f.dVar28)))); return 2541
        case 2554: writeF32(f.param_1.plus(400), f32(f32(((f.dVar29) * (f.dVar28))))); return 2553
        case 2555: f.dVar29 = ((2.5) - (f.dVar75)); return 296
        case 2556: writeI32(f.param_1.plus(0x18c), 1); return 2555
        case 2557: f.dVar28 = ARR_0012f2d8[Int(b((2.8) < (f.dVar75)))]; return 2556
        case 2558: return 264
        case 2559: return 292
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep80(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2560: f.fVar42 = f32(2.5); return 2559
        case 2561: f.fVar66 = f32(readF32(f.pjVar4)); return 2560
        case 2562: if ((b(((b((readI32(f.param_1.plus(0x18c))) == (1))) != 0) && ((b((f.fVar61) == (0.0))) != 0))) != 0) { return 2561 } else { return 2558 }
        case 2563: if ((b(((b(((b(((b((DAT_0012f050) <= (f.dVar28))) != 0) || ((b((f.fVar61) != (0.0))) != 0))) != 0) || ((b((f.dVar75) <= (DAT_0012f070))) != 0))) != 0) || ((b(((b((60.0) <= (f.fVar48))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (2.3))) != 0))) != 0))) != 0) { return 2562 } else { return 2557 }
        case 2564: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.5, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2563
        case 2565: f.dVar28 = f.dVar75; return 2564
        case 2566: if ((b(((b(((b((f.fVar63) <= (10.0))) != 0) && ((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0))) != 0) || ((b((2.8) <= (f.dVar75))) != 0))) != 0) { return 2552 } else { return 2565 }
        case 2567: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.5, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2541
        case 2568: if ((b(((b(((b(((b((f.fVar48) <= (54.0))) != 0) || ((b(((b((1.5) <= (f.fVar47))) != 0) && ((b((11.0) <= (f.fVar72))) != 0))) != 0))) != 0) || ((b(((b((7.5) <= (f.fVar63))) != 0) && ((b((DAT_0012f178) <= (f32((f.fVar64) - (f.fVar44))))) != 0))) != 0))) != 0) || ((b(((b((2.0) <= (f.fVar35))) != 0) || ((b((9.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0))) != 0) { return 2566 } else { return 2567 }
        case 2569: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.9, 0.6, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2541
        case 2570: if ((b(((b(((b(((b((0.25) <= (f.fVar32))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0) || ((b((1.0) <= (f.fVar47))) != 0))) != 0) || ((b((7.8) <= (f.dVar36))) != 0))) != 0) { return 2568 } else { return 2569 }
        case 2571: return 260
        case 2572: f.fVar81 = f32(4.5); return 2571
        case 2573: f.fVar67 = f32(0.55); return 2572
        case 2574: if ((b(((b(((b((f.fVar84) < (DAT_0012ef70))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (6.0))) != 0))) != 0) && ((b(((b((f.fVar67) < (DAT_0012ef70))) != 0) && ((b((72.0) < (f.fVar48))) != 0))) != 0))) != 0) { return 2573 } else { return 2570 }
        case 2575: if ((b((0x35f) < (f.param_14))) != 0) { return 2574 } else { return 2540 }
        case 2576: f.fVar77 = f32(3.2); return 300
        case 2577: f.fVar67 = f32(1.1); return 2576
        case 2578: f.fVar77 = f32(3.9); return 300
        case 2579: f.fVar67 = f32(0.55); return 2578
        case 2580: if ((b(((b(((b((1.0) <= (f.fVar84))) != 0) || ((b((DAT_0012ef70) <= (f.fVar67))) != 0))) != 0) || ((b((7.5) <= (f.fVar63))) != 0))) != 0) { return 2577 } else { return 2579 }
        case 2581: return 352
        case 2582: f.param_5 = f32(f.auVar60); return 2581
        case 2583: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2582
        case 2584: f.fVar67 = f32(2.5); return 2583
        case 2585: return 299
        case 2586: if ((b(((b((f.dVar45) < (0.3))) != 0) && ((b(((b((f.dVar39) < (7.8))) != 0) || ((b((f.dVar49) <= (-(0.3)))) != 0))) != 0))) != 0) { return 2585 } else { return 2584 }
        case 2587: f.fVar67 = f32(3.0); return 2583
        case 2588: if ((b(((b((0.3) <= (f.dVar45))) != 0) || ((b((f.dVar49) <= (-(0.3)))) != 0))) != 0) { return 2586 } else { return 299 }
        case 2589: f.auVar60 = f32(f.param_5); return 2588
        case 2590: return 352
        case 2591: return 301
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep81(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2592: return 281
        case 2593: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 2592
        case 2594: if ((b(((b(((b((4.3) <= (f.dVar75))) != 0) || ((b((f.dVar75) <= (DAT_0012f030))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar28 = DAT_0012f050; return DAT_0012f050 })(); _ = ({ () -> Double in f.dVar29 = DAT_0012f030; return DAT_0012f030 })(); return b((readF32(f.param_1.plus(0x298))) <= (DAT_0012f030)) })()) != 0))) != 0) { return 2593 } else { return 2591 }
        case 2595: if ((b((f.fVar66) == (0.0))) != 0) { return 2594 } else { return 2590 }
        case 2596: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2595
        case 2597: if ((b(((b(((b((f.fVar48) < (48.0))) != 0) && ((b((f.fVar63) < (8.5))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1c4))) < (0.5))) != 0))) != 0) { return 2596 } else { return 2589 }
        case 2598: return 324
        case 2599: f.fVar62 = f32(3.0); return 2598
        case 2600: f.fVar67 = f32(1.2); return 2599
        case 2601: f.fVar62 = f32(2.5); return 2598
        case 2602: f.fVar67 = f32(1.2); return 2601
        case 2603: if ((b((f.fVar63) <= (8.5))) != 0) { return 2600 } else { return 2602 }
        case 2604: return 297
        case 2605: if ((b(((b(((b((48.0) < (f.fVar48))) != 0) && ((b((f.fVar63) < (7.5))) != 0))) != 0) && ((b((f.fVar93) < (7.5))) != 0))) != 0) { return 2604 } else { return 2603 }
        case 2606: f.fVar62 = f32(3.9); return 2598
        case 2607: f.fVar67 = f32(0.9); return 298
        case 2608: if ((b(((b((f.fVar48) <= (54.0))) != 0) || ((b((f.dVar49) <= (-(0.35)))) != 0))) != 0) { return 2605 } else { return 2607 }
        case 2609: f.fVar62 = f32(4.5); return 2598
        case 2610: f.fVar67 = f32(0.55); return 2609
        case 2611: if ((b(((b((DAT_0012ef70) <= (f.fVar84))) != 0) || ((b(((b((DAT_0012ef70) <= (f.fVar67))) != 0) || ((b((f.fVar48) <= (66.0))) != 0))) != 0))) != 0) { return 2608 } else { return 2610 }
        case 2612: if ((b(((b((f.fVar84) <= (1.0))) != 0) && ((b((f.fVar67) <= (1.0))) != 0))) != 0) { return 2611 } else { return 2597 }
        case 2613: if ((b((2.0) < (f.fVar42))) != 0) { return 2612 } else { return 2580 }
        case 2614: if ((b((3.0) < (f.fVar42))) != 0) { return 2575 } else { return 2613 }
        case 2615: f.fVar62 = f32(3.0); return 2614
        case 2616: return 324
        case 2617: f.fVar62 = f32(4.2); return 2616
        case 2618: f.fVar67 = f32(0.55); return 294
        case 2619: f.fVar62 = f32(4.7); return 2616
        case 2620: f.fVar67 = f32(0.5); return 2619
        case 2621: return 295
        case 2622: if ((b(((b((f.fVar71) < (4.5))) != 0) && ((b((f.dVar49) < (DAT_0012f1f8))) != 0))) != 0) { return 2621 } else { return 2620 }
        case 2623: return 294
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep82(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2624: f.fVar67 = f32(0.5); return 2623
        case 2625: if ((b(((b((9.0) < (f.fVar72))) != 0) && ((b((6.5) < (f.fVar63))) != 0))) != 0) { return 2624 } else { return 2620 }
        case 2626: if ((b((f.fVar71) < (4.5))) != 0) { return 295 } else { return 2620 }
        case 2627: if ((b((f.dVar45) <= (0.3))) != 0) { return 2622 } else { return 2626 }
        case 2628: if ((b((108.0) < (f.fVar48))) != 0) { return 2618 } else { return 2627 }
        case 2629: return 352
        case 2630: f.fVar66 = f32(f32(f.dVar28)); return 2629
        case 2631: writeF32(f.param_1.plus(400), f32(f32(f.dVar28))); return 2630
        case 2632: f.dVar28 = ((3.3) - (f.dVar75)); return 293
        case 2633: if ((b((f.dVar75) <= (f.dVar29))) != 0) { return 2632 } else { return 293 }
        case 2634: writeI32(f.param_1.plus(0x18c), 1); return 2633
        case 2635: f.dVar28 = ((((3.3) - (f.dVar75))) * (DAT_0012ef38)); return 2634
        case 2636: return 264
        case 2637: return 352
        case 2638: if ((b((f.fVar42) < (f32((f.fVar66) + (f.param_4))))) != 0) { return 2637 } else { return 2636 }
        case 2639: f.fVar42 = f32(3.0); return 292
        case 2640: f.fVar66 = f32(readF32(f.pjVar4)); return 2639
        case 2641: if ((b(((b((readI32(f.param_1.plus(0x18c))) == (1))) != 0) && ((b((f.fVar61) == (0.0))) != 0))) != 0) { return 2640 } else { return 2636 }
        case 2642: if ((b(((b(((b((f.dVar75) <= (DAT_0012f030))) != 0) || ((b((DAT_0012f048) <= (f.dVar75))) != 0))) != 0) || ((b(((b((f.fVar61) != (0.0))) != 0) || ((b(((b((f.fVar76) <= (f.dVar28))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (DAT_0012f030))) != 0))) != 0))) != 0))) != 0) { return 2641 } else { return 2635 }
        case 2643: f.dVar29 = DAT_0012f050; return 2642
        case 2644: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2643
        case 2645: f.dVar28 = DAT_0012ef70; return 2644
        case 2646: return 352
        case 2647: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, f.fVar32, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2646
        case 2648: f.fVar67 = f32(f.fVar71); return 2647
        case 2649: f.fVar32 = f32(0.9); return 2648
        case 2650: return 352
        case 2651: f.fVar66 = f32(0.0); return 2650
        case 2652: writeF32(f.pjVar4, f32(0.0)); return 2651
        case 2653: if ((b(((b(((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) || ((b((f32((readF32(f.pjVar4)) + (f.param_4))) <= (DAT_0012f030))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(readF32(f.pjVar4)); return f32(readF32(f.pjVar4)) })(); return b((readF32(f.param_1.plus(0x298))) <= (3.0)) })()) != 0))) != 0) { return 2652 } else { return 2650 }
        case 2654: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 2650
        case 2655: writeI32(f.param_1.plus(0x18c), 1); return 2654
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep83(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2656: f.fVar66 = f32(f32(((ARR_0012f2d8[Int(b((DAT_0012f050) < (f.dVar75)))]) * (((3.0) - (f.fVar71)))))); return 2655
        case 2657: if ((b(((b(((b((4.5) <= (f.fVar71))) != 0) || ((b(((b((f.dVar75) <= (DAT_0012f030))) != 0) || ((b((f.dVar38) <= (1.2))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.0))) != 0))) != 0) { return 2653 } else { return 2656 }
        case 2658: if ((b(((b((3.9) <= (f.dVar75))) != 0) || ((b((7.0) <= (f.fVar93))) != 0))) != 0) { return 2657 } else { return 2649 }
        case 2659: f.fVar32 = f32(1.5); return 2647
        case 2660: f.fVar67 = f32(3.5); return 2659
        case 2661: f.fVar67 = f32(4.2); return 2659
        case 2662: if ((b(((b(((b((f.dVar75) <= (DAT_0012f050))) != 0) || ((b((1.0) <= (f.fVar47))) != 0))) != 0) || ((b(((b((5.0) <= (f.fVar80))) != 0) || ((b((f.fVar91) <= (6.5))) != 0))) != 0))) != 0) { return 2660 } else { return 2661 }
        case 2663: if ((b((DAT_0012ee90) <= (f.fVar35))) != 0) { return 2658 } else { return 2662 }
        case 2664: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar71, 0.9, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2646
        case 2665: if ((b(((b((f.param_14) < (0x6c1))) != 0) || ((b(((b(((b((f.fVar71) <= (3.5))) != 0) || ((b((DAT_0012f098) <= (f.dVar75))) != 0))) != 0) || ((b((1.0) <= (f.fVar47))) != 0))) != 0))) != 0) { return 2663 } else { return 2664 }
        case 2666: if ((b(((b((32.0) <= (f.fVar48))) != 0) || ((b((f.fVar67) <= (DAT_0012ef70))) != 0))) != 0) { return 2665 } else { return 2645 }
        case 2667: f.dVar28 = ((((2.5) - (f.dVar75))) * (f.dVar29)); return 293
        case 2668: f.dVar29 = f.dVar28; return 2667
        case 2669: if ((b((f.dVar75) <= (2.8))) != 0) { return 2668 } else { return 2667 }
        case 2670: f.dVar29 = 0.5; return 2669
        case 2671: writeI32(f.param_1.plus(0x18c), 1); return 2670
        case 2672: return 352
        case 2673: return 264
        case 2674: if ((b(((b(((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) || ((b((f.fVar61) != (0.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(readF32(f.pjVar4)); return f32(readF32(f.pjVar4)) })(); return b((f32((readF32(f.pjVar4)) + (f.param_4))) <= (f.fVar32)) })()) != 0))) != 0) { return 2673 } else { return 2672 }
        case 2675: if ((b(((b(((b(((b((f.dVar75) <= (DAT_0012f070))) != 0) || ((b((3.5) <= (f.fVar71))) != 0))) != 0) || ((b((f.fVar61) != (0.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (2.3))) != 0))) != 0) { return 2674 } else { return 2671 }
        case 2676: f.dVar28 = DAT_0012ee70; return 2675
        case 2677: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2676
        case 2678: f.fVar67 = f32(2.5); return 2677
        case 2679: if ((b(((f.bVar16) != 0) || ((b((f.bVar12) != (f.bVar13))) != 0))) != 0) { return 2678 } else { return 2677 }
        case 2680: f.fVar67 = f32(3.5); return 2679
        case 2681: f.fVar32 = f32(2.5); return 2680
        case 2682: f.bVar13 = b((0) != 0); return 2681
        case 2683: f.bVar16 = b((b((f.fVar71) == (3.5))) != 0); return 2682
        case 2684: f.bVar12 = b((b((f.fVar71) < (3.5))) != 0); return 2683
        case 2685: if ((b(!((b(((f.fVar71)).isNaN)) != 0))) != 0) { return 2684 } else { return 2681 }
        case 2686: f.bVar13 = b((1) != 0); return 2685
        case 2687: f.bVar16 = b((0) != 0); return 2686
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep84(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2688: f.bVar12 = b((0) != 0); return 2687
        case 2689: if ((b((48.0) < (f.fVar48))) != 0) { return 2688 } else { return 2681 }
        case 2690: f.bVar13 = b((0) != 0); return 2689
        case 2691: f.bVar16 = b((1) != 0); return 2690
        case 2692: f.bVar12 = b((0) != 0); return 2691
        case 2693: if ((b(((b(((b((72.0) <= (f.fVar48))) != 0) || ((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0))) != 0) || ((b((f.fVar67) <= (0.6))) != 0))) != 0) { return 2666 } else { return 2692 }
        case 2694: return 260
        case 2695: f.fVar81 = f32(4.2); return 2694
        case 2696: f.fVar67 = f32(0.65); return 2695
        case 2697: if ((b(((b(((b(((b((DAT_0012f060) < (f.dVar75))) != 0) && ((b((3.3) < (f.dVar51))) != 0))) != 0) && ((b((3.3) < (f.dVar82))) != 0))) != 0) && ((b(((b((3.3) < (f.dVar89))) != 0) && ((b((54.0) < (f.fVar48))) != 0))) != 0))) != 0) { return 2696 } else { return 2693 }
        case 2698: if ((b(((b(((b((1.0) <= (f.fVar84))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) || ((b(((b((f.fVar48) <= (72.0))) != 0) || ((b((5.8) <= (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0))) != 0) { return 2697 } else { return 2628 }
        case 2699: return 300
        case 2700: f.fVar77 = f32(3.0); return 2699
        case 2701: f.fVar67 = f32(1.0); return 290
        case 2702: f.fVar77 = f32(3.5); return 2699
        case 2703: f.fVar67 = f32(1.0); return 291
        case 2704: if ((b(((b(((b((11.5) <= (f.fVar72))) != 0) || ((b((f.fVar48) <= (54.0))) != 0))) != 0) || ((b(((b((7.5) <= (f.fVar63))) != 0) || ((b((1.2) <= (f.dVar38))) != 0))) != 0))) != 0) { return 2701 } else { return 2703 }
        case 2705: if ((b(!((f.bVar16) != 0))) != 0) { return 2704 } else { return 2698 }
        case 2706: if ((b((4.0) < (f.fVar42))) != 0) { return 2705 } else { return 2615 }
        case 2707: if ((b((f.fVar42) <= (4.5))) != 0) { return 2706 } else { return 2523 }
        case 2708: return 352
        case 2709: return 303
        case 2710: f.bVar16 = b((b((f.fVar34) < (f.fVar42))) != 0); return 2709
        case 2711: f.bVar13 = b((b((f.fVar34) == (f.fVar42))) != 0); return 2710
        case 2712: f.bVar12 = b((b(((b(((f.fVar34)).isNaN)) != 0) || ((b(((f.fVar42)).isNaN)) != 0))) != 0); return 2711
        case 2713: f.fVar34 = f32(f32((f.fVar66) + (f.param_4))); return 2712
        case 2714: f.fVar42 = f32(3.0); return 289
        case 2715: f.fVar66 = f32(readF32(f.pjVar4)); return 2714
        case 2716: if ((b((readI32(f.param_1.plus(0x18c))) == (1))) != 0) { return 2715 } else { return 2708 }
        case 2717: f.fVar66 = f32(f.fVar61); return 2716
        case 2718: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 2708
        case 2719: writeI32(f.param_1.plus(0x18c), 1); return 2718
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep85(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2720: f.fVar66 = f32(f32(((((3.3) - (f.dVar28))) * (f.dVar29)))); return 2719
        case 2721: f.dVar29 = DAT_0012ee70; return 2720
        case 2722: if ((b((f.dVar28) <= (DAT_0012f050))) != 0) { return 2721 } else { return 2720 }
        case 2723: f.dVar29 = 0.5; return 2722
        case 2724: if ((b(((b(((b(((b((f.fVar61) != (0.0))) != 0) || ((b((4.3) <= (f.dVar28))) != 0))) != 0) || ((b((f.dVar28) <= (DAT_0012f030))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.0))) != 0))) != 0) { return 2717 } else { return 2723 }
        case 2725: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2724
        case 2726: f.dVar28 = f.dVar75; return 2725
        case 2727: return 336
        case 2728: f.fVar77 = f32(4.7); return 2727
        case 2729: f.fVar67 = f32(0.5); return 2728
        case 2730: f.fVar77 = f32(3.7); return 2727
        case 2731: f.fVar67 = f32(0.65); return 2730
        case 2732: if ((b(((b((f.fVar25) <= (9.0))) != 0) || ((b((f.fVar63) <= (6.0))) != 0))) != 0) { return 2729 } else { return 2731 }
        case 2733: f.auVar53 = f32(f.param_5); return 2732
        case 2734: if ((b(((b(((b((f.fVar84) < (1.5))) != 0) && ((b((f.fVar67) < (DAT_0012ee80))) != 0))) != 0) && ((b(((b((54.0) < (f.fVar48))) != 0) && ((b((f.fVar63) < (8.5))) != 0))) != 0))) != 0) { return 2733 } else { return 2726 }
        case 2735: return 260
        case 2736: f.fVar67 = f32(0.5); return 2735
        case 2737: f.fVar81 = f32(4.8); return 288
        case 2738: return 336
        case 2739: f.auVar53 = f32(f.param_5); return 2738
        case 2740: f.fVar67 = f32(0.8); return 287
        case 2741: f.fVar77 = f32(4.2); return 2740
        case 2742: if ((b(((b(((b((0.5) <= (f.fVar43))) != 0) || ((b((0.5) <= (f.fVar90))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar77 = f32(f.fVar71); return f32(f.fVar71) })(); return b((0.5) <= (f.fVar73)) })()) != 0))) != 0) { return 2741 } else { return 2740 }
        case 2743: if ((b(((b(((b(((b((DAT_0012ef70) <= (f.fVar32))) != 0) || ((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) || ((b((f.fVar48) <= (72.0))) != 0))) != 0) { return 2742 } else { return 2737 }
        case 2744: if ((f.bVar16) != 0) { return 2743 } else { return 2734 }
        case 2745: if ((b((DAT_0012f150) < (f.dVar30))) != 0) { return 2744 } else { return 2707 }
        case 2746: return 352
        case 2747: return 286
        case 2748: f.dVar30 = ((5.5) - (f.dVar30)); return 2747
        case 2749: if ((b((((f.dVar30) + (-(5.5)))) < (0.6))) != 0) { return 2748 } else { return 2746 }
        case 2750: return 230
        case 2751: f.dVar30 = ((f.dVar30) * (0.5)); return 2750
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep86(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2752: f.dVar30 = ((DAT_0012f150) - (f.dVar30)); return 286
        case 2753: if ((b((((f.dVar30) + (DAT_0012f158))) < (0.6))) != 0) { return 2752 } else { return 2746 }
        case 2754: if ((b((11.0) <= (f.fVar72))) != 0) { return 2749 } else { return 2753 }
        case 2755: f.dVar30 = f.param_6; return 2754
        case 2756: if ((b((f.fVar42) < (7.0))) != 0) { return 2755 } else { return 2746 }
        case 2757: f.fVar66 = f32(0.0); return 2756
        case 2758: f.fVar66 = f32(((((5.0) - (f.fVar42))) * (0.5))); return 2746
        case 2759: f.fVar66 = f32(((((5.0) - (f.param_6))) * (0.5))); return 2746
        case 2760: if ((b((0.6) <= (((f.param_6) + (-(5.0)))))) != 0) { return 2758 } else { return 2759 }
        case 2761: return 230
        case 2762: f.dVar30 = ((((f.dVar28) - (f.dVar30))) * (0.5)); return 2761
        case 2763: return 352
        case 2764: return 286
        case 2765: f.dVar30 = ((5.5) - (f.dVar30)); return 2764
        case 2766: if ((b((((f.dVar30) + (-(5.5)))) < (0.5))) != 0) { return 2765 } else { return 2763 }
        case 2767: f.fVar66 = f32(0.0); return 2766
        case 2768: if ((b((0.6) <= (((f.dVar30) + (DAT_0012f158))))) != 0) { return 2767 } else { return 2762 }
        case 2769: f.dVar28 = DAT_0012f150; return 2768
        case 2770: f.dVar28 = 5.1; return 2762
        case 2771: if ((b((0.6) <= (((f.dVar30) + (-(5.1)))))) != 0) { return 2769 } else { return 2770 }
        case 2772: if ((b((11.0) <= (f.fVar72))) != 0) { return 2771 } else { return 2760 }
        case 2773: if ((b(((b((1.5) <= (f.fVar62))) != 0) || ((b((DAT_0012ee80) <= (f.fVar67))) != 0))) != 0) { return 2757 } else { return 2772 }
        case 2774: if ((b((6.0) < (f.fVar42))) != 0) { return 2773 } else { return 2745 }
        case 2775: if ((b((10.0) <= (f.fVar72))) != 0) { return 2774 } else { return 2432 }
        case 2776: if ((b(((b((0x360) < (f.param_14))) != 0) || ((b((DAT_0012ee90) <= (f.dVar30))) != 0))) != 0) { return 2775 } else { return 2072 }
        case 2777: return 352
        case 2778: f.fVar66 = f32(((4.5) - (f.param_6))); return 2777
        case 2779: if ((b(((b((((f.param_6) + (-(4.5)))) < (0.5))) != 0) && ((b((((f.dVar89) + (-(4.5)))) < (0.0))) != 0))) != 0) { return 2778 } else { return 2777 }
        case 2780: return 286
        case 2781: f.dVar30 = ((DAT_0012f030) - (f.dVar30)); return 2780
        case 2782: if ((b((((f.param_6) + (DAT_0012f0a0))) < (0.6))) != 0) { return 2781 } else { return 2777 }
        case 2783: if ((b((f.fVar84) <= (1.0))) != 0) { return 2779 } else { return 2782 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep87(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2784: f.fVar66 = f32(f32(((((((6.6) - (f.dVar28))) - (f.dVar52))) / (3.0)))); return 2777
        case 2785: if ((b((((f.dVar28) + (-(3.3)))) < (0.5))) != 0) { return 2784 } else { return 2777 }
        case 2786: f.fVar66 = f32(f32(((f.dVar28) - (f.dVar30)))); return 2777
        case 2787: f.dVar28 = 3.3; return 270
        case 2788: f.fVar66 = f32(f32(((((((6.6) - (f.dVar30))) - (f.dVar28))) * (0.5)))); return 2777
        case 2789: if ((b((0.6) <= (((f.dVar28) + (-(3.3)))))) != 0) { return 2787 } else { return 2788 }
        case 2790: if ((b((0.0) <= (((((6.6) - (f.dVar30))) - (f.dVar52))))) != 0) { return 2785 } else { return 2789 }
        case 2791: f.dVar28 = f.param_6; return 2790
        case 2792: if ((b((abs(f32((f.fVar42) - (f.fVar68)))) < (0.5))) != 0) { return 2783 } else { return 2791 }
        case 2793: if ((b((DAT_0012f070) < (f.dVar30))) != 0) { return 2792 } else { return 2777 }
        case 2794: f.fVar66 = f32(0.0); return 2793
        case 2795: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 2777
        case 2796: writeI32(f.param_1.plus(0x18c), 1); return 2795
        case 2797: f.fVar66 = f32(f32(((((DAT_0012f030) - (f.dVar75))) * (ARR_0012f2d8[Int(b((DAT_0012f050) < (f.dVar75)))])))); return 2796
        case 2798: return 277
        case 2799: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 2798
        case 2800: if ((b(((b(((b(((b((f.fVar61) != (0.0))) != 0) || ((b((f.dVar75) <= (DAT_0012f030))) != 0))) != 0) || ((b((DAT_0012f048) <= (f.dVar75))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (DAT_0012f030))) != 0))) != 0) { return 2799 } else { return 2797 }
        case 2801: f.param_5 = f32(f.auVar59); return 2800
        case 2802: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2801
        case 2803: f.auVar59 = f32(f.param_5); return 2802
        case 2804: f.fVar67 = f32(3.2); return 2803
        case 2805: f.fVar67 = f32(2.8); return 2803
        case 2806: if ((b(((b(((b((f.dVar38) <= (DAT_0012ee90))) != 0) || ((b((f.dVar36) <= (8.2))) != 0))) != 0) || ((b(((b((f.dVar75) <= (DAT_0012f038))) != 0) || ((b((f.dVar39) <= (8.2))) != 0))) != 0))) != 0) { return 2804 } else { return 2805 }
        case 2807: return 271
        case 2808: if ((b(((b((f.fVar31) < (60.0))) != 0) && ((b((f32((f.fVar80) + (f32((f32((f.fVar91) - (f.fVar79))) - (f.fVar79))))) < (0.3))) != 0))) != 0) { return 2807 } else { return 2806 }
        case 2809: return 352
        case 2810: return 289
        case 2811: f.fVar42 = f32(2.5); return 2810
        case 2812: f.fVar66 = f32(readF32(f.pjVar4)); return 2811
        case 2813: if ((b((readI32(f.param_1.plus(0x18c))) == (1))) != 0) { return 2812 } else { return 2809 }
        case 2814: f.fVar66 = f32(f.fVar61); return 2813
        case 2815: return 267
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep88(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2816: writeI32(f.param_1.plus(0x18c), 1); return 2815
        case 2817: f.dVar29 = ((2.5) - (f.dVar75)); return 2816
        case 2818: f.dVar28 = ARR_0012f2d8[Int(b((2.8) < (f.dVar75)))]; return 2817
        case 2819: if ((b(((b(((b(((b((f.fVar32) < (f.fVar76))) != 0) && ((b((f.fVar67) < (3.5))) != 0))) != 0) && ((b((2.5) < (f.fVar67))) != 0))) != 0) && ((b(((b((f.fVar61) == (0.0))) != 0) && ((b((2.5) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0) { return 2818 } else { return 2814 }
        case 2820: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.5, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2819
        case 2821: f.fVar67 = f32(f.fVar71); return 2820
        case 2822: f.fVar32 = f32(1.0); return 2821
        case 2823: if ((b((2.4) < (readF32(f.param_1.plus(0x298))))) != 0) { return 2822 } else { return 2806 }
        case 2824: if ((b((f.fVar31) < (60.0))) != 0) { return 271 } else { return 2806 }
        case 2825: if ((b((f.dVar39) <= (DAT_0012f2a0))) != 0) { return 2808 } else { return 2824 }
        case 2826: if ((b(((b((DAT_0012ef38) < (readF32(f.param_1.plus(0x1c4))))) != 0) && ((b((f.dVar75) < (3.3))) != 0))) != 0) { return 2825 } else { return 2806 }
        case 2827: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 2777
        case 2828: writeI32(f.param_1.plus(0x18c), 1); return 2827
        case 2829: f.fVar66 = f32(f32(f.dVar28)); return 2828
        case 2830: f.dVar28 = ((((3.3) - (f.dVar75))) * (DAT_0012ee70)); return 272
        case 2831: if ((b((f.dVar75) <= (DAT_0012f050))) != 0) { return 2830 } else { return 272 }
        case 2832: f.dVar28 = ((((3.5) - (f.dVar75))) * (0.5)); return 2831
        case 2833: return 276
        case 2834: if ((b(((b(((b((f.fVar61) != (0.0))) != 0) || ((b((f.fVar32) <= (3.5))) != 0))) != 0) || ((b(((b((4.5) <= (f.fVar32))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.3))) != 0))) != 0))) != 0) { return 2833 } else { return 2832 }
        case 2835: f.param_5 = f32(f.auVar56); return 2834
        case 2836: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 0.55, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2835
        case 2837: f.fVar32 = f32(f.fVar71); return 2836
        case 2838: f.auVar56 = f32(f.param_5); return 2837
        case 2839: f.fVar67 = f32(3.6); return 2838
        case 2840: if ((b(((f.bVar16) != 0) || ((b((f.bVar12) != (f.bVar13))) != 0))) != 0) { return 2839 } else { return 2838 }
        case 2841: f.fVar67 = f32(3.0); return 2840
        case 2842: f.bVar13 = b((0) != 0); return 2841
        case 2843: f.bVar16 = b((b((f.dVar45) == (DAT_0012f218))) != 0); return 2842
        case 2844: f.bVar12 = b((b((f.dVar45) < (DAT_0012f218))) != 0); return 2843
        case 2845: if ((b(((b(!((b(((f.dVar45)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012f218)).isNaN)) != 0))) != 0))) != 0) { return 2844 } else { return 2841 }
        case 2846: f.bVar13 = b((1) != 0); return 2845
        case 2847: f.bVar16 = b((0) != 0); return 2846
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep89(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2848: f.bVar12 = b((0) != 0); return 2847
        case 2849: if ((b((f.dVar49) < (DAT_0012f1f8))) != 0) { return 2848 } else { return 2841 }
        case 2850: f.bVar13 = b((0) != 0); return 2849
        case 2851: f.bVar16 = b((1) != 0); return 2850
        case 2852: f.bVar12 = b((0) != 0); return 2851
        case 2853: if ((b(((b(((b((f.fVar48) <= (54.0))) != 0) || ((b((1.2) <= (f.dVar28))) != 0))) != 0) || ((b(((b((0.85) <= (f.fVar32))) != 0) && ((b((((((f.dVar30) + (DAT_0012f018))) - (f.dVar75))) <= (f.dVar28))) != 0))) != 0))) != 0) { return 2826 } else { return 2852 }
        case 2854: return 281
        case 2855: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 2854
        case 2856: if ((b((f.fVar66) == (0.0))) != 0) { return 2855 } else { return 2777 }
        case 2857: f.fVar66 = f32(f32(f.dVar28)); return 2777
        case 2858: writeF32(f.param_1.plus(400), f32(f32(f.dVar28))); return 2857
        case 2859: f.dVar28 = ((((3.3) - (f.dVar75))) * (f.dVar30)); return 274
        case 2860: f.dVar30 = f.dVar28; return 2859
        case 2861: if ((b((f.dVar75) <= (f.dVar29))) != 0) { return 2860 } else { return 2859 }
        case 2862: f.dVar30 = 0.5; return 2861
        case 2863: writeI32(f.param_1.plus(0x18c), 1); return 273
        case 2864: if ((b(((b(((b((4.5) <= (f.fVar32))) != 0) || ((b((f.dVar75) <= (3.3))) != 0))) != 0) || ((b(((b((f.fVar66) != (0.0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.3))) != 0))) != 0))) != 0) { return 2856 } else { return 2863 }
        case 2865: f.dVar28 = DAT_0012ee70; return 2864
        case 2866: f.dVar29 = DAT_0012f050; return 2865
        case 2867: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 1.0, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2866
        case 2868: f.fVar32 = f32(f.fVar71); return 2867
        case 2869: f.fVar67 = f32(3.2); return 2868
        case 2870: f.fVar67 = f32(2.7); return 2868
        case 2871: if ((b(((b(((b(((b((f.fVar47) <= (2.0))) != 0) || ((b((f.fVar71) <= (3.0))) != 0))) != 0) || ((b((3.9) <= (f.dVar75))) != 0))) != 0) || ((b((39.0) <= (f.fVar48))) != 0))) != 0) { return 2869 } else { return 2870 }
        case 2872: return 263
        case 2873: f.fVar66 = f32(readF32(f.pjVar4)); return 2872
        case 2874: return 264
        case 2875: if ((b(((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) || ((b((f.fVar61) != (0.0))) != 0))) != 0) { return 2874 } else { return 2873 }
        case 2876: return 293
        case 2877: writeI32(f.param_1.plus(0x18c), 1); return 2876
        case 2878: f.dVar28 = ((DAT_0012f068) - (f.dVar75)); return 2877
        case 2879: if ((b((f.dVar75) <= (2.8))) != 0) { return 2878 } else { return 2877 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep90(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2880: f.dVar28 = ((((DAT_0012f068) - (f.dVar75))) * (DAT_0012ef38)); return 2879
        case 2881: if ((b(((b(((b((f.fVar62) < (3.5))) != 0) && ((b((2.5) < (f.fVar71))) != 0))) != 0) && ((b(((b(((b((f.fVar61) == (0.0))) != 0) && ((b(((b((DAT_0012ef70) < (f.fVar76))) != 0) && ((b((0.5) < (f.fVar32))) != 0))) != 0))) != 0) && ((b((DAT_0012f068) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0) { return 2880 } else { return 2875 }
        case 2882: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2881
        case 2883: f.fVar62 = f32(f.fVar71); return 2882
        case 2884: f.fVar67 = f32(2.5); return 2883
        case 2885: f.fVar67 = f32(3.2); return 2883
        case 2886: if ((b(((b(((b((f.fVar93) <= (f.fVar63))) != 0) || ((b((9.0) <= (f.fVar93))) != 0))) != 0) || ((b((f.fVar66) <= (DAT_0012ef70))) != 0))) != 0) { return 2884 } else { return 2885 }
        case 2887: if ((b(((b(((b((f.dVar75) < (DAT_0012f030))) != 0) && ((b((0.35) < (readF32(f.param_1.plus(0x1c4))))) != 0))) != 0) && ((b(((b((0.5) < (f.fVar32))) != 0) || ((b((8.0) < (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0))) != 0) { return 2886 } else { return 2871 }
        case 2888: return 260
        case 2889: f.fVar81 = f32(3.5); return 2888
        case 2890: f.fVar67 = f32(1.0); return 2889
        case 2891: if ((b(((b((f.fVar47) <= (2.0))) != 0) && ((b(((b((f.fVar63) <= (8.5))) != 0) || ((b((f.fVar93) <= (9.0))) != 0))) != 0))) != 0) { return 2890 } else { return 2887 }
        case 2892: if ((b((f.fVar72) <= (12.0))) != 0) { return 2891 } else { return 2887 }
        case 2893: return 260
        case 2894: f.fVar81 = f32(3.5); return 2893
        case 2895: f.fVar67 = f32(0.6); return 2894
        case 2896: return 352
        case 2897: f.fVar66 = f32(readF32(f.pjVar4)); return 2896
        case 2898: if ((b((readI32(f.param_1.plus(0x18c))) == (1))) != 0) { return 2897 } else { return 2896 }
        case 2899: return 274
        case 2900: f.dVar28 = ((2.5) - (f.dVar75)); return 2899
        case 2901: if ((b((f.dVar75) <= (2.8))) != 0) { return 2900 } else { return 2899 }
        case 2902: writeI32(f.param_1.plus(0x18c), 1); return 2901
        case 2903: f.dVar28 = ((((2.5) - (f.dVar75))) * (DAT_0012ef38)); return 2902
        case 2904: if ((b(((b(((b(((b((f.fVar67) < (3.5))) != 0) && ((b((2.3) < (f.dVar75))) != 0))) != 0) && ((b((DAT_0012ef70) < (f.fVar76))) != 0))) != 0) && ((b((2.5) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) { return 2903 } else { return 2898 }
        case 2905: if ((b((f.fVar66) == (0.0))) != 0) { return 2904 } else { return 2896 }
        case 2906: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.3, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2905
        case 2907: f.fVar67 = f32(f.fVar71); return 2906
        case 2908: return 273
        case 2909: writeI32(f.param_1.plus(0x18c), 1); return 2908
        case 2910: return 352
        case 2911: return 264
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep91(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2912: if ((b(((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) || ((b(((b((f.fVar61) != (0.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(readF32(f.pjVar4)); return f32(readF32(f.pjVar4)) })(); return b((f32((readF32(f.pjVar4)) + (f.param_4))) < (f.fVar62)) })()) != 0))) != 0))) != 0) { return 2911 } else { return 2910 }
        case 2913: if ((b(((b(((b(((b((f.fVar61) != (0.0))) != 0) || ((b((4.5) <= (f.fVar67))) != 0))) != 0) || ((b((f.dVar75) <= (3.3))) != 0))) != 0) || ((b(((b((f32((readF32(f.param_1.plus(0x26c))) + (readF32(f.param_1.plus(0x270))))) <= (DAT_0012f1e0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.3))) != 0))) != 0))) != 0) { return 2912 } else { return 2909 }
        case 2914: f.dVar28 = DAT_0012ee70; return 2913
        case 2915: f.dVar29 = DAT_0012f050; return 2914
        case 2916: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2915
        case 2917: f.fVar67 = f32(f.fVar71); return 2916
        case 2918: return 259
        case 2919: f.fVar81 = f32(3.5); return 2918
        case 2920: f.fVar67 = f32(1.0); return 2919
        case 2921: if ((b(((b((78.0) < (f.fVar31))) != 0) && ((b(((b((f.fVar63) < (8.0))) != 0) || ((b((f.fVar93) < (8.0))) != 0))) != 0))) != 0) { return 2920 } else { return 2917 }
        case 2922: if ((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0) { return 2921 } else { return 2907 }
        case 2923: return 281
        case 2924: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 2923
        case 2925: if ((b((f.fVar66) == (0.0))) != 0) { return 2924 } else { return 2896 }
        case 2926: return 293
        case 2927: f.dVar28 = ((2.5) - (f.dVar75)); return 2926
        case 2928: if ((b((f.dVar75) <= (2.8))) != 0) { return 2927 } else { return 2926 }
        case 2929: writeI32(f.param_1.plus(0x18c), 1); return 2928
        case 2930: f.dVar28 = ((((2.5) - (f.dVar75))) * (DAT_0012ef38)); return 2929
        case 2931: if ((b(((b(((b((f.fVar67) < (3.5))) != 0) && ((b((2.3) < (f.dVar75))) != 0))) != 0) && ((b(((b((DAT_0012ef70) < (f.fVar32))) != 0) && ((b((2.5) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0) { return 2930 } else { return 2925 }
        case 2932: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2931
        case 2933: f.fVar67 = f32(f.fVar71); return 2932
        case 2934: if ((b(((b(((b((f.fVar35) <= (2.0))) != 0) || ((b(((b((f.fVar72) <= (12.0))) != 0) || ((b((f.dVar39) <= (DAT_0012f0b0))) != 0))) != 0))) != 0) || ((b((DAT_0012f068) <= (f.dVar75))) != 0))) != 0) { return 2922 } else { return 2933 }
        case 2935: if ((b(((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0) || ((b((0.6) <= (f.dVar28))) != 0))) != 0) { return 2934 } else { return 2895 }
        case 2936: f.fVar81 = f32(4.7); return 2893
        case 2937: f.fVar67 = f32(0.5); return 2936
        case 2938: if ((b(((b(((b(((b((1.0) <= (f.fVar86))) != 0) || ((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) || ((b((f.fVar48) <= (64.0))) != 0))) != 0) { return 2935 } else { return 2937 }
        case 2939: if ((b(((b(((b((f.fVar86) <= (1.0))) != 0) || ((b((f.fVar67) <= (1.0))) != 0))) != 0) || ((b((48.0) <= (f.fVar48))) != 0))) != 0) { return 2938 } else { return 2892 }
        case 2940: if ((b(((b((60.0) < (f.fVar48))) != 0) || ((b((f.fVar31) < (66.0))) != 0))) != 0) { return 2853 } else { return 2939 }
        case 2941: f.dVar28 = f.fVar67; return 2940
        case 2942: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar62, f.fVar67, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2777
        case 2943: f.fVar62 = f32(4.7); return 275
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep92(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2944: f.fVar67 = f32(0.5); return 2943
        case 2945: if ((b(((b(((b((1.0) <= (f.fVar86))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) || ((b(((b(uLt(0x2a, ((readI32(f.param_1.plus(0x21c))) &- (0x41))))) != 0) || ((b(((b((7.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0) || ((b((60.0) <= (f.fVar31))) != 0))) != 0))) != 0))) != 0) { return 2941 } else { return 2944 }
        case 2946: if ((b((f.fVar72) < (12.0))) != 0) { return 2794 } else { return 2945 }
        case 2947: return 260
        case 2948: f.fVar81 = f32(4.7); return 2947
        case 2949: f.fVar67 = f32(0.55); return 2948
        case 2950: return 352
        case 2951: f.fVar66 = f32(f32(f.dVar29)); return 2950
        case 2952: writeF32(f.param_1.plus(400), f32(f32(f.dVar29))); return 2951
        case 2953: f.dVar29 = ((f.dVar29) * (f.dVar28)); return 268
        case 2954: f.dVar29 = ((3.3) - (f.dVar75)); return 267
        case 2955: f.dVar28 = ARR_0012f2d8[Int(b((f.dVar28) < (f.dVar75)))]; return 2954
        case 2956: writeI32(f.param_1.plus(0x18c), 1); return 2955
        case 2957: return 269
        case 2958: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 2957
        case 2959: if ((b(((b(((b((f.dVar75) <= (3.3))) != 0) || ((b((4.3) <= (f.dVar75))) != 0))) != 0) || ((b(((b((f.fVar61) != (0.0))) != 0) || ((b(((b((f.fVar76) <= (f.dVar29))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.3))) != 0))) != 0))) != 0))) != 0) { return 2958 } else { return 2956 }
        case 2960: f.dVar28 = DAT_0012f050; return 2959
        case 2961: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2960
        case 2962: f.dVar29 = DAT_0012ef70; return 2961
        case 2963: f.fVar67 = f32(3.2); return 2962
        case 2964: if ((b((f.fVar71) <= (5.0))) != 0) { return 2963 } else { return 2962 }
        case 2965: f.fVar67 = f32(3.5); return 2964
        case 2966: return 352
        case 2967: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.5, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2966
        case 2968: if ((b(((b(((b(((b((DAT_0012f0b0) < (f.dVar36))) != 0) && ((b((0.5) < (f.fVar32))) != 0))) != 0) && ((b((15.0) < (f.fVar72))) != 0))) != 0) && ((b((9.0) < (f.fVar63))) != 0))) != 0) { return 2967 } else { return 2965 }
        case 2969: return 275
        case 2970: f.fVar67 = f32(0.8); return 2969
        case 2971: if ((b(((b(((b(((b((4.5) < (f.fVar71))) != 0) && ((b(((b((f.fVar37) < (f.fVar71))) != 0) || ((b((f.fVar40) < (f.fVar71))) != 0))) != 0))) != 0) && ((b((0x6c0) < (f.param_14))) != 0))) != 0) && ((b(((b(((b((60.0) < (f.fVar48))) != 0) && ((b((f.fVar63) < (7.5))) != 0))) != 0) && ((b((f.fVar93) < (8.0))) != 0))) != 0))) != 0) { return 2970 } else { return 2968 }
        case 2972: if ((b(((b(((b(((b((DAT_0012ef70) <= (f.fVar84))) != 0) || ((b((9.0) <= (f32((f.fVar72) - (f.param_6))))) != 0))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) || ((b((f.fVar48) <= (72.0))) != 0))) != 0) { return 2971 } else { return 2949 }
        case 2973: return 352
        case 2974: return 260
        case 2975: f.fVar67 = f32(0.45); return 2974
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep93(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 2976: if ((b(((b(((b(((b((f.fVar73) < (2.0))) != 0) && ((b((f.fVar90) < (2.0))) != 0))) != 0) && ((b((f.fVar43) < (2.0))) != 0))) != 0) && ((b((54.0) < (f.fVar48))) != 0))) != 0) { return 2975 } else { return 2973 }
        case 2977: f.fVar66 = f32(0.0); return 2976
        case 2978: return 260
        case 2979: f.fVar81 = f32(3.0); return 2978
        case 2980: f.fVar67 = f32(1.0); return 2979
        case 2981: if ((b(((b((((f.fVar37) + (-(3.0)))) < (0.5))) != 0) && ((b((((f.param_6) + (-(3.0)))) < (0.5))) != 0))) != 0) { return 2980 } else { return 2973 }
        case 2982: return 265
        case 2983: f.fVar77 = f32(3.6); return 2982
        case 2984: f.fVar67 = f32(1.0); return 2983
        case 2985: if ((b(((b((f.fVar37) < (4.5))) != 0) && ((b((3.8) < (f.dVar89))) != 0))) != 0) { return 2984 } else { return 2981 }
        case 2986: if ((b((1.0) < (f.fVar84))) != 0) { return 2985 } else { return 2973 }
        case 2987: f.fVar66 = f32(0.0); return 2986
        case 2988: if ((b((3.9) < (f.dVar52))) != 0) { return 2977 } else { return 2987 }
        case 2989: return 266
        case 2990: f.fVar42 = f32(((((12.0) - (f.fVar42))) - (f.fVar68))); return 2989
        case 2991: return 286
        case 2992: f.dVar30 = ((6.5) - (f.dVar30)); return 2991
        case 2993: if ((b((13.5) <= (f.fVar72))) != 0) { return 2992 } else { return 2990 }
        case 2994: if ((b(((b(((b(((b((f.fVar84) < (1.0))) != 0) && ((b((f.fVar67) < (1.0))) != 0))) != 0) && ((b((12.0) < (f.fVar72))) != 0))) != 0) && ((b((f.fVar31) < (96.0))) != 0))) != 0) { return 2993 } else { return 2973 }
        case 2995: f.fVar66 = f32(0.0); return 2994
        case 2996: if ((b(((b((f.fVar42) < (6.5))) != 0) || ((b((7.0) <= (f.fVar42))) != 0))) != 0) { return 2988 } else { return 2995 }
        case 2997: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 2973
        case 2998: writeI32(f.param_1.plus(0x18c), 1); return 2997
        case 2999: f.fVar66 = f32(f32(((((3.3) - (f.dVar75))) * (0.6)))); return 2998
        case 3000: return 281
        case 3001: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 3000
        case 3002: if ((b(((b(((b((4.5) <= (f.fVar67))) != 0) || ((b((f.dVar75) <= (3.3))) != 0))) != 0) || ((b((f.fVar76) <= (DAT_0012ef70))) != 0))) != 0) { return 3001 } else { return 2999 }
        case 3003: if ((b((f.fVar66) == (0.0))) != 0) { return 3002 } else { return 2973 }
        case 3004: f.param_5 = f32(f.auVar58); return 3003
        case 3005: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.2, 1.35, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3004
        case 3006: f.fVar67 = f32(f.fVar71); return 3005
        case 3007: f.auVar58 = f32(f.param_5); return 3006
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep94(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3008: f.fVar66 = f32(((f.fVar42) * (0.5))); return 2973
        case 3009: f.fVar42 = f32(((6.0) - (f.fVar42))); return 266
        case 3010: if ((b(((b((12.0) < (f.fVar72))) != 0) && ((b((f.fVar31) < (96.0))) != 0))) != 0) { return 3009 } else { return 2973 }
        case 3011: f.fVar66 = f32(0.0); return 3010
        case 3012: if ((b(((b(((b((1.0) <= (f.fVar84))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) || ((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0) { return 3007 } else { return 3011 }
        case 3013: if ((b(((b((f.fVar42) < (6.0))) != 0) || ((b((6.5) <= (f.fVar42))) != 0))) != 0) { return 2996 } else { return 3012 }
        case 3014: if ((b(((b((6.0) <= (f.fVar42))) != 0) || ((b((f.dVar30) < (DAT_0012f150))) != 0))) != 0) { return 3013 } else { return 2972 }
        case 3015: f.fVar67 = f32(0.5); return 2948
        case 3016: return 259
        case 3017: f.fVar67 = f32(1.2); return 3016
        case 3018: f.fVar81 = f32(2.8); return 3017
        case 3019: return 352
        case 3020: return 264
        case 3021: if ((b(((b(((b((f.iVar24) != (1))) != 0) || ((b((f.fVar61) != (0.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(readF32(f.pjVar4)); return f32(readF32(f.pjVar4)) })(); return b((f32((readF32(f.pjVar4)) + (f.param_4))) <= (DAT_0012f030)) })()) != 0))) != 0) { return 3020 } else { return 3019 }
        case 3022: f.fVar26 = f32(f.fVar32); return 269
        case 3023: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 3022
        case 3024: f.fVar66 = f32(f32(((f.dVar28) * (f.dVar30)))); return 3019
        case 3025: writeF32(f.pjVar4, f32(f32(((f.dVar28) * (f.dVar30))))); return 3024
        case 3026: f.dVar30 = DAT_0012ef38; return 3025
        case 3027: if ((b((DAT_0012f050) < (f.dVar29))) != 0) { return 3026 } else { return 3025 }
        case 3028: f.dVar30 = DAT_0012ee70; return 3027
        case 3029: f.dVar29 = f.dVar89; return 3028
        case 3030: f.dVar28 = ((3.5) - (f.dVar89)); return 3029
        case 3031: f.dVar29 = f.dVar75; return 3028
        case 3032: f.dVar28 = ((DAT_0012f030) - (f.dVar75)); return 3031
        case 3033: if ((b(((b((4.5) <= (f.fVar67))) != 0) || ((b((f.dVar75) <= (DAT_0012f030))) != 0))) != 0) { return 3030 } else { return 3032 }
        case 3034: writeI32(f.param_1.plus(0x18c), 1); return 3033
        case 3035: if ((b(((b((f.fVar61) != (0.0))) != 0) || ((b(((b(((b(((b((DAT_0012f048) <= (f.dVar75))) != 0) || ((b((f.dVar75) <= (DAT_0012f030))) != 0))) != 0) && ((b(((b((4.3) <= (f.dVar89))) != 0) || ((b((f.dVar89) <= (DAT_0012f030))) != 0))) != 0))) != 0) || ((b(((b(((b((66.0) <= (f.fVar48))) != 0) || ((b((-(0.35)) <= (readF32(f.param_1.plus(0x270))))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.3))) != 0))) != 0))) != 0))) != 0) { return 3023 } else { return 3034 }
        case 3036: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.2, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3035
        case 3037: f.fVar32 = f32(f.fVar26); return 3036
        case 3038: f.fVar67 = f32(f.fVar71); return 3037
        case 3039: if ((b(((b((f.fVar47) <= (2.0))) != 0) || ((b((f.fVar93) <= (8.5))) != 0))) != 0) { return 3038 } else { return 3018 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep95(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3040: return 275
        case 3041: f.fVar67 = f32(1.2); return 3040
        case 3042: if ((b(((b(((b(((b((f.fVar71) < (5.0))) != 0) && ((b((f.fVar43) < (1.5))) != 0))) != 0) && ((b((f.fVar90) < (1.5))) != 0))) != 0) && ((b(((b((f.fVar73) < (1.5))) != 0) && ((b((f.fVar32) < (DAT_0012f200))) != 0))) != 0))) != 0) { return 3041 } else { return 3039 }
        case 3043: f.fVar81 = f32(3.5); return 3017
        case 3044: if ((b(((b(((b(((b((DAT_0012f060) < (f.dVar75))) != 0) && ((b((DAT_0012ee90) < (f.dVar38))) != 0))) != 0) && ((b((DAT_0012f040) < (f.fVar32))) != 0))) != 0) && ((b((7.0) < (f.fVar63))) != 0))) != 0) { return 3043 } else { return 3017 }
        case 3045: if ((b(((b(((b(((b((1.0) <= (f.fVar43))) != 0) || ((b((1.0) <= (f.fVar90))) != 0))) != 0) || ((b(((b((f.fVar61) <= (3.0))) != 0) || ((b(((b((f.fVar40) <= (3.0))) != 0) || ((b((f.fVar37) <= (3.0))) != 0))) != 0))) != 0))) != 0) || ((b((1.0) <= (f.fVar73))) != 0))) != 0) { return 3042 } else { return 3044 }
        case 3046: if ((b(((b(((b(((b((1.0) <= (f.fVar67))) != 0) || ((b((6.0) <= (f32((f.fVar72) - (f.fVar42))))) != 0))) != 0) || ((b((1.0) <= (f.fVar84))) != 0))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0) { return 3045 } else { return 3015 }
        case 3047: if ((b(((b((f.fVar42) <= (4.5))) != 0) || ((b((DAT_0012f150) <= (f.dVar30))) != 0))) != 0) { return 3014 } else { return 3046 }
        case 3048: f.fVar62 = f32(f.fVar71); return 3047
        case 3049: if ((b(((b((f.fVar42) < (3.0))) != 0) || ((b((3.8) < (f.dVar30))) != 0))) != 0) { return 3048 } else { return 2946 }
        case 3050: return 286
        case 3051: f.dVar30 = ((3.8) - (f.dVar30)); return 3050
        case 3052: if ((b((((f.dVar30) + (-(3.8)))) < (0.5))) != 0) { return 3051 } else { return 2777 }
        case 3053: f.fVar66 = f32(0.0); return 3052
        case 3054: return 264
        case 3055: if ((b(((b(((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) || ((b((f.fVar61) != (0.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(readF32(f.pjVar4)); return f32(readF32(f.pjVar4)) })(); return b((f32((readF32(f.pjVar4)) + (f.param_4))) <= (f.fVar62)) })()) != 0))) != 0) { return 3054 } else { return 2777 }
        case 3056: return 268
        case 3057: f.dVar29 = ((f.dVar29) * (f.dVar28)); return 3056
        case 3058: writeI32(f.param_1.plus(0x18c), 1); return 3057
        case 3059: f.dVar29 = ((DAT_0012f030) - (f.dVar75)); return 3058
        case 3060: f.dVar28 = ARR_0012f2d8[Int(b((DAT_0012f050) < (f.dVar75)))]; return 3059
        case 3061: if ((b(((b(((b((f.fVar61) == (0.0))) != 0) && ((b((f.fVar32) < (4.5))) != 0))) != 0) && ((b(((b((DAT_0012f030) < (f.dVar75))) != 0) && ((b(((b(((b((11.0) < (f.param_12))) != 0) && ((b((1.0) < (f.fVar47))) != 0))) != 0) && ((b((DAT_0012f030) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0))) != 0) { return 3060 } else { return 3055 }
        case 3062: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3061
        case 3063: f.fVar32 = f32(f.fVar71); return 3062
        case 3064: f.fVar67 = f32(3.2); return 3063
        case 3065: if ((b((f.fVar48) <= (48.0))) != 0) { return 3064 } else { return 3063 }
        case 3066: f.fVar67 = f32(3.5); return 3065
        case 3067: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.8, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 2777
        case 3068: if ((b(((b(((b(((b((f.fVar63) <= (8.5))) != 0) && ((b((f.fVar93) <= (8.5))) != 0))) != 0) || ((b((f.dVar38) <= (DAT_0012ee90))) != 0))) != 0) || ((b(((b((DAT_0012f048) <= (f.dVar75))) != 0) || ((b((f.dVar75) <= (DAT_0012f068))) != 0))) != 0))) != 0) { return 3066 } else { return 3067 }
        case 3069: return 259
        case 3070: f.fVar67 = f32(1.0); return 3069
        case 3071: f.fVar81 = f32(3.5); return 3070
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep96(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3072: f.fVar81 = f32(3.2); return 3070
        case 3073: if ((b(((b(((b((f.dVar38) <= (1.2))) != 0) || ((b(((b((42.0) <= (f.fVar48))) != 0) && ((b((0.3) <= (f.fVar85))) != 0))) != 0))) != 0) || ((b(((b((f.fVar63) <= (7.0))) != 0) && ((b((f.fVar93) <= (7.0))) != 0))) != 0))) != 0) { return 3071 } else { return 3072 }
        case 3074: f.fVar81 = f32(3.0); return 3070
        case 3075: return 259
        case 3076: f.fVar81 = f32(2.8); return 3075
        case 3077: f.fVar67 = f32(1.2); return 3076
        case 3078: if ((b(((b((2.0) < (f.fVar47))) != 0) && ((b(((b((f.dVar75) < (DAT_0012f030))) != 0) || ((b(((b(((b((9.0) < (f.fVar63))) != 0) && ((b((f.fVar71) < (3.5))) != 0))) != 0) && ((b((9.0) < (f.fVar93))) != 0))) != 0))) != 0))) != 0) { return 3077 } else { return 3074 }
        case 3079: if ((b(((b((f.dVar39) <= (8.2))) != 0) || ((b(((b((f.dVar36) <= (8.2))) != 0) || ((b((72.0) <= (f.fVar31))) != 0))) != 0))) != 0) { return 3073 } else { return 3078 }
        case 3080: if ((b(((b((54.0) < (f.fVar48))) != 0) || ((b(((b((f.fVar63) < (7.5))) != 0) || ((b((f.fVar93) < (7.5))) != 0))) != 0))) != 0) { return 3079 } else { return 3068 }
        case 3081: return 303
        case 3082: f.bVar12 = b((0) != 0); return 3081
        case 3083: f.bVar13 = b((b((f.fVar42) == (f.fVar62))) != 0); return 3082
        case 3084: f.bVar16 = b((b((f.fVar42) < (f.fVar62))) != 0); return 3083
        case 3085: if ((b(((b(!((b(((f.fVar42)).isNaN)) != 0))) != 0) && ((b(!((b(((f.fVar62)).isNaN)) != 0))) != 0))) != 0) { return 3084 } else { return 3081 }
        case 3086: f.bVar12 = b((1) != 0); return 3085
        case 3087: f.bVar13 = b((0) != 0); return 3086
        case 3088: f.bVar16 = b((0) != 0); return 3087
        case 3089: f.fVar42 = f32(f32((f.fVar66) + (f.param_4))); return 278
        case 3090: f.fVar66 = f32(readF32(f.pjVar4)); return 3089
        case 3091: if ((b((f.iVar24) == (1))) != 0) { return 3090 } else { return 2777 }
        case 3092: f.fVar66 = f32(f.fVar61); return 3091
        case 3093: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 277
        case 3094: writeI32(f.param_1.plus(0x18c), 1); return 2777
        case 3095: writeF32(f.param_1.plus(400), f32(f.fVar66)); return 3094
        case 3096: f.fVar66 = f32(f32(((f.dVar28) * (f32((f.fVar62) - (f.fVar67)))))); return 3095
        case 3097: f.dVar28 = DAT_0012ee70; return 3096
        case 3098: if ((b((f.dVar75) <= (3.3))) != 0) { return 3097 } else { return 3096 }
        case 3099: f.dVar28 = 0.5; return 3098
        case 3100: if ((b(((b(((b((f.fVar67) <= (f.fVar62))) != 0) || ((b((f.fVar61) != (0.0))) != 0))) != 0) || ((b(((b((3.9) <= (f.dVar75))) != 0) || ((b(((b((f.fVar76) <= (DAT_0012ef70))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (f.fVar62))) != 0))) != 0))) != 0))) != 0) { return 276 } else { return 3099 }
        case 3101: f.param_5 = f32(f.auVar55); return 3100
        case 3102: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3101
        case 3103: f.fVar67 = f32(f.fVar71); return 3102
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep97(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3104: f.auVar55 = f32(f.param_5); return 3103
        case 3105: if ((b(((b((f.fVar93) <= (8.5))) != 0) || ((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0))) != 0) { return 3080 } else { return 3104 }
        case 3106: f.fVar66 = f32(f32(f.dVar28)); return 2777
        case 3107: writeF32(f.param_1.plus(400), f32(f32(f.dVar28))); return 3106
        case 3108: f.dVar28 = ((((3.3) - (f.dVar75))) * (f.dVar28)); return 279
        case 3109: writeI32(f.param_1.plus(0x18c), 1); return 3108
        case 3110: f.dVar28 = DAT_0012ee70; return 3109
        case 3111: if ((b((f.dVar75) <= (DAT_0012f050))) != 0) { return 3110 } else { return 3109 }
        case 3112: f.dVar28 = 0.5; return 3111
        case 3113: return 281
        case 3114: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 3113
        case 3115: if ((b(((b(((b(((b((f.dVar75) <= (3.3))) != 0) || ((b((4.3) <= (f.dVar75))) != 0))) != 0) || ((b((DAT_0012f048) <= (f.dVar30))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.3))) != 0))) != 0) { return 3114 } else { return 3112 }
        case 3116: if ((b((f.fVar66) == (0.0))) != 0) { return 3115 } else { return 2777 }
        case 3117: f.param_5 = f32(f.auVar53); return 3116
        case 3118: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.5, 1.0, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3117
        case 3119: return 336
        case 3120: f.fVar77 = f32(4.3); return 3119
        case 3121: f.fVar67 = f32(0.55); return 3120
        case 3122: if ((b(((b(((b((f.fVar72) < (13.0))) != 0) && ((b((f.fVar31) < (54.0))) != 0))) != 0) && ((b(((b((f.fVar72) < (10.0))) != 0) || ((b((f.fVar63) < (7.5))) != 0))) != 0))) != 0) { return 3121 } else { return 3118 }
        case 3123: f.auVar53 = f32(f.param_5); return 3122
        case 3124: return 260
        case 3125: f.fVar81 = f32(4.7); return 3124
        case 3126: f.fVar67 = f32(0.5); return 3125
        case 3127: if ((b(((b((72.0) < (f.fVar48))) != 0) && ((b(((b((f.fVar72) < (10.0))) != 0) || ((b((f.fVar63) < (7.5))) != 0))) != 0))) != 0) { return 3126 } else { return 3123 }
        case 3128: if ((b(((b((f32((f.fVar72) - (f.fVar42))) < (8.0))) != 0) && ((b((f.fVar31) < (72.0))) != 0))) != 0) { return 3127 } else { return 3123 }
        case 3129: if ((b(((b(((b((1.0) <= (f.fVar86))) != 0) || ((b((1.0) <= (f.fVar67))) != 0))) != 0) || ((b((readI32(f.param_1.plus(0x21c))) < (0x3d))) != 0))) != 0) { return 3105 } else { return 3128 }
        case 3130: if ((b((f.fVar72) <= (12.0))) != 0) { return 3053 } else { return 3129 }
        case 3131: if ((b(((b((4.5) <= (f.fVar42))) != 0) || ((b((f.dVar30) <= (3.8))) != 0))) != 0) { return 3049 } else { return 3130 }
        case 3132: return 281
        case 3133: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 3132
        case 3134: return 280
        case 3135: f.dVar28 = 3.3; return 3134
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep98(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3136: if ((b(((b(((b((3.3) < (f.dVar75))) != 0) && ((b((f.dVar75) < (4.6))) != 0))) != 0) && ((b((DAT_0012f030) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) { return 3135 } else { return 3133 }
        case 3137: if ((b((f.fVar66) == (0.0))) != 0) { return 3136 } else { return 2777 }
        case 3138: f.param_5 = f32(f.auVar54); return 3137
        case 3139: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3138
        case 3140: f.fVar66 = f32(readF32(f.pjVar4)); return 2777
        case 3141: if ((b((f.iVar24) == (1))) != 0) { return 3140 } else { return 2777 }
        case 3142: f.iVar24 = readI32(f.param_1.plus(0x18c)); return 281
        case 3143: return 279
        case 3144: writeI32(f.param_1.plus(0x18c), 1); return 3143
        case 3145: f.dVar28 = ((((f.dVar28) - (f.dVar75))) * (0.6)); return 3144
        case 3146: f.dVar28 = 2.3; return 280
        case 3147: if ((b(((b(((b((2.3) < (f.dVar75))) != 0) && ((b((f.dVar75) < (DAT_0012f050))) != 0))) != 0) && ((b((2.3) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) { return 3146 } else { return 3142 }
        case 3148: if ((b((f.fVar66) == (0.0))) != 0) { return 3147 } else { return 2777 }
        case 3149: f.param_5 = f32(f.auVar54); return 3148
        case 3150: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.5, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3149
        case 3151: if ((b(((b(((b((readF32(f.param_1.plus(0x1c4))) <= (0.5))) != 0) || ((b(((b((f32((f.fVar72) - (f.fVar42))) <= (8.0))) != 0) && ((b((f.fVar32) <= (DAT_0012ef70))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (2.3))) != 0))) != 0) { return 3139 } else { return 3150 }
        case 3152: f.auVar54 = f32(f.param_5); return 3151
        case 3153: if ((b((10.0) < (f.fVar72))) != 0) { return 3152 } else { return 2777 }
        case 3154: f.fVar66 = f32(0.0); return 3153
        case 3155: return 260
        case 3156: f.fVar81 = f32(4.7); return 3155
        case 3157: f.fVar67 = f32(0.5); return 3156
        case 3158: if ((b(((b(((b(((b((f.fVar86) < (1.0))) != 0) && ((b((f.fVar67) < (1.0))) != 0))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (6.0))) != 0))) != 0) && ((b((0x3c) < (readI32(f.param_1.plus(0x21c))))) != 0))) != 0) { return 3157 } else { return 3154 }
        case 3159: return 278
        case 3160: f.fVar42 = f32(f32((f.fVar42) + (f.fVar66))); return 3159
        case 3161: f.fVar66 = f32(readF32(f.pjVar4)); return 3160
        case 3162: if ((b((readI32(f.param_1.plus(0x18c))) == (1))) != 0) { return 3161 } else { return 2777 }
        case 3163: f.fVar66 = f32(f.fVar61); return 3162
        case 3164: return 285
        case 3165: f.dVar28 = ((((3.3) - (f.dVar75))) * (f.dVar28)); return 3164
        case 3166: writeI32(f.param_1.plus(0x18c), 1); return 3165
        case 3167: f.dVar28 = DAT_0012ee70; return 3166
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep99(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3168: if ((b((f.dVar75) <= (DAT_0012f050))) != 0) { return 3167 } else { return 3166 }
        case 3169: f.dVar28 = 0.5; return 3168
        case 3170: if ((b(((b((f.fVar61) == (0.0))) != 0) && ((b(((b(((b((3.5) < (f.fVar71))) != 0) && ((b((f.dVar75) < (4.6))) != 0))) != 0) && ((b((3.3) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0) { return 3169 } else { return 3163 }
        case 3171: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.2, 1.1, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3170
        case 3172: return 284
        case 3173: f.dVar51 = f.dVar29; return 3172
        case 3174: if ((b((f.dVar75) <= (f.dVar30))) != 0) { return 3173 } else { return 3172 }
        case 3175: f.dVar51 = 0.6; return 3174
        case 3176: f.dVar28 = ((2.3) - (f.dVar75)); return 3175
        case 3177: writeI32(f.param_1.plus(0x18c), 1); return 3176
        case 3178: if ((b(((b(((b((f.fVar71) < (4.0))) != 0) && ((b((f.fVar61) == (0.0))) != 0))) != 0) && ((b(((b((f.fVar32) < (f.fVar71))) != 0) && ((b((2.3) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0) { return 3177 } else { return 3163 }
        case 3179: f.dVar29 = DAT_0012ee70; return 3178
        case 3180: f.dVar30 = DAT_0012f068; return 3179
        case 3181: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.3, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3180
        case 3182: return 283
        case 3183: if ((b(((b((f.fVar63) <= (8.0))) != 0) || ((b(((b((42.0) <= (f.fVar48))) != 0) && ((b(((b((54.0) <= (f.fVar48))) != 0) || ((b((f.fVar63) <= (9.0))) != 0))) != 0))) != 0))) != 0) { return 3182 } else { return 3181 }
        case 3184: if ((b((readF32(f.param_1.plus(0x1c4))) <= (DAT_0012ef38))) != 0) { return 283 } else { return 3183 }
        case 3185: return 282
        case 3186: f.fVar67 = f32(4.2); return 3185
        case 3187: f.fVar32 = f32(0.55); return 3186
        case 3188: if ((b(((b(((b((f.fVar86) < (1.0))) != 0) && ((b((f32((f.fVar72) - (f.fVar42))) < (7.0))) != 0))) != 0) && ((b(((b((f.fVar67) < (1.0))) != 0) && ((b((72.0) < (f.fVar48))) != 0))) != 0))) != 0) { return 3187 } else { return 3184 }
        case 3189: return 352
        case 3190: f.fVar66 = f32(((((((6.0) - (f.fVar42))) - (f.fVar68))) * (0.5))); return 3189
        case 3191: if ((b((f.param_14) < (0x360))) != 0) { return 3190 } else { return 3188 }
        case 3192: return 264
        case 3193: if ((b(((b(((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) || ((b((f.fVar61) != (0.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(readF32(f.pjVar4)); return f32(readF32(f.pjVar4)) })(); return b((f32((f.fVar42) + (readF32(f.pjVar4)))) <= (f.fVar32)) })()) != 0))) != 0) { return 3192 } else { return 2777 }
        case 3194: return 284
        case 3195: writeI32(f.param_1.plus(0x18c), 1); return 3194
        case 3196: f.dVar28 = ((2.5) - (f.dVar75)); return 3195
        case 3197: f.dVar51 = ARR_0012f2d8[Int(b((2.8) < (f.dVar75)))]; return 3196
        case 3198: if ((b(((b(((b((f.fVar61) == (0.0))) != 0) && ((b((f.fVar32) < (f.fVar71))) != 0))) != 0) && ((b(((b((f.dVar75) < (DAT_0012f050))) != 0) && ((b((f.fVar32) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0) { return 3197 } else { return 3193 }
        case 3199: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 2.5, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3198
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep100(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3200: return 264
        case 3201: if ((b(((b((readI32(f.param_1.plus(0x18c))) != (1))) != 0) || ((b(((b((f.fVar61) != (0.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar66 = f32(readF32(f.pjVar4)); return f32(readF32(f.pjVar4)) })(); return b((f32((f.fVar42) + (readF32(f.pjVar4)))) <= (f.fVar62)) })()) != 0))) != 0))) != 0) { return 3200 } else { return 2777 }
        case 3202: f.fVar66 = f32(f32(f.dVar28)); return 2777
        case 3203: writeF32(f.param_1.plus(400), f32(f32(f.dVar28))); return 3202
        case 3204: f.dVar28 = ((f.dVar28) * (f.dVar51)); return 285
        case 3205: f.dVar51 = ARR_0012f2d8[Int(b((f.dVar29) < (f.dVar75)))]; return 284
        case 3206: f.dVar28 = ((3.3) - (f.dVar75)); return 3205
        case 3207: writeI32(f.param_1.plus(0x18c), 1); return 3206
        case 3208: if ((b(((b(((b((f.fVar61) != (0.0))) != 0) || ((b((4.6) <= (f.dVar75))) != 0))) != 0) || ((b(((b((f.dVar75) <= (DAT_0012f030))) != 0) || ((b(((b((f.fVar76) <= (DAT_0012ef70))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.3))) != 0))) != 0))) != 0))) != 0) { return 3201 } else { return 3207 }
        case 3209: f.dVar29 = DAT_0012f050; return 3208
        case 3210: f.fVar61 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.0, 1.2, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3209
        case 3211: if ((b((0.5) < (readF32(f.param_1.plus(0x1c4))))) != 0) { return 3199 } else { return 3210 }
        case 3212: if ((b(((b(((b(((b((f.fVar93) <= (9.0))) != 0) || ((b((f32((f.fVar72) - (f.fVar42))) <= (6.0))) != 0))) != 0) || ((b((60.0) <= (f.fVar48))) != 0))) != 0) || ((b((f.fVar63) <= (9.0))) != 0))) != 0) { return 3191 } else { return 3211 }
        case 3213: return 352
        case 3214: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, f.fVar32, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3213
        case 3215: f.fVar67 = f32(2.8); return 282
        case 3216: f.fVar32 = f32(1.3); return 3215
        case 3217: if ((b(((b(((b((2.5) < (f.fVar35))) != 0) && ((b((DAT_0012f0b0) < (f.dVar39))) != 0))) != 0) && ((b((0.6) < (readF32(f.param_1.plus(0x1c4))))) != 0))) != 0) { return 3216 } else { return 3212 }
        case 3218: f.fVar32 = f32(2.5); return 3217
        case 3219: return 336
        case 3220: f.fVar67 = f32(1.3); return 3219
        case 3221: f.fVar77 = f32(3.0); return 3220
        case 3222: f.fVar77 = f32(3.3); return 3220
        case 3223: if ((b(((b((f.fVar48) <= (48.0))) != 0) || ((b((f.fVar66) <= (1.0))) != 0))) != 0) { return 3221 } else { return 3222 }
        case 3224: f.auVar53 = f32(f.param_5); return 3223
        case 3225: if ((b(((b((DAT_0012f218) < (f.dVar45))) != 0) && ((b((f.dVar49) < (DAT_0012f2b8))) != 0))) != 0) { return 3224 } else { return 3218 }
        case 3226: return 234
        case 3227: f.dVar30 = ((3.5) - (f.param_6)); return 3226
        case 3228: f.dVar28 = 0.6; return 3227
        case 3229: if ((b((((f.param_6) + (-(3.5)))) < (0.5))) != 0) { return 3228 } else { return 2777 }
        case 3230: f.fVar66 = f32(0.0); return 3229
        case 3231: f.fVar66 = f32(f32(((DAT_0012f060) - (f.param_6)))); return 2777
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep101(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3232: if ((b((((f.param_6) + (DAT_0012f288))) < (0.5))) != 0) { return 3231 } else { return 2777 }
        case 3233: f.fVar66 = f32(0.0); return 3232
        case 3234: f.fVar66 = f32(((f32((f.fVar61) - (f.fVar68))) * (0.5))); return 2777
        case 3235: if ((b((3.0) <= (f.param_6))) != 0) { return 3234 } else { return 2777 }
        case 3236: f.fVar66 = f32(0.0); return 3235
        case 3237: return 266
        case 3238: f.fVar42 = f32(((3.0) - (f.fVar42))); return 3237
        case 3239: if ((b((((f.fVar42) + (-(3.0)))) < (0.5))) != 0) { return 3238 } else { return 2777 }
        case 3240: f.fVar66 = f32(0.0); return 3239
        case 3241: return 222
        case 3242: if ((b((((f.param_6) + (-(3.0)))) < (0.5))) != 0) { return 3241 } else { return 3240 }
        case 3243: if ((b((f32((f.fVar61) - (f.fVar68))) <= (0.0))) != 0) { return 3236 } else { return 3242 }
        case 3244: f.fVar61 = f32(((6.0) - (f.fVar42))); return 3243
        case 3245: if ((b((f.fVar84) <= (1.0))) != 0) { return 3233 } else { return 3244 }
        case 3246: return 230
        case 3247: f.dVar30 = ((((4.5) - (f.dVar52))) * (0.5)); return 3246
        case 3248: f.dVar30 = ((((DAT_0012f030) - (f.dVar30))) * (0.5)); return 3246
        case 3249: return 266
        case 3250: f.fVar42 = f32(((((6.0) - (f.param_6))) - (f.fVar42))); return 3249
        case 3251: if ((b((((f.param_6) + (DAT_0012f0a0))) < (0.5))) != 0) { return 3250 } else { return 3248 }
        case 3252: if ((b((f.fVar84) < (1.0))) != 0) { return 3247 } else { return 3251 }
        case 3253: if ((b((0.5) <= (abs(f32((f.fVar68) - (f.fVar42)))))) != 0) { return 3252 } else { return 3245 }
        case 3254: if ((b((2.5) <= (f.fVar42))) != 0) { return 3230 } else { return 3253 }
        case 3255: if ((b((12.0) < (f.fVar72))) != 0) { return 3225 } else { return 3254 }
        case 3256: if ((b(uLt(((f.param_14) &- (0x241)), 0x11f))) != 0) { return 3158 } else { return 3255 }
        case 3257: if ((b((3.0) <= (f.fVar42))) != 0) { return 3131 } else { return 3256 }
        case 3258: f.fVar86 = f32(abs(f32((f.fVar68) - (f.fVar33)))); return 3257
        case 3259: f.fVar62 = f32(3.0); return 3258
        case 3260: if ((b((12.0) <= (f.fVar72))) != 0) { return 3259 } else { return 2776 }
        case 3261: if ((b((84.0) <= (f.fVar31))) != 0) { return 2056 } else { return 3260 }
        case 3262: f.fVar81 = f32(f.fVar71); return 3261
        case 3263: f.dVar82 = f.fVar61; return 3262
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep102(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3264: if ((b((f.fVar31) <= (0.0))) != 0) { return 1787 } else { return 3263 }
        case 3265: f.dVar78 = f.fVar25; return 3264
        case 3266: f.dVar87 = DAT_0012ef70; return 3265
        case 3267: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar77, f.fVar67, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 352
        case 3268: f.fVar77 = f32(3.2); return 351
        case 3269: f.fVar67 = f32(1.2); return 3268
        case 3270: f.fVar67 = f32(1.0); return 351
        case 3271: f.fVar67 = f32(1.2); return 351
        case 3272: return 336
        case 3273: f.fVar67 = f32(1.0); return 3272
        case 3274: f.fVar77 = f32(f32(((f.dVar75) + (0.3)))); return 3273
        case 3275: f.fVar77 = f32(3.5); return 3272
        case 3276: f.fVar67 = f32(1.2); return 3275
        case 3277: if ((b((3.0) <= (f.fVar71))) != 0) { return 3274 } else { return 3276 }
        case 3278: f.auVar53 = f32(f.param_5); return 3277
        case 3279: if ((b(((b(((b((f.dVar45) <= (DAT_0012f230))) != 0) || ((b((-(0.3)) <= (f.dVar49))) != 0))) != 0) || ((b((DAT_0012f228) <= (f.fVar69))) != 0))) != 0) { return 3278 } else { return 3271 }
        case 3280: if ((b(((b((f.fVar88) < (1.5))) != 0) || ((b(((b((f.dVar45) < (0.3))) != 0) && ((b((f.fVar69) < (DAT_0012f178))) != 0))) != 0))) != 0) { return 3270 } else { return 3279 }
        case 3281: if ((b((f.fVar77) < (3.0))) != 0) { return 3269 } else { return 3280 }
        case 3282: return 249
        case 3283: if ((b(((b(((b((0.35) <= (f.dVar45))) != 0) || ((b((f.fVar91) <= (7.5))) != 0))) != 0) || ((b((DAT_0012f2a8) <= (f.fVar91))) != 0))) != 0) { return 3282 } else { return 3281 }
        case 3284: return 336
        case 3285: f.auVar53 = f32(f.param_5); return 3284
        case 3286: f.fVar67 = f32(1.0); return 349
        case 3287: f.fVar77 = f32(3.5); return 3286
        case 3288: if ((b(((b(((b((DAT_0012f030) <= (f.dVar75))) != 0) || ((b((DAT_0012f048) <= (f.dVar29))) != 0))) != 0) || ((b(((b((f.dVar38) <= (0.7))) != 0) || ((b(((b(((b((10.0) <= (f.fVar72))) != 0) || ((b((f.fVar93) <= (7.0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar77 = f32(f.fVar71); return f32(f.fVar71) })(); return b((60.0) <= (f.fVar31)) })()) != 0))) != 0))) != 0))) != 0) { return 3287 } else { return 3286 }
        case 3289: return 342
        case 3290: f.fVar32 = f32(0.85); return 3289
        case 3291: if ((b(((b(((b((3.5) < (f.fVar71))) != 0) && ((b((f.fVar43) < (0.5))) != 0))) != 0) && ((b(((b((f.fVar90) < (0.5))) != 0) && ((b((f.fVar73) < (0.5))) != 0))) != 0))) != 0) { return 3290 } else { return 3288 }
        case 3292: f.fVar67 = f32(0.85); return 349
        case 3293: return 347
        case 3294: f.fVar67 = f32(0.85); return 3293
        case 3295: if ((b((4.1) <= (f.dVar87))) != 0) { return 3294 } else { return 3292 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep103(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3296: return 344
        case 3297: f.fVar67 = f32(0.85); return 3296
        case 3298: if ((b(((b(((b(((b((f.fVar73) < (0.5))) != 0) && ((b((f.fVar90) < (0.5))) != 0))) != 0) && ((b((f.fVar43) < (0.5))) != 0))) != 0) && ((b((f.fVar77) < (f.fVar71))) != 0))) != 0) { return 3297 } else { return 3295 }
        case 3299: f.fVar67 = f32(1.0); return 349
        case 3300: return 348
        case 3301: if ((b(((b(((b((f.fVar73) < (0.5))) != 0) && ((b((f.fVar90) < (0.5))) != 0))) != 0) && ((b(((b((f.fVar43) < (0.5))) != 0) && ((b(((b((1.5) < (f.fVar47))) != 0) || ((b((f.fVar77) < (f.fVar71))) != 0))) != 0))) != 0))) != 0) { return 3300 } else { return 3299 }
        case 3302: if ((b(((b(((b((DAT_0012ee78) <= (f.fVar43))) != 0) || ((b((DAT_0012ee78) <= (f.fVar73))) != 0))) != 0) || ((b((DAT_0012ee78) <= (f.fVar90))) != 0))) != 0) { return 3298 } else { return 3301 }
        case 3303: f.fVar77 = f32(3.5); return 349
        case 3304: f.fVar67 = f32(1.0); return 347
        case 3305: f.fVar77 = f32(f.fVar71); return 349
        case 3306: f.fVar67 = f32(0.85); return 3305
        case 3307: if ((b(((b(((b((f.fVar71) <= (3.5))) != 0) || ((b((0.5) <= (f.fVar43))) != 0))) != 0) || ((b(((b((0.5) <= (f.fVar90))) != 0) || ((b((0.5) <= (f.fVar73))) != 0))) != 0))) != 0) { return 3304 } else { return 348 }
        case 3308: if ((b(((b(((b((DAT_0012f098) <= (f.dVar75))) != 0) || ((b((f.dVar38) <= (1.2))) != 0))) != 0) || ((b((f.dVar87) <= (DAT_0012f048))) != 0))) != 0) { return 3302 } else { return 3307 }
        case 3309: if ((b(((b(((b((f.dVar49) <= (-(0.35)))) != 0) || ((b((8.0) <= (f.fVar63))) != 0))) != 0) || ((b((1.0) <= (f.fVar88))) != 0))) != 0) { return 3291 } else { return 3308 }
        case 3310: return 352
        case 3311: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, f.fVar32, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3310
        case 3312: f.fVar32 = f32(0.55); return 3311
        case 3313: return 349
        case 3314: f.fVar77 = f32(3.2); return 3313
        case 3315: f.fVar67 = f32(0.55); return 3314
        case 3316: f.fVar77 = f32(3.5); return 3313
        case 3317: f.fVar67 = f32(0.55); return 3316
        case 3318: if ((b(((b((10.0) <= (f.fVar72))) != 0) || ((b((0.35) <= (f.fVar32))) != 0))) != 0) { return 3315 } else { return 3317 }
        case 3319: if ((b((f.fVar71) <= (3.0))) != 0) { return 3318 } else { return 3312 }
        case 3320: return 352
        case 3321: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.5, f.fVar67, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3320
        case 3322: f.fVar67 = f32(0.55); return 3321
        case 3323: return 349
        case 3324: f.fVar77 = f32(3.9); return 3323
        case 3325: f.fVar67 = f32(0.55); return 3324
        case 3326: f.fVar77 = f32(3.5); return 3323
        case 3327: f.fVar67 = f32(0.85); return 3326
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep104(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3328: if ((b(((b(((b((f.dVar38) <= (DAT_0012ee80))) != 0) || ((b((3.9) <= (f.dVar75))) != 0))) != 0) || ((b((f.fVar35) <= (DAT_0012ee90))) != 0))) != 0) { return 3325 } else { return 3327 }
        case 3329: if ((b(((b(((b((f.dVar75) <= (3.8))) != 0) || ((b((f.fVar47) <= (1.0))) != 0))) != 0) || ((b((f.fVar93) <= (7.5))) != 0))) != 0) { return 345 } else { return 346 }
        case 3330: f.fVar67 = f32(0.65); return 3321
        case 3331: return 345
        case 3332: if ((b(((b(((b(((b((f.dVar36) <= (DAT_0012ef68))) != 0) || ((b((f.dVar39) <= (DAT_0012ef68))) != 0))) != 0) || ((b(((b((3.5) <= (f.fVar71))) != 0) || ((b((f.fVar48) <= (54.0))) != 0))) != 0))) != 0) || ((b(((b(((b((3.0) <= (f.fVar37))) != 0) && ((b((3.0) <= (f.fVar40))) != 0))) != 0) && ((b((3.0) <= (f.fVar61))) != 0))) != 0))) != 0) { return 3331 } else { return 3330 }
        case 3333: return 346
        case 3334: if ((b(((b((3.8) < (f.dVar75))) != 0) && ((b((1.0) < (f.fVar47))) != 0))) != 0) { return 3333 } else { return 3332 }
        case 3335: if ((b((f.dVar39) <= (DAT_0012ef68))) != 0) { return 3329 } else { return 3334 }
        case 3336: return 324
        case 3337: f.fVar67 = f32(0.85); return 3336
        case 3338: f.fVar62 = f32(3.5); return 3337
        case 3339: if ((b(((b((60.0) < (f.fVar48))) != 0) && ((b((7.5) < (f.fVar93))) != 0))) != 0) { return 3338 } else { return 3337 }
        case 3340: if ((b(((b(((b((3.9) < (f.dVar75))) != 0) && ((b((f.fVar43) < (0.85))) != 0))) != 0) && ((b(((b((f.fVar90) < (0.85))) != 0) && ((b((f.fVar73) < (0.85))) != 0))) != 0))) != 0) { return 3339 } else { return 3335 }
        case 3341: return 352
        case 3342: f.param_5 = f32(f.auVar50); return 3341
        case 3343: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar71, f.fVar67, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3342
        case 3344: f.auVar50 = f32(f.param_5); return 3343
        case 3345: f.fVar67 = f32(0.85); return 344
        case 3346: f.fVar67 = f32(1.0); return 344
        case 3347: return 336
        case 3348: f.auVar53 = f32(f.param_5); return 3347
        case 3349: f.fVar67 = f32(1.0); return 3348
        case 3350: f.fVar77 = f32(f.fVar71); return 343
        case 3351: if ((b(((b((f.dVar75) < (DAT_0012f080))) != 0) && ((b(((b(((b(((b((9.0) < (f.fVar63))) != 0) && ((b((DAT_0012eef8) < (f.fVar32))) != 0))) != 0) && ((b((9.0) < (f.fVar93))) != 0))) != 0) && ((b((3.0) < (f.fVar77))) != 0))) != 0))) != 0) { return 3350 } else { return 343 }
        case 3352: if ((b(((b((f.fVar71) <= (3.0))) != 0) || ((b(((b((f.fVar32) <= (DAT_0012ef38))) != 0) && ((b(((b((f.dVar38) <= (DAT_0012ee90))) != 0) || ((b((f.fVar32) <= (0.35))) != 0))) != 0))) != 0))) != 0) { return 3351 } else { return 3346 }
        case 3353: if ((b(((b((f.iVar20) == (1))) != 0) || ((b(((b((f.fVar73) < (0.5))) != 0) && ((b(((b((f.fVar90) < (0.5))) != 0) && ((b(((b((f.fVar43) < (0.5))) != 0) && ((b((f.fVar77) < (f.fVar71))) != 0))) != 0))) != 0))) != 0))) != 0) { return 3345 } else { return 3352 }
        case 3354: return 352
        case 3355: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar77, f.fVar67, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3354
        case 3356: f.fVar67 = f32(1.8); return 3355
        case 3357: return 324
        case 3358: f.fVar67 = f32(1.0); return 3357
        case 3359: f.fVar62 = f32(((f32((f.fVar71) + (f.fVar77))) * (0.5))); return 3357
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep105(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3360: f.fVar67 = f32(1.8); return 3359
        case 3361: if ((b(((b((2.8) <= (f.dVar75))) != 0) || ((b((4.0) <= (f.fVar77))) != 0))) != 0) { return 3358 } else { return 3360 }
        case 3362: if ((b(((b((DAT_0012f038) <= (f.dVar75))) != 0) || ((b(((b((9.5) <= (f.fVar72))) != 0) || ((b((3.5) <= (f.fVar77))) != 0))) != 0))) != 0) { return 3361 } else { return 3356 }
        case 3363: f.fVar67 = f32(1.0); return 3355
        case 3364: f.fVar77 = f32(3.5); return 3363
        case 3365: f.fVar77 = f32(3.0); return 3363
        case 3366: if ((b(((b(((b(((b((3.3) <= (f.dVar75))) != 0) || ((b((f.fVar63) <= (8.0))) != 0))) != 0) || ((b((f.dVar38) <= (DAT_0012ee90))) != 0))) != 0) || ((b((f.fVar93) <= (8.0))) != 0))) != 0) { return 3364 } else { return 3365 }
        case 3367: if ((b(((b((DAT_0012f030) <= (f.dVar75))) != 0) || ((b((f.fVar48) <= (48.0))) != 0))) != 0) { return 3362 } else { return 3366 }
        case 3368: return 342
        case 3369: f.fVar67 = f32(2.8); return 3368
        case 3370: f.fVar32 = f32(1.0); return 3369
        case 3371: if ((b((3.9) <= (f.dVar75))) != 0) { return 3370 } else { return 3367 }
        case 3372: f.fVar77 = f32(f.fVar32); return 3355
        case 3373: f.fVar67 = f32(1.0); return 3372
        case 3374: f.fVar32 = f32(f.fVar77); return 3373
        case 3375: if ((b(((b(((b(((b((f.dVar38) <= (1.2))) != 0) && ((b((f.fVar93) <= (8.5))) != 0))) != 0) || ((b(((b((0.0) <= (f32((f.fVar61) - (f.fVar40))))) != 0) && ((b(((b((f.fVar37) <= (DAT_0012f070))) != 0) || ((b((abs(f32((f.fVar37) - (f.fVar40)))) <= (0.5))) != 0))) != 0))) != 0))) != 0) && ((b(((b((3.5) <= (f.fVar71))) != 0) || ((b(((b(((b((f.fVar63) <= (8.0))) != 0) || ((b((f.fVar47) <= (1.5))) != 0))) != 0) || ((b((f.fVar93) <= (8.0))) != 0))) != 0))) != 0))) != 0) { return 3374 } else { return 3373 }
        case 3376: f.fVar32 = f32(f.fVar71); return 3375
        case 3377: return 343
        case 3378: f.fVar77 = f32(3.5); return 3377
        case 3379: if ((b(((b((f.dVar75) <= (DAT_0012f038))) != 0) || ((b(((b((3.0) <= (f.fVar71))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar77 = f32(f.fVar71); return f32(f.fVar71) })(); return b((f.fVar47) <= (1.5)) })()) != 0))) != 0))) != 0) { return 3378 } else { return 3377 }
        case 3380: if ((b(((b((f.dVar87) < (DAT_0012f030))) != 0) || ((b(((b((f.dVar75) < (DAT_0012f030))) != 0) && ((b((60.0) < (f.fVar48))) != 0))) != 0))) != 0) { return 3379 } else { return 3376 }
        case 3381: if ((b(((b(((b(((b((f.fVar43) <= (0.0))) != 0) || ((b((f.fVar90) <= (0.0))) != 0))) != 0) || ((b((f.fVar73) <= (0.0))) != 0))) != 0) || ((b((1.0) <= (f.fVar88))) != 0))) != 0) { return 3371 } else { return 3380 }
        case 3382: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, f.fVar32, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3354
        case 3383: f.fVar32 = f32(0.85); return 342
        case 3384: if ((b(((b(((b((0.5) <= (f.fVar73))) != 0) || ((b((0.5) <= (f.fVar90))) != 0))) != 0) || ((b(((b((0.5) <= (f.fVar43))) != 0) || ((b((f.fVar71) <= (f.fVar77))) != 0))) != 0))) != 0) { return 3381 } else { return 3383 }
        case 3385: if ((b(((b(((b((DAT_0012ee78) <= (f.fVar43))) != 0) || ((b((DAT_0012ee78) <= (f.fVar73))) != 0))) != 0) || ((b((DAT_0012ee78) <= (f.fVar90))) != 0))) != 0) { return 3384 } else { return 3353 }
        case 3386: if ((b(((b(((b((f.dVar87) <= (3.9))) != 0) || ((b((4.5) <= (f.fVar71))) != 0))) != 0) || ((b((f.dVar38) <= (0.85))) != 0))) != 0) { return 3385 } else { return 3340 }
        case 3387: if ((b((f.fVar88) <= (1.5))) != 0) { return 3386 } else { return 3319 }
        case 3388: f.fVar32 = f32(0.85); return 3311
        case 3389: return 352
        case 3390: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.5, 0.8, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3389
        case 3391: f.param_5 = f32(f.auVar50); return 3389
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep106(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3392: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, f.fVar67, f.fVar32, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3391
        case 3393: f.fVar67 = f32(3.2); return 3392
        case 3394: f.fVar32 = f32(0.65); return 3393
        case 3395: f.fVar67 = f32(3.0); return 3392
        case 3396: f.fVar32 = f32(0.85); return 3395
        case 3397: if ((b(((b(((b((f.dVar36) <= (DAT_0012f0b0))) != 0) || ((b((f.fVar47) <= (2.5))) != 0))) != 0) || ((b((f.dVar39) <= (DAT_0012f0b0))) != 0))) != 0) { return 3394 } else { return 3396 }
        case 3398: f.auVar50 = f32(f.param_5); return 3397
        case 3399: return 352
        case 3400: f.fVar66 = f32(f32(adjustment_range(f.param_2, f.param_4, f.fVar37, f.fVar40, f.fVar61, f.param_6, f.fVar68, f.fVar74, f.fVar26, f.fVar33, f.fVar34, 3.6, 1.3, f.param_14, f.param_13, f.fVar71, f.fVar42, f.fVar83, f.fVar72, f.fVar48, f.fVar25, f.fVar63, f.fVar93, f.fVar64, f.fVar46, f.iVar21, f.fVar79, f.fVar91, f.fVar80, f.fVar31, f.fVar70))); return 3399
        case 3401: if ((b(((b((DAT_0012f2c0) < (f.dVar49))) != 0) && ((b(((b((f.fVar72) < (10.5))) != 0) || ((b(((b((f.fVar80) < (5.0))) != 0) || ((b((f.dVar45) < (0.3))) != 0))) != 0))) != 0))) != 0) { return 3400 } else { return 3398 }
        case 3402: if ((b((f.fVar69) < (DAT_0012f1a0))) != 0) { return 3401 } else { return 3398 }
        case 3403: if ((b(((b((DAT_0012f030) <= (f.dVar75))) != 0) || ((b((f.fVar35) <= (1.0))) != 0))) != 0) { return 3390 } else { return 3402 }
        case 3404: if ((b(((b(((b(((b((f.fVar71) <= (3.5))) != 0) || ((b((0.5) <= (f.fVar43))) != 0))) != 0) || ((b((0.5) <= (f.fVar90))) != 0))) != 0) || ((b((0.5) <= (f.fVar73))) != 0))) != 0) { return 3403 } else { return 3388 }
        case 3405: if ((b(((b(((b((5.3) <= (f.dVar29))) != 0) || ((b((f.fVar35) <= (0.85))) != 0))) != 0) || ((b(((b(((b((86.0) <= (f.fVar48))) != 0) || ((b(((b((f.fVar31) <= (66.0))) != 0) || ((b((4.0) <= (f.fVar42))) != 0))) != 0))) != 0) || ((b((f.fVar25) <= (10.0))) != 0))) != 0))) != 0) { return 3387 } else { return 3404 }
        case 3406: f.fVar67 = f32(3.2); return 3311
        case 3407: f.fVar32 = f32(1.0); return 3406
        case 3408: return 349
        case 3409: f.fVar77 = f32(f.fVar71); return 3408
        case 3410: f.fVar67 = f32(1.0); return 3409
        case 3411: f.fVar77 = f32(3.0); return 3408
        case 3412: f.fVar67 = f32(1.0); return 3411
        case 3413: if ((b(((b(((b((f.fVar48) <= (40.0))) != 0) || ((b(((b((f.fVar31) <= (60.0))) != 0) || ((b((3.0) <= (f.fVar71))) != 0))) != 0))) != 0) || ((b((DAT_0012ef38) <= (f.fVar32))) != 0))) != 0) { return 3410 } else { return 3412 }
        case 3414: if ((b(((b((3.9) <= (f.dVar29))) != 0) || ((b((f.fVar63) <= (9.0))) != 0))) != 0) { return 3413 } else { return 3407 }
        case 3415: if ((b(((b((4.5) <= (f.fVar80))) != 0) || ((b(((b(((b((f.fVar72) <= (10.0))) != 0) || ((b((f.fVar63) <= (8.0))) != 0))) != 0) || ((b((f.fVar81) <= (1.0))) != 0))) != 0))) != 0) { return 3405 } else { return 3414 }
        case 3416: f.fVar32 = f32(1.0); return 3311
        case 3417: if ((b(((b(((b((f.fVar93) <= (8.0))) != 0) || ((b((f.dVar87) <= (3.9))) != 0))) != 0) || ((b(((b((3.5) <= (f.fVar71))) != 0) || ((b(((b((f.fVar72) <= (10.0))) != 0) || ((b((f.fVar48) <= (60.0))) != 0))) != 0))) != 0))) != 0) { return 3415 } else { return 3416 }
        case 3418: return 349
        case 3419: f.fVar67 = f32(1.0); return 3418
        case 3420: f.fVar77 = f32(f.fVar71); return 3418
        case 3421: f.fVar67 = f32(0.85); return 3420
        case 3422: if ((b(((b(((b(((b((0.5) <= (f.fVar73))) != 0) || ((b((0.5) <= (f.fVar90))) != 0))) != 0) || ((b((0.5) <= (f.fVar43))) != 0))) != 0) || ((b((f.fVar71) <= (f.fVar77))) != 0))) != 0) { return 3419 } else { return 3421 }
        case 3423: return 344
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep107(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3424: f.fVar67 = f32(1.0); return 3423
        case 3425: if ((b(((b((f.dVar75) < (DAT_0012f048))) != 0) && ((b((DAT_0012ee88) < (f.dVar38))) != 0))) != 0) { return 3424 } else { return 3422 }
        case 3426: f.fVar67 = f32(0.85); return 3418
        case 3427: f.fVar77 = f32(3.5); return 3426
        case 3428: if ((b(((b(((b((0.5) <= (f.fVar43))) != 0) || ((b((0.5) <= (f.fVar90))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar77 = f32(f.fVar71); return f32(f.fVar71) })(); return b((0.5) <= (f.fVar73)) })()) != 0))) != 0) { return 3427 } else { return 3426 }
        case 3429: if ((b((f.fVar88) < (1.0))) != 0) { return 3425 } else { return 3428 }
        case 3430: if ((b(((b((f.fVar48) < (48.0))) != 0) && ((b((3.9) < (f.dVar87))) != 0))) != 0) { return 3429 } else { return 3417 }
        case 3431: return 324
        case 3432: f.fVar67 = f32(1.0); return 3431
        case 3433: f.fVar62 = f32(2.8); return 3432
        case 3434: if ((b(((b((f.dVar75) < (DAT_0012f038))) != 0) && ((b((readF32(f.param_1.plus(0x298))) < (2.4))) != 0))) != 0) { return 3433 } else { return 3432 }
        case 3435: if ((b(((b((2.0) < (f.fVar47))) != 0) && ((b(((b(((b(((b((f.fVar71) < (3.5))) != 0) && ((b((2.5) < (f.fVar71))) != 0))) != 0) && ((b((DAT_0012f040) < (f.fVar32))) != 0))) != 0) && ((b((7.5) < (f.fVar93))) != 0))) != 0))) != 0) { return 3434 } else { return 3430 }
        case 3436: f.fVar62 = f32(f.fVar71); return 3435
        case 3437: if ((b(((b((f.dVar87) < (3.9))) != 0) || ((b((abs(f32((f.fVar65) - (f.fVar94)))) < (DAT_0012ee80))) != 0))) != 0) { return 3436 } else { return 3309 }
        case 3438: f.fVar67 = f32(f.fVar71); return 3437
        case 3439: return 351
        case 3440: f.fVar67 = f32(1.2); return 3439
        case 3441: f.fVar77 = f32(f.fVar71); return 3439
        case 3442: f.fVar67 = f32(1.0); return 3441
        case 3443: return 341
        case 3444: if ((b(((b(((b((f.fVar25) <= (8.0))) != 0) || ((b(((b(((b((3.9) <= (f.dVar29))) != 0) || ((b((9.0) <= (f.fVar72))) != 0))) != 0) || ((b((f.fVar63) <= (6.0))) != 0))) != 0))) != 0) || ((b(((b((f.dVar38) <= (0.85))) != 0) || ((b((f.fVar48) <= (70.0))) != 0))) != 0))) != 0) { return 3443 } else { return 3442 }
        case 3445: f.fVar77 = f32(f.fVar71); return 3439
        case 3446: f.fVar67 = f32(1.2); return 3445
        case 3447: if ((b(((b((f.fVar35) <= (1.0))) != 0) || ((b(((b((10.0) <= (f.fVar72))) != 0) || ((b((f.fVar93) <= (7.0))) != 0))) != 0))) != 0) { return 3444 } else { return 3446 }
        case 3448: if ((b(((b((f.fVar71) <= (3.0))) != 0) || ((b((f.fVar77) <= (f.fVar71))) != 0))) != 0) { return 341 } else { return 3447 }
        case 3449: f.fVar77 = f32(f.fVar71); return 3439
        case 3450: f.fVar67 = f32(1.0); return 3449
        case 3451: if ((b(((b(((b(((b((0.5) <= (f.fVar73))) != 0) || ((b((0.5) <= (f.fVar90))) != 0))) != 0) || ((b((0.5) <= (f.fVar43))) != 0))) != 0) || ((b((f.fVar71) <= (f.fVar77))) != 0))) != 0) { return 3448 } else { return 3450 }
        case 3452: return 340
        case 3453: if ((b(((b((72.0) <= (f.fVar48))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar67 = f32(4.3); return f32(4.3) })(); return b((f.fVar93) <= (6.0)) })()) != 0))) != 0) { return 3452 } else { return 3451 }
        case 3454: f.fVar67 = f32(4.3); return 3453
        case 3455: return 340
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep108(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3456: f.fVar67 = f32(4.3); return 3455
        case 3457: if ((b((f.fVar35) <= (0.6))) != 0) { return 3456 } else { return 3454 }
        case 3458: return 338
        case 3459: if ((b(((b((4.1) < (f.dVar30))) != 0) && ((b(((b((f.dVar38) < (0.85))) != 0) && ((b((f.dVar39) < (DAT_0012ef68))) != 0))) != 0))) != 0) { return 3458 } else { return 3457 }
        case 3460: return 340
        case 3461: f.fVar67 = f32(4.7); return 3460
        case 3462: if ((b(((b((4.5) < (f.fVar80))) != 0) && ((b((f.dVar29) < (DAT_0012f150))) != 0))) != 0) { return 3461 } else { return 3457 }
        case 3463: if ((b((f.dVar38) < (0.85))) != 0) { return 338 } else { return 3457 }
        case 3464: if ((b(((b((6.6) <= (f.dVar39))) != 0) || ((b((6.6) <= (f.dVar36))) != 0))) != 0) { return 3459 } else { return 3463 }
        case 3465: return 340
        case 3466: f.fVar67 = f32(4.2); return 3465
        case 3467: if ((b(((b(((b(((b((9.0) < (f.fVar25))) != 0) && ((b((0.35) < (f.dVar38))) != 0))) != 0) && ((b((DAT_0012f160) < (f.dVar36))) != 0))) != 0) && ((b(((b((4.5) < (f.fVar80))) != 0) && ((b((0.5) < (f.fVar35))) != 0))) != 0))) != 0) { return 3466 } else { return 3464 }
        case 3468: return 340
        case 3469: f.fVar67 = f32(3.5); return 3468
        case 3470: if ((b(((b(((b((f.fVar80) < (4.0))) != 0) && ((b((0.75) < (f.fVar47))) != 0))) != 0) && ((b(((b((60.0) < (f.fVar48))) != 0) && ((b(((b(((b((84.0) < (f.fVar31))) != 0) && ((b((f.dVar75) < (DAT_0012f030))) != 0))) != 0) && ((b((8.0) < (f.fVar25))) != 0))) != 0))) != 0))) != 0) { return 3469 } else { return 3467 }
        case 3471: return 340
        case 3472: if ((b(((b(((b((f.dVar29) < (5.3))) != 0) && ((b((0.85) < (f.fVar35))) != 0))) != 0) && ((b(((b((f.fVar48) < (78.0))) != 0) && ((b(((b(((b((84.0) < (f.fVar31))) != 0) && ((b((f.fVar71) < (3.5))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar67 = f32(3.5); return f32(3.5) })(); return b((8.0) < (f.fVar25)) })()) != 0))) != 0))) != 0))) != 0) { return 3471 } else { return 3470 }
        case 3473: return 340
        case 3474: f.fVar67 = f32(3.9); return 3473
        case 3475: if ((b(((b(((b(((b(((b((f.dVar29) < (DAT_0012f078))) != 0) && ((b((f.fVar79) < (5.5))) != 0))) != 0) && ((b((f.dVar75) < (3.9))) != 0))) != 0) && ((b(((b((DAT_0012ef70) < (f.fVar35))) != 0) && ((b((f.fVar48) < (78.0))) != 0))) != 0))) != 0) && ((b((8.5) < (f.fVar25))) != 0))) != 0) { return 3474 } else { return 3472 }
        case 3476: return 339
        case 3477: if ((b((f.fVar71) < (3.5))) != 0) { return 3476 } else { return 337 }
        case 3478: writeF32(f.param_1.plus(0x238), f32(f.fVar77)); return 3451
        case 3479: f.fVar77 = f32(f.fVar67); return 3478
        case 3480: f.fVar67 = f32(3.5); return 340
        case 3481: if ((b(!((f.bVar12) != 0))) != 0) { return 3480 } else { return 340 }
        case 3482: f.fVar67 = f32(4.2); return 3481
        case 3483: f.bVar12 = b((b((f.dVar39) < (DAT_0012f160))) != 0); return 3482
        case 3484: if ((b(((b((DAT_0012f160) <= (f.dVar36))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar12 = b((0) != 0); return b((0) != 0) })(); return b(((b(!((b(((f.dVar39)).isNaN)) != 0))) != 0) && ((b(!((b(((DAT_0012f160)).isNaN)) != 0))) != 0)) })()) != 0))) != 0) { return 3483 } else { return 3482 }
        case 3485: f.bVar12 = b((1) != 0); return 3484
        case 3486: return 337
        case 3487: if ((b(((b(((b((DAT_0012f048) <= (f.dVar29))) != 0) || ((b((3.5) <= (f.fVar71))) != 0))) != 0) || ((b((f32((f.fVar64) - (f.fVar44))) <= (0.0))) != 0))) != 0) { return 3486 } else { return 339 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep109(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3488: if ((b((DAT_0012f1c0) < (f32((f.fVar64) - (f.fVar44))))) != 0) { return 3477 } else { return 3487 }
        case 3489: if ((b(((b(((b(((b((f.dVar28) < (DAT_0012ee90))) != 0) && ((b((f.dVar38) < (1.2))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar80) < (4.5))) != 0) && ((b((f.fVar91) < (7.0))) != 0))) != 0) || ((b((f.dVar28) < (2.3))) != 0))) != 0) && ((b((f.fVar32) < (DAT_0012ef38))) != 0))) != 0))) != 0) && ((b((f.dVar75) < (DAT_0012f098))) != 0))) != 0) { return 3488 } else { return 3438 }
        case 3490: f.dVar28 = f32((f.fVar91) - (f.fVar80)); return 3489
        case 3491: return 350
        case 3492: if ((b(((b(((b((2.5) <= (f.fVar94))) != 0) || ((b((DAT_0012f068) <= (f.fVar65))) != 0))) != 0) && ((b(((b(((b((9.0) <= (f.fVar72))) != 0) || ((b((DAT_0012f078) <= (f.dVar87))) != 0))) != 0) && ((b(((b(((b(((b((f.fVar48) <= (54.0))) != 0) || ((b((2.5) <= (f.fVar65))) != 0))) != 0) || ((b((6.0) <= (f.fVar77))) != 0))) != 0) || ((b((DAT_0012f030) <= (f.fVar94))) != 0))) != 0))) != 0))) != 0) { return 3491 } else { return 3490 }
        case 3493: f.fVar65 = f32(f32((f.fVar77) - (f.fVar37))); return 3492
        case 3494: f.fVar94 = f32(f32((f.fVar77) - (f.fVar40))); return 3493
        case 3495: if ((b((2.8) < (f.dVar87))) != 0) { return 3494 } else { return 350 }
        case 3496: f.fVar88 = f32(f32((f.fVar77) - (f.fVar71))); return 3495
        case 3497: f.dVar87 = f.fVar77; return 3496
        case 3498: writeF32(f.param_1.plus(0x238), f32(f.fVar77)); return 3497
        case 3499: f.fVar77 = f32(((f32((f.fVar71) + (f.fVar42))) * (0.5))); return 3498
        case 3500: if ((b((f.fVar77) < (f.fVar42))) != 0) { return 3499 } else { return 3497 }
        case 3501: f.fVar77 = f32(readF32(f.param_1.plus(0x238))); return 3500
        case 3502: if ((b((f.iVar21) < (2))) != 0) { return 249 } else { return 3501 }
        case 3503: f.fVar44 = f32(abs(f.fVar46)); return 3502
        case 3504: f.fVar35 = f32(f32((f.fVar80) - (f.fVar71))); return 3503
        case 3505: f.fVar73 = f32(f32((f.fVar71) - (f.fVar61))); return 3504
        case 3506: f.fVar90 = f32(f32((f.fVar71) - (f.fVar40))); return 3505
        case 3507: f.fVar43 = f32(f32((f.fVar71) - (f.fVar37))); return 3506
        case 3508: f.dVar49 = f.fVar46; return 3507
        case 3509: f.fVar69 = f32(f32((f.fVar64) + (f.fVar46))); return 3508
        case 3510: if ((b((f.param_14) < (0x240))) != 0) { return 1709 } else { return 3509 }
        case 3511: f.fVar81 = f32(f32((f.fVar63) - (f.fVar93))); return 3510
        case 3512: f.fVar84 = f32(f32((f.fVar33) - (f.fVar68))); return 3511
        case 3513: f.dVar52 = f.fVar68; return 3512
        case 3514: f.fVar66 = f32(f32((f.fVar93) - (f.fVar63))); return 3513
        case 3515: f.dVar30 = f.fVar42; return 3514
        case 3516: f.fVar85 = f32(abs(f32((f.fVar93) - (f.fVar63)))); return 3515
        case 3517: f.fVar62 = f32(abs(f32((f.fVar33) - (f.fVar68)))); return 3516
        case 3518: f.fVar86 = f32(f32((f.fVar26) - (f.param_6))); return 3517
        case 3519: f.dVar45 = f.fVar64; return 3518
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep110(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3520: f.dVar51 = f.fVar40; return 3519
        case 3521: f.fVar32 = f32(f32((f.fVar42) - (f.fVar71))); return 3520
        case 3522: f.dVar39 = f.fVar63; return 3521
        case 3523: f.dVar36 = f.fVar93; return 3522
        case 3524: f.fVar67 = f32(f32((f.fVar83) - (f.fVar42))); return 3523
        case 3525: f.pjVar4 = f.param_1.plus(400); return 3524
        case 3526: f.dVar89 = f.fVar37; return 3525
        case 3527: f.fVar76 = f32(f32((f.param_6) - (f.fVar37))); return 3526
        case 3528: f.fVar46 = f32(readF32(f.param_1.plus(0x270))); return 3527
        case 3529: f.fVar48 = f32(readF32(f.param_1.plus(0x1b0))); return 3528
        case 3530: f.fVar74 = f32(readF32(f.param_1.plus(0x184))); return 3529
        case 3531: f.fVar70 = f32(readF32(f.param_1.plus(0x1c))); return 3530
        case 3532: f.fVar61 = f32(readF32(f.param_1.plus(0x188))); return 3531
        case 3533: f.fVar91 = f32(readF32(f.param_1.plus(0x254))); return 3532
        case 3534: f.fVar33 = f32(readF32(f.param_1.plus(0x164))); return 3533
        case 3535: f.fVar31 = f32(readF32(f.param_1.plus(0x2c))); return 3534
        case 3536: f.fVar40 = f32(readF32(f.param_1.plus(0x28))); return 3535
        case 3537: f.fVar68 = f32(readF32(f.param_1.plus(0x17c))); return 3536
        case 3538: f.fVar64 = f32(readF32(f.param_1.plus(0x26c))); return 3537
        case 3539: f.fVar63 = f32(readF32(f.param_1.plus(0x1f8))); return 3538
        case 3540: f.fVar25 = f32(readF32(f.param_1.plus(0x250))); return 3539
        case 3541: f.fVar93 = f32(readF32(f.param_1.plus(0x1fc))); return 3540
        case 3542: f.fVar42 = f32(readF32(f.param_1.plus(0x178))); return 3541
        case 3543: f.fVar34 = f32(readF32(f.param_1.plus(0x180))); return 3542
        case 3544: return 139
        case 3545: if ((b(((b((0x480) < (f.param_14))) != 0) && ((b((f32((readF32(f.param_1.plus(0x254))) - (f.fVar79))) < (0.7))) != 0))) != 0) { return 3544 } else { return 144 }
        case 3546: writeF32(f.param_1.plus(0x22c), f32(f.fVar61)); return 144
        case 3547: writeF32(f.param_1.plus(0x230), f32(f.fVar61)); return 3546
        case 3548: f.fVar61 = f32(f32(((((f.dVar30) + (1.0))) * (f.dVar36)))); return 3547
        case 3549: f.dVar36 = readF32(f.param_1.plus(0x230)); return 141
        case 3550: f.dVar30 = ((((0.85) - (f.dVar51))) * (-(0.3))); return 3549
        case 3551: writeI32(f.param_1.plus(0x18), 1); return 3550
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep111(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3552: return 143
        case 3553: writeF32(f.pjVar3, f32(f.fVar61)); return 3552
        case 3554: f.fVar61 = f32(f32(((((1.0) - (((((0.85) - (f.dVar51))) * (f.dVar30))))) * (readF32(f.pjVar3))))); return 3553
        case 3555: return 140
        case 3556: if ((b(((b((3.5) <= (f.fVar71))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar30 = 0.25; return 0.25 })(); return b((readF32(f.param_1.plus(0x1f8))) <= (6.0)) })()) != 0))) != 0) { return 3555 } else { return 3554 }
        case 3557: f.dVar30 = f.dVar36; return 3554
        case 3558: if ((b((3.5) <= (f.fVar71))) != 0) { return 140 } else { return 3554 }
        case 3559: f.dVar30 = 0.25; return 3558
        case 3560: if ((b((readF32(f.param_1.plus(0x1fc))) <= (6.0))) != 0) { return 3556 } else { return 3559 }
        case 3561: return 143
        case 3562: writeF32(f.pjVar3, f32(f.fVar61)); return 3561
        case 3563: f.fVar61 = f32(f32(((((((((0.85) - (f.dVar51))) * (DAT_0012ef78))) + (1.0))) * (readF32(f.pjVar3))))); return 3562
        case 3564: if ((b(((b((5.0) <= (f.fVar42))) != 0) && ((b(((b((2.8) <= (f.dVar75))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (60.0))) != 0))) != 0))) != 0) { return 3563 } else { return 3560 }
        case 3565: writeI32(f.param_1.plus(0x18), 1); return 3564
        case 3566: if ((b(((b((DAT_0012f040) < (f.dVar51))) != 0) || ((b((f.fVar42) < (6.0))) != 0))) != 0) { return 3565 } else { return 3551 }
        case 3567: f.dVar30 = ((((0.85) - (f.dVar51))) * (f.dVar30)); return 141
        case 3568: f.dVar36 = readF32(f.param_1.plus(0x230)); return 3567
        case 3569: writeI32(f.param_1.plus(0x18), 1); return 3568
        case 3570: if ((b(((b(((b(((b((f.dVar75) <= (DAT_0012f060))) != 0) || ((b((0.25) <= (f32((readF32(f.param_1.plus(0x178))) - (f.fVar71))))) != 0))) != 0) || ((b((DAT_0012ee88) <= (f.dVar39))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x250))) <= (9.0))) != 0))) != 0) { return 3566 } else { return 3569 }
        case 3571: if ((b(((b(((b(((b(((b(((b(((b((DAT_0012f018) <= (f.dVar45))) != 0) || ((b(((b((f.fVar71) <= (3.5))) != 0) || ((b((f.dVar39) <= (1.2))) != 0))) != 0))) != 0) && ((b(((b(((b((f.dVar39) <= (1.2))) != 0) || ((b(((b((DAT_0012ee90) <= (f.dVar39))) != 0) || ((b(((b(((b((f.dVar75) <= (3.9))) != 0) && ((b((f.fVar80) <= (4.5))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (72.0))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b(((b(((b((10.0) <= (f.fVar72))) != 0) || ((b((8.1) <= (f.fVar42))) != 0))) != 0) || ((b((f.dVar29) <= (DAT_0012f150))) != 0))) != 0) || ((b((f.dVar39) <= (DAT_0012ee90))) != 0))) != 0) && ((b(((b(((b((9.0) <= (f.fVar72))) != 0) || ((b((7.0) <= (f.fVar42))) != 0))) != 0) || ((b(((b((f.dVar29) <= (DAT_0012f150))) != 0) || ((b((DAT_0012ee88) <= (f.dVar39))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b(((b(((b((f.fVar71) <= (3.5))) != 0) || ((b((8.5) <= (f.fVar72))) != 0))) != 0) || ((b((6.5) <= (f.fVar42))) != 0))) != 0) || ((b(((b((5.0) <= (f.fVar80))) != 0) || ((b((DAT_0012ee88) <= (f.dVar39))) != 0))) != 0))) != 0) && ((b(((b((f.dVar29) <= (4.8))) != 0) || ((b((f.iVar24) < (1))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b((f.fVar47) <= (f.fVar34))) != 0) || ((b((9.0) <= (f.fVar72))) != 0))) != 0) || ((b(((b((f.dVar28) <= (5.3))) != 0) || ((b(((b((f.fVar71) <= (3.5))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (56.0))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b((readF32(f.param_1.plus(0x1b0))) <= (60.0))) != 0) || ((b((f32((readF32(f.param_1.plus(0x178))) - (f.fVar71))) <= (DAT_0012eef8))) != 0))) != 0) || ((b(((b((f.fVar79) <= (5.0))) != 0) && ((b(((b((f.fVar79) <= (4.5))) != 0) || ((b((f32((readF32(f.param_1.plus(0x178))) - (f.fVar71))) <= (DAT_0012f040))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar29) <= (5.8))) != 0) || ((b((9.0) <= (f.fVar42))) != 0))) != 0))) != 0) { return 3570 } else { return 144 }
        case 3572: writeI32(f.param_1.plus(0x18), 1); return 144
        case 3573: writeF32(f.param_1.plus(0x22c), f32(f.fVar61)); return 3572
        case 3574: writeF32(f.param_1.plus(0x230), f32(f.fVar61)); return 3573
        case 3575: f.fVar61 = f32(f32(((((((((DAT_0012ee70) - (f.dVar51))) * (DAT_0012f250))) + (1.0))) * (readF32(f.param_1.plus(0x230)))))); return 3574
        case 3576: if ((b((f.fVar61) < (1.0))) != 0) { return 3575 } else { return 144 }
        case 3577: return 141
        case 3578: writeI32(f.param_1.plus(0x18), 1); return 3577
        case 3579: f.dVar30 = ((((DAT_0012ee70) - (f.dVar51))) * (-(0.3))); return 3578
        case 3580: f.dVar36 = readF32(f.param_1.plus(0x230)); return 3579
        case 3581: if ((b((f.fVar61) < (1.0))) != 0) { return 3580 } else { return 144 }
        case 3582: if ((b(((b((DAT_0012f040) < (f.dVar51))) != 0) || ((b((f.fVar42) < (6.0))) != 0))) != 0) { return 3576 } else { return 3581 }
        case 3583: if ((b(((b(((b(((b(((b((DAT_0012f018) <= (f.dVar45))) != 0) || ((b((f.fVar71) <= (3.5))) != 0))) != 0) || ((b((f.dVar39) <= (1.2))) != 0))) != 0) && ((b(((b(((b(((b(((b(((b(((b((f.dVar39) <= (1.2))) != 0) || ((b((DAT_0012ee90) <= (f.dVar39))) != 0))) != 0) || ((b(((b((f.dVar75) <= (3.9))) != 0) && ((b((f.fVar80) <= (4.5))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (72.0))) != 0))) != 0) && ((b(((b(((b((10.0) <= (f.fVar72))) != 0) || ((b((8.1) <= (f.fVar42))) != 0))) != 0) || ((b(((b((f.dVar29) <= (DAT_0012f150))) != 0) || ((b((f.dVar39) <= (DAT_0012ee90))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b(((b((9.0) <= (f.fVar72))) != 0) || ((b((7.0) <= (f.fVar42))) != 0))) != 0) || ((b((f.dVar29) <= (DAT_0012f150))) != 0))) != 0) || ((b((DAT_0012ee88) <= (f.dVar39))) != 0))) != 0))) != 0) && ((b(((b(((b((f.fVar71) <= (3.5))) != 0) || ((b((8.0) <= (f.fVar72))) != 0))) != 0) || ((b(((b((6.5) <= (f.fVar42))) != 0) || ((b(((b((5.0) <= (f.fVar80))) != 0) || ((b((1.5) <= (f32((f.fVar42) - (f.fVar80))))) != 0))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b(((b(((b((readF32(f.param_1.plus(0x1b0))) <= (60.0))) != 0) || ((b((f32((readF32(f.param_1.plus(0x178))) - (f.fVar71))) <= (DAT_0012eef8))) != 0))) != 0) || ((b(((b((f.fVar79) <= (5.0))) != 0) && ((b(((b((f.fVar79) <= (4.5))) != 0) || ((b((f32((readF32(f.param_1.plus(0x178))) - (f.fVar71))) <= (DAT_0012f040))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar29) <= (5.8))) != 0) || ((b((9.0) <= (f.fVar42))) != 0))) != 0))) != 0))) != 0) { return 3582 } else { return 144 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep112(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3584: if ((b(((b((f.dVar51) < (0.7))) != 0) || ((b((0.7) <= (f32((f.fVar42) - (f.fVar79))))) != 0))) != 0) { return 3571 } else { return 3583 }
        case 3585: f.dVar45 = f32((f.fVar80) + (f32((f.fVar42) - (f32((f.fVar79) + (f.fVar79)))))); return 3584
        case 3586: f.dVar39 = f32((f.fVar42) - (f.fVar80)); return 3585
        case 3587: f.fVar42 = f32(readF32(f.param_1.plus(0x254))); return 3586
        case 3588: if ((b((readI32(f.param_1.plus(0x18))) == (0))) != 0) { return 3587 } else { return 144 }
        case 3589: if ((b((0x480) < (f.param_14))) != 0) { return 139 } else { return 144 }
        case 3590: if ((b((0.7) <= (f.dVar51))) != 0) { return 3545 } else { return 3589 }
        case 3591: return 142
        case 3592: if ((b(((b((f.fVar47) <= (1.0))) != 0) || ((b(((b(((b(((b(((b((readF32(f.param_1.plus(0x1fc))) <= (6.0))) != 0) || ((b((f.fVar80) <= (3.5))) != 0))) != 0) || ((b((f.fVar72) <= (9.0))) != 0))) != 0) || ((b(((b((2.5) <= (f.fVar71))) != 0) || ((b((72.0) <= (f.fVar61))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (6.0))) != 0))) != 0))) != 0) { return 3591 } else { return 144 }
        case 3593: return 142
        case 3594: if ((b(((b(((b(((b((f.fVar80) <= (3.5))) != 0) || ((b((f.fVar72) <= (9.0))) != 0))) != 0) || ((b((2.5) <= (f.fVar71))) != 0))) != 0) || ((b((72.0) <= (f.fVar61))) != 0))) != 0) { return 3593 } else { return 144 }
        case 3595: if ((b(((b((readF32(f.param_1.plus(0x1fc))) <= (7.0))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (7.0))) != 0))) != 0) { return 3592 } else { return 3594 }
        case 3596: writeF32(f.pjVar2, f32(f.fVar61)); return 144
        case 3597: writeF32(f.pjVar3, f32(f.fVar61)); return 143
        case 3598: f.fVar61 = f32(f32(((((((((((5.0) - (f.fVar80))) * (f.dVar30))) / (5.0))) + (1.0))) * (readF32(f.param_1.plus(0x230)))))); return 3597
        case 3599: f.dVar30 = -(0.15); return 3598
        case 3600: if ((f.bVar12) != 0) { return 3599 } else { return 3598 }
        case 3601: f.dVar30 = DAT_0012f020; return 3600
        case 3602: writeI32(f.param_1.plus(0x18), 1); return 3601
        case 3603: f.bVar12 = b((b((DAT_0012f048) <= (f.dVar29))) != 0); return 3602
        case 3604: return 141
        case 3605: f.dVar30 = ((((f.dVar30) * (((5.0) - (f.fVar80))))) / (-(5.0))); return 3604
        case 3606: f.dVar36 = readF32(f.param_1.plus(0x230)); return 3605
        case 3607: writeI32(f.param_1.plus(0x18), 1); return 3606
        case 3608: f.dVar30 = 0.25; return 3607
        case 3609: if ((b((f.dVar38) <= (DAT_0012ef60))) != 0) { return 3608 } else { return 3607 }
        case 3610: f.dVar30 = 0.15; return 3609
        case 3611: if ((b(((b((f.dVar75) < (3.9))) != 0) && ((b(((b((f.dVar28) < (4.6))) != 0) || ((b((readF32(f.param_1.plus(0x254))) < (DAT_0012f160))) != 0))) != 0))) != 0) { return 3610 } else { return 3603 }
        case 3612: if ((b(((b((f.dVar29) <= (5.8))) != 0) || ((b((9.0) <= (readF32(f.param_1.plus(0x254))))) != 0))) != 0) { return 3611 } else { return 144 }
        case 3613: if ((b((0.7) < (f.dVar38))) != 0) { return 3595 } else { return 142 }
        case 3614: return 144
        case 3615: if ((b(((b(((b((60.0) < (f.fVar61))) != 0) && ((b((DAT_0012eef8) < (f32((readF32(f.param_1.plus(0x178))) - (f.fVar71))))) != 0))) != 0) && ((b(((b((5.0) < (f.fVar79))) != 0) || ((b(((b((4.5) < (f.fVar79))) != 0) && ((b((DAT_0012f040) < (f32((readF32(f.param_1.plus(0x178))) - (f.fVar71))))) != 0))) != 0))) != 0))) != 0) { return 3614 } else { return 3613 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep113(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3616: f.fVar61 = f32(readF32(f.param_1.plus(0x1b0))); return 3615
        case 3617: if ((b(((b(((b((f.param_14) < (0x5a1))) != 0) || ((b((4.5) <= (f.fVar80))) != 0))) != 0) || ((b(((b((readI32(f.param_1.plus(0x18))) != (0))) != 0) || ((b(((b(((b((5.0) <= (f.fVar79))) != 0) && ((b((3.9) <= (f.dVar29))) != 0))) != 0) || ((b((f.dVar51) < (0.7))) != 0))) != 0))) != 0))) != 0) { return 3590 } else { return 3616 }
        case 3618: f.dVar30 = DAT_0012f020; return 3617
        case 3619: f.dVar36 = DAT_0012f040; return 3618
        case 3620: return 129
        case 3621: if ((b(((b(((b((readF32(f.param_1.plus(0x1fc))) <= (6.0))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) <= (6.0))) != 0))) != 0) || ((b(((b((10.0) <= (f.fVar72))) != 0) || ((b(((b(((b((f.dVar28) <= (5.3))) != 0) || ((b((f.fVar71) <= (3.5))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (60.0))) != 0))) != 0))) != 0))) != 0) { return 3620 } else { return 138 }
        case 3622: return 134
        case 3623: if ((b(((b((13.0) < (f.fVar72))) != 0) && ((b((f32((readF32(f.param_1.plus(0x250))) / (f.fVar72))) < (1.2))) != 0))) != 0) { return 3622 } else { return 138 }
        case 3624: if ((b(((b(((b((readF32(f.param_1.plus(0x1fc))) <= (7.0))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) <= (7.0))) != 0))) != 0) || ((b(((b((60.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0) || ((b(((b(((b((4.0) <= (f.fVar71))) != 0) || ((b((f.fVar71) <= (3.5))) != 0))) != 0) || ((b((f.iVar24) != (1))) != 0))) != 0))) != 0))) != 0) { return 3621 } else { return 3623 }
        case 3625: writeF32(f.pjVar2, f32(f.fVar42)); return 138
        case 3626: f.fVar42 = f32(f32((f.fVar42) * (f.fVar25))); return 3625
        case 3627: f.fVar42 = f32(((f32((f32((f.fVar67) * (f.fVar42))) / (f.fVar76))) + (1.0))); return 3626
        case 3628: f.fVar25 = f32(readF32(f.pjVar3)); return 3627
        case 3629: f.fVar42 = f32(-(2.0)); return 132
        case 3630: return 134
        case 3631: if ((b(((b(((b(((b((readF32(f.param_1.plus(0x298))) < (DAT_0012f068))) != 0) || ((b((0.75) <= (f.fVar47))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (60.0))) != 0))) != 0) || ((b((0.3) <= (f.dVar30))) != 0))) != 0) { return 3630 } else { return 131 }
        case 3632: return 134
        case 3633: return 137
        case 3634: f.fVar42 = f32(readF32(f.pjVar3)); return 3633
        case 3635: f.dVar30 = ((f.dVar30) * (DAT_0012f178)); return 3634
        case 3636: if ((b(((b(((b((0.6) < (f.dVar38))) != 0) && ((b(((b((7.0) < (readF32(f.param_1.plus(0x1fc))))) != 0) || ((b((7.0) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0))) != 0) && ((b(((b((f.fVar67) < (0.25))) != 0) && ((b(((b((f.fVar71) < (4.5))) != 0) && ((b((readF32(f.param_1.plus(0x1b0))) < (60.0))) != 0))) != 0))) != 0))) != 0) { return 3635 } else { return 3632 }
        case 3637: return 132
        case 3638: f.fVar42 = f32(-(3.0)); return 3637
        case 3639: return 133
        case 3640: if ((b(((b(((b(((b((0.6) < (f.dVar38))) != 0) && ((b((f.fVar72) < (10.0))) != 0))) != 0) && ((b((5.3) < (f.dVar28))) != 0))) != 0) && ((b(((b((3.9) < (f.dVar75))) != 0) && ((b((60.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0))) != 0) { return 3639 } else { return 3638 }
        case 3641: if ((b((f.iVar24) != (1))) != 0) { return 3640 } else { return 3636 }
        case 3642: if ((b(((b(((b((f.fVar79) <= (5.0))) != 0) || ((b((f.fVar71) <= (3.5))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1b0))) <= (72.0))) != 0) || ((b(((b((f.dVar30) <= (DAT_0012eef8))) != 0) || ((b((readF32(f.param_1.plus(0x250))) <= (8.0))) != 0))) != 0))) != 0))) != 0) { return 3641 } else { return 3632 }
        case 3643: return 131
        case 3644: if ((b((0.3) < (f.dVar30))) != 0) { return 3643 } else { return 3642 }
        case 3645: if ((b((f.fVar67) <= (f.fVar34))) != 0) { return 3644 } else { return 3632 }
        case 3646: return 135
        case 3647: if ((b((1.0) < (f.fVar67))) != 0) { return 3646 } else { return 3645 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep114(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3648: if ((b((0xa1f) < (f.iVar5))) != 0) { return 130 } else { return 3631 }
        case 3649: return 134
        case 3650: return 135
        case 3651: if ((b((0.7) < (f.dVar30))) != 0) { return 3650 } else { return 3649 }
        case 3652: return 130
        case 3653: if ((b(((b(((b(((b((0x7df) < (f.iVar5))) != 0) || ((b((f.fVar79) <= (6.0))) != 0))) != 0) || ((b((f.fVar67) <= (f.fVar34))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x250))) <= (11.0))) != 0))) != 0) { return 3652 } else { return 3651 }
        case 3654: if ((b((f.iVar20) != (1))) != 0) { return 3653 } else { return 3648 }
        case 3655: return 134
        case 3656: if ((b(((b(((b(((b((7.1) < (f.dVar28))) != 0) && ((b((f.fVar71) < (4.5))) != 0))) != 0) && ((b(((b((3.5) < (f.fVar71))) != 0) && ((b(((b((DAT_0012ee88) < (f.dVar38))) != 0) && ((b((12.0) < (readF32(f.param_1.plus(0x250))))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.iVar5) < (0xc60))) != 0) && ((b((readF32(f.param_1.plus(0x1b0))) < (48.0))) != 0))) != 0))) != 0) { return 3655 } else { return 3654 }
        case 3657: f.fVar25 = f32(readF32(f.pjVar3)); return 3626
        case 3658: f.fVar42 = f32(((1.0) - (f32((f.fVar67) / (f.fVar76))))); return 3657
        case 3659: return 136
        case 3660: f.dVar30 = ((f.dVar30) * (-(1.5))); return 3659
        case 3661: if ((b(((b(((b((9.5) < (f.fVar72))) != 0) && ((b((f.fVar37) < (DAT_0012f070))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x28))) < (DAT_0012f070))) != 0) && ((b(((b((42.0) < (readF32(f.param_1.plus(0x1b0))))) != 0) && ((b((readF32(f.param_1.plus(0x188))) < (DAT_0012f070))) != 0))) != 0))) != 0))) != 0) { return 133 } else { return 134 }
        case 3662: if ((b(((b(((b(((b((f.dVar28) <= (5.1))) != 0) || ((b((3.5) <= (f.fVar71))) != 0))) != 0) || ((b(((b((f.dVar75) <= (DAT_0012f130))) != 0) || ((b(((b(((b((f.dVar38) <= (1.2))) != 0) || ((b((readF32(f.param_1.plus(0x250))) <= (12.0))) != 0))) != 0) || ((b((0x7df) < (f.iVar5))) != 0))) != 0))) != 0))) != 0) || ((b((60.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) { return 3656 } else { return 3661 }
        case 3663: return 137
        case 3664: f.dVar30 = ((f.dVar30) * (-(0.3))); return 3663
        case 3665: f.fVar42 = f32(readF32(f.pjVar3)); return 3664
        case 3666: if ((b(((b(((b((6.0) < (f.fVar79))) != 0) && ((b(((b(((b((f.fVar34) < (f.fVar67))) != 0) && ((b((f.dVar75) < (3.9))) != 0))) != 0) && ((b((3.0) < (f.fVar71))) != 0))) != 0))) != 0) && ((b(((b((1.5) < (f.fVar47))) != 0) && ((b((13.0) < (readF32(f.param_1.plus(0x250))))) != 0))) != 0))) != 0) { return 3665 } else { return 3662 }
        case 3667: f.fVar42 = f32(f32(((((((f.dVar30) / (f.fVar76))) + (1.0))) * (f.fVar42)))); return 3625
        case 3668: f.fVar42 = f32(readF32(f.pjVar3)); return 137
        case 3669: f.dVar30 = ((f.dVar30) * (-(0.5))); return 136
        case 3670: return 134
        case 3671: if ((b(((b(((b(((b((f.fVar34) < (f.fVar67))) != 0) && ((b((readF32(f.param_1.plus(0x298))) < (3.0))) != 0))) != 0) && ((b((f.fVar47) < (1.0))) != 0))) != 0) && ((b((42.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) { return 3670 } else { return 135 }
        case 3672: return 138
        case 3673: if ((b(((b(((b((DAT_0012f050) < (f.dVar75))) != 0) && ((b((DAT_0012ee90) < (f.dVar38))) != 0))) != 0) && ((b(((b(((b((6.5) < (readF32(f.param_1.plus(0x1fc))))) != 0) || ((b((6.5) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1b0))) < (60.0))) != 0))) != 0))) != 0) { return 3672 } else { return 3671 }
        case 3674: if ((b(((b((f.dVar28) <= (6.8))) != 0) || ((b(((b((f.dVar30) <= (0.3))) != 0) && ((b((f.fVar47) <= (1.5))) != 0))) != 0))) != 0) { return 3666 } else { return 3673 }
        case 3675: if ((b(((b((f.dVar38) <= (DAT_0012ee90))) != 0) || ((b(((b(((b(((b(((b((readF32(f.param_1.plus(0x1fc))) <= (7.5))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (7.5))) != 0))) != 0) || ((b((72.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) || ((b(((b((DAT_0012f060) <= (f.dVar75))) != 0) || ((b((f.dVar75) <= (DAT_0012f038))) != 0))) != 0))) != 0) || ((b((f.fVar72) <= (11.0))) != 0))) != 0))) != 0) { return 3674 } else { return 138 }
        case 3676: if ((b((0.6) < (f.dVar38))) != 0) { return 3624 } else { return 129 }
        case 3677: return 138
        case 3678: if ((b(((b(((b(((b(((b(((b((4.5) <= (f.fVar71))) != 0) && ((b((f.iVar20) != (0))) != 0))) != 0) && ((b((f.fVar67) <= (0.3))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Int32 in f.iVar5 = readI32(f.param_1.plus(0x24c)); return readI32(f.param_1.plus(0x24c)) })(); return b(((b((((f.param_14) &- (f.iVar5))) < (0x121))) != 0) || ((b((f.fVar67) <= (0.0))) != 0)) })()) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar30 = f.fVar67; return f.fVar67 })(); return b(((b((f.iVar5) < (0x480))) != 0) && ((b(((b((f.dVar30) < (0.35))) != 0) && ((b((1.5) < (f32((readF32(f.param_1.plus(0x250))) / (f.fVar72))))) != 0))) != 0)) })()) != 0))) != 0) || ((b(((b(((b((5.5) < (f.fVar79))) != 0) && ((b(((b(((b((3.9) < (f.dVar75))) != 0) && ((b((f.iVar20) == (1))) != 0))) != 0) && ((b((60.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0))) != 0) || ((b(((b(((b(((b(((b((f.fVar71) < (3.5))) != 0) && ((b((1.2) < (f.dVar38))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1b0))) < (48.0))) != 0) && ((b(((b((DAT_0012ee90) < (f.fVar37))) != 0) && ((b((DAT_0012ee90) < (readF32(f.param_1.plus(0x28))))) != 0))) != 0))) != 0))) != 0) && ((b((DAT_0012ee90) < (readF32(f.param_1.plus(0x188))))) != 0))) != 0) || ((b(((b(((b(((b(((b((0.7) < (f.dVar38))) != 0) && ((b((7.0) < (readF32(f.param_1.plus(0x1fc))))) != 0))) != 0) && ((b((7.0) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) && ((b(((b((f.fVar67) < (0.25))) != 0) && ((b((f.dVar75) < (2.4))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1b0))) < (72.0))) != 0))) != 0))) != 0))) != 0))) != 0) { return 3677 } else { return 3676 }
        case 3679: f.dVar28 = f.fVar79; return 3678
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep115(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3680: return 127
        case 3681: if ((b(((b((f.fVar79) < (5.0))) != 0) && ((b((readF32(f.param_1.plus(0x14))) < (2.8))) != 0))) != 0) { return 3680 } else { return 3679 }
        case 3682: return 128
        case 3683: f.fVar37 = f32(f32(((f.fVar42) * (DAT_0012ef70)))); return 3682
        case 3684: f.fVar42 = f32(f32((f32((f.fVar80) + (f.fVar42))) * (f.fVar34))); return 3683
        case 3685: f.fVar42 = f32(((f32((f.fVar42) + (f.param_4))) / (3.0))); return 3683
        case 3686: if ((b((f.fVar37) <= (f.param_4))) != 0) { return 3684 } else { return 3685 }
        case 3687: f.fVar42 = f32(f32((readF32(f.param_1.plus(0x298))) + (f.fVar37))); return 3686
        case 3688: if ((b((readF32(f.param_1.plus(0x298))) < (f.fVar37))) != 0) { return 3687 } else { return 3679 }
        case 3689: f.param_6 = f32(f.fVar37); return 3688
        case 3690: writeF32(f.param_1.plus(0x158), f32(f.fVar37)); return 3689
        case 3691: writeF32(f.param_1.plus(0x24), f32(f.fVar37)); return 3690
        case 3692: f.fVar37 = f32(((((f.fVar79) * (((11.0) - (f.fVar79))))) / (10.0))); return 3691
        case 3693: f.fVar37 = f32(f32((f.fVar80) * (f.fVar34))); return 3691
        case 3694: if ((b(((b(((b((f.param_14) < (7))) != 0) || ((b((f.fVar79) <= (7.0))) != 0))) != 0) || ((b((f.fVar80) <= (0.0))) != 0))) != 0) { return 3692 } else { return 3693 }
        case 3695: if ((b(((b(((b((f.fVar72) < (7.5))) != 0) && ((b((readF32(f.param_1.plus(0x254))) < (7.0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x250))) < (9.5))) != 0))) != 0) { return 3694 } else { return 3679 }
        case 3696: if ((b((f.fVar79) < (5.0))) != 0) { return 127 } else { return 3679 }
        case 3697: if ((b((2.8) <= (readF32(f.param_1.plus(0x27c))))) != 0) { return 3681 } else { return 3696 }
        case 3698: if ((f.bVar12) != 0) { return 3697 } else { return 3679 }
        case 3699: return 128
        case 3700: f.fVar37 = f32(f32((f32((f.fVar37) + (f.fVar42))) * (f.fVar34))); return 3699
        case 3701: if ((b((f.fVar42) < (f.fVar37))) != 0) { return 3700 } else { return 3679 }
        case 3702: f.param_6 = f32(f.fVar37); return 3701
        case 3703: writeF32(f.param_1.plus(0x158), f32(f.fVar37)); return 3702
        case 3704: writeF32(f.param_1.plus(0x24), f32(f.fVar37)); return 3703
        case 3705: f.fVar37 = f32(((((f.fVar79) * (((11.0) - (f.fVar79))))) / (10.0))); return 3704
        case 3706: f.param_6 = f32(f.fVar37); return 3679
        case 3707: writeF32(f.param_1.plus(0x158), f32(f.fVar37)); return 3706
        case 3708: writeF32(f.param_1.plus(0x24), f32(f.fVar37)); return 3707
        case 3709: f.fVar37 = f32(f32((f.fVar37) + (f.fVar34))); return 128
        case 3710: if ((b(((b((f.fVar42) < (2.5))) != 0) && ((b((9.0) < (readF32(f.param_1.plus(0x1fc))))) != 0))) != 0) { return 3709 } else { return 128 }
        case 3711: f.fVar37 = f32(f32((f32((f.fVar37) + (f.fVar42))) * (f.fVar34))); return 3710
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep116(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3712: f.fVar37 = f32(((f32((f32((f.fVar37) + (f.fVar42))) + (f.param_4))) / (3.0))); return 128
        case 3713: if ((b((f.fVar37) <= (f.param_4))) != 0) { return 3711 } else { return 3712 }
        case 3714: if ((b((f.fVar42) < (f.fVar37))) != 0) { return 3713 } else { return 3679 }
        case 3715: f.param_6 = f32(f.fVar37); return 3714
        case 3716: writeF32(f.param_1.plus(0x158), f32(f.fVar37)); return 3715
        case 3717: writeF32(f.param_1.plus(0x24), f32(f.fVar37)); return 3716
        case 3718: f.fVar37 = f32(f32((f.fVar80) * (f.fVar34))); return 3717
        case 3719: if ((b(((b(((b((f.param_14) < (7))) != 0) || ((b((f.fVar79) <= (6.0))) != 0))) != 0) || ((b((f.fVar80) <= (0.0))) != 0))) != 0) { return 3705 } else { return 3718 }
        case 3720: if ((b(((b(!((f.bVar14) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar42 = f32(readF32(f.param_1.plus(0x19c))); return f32(readF32(f.param_1.plus(0x19c))) })(); return b((3.0) <= (f.fVar42)) })()) != 0))) != 0) { return 3698 } else { return 3719 }
        case 3721: writeF32(f.pjVar2, f32(f.fVar42)); return 3720
        case 3722: writeF32(f.pjVar3, f32(f.fVar42)); return 3721
        case 3723: f.fVar34 = f32(0.5); return 3722
        case 3724: f.fVar42 = f32(f32(((((((((((f.fVar32) + (0.0))) * (DAT_0012f248))) + (((((f32((f32((f32((f32((f.fVar31) + (f.fVar34))) + (f.fVar42))) + (f.fVar70))) + (f.fVar25))) + (0.0))) * (DAT_0012f178))))) + (1.0))) * (readF32(f.pjVar3))))); return 3723
        case 3725: f.fVar25 = f32(f32(((1.0) / (((f.dVar28) + (1.0)))))); return 3724
        case 3726: writeI32(f.param_1.plus(0xc), 1); return 3725
        case 3727: f.iVar24 = 1; return 3726
        case 3728: f.dVar28 = Foundation.exp(((f.dVar30) + (DAT_0012f0a0))); return 3727
        case 3729: if ((b(((b(((b(((b((f.fVar40) < (2.5))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) < (7.0))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar25 = f32(0.0); return f32(0.0) })(); return b((13.0) < (f.fVar33)) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar25 = f32(f.fVar46); return f32(f.fVar46) })(); return b((1.0) < (f.fVar40)) })()) != 0))) != 0) { return 3728 } else { return 3724 }
        case 3730: f.fVar25 = f32(f.fVar46); return 3729
        case 3731: f.fVar46 = f32(0.0); return 3730
        case 3732: f.fVar25 = f32(f32(((1.0) / (((f.dVar28) + (1.0)))))); return 3724
        case 3733: writeI32(f.param_1.plus(0xc), 1); return 3732
        case 3734: f.iVar24 = 1; return 3733
        case 3735: f.dVar28 = Foundation.exp(((f.dVar30) + (-(4.5)))); return 3734
        case 3736: if ((b(((b(((b((2.8) <= (f.dVar30))) != 0) || ((b((7.5) <= (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) || ((b(((b(((b((8.0) <= (f.fVar33))) != 0) || ((b(((b((11.2) <= (f.dVar28))) != 0) || ((b((f.fVar40) <= (1.0))) != 0))) != 0))) != 0) && ((b(((b((1.5) <= (f.fVar25))) != 0) || ((b((13.0) <= (f.fVar33))) != 0))) != 0))) != 0))) != 0) { return 3731 } else { return 3735 }
        case 3737: f.dVar30 = f.fVar40; return 3736
        case 3738: f.fVar40 = f32(readF32(f.param_1.plus(0x19c))); return 3737
        case 3739: f.fVar25 = f32(((1.0) / (((f.fVar25) + (1.0))))); return 3724
        case 3740: writeI32(f.param_1.plus(0xc), 1); return 3739
        case 3741: f.iVar24 = 1; return 3740
        case 3742: f.fVar25 = f32(Foundation.exp(((f.fVar33) + (-(6.0))))); return 3741
        case 3743: if ((b((5.0) <= (f.fVar33))) != 0) { return 3738 } else { return 3742 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep117(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3744: f.fVar33 = f32(readF32(f.param_1.plus(0x250))); return 3743
        case 3745: f.fVar32 = f32(0.0); return 126
        case 3746: return 126
        case 3747: writeI32(f.param_1.plus(0xc), 1); return 3746
        case 3748: f.fVar32 = f32(((1.0) / (((f.fVar32) + (1.0))))); return 3747
        case 3749: f.iVar24 = 1; return 3748
        case 3750: f.fVar32 = f32(Foundation.exp(((12.0) - (f.param_10)))); return 3749
        case 3751: if ((b((f.fVar32) <= (readF32(f.param_1.plus(0x298))))) != 0) { return 3750 } else { return 125 }
        case 3752: f.fVar32 = f32(readF32(f.param_1.plus(0x19c))); return 3751
        case 3753: return 125
        case 3754: if ((b(((b((readF32(f.param_1.plus(0x250))) <= (15.0))) != 0) || ((b((readF32(f.param_1.plus(0x1fc))) <= (8.0))) != 0))) != 0) { return 3753 } else { return 3752 }
        case 3755: if ((b(((b(((b(!((f.bVar12) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar32 = f32(readF32(f.param_1.plus(0x19c))); return f32(readF32(f.param_1.plus(0x19c))) })(); return b((f.fVar32) <= (3.0)) })()) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1fc))) <= (9.0))) != 0))) != 0) { return 3754 } else { return 3751 }
        case 3756: if ((b((12.0) < (readF32(f.param_1.plus(0x10))))) != 0) { return 3755 } else { return 125 }
        case 3757: f.fVar70 = f32(0.0); return 3756
        case 3758: f.fVar32 = f32(0.0); return 126
        case 3759: f.fVar70 = f32(f32(((1.0) / (((f.dVar30) + (1.0)))))); return 3758
        case 3760: writeI32(f.param_1.plus(0xc), 1); return 3759
        case 3761: f.iVar24 = 1; return 3760
        case 3762: f.dVar30 = Foundation.exp(((f.dVar30) + (-(11.5)))); return 3761
        case 3763: if ((b(((b(((b((11.2) <= (f.dVar30))) != 0) || ((b((6.0) <= (readF32(f.param_1.plus(0x250))))) != 0))) != 0) || ((b((3.5) <= (readF32(f.param_1.plus(0x19c))))) != 0))) != 0) { return 3757 } else { return 3762 }
        case 3764: f.dVar30 = readF32(f.param_1.plus(0x10)); return 3763
        case 3765: writeI32(f.param_1.plus(0xc), 1); return 3764
        case 3766: f.fVar42 = f32(((f.fVar42) / (((f.fVar70) + (1.0))))); return 3765
        case 3767: f.iVar24 = 1; return 3766
        case 3768: f.fVar42 = f32(2.0); return 3767
        case 3769: f.fVar70 = f32(Foundation.exp(f.fVar42)); return 3768
        case 3770: f.fVar42 = f32(1.0); return 3767
        case 3771: f.fVar70 = f32(Foundation.exp(f.fVar42)); return 3770
        case 3772: if ((b(((b(((b((3.9) <= (f.fVar70))) != 0) || ((b((3.9) <= (f.fVar32))) != 0))) != 0) || ((b(((b((60.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) <= (9.0))) != 0))) != 0))) != 0) { return 3769 } else { return 3771 }
        case 3773: writeI32(f.param_1.plus(0xc), 1); return 3764
        case 3774: f.fVar42 = f32(((1.0) / (((f.fVar42) + (1.0))))); return 3773
        case 3775: f.iVar24 = 1; return 3774
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep118(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3776: f.fVar42 = f32(Foundation.exp(f.fVar42)); return 3775
        case 3777: if ((b((readF32(f.param_1.plus(0x250))) <= (13.0))) != 0) { return 3772 } else { return 3776 }
        case 3778: f.fVar42 = f32(f32((f.fVar70) - (f.fVar32))); return 3777
        case 3779: if ((b(((b(((b(((b(((f.bVar12) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar70 = f32(readF32(f.param_1.plus(0x298))); return f32(readF32(f.param_1.plus(0x298))) })(); return b((2.8) < (f.fVar70)) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar32 = f32(readF32(f.param_1.plus(0x19c))); return f32(readF32(f.param_1.plus(0x19c))) })(); return b((f.fVar70) < (((f.fVar32) + (-(0.3))))) })()) != 0))) != 0) && ((b(((b((4.5) < (f.fVar70))) != 0) || ((b((readF32(f.param_1.plus(0x250))) < (15.0))) != 0))) != 0))) != 0) && ((b(((b((f.dVar29) <= (5.8))) != 0) || ((b((9.0) <= (readF32(f.param_1.plus(0x254))))) != 0))) != 0))) != 0) { return 3778 } else { return 3764 }
        case 3780: f.fVar42 = f32(0.0); return 3779
        case 3781: return 124
        case 3782: f.fVar31 = f32(((1.0) / (((f.fVar42) + (1.0))))); return 3781
        case 3783: f.fVar42 = f32(Foundation.exp(f32((f.fVar42) - (readF32(f.param_1.plus(0x298)))))); return 3782
        case 3784: if ((b(((b(((b((DAT_0012ee78) < (f.fVar70))) != 0) && ((b((0x240) < (f.param_14))) != 0))) != 0) && ((b((0.3) < (f32((f.fVar70) / (f.fVar42))))) != 0))) != 0) { return 3783 } else { return 3780 }
        case 3785: f.fVar70 = f32(f32((readF32(f.param_1.plus(0x298))) - (f.fVar42))); return 3784
        case 3786: if ((b((f.fVar42) < (3.9))) != 0) { return 3785 } else { return 3780 }
        case 3787: f.fVar31 = f32(0.0); return 3786
        case 3788: f.fVar42 = f32(readF32(f.param_1.plus(0x19c))); return 3787
        case 3789: writeI32(f.param_1.plus(0xc), 1); return 3780
        case 3790: f.iVar24 = 1; return 3789
        case 3791: f.fVar31 = f32(f32(((1.0) / (((f.dVar30) + (1.0)))))); return 124
        case 3792: f.dVar30 = Foundation.exp(((f32((readF32(f.param_1.plus(0x254))) - (f.fVar80))) + (-(1.2)))); return 3791
        case 3793: if ((b(((b((f.param_14) < (0x241))) != 0) || ((b((1.0) <= (f32((readF32(f.param_1.plus(0x254))) - (f.fVar80))))) != 0))) != 0) { return 3788 } else { return 3792 }
        case 3794: f.iVar24 = 0; return 3793
        case 3795: writeI32(f.param_1.plus(0xc), 1); return 3793
        case 3796: f.fVar34 = f32(((1.0) / (((f.fVar42) + (1.0))))); return 3795
        case 3797: f.iVar24 = 1; return 3796
        case 3798: f.fVar42 = f32(Foundation.exp(((f.fVar25) + (-(2.0))))); return 3797
        case 3799: if ((b(((b(!((f.bVar12) != 0))) != 0) || ((b(((b(((b(((b((f.param_14) < (0x241))) != 0) || ((b(((b((0.7) <= (f.fVar70))) != 0) && ((b((0.7) <= (f.fVar31))) != 0))) != 0))) != 0) && ((b((1.5) <= (f.fVar25))) != 0))) != 0) || ((b(((b(((b((9.0) < (readF32(f.param_1.plus(0x250))))) != 0) && ((b((f.fVar42) < (14.0))) != 0))) != 0) && ((b((((f.bVar1) & b((7.5) < (readF32(f.param_1.plus(0x1fc)))))) != 0)) != 0))) != 0))) != 0))) != 0) { return 3794 } else { return 3798 }
        case 3800: f.fVar34 = f32(0.0); return 3799
        case 3801: if ((b(((b(uLt(((f.param_14) &- (0xc)), 0x354))) != 0) && ((b((f.iVar24) == (0))) != 0))) != 0) { return 3800 } else { return 3720 }
        case 3802: f.iVar24 = readI32(f.param_1.plus(0xc)); return 3801
        case 3803: writeF32(f.param_1.plus(0x250), f32(f32(((f.dVar41) + (0.6))))); return 3802
        case 3804: if ((b(((b(((0 &- (1))) < (f.param_14))) != 0) && ((b((readF32(f.param_1.plus(0x250))) < (((f.dVar41) + (0.6))))) != 0))) != 0) { return 3803 } else { return 3802 }
        case 3805: writeI32(f.pjVar4, 0); return 3804
        case 3806: f.iVar21 = 0; return 3805
        case 3807: if ((b(((b(((b((f.iVar5) == (0))) != 0) && ((b((f32((f.fVar80) + (f32((f32((readF32(f.param_1.plus(0x254))) - (f.fVar79))) - (f.fVar79))))) < (0.0))) != 0))) != 0) && ((b((11.0) < (readF32(f.param_1.plus(0x250))))) != 0))) != 0) { return 3806 } else { return 3804 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep119(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3808: if ((b((f.iVar21) == (1))) != 0) { return 121 } else { return 3804 }
        case 3809: return 122
        case 3810: if ((b((f.iVar21) == (2))) != 0) { return 3809 } else { return 120 }
        case 3811: f.iVar21 = 2; return 3804
        case 3812: return 123
        case 3813: if ((b(((b((1.5) < (f.fVar47))) != 0) && ((b((DAT_0012f030) < (f.dVar75))) != 0))) != 0) { return 3812 } else { return 3804 }
        case 3814: f.iVar21 = 2; return 3813
        case 3815: if ((b((readF32(f.param_1.plus(0x250))) <= (11.0))) != 0) { return 3811 } else { return 3814 }
        case 3816: f.iVar21 = 2; return 3804
        case 3817: if ((b((f.iVar5) == (0))) != 0) { return 3815 } else { return 3816 }
        case 3818: writeF32(f.pjVar2, f32(readF32(f.pjVar3))); return 3804
        case 3819: f.iVar21 = 1; return 3818
        case 3820: if ((b((f.iVar24) == (0))) != 0) { return 3819 } else { return 3804 }
        case 3821: writeI32(f.pjVar4, 1); return 3820
        case 3822: f.iVar21 = 1; return 3821
        case 3823: if ((b(((b((0.3) <= (f.fVar32))) != 0) || ((b((readF32(f.param_1.plus(0x250))) <= (11.0))) != 0))) != 0) { return 3817 } else { return 123 }
        case 3824: return 120
        case 3825: writeI32(f.pjVar4, 1); return 3824
        case 3826: f.iVar21 = 1; return 3825
        case 3827: if ((b(((b(((b((f.fVar32) < (f.fVar34))) != 0) && ((b((10.0) < (readF32(f.param_1.plus(0x250))))) != 0))) != 0) && ((b((f.iVar20) == (1))) != 0))) != 0) { return 3826 } else { return 3823 }
        case 3828: return 121
        case 3829: f.iVar21 = 1; return 3828
        case 3830: writeF32(f.pjVar2, f32(f32(((readF32(f.pjVar3)) * (DAT_0012ee70))))); return 3829
        case 3831: if ((b((readF32(f.pjVar3)) <= (readF32(f.pjVar2)))) != 0) { return 3830 } else { return 3829 }
        case 3832: return 120
        case 3833: if ((b((f.iVar20) != (0))) != 0) { return 3832 } else { return 3831 }
        case 3834: writeI32(f.pjVar4, 1); return 3833
        case 3835: f.iVar21 = 1; return 3834
        case 3836: if ((b(((b(((b(((b((f.fVar32) < (0.3))) != 0) && ((b((11.0) < (readF32(f.param_1.plus(0x250))))) != 0))) != 0) && ((b((DAT_0012f098) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) || ((b(((b(((b((f.iVar5) == (0))) != 0) && ((b((11.0) < (readF32(f.param_1.plus(0x250))))) != 0))) != 0) && ((b(((b((1.5) < (f.fVar47))) != 0) && ((b(((b((DAT_0012f030) < (f.dVar75))) != 0) && ((b((DAT_0012f048) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0))) != 0))) != 0) { return 3835 } else { return 3827 }
        case 3837: f.fVar32 = f32(f32((f.fVar80) + (f32((f32((readF32(f.param_1.plus(0x254))) - (f.fVar79))) - (f.fVar79))))); return 3836
        case 3838: writeF32(f.pjVar2, f32(f32(((readF32(f.pjVar3)) * (DAT_0012ee70))))); return 122
        case 3839: if ((b((f.iVar20) == (0))) != 0) { return 3838 } else { return 122 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep120(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3840: writeI32(f.pjVar4, 2); return 3839
        case 3841: if ((b(((b(((b(((b((f.param_14) < (0x5a1))) != 0) || ((b((1.5) <= (f.fVar37))) != 0))) != 0) || ((b((1.5) <= (readF32(f.param_1.plus(0x28))))) != 0))) != 0) || ((b((readF32(f.pjVar2)) < (readF32(f.pjVar3)))) != 0))) != 0) { return 3810 } else { return 3840 }
        case 3842: writeF32(f.pjVar2, f32(f32(((readF32(f.pjVar3)) * (f.dVar30))))); return 3841
        case 3843: writeI32(f.pjVar4, 2); return 3842
        case 3844: f.iVar21 = 2; return 3843
        case 3845: if ((b(((b(((b(((b(((b((13.0) < (f.fVar72))) != 0) && ((b((8.5) < (readF32(f.param_1.plus(0x1fc))))) != 0))) != 0) && ((b((8.5) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) && ((b(((b(((b((f.dVar29) < (DAT_0012f1d0))) != 0) && ((b((f.fVar71) < (3.0))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1b0))) < (48.0))) != 0) && ((b(((b((f.iVar20) == (0))) != 0) && ((b((readF32(f.param_1.plus(0x254))) < (10.5))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b((48.0) < (readF32(f.param_1.plus(0x2c))))) != 0) && ((b(((b((readF32(f.param_1.plus(0x298))) < (2.5))) != 0) && ((b((readF32(f.pjVar3)) <= (readF32(f.pjVar2)))) != 0))) != 0))) != 0))) != 0) { return 3844 } else { return 3841 }
        case 3846: f.dVar30 = DAT_0012ee70; return 3845
        case 3847: writeF32(f.pjVar2, f32(f32(((readF32(f.pjVar3)) * (DAT_0012ee70))))); return 3846
        case 3848: f.iVar21 = 2; return 3847
        case 3849: if ((b((f.iVar20) == (0))) != 0) { return 3848 } else { return 3846 }
        case 3850: writeI32(f.pjVar4, 2); return 3849
        case 3851: f.iVar21 = 2; return 3850
        case 3852: if ((b(((b(((b(((b(((b((11.0) < (f.fVar72))) != 0) && ((b((8.0) < (readF32(f.param_1.plus(0x1fc))))) != 0))) != 0) && ((b((8.0) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) && ((b(((b(((b((f.fVar80) < (5.0))) != 0) && ((b((f.dVar75) < (DAT_0012f068))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1b0))) < (48.0))) != 0) && ((b(((b((f.fVar37) < (DAT_0012f070))) != 0) && ((b((readF32(f.param_1.plus(0x28))) < (DAT_0012f070))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x188))) < (DAT_0012f070))) != 0) && ((b((readF32(f.pjVar3)) <= (readF32(f.pjVar2)))) != 0))) != 0))) != 0) { return 3851 } else { return 3846 }
        case 3853: f.fVar72 = f32(readF32(f.param_1.plus(0x174))); return 3852
        case 3854: writeF32(f.pjVar2, f32(f32(((readF32(f.pjVar3)) * (f.dVar30))))); return 3853
        case 3855: writeI32(f.pjVar4, 2); return 3854
        case 3856: f.iVar21 = 2; return 3855
        case 3857: if ((b(((b(((b(((b(((b(((b((f.dVar51) < (1.2))) != 0) && ((b((f.fVar80) < (5.0))) != 0))) != 0) && ((b((f32((readF32(f.param_1.plus(0x254))) - (f.fVar80))) < (2.5))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x298))) < (2.0))) != 0) && ((b((readF32(f.param_1.plus(0x1b0))) < (60.0))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1fc))) < (6.5))) != 0))) != 0) && ((b(((b((f.iVar20) == (0))) != 0) && ((b((readF32(f.pjVar3)) <= (readF32(f.pjVar2)))) != 0))) != 0))) != 0) { return 3856 } else { return 3853 }
        case 3858: f.dVar51 = f.fVar61; return 3857
        case 3859: f.dVar30 = DAT_0012ee70; return 3858
        case 3860: writeF32(f.pjVar2, f32(f32(((readF32(f.pjVar3)) * (DAT_0012ee70))))); return 3859
        case 3861: writeI32(f.pjVar4, 2); return 3860
        case 3862: f.iVar21 = 2; return 3861
        case 3863: writeI32(f.pjVar4, 1); return 3859
        case 3864: f.iVar21 = 1; return 3863
        case 3865: if ((b(((b((48.0) <= (readF32(f.param_1.plus(0x2c))))) != 0) || ((b(((b((54.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0) && ((b((f.dVar75) <= (3.9))) != 0))) != 0))) != 0) { return 3862 } else { return 3864 }
        case 3866: if ((b(((b(((b(((b((f.fVar61) < (1.0))) != 0) && ((b((5.0) < (f.fVar80))) != 0))) != 0) && ((b((f32((readF32(f.param_1.plus(0x254))) - (f.fVar80))) < (DAT_0012f070))) != 0))) != 0) && ((b(((b(((b((readF32(f.param_1.plus(0x298))) < (4.0))) != 0) && ((b((readF32(f.param_1.plus(0x1b0))) < (66.0))) != 0))) != 0) && ((b(((b((f.iVar20) == (0))) != 0) && ((b((10.0) < (readF32(f.param_1.plus(0x174))))) != 0))) != 0))) != 0))) != 0) { return 3865 } else { return 3859 }
        case 3867: writeF32(f.pjVar2, f32(f32(((readF32(f.pjVar3)) * (DAT_0012ee70))))); return 3866
        case 3868: f.iVar21 = 2; return 3867
        case 3869: if ((b(((b((readF32(f.param_1.plus(0x1b0))) <= (48.0))) != 0) || ((b((f.dVar38) <= (1.2))) != 0))) != 0) { return 3868 } else { return 3866 }
        case 3870: writeI32(f.pjVar4, 2); return 3869
        case 3871: f.iVar21 = 2; return 3870
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep121(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3872: if ((b(((b(((b(((b((5.5) < (f.fVar80))) != 0) && ((b((f.fVar61) < (1.5))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x298))) < (DAT_0012f030))) != 0))) != 0) && ((b(((b(((b((54.0) < (readF32(f.param_1.plus(0x1b0))))) != 0) && ((b((10.0) < (readF32(f.param_1.plus(0x174))))) != 0))) != 0) && ((b(((b((((f.fVar61) + (1.0))) < (f32((readF32(f.param_1.plus(0x254))) - (f.fVar79))))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) < (DAT_0012ef68))) != 0))) != 0))) != 0))) != 0) { return 3871 } else { return 3866 }
        case 3873: writeF32(f.pjVar2, f32(f32(((readF32(f.pjVar3)) * (DAT_0012ee70))))); return 3872
        case 3874: writeI32(f.pjVar4, 2); return 3873
        case 3875: f.iVar21 = 2; return 3874
        case 3876: if ((b(((b(((b((f.fVar61) < (1.0))) != 0) && ((b((readF32(f.param_1.plus(0x298))) < (DAT_0012f070))) != 0))) != 0) && ((b(((b(((b(((b((readF32(f.param_1.plus(0x2c))) < (48.0))) != 0) && ((b(((b((60.0) < (readF32(f.param_1.plus(0x1b0))))) != 0) && ((b((5.3) < (f.dVar29))) != 0))) != 0))) != 0) && ((b((f.fVar71) < (3.0))) != 0))) != 0) && ((b((f.iVar20) == (0))) != 0))) != 0))) != 0) { return 3875 } else { return 3872 }
        case 3877: f.dVar29 = f.fVar80; return 3876
        case 3878: writeF32(f.pjVar2, f32(f32(((readF32(f.pjVar3)) * (DAT_0012ee70))))); return 3877
        case 3879: f.iVar21 = 2; return 3878
        case 3880: if ((b((f.iVar20) == (0))) != 0) { return 3879 } else { return 3877 }
        case 3881: writeI32(f.pjVar4, 2); return 3880
        case 3882: f.iVar21 = 2; return 3881
        case 3883: if ((b(((b(((b((f.fVar61) < (2.0))) != 0) && ((b((5.5) < (f.fVar80))) != 0))) != 0) && ((b(((b((((f.fVar61) + (1.0))) < (f32((readF32(f.param_1.plus(0x254))) - (f.fVar79))))) != 0) && ((b(((b(((b(((b((readF32(f.param_1.plus(0x298))) < (3.3))) != 0) && ((b((readF32(f.param_1.plus(0x1b0))) < (54.0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1fc))) < (9.0))) != 0))) != 0) && ((b((f.dVar38) <= (DAT_0012ee88))) != 0))) != 0))) != 0))) != 0) { return 3882 } else { return 3877 }
        case 3884: f.fVar61 = f32(f32((f.fVar79) - (f.fVar80))); return 3883
        case 3885: f.fVar80 = f32(readF32(f.param_1.plus(600))); return 3884
        case 3886: f.iVar21 = 1; return 119
        case 3887: return 118
        case 3888: f.iVar21 = 1; return 3887
        case 3889: return 117
        case 3890: if ((b(((b((f.iVar20) != (1))) != 0) && ((b(((b(((b(((b(((b((readF32(f.param_1.plus(0x1fc))) < (9.0))) != 0) && ((b((f32((readF32(f.param_1.plus(0x1fc))) - (readF32(f.param_1.plus(0x1f8))))) < (1.5))) != 0))) != 0) && ((b((readF32(f.param_1.plus(600))) < (9.0))) != 0))) != 0) && ((b(((b((DAT_0012f1b0) <= (readF32(f.param_1.plus(0x270))))) != 0) || ((b((DAT_0012f1c0) <= (((readF32(f.param_1.plus(0x26c))) - (abs(readF32(f.param_1.plus(0x270)))))))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(600))) <= (5.8))) != 0))) != 0))) != 0) { return 3889 } else { return 3888 }
        case 3891: if ((b(((b(((b((DAT_0012eef8) < (f32((f.fVar71) - (readF32(f.param_1.plus(0x28))))))) != 0) && ((b((60.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1f8))) < (8.0))) != 0) && ((b(((b((DAT_0012f030) < (readF32(f.param_1.plus(0x178))))) != 0) && ((b((DAT_0012eef8) < (f32((readF32(f.param_1.plus(0x188))) - (readF32(f.param_1.plus(0x28))))))) != 0))) != 0))) != 0))) != 0) { return 3890 } else { return 3886 }
        case 3892: if ((b(((b(((b((0) < (f.iVar19))) != 0) && ((b((0x240) < (((f.param_14) &- (f.iVar19))))) != 0))) != 0) && ((b((f.fVar34) < (f.fVar67))) != 0))) != 0) { return 3891 } else { return 119 }
        case 3893: f.iVar21 = 1; return 3892
        case 3894: writeI32(f.pjVar4, 1); return 114
        case 3895: return 117
        case 3896: if ((b(((b(((b((DAT_0012f188) < (f.dVar30))) != 0) || ((b((f32((readF32(f.param_1.plus(0x178))) - (f.fVar71))) < (0.3))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(600))) < (DAT_0012f1d0))) != 0) && ((b(((b((f.fVar72) <= (9.0))) != 0) || ((b((readF32(f.param_1.plus(0x1fc))) <= (9.0))) != 0))) != 0))) != 0))) != 0) { return 3895 } else { return 113 }
        case 3897: return 118
        case 3898: writeF32(f.pjVar2, f32(f32(((readF32(f.pjVar3)) * (DAT_0012ee70))))); return 3897
        case 3899: f.iVar21 = 2; return 3898
        case 3900: return 117
        case 3901: if ((b(((b(((b((4.3) < (f.dVar29))) != 0) && ((b((readF32(f.param_1.plus(0x254))) < (6.5))) != 0))) != 0) || ((b((f32((f32((readF32(f.param_1.plus(0x254))) - (f32((f.fVar79) + (f.fVar79))))) - (f.fVar61))) < (DAT_0012f010))) != 0))) != 0) { return 3900 } else { return 3899 }
        case 3902: return 113
        case 3903: if ((b(((b(((b(((b((f.dVar36) < (DAT_0012f028))) != 0) || ((b(((b(((b((f.dVar51) < (DAT_0012f238))) != 0) && ((b((f.dVar30) < (DAT_0012f240))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x174))) < (9.5))) != 0))) != 0))) != 0) || ((b(((b(((b((DAT_0012ee80) < (f.dVar38))) != 0) && ((b((DAT_0012f030) < (f.dVar75))) != 0))) != 0) && ((b((f.dVar75) < (DAT_0012f048))) != 0))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1b0))) < (60.0))) != 0) && ((b(((b(((b((3.9) < (f.dVar75))) != 0) && ((b((DAT_0012f150) < (f.dVar29))) != 0))) != 0) || ((b(((b((3.0) < (f.fVar71))) != 0) && ((b((f.dVar75) < (3.9))) != 0))) != 0))) != 0))) != 0))) != 0) { return 3902 } else { return 3901 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep122(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3904: return 113
        case 3905: return 100
        case 3906: if ((b(((b((f.fVar61) <= (6.0))) != 0) && ((b((8.0) <= (readF32(f.param_1.plus(0x174))))) != 0))) != 0) { return 3905 } else { return 3904 }
        case 3907: return 109
        case 3908: if ((b(((b((DAT_0012f230) <= (f.dVar51))) != 0) || ((b((f.dVar36) <= (DAT_0012f1c0))) != 0))) != 0) { return 3907 } else { return 3906 }
        case 3909: if ((b(((b(((b((0.3) <= (f.dVar51))) != 0) && ((b((f.dVar36) <= (DAT_0012f1c0))) != 0))) != 0) || ((b((6.0) <= (f.fVar61))) != 0))) != 0) { return 3908 } else { return 3904 }
        case 3910: if ((b(((b(((b((f.dVar38) <= (DAT_0012ef60))) != 0) || ((b((5.8) <= (f.dVar29))) != 0))) != 0) || ((b((84.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) { return 3909 } else { return 3903 }
        case 3911: return 113
        case 3912: if ((b(((b((f.dVar36) < (DAT_0012f228))) != 0) && ((b(((b(((b((DAT_0012f1b8) < (f.dVar51))) != 0) && ((b((6.5) < (f.fVar72))) != 0))) != 0) && ((b((f.fVar61) < (4.5))) != 0))) != 0))) != 0) { return 3911 } else { return 3910 }
        case 3913: return 115
        case 3914: if ((b(((b((5.3) < (f.dVar29))) != 0) && ((b((readF32(f.param_1.plus(0x254))) < (7.5))) != 0))) != 0) { return 3913 } else { return 3912 }
        case 3915: f.dVar29 = f.fVar61; return 3914
        case 3916: f.fVar61 = f32(readF32(f.param_1.plus(600))); return 3915
        case 3917: return 114
        case 3918: f.iVar19 = readI32(f.param_1.plus(0x24c)); return 3917
        case 3919: return 119
        case 3920: if ((b((f.iVar21) != (1))) != 0) { return 3919 } else { return 3918 }
        case 3921: return 113
        case 3922: if ((b((DAT_0012f1b0) < (f.dVar30))) != 0) { return 3921 } else { return 109 }
        case 3923: f.fVar42 = f32(f.param_12); return 3922
        case 3924: return 109
        case 3925: if ((b((DAT_0012f200) <= (f.dVar51))) != 0) { return 3924 } else { return 108 }
        case 3926: f.fVar42 = f32(f.param_12); return 3925
        case 3927: return 112
        case 3928: writeI32(f.pjVar4, 1); return 3927
        case 3929: return 103
        case 3930: writeI32(f.pjVar4, 2); return 3929
        case 3931: writeF32(f.pjVar2, f32(f32(((f.fVar61) * (f.dVar29))))); return 3930
        case 3932: f.dVar29 = DAT_0012ee70; return 3931
        case 3933: f.fVar61 = f32(readF32(f.pjVar3)); return 3932
        case 3934: return 102
        case 3935: if ((b(((b(((b((3.5) <= (f.fVar32))) != 0) || ((b((6.0) <= (readF32(f.param_1.plus(0x1fc))))) != 0))) != 0) || ((b((8.0) <= (readF32(f.param_1.plus(0x250))))) != 0))) != 0) { return 3934 } else { return 3933 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep123(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3936: f.dVar29 = 0.95; return 3931
        case 3937: f.fVar61 = f32(readF32(f.pjVar3)); return 3936
        case 3938: if ((b(((b((5.0) <= (f.fVar32))) != 0) || ((b((readF32(f.param_1.plus(0x250))) <= (10.0))) != 0))) != 0) { return 3935 } else { return 3937 }
        case 3939: if ((b(((b((-(0.35)) <= (f.dVar30))) != 0) && ((b((f.fVar32) <= (6.0))) != 0))) != 0) { return 3938 } else { return 3928 }
        case 3940: return 113
        case 3941: if ((b(((b((f.iVar20) == (1))) != 0) || ((b(((b(((b((DAT_0012f208) < (f.dVar28))) != 0) && ((b((8.0) < (f.fVar79))) != 0))) != 0) && ((b((f.dVar39) < (DAT_0012ef70))) != 0))) != 0))) != 0) { return 3940 } else { return 3939 }
        case 3942: f.fVar42 = f32(f.param_12); return 3941
        case 3943: return 105
        case 3944: if ((b(((b((f.dVar39) <= (0.3))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (48.0))) != 0))) != 0) { return 3943 } else { return 3942 }
        case 3945: f.bVar13 = b((1) != 0); return 3944
        case 3946: return 109
        case 3947: return 113
        case 3948: if ((b(((b((0x240) < (f.param_14))) != 0) && ((b(((b(((b(((b((f.fVar32) < (5.5))) != 0) && ((b((10.0) < (f.fVar48))) != 0))) != 0) && ((b((f.dVar36) < (DAT_0012ef88))) != 0))) != 0) && ((b((84.0) < (readF32(f.param_1.plus(0x2c))))) != 0))) != 0))) != 0) { return 3947 } else { return 3946 }
        case 3949: return 100
        case 3950: if ((b(((b((f.dVar51) < (DAT_0012f190))) != 0) && ((b(((b(((b((DAT_0012f1f8) < (f.dVar30))) != 0) && ((b((f.fVar40) < (DAT_0012f178))) != 0))) != 0) && ((b((f.fVar32) < (6.0))) != 0))) != 0))) != 0) { return 3949 } else { return 3946 }
        case 3951: return 113
        case 3952: if ((b(((b((f.dVar51) < (DAT_0012f190))) != 0) && ((b((DAT_0012f188) < (f.dVar30))) != 0))) != 0) { return 3951 } else { return 3950 }
        case 3953: if ((b(((b(((b(((b((4.1) <= (f.dVar45))) != 0) || ((b((DAT_0012f080) <= (f.dVar75))) != 0))) != 0) || ((b((f.fVar46) <= (DAT_0012ee78))) != 0))) != 0) && ((b(((b(((b((readF32(f.param_1.plus(0x1b0))) <= (66.0))) != 0) || ((b((DAT_0012f048) <= (f.dVar75))) != 0))) != 0) || ((b(((b((f.fVar72) <= (7.0))) != 0) && ((b((f32((readF32(f.param_1.plus(0x178))) - (f.fVar71))) <= (DAT_0012f040))) != 0))) != 0))) != 0))) != 0) { return 3952 } else { return 3946 }
        case 3954: if ((b(((b((5.0) <= (f.fVar32))) != 0) || ((b(((b((f.param_14) < (0x241))) != 0) || ((b((f.fVar48) <= (7.0))) != 0))) != 0))) != 0) { return 3948 } else { return 3953 }
        case 3955: return 104
        case 3956: return 111
        case 3957: if ((b(((b(((b(((b((84.0) < (f.fVar61))) != 0) && ((b(((b((DAT_0012ee70) < (f.fVar46))) != 0) || ((b((DAT_0012ef70) < (f32((f.fVar72) - (readF32(f.param_1.plus(0x1fc))))))) != 0))) != 0))) != 0) && ((b((f.dVar75) < (3.9))) != 0))) != 0) || ((b((0) < (f.iVar20))) != 0))) != 0) { return 3956 } else { return 3955 }
        case 3958: if ((b(((b(((b(((b(((b((108.0) < (f.fVar61))) != 0) || ((b(((b((72.0) < (f.fVar61))) != 0) && ((b(((f.bVar13) != 0) || ((b((readF32(f.param_1.plus(0x1fc))) < (7.0))) != 0))) != 0))) != 0))) != 0) && ((b((7.5) < (f.fVar48))) != 0))) != 0) && ((b(((b(((b((f.fVar48) < (10.0))) != 0) && ((b((4.5) < (f.fVar32))) != 0))) != 0) && ((b((f.dVar45) < (DAT_0012f150))) != 0))) != 0))) != 0) && ((b(((b((f.fVar47) < (2.0))) != 0) && ((b((f.fVar46) < (1.5))) != 0))) != 0))) != 0) { return 3957 } else { return 3954 }
        case 3959: f.fVar61 = f32(readF32(f.param_1.plus(0x2c))); return 3958
        case 3960: if ((b((0x240) < (f.param_14))) != 0) { return 3959 } else { return 3946 }
        case 3961: f.fVar42 = f32(f.param_12); return 3960
        case 3962: return 106
        case 3963: if ((b(((b(((b(((b((0.3) < (f.dVar39))) != 0) && ((b((0) < (f.iVar19))) != 0))) != 0) && ((b((f.fVar32) < (4.5))) != 0))) != 0) && ((b((7.0) < (f.fVar48))) != 0))) != 0) { return 3962 } else { return 107 }
        case 3964: return 109
        case 3965: return 108
        case 3966: if ((b((f.dVar51) < (DAT_0012f200))) != 0) { return 3965 } else { return 3964 }
        case 3967: return 113
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep124(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 3968: return 100
        case 3969: if ((b(((b(((b((f.dVar51) <= (DAT_0012f200))) != 0) && ((b((f.iVar20) == (0))) != 0))) != 0) || ((b(((b((DAT_0012f1b0) <= (f.dVar30))) != 0) && ((b((f.fVar32) < (6.0))) != 0))) != 0))) != 0) { return 3968 } else { return 3967 }
        case 3970: if ((b((54.0) < (readF32(f.param_1.plus(0x1b0))))) != 0) { return 3969 } else { return 3966 }
        case 3971: if ((b((4.3) <= (f.dVar45))) != 0) { return 3970 } else { return 3964 }
        case 3972: f.fVar42 = f32(f.param_12); return 3971
        case 3973: if ((b(((b((0) < (f.iVar19))) != 0) && ((b((0.3) < (f.dVar39))) != 0))) != 0) { return 106 } else { return 107 }
        case 3974: if ((b(((b((5.1) <= (f.dVar45))) != 0) || ((b((f.fVar48) <= (6.5))) != 0))) != 0) { return 3963 } else { return 3973 }
        case 3975: f.bVar13 = b((1) != 0); return 105
        case 3976: if ((b((f.fVar42) <= (DAT_0012ee90))) != 0) { return 3975 } else { return 3945 }
        case 3977: if ((b(((b(((b((f.dVar39) <= (0.3))) != 0) || ((b((f.dVar75) <= (DAT_0012f060))) != 0))) != 0) || ((b(((b((f.fVar33) <= (0.3))) != 0) || ((b((f32((readF32(f.param_1.plus(0x188))) - (f.fVar80))) <= (0.3))) != 0))) != 0))) != 0) { return 3976 } else { return 3926 }
        case 3978: return 111
        case 3979: return 102
        case 3980: if ((b(((b((f.dVar51) < (DAT_0012f200))) != 0) && ((b((DAT_0012f1b0) < (f.dVar30))) != 0))) != 0) { return 3979 } else { return 3978 }
        case 3981: return 111
        case 3982: if ((b((f.iVar20) == (1))) != 0) { return 3981 } else { return 104 }
        case 3983: if ((b(((b(((b(((b((f.fVar71) < (3.5))) != 0) && ((b((DAT_0012f018) < (f.dVar39))) != 0))) != 0) && ((b(((b((f.fVar72) < (8.0))) != 0) && ((b(((b(((b((60.0) < (readF32(f.param_1.plus(0x1b0))))) != 0) && ((b((f.fVar32) < (5.0))) != 0))) != 0) && ((b((DAT_0012f030) < (readF32(f.param_1.plus(0x178))))) != 0))) != 0))) != 0))) != 0) && ((b((f.fVar61) < (readF32(f.param_1.plus(0x240))))) != 0))) != 0) { return 3982 } else { return 3977 }
        case 3984: f.fVar42 = f32(f.param_12); return 3917
        case 3985: f.fVar34 = f32(0.5); return 3984
        case 3986: writeI32(f.pjVar4, 1); return 112
        case 3987: return 110
        case 3988: if ((b(((b((DAT_0012f210) < (f.dVar30))) != 0) && ((b((f.fVar40) < (DAT_0012f178))) != 0))) != 0) { return 3987 } else { return 111 }
        case 3989: return 102
        case 3990: if ((b((f.fVar32) < (6.0))) != 0) { return 3989 } else { return 111 }
        case 3991: if ((b((DAT_0012f210) < (f.dVar30))) != 0) { return 110 } else { return 111 }
        case 3992: if ((b((f.dVar30) <= (-(0.3)))) != 0) { return 3988 } else { return 3991 }
        case 3993: if ((b(((b((f.dVar51) < (0.3))) != 0) && ((b((f.dVar36) < (DAT_0012f1e0))) != 0))) != 0) { return 3992 } else { return 111 }
        case 3994: return 102
        case 3995: if ((b((f.dVar38) <= (DAT_0012f040))) != 0) { return 3994 } else { return 111 }
        case 3996: if ((b(((b(((b((f.dVar30) < (-(0.3)))) != 0) || ((b((0.3) < (f.dVar51))) != 0))) != 0) || ((b((f.iVar20) == (1))) != 0))) != 0) { return 3993 } else { return 3995 }
        case 3997: if ((b(((b(((b(((b((f.fVar33) <= (0.0))) != 0) || ((b((f.dVar39) <= (DAT_0012eef8))) != 0))) != 0) || ((b((8.0) <= (f.fVar72))) != 0))) != 0) || ((b(((b(((b((readF32(f.param_1.plus(0x1b0))) <= (54.0))) != 0) || ((b((readF32(f.param_1.plus(0x178))) <= (DAT_0012f030))) != 0))) != 0) || ((b((f32((readF32(f.param_1.plus(0x188))) - (f.fVar80))) <= (DAT_0012f018))) != 0))) != 0))) != 0) { return 3983 } else { return 3996 }
        case 3998: return 105
        case 3999: f.bVar13 = b((0) != 0); return 3998
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep125(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4000: if ((b((f.iVar19) < (1))) != 0) { return 3999 } else { return 3997 }
        case 4001: return 119
        case 4002: f.fVar42 = f32(f.param_12); return 4001
        case 4003: f.fVar34 = f32(0.5); return 4002
        case 4004: f.iVar21 = 2; return 4003
        case 4005: writeI32(f.pjVar4, 2); return 103
        case 4006: return 111
        case 4007: if ((b(((b((6.0) < (f.fVar32))) != 0) || ((b((f.iVar20) == (1))) != 0))) != 0) { return 4006 } else { return 102 }
        case 4008: if ((b(((b(((b(((b(((b(((b(((b((0.15) < (f.fVar33))) != 0) && ((b((f.dVar29) < (8.1))) != 0))) != 0) && ((b((0.15) < (f32((f.fVar71) - (readF32(f.param_1.plus(0x188))))))) != 0))) != 0) && ((b(((b((DAT_0012f030) < (f.dVar75))) != 0) && ((b((readF32(f.param_1.plus(0x1fc))) < (8.5))) != 0))) != 0))) != 0) && ((b((0.15) < (f32((readF32(f.param_1.plus(0x188))) - (f.fVar80))))) != 0))) != 0) && ((b(((b((0.3) < (f.dVar39))) != 0) && ((b((0) < (f.iVar19))) != 0))) != 0))) != 0) && ((b((48.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) { return 4007 } else { return 4000 }
        case 4009: f.fVar33 = f32(f32((f.fVar71) - (f.fVar80))); return 4008
        case 4010: return 107
        case 4011: f.bVar13 = b((0) != 0); return 4010
        case 4012: if ((b((f.iVar7) < (0x241))) != 0) { return 4011 } else { return 4009 }
        case 4013: return 113
        case 4014: return 117
        case 4015: if ((b(((b(((b((f.dVar51) < (0.3))) != 0) && ((b((DAT_0012f138) < (f.dVar30))) != 0))) != 0) && ((b(((b((f.fVar40) < (DAT_0012f1a0))) != 0) && ((b(((b((f.fVar32) < (9.0))) != 0) && ((b((readF32(f.param_1.plus(0x1fc))) < (9.0))) != 0))) != 0))) != 0))) != 0) { return 4014 } else { return 4013 }
        case 4016: f.fVar42 = f32(f.param_12); return 4015
        case 4017: return 100
        case 4018: if ((b(((b(((b((f.dVar30) <= (0.3))) != 0) || ((b((DAT_0012f220) <= (f.fVar40))) != 0))) != 0) && ((b((f.dVar45) <= (DAT_0012f1d0))) != 0))) != 0) { return 4017 } else { return 4013 }
        case 4019: return 109
        case 4020: if ((b(((b((DAT_0012f218) < (f.dVar51))) != 0) && ((b((f.dVar30) < (DAT_0012f210))) != 0))) != 0) { return 4019 } else { return 4018 }
        case 4021: if ((b(((b((f.iVar20) != (1))) != 0) && ((b((f32((readF32(f.param_1.plus(0x1fc))) - (f.fVar72))) <= (1.2))) != 0))) != 0) { return 4020 } else { return 4013 }
        case 4022: f.fVar42 = f32(f.param_12); return 4021
        case 4023: if ((b(((b((f.iVar7) < (0x241))) != 0) || ((b(((b(((b((8.0) <= (f.fVar32))) != 0) || ((b((f.param_14) < (0x241))) != 0))) != 0) || ((b((f.fVar42) <= (2.0))) != 0))) != 0))) != 0) { return 4016 } else { return 4022 }
        case 4024: if ((b(((b(((b((0x240) < (f.iVar7))) != 0) && ((b((DAT_0012ef70) < (f.dVar39))) != 0))) != 0) || ((b(((b((0x240) < (f.param_14))) != 0) && ((b((f.fVar42) < (-(2.0)))) != 0))) != 0))) != 0) { return 4023 } else { return 4012 }
        case 4025: return 113
        case 4026: return 109
        case 4027: if ((b((f.dVar30) < (-(0.35)))) != 0) { return 4026 } else { return 4025 }
        case 4028: f.fVar42 = f32(f.param_12); return 4027
        case 4029: return 117
        case 4030: if ((b(((b((f32((readF32(f.param_1.plus(0x1fc))) - (f.fVar72))) <= (DAT_0012ef70))) != 0) && ((b((DAT_0012f1f8) <= (f.dVar30))) != 0))) != 0) { return 4029 } else { return 4025 }
        case 4031: f.fVar42 = f32(f.param_12); return 4030
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep126(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4032: if ((b(((b(((b((DAT_0012f1a8) <= (f.fVar40))) != 0) && ((b(((b((0.3) <= (f.dVar51))) != 0) && ((b(((b((5.5) <= (f.fVar32))) != 0) || ((b((f.fVar48) <= (9.2))) != 0))) != 0))) != 0))) != 0) || ((b((f.dVar30) <= (-(0.35)))) != 0))) != 0) { return 4028 } else { return 4031 }
        case 4033: if ((b(((b(((b(((b((f.dVar51) < (0.35))) != 0) && ((b((0x7e0) < (f.param_14))) != 0))) != 0) && ((b((0x120) < (f.iVar7))) != 0))) != 0) && ((b(((b((0.15) < (f.dVar39))) != 0) && ((b((f.fVar40) < (DAT_0012f178))) != 0))) != 0))) != 0) { return 4032 } else { return 4024 }
        case 4034: f.fVar40 = f32(f32((f.fVar40) + (f.fVar33))); return 4033
        case 4035: return 117
        case 4036: return 113
        case 4037: if ((b(((b((10.0) < (f.fVar48))) != 0) || ((b(((b(((b((f.iVar20) != (0))) != 0) || ((b((f.dVar30) <= (DAT_0012f1f8))) != 0))) != 0) || ((b((6.0) <= (f.fVar32))) != 0))) != 0))) != 0) { return 4036 } else { return 4035 }
        case 4038: f.fVar42 = f32(f.param_12); return 4037
        case 4039: return 109
        case 4040: if ((b(((b((0.3) <= (f.dVar51))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar42 = f32(f.param_12); return f32(f.param_12) })(); return b((f.dVar30) <= (-(0.3))) })()) != 0))) != 0) { return 4039 } else { return 4038 }
        case 4041: if ((b(((b((2.4) < (f.fVar42))) != 0) && ((b(((b(((b((readF32(f.param_1.plus(0x1fc))) < (9.0))) != 0) && ((b((f.fVar72) < (8.5))) != 0))) != 0) && ((b((DAT_0012ef60) < (f32((f.fVar79) - (f.fVar32))))) != 0))) != 0))) != 0) { return 4040 } else { return 4034 }
        case 4042: f.fVar42 = f32(f32((f32((f.fVar48) - (f.fVar79))) / (f32((f.fVar79) - (f.fVar32))))); return 4041
        case 4043: f.fVar48 = f32(readF32(f.param_1.plus(0x254))); return 4042
        case 4044: return 109
        case 4045: if ((b(((b(((b(((b((f.dVar45) < (4.8))) != 0) && ((b((f.fVar71) < (3.5))) != 0))) != 0) && ((b((1.2) < (f.fVar46))) != 0))) != 0) && ((b(((b((8.5) < (f.fVar72))) != 0) && ((b((6.5) < (readF32(f.param_1.plus(0x254))))) != 0))) != 0))) != 0) { return 4044 } else { return 4043 }
        case 4046: f.fVar46 = f32(f32((f.fVar32) - (f.fVar71))); return 4045
        case 4047: f.dVar45 = f.fVar32; return 4046
        case 4048: f.fVar32 = f32(readF32(f.param_1.plus(600))); return 4047
        case 4049: return 113
        case 4050: if ((b(((b((0x240) < (f.iVar7))) != 0) && ((b(((b(((b(((b((0.15) < (f.dVar39))) != 0) && ((b((-(0.3)) < (f.dVar30))) != 0))) != 0) && ((b((f.iVar21) == (0))) != 0))) != 0) && ((b((f.fVar61) < (readF32(f.param_1.plus(0x240))))) != 0))) != 0))) != 0) { return 4049 } else { return 4048 }
        case 4051: f.dVar39 = f.fVar67; return 4050
        case 4052: f.iVar7 = ((f.param_14) &- (f.iVar19)); return 4051
        case 4053: if ((b(((b((f32((f.fVar40) - (f.fVar32))) <= (0.0))) != 0) || ((b((0.3) <= (f.fVar32))) != 0))) != 0) { return 4052 } else { return 3916 }
        case 4054: return 113
        case 4055: return 100
        case 4056: if ((b(((b(((b((DAT_0012f1b0) < (f.dVar30))) != 0) || ((b((f32((readF32(f.param_1.plus(0x178))) - (f.fVar71))) < (0.3))) != 0))) != 0) && ((b((readF32(f.param_1.plus(600))) < (DAT_0012f1d0))) != 0))) != 0) { return 4055 } else { return 4054 }
        case 4057: if ((b(((b((f.dVar51) < (DAT_0012f1c8))) != 0) && ((b(((b((DAT_0012f1f0) < (f32((f.fVar32) - (f.fVar40))))) != 0) && ((b((DAT_0012f108) < (f.dVar30))) != 0))) != 0))) != 0) { return 4056 } else { return 4053 }
        case 4058: if ((b(((b((f.dVar51) <= (DAT_0012f1c8))) != 0) || ((b((f.dVar36) <= (DAT_0012f1e8))) != 0))) != 0) { return 4057 } else { return 3896 }
        case 4059: f.dVar30 = f.fVar33; return 4058
        case 4060: f.dVar36 = f32((f.fVar40) - (f.fVar32)); return 4059
        case 4061: f.dVar51 = f.fVar40; return 4060
        case 4062: f.fVar32 = f32(abs(f.fVar33)); return 4061
        case 4063: f.fVar40 = f32(readF32(f.param_1.plus(0x26c))); return 4062
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep127(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4064: f.fVar33 = f32(readF32(f.param_1.plus(0x270))); return 4063
        case 4065: return 101
        case 4066: if ((b(((b((f.dVar29) < (7.8))) != 0) && ((b(((b(((b((5.5) < (f.fVar71))) != 0) && ((b((f.fVar72) < (7.5))) != 0))) != 0) && ((b((48.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0))) != 0) { return 4065 } else { return 4064 }
        case 4067: return 109
        case 4068: return 100
        case 4069: return 113
        case 4070: if ((b(((b(((b(((b((6.0) <= (f.fVar61))) != 0) || ((b((readF32(f.param_1.plus(0x270))) <= (-(0.3)))) != 0))) != 0) || ((b((0.3) <= (readF32(f.param_1.plus(0x26c))))) != 0))) != 0) || ((b((DAT_0012f1e0) <= (((readF32(f.param_1.plus(0x26c))) - (abs(readF32(f.param_1.plus(0x270)))))))) != 0))) != 0) { return 4069 } else { return 4068 }
        case 4071: if ((b(((b((f.fVar61) <= (5.0))) != 0) || ((b((2.0) <= (f32((readF32(f.param_1.plus(0x254))) - (f.fVar61))))) != 0))) != 0) { return 4070 } else { return 4067 }
        case 4072: f.fVar61 = f32(readF32(f.param_1.plus(600))); return 4071
        case 4073: if ((b(((b((readF32(f.param_1.plus(0x1fc))) < (7.8))) != 0) && ((b((f.fVar47) < (1.0))) != 0))) != 0) { return 4072 } else { return 4064 }
        case 4074: if ((b((f.dVar29) < (7.8))) != 0) { return 101 } else { return 4064 }
        case 4075: if ((b(((b((f.fVar67) <= (0.25))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (60.0))) != 0))) != 0) { return 4066 } else { return 4074 }
        case 4076: if ((b(((b(((b((1.0) < (f.fVar61))) != 0) && ((b((0x480) < (f.param_14))) != 0))) != 0) && ((b((f.fVar61) < (((readF32(f.param_1.plus(0x240))) + (-(0.3)))))) != 0))) != 0) { return 4075 } else { return 4064 }
        case 4077: return 109
        case 4078: if ((b(((b(((b((DAT_0012f0b0) < (f.dVar29))) != 0) && ((b((f.fVar71) < (3.5))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x2c))) < (72.0))) != 0) && ((b((f32((f.fVar72) - (readF32(f.param_1.plus(0x1fc))))) < (1.0))) != 0))) != 0))) != 0) { return 4077 } else { return 4076 }
        case 4079: f.dVar29 = f.fVar72; return 4078
        case 4080: f.fVar72 = f32(readF32(f.param_1.plus(0x1f8))); return 4079
        case 4081: return 113
        case 4082: if ((b(((b(((b((f.fVar37) < (f.fVar80))) != 0) && ((b((f.fVar80) < (readF32(f.param_1.plus(0x188))))) != 0))) != 0) || ((b((f32((f.fVar37) / (f.fVar71))) < (0.6))) != 0))) != 0) { return 4081 } else { return 4080 }
        case 4083: f.fVar80 = f32(readF32(f.param_1.plus(0x28))); return 4082
        case 4084: writeI32(f.pjVar4, f.iVar21); return 119
        case 4085: f.iVar21 = 2; return 118
        case 4086: writeF32(f.pjVar2, f32(((readF32(f.pjVar3)) * (0.95)))); return 117
        case 4087: if ((b((readF32(f.pjVar2)) == (readF32(f.pjVar3)))) != 0) { return 4086 } else { return 117 }
        case 4088: return 113
        case 4089: if ((b(((b(((b((7.0) < (f.fVar61))) != 0) && ((b((f.fVar71) < (3.0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x174))) < (12.0))) != 0))) != 0) { return 4088 } else { return 4087 }
        case 4090: f.fVar61 = f32(readF32(f.param_1.plus(0x1f8))); return 116
        case 4091: return 113
        case 4092: if ((b((3.5) < (f.fVar47))) != 0) { return 4091 } else { return 4090 }
        case 4093: return 113
        case 4094: return 116
        case 4095: if ((b(((b((f.fVar47) <= (3.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar61 = f32(readF32(f.param_1.plus(0x1f8))); return f32(readF32(f.param_1.plus(0x1f8))) })(); return b((f.fVar61) <= (9.0)) })()) != 0))) != 0) { return 4094 } else { return 4093 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep128(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4096: if ((b((9.0) < (readF32(f.param_1.plus(0x1fc))))) != 0) { return 4095 } else { return 4092 }
        case 4097: return 119
        case 4098: writeI32(f.pjVar4, 0); return 4097
        case 4099: f.iVar21 = 0; return 4098
        case 4100: if ((b(((b((((f.param_14) &- (f.iVar19))) < (0x241))) != 0) || ((b(((b(((b(((b((f32((f.fVar71) - (f.fVar37))) <= (f.fVar34))) != 0) || ((b((f32((f.fVar71) - (readF32(f.param_1.plus(0x28))))) <= (f.fVar34))) != 0))) != 0) || ((b((f32((f.fVar71) - (readF32(f.param_1.plus(0x188))))) <= (f.fVar34))) != 0))) != 0) || ((b((9.5) <= (readF32(f.param_1.plus(0x254))))) != 0))) != 0))) != 0) { return 115 } else { return 4096 }
        case 4101: if ((b(((b(((b(((b((f.iVar19) < (1))) != 0) || ((b((((f.param_14) &- (f.iVar19))) < (0x191))) != 0))) != 0) || ((b((DAT_0012f058) <= (f32((f.fVar71) - (f.fVar37))))) != 0))) != 0) || ((b(((b((DAT_0012f058) <= (f32((f.fVar71) - (readF32(f.param_1.plus(0x28))))))) != 0) || ((b((DAT_0012f058) <= (f32((f.fVar71) - (readF32(f.param_1.plus(0x188))))))) != 0))) != 0))) != 0) { return 4083 } else { return 4100 }
        case 4102: writeF32(f.param_1.plus(0x238), f32(f.fVar71)); return 4101
        case 4103: f.iVar19 = readI32(f.param_1.plus(0x24c)); return 4102
        case 4104: return 109
        case 4105: if ((b(((b(!((f.bVar16) != 0))) != 0) || ((b((1) < (f.iVar21))) != 0))) != 0) { return 4104 } else { return 4103 }
        case 4106: return 119
        case 4107: writeI32(f.pjVar4, 2); return 4106
        case 4108: f.iVar21 = 2; return 4107
        case 4109: if ((b(((b(((b(((b(((b((f.fVar47) < (1.0))) != 0) && ((b((0.35) < (f.fVar67))) != 0))) != 0) && ((b((0x120) < (((f.param_14) &- (readI32(f.param_1.plus(0x24c))))))) != 0))) != 0) && ((b(((b(((b((f.fVar61) < (readF32(f.param_1.plus(0x240))))) != 0) && ((b((f.iVar21) == (0))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1f8))) < (7.8))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1fc))) < (7.8))) != 0) && ((b((readF32(f.param_1.plus(600))) < (7.5))) != 0))) != 0))) != 0))) != 0))) != 0) && ((b((((f.bVar16) & b((f.iVar20) == (0)))) != 0)) != 0))) != 0) { return 100 } else { return 4105 }
        case 4110: f.dVar75 = f.fVar71; return 4109
        case 4111: f.dVar38 = f.fVar47; return 4110
        case 4112: f.fVar47 = f32(f32((f.fVar83) - (f.fVar71))); return 4111
        case 4113: f.fVar67 = f32(f32((f.fVar76) - (f.fVar79))); return 4112
        case 4114: f.fVar71 = f32(readF32(f.param_1.plus(0x194))); return 4113
        case 4115: f.fVar83 = f32(readF32(f.param_1.plus(0x160))); return 4114
        case 4116: f.iVar21 = 2; return 4115
        case 4117: writeI32(f.pjVar4, 1); return 4115
        case 4118: f.iVar21 = 1; return 4117
        case 4119: if ((b(((b((f.iVar20) != (1))) != 0) || ((b((3.5) <= (readF32(f.param_1.plus(0x194))))) != 0))) != 0) { return 4116 } else { return 4118 }
        case 4120: if ((b((f.iVar21) == (2))) != 0) { return 4119 } else { return 4115 }
        case 4121: f.pjVar4 = f.param_1.plus(0x234); return 4120
        case 4122: f.iVar21 = readI32(f.param_1.plus(0x234)); return 4121
        case 4123: f.fVar76 = f32(f.fVar79); return 4122
        case 4124: writeI32(f.param_1.plus(0x24c), f.param_14); return 4123
        case 4125: writeF32(f.param_1.plus(0x248), f32(f.fVar79)); return 4124
        case 4126: if ((b(((f.bVar16) != 0) && ((b((0.0) < (f32((f.fVar79) - (readF32(f.param_1.plus(0x248))))))) != 0))) != 0) { return 4125 } else { return 4122 }
        case 4127: f.fVar76 = f32(readF32(f.param_1.plus(0x248))); return 4126
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep129(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4128: f.fVar79 = f32(readF32(f.param_1.plus(0x1cc))); return 4127
        case 4129: writeI64(f.param_1.plus(0x254), Int64((0))); return 4128
        case 4130: return 99
        case 4131: if ((b((0xc) < (f.param_14))) != 0) { return 4130 } else { return 98 }
        case 4132: writeI32(f.param_1.plus(0x224), 0); return 4131
        case 4133: writeI32(f.param_1.plus(0x228), readI32(f.param_1.plus(0x224))); return 4132
        case 4134: if ((b((readI32(f.param_1.plus(0x228))) < (readI32(f.param_1.plus(0x224))))) != 0) { return 4133 } else { return 4132 }
        case 4135: writeF32(f.param_1.plus(600), f32(f32((f32((f.fVar76) + (f.param_4))) / (f32(Double((((f.iVar21) &+ (1))))))))); return 4127
        case 4136: writeI32(f.param_1.plus(0x264), ((f.iVar21) &+ (1))); return 4135
        case 4137: writeF32(f.param_1.plus(0x268), f32(f32((f.fVar76) + (f.param_4)))); return 4136
        case 4138: f.fVar76 = f32(readF32(f.param_1.plus(0x268))); return 4137
        case 4139: f.iVar21 = readI32(f.param_1.plus(0x264)); return 4138
        case 4140: writeF32(f.param_1.plus(0x254), f32(f32((f32((f.fVar76) + (f.param_4))) / (f32(Double((((f.iVar21) &+ (1))))))))); return 4127
        case 4141: writeI32(f.param_1.plus(0x25c), ((f.iVar21) &+ (1))); return 4140
        case 4142: writeF32(f.param_1.plus(0x260), f32(f32((f.fVar76) + (f.param_4)))); return 4141
        case 4143: f.fVar76 = f32(readF32(f.param_1.plus(0x260))); return 4142
        case 4144: f.iVar21 = readI32(f.param_1.plus(0x25c)); return 4143
        case 4145: if ((b((f.param_4) <= (f.fVar79))) != 0) { return 4139 } else { return 4144 }
        case 4146: f.fVar79 = f32(readF32(f.param_1.plus(0x1cc))); return 4145
        case 4147: return 98
        case 4148: if ((b((f.param_14) < (0xd))) != 0) { return 4147 } else { return 99 }
        case 4149: writeI32(f.param_1.plus(0x224), ((readI32(f.param_1.plus(0x224))) &+ (1))); return 4148
        case 4150: if ((b((2.8) <= (f.dVar41))) != 0) { return 4134 } else { return 4149 }
        case 4151: f.fVar37 = f32(f.param_5); return 4150
        case 4152: writeF32(f.param_1.plus(0x27c), f32(f.param_5)); return 4151
        case 4153: writeF32(f.param_1.plus(0x24), f32(f.param_5)); return 4152
        case 4154: if ((b(((b((f.param_5) < (f.fVar37))) != 0) && ((b((0.0) < (f.fVar37))) != 0))) != 0) { return 4153 } else { return 4150 }
        case 4155: f.fVar37 = f32(readF32(f.param_1.plus(0x24))); return 4154
        case 4156: writeF32(f.param_1.plus(0x1a4), f32(f.param_8)); return 4155
        case 4157: writeF32(f.param_1.plus(0x1a8), f32(f.param_8)); return 4156
        case 4158: writeI32(f.param_1.plus(0x1a0), 0); return 4157
        case 4159: writeI32(f.param_1.plus(0x21c), f.iVar19); return 4158
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep130(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4160: if ((b((readI32(f.param_1.plus(0x21c))) < (f.iVar19))) != 0) { return 4159 } else { return 4158 }
        case 4161: f.iVar19 = f.iVar21; return 4160
        case 4162: writeI32(f.param_1.plus(0x1ac), f.iVar21); return 4161
        case 4163: if ((b((readI32(f.param_1.plus(0x1ac))) < (f.iVar21))) != 0) { return 4162 } else { return 4160 }
        case 4164: f.iVar19 = readI32(f.param_1.plus(0x1ac)); return 4163
        case 4165: f.iVar21 = readI32(f.param_1.plus(0x1a0)); return 4164
        case 4166: writeI32(f.param_1.plus(0x1a0), ((readI32(f.param_1.plus(0x1a0))) &+ (1))); return 4155
        case 4167: if ((b((DAT_0012ef70) <= (f32((f.fVar79) - (f.fVar37))))) != 0) { return 4165 } else { return 4166 }
        case 4168: f.fVar79 = f32(f.param_8); return 4167
        case 4169: writeF32(f.param_1.plus(0x1a8), f32(f.param_8)); return 4168
        case 4170: if ((b((readF32(f.param_1.plus(0x1a8))) < (f.param_8))) != 0) { return 4169 } else { return 4167 }
        case 4171: f.fVar79 = f32(readF32(f.param_1.plus(0x1a8))); return 4170
        case 4172: f.fVar37 = f32(f.param_8); return 4171
        case 4173: writeF32(f.param_1.plus(0x1a4), f32(f.param_8)); return 4172
        case 4174: if ((b((f.param_8) < (readF32(f.param_1.plus(0x1a4))))) != 0) { return 4173 } else { return 4171 }
        case 4175: f.fVar37 = f32(readF32(f.param_1.plus(0x1a4))); return 4174
        case 4176: f.fVar37 = f32(f.param_5); return 4150
        case 4177: writeI32(f.param_1.plus(0x14), f.uVar6); return 4176
        case 4178: writeF32(f.param_1.plus(0x27c), f32(f.param_5)); return 4177
        case 4179: writeI32(f.param_1.plus(0x28), f.uVar27); return 4178
        case 4180: f.uVar6 = readI32(f.param_1.plus(0x27c)); return 4179
        case 4181: writeI32(f.param_1.plus(0x188), readI32(f.param_1.plus(0x28))); return 4180
        case 4182: writeI32(f.param_1.plus(0x1ac), 0); return 4181
        case 4183: writeF32(f.param_1.plus(0x24), f32(f.param_5)); return 4182
        case 4184: f.uVar27 = readI32(f.param_1.plus(0x24)); return 4183
        case 4185: writeI64(f.param_1.plus(0x1a4), f.uVar11); return 4184
        case 4186: writeF32(f.param_1.plus(0x1b0), f32(f32((f32((f.fVar37) + (f32(Double((f.iVar21)))))) / (f32(Double((((f.param_14) / (0x120))))))))); return 4185
        case 4187: writeI32(f.param_1.plus(0x1a0), 0); return 4186
        case 4188: writeF32(f.param_1.plus(0x1b4), f32(f32((f.fVar37) + (f32(Double((f.iVar21))))))); return 4187
        case 4189: f.fVar37 = f32(readF32(f.param_1.plus(0x1b4))); return 4188
        case 4190: f.uVar11 = DAT_0012f1d8; return 4189
        case 4191: writeI32(f.param_1.plus(0x21c), f.iVar21); return 4190
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep131(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4192: if ((b((readI32(f.param_1.plus(0x21c))) < (f.iVar21))) != 0) { return 4191 } else { return 4190 }
        case 4193: f.iVar21 = readI32(f.param_1.plus(0x1ac)); return 4192
        case 4194: if ((b(((b((f.param_14) < (5))) != 0) || ((b((((f.param_14) % (0x120))) != (0))) != 0))) != 0) { return 4175 } else { return 4193 }
        case 4195: writeF32(f.param_1.plus(0x168), f32(f.local_17c)); return 4194
        case 4196: writeI32(f.param_1.plus(0x16c), f.param_14); return 4195
        case 4197: f.local_17c = f32(f32(((f.dVar41) + (0.6)))); return 4196
        case 4198: if ((b(((b((3) < (f.param_14))) != 0) && ((b((f.local_17c) < (f.param_4))) != 0))) != 0) { return 4197 } else { return 4194 }
        case 4199: f.local_17c = f32(readF32(f.param_1.plus(0x168))); return 4198
        case 4200: f.fVar26 = f32(f.param_7); return 4199
        case 4201: writeF32(f.param_1.plus(0x284), f32(f.param_7)); return 4200
        case 4202: writeF32(f.param_1.plus(0x15c), f32(f.param_7)); return 4201
        case 4203: if ((b(((b(((b((0.0) < (f.param_7))) != 0) && ((b((0x4f) < (f.param_14))) != 0))) != 0) && ((b((f.param_7) < (f.fVar26))) != 0))) != 0) { return 4202 } else { return 4199 }
        case 4204: f.fVar26 = f32(readF32(f.param_1.plus(0x15c))); return 4203
        case 4205: f.param_6 = f32(f.fVar26); return 4204
        case 4206: f.fVar26 = f32(f.param_6); return 4205
        case 4207: writeF32(f.param_1.plus(0x280), f32(f.param_6)); return 4206
        case 4208: writeF32(f.param_1.plus(0x158), f32(f.param_6)); return 4207
        case 4209: if ((b(((b(((b((0.0) < (f.param_6))) != 0) && ((b((0x17) < (f.param_14))) != 0))) != 0) && ((b((f.param_6) < (f.fVar26))) != 0))) != 0) { return 4208 } else { return 4205 }
        case 4210: f.fVar26 = f32(readF32(f.param_1.plus(0x158))); return 4209
        case 4211: writeF32(f.param_1.plus(0x298), f32(f.param_4)); return 4210
        case 4212: if ((b(((b((f.param_4) < (readF32(f.param_1.plus(0x298))))) != 0) && ((b((((f.bVar12) & b((0.0) < (readF32(f.param_1.plus(0x298)))))) != 0)) != 0))) != 0) { return 4211 } else { return 4210 }
        case 4213: writeF32(f.param_1.plus(0x19c), f32(f.param_4)); return 4212
        case 4214: if ((b(((b((0.0) < (readF32(f.param_1.plus(0x19c))))) != 0) && ((b((((f.bVar14) & b((f.param_4) < (readF32(f.param_1.plus(0x19c)))))) != 0)) != 0))) != 0) { return 4213 } else { return 4212 }
        case 4215: f.fVar61 = f32(f.param_4); return 4214
        case 4216: writeF32(f.param_1.plus(0x23c), f32(f.param_4)); return 4215
        case 4217: if ((b((f.param_4) < (readF32(f.param_1.plus(0x23c))))) != 0) { return 4216 } else { return 4214 }
        case 4218: f.fVar61 = f32(readF32(f.param_1.plus(0x23c))); return 4217
        case 4219: return 97
        case 4220: if ((b(((b(!((f.bVar13) != 0))) != 0) && ((b(!((f.bVar17) != 0))) != 0))) != 0) { return 4219 } else { return 95 }
        case 4221: writeF32(f.param_1.plus(0x218), f32(f.param_4)); return 4220
        case 4222: return 96
        case 4223: writeF32(f.param_1.plus(0x290), f32(f.fVar26)); return 4222
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep132(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4224: writeF32(f.param_1.plus(0x28c), f32(f.fVar61)); return 4223
        case 4225: if ((b((0xc) < (f.param_14))) != 0) { return 4224 } else { return 94 }
        case 4226: f.fVar26 = f32(f.param_7); return 4194
        case 4227: f.fVar61 = f32(50.0); return 4226
        case 4228: f.local_17c = f32(0.0); return 4227
        case 4229: writeI32(f.param_1.plus(0x244), f.uVar27); return 4228
        case 4230: writeI32(f.param_1.plus(0x23c), 0x42480000); return 4229
        case 4231: f.uVar27 = readI32(f.param_1.plus(0x23c)); return 4230
        case 4232: writeF32(f.param_1.plus(0x240), f32(readF32(f.param_1.plus(0x244)))); return 4231
        case 4233: if ((b(((b(uLt(((f.param_14) &- (0x480)), 0x6c0))) != 0) && ((b((readF32(f.param_1.plus(0x244))) < (readF32(f.param_1.plus(0x240))))) != 0))) != 0) { return 4232 } else { return 4231 }
        case 4234: writeF32(f.param_1.plus(0x284), f32(f.param_7)); return 4233
        case 4235: writeI32(f.param_1.plus(0x164), f.uVar27); return 4234
        case 4236: writeI32(f.param_1.plus(0x180), readI32(f.param_1.plus(0x164))); return 4235
        case 4237: writeF32(f.param_1.plus(0x15c), f32(f.param_7)); return 4236
        case 4238: f.uVar27 = readI32(f.param_1.plus(0x15c)); return 4237
        case 4239: writeF32(f.param_1.plus(0x1c), f32(f32((f.fVar26) / (f.fVar61)))); return 4238
        case 4240: if ((b((f.param_14) < (0x7e1))) != 0) { return 4239 } else { return 4238 }
        case 4241: writeF32(f.param_1.plus(0x160), f32(f32((f.fVar37) / (f.fVar61)))); return 4240
        case 4242: writeF32(f.param_1.plus(0x178), f32(f32((f.fVar79) / (f.fVar61)))); return 4241
        case 4243: writeF32(f.param_1.plus(0x194), f32(f32((f.fVar26) / (f.fVar61)))); return 4242
        case 4244: if ((b((Int32(truncatingIfNeeded: (f.lVar18))) != (0x5c))) != 0) { return 4251 } else { return 4243 }
        case 4245: f.fVar37 = f32(f32((f.fVar37) + (readF32(f.param_1.plus(Int32(truncatingIfNeeded: (f.lVar10))))))); return 4244
        case 4246: f.fVar79 = f32(f32((f.fVar79) + (readF32(f.param_1.plus(Int32(truncatingIfNeeded: (f.lVar9))))))); return 4245
        case 4247: f.fVar26 = f32(f32((f.fVar26) + (readF32(f.param_1.plus(Int32(truncatingIfNeeded: (f.lVar8))))))); return 4246
        case 4248: f.lVar18 = ((f.lVar18) &+ (Int64((4)))); return 4247
        case 4249: f.lVar10 = ((f.lVar18) &+ (Int64((0xfc)))); return 4248
        case 4250: f.lVar9 = ((f.lVar18) &+ (Int64((0xa0)))); return 4249
        case 4251: f.lVar8 = ((f.lVar18) &+ (Int64((0x44)))); return 4250
        case 4252: writeI32(f.param_1.plus(0x17c), f.uVar27); return 4251
        case 4253: writeF32(f.param_1.plus(0x280), f32(f.param_6)); return 4252
        case 4254: writeF32(f.param_1.plus(0x158), f32(f.param_6)); return 4253
        case 4255: writeI32(f.param_1.plus(0x168), 0); return 4254
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep133(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4256: writeI32(f.param_1.plus(0x154), readI32(f.param_1.plus(0x284))); return 4255
        case 4257: writeI32(f.param_1.plus(0xf8), readI32(f.param_1.plus(0x280))); return 4256
        case 4258: writeI32(f.param_1.plus(0x9c), readI32(f.param_1.plus(0x27c))); return 4257
        case 4259: f.fVar37 = f32(0.0); return 4258
        case 4260: writeF32(f.param_1.plus(0x174), f32(f32((f32((f.fVar37) + (readF32(f.param_1.plus(0x168))))) / (f.fVar61)))); return 4259
        case 4261: f.fVar79 = f32(0.0); return 4260
        case 4262: f.fVar26 = f32(0.0); return 4261
        case 4263: f.lVar18 = 0; return 4262
        case 4264: writeF32(f.param_1.plus(0x170), f32(f32((f.fVar37) + (readF32(f.param_1.plus(0x168)))))); return 4263
        case 4265: f.uVar27 = readI32(f.param_1.plus(0x158)); return 4264
        case 4266: writeI32(f.param_1.plus(0x184), readI32(f.param_1.plus(0x17c))); return 4265
        case 4267: f.fVar37 = f32(readF32(f.param_1.plus(0x170))); return 4266
        case 4268: f.fVar61 = f32(f32(Double((((f.param_14) / (0x120)))))); return 4267
        case 4269: if ((b((Int32(truncatingIfNeeded: (f.lVar18))) != (0))) != 0) { return 4274 } else { return 4268 }
        case 4270: writeI32(f.pjVar4.plus(0xb4), readI32(f.pjVar4.plus(0xb8))); return 4269
        case 4271: writeI32(f.pjVar4.plus(0x58), readI32(f.pjVar4.plus(0x5c))); return 4270
        case 4272: writeI32(f.pjVar4.plus((0 &- (4))), readI32(f.pjVar4)); return 4271
        case 4273: f.lVar18 = ((f.lVar18) &+ (Int64((4)))); return 4272
        case 4274: f.pjVar4 = f.param_1.plus(Int32(truncatingIfNeeded: (f.lVar18))).plus(0xa0); return 4273
        case 4275: f.lVar18 = (0 &- (0x58)); return 4274
        case 4276: return 95
        case 4277: if ((b(((f.bVar13) != 0) || ((f.bVar17) != 0))) != 0) { return 4276 } else { return 97 }
        case 4278: writeF32(f.param_1.plus(0x218), f32(f.param_4)); return 4277
        case 4279: writeF32(f.param_1.plus(0x1f0), f32(f32((f32((f.fVar61) + (readF32(f.param_1.plus(0x1f0))))) - (f.param_4)))); return 4278
        case 4280: writeI32(f.param_1.plus(500), ((f.iVar21) &+ (1))); return 4279
        case 4281: return 94
        case 4282: writeI64(f.param_1.plus(0x1f0), Int64((0))); return 4281
        case 4283: writeF32(f.param_1.plus(0x1d4), f32(f32((readF32(f.param_1.plus(0x1d4))) + (readF32(f.param_1.plus(0x1f0)))))); return 4282
        case 4284: writeF32(f.param_1.plus(0x1e4), f32(f32((readF32(f.param_1.plus(0x1e4))) + (f32(Double((f.iVar21))))))); return 4283
        case 4285: writeI32(f.param_1.plus(0x204), f.iVar22); return 4284
        case 4286: f.iVar22 = ((f.iVar22) &+ (1)); return 4285
        case 4287: if ((b((4) < (f.iVar21))) != 0) { return 4286 } else { return 4282 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep134(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4288: if ((b((DAT_0012f020) < (f32((f.fVar61) - (f.param_4))))) != 0) { return 4287 } else { return 4280 }
        case 4289: f.iVar21 = readI32(f.param_1.plus(500)); return 4288
        case 4290: writeI64(f.param_1.plus(0x1e8), Int64((0))); return 4289
        case 4291: writeF32(f.param_1.plus(0x1e0), f32(f32((readF32(f.param_1.plus(0x1e0))) + (f32(Double((f.iVar21))))))); return 4290
        case 4292: writeF32(f.param_1.plus(0x1d0), f32(f32((readF32(f.param_1.plus(0x1d0))) + (readF32(f.param_1.plus(0x1e8)))))); return 4291
        case 4293: writeI32(f.param_1.plus(0x200), f.iVar23); return 4292
        case 4294: f.iVar23 = ((f.iVar23) &+ (1)); return 4293
        case 4295: if ((b((4) < (f.iVar21))) != 0) { return 4294 } else { return 4290 }
        case 4296: writeF32(f.param_1.plus(0x1e8), f32(f32((f32((f.fVar61) + (readF32(f.param_1.plus(0x1e8))))) - (f.param_4)))); return 4289
        case 4297: writeI32(f.param_1.plus(0x1ec), ((f.iVar21) &+ (1))); return 4296
        case 4298: if ((b((f32((f.fVar61) - (f.param_4))) <= (DAT_0012f018))) != 0) { return 4295 } else { return 4297 }
        case 4299: f.iVar21 = readI32(f.param_1.plus(0x1ec)); return 4298
        case 4300: f.fVar61 = f32(readF32(f.param_1.plus(0x218))); return 4299
        case 4301: return 94
        case 4302: if ((b((f.param_14) < (0xd))) != 0) { return 4301 } else { return 96 }
        case 4303: writeF32(f.param_1.plus(0x290), f32(f32((readF32(f.param_1.plus(0x214))) / (f.fVar61)))); return 4302
        case 4304: writeF32(f.param_1.plus(0x28c), f32(f32((readF32(f.param_1.plus(0x20c))) / (f.fVar61)))); return 4303
        case 4305: f.fVar61 = f32(f32(Double((readI32(f.param_1.plus(0x288)))))); return 4304
        case 4306: if ((b((readI32(f.param_1.plus(0x288))) < (1))) != 0) { return 4225 } else { return 4305 }
        case 4307: f.fVar26 = f32(f.param_4); return 4306
        case 4308: writeF32(f.param_1.plus(0x210), f32(f.param_4)); return 4307
        case 4309: if ((b((f.fVar26) < (f.param_4))) != 0) { return 4308 } else { return 4306 }
        case 4310: f.fVar26 = f32(readF32(f.param_1.plus(0x210))); return 4309
        case 4311: f.fVar61 = f32(f.param_4); return 4310
        case 4312: writeF32(f.param_1.plus(0x208), f32(f.param_4)); return 4311
        case 4313: if ((b((f.param_4) < (readF32(f.param_1.plus(0x208))))) != 0) { return 4312 } else { return 4310 }
        case 4314: f.fVar61 = f32(readF32(f.param_1.plus(0x208))); return 4313
        case 4315: f.fVar26 = f32(0.0); return 4306
        case 4316: writeI32(f.param_1.plus(0x208), 0x42c80000); return 4315
        case 4317: writeF32(f.param_1.plus(0x214), f32(f32((readF32(f.param_1.plus(0x214))) + (f.fVar26)))); return 4316
        case 4318: writeI32(f.param_1.plus(0x210), 0); return 4317
        case 4319: f.fVar61 = f32(100.0); return 4318
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep135(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4320: writeF32(f.param_1.plus(0x20c), f32(f.fVar61)); return 4319
        case 4321: f.fVar26 = f32(readF32(f.param_1.plus(0x210))); return 4320
        case 4322: f.fVar61 = f32(f32((readF32(f.param_1.plus(0x20c))) + (readF32(f.param_1.plus(0x208))))); return 4321
        case 4323: f.fVar61 = f32(f32((readF32(f.param_1.plus(0x20c))) + (f32((f32((readF32(f.param_1.plus(0x208))) + (f.fVar61))) * (f.fVar34))))); return 4321
        case 4324: if ((b(((b((0x240) < (f.param_14))) != 0) || ((b((2.5) <= (readF32(f.param_1.plus(0x19c))))) != 0))) != 0) { return 4322 } else { return 4323 }
        case 4325: writeF32(f.param_1.plus(0x1dc), f32(f32((readF32(f.param_1.plus(0x1e4))) / (f32(Double((f.iVar22))))))); return 4324
        case 4326: if ((b((0) < (f.iVar22))) != 0) { return 4325 } else { return 4324 }
        case 4327: writeF32(f.param_1.plus(0x1d8), f32(f32((readF32(f.param_1.plus(0x1e0))) / (f32(Double((f.iVar23))))))); return 4326
        case 4328: if ((b((0) < (f.iVar23))) != 0) { return 4327 } else { return 4326 }
        case 4329: writeI32(f.param_1.plus(0x288), ((readI32(f.param_1.plus(0x288))) &+ (1))); return 4328
        case 4330: if ((b(((f.bVar13) != 0) || ((f.bVar17) != 0))) != 0) { return 4314 } else { return 4329 }
        case 4331: f.bVar13 = b((b((f.param_14) < (1))) != 0); return 4330
        case 4332: f.bVar17 = b((b((((f.param_14) % (0x120))) != (0))) != 0); return 4331
        case 4333: writeF32(f.param_1.plus(0x270), f32(f32((readF32(f.param_1.plus(0x1d4))) / (readF32(f.param_1.plus(0x1e4)))))); return 4332
        case 4334: writeF32(f.param_1.plus(0x1fc), f32(f32((readF32(f.param_1.plus(0x1e4))) / (f32(Double((f.iVar22))))))); return 4333
        case 4335: if ((b((0) < (f.iVar22))) != 0) { return 4334 } else { return 4332 }
        case 4336: f.iVar22 = readI32(f.param_1.plus(0x204)); return 4335
        case 4337: writeF32(f.param_1.plus(0x26c), f32(f32((readF32(f.param_1.plus(0x1d0))) / (readF32(f.param_1.plus(0x1e0)))))); return 4336
        case 4338: writeF32(f.param_1.plus(0x1f8), f32(f32((readF32(f.param_1.plus(0x1e0))) / (f32(Double((f.iVar23))))))); return 4337
        case 4339: if ((b((0) < (f.iVar23))) != 0) { return 4338 } else { return 4336 }
        case 4340: f.iVar23 = readI32(f.param_1.plus(0x200)); return 4339
        case 4341: return 92
        case 4342: return 91
        case 4343: if ((b((readI32(f.param_1.plus(0x18))) == (0))) != 0) { return 4342 } else { return 4341 }
        case 4344: if ((b(((b((f.iVar20) == (1))) != 0) && ((b(((b(((b((readF32(f.param_1.plus(600))) < (7.5))) != 0) && ((b((12.0) < (readF32(f.param_1.plus(0x254))))) != 0))) != 0) && ((b((0.6) < (f32((readF32(f.param_1.plus(600))) + (f32((f32((readF32(f.param_1.plus(0x254))) - (f.fVar61))) - (f.fVar61))))))) != 0))) != 0))) != 0) { return 4343 } else { return 93 }
        case 4345: writeI32(f.param_1.plus(0x22c), readI32(f.param_1.plus(0x20))); return 93
        case 4346: writeI32(f.param_1.plus(0x230), readI32(f.param_1.plus(0x20))); return 4345
        case 4347: writeI32(f.param_1.plus(0x198), 0); return 4346
        case 4348: f.iVar20 = 0; return 4347
        case 4349: return 93
        case 4350: if ((b(((b(((b((4.8) < (readF32(f.param_1.plus(600))))) != 0) && ((b((readF32(f.param_1.plus(0x254))) < (7.8))) != 0))) != 0) && ((b(((b((72.0) < (readF32(f.param_1.plus(0x1b0))))) != 0) || ((b(((b((DAT_0012f1d0) < (readF32(f.param_1.plus(600))))) != 0) && ((b((60.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0))) != 0))) != 0) { return 4349 } else { return 91 }
        case 4351: return 90
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep136(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4352: if ((b(((b((DAT_0012f1c8) <= (f.fVar79))) != 0) || ((b(((b((f.fVar76) <= (-(0.3)))) != 0) || ((b((readI32(f.param_1.plus(0x18))) != (0))) != 0))) != 0))) != 0) { return 4351 } else { return 4350 }
        case 4353: if ((b(((b((f.iVar20) == (1))) != 0) || ((b((f.fVar37) < (f.fVar26))) != 0))) != 0) { return 4352 } else { return 93 }
        case 4354: if ((b((f.dVar38) <= (DAT_0012f1c0))) != 0) { return 90 } else { return 4353 }
        case 4355: f.iVar20 = 1; return 93
        case 4356: return 93
        case 4357: writeI32(f.param_1.plus(0x230), readI32(f.param_1.plus(0x20))); return 4356
        case 4358: writeF32(f.param_1.plus(0x22c), f32(f.fVar37)); return 4357
        case 4359: writeI32(f.param_1.plus(0x198), 0); return 4358
        case 4360: f.iVar20 = 0; return 4359
        case 4361: if ((b(((b(((b(((b(((b(((b((f.fVar26) <= (5.3))) != 0) || ((b((8.2) <= (readF32(f.param_1.plus(0x254))))) != 0))) != 0) || ((b((60.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) && ((b(((b((f.fVar26) <= (6.0))) != 0) || ((b((8.6) <= (readF32(f.param_1.plus(0x254))))) != 0))) != 0))) != 0) && ((b(((b((f.fVar26) <= (6.5))) != 0) || ((b(((b((11.0) <= (readF32(f.param_1.plus(0x254))))) != 0) || ((b((f32((readF32(f.param_1.plus(0x160))) - (readF32(f.param_1.plus(0x194))))) <= (1.2))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.fVar26) <= (5.3))) != 0) || ((b(((b((8.0) <= (readF32(f.param_1.plus(0x254))))) != 0) || ((b((DAT_0012ef60) <= (f32((readF32(f.param_1.plus(0x160))) - (readF32(f.param_1.plus(0x194))))))) != 0))) != 0))) != 0))) != 0) { return 4360 } else { return 92 }
        case 4362: f.fVar26 = f32(readF32(f.param_1.plus(600))); return 4361
        case 4363: if ((b(((b(((b(((b((f.fVar26) < (f.fVar37))) != 0) || ((b((DAT_0012f1b8) <= (abs(f.fVar76)))) != 0))) != 0) || ((b((f.dVar38) <= (DAT_0012f028))) != 0))) != 0) || ((b(((b((f.iVar20) != (1))) != 0) || ((b((readI32(f.param_1.plus(0x18))) != (0))) != 0))) != 0))) != 0) { return 4354 } else { return 4362 }
        case 4364: f.dVar38 = ((f.fVar79) - (abs(f.fVar76))); return 4363
        case 4365: f.fVar37 = f32(f.fVar26); return 4364
        case 4366: writeF32(f.param_1.plus(0x22c), f32(f.fVar26)); return 4365
        case 4367: writeF32(f.param_1.plus(0x230), f32(f.fVar26)); return 4366
        case 4368: writeI32(f.param_1.plus(0x198), 0); return 4367
        case 4369: f.iVar20 = 0; return 4368
        case 4370: f.fVar26 = f32(readF32(f.param_1.plus(0x20))); return 4369
        case 4371: f.iVar20 = 1; return 4364
        case 4372: if ((b((readI32(f.param_1.plus(0x18))) == (0))) != 0) { return 4370 } else { return 4371 }
        case 4373: if ((b(((b(((b(((b((f.fVar79) < (0.3))) != 0) && ((b((f32((f.fVar79) + (f.fVar76))) < (DAT_0012f1a0))) != 0))) != 0) || ((b((f32((f.fVar79) + (f.fVar76))) < (DAT_0012f1a8))) != 0))) != 0) && ((b((DAT_0012f1b0) < (f.fVar76))) != 0))) != 0) { return 4372 } else { return 4364 }
        case 4374: f.iVar20 = 1; return 4373
        case 4375: f.fVar76 = f32(readF32(f.param_1.plus(0x270))); return 4374
        case 4376: f.fVar79 = f32(readF32(f.param_1.plus(0x26c))); return 4375
        case 4377: f.fVar42 = f32(f.param_12); return 88
        case 4378: f.fVar26 = f32(f.fVar37); return 4377
        case 4379: f.fVar34 = f32(0.5); return 4378
        case 4380: writeF32(f.pjVar2, f32(f.fVar37)); return 51
        case 4381: writeI32(f.pjVar4, 1); return 4380
        case 4382: return 63
        case 4383: writeI32(f.pjVar4, 1); return 4382
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep137(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4384: writeF32(f.pjVar3, f32(f.fVar37)); return 50
        case 4385: f.fVar37 = f32(f32(((((((f.dVar75) + (f.dVar29))) / (f.dVar75))) + (f.dVar38)))); return 4384
        case 4386: if ((b((6.8) < (f.fVar83))) != 0) { return 49 } else { return 4381 }
        case 4387: f.dVar29 = DAT_0012f180; return 4386
        case 4388: return 82
        case 4389: if ((b(((b(((b(((b((7.8) <= (f.fVar83))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.dVar75 = readF32(f.param_1.plus(600)); return readF32(f.param_1.plus(600)) })(); return b((f.dVar75) <= (DAT_0012f150)) })()) != 0))) != 0) || ((b(((b((f.fVar67) <= (48.0))) != 0) || ((b(((b((7.8) <= (readF32(f.param_1.plus(0x1fc))))) != 0) || ((b((0.3) < (f.fVar47))) != 0))) != 0))) != 0))) != 0) || ((b((7.0) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) { return 4388 } else { return 4387 }
        case 4390: return 88
        case 4391: f.fVar42 = f32(f.param_12); return 4390
        case 4392: f.fVar26 = f32(f.fVar37); return 4391
        case 4393: writeF32(f.pjVar2, f32(f.fVar37)); return 4392
        case 4394: writeI32(f.pjVar4, 1); return 4393
        case 4395: if ((b(((b(((b(((b((f.fVar71) < (4.5))) != 0) && ((b((3.8) < (f.fVar71))) != 0))) != 0) && ((b((DAT_0012ef70) < (f32((f.fVar79) - (f.fVar71))))) != 0))) != 0) && ((b((f.fVar67) < (66.0))) != 0))) != 0) { return 4394 } else { return 4389 }
        case 4396: return 88
        case 4397: f.fVar42 = f32(f.param_12); return 4396
        case 4398: f.fVar37 = f32(f.fVar26); return 4397
        case 4399: writeF32(f.pjVar2, f32(f.fVar26)); return 4398
        case 4400: writeI32(f.pjVar4, 1); return 4399
        case 4401: writeF32(f.pjVar3, f32(f.fVar26)); return 4400
        case 4402: f.fVar26 = f32(f32(((((((f.fVar76) + (-(4.5)))) / (f.fVar76))) + (f.dVar38)))); return 4401
        case 4403: if ((b(((b((5.0) < (f.fVar76))) != 0) && ((b((5.6) < (f.dVar75))) != 0))) != 0) { return 4402 } else { return 4395 }
        case 4404: return 88
        case 4405: f.fVar42 = f32(f.param_12); return 4404
        case 4406: f.fVar37 = f32(f.fVar26); return 4405
        case 4407: writeF32(f.pjVar2, f32(f.fVar26)); return 4406
        case 4408: writeI32(f.pjVar4, 1); return 48
        case 4409: writeF32(f.pjVar3, f32(f.fVar26)); return 4408
        case 4410: f.fVar26 = f32(((f.fVar37) + (((2.0) / (f.fVar71))))); return 4409
        case 4411: return 82
        case 4412: return 48
        case 4413: writeI32(f.pjVar4, 1); return 4412
        case 4414: writeF32(f.pjVar3, f32(f.fVar26)); return 4413
        case 4415: f.fVar26 = f32(f32(((((((f.dVar29) + (f.dVar75))) / (f.dVar75))) + (f.dVar38)))); return 4414
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep138(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4416: f.dVar29 = -(5.3); return 4415
        case 4417: if ((b(!((f.bVar13) != 0))) != 0) { return 4416 } else { return 4415 }
        case 4418: f.bVar13 = b((b((f.fVar42) < (0.6))) != 0); return 4417
        case 4419: if ((b(((b((f.fVar47) < (f.fVar34))) != 0) && ((({ () -> Int32 in _ = ({ () -> Int32 in f.bVar13 = b((0) != 0); return b((0) != 0) })(); return b(!((b(((f.fVar42)).isNaN)) != 0)) })()) != 0))) != 0) { return 4418 } else { return 4417 }
        case 4420: f.bVar13 = b((0) != 0); return 4419
        case 4421: f.dVar29 = -(5.1); return 4420
        case 4422: if ((b((f.fVar61) <= (6.0))) != 0) { return 4421 } else { return 4420 }
        case 4423: f.dVar29 = -(5.5); return 4422
        case 4424: if ((b(((b(((b((5.0) <= (f.fVar71))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (7.0))) != 0))) != 0) && ((b(((b((f32((f.fVar79) - (f.fVar71))) <= (0.6))) != 0) || ((b((f.fVar61) <= (6.0))) != 0))) != 0))) != 0) { return 4423 } else { return 4411 }
        case 4425: if ((b(((b((readF32(f.param_1.plus(0x174))) <= (15.0))) != 0) || ((b((f.fVar71) <= (6.0))) != 0))) != 0) { return 4424 } else { return 4410 }
        case 4426: if ((b(((b((DAT_0012f078) < (f.fVar71))) != 0) && ((b(((b(((b((abs(f.fVar47)) < (0.6))) != 0) && ((b((f.fVar83) < (8.0))) != 0))) != 0) && ((b((5.6) < (f.dVar75))) != 0))) != 0))) != 0) { return 4425 } else { return 4403 }
        case 4427: f.dVar75 = f.fVar61; return 4426
        case 4428: return 52
        case 4429: if ((b(((b(((b(((b((DAT_0012f010) <= (f.fVar47))) != 0) || ((b(((b((f.fVar83) <= (6.6))) != 0) || ((b((f.fVar79) <= (f.fVar76))) != 0))) != 0))) != 0) || ((b((6.0) <= (f.fVar76))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar67 = f32(readF32(f.param_1.plus(0x1b0))); return f32(readF32(f.param_1.plus(0x1b0))) })(); return b(((b((f.fVar67) <= (66.0))) != 0) || ((b((10.0) <= (readF32(f.param_1.plus(0x250))))) != 0)) })()) != 0))) != 0) { return 4428 } else { return 4427 }
        case 4430: f.fVar47 = f32(f32((f.fVar76) - (f.fVar71))); return 4429
        case 4431: f.fVar71 = f32(readF32(f.param_1.plus(0x194))); return 4430
        case 4432: return 52
        case 4433: if ((b(((b((2.0) <= (f32((f.fVar83) - (readF32(f.param_1.plus(600))))))) != 0) || ((b((5.5) <= (f32((readF32(f.param_1.plus(0x174))) - (f.fVar76))))) != 0))) != 0) { return 4432 } else { return 4431 }
        case 4434: f.fVar83 = f32(readF32(f.param_1.plus(0x254))); return 4433
        case 4435: f.fVar42 = f32(f.param_12); return 88
        case 4436: f.fVar37 = f32(f.fVar26); return 4435
        case 4437: writeF32(f.pjVar2, f32(f.fVar26)); return 4436
        case 4438: writeI32(f.pjVar4, 1); return 4437
        case 4439: writeF32(f.pjVar3, f32(f.fVar26)); return 4438
        case 4440: f.fVar26 = f32(f32(((f.dVar38) * (DAT_0012ee78)))); return 4439
        case 4441: return 89
        case 4442: f.fVar42 = f32(f.param_12); return 4441
        case 4443: f.iVar20 = 0; return 4442
        case 4444: return 88
        case 4445: f.fVar42 = f32(f.param_12); return 4444
        case 4446: f.fVar37 = f32(f.fVar26); return 4445
        case 4447: writeF32(f.pjVar2, f32(f.fVar26)); return 4446
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep139(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4448: writeI32(f.pjVar4, 1); return 4447
        case 4449: writeF32(f.pjVar3, f32(f.fVar26)); return 4448
        case 4450: f.fVar26 = f32(((f.fVar37) + (((((f.fVar67) + (-(6.0)))) / (f.fVar67))))); return 4449
        case 4451: return 78
        case 4452: if ((b((f.dVar75) < (DAT_0012f160))) != 0) { return 4451 } else { return 4450 }
        case 4453: f.fVar26 = f32(f32(((((((f.dVar75) + (f.dVar29))) / (f.dVar75))) + (f.dVar38)))); return 4449
        case 4454: f.dVar29 = -(5.5); return 78
        case 4455: if ((b((f.fVar67) < (6.5))) != 0) { return 4454 } else { return 78 }
        case 4456: if ((b((9.0) <= (f.fVar71))) != 0) { return 4452 } else { return 4455 }
        case 4457: f.dVar29 = DAT_0012f168; return 4456
        case 4458: return 77
        case 4459: if ((b(((b(((b(((b((f.dVar51) <= (DAT_0012ef60))) != 0) && ((b((f.fVar47) <= (8.5))) != 0))) != 0) || ((b((f.fVar67) <= (6.0))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x298))) <= (DAT_0012f030))) != 0) || ((b((13.0) <= (readF32(f.param_1.plus(0x250))))) != 0))) != 0))) != 0) { return 4458 } else { return 4457 }
        case 4460: return 88
        case 4461: f.fVar42 = f32(f.param_12); return 4460
        case 4462: f.fVar37 = f32(f.fVar26); return 4461
        case 4463: writeI32(f.pjVar4, 1); return 4462
        case 4464: writeF32(f.pjVar2, f32(f.fVar26)); return 4463
        case 4465: writeF32(f.pjVar3, f32(f.fVar26)); return 4464
        case 4466: f.fVar26 = f32(f32(((((((f.dVar75) + (f.dVar29))) / (f.dVar75))) + (f.dVar38)))); return 4465
        case 4467: f.dVar29 = -(6.3); return 4466
        case 4468: f.dVar29 = -(6.6); return 4466
        case 4469: if ((b((f.dVar75) <= (6.8))) != 0) { return 4467 } else { return 4468 }
        case 4470: f.fVar26 = f32(((f.fVar37) + (((((f.fVar67) + (-(7.0)))) / (f.fVar67))))); return 4465
        case 4471: if ((b((f.fVar67) <= (7.0))) != 0) { return 4469 } else { return 4470 }
        case 4472: if ((b(((b(((b((DAT_0012ef60) < (f.dVar51))) != 0) && ((b((6.5) < (f.fVar67))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1b0))) < (60.0))) != 0))) != 0) { return 4471 } else { return 4459 }
        case 4473: return 82
        case 4474: return 70
        case 4475: f.dVar36 = DAT_0012f158; return 4474
        case 4476: if ((b((f.fVar67) <= (5.5))) != 0) { return 4475 } else { return 4474 }
        case 4477: f.dVar36 = -(5.5); return 4476
        case 4478: return 66
        case 4479: f.dVar36 = ((f.dVar75) + (-(5.5))); return 4478
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep140(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4480: if ((b(((b((5.5) < (f.fVar67))) != 0) && ((b(((b((DAT_0012f0b0) < (f.dVar39))) != 0) || ((b((48.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0))) != 0) { return 4479 } else { return 4477 }
        case 4481: if ((b(((b(((b(((b(((b((DAT_0012ee80) < (f.dVar51))) != 0) && ((b((DAT_0012f150) < (f.dVar75))) != 0))) != 0) && ((b((f.fVar67) < (6.0))) != 0))) != 0) && ((b(((b((7.0) < (readF32(f.param_1.plus(0x1f8))))) != 0) && ((b((f.fVar71) < (8.0))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x250))) < (10.0))) != 0))) != 0) { return 4480 } else { return 4473 }
        case 4482: return 88
        case 4483: f.fVar42 = f32(f.param_12); return 4482
        case 4484: f.fVar37 = f32(f.fVar26); return 4483
        case 4485: writeI32(f.pjVar4, 1); return 4484
        case 4486: writeF32(f.pjVar2, f32(f.fVar26)); return 4485
        case 4487: writeF32(f.pjVar3, f32(f.fVar26)); return 4486
        case 4488: f.fVar26 = f32(f32(((((((f.dVar29) + (f.dVar75))) / (f.dVar75))) + (f.dVar38)))); return 4487
        case 4489: f.dVar29 = -(6.5); return 4488
        case 4490: if ((b((f.fVar67) <= (7.0))) != 0) { return 4489 } else { return 4488 }
        case 4491: f.dVar29 = -(6.8); return 4490
        case 4492: if ((b(((b(((b((1.0) < (f.fVar79))) != 0) || ((b((8.5) < (f.fVar47))) != 0))) != 0) && ((b(((b((f.fVar71) < (11.0))) != 0) && ((b((6.5) < (f.fVar67))) != 0))) != 0))) != 0) { return 4491 } else { return 4481 }
        case 4493: return 83
        case 4494: f.dVar30 = ((((f.dVar75) + (-(7.3)))) / (f.dVar75)); return 4493
        case 4495: if ((b(((b(((b(((b((1.0) < (f.fVar79))) != 0) || ((b((8.5) < (f.fVar47))) != 0))) != 0) && ((b((f.fVar71) < (11.5))) != 0))) != 0) && ((b((7.5) < (f.fVar67))) != 0))) != 0) { return 4494 } else { return 4492 }
        case 4496: if ((b((10.0) <= (f.fVar71))) != 0) { return 77 } else { return 4472 }
        case 4497: return 68
        case 4498: f.dVar29 = -(5.8); return 4497
        case 4499: if ((b((8.5) <= (f.fVar71))) != 0) { return 4498 } else { return 4497 }
        case 4500: f.dVar29 = -(5.5); return 4499
        case 4501: if ((b(((b(((b((1.0) < (f.fVar79))) != 0) && ((b((f.fVar71) < (9.0))) != 0))) != 0) && ((b(((b((6.0) < (f.fVar67))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1b0))) < (60.0))) != 0) && ((b((readF32(f.param_1.plus(0x250))) < (13.0))) != 0))) != 0))) != 0))) != 0) { return 4500 } else { return 4496 }
        case 4502: return 82
        case 4503: return 76
        case 4504: if ((b((f.fVar67) <= (6.0))) != 0) { return 4503 } else { return 4502 }
        case 4505: return 67
        case 4506: return 75
        case 4507: f.dVar29 = -(5.5); return 4506
        case 4508: return 74
        case 4509: if ((b((0.3) <= (readF32(f.param_1.plus(0x26c))))) != 0) { return 4508 } else { return 4507 }
        case 4510: return 73
        case 4511: if ((b(((b(((b(((b((2.0) < (f.fVar79))) != 0) && ((b((f.dVar30) < (DAT_0012f170))) != 0))) != 0) && ((b((8.0) < (f.fVar47))) != 0))) != 0) && ((b((8.0) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) { return 4510 } else { return 4509 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep141(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4512: if ((b((5.5) < (f.fVar67))) != 0) { return 4511 } else { return 4505 }
        case 4513: if ((b(((b(((b((2.0) <= (f.fVar79))) != 0) || ((b(((b((f.dVar29) <= (8.2))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (8.2))) != 0))) != 0))) != 0) && ((b(((b((DAT_0012f0b0) <= (f.dVar29))) != 0) || ((b(((b((3.5) <= (readF32(f.param_1.plus(0x298))))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (39.0))) != 0))) != 0))) != 0))) != 0) { return 4512 } else { return 4502 }
        case 4514: if ((b(((b((f.fVar67) <= (6.0))) != 0) && ((b(((b((f.dVar36) <= (-(0.35)))) != 0) || ((b((readF32(f.param_1.plus(0x240))) <= (readF32(f.param_1.plus(0x23c))))) != 0))) != 0))) != 0) { return 76 } else { return 4502 }
        case 4515: if ((b((((f.param_14) &- (readI32(f.param_1.plus(0x24c))))) < (0x241))) != 0) { return 4504 } else { return 4514 }
        case 4516: if ((b((f.fVar67) <= (7.0))) != 0) { return 4515 } else { return 4502 }
        case 4517: if ((b(((b(((b(((b((DAT_0012ee90) < (f.dVar51))) != 0) && ((b(((b((f.dVar36) < (DAT_0012f148))) != 0) || ((b((abs(f.fVar42)) < (readF32(f.param_1.plus(0x26c))))) != 0))) != 0))) != 0) && ((b((5.1) < (f.dVar75))) != 0))) != 0) && ((b((2.9) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) { return 4516 } else { return 4501 }
        case 4518: return 85
        case 4519: writeF32(f.pjVar3, f32(f.fVar26)); return 4518
        case 4520: f.fVar26 = f32(f32(((((((f.dVar75) + (DAT_0012f158))) / (f.dVar75))) + (f.dVar38)))); return 4519
        case 4521: f.fVar26 = f32(((f.fVar37) + (((((f.fVar67) + (-(5.0)))) / (f.fVar67))))); return 4519
        case 4522: if ((b(((b((f.dVar30) <= (3.3))) != 0) || ((b((54.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) { return 4520 } else { return 4521 }
        case 4523: if ((b(((b(((b((f.dVar39) < (DAT_0012f140))) != 0) && ((b((DAT_0012ee80) < (f.dVar51))) != 0))) != 0) && ((b(((b((5.1) < (f.dVar75))) != 0) && ((b((readF32(f.param_1.plus(0x250))) < (10.0))) != 0))) != 0))) != 0) { return 4522 } else { return 4517 }
        case 4524: return 82
        case 4525: return 61
        case 4526: f.dVar36 = ((((f.dVar75) + (f.dVar29))) / (f.dVar75)); return 4525
        case 4527: f.dVar29 = -(5.3); return 75
        case 4528: f.dVar29 = -(5.6); return 75
        case 4529: if ((b((f.dVar75) <= (5.6))) != 0) { return 74 } else { return 4528 }
        case 4530: return 62
        case 4531: f.fVar37 = f32(((f.fVar37) + (((((f.fVar67) + (-(5.0)))) / (f.fVar67))))); return 4530
        case 4532: if ((b((readF32(f.param_1.plus(0x2c))) <= (60.0))) != 0) { return 73 } else { return 4529 }
        case 4533: if ((b(((b(((b(((b((-(0.3)) <= (f.dVar36))) != 0) || ((b((0.3) <= (readF32(f.param_1.plus(0x26c))))) != 0))) != 0) || ((b((DAT_0012f178) <= (f32((f.fVar42) + (readF32(f.param_1.plus(0x26c))))))) != 0))) != 0) && ((b(((b((3.9) <= (readF32(f.param_1.plus(0x298))))) != 0) && ((b(((b(((b((f.fVar76) <= (10.5))) != 0) || ((b((f.fVar83) <= (60.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (6.5))) != 0))) != 0))) != 0))) != 0) { return 4532 } else { return 4524 }
        case 4534: return 50
        case 4535: writeF32(f.pjVar3, f32(f.fVar37)); return 4534
        case 4536: f.fVar37 = f32(f32(((((((f.dVar75) + (f.dVar29))) / (f.dVar75))) + (f.dVar38)))); return 72
        case 4537: f.dVar29 = -(5.8); return 71
        case 4538: return 69
        case 4539: f.fVar42 = f32(-(6.0)); return 4538
        case 4540: if ((b(((b((8.5) <= (f.fVar71))) != 0) || ((b((6.5) <= (f.fVar67))) != 0))) != 0) { return 4539 } else { return 4537 }
        case 4541: if ((b((6.0) < (f.fVar67))) != 0) { return 4540 } else { return 4533 }
        case 4542: if ((b(((b(((b((f.fVar83) <= (60.0))) != 0) || ((b((f.fVar76) <= (11.0))) != 0))) != 0) || ((b(((b((f.fVar47) <= (6.5))) != 0) && ((b((readF32(f.param_1.plus(0x1f8))) <= (6.5))) != 0))) != 0))) != 0) { return 4541 } else { return 4524 }
        case 4543: if ((b(((b(((b(((b(((b((f.dVar39) < (DAT_0012f0b0))) != 0) && ((b((5.3) < (f.dVar75))) != 0))) != 0) && ((b((f.fVar47) < (8.5))) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar83 = f32(readF32(f.param_1.plus(0x1b0))); return f32(readF32(f.param_1.plus(0x1b0))) })(); return b(((b((48.0) < (f.fVar83))) != 0) && ((b((f32((f32((f.fVar71) - (f.fVar61))) / (f.fVar76))) < (DAT_0012ee90))) != 0)) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar76 = f32(readF32(f.param_1.plus(0x250))); return f32(readF32(f.param_1.plus(0x250))) })(); return b((f.fVar76) < (14.0)) })()) != 0))) != 0) { return 4542 } else { return 4523 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep142(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4544: return 66
        case 4545: f.dVar36 = ((f.dVar36) + (f.dVar75)); return 4544
        case 4546: f.dVar36 = -(5.0); return 70
        case 4547: if ((b((DAT_0012ef68) <= (f.fVar42))) != 0) { return 4546 } else { return 70 }
        case 4548: f.dVar36 = DAT_0012f180; return 4547
        case 4549: f.fVar34 = f32(0.5); return 4548
        case 4550: return 82
        case 4551: if ((b(((b((f.dVar51) < (DAT_0012ef60))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar42 = f32(readF32(f.param_1.plus(0x1f8))); return f32(readF32(f.param_1.plus(0x1f8))) })(); return b((f.fVar42) < (7.0)) })()) != 0))) != 0) { return 4550 } else { return 4549 }
        case 4552: f.fVar34 = f32(0.5); return 4551
        case 4553: f.fVar42 = f32(readF32(f.param_1.plus(0x1f8))); return 4549
        case 4554: if ((b((f.dVar30) < (DAT_0012f078))) != 0) { return 4552 } else { return 4553 }
        case 4555: return 49
        case 4556: if ((b(((b((f.fVar71) < (6.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar29 = DAT_0012f0a8; return DAT_0012f0a8 })(); return b((72.0) < (readF32(f.param_1.plus(0x1b0)))) })()) != 0))) != 0) { return 4555 } else { return 4554 }
        case 4557: return 72
        case 4558: f.fVar37 = f32(f32((f.fVar37) + (f32((f32((f.fVar67) + (f.fVar42))) / (f.fVar67))))); return 4557
        case 4559: f.fVar42 = f32(-(5.0)); return 69
        case 4560: return 71
        case 4561: f.dVar29 = -(5.5); return 4560
        case 4562: if ((b(((b(((b((8.0) <= (f.fVar71))) != 0) && ((b((DAT_0012f188) <= (f.dVar36))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x26c))) <= (DAT_0012f190))) != 0))) != 0) { return 4561 } else { return 4559 }
        case 4563: if ((b((5.5) < (f.fVar67))) != 0) { return 4562 } else { return 4556 }
        case 4564: return 82
        case 4565: if ((b(((b(((b((0.85) < (f.dVar51))) != 0) && ((b((10.0) < (readF32(f.param_1.plus(0x250))))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x19c))) < (3.5))) != 0))) != 0) { return 4564 } else { return 4563 }
        case 4566: return 48
        case 4567: writeI32(f.pjVar4, 1); return 4566
        case 4568: writeF32(f.pjVar3, f32(f.fVar26)); return 4567
        case 4569: f.fVar26 = f32(f32(((((((f.dVar75) + (f.dVar29))) / (f.dVar75))) + (f.dVar38)))); return 4568
        case 4570: f.dVar29 = -(5.8); return 68
        case 4571: if ((b((6.0) < (f.fVar67))) != 0) { return 4570 } else { return 4565 }
        case 4572: if ((b(((b(((b((f.dVar39) < (7.8))) != 0) && ((b((5.1) < (f.dVar75))) != 0))) != 0) && ((b(((b(((b((f.fVar47) < (8.0))) != 0) && ((b((48.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) && ((b(((b(((b((f.fVar76) < (DAT_0012ef70))) != 0) || ((b((f32((f32((f.fVar71) - (f.fVar61))) / (f.fVar76))) < (DAT_0012ee90))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x250))) < (11.0))) != 0))) != 0))) != 0))) != 0) { return 4571 } else { return 4543 }
        case 4573: f.fVar76 = f32(f32((f.fVar61) - (f.fVar67))); return 4572
        case 4574: f.dVar39 = f.fVar71; return 4573
        case 4575: return 84
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep143(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4576: f.fVar83 = f32(((((f.fVar67) + (-(5.0)))) / (f.fVar67))); return 4575
        case 4577: return 82
        case 4578: if ((b(((b(((b(((b((f.fVar67) <= (5.0))) != 0) || ((b((f.fVar67) <= (5.5))) != 0))) != 0) || ((b((2.3) <= (f.fVar80))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.5))) != 0))) != 0) { return 4577 } else { return 67 }
        case 4579: return 59
        case 4580: f.fVar26 = f32(f32(((((((f.dVar75) + (-(5.6)))) / (f.dVar75))) + (f.dVar38)))); return 4579
        case 4581: f.fVar26 = f32(((f.fVar37) + (((((f.fVar67) + (-(6.0)))) / (f.fVar67))))); return 4579
        case 4582: if ((b((f.dVar75) <= (6.3))) != 0) { return 4580 } else { return 4581 }
        case 4583: if ((b((6.0) < (f.fVar67))) != 0) { return 4582 } else { return 4578 }
        case 4584: return 66
        case 4585: f.dVar36 = ((f.dVar75) + (-(6.5))); return 4584
        case 4586: if ((b((7.0) < (f.fVar67))) != 0) { return 4585 } else { return 4583 }
        case 4587: if ((b(((b((f.fVar71) < (10.0))) != 0) && ((b((f.dVar36) < (DAT_0012f138))) != 0))) != 0) { return 4586 } else { return 4574 }
        case 4588: if ((b(((b((f.param_12) <= (13.5))) != 0) || ((b(((b((0.6) <= (f.fVar70))) != 0) && ((b((0.6) <= (f.fVar31))) != 0))) != 0))) != 0) { return 4587 } else { return 82 }
        case 4589: return 79
        case 4590: if ((b(((b((f.fVar83) < (4.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar39 = DAT_0012f198; return DAT_0012f198 })(); return b((3.9) < (f.dVar30)) })()) != 0))) != 0) { return 4589 } else { return 82 }
        case 4591: if ((b(((b(((b((DAT_0012f0d0) <= (f.dVar36))) != 0) || ((b((abs(f.fVar42)) <= (readF32(f.param_1.plus(0x26c))))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x26c))) <= (DAT_0012ef38))) != 0))) != 0) { return 4588 } else { return 4590 }
        case 4592: f.dVar36 = f.fVar42; return 4591
        case 4593: f.fVar42 = f32(readF32(f.param_1.plus(0x270))); return 4592
        case 4594: return 80
        case 4595: f.dVar39 = ((f.dVar30) + (f.dVar39)); return 4594
        case 4596: if ((b(((b((DAT_0012f078) < (f.dVar30))) != 0) && ((b(((b(((b((f.dVar30) < (5.3))) != 0) && ((b((DAT_0012f010) < (f.dVar45))) != 0))) != 0) && ((b((1.0) < (f32((f.fVar67) - (f.fVar83))))) != 0))) != 0))) != 0) { return 79 } else { return 82 }
        case 4597: if ((b(((b(((b((f.fVar76) <= (5.5))) != 0) || ((b((10.5) <= (readF32(f.param_1.plus(0x174))))) != 0))) != 0) || ((b(((b((5.5) <= (f32((readF32(f.param_1.plus(0x174))) - (f.fVar83))))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (66.0))) != 0))) != 0))) != 0) { return 4593 } else { return 4596 }
        case 4598: return 81
        case 4599: f.dVar36 = ((f.dVar36) / (f.dVar75)); return 4598
        case 4600: f.dVar36 = ((f.dVar75) + (DAT_0012f0a8)); return 66
        case 4601: if ((b(((b((5.0) < (f.fVar67))) != 0) && ((b(((b(((b(((b((f.fVar80) < (1.5))) != 0) && ((b((3.9) < (readF32(f.param_1.plus(0x298))))) != 0))) != 0) && ((b((f.fVar71) < (7.0))) != 0))) != 0) && ((b((60.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0))) != 0) { return 4600 } else { return 4597 }
        case 4602: return 54
        case 4603: f.dVar38 = ((f.dVar36) + (f.dVar38)); return 4602
        case 4604: f.dVar36 = ((f.dVar39) / (f.dVar30)); return 81
        case 4605: f.dVar39 = ((f.dVar30) + (-(4.5))); return 80
        case 4606: if ((b(((b(((b((4.8) <= (f.dVar30))) != 0) || ((b((readF32(f.param_1.plus(0x2c))) <= (48.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x250))) <= (10.0))) != 0))) != 0) { return 4605 } else { return 82 }
        case 4607: if ((b(((b(((b((1.0) <= (abs(f.fVar42)))) != 0) || ((b(((b(((b((2.0) <= (f.fVar80))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (72.0))) != 0))) != 0) || ((b((8.0) <= (f32((readF32(f.param_1.plus(0x174))) - (f.fVar76))))) != 0))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar83) <= (4.5))) != 0) || ((b((DAT_0012f130) <= (f.fVar80))) != 0))) != 0) || ((b((f.dVar75) <= (5.3))) != 0))) != 0) || ((b(((b((60.0) <= (readF32(f.param_1.plus(0x2c))))) != 0) || ((b((13.0) <= (readF32(f.param_1.plus(0x250))))) != 0))) != 0))) != 0))) != 0) { return 4601 } else { return 4606 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep144(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4608: f.dVar75 = f.fVar67; return 4607
        case 4609: f.fVar80 = f32(f32((f.fVar71) - (f.fVar67))); return 4608
        case 4610: f.fVar67 = f32(readF32(f.param_1.plus(600))); return 4609
        case 4611: return 81
        case 4612: f.dVar36 = ((((f.dVar36) + (DAT_0012f0a8))) / (f.dVar36)); return 4611
        case 4613: if ((b(((b(((b((5.5) <= (f.fVar67))) != 0) || ((b((84.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x250))) <= (10.0))) != 0) || ((b((4.5) <= (readF32(f.param_1.plus(0x298))))) != 0))) != 0))) != 0) { return 4612 } else { return 82 }
        case 4614: return 79
        case 4615: return 82
        case 4616: if ((b(((b(((b(((b((f.dVar30) <= (DAT_0012f078))) != 0) || ((b((5.3) <= (f.dVar30))) != 0))) != 0) || ((b((f.dVar45) <= (DAT_0012f010))) != 0))) != 0) || ((b((f32((f.fVar67) - (f.fVar83))) <= (1.0))) != 0))) != 0) { return 4615 } else { return 4614 }
        case 4617: return 86
        case 4618: f.dVar75 = -(4.3); return 4617
        case 4619: if ((b((readF32(f.param_1.plus(0x2c))) < (60.0))) != 0) { return 4618 } else { return 4616 }
        case 4620: return 82
        case 4621: if ((b(((b((f.dVar30) < (4.3))) != 0) || ((b((9.0) < (f32((readF32(f.param_1.plus(0x174))) - (f.fVar76))))) != 0))) != 0) { return 4620 } else { return 4619 }
        case 4622: if ((b(((b((f.dVar36) <= (DAT_0012f150))) != 0) || ((b((DAT_0012ee90) <= (f32((f.fVar71) - (f.fVar67))))) != 0))) != 0) { return 4621 } else { return 4613 }
        case 4623: return 88
        case 4624: f.fVar42 = f32(f.param_12); return 4623
        case 4625: f.fVar26 = f32(f.fVar37); return 4624
        case 4626: writeF32(f.pjVar2, f32(f.fVar37)); return 4625
        case 4627: writeI32(f.pjVar4, 1); return 4626
        case 4628: writeF32(f.pjVar3, f32(f.fVar37)); return 4627
        case 4629: f.fVar37 = f32(f32(((((((f.dVar30) + (-(3.5)))) / (f.dVar30))) + (f.dVar38)))); return 4628
        case 4630: writeF32(f.pjVar2, f32(f32(((((((f.dVar30) + (-(3.3)))) / (f.dVar30))) + (f.dVar38))))); return 4627
        case 4631: if ((b((f.fVar79) <= (1.0))) != 0) { return 4629 } else { return 4630 }
        case 4632: if ((b(((b(((b((3.5) < (f.fVar83))) != 0) && ((b((f.dVar30) < (4.3))) != 0))) != 0) && ((b((DAT_0012f150) < (f.dVar36))) != 0))) != 0) { return 4631 } else { return 4622 }
        case 4633: f.dVar36 = f.fVar67; return 4632
        case 4634: return 65
        case 4635: if ((b(((b(((b(((b((3.0) <= (f32((f.fVar71) - (f.fVar67))))) != 0) || ((b(((b((7.8) <= (f.dVar29))) != 0) && ((b((7.8) <= (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0))) != 0) || ((b((f.fVar71) <= (6.5))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x174))) <= (7.8))) != 0) || ((b((11.0) <= (readF32(f.param_1.plus(0x250))))) != 0))) != 0))) != 0) { return 4634 } else { return 4633 }
        case 4636: f.fVar67 = f32(readF32(f.param_1.plus(600))); return 4635
        case 4637: if ((b(((b(((b((0.6) <= (f.dVar45))) != 0) || ((b((0.7) <= (abs(f.fVar42)))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (66.0))) != 0))) != 0) { return 65 } else { return 4636 }
        case 4638: f.dVar39 = DAT_0012f0a8; return 4637
        case 4639: f.dVar45 = f32((f.fVar76) - (f.fVar83)); return 4638
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep145(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4640: return 51
        case 4641: writeF32(f.pjVar2, f32(f.fVar37)); return 4640
        case 4642: writeI32(f.pjVar4, 1); return 63
        case 4643: writeF32(f.pjVar3, f32(f.fVar37)); return 4642
        case 4644: f.fVar37 = f32(f32(((f.dVar36) + (f.dVar38)))); return 62
        case 4645: f.dVar36 = ((((f.dVar36) + (f.dVar75))) / (f.dVar36)); return 61
        case 4646: f.dVar75 = -(5.5); return 60
        case 4647: if ((b((5.5) <= (f.fVar67))) != 0) { return 4646 } else { return 60 }
        case 4648: f.dVar75 = DAT_0012f158; return 4647
        case 4649: f.fVar37 = f32(((f.fVar37) + (((((f.fVar67) + (-(5.0)))) / (f.fVar67))))); return 62
        case 4650: return 60
        case 4651: f.dVar75 = -(5.3); return 4650
        case 4652: if ((b((5.5) <= (f.fVar67))) != 0) { return 4651 } else { return 4649 }
        case 4653: if ((b((60.0) < (readF32(f.param_1.plus(0x2c))))) != 0) { return 4648 } else { return 4652 }
        case 4654: return 82
        case 4655: if ((b(((b(((b(((b(((b(((b((f.fVar47) <= (6.0))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (6.0))) != 0))) != 0) || ((b((f.dVar36) <= (5.3))) != 0))) != 0) || ((b((DAT_0012ee90) <= (f32((f.fVar71) - (f.fVar67))))) != 0))) != 0) || ((b(((b(((b((0.85) < (f.dVar51))) != 0) && ((b((11.0) < (f.fVar80))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x19c))) < (3.5))) != 0))) != 0))) != 0) || ((b(((b(((b((60.0) < (f.fVar42))) != 0) && ((b((10.5) < (f.fVar80))) != 0))) != 0) && ((b((6.5) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0))) != 0) { return 4654 } else { return 4653 }
        case 4656: return 58
        case 4657: f.dVar75 = -(4.5); return 4656
        case 4658: return 57
        case 4659: if ((b((DAT_0012f150) < (f.dVar36))) != 0) { return 4658 } else { return 4657 }
        case 4660: if ((b((f.fVar80) < (10.0))) != 0) { return 4659 } else { return 4655 }
        case 4661: return 81
        case 4662: f.dVar36 = ((((ARR_0012f2c8[Int(b((f.fVar67) < (5.5)))]) + (f.dVar36))) / (f.dVar36)); return 4661
        case 4663: return 82
        case 4664: if ((b(((b((10.5) < (f.fVar80))) != 0) && ((b((6.5) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) { return 4663 } else { return 4662 }
        case 4665: if ((b(((b(((b((f32((f.fVar71) - (f.fVar67))) < (DAT_0012f070))) != 0) && ((b((72.0) < (f.fVar42))) != 0))) != 0) && ((b(((b((f32((f.fVar61) - (f.fVar67))) < (1.0))) != 0) && ((b((readF32(f.param_1.plus(0x2c))) < (60.0))) != 0))) != 0))) != 0) { return 4664 } else { return 4660 }
        case 4666: return 88
        case 4667: f.fVar42 = f32(f.param_12); return 4666
        case 4668: f.fVar37 = f32(f.fVar26); return 4667
        case 4669: writeF32(f.pjVar2, f32(f.fVar26)); return 4668
        case 4670: writeI32(f.pjVar4, 1); return 4669
        case 4671: writeF32(f.pjVar3, f32(f.fVar26)); return 4670
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep146(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4672: f.fVar26 = f32(((f.fVar37) + (((((f.fVar67) + (-(5.0)))) / (f.fVar67))))); return 59
        case 4673: f.fVar26 = f32(f32(((((((f.dVar36) + (f.dVar75))) / (f.dVar36))) + (f.dVar38)))); return 59
        case 4674: f.dVar75 = -(5.3); return 58
        case 4675: if ((b(((b(((b((f.fVar47) <= (6.0))) != 0) || ((b((f.fVar67) <= (5.5))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x174))) <= (10.0))) != 0))) != 0) { return 57 } else { return 4674 }
        case 4676: if ((b(((b((5.0) < (f.fVar67))) != 0) && ((b((f.fVar42) < (60.0))) != 0))) != 0) { return 4675 } else { return 4665 }
        case 4677: f.fVar42 = f32(readF32(f.param_1.plus(0x1b0))); return 4676
        case 4678: return 64
        case 4679: if ((b(((b((f.dVar36) <= (DAT_0012f078))) != 0) || ((b(((b((readF32(f.param_1.plus(0x298))) <= (4.3))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar80 = f32(readF32(f.param_1.plus(0x250))); return f32(readF32(f.param_1.plus(0x250))) })(); return b((13.0) <= (f.fVar80)) })()) != 0))) != 0))) != 0) { return 4678 } else { return 4677 }
        case 4680: f.dVar36 = f.fVar67; return 4679
        case 4681: f.fVar67 = f32(readF32(f.param_1.plus(600))); return 4680
        case 4682: if ((b(((b((f.fVar71) < (8.0))) != 0) && ((b((4.5) < (f.fVar76))) != 0))) != 0) { return 4681 } else { return 64 }
        case 4683: f.fVar71 = f32(readF32(f.param_1.plus(0x254))); return 4682
        case 4684: return 87
        case 4685: writeI32(f.pjVar4, 1); return 4684
        case 4686: writeF32(f.pjVar3, f32(f.fVar26)); return 4685
        case 4687: f.fVar26 = f32(f32(f.dVar38)); return 55
        case 4688: f.dVar38 = ((f.dVar38) * (DAT_0012ee78)); return 54
        case 4689: return 82
        case 4690: if ((b(((b(((b(((b((f.fVar67) < (3.9))) != 0) && ((b(((b((f.dVar75) < (7.8))) != 0) && ((b(((b((8.5) < (f.fVar47))) != 0) || ((b((f.fVar67) < (3.0))) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b(((b((f.fVar47) < (8.5))) != 0) || ((b((readF32(f.param_1.plus(0x298))) < (3.5))) != 0))) != 0) && ((b(((b((39.0) < (f.fVar71))) != 0) && ((b((f.fVar67) < (3.9))) != 0))) != 0))) != 0) || ((b(((b((8.2) < (f.dVar29))) != 0) && ((b(((b((8.2) < (f.dVar75))) != 0) && ((b((f.fVar79) < (2.0))) != 0))) != 0))) != 0))) != 0))) != 0) || ((b(((b((f.dVar30) < (DAT_0012f030))) != 0) && ((b(((b(((b((7.0) < (f.fVar47))) != 0) && ((b((7.0) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x298))) < (2.9))) != 0))) != 0))) != 0))) != 0) { return 4689 } else { return 4688 }
        case 4691: return 82
        case 4692: if ((b(((b((f.fVar79) < (2.0))) != 0) && ((b(((b((39.0) < (f.fVar71))) != 0) && ((b((f.fVar67) < (3.9))) != 0))) != 0))) != 0) { return 4691 } else { return 4690 }
        case 4693: return 56
        case 4694: if ((b(((b(((b((f.dVar75) <= (DAT_0012ef68))) != 0) || ((b(((b(((b((f.fVar83) <= (3.0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar71 = f32(readF32(f.param_1.plus(0x1b0))); return f32(readF32(f.param_1.plus(0x1b0))) })(); return b((48.0) <= (f.fVar71)) })()) != 0))) != 0) || ((b((DAT_0012f048) <= (f.dVar30))) != 0))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar67 = f32(readF32(f.param_1.plus(0x19c))); return f32(readF32(f.param_1.plus(0x19c))) })(); return b(((b((f.fVar67) <= (2.4))) != 0) || ((b((f32((f.fVar76) - (f.fVar83))) <= (DAT_0012f040))) != 0)) })()) != 0))) != 0) { return 4693 } else { return 4692 }
        case 4695: f.dVar75 = readF32(f.param_1.plus(0x1f8)); return 4694
        case 4696: if ((b(((b((DAT_0012ee88) < (f.dVar51))) != 0) && ((b((DAT_0012ef68) < (f.dVar29))) != 0))) != 0) { return 4695 } else { return 56 }
        case 4697: f.dVar29 = f.fVar47; return 4696
        case 4698: if ((b(((b(((b(((b(((b((f.fVar47) <= (8.5))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (8.5))) != 0))) != 0) || ((b(((b((f.dVar51) <= (DAT_0012ee88))) != 0) || ((b(((b((readF32(f.param_1.plus(600))) <= (7.8))) != 0) || ((b((f.fVar83) <= (6.0))) != 0))) != 0))) != 0))) != 0) || ((b(((b((72.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (3.9))) != 0))) != 0))) != 0) && ((b(((b(((b(((b(((b((f.fVar47) <= (7.5))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (7.5))) != 0))) != 0) || ((b((readF32(f.param_1.plus(600))) <= (8.0))) != 0))) != 0) || ((b(((b((f.fVar83) <= (9.0))) != 0) || ((b((42.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x298))) <= (4.5))) != 0))) != 0))) != 0) { return 4697 } else { return 4440 }
        case 4699: f.fVar47 = f32(readF32(f.param_1.plus(0x1fc))); return 4698
        case 4700: f.fVar42 = f32(f.param_12); return 88
        case 4701: f.fVar37 = f32(f.fVar26); return 4700
        case 4702: writeF32(f.pjVar2, f32(f.fVar26)); return 4701
        case 4703: writeI32(f.pjVar4, 1); return 4702
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep147(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4704: writeF32(f.pjVar3, f32(f.fVar26)); return 4703
        case 4705: f.fVar26 = f32(f32(((f.dVar30) + (f.dVar38)))); return 4704
        case 4706: f.dVar30 = ((((f.dVar30) + (-(3.9)))) / (f.dVar30)); return 83
        case 4707: writeI32(f.pjVar4, 1); return 4702
        case 4708: writeF32(f.pjVar3, f32(f.fVar26)); return 85
        case 4709: f.fVar26 = f32(f32(((((((f.dVar30) + (-(3.5)))) / (f.dVar30))) + (f.dVar38)))); return 4708
        case 4710: return 55
        case 4711: f.fVar26 = f32(f32((f.fVar37) + (f.fVar83))); return 4710
        case 4712: f.fVar83 = f32(((((f.fVar83) + (-(3.0)))) / (f.fVar83))); return 84
        case 4713: return 82
        case 4714: if ((b((f.fVar83) <= (3.0))) != 0) { return 4713 } else { return 4712 }
        case 4715: if ((b((f.fVar83) <= (3.5))) != 0) { return 4714 } else { return 4709 }
        case 4716: if ((b((3.9) < (f.dVar30))) != 0) { return 4706 } else { return 4715 }
        case 4717: return 53
        case 4718: if ((b(((b(((b(((b((84.0) <= (readF32(f.param_1.plus(0x2c))))) != 0) || ((b((readF32(f.param_1.plus(0x1fc))) <= (8.0))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1f8))) <= (8.0))) != 0) || ((b(((b(((b((4.5) <= (f.fVar83))) != 0) || ((b((f.dVar30) <= (2.8))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x19c))) <= (DAT_0012ee90))) != 0))) != 0))) != 0))) != 0) || ((b((39.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) { return 4717 } else { return 4716 }
        case 4719: f.fVar42 = f32(f.param_12); return 88
        case 4720: f.fVar37 = f32(f.fVar26); return 4719
        case 4721: writeF32(f.pjVar2, f32(f.fVar26)); return 4720
        case 4722: writeI32(f.pjVar4, 1); return 87
        case 4723: writeF32(f.pjVar3, f32(f.fVar26)); return 4722
        case 4724: f.fVar26 = f32(f32(((((((f.dVar30) + (f.dVar75))) / (f.dVar30))) + (f.dVar38)))); return 4723
        case 4725: f.dVar75 = -(2.8); return 86
        case 4726: return 82
        case 4727: if ((b(((b((readF32(f.param_1.plus(0x1fc))) < (8.5))) != 0) && ((b((39.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) { return 4726 } else { return 4725 }
        case 4728: if ((b(((b(((b(((b(((b((60.0) <= (readF32(f.param_1.plus(0x2c))))) != 0) || ((b((readF32(f.param_1.plus(0x1fc))) <= (7.8))) != 0))) != 0) || ((b((3.5) <= (f.fVar83))) != 0))) != 0) || ((b(((b((f.fVar83) <= (3.0))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (7.8))) != 0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x19c))) <= (2.8))) != 0))) != 0) { return 4718 } else { return 4727 }
        case 4729: if ((b((f.dVar51) <= (DAT_0012f070))) != 0) { return 53 } else { return 4728 }
        case 4730: f.dVar30 = f.fVar83; return 4729
        case 4731: f.dVar51 = f.fVar79; return 4730
        case 4732: f.fVar79 = f32(f32((f.fVar79) - (f.fVar83))); return 4731
        case 4733: f.fVar83 = f32(readF32(f.param_1.plus(0x194))); return 4732
        case 4734: if ((b((f.fVar42) < (1.0))) != 0) { return 4434 } else { return 52 }
        case 4735: f.fVar42 = f32(f32((f.fVar79) - (f.fVar76))); return 4734
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep148(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4736: f.dVar38 = f.fVar37; return 4735
        case 4737: f.pjVar4 = f.param_1.plus(0x198); return 4736
        case 4738: f.fVar76 = f32(readF32(f.param_1.plus(0x178))); return 4737
        case 4739: f.fVar79 = f32(readF32(f.param_1.plus(0x160))); return 4738
        case 4740: return 82
        case 4741: if ((b(((b(((b((f.dVar28) <= (11.2))) != 0) && ((b((f.param_12) <= (10.5))) != 0))) != 0) || ((b((2) < (readI32(f.param_1.plus(0x234))))) != 0))) != 0) { return 4740 } else { return 4739 }
        case 4742: f.fVar76 = f32(readF32(f.param_1.plus(0x270))); return 4364
        case 4743: f.fVar79 = f32(readF32(f.param_1.plus(0x26c))); return 4742
        case 4744: return 88
        case 4745: if ((b((f.iVar20) == (1))) != 0) { return 4744 } else { return 89 }
        case 4746: if ((b(((b(((b((f.iVar5) == (0))) != 0) && ((b((f.iVar20) == (0))) != 0))) != 0) && ((b(uLt(((f.param_14) &- (0x361)), 0x7e0))) != 0))) != 0) { return 4741 } else { return 4745 }
        case 4747: f.iVar20 = readI32(f.param_1.plus(0x198)); return 4746
        case 4748: f.iVar5 = readI32(f.param_1.plus(0x278)); return 4747
        case 4749: f.pjVar3 = f.param_1.plus(0x230); return 4748
        case 4750: f.fVar26 = f32(f.fVar37); return 47
        case 4751: writeI32(f.param_1.plus(0x234), 1); return 4750
        case 4752: writeF32(f.param_1.plus(0x22c), f32(f.fVar37)); return 4751
        case 4753: return 46
        case 4754: if ((b(((b(((b(((b((5.3) <= (f.fVar76))) != 0) || ((b((f.fVar79) <= (f.fVar34))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x250))) <= (10.0))) != 0))) != 0) && ((b(((b(((b((5.3) <= (f.fVar76))) != 0) || ((b((f.fVar79) <= (0.3))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x250))) <= (12.0))) != 0))) != 0))) != 0) { return 4753 } else { return 4752 }
        case 4755: f.fVar79 = f32(f32((f.fVar76) + (f32((f32((readF32(f.param_1.plus(0x254))) - (f.fVar61))) - (f.fVar61))))); return 4754
        case 4756: f.fVar76 = f32(readF32(f.param_1.plus(600))); return 4755
        case 4757: return 47
        case 4758: if ((b(((b((3.0) <= (readF32(f.param_1.plus(0x194))))) != 0) || ((b((readF32(f.param_1.plus(0x1b0))) <= (66.0))) != 0))) != 0) { return 4757 } else { return 4752 }
        case 4759: if ((b((readI32(f.param_1.plus(0x198))) == (0))) != 0) { return 4756 } else { return 46 }
        case 4760: f.fVar26 = f32(f.fVar37); return 47
        case 4761: writeF32(f.pjVar2, f32(f.fVar37)); return 4760
        case 4762: if ((b(((b((readF32(f.param_1.plus(0x1fc))) <= (8.5))) != 0) || ((b(((b((readF32(f.param_1.plus(0x1b0))) <= (72.0))) != 0) || ((b((readI32(f.param_1.plus(0x198))) != (0))) != 0))) != 0))) != 0) { return 4759 } else { return 4761 }
        case 4763: if ((b(((b((f.fVar37) < (f.fVar26))) != 0) && ((b((readI32(f.param_1.plus(0x234))) < (2))) != 0))) != 0) { return 4762 } else { return 47 }
        case 4764: f.pjVar2 = f.param_1.plus(0x22c); return 4763
        case 4765: f.fVar37 = f32(readF32(f.param_1.plus(0x230))); return 4764
        case 4766: f.fVar26 = f32(readF32(f.param_1.plus(0x22c))); return 4765
        case 4767: f.local_1a0 = f.param_1.plus(0x220); return 4766
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep149(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4768: writeI32(f.param_1.plus(0x22c), readI32(f.param_1.plus(0x230))); return 45
        case 4769: if ((b((f.iVar5) < (1))) != 0) { return 12 } else { return 45 }
        case 4770: if ((b((readI32(f.param_1.plus(0x198))) == (0))) != 0) { return 11 } else { return 45 }
        case 4771: f.iVar5 = f.iVar24; return 4770
        case 4772: return 21
        case 4773: if ((b((0xb3) < (f.param_14))) != 0) { return 4772 } else { return 10 }
        case 4774: f.bVar16 = b((0) != 0); return 9
        case 4775: writeF32(f.param_1.plus(0x22c), f32(f32(((f.fVar37) * (f.dVar38))))); return 8
        case 4776: f.dVar38 = DAT_0012eeb0; return 7
        case 4777: f.bVar14 = b((1) != 0); return 4776
        case 4778: f.fVar37 = f32(readF32(f.param_1.plus(0x230))); return 4777
        case 4779: return 17
        case 4780: if ((b(((b((0x11f) < (f.param_14))) != 0) || ((b((f.iVar24) != (1))) != 0))) != 0) { return 4779 } else { return 4778 }
        case 4781: f.bVar14 = b((b((f.param_14) < (0x120))) != 0); return 4780
        case 4782: f.bVar16 = b((b((f.iVar24) == (1))) != 0); return 4781
        case 4783: writeI32(f.param_1.plus(0x220), 1); return 6
        case 4784: f.iVar24 = 1; return 4783
        case 4785: return 18
        case 4786: f.iVar24 = 0; return 4785
        case 4787: f.bVar14 = b((b((f.param_14) < (0x120))) != 0); return 4786
        case 4788: writeI32(f.param_1.plus(0x22c), readI32(f.param_1.plus(0x230))); return 4787
        case 4789: writeI32(f.param_1.plus(0x220), 0); return 4788
        case 4790: return 6
        case 4791: f.iVar24 = readI32(f.param_1.plus(0x220)); return 4790
        case 4792: if ((b(((b((1.0) < (f32((readF32(f.param_1.plus(0x1fc))) - (readF32(f.param_1.plus(0x1f8))))))) != 0) && ((b((readF32(f.param_1.plus(0x250))) < (16.0))) != 0))) != 0) { return 4791 } else { return 4 }
        case 4793: return 6
        case 4794: return 15
        case 4795: if ((b((0x35f) < (f.param_14))) != 0) { return 4794 } else { return 4793 }
        case 4796: return 4
        case 4797: if ((b(((b((f.iVar24) == (1))) != 0) && ((b((16.0) < (readF32(f.param_1.plus(0x250))))) != 0))) != 0) { return 4796 } else { return 4795 }
        case 4798: f.iVar24 = readI32(f.param_1.plus(0x220)); return 4797
        case 4799: if ((b((f.fVar37) <= (3.5))) != 0) { return 3 } else { return 4792 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep150(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4800: return 1
        case 4801: if ((b((0x240) < (f.param_14))) != 0) { return 4800 } else { return 2 }
        case 4802: if ((b(((b(((b(((b((f.fVar25) <= (DAT_0012ee90))) != 0) || ((b((11.5) <= (f.param_12))) != 0))) != 0) || ((b((f.param_12) <= (0.0))) != 0))) != 0) || ((b((0x35f) < (f.param_14))) != 0))) != 0) { return 4801 } else { return 5 }
        case 4803: return 16
        case 4804: writeI32(f.param_1.plus(0x234), 1); return 4803
        case 4805: writeI32(f.param_1.plus(0x278), 1); return 4804
        case 4806: if ((b(((b((f32((readF32(f.param_1.plus(0x160))) - (readF32(f.param_1.plus(0x194))))) <= (2.0))) != 0) || ((b((60.0) <= (f.fVar76))) != 0))) != 0) { return 4805 } else { return 4803 }
        case 4807: writeI32(f.param_1.plus(0x234), 2); return 4803
        case 4808: writeF32(f.param_1.plus(0x22c), f32(f32(((((f.dVar38) + (1.0))) * (readF32(f.param_1.plus(0x230))))))); return 4803
        case 4809: writeI32(f.param_1.plus(0x234), f.uVar27); return 4808
        case 4810: f.dVar38 = ((Double((((f.param_14) / (0x120))))) * (DAT_0012f0b8)); return 4809
        case 4811: f.uVar27 = 2; return 4810
        case 4812: f.uVar27 = 1; return 4810
        case 4813: if ((b((36.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0) { return 4811 } else { return 4812 }
        case 4814: if ((f.bVar14) != 0) { return 4807 } else { return 4813 }
        case 4815: writeI32(f.param_1.plus(0x278), 1); return 4814
        case 4816: f.bVar14 = b((b((DAT_0012ef60) <= (f32((readF32(f.param_1.plus(0x28))) / (f.fVar37))))) != 0); return 4815
        case 4817: if ((b(((b((0.75) <= (f32((f.fVar79) / (f.fVar37))))) != 0) || ((b((readI32(f.param_1.plus(0x198))) != (0))) != 0))) != 0) { return 4806 } else { return 4816 }
        case 4818: if ((b(((b(((b(((b(((b((readF32(f.param_1.plus(0x1fc))) <= (8.5))) != 0) && ((b((48.0) <= (f.fVar76))) != 0))) != 0) || ((b((84.0) <= (f.fVar76))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x194))) <= (DAT_0012f030))) != 0) || ((b((42.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0))) != 0) && ((b(((b(((b(((b((readF32(f.param_1.plus(0x1fc))) <= (8.0))) != 0) || ((b((60.0) <= (f.fVar76))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x194))) <= (DAT_0012f050))) != 0))) != 0) || ((b(((b((48.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0) || ((b((f32((readF32(f.param_1.plus(0x160))) - (readF32(f.param_1.plus(0x194))))) <= (DAT_0012ee90))) != 0))) != 0))) != 0))) != 0) { return 4817 } else { return 4803 }
        case 4819: f.fVar76 = f32(readF32(f.param_1.plus(0x2c))); return 4818
        case 4820: return 3
        case 4821: return 2
        case 4822: if ((b((f.param_14) < (0x360))) != 0) { return 4821 } else { return 4820 }
        case 4823: if ((b(((b(((b((f.fVar37) <= (f.fVar79))) != 0) || ((b((f32((f.fVar37) - (f.fVar79))) <= (0.5))) != 0))) != 0) || ((b((f32((f32((f.fVar37) - (f.fVar79))) / (f.fVar37))) <= (DAT_0012eef8))) != 0))) != 0) { return 4822 } else { return 4819 }
        case 4824: f.fVar79 = f32(readF32(f.param_1.plus(0x24))); return 4823
        case 4825: return 5
        case 4826: if ((b((f.param_14) < (0x360))) != 0) { return 4825 } else { return 1 }
        case 4827: if ((b((f.fVar37) < (3.5))) != 0) { return 4826 } else { return 4802 }
        case 4828: f.fVar37 = f32(readF32(f.param_1.plus(0x19c))); return 4827
        case 4829: return 13
        case 4830: if ((b((5) < (f.param_14))) != 0) { return 4829 } else { return 0 }
        case 4831: f.bVar15 = b((0) != 0); return 4830
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep151(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4832: return 16
        case 4833: writeI32(f.param_1.plus(0x220), 1); return 4832
        case 4834: writeI32(f.param_1.plus(0x234), 1); return 4833
        case 4835: writeI32(f.param_1.plus(0x278), 1); return 4834
        case 4836: if ((b((42.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0) { return 4835 } else { return 4832 }
        case 4837: f.bVar15 = b((1) != 0); return 4836
        case 4838: return 13
        case 4839: f.bVar15 = b((1) != 0); return 4838
        case 4840: if ((b(((b(((b((readF32(f.param_1.plus(0x28))) <= (readF32(f.param_1.plus(0x24))))) != 0) || ((b((f32((readF32(f.param_1.plus(0x28))) / (readF32(f.param_1.plus(0x24))))) <= (1.2))) != 0))) != 0) || ((b((9.0) <= (readF32(f.param_1.plus(0x1fc))))) != 0))) != 0) { return 4839 } else { return 4837 }
        case 4841: if ((b(uLt(((f.param_14) &- (0x121)), 0x11f))) != 0) { return 4840 } else { return 4831 }
        case 4842: f.bVar12 = b((b((0x120) < (f.param_14))) != 0); return 4841
        case 4843: f.bVar1 = b((b((f.param_14) < (0x240))) != 0); return 4842
        case 4844: return 12
        case 4845: if ((b((f.iVar24) == (0))) != 0) { return 4844 } else { return 45 }
        case 4846: return 11
        case 4847: f.iVar5 = readI32(f.param_1.plus(0x278)); return 4846
        case 4848: return 45
        case 4849: if ((b(((b(((b((0) < (f.iVar24))) != 0) || ((b((f.iVar5) != (0))) != 0))) != 0) || ((b(((b((readI32(f.param_1.plus(0x234))) == (2))) != 0) && ((b((readF32(f.param_1.plus(0x22c))) < (readF32(f.param_1.plus(0x230))))) != 0))) != 0))) != 0) { return 4848 } else { return 4847 }
        case 4850: return 45
        case 4851: return 43
        case 4852: return 41
        case 4853: if ((b((f.param_12) <= (11.0))) != 0) { return 4852 } else { return 4851 }
        case 4854: if ((b(((b((f.iVar5) == (0))) != 0) && ((b(((b((f.fVar61) <= (8.0))) != 0) || ((b((readF32(f.param_1.plus(0x194))) <= (8.0))) != 0))) != 0))) != 0) { return 4853 } else { return 4850 }
        case 4855: if ((b(((b(((b((f.param_13) == (0.5))) != 0) && ((b((f.param_12) < (11.0))) != 0))) != 0) && ((b((0xc60) < (f.param_14))) != 0))) != 0) { return 4854 } else { return 4849 }
        case 4856: return 42
        case 4857: f.fVar37 = f32(((f.param_12) + (-(9.0)))); return 4856
        case 4858: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4857
        case 4859: f.fVar37 = f32(((f.param_12) + (-(8.0)))); return 4856
        case 4860: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4859
        case 4861: return 45
        case 4862: f.fVar34 = f32(0.5); return 4861
        case 4863: writeI32(f.param_1.plus(0x22c), readI32(f.param_1.plus(0x230))); return 4862
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep152(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4864: if ((b((f.param_12) <= (7.0))) != 0) { return 4863 } else { return 4860 }
        case 4865: if ((b((8.0) < (f.param_12))) != 0) { return 4858 } else { return 4864 }
        case 4866: return 32
        case 4867: f.dVar38 = ((f.param_12) + (-(10.0))); return 4866
        case 4868: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4867
        case 4869: if ((b((9.0) < (f.param_12))) != 0) { return 4868 } else { return 4865 }
        case 4870: return 31
        case 4871: f.fVar37 = f32(((f.param_12) + (-(11.0)))); return 4870
        case 4872: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4871
        case 4873: if ((b((10.0) < (f.param_12))) != 0) { return 4872 } else { return 4869 }
        case 4874: return 32
        case 4875: f.dVar38 = ((f.dVar38) + (-(11.5))); return 4874
        case 4876: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4875
        case 4877: if ((b((11.0) < (f.param_12))) != 0) { return 43 } else { return 4873 }
        case 4878: if ((b(((b(((b(((b((3.0) < (f.fVar25))) != 0) && ((b((f.param_11) < (14.5))) != 0))) != 0) && ((b((f.param_12) < (11.5))) != 0))) != 0) && ((b(((b((f.param_13) == (0.5))) != 0) && ((b((f.iVar5) == (0))) != 0))) != 0))) != 0) { return 4877 } else { return 4855 }
        case 4879: return 45
        case 4880: f.fVar34 = f32(f.fVar26); return 4879
        case 4881: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) * (f.dVar75))))); return 4880
        case 4882: f.dVar38 = Foundation.exp(((((f.fVar37) * (DAT_0012f0d8))) * (f.dVar75))); return 4881
        case 4883: f.dVar75 = f.fVar34; return 4882
        case 4884: f.fVar37 = f32(((f.param_12) + (-(10.0)))); return 42
        case 4885: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4884
        case 4886: return 25
        case 4887: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) * (f.dVar75))))); return 4886
        case 4888: f.dVar38 = Foundation.exp(((((f.fVar26) * (DAT_0012f0d8))) * (f.dVar75))); return 4887
        case 4889: f.dVar75 = f.fVar34; return 4888
        case 4890: f.fVar26 = f32(((f.param_12) + (-(8.0)))); return 4889
        case 4891: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4890
        case 4892: return 25
        case 4893: writeI32(f.param_1.plus(0x22c), readI32(f.param_1.plus(0x230))); return 4892
        case 4894: if ((b((f.param_12) <= (7.0))) != 0) { return 4893 } else { return 4891 }
        case 4895: f.fVar26 = f32(((f.param_12) + (-(9.0)))); return 4889
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep153(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4896: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4895
        case 4897: if ((b((f.param_12) <= (8.0))) != 0) { return 4894 } else { return 4896 }
        case 4898: if ((b((f.param_12) <= (9.0))) != 0) { return 4897 } else { return 4885 }
        case 4899: f.fVar37 = f32(((f.param_12) + (-(11.0)))); return 42
        case 4900: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4899
        case 4901: if ((b((f.param_12) <= (10.0))) != 0) { return 4898 } else { return 4900 }
        case 4902: return 39
        case 4903: if ((b((11.0) < (f.param_12))) != 0) { return 4902 } else { return 41 }
        case 4904: return 45
        case 4905: if ((b(((b((8.0) < (f.fVar61))) != 0) && ((b((8.0) < (readF32(f.param_1.plus(0x194))))) != 0))) != 0) { return 4904 } else { return 4903 }
        case 4906: if ((b(((b(((b(((b((f.param_12) < (10.5))) != 0) && ((b((DAT_0012f068) < (f.dVar30))) != 0))) != 0) && ((b((f.param_11) < (14.5))) != 0))) != 0) && ((b(((b(((b((DAT_0012eef8) < (abs(f32((f.fVar76) + (f.param_12)))))) != 0) && ((b((f.param_13) == (0.5))) != 0))) != 0) && ((b(((b((readI32(f.param_1.plus(0x234))) == (0))) != 0) && ((b((f.iVar5) == (0))) != 0))) != 0))) != 0))) != 0) { return 4905 } else { return 4878 }
        case 4907: return 45
        case 4908: f.fVar34 = f32(f.fVar26); return 4907
        case 4909: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) * (f.dVar75))))); return 4908
        case 4910: f.dVar38 = Foundation.exp(((((f.dVar38) * (DAT_0012f0d8))) * (f.dVar75))); return 4909
        case 4911: f.dVar75 = f.fVar34; return 4910
        case 4912: f.dVar38 = ((f.dVar38) + (-(11.5))); return 4911
        case 4913: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4912
        case 4914: f.dVar38 = ((f.param_12) + (-(11.0))); return 4911
        case 4915: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4914
        case 4916: if ((b((10.5) <= (f.param_12))) != 0) { return 4913 } else { return 4915 }
        case 4917: return 28
        case 4918: f.dVar38 = ((f.dVar38) + (f.dVar75)); return 4917
        case 4919: f.dVar75 = -(9.2); return 4918
        case 4920: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4919
        case 4921: return 40
        case 4922: f.dVar75 = -(8.2); return 4921
        case 4923: return 37
        case 4924: if ((b((f.param_12) <= (7.0))) != 0) { return 4923 } else { return 4922 }
        case 4925: if ((b((f.param_12) <= (8.0))) != 0) { return 4924 } else { return 4920 }
        case 4926: f.dVar75 = -(9.5); return 4918
        case 4927: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4926
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep154(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4928: return 24
        case 4929: f.dVar75 = ((f.dVar38) + (f.dVar75)); return 4928
        case 4930: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4929
        case 4931: f.dVar75 = -(10.2); return 40
        case 4932: return 25
        case 4933: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) * (f.dVar75))))); return 4932
        case 4934: f.dVar38 = Foundation.exp(((((((f.param_12) + (-(10.0)))) * (DAT_0012f0d8))) * (f.dVar75))); return 4933
        case 4935: f.dVar75 = readF32(f.param_1.plus(0x230)); return 4934
        case 4936: if ((b(((b((DAT_0012f100) < (f.dVar28))) != 0) || ((b((DAT_0012f108) < (f.dVar75))) != 0))) != 0) { return 4935 } else { return 4931 }
        case 4937: if ((b((9.5) <= (f.param_12))) != 0) { return 4936 } else { return 4927 }
        case 4938: if ((b((f.param_12) <= (9.0))) != 0) { return 4925 } else { return 4937 }
        case 4939: if ((b((f.param_12) <= (10.0))) != 0) { return 4938 } else { return 4916 }
        case 4940: return 31
        case 4941: f.fVar37 = f32(((f.param_12) + (-(12.0)))); return 4940
        case 4942: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4941
        case 4943: if ((b((11.0) < (f.param_12))) != 0) { return 39 } else { return 4939 }
        case 4944: if ((b(((b((f.fVar61) <= (8.0))) != 0) || ((b((readF32(f.param_1.plus(0x194))) <= (8.0))) != 0))) != 0) { return 4943 } else { return 4907 }
        case 4945: if ((b(((b(((b(((b((f.param_12) < (11.0))) != 0) && ((b((3.0) < (f.fVar25))) != 0))) != 0) && ((b(((b((f.param_11) < (14.5))) != 0) || ((b(((b((f.dVar29) < (6.3))) != 0) && ((b((7.5) < (f.fVar83))) != 0))) != 0))) != 0))) != 0) && ((b(((b((f.param_13) == (0.5))) != 0) && ((b((f.iVar5) == (0))) != 0))) != 0))) != 0) { return 4944 } else { return 4906 }
        case 4946: return 25
        case 4947: writeI32(f.param_1.plus(0x22c), readI32(f.param_1.plus(0x230))); return 4946
        case 4948: return 22
        case 4949: f.dVar38 = ((((f.fVar79) * (DAT_0012f0d8))) * (f.dVar75)); return 4948
        case 4950: f.dVar75 = f.fVar34; return 4949
        case 4951: f.fVar79 = f32(((f.param_10) + (-(10.0)))); return 36
        case 4952: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4951
        case 4953: return 24
        case 4954: f.dVar75 = ((f.dVar28) + (f.dVar75)); return 4953
        case 4955: f.dVar75 = -(10.5); return 35
        case 4956: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4955
        case 4957: if ((b((9.5) < (f.param_10))) != 0) { return 4956 } else { return 4952 }
        case 4958: if ((b((9.0) < (f.param_10))) != 0) { return 4957 } else { return 37 }
        case 4959: return 27
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep155(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4960: f.dVar38 = ((((((f.param_10) + (-(11.0)))) * (DAT_0012f0d8))) * (f.dVar75)); return 4959
        case 4961: f.dVar75 = readF32(f.param_1.plus(0x230)); return 4960
        case 4962: return 30
        case 4963: if ((b((10.5) < (f.param_10))) != 0) { return 4962 } else { return 4961 }
        case 4964: if ((b((10.0) < (f.param_10))) != 0) { return 4963 } else { return 4958 }
        case 4965: return 24
        case 4966: f.dVar75 = ((f.dVar28) + (f.dVar75)); return 4965
        case 4967: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4966
        case 4968: f.dVar75 = f.dVar29; return 34
        case 4969: if ((b(((b((DAT_0012f0f8) < (f.dVar28))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar75 = DAT_0012f0e0; return DAT_0012f0e0 })(); return b((10.5) <= (f.param_12)) })()) != 0))) != 0) { return 4968 } else { return 34 }
        case 4970: return 36
        case 4971: f.fVar79 = f32(f32((f.param_10) + (f.fVar79))); return 4970
        case 4972: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4971
        case 4973: return 35
        case 4974: f.dVar75 = -(12.2); return 4973
        case 4975: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4974
        case 4976: if ((b((11.5) <= (f.param_10))) != 0) { return 4975 } else { return 33 }
        case 4977: return 34
        case 4978: if ((b((11.5) <= (f.param_10))) != 0) { return 4977 } else { return 33 }
        case 4979: if ((b((10.2) <= (f.dVar38))) != 0) { return 4976 } else { return 4978 }
        case 4980: if ((b((f.param_10) <= (12.0))) != 0) { return 4979 } else { return 4969 }
        case 4981: return 23
        case 4982: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) * (f.dVar75))))); return 4981
        case 4983: f.dVar38 = Foundation.exp(((((((f.param_10) + (-(12.0)))) * (DAT_0012f0d8))) * (f.dVar75))); return 4982
        case 4984: f.dVar75 = readF32(f.param_1.plus(0x230)); return 4983
        case 4985: return 33
        case 4986: return 24
        case 4987: f.dVar75 = ((f.dVar28) + (-(11.5))); return 4986
        case 4988: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 4987
        case 4989: if ((b(((b((5.0) <= (f.fVar37))) != 0) || ((b((f.fVar83) <= (6.5))) != 0))) != 0) { return 4988 } else { return 4985 }
        case 4990: if ((b(((b((f.param_10) <= (11.5))) != 0) && ((b((10.5) <= (f.param_12))) != 0))) != 0) { return 4989 } else { return 4984 }
        case 4991: if ((b(((b((f.dVar28) <= (DAT_0012f0f0))) != 0) || ((b((abs(f32((f.fVar76) + (f.param_12)))) <= (0.3))) != 0))) != 0) { return 4990 } else { return 4980 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep156(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 4992: return 33
        case 4993: if ((b((f.param_10) <= (11.5))) != 0) { return 4992 } else { return 34 }
        case 4994: if ((b(((b((10.5) <= (f.param_12))) != 0) || ((b((DAT_0012ef60) <= (f32((f.fVar37) - (readF32(f.param_1.plus(0x194))))))) != 0))) != 0) { return 4991 } else { return 4993 }
        case 4995: f.dVar75 = f.dVar29; return 4994
        case 4996: f.dVar29 = -(12.5); return 4995
        case 4997: if ((b((11.0) < (f.param_10))) != 0) { return 4996 } else { return 4964 }
        case 4998: return 45
        case 4999: if ((b(((b(((b((12.0) < (f.param_10))) != 0) && ((b((10.5) < (f.param_12))) != 0))) != 0) || ((b(((b((8.0) < (f.fVar61))) != 0) && ((b((8.0) < (readF32(f.param_1.plus(0x194))))) != 0))) != 0))) != 0) { return 4998 } else { return 4997 }
        case 5000: return 38
        case 5001: if ((b(((b(((b(((b((9.0) <= (f.fVar61))) != 0) || ((b(((b((13.0) <= (f.param_11))) != 0) && ((b((DAT_0012f0e8) <= (f.dVar38))) != 0))) != 0))) != 0) || ((b((14.5) <= (f.param_11))) != 0))) != 0) || ((b(((b(((b((11.0) <= (f.param_12))) != 0) || ((b(((b(((b((DAT_0012f0e8) <= (f.dVar38))) != 0) && ((b((f32((f.fVar76) + (f.param_12))) <= (DAT_0012f018))) != 0))) != 0) && ((b((5.3) <= (f.dVar29))) != 0))) != 0))) != 0) || ((b(((b((readI32(f.param_1.plus(0x234))) != (0))) != 0) || ((f.bVar13) != 0))) != 0))) != 0))) != 0) { return 5000 } else { return 4999 }
        case 5002: if ((b((2.3) < (f.dVar30))) != 0) { return 5001 } else { return 38 }
        case 5003: return 12
        case 5004: if ((b(((b(((b(((b(((b((5.5) < (f.fVar37))) != 0) && ((b((f.param_12) < (10.5))) != 0))) != 0) && ((b((f.fVar83) < (8.0))) != 0))) != 0) && ((b(((b((readF32(f.param_1.plus(0x1f8))) < (6.8))) != 0) && ((b(!((f.bVar13) != 0))) != 0))) != 0))) != 0) || ((b(((b(((b((f.param_12) < (11.0))) != 0) && ((b((readF32(f.param_1.plus(0x194))) < (4.0))) != 0))) != 0) && ((b(((b((2.0) < (f32((readF32(f.param_1.plus(0x160))) - (readF32(f.param_1.plus(0x194))))))) != 0) && ((b(((b((10.0) < (f.param_12))) != 0) && ((b((11.0) < (readF32(f.param_1.plus(0x174))))) != 0))) != 0))) != 0))) != 0))) != 0) { return 5003 } else { return 5002 }
        case 5005: return 29
        case 5006: f.dVar38 = ((((f.dVar38) * (DAT_0012f0d8))) * (f.dVar75)); return 5005
        case 5007: f.dVar75 = f.fVar34; return 5006
        case 5008: f.dVar38 = ((f.dVar28) + (DAT_0012f0e0)); return 32
        case 5009: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 5008
        case 5010: f.dVar38 = f.fVar37; return 32
        case 5011: f.fVar37 = f32(((f.param_10) + (-(12.0)))); return 31
        case 5012: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 5011
        case 5013: return 45
        case 5014: f.fVar34 = f32(0.5); return 5013
        case 5015: writeI32(f.param_1.plus(0x22c), readI32(f.param_1.plus(0x230))); return 5014
        case 5016: return 28
        case 5017: f.dVar38 = ((f.dVar28) + (-(11.5))); return 5016
        case 5018: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 5017
        case 5019: if ((b((10.0) < (f.param_10))) != 0) { return 30 } else { return 5015 }
        case 5020: return 26
        case 5021: if ((b((11.0) < (f.param_10))) != 0) { return 5020 } else { return 5019 }
        case 5022: if ((b((f.param_10) <= (12.0))) != 0) { return 5021 } else { return 5012 }
        case 5023: if ((b((13.0) < (f.param_10))) != 0) { return 5009 } else { return 5022 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep157(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 5024: f.dVar38 = ((f.dVar28) + (-(13.5))); return 32
        case 5025: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 5024
        case 5026: if ((b((f.param_10) <= (14.0))) != 0) { return 5023 } else { return 5025 }
        case 5027: return 45
        case 5028: if ((b((15.0) < (f.param_10))) != 0) { return 5027 } else { return 5026 }
        case 5029: if ((b(((b((4.0) < (f.fVar25))) != 0) && ((b(((b(((b((f.param_11) < (13.2))) != 0) && ((b((0.5) < (f32((f.fVar76) + (f.param_12))))) != 0))) != 0) && ((b(!((f.bVar13) != 0))) != 0))) != 0))) != 0) { return 5028 } else { return 5004 }
        case 5030: f.fVar79 = f32(-(12.0)); return 5029
        case 5031: return 44
        case 5032: if ((b(((b(((b((5.6) < (f.dVar29))) != 0) && ((b((f.fVar83) < (8.2))) != 0))) != 0) && ((b(!((f.bVar13) != 0))) != 0))) != 0) { return 5031 } else { return 5030 }
        case 5033: f.fVar83 = f32(readF32(f.param_1.plus(0x254))); return 5032
        case 5034: f.bVar13 = b((b((f.iVar5) != (0))) != 0); return 5033
        case 5035: if ((b(((b(((b((1.5) <= (f.fVar25))) != 0) || ((b((7.0) <= (readF32(f.param_1.plus(0x1fc))))) != 0))) != 0) || ((b((f.iVar5) != (0))) != 0))) != 0) { return 5034 } else { return 44 }
        case 5036: return 45
        case 5037: f.fVar34 = f32(f.fVar26); return 5036
        case 5038: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) * (f.dVar75))))); return 5037
        case 5039: f.dVar38 = Foundation.exp(f.dVar38); return 5038
        case 5040: f.dVar38 = ((((f.dVar38) * (DAT_0012f0d8))) * (f.dVar75)); return 29
        case 5041: f.dVar75 = f.fVar34; return 5040
        case 5042: f.dVar38 = ((f.dVar28) + (-(14.5))); return 5041
        case 5043: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 5042
        case 5044: return 45
        case 5045: f.fVar34 = f32(f.fVar26); return 5044
        case 5046: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) * (f.dVar75))))); return 5045
        case 5047: f.dVar38 = Foundation.exp(((((f.dVar38) * (DAT_0012f0d8))) * (f.dVar75))); return 5046
        case 5048: f.dVar75 = f.fVar34; return 5047
        case 5049: f.dVar38 = ((f.dVar28) + (f.dVar38)); return 28
        case 5050: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 5049
        case 5051: f.dVar38 = DAT_0012f110; return 5050
        case 5052: if ((b((13.5) < (f.param_10))) != 0) { return 5051 } else { return 5050 }
        case 5053: f.dVar38 = DAT_0012f0e0; return 5052
        case 5054: return 45
        case 5055: f.fVar34 = f32(f.fVar26); return 5054
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep158(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 5056: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) * (f.dVar75))))); return 5055
        case 5057: f.dVar38 = Foundation.exp(f.dVar38); return 5056
        case 5058: f.dVar38 = ((((f32((f.param_10) + (f.fVar79))) * (DAT_0012f0d8))) * (f.dVar75)); return 27
        case 5059: f.dVar75 = readF32(f.param_1.plus(0x230)); return 5058
        case 5060: if ((b((14.0) < (f.param_10))) != 0) { return 26 } else { return 5053 }
        case 5061: if ((b((f.param_10) <= (14.5))) != 0) { return 5060 } else { return 5043 }
        case 5062: f.dVar38 = ((f.param_10) + (-(15.0))); return 5041
        case 5063: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 5062
        case 5064: if ((b((f.param_10) <= (15.0))) != 0) { return 5061 } else { return 5063 }
        case 5065: return 12
        case 5066: if ((b(((b(((b(((b((readF32(f.param_1.plus(0x26c))) < (0.3))) != 0) && ((b(((b((f32((readF32(f.param_1.plus(0x270))) + (readF32(f.param_1.plus(0x26c))))) < (0.0))) != 0) && ((b((-(0.35)) < (f.dVar75))) != 0))) != 0))) != 0) && ((b((readF32(f.param_1.plus(0x1fc))) < (7.3))) != 0))) != 0) || ((b(((b((0) < (readI32(f.param_1.plus(0x25c))))) != 0) && ((b((DAT_0012ee90) < (f32((f32(Double((readI32(f.param_1.plus(0x264)))))) / (f32(Double((readI32(f.param_1.plus(0x25c)))))))))) != 0))) != 0))) != 0) { return 5065 } else { return 5064 }
        case 5067: return 45
        case 5068: if ((b(((b((f.param_14) < (0x360))) != 0) && ((b((f.iVar24) == (1))) != 0))) != 0) { return 5067 } else { return 5066 }
        case 5069: if ((b(((b(((b(((b(((b((0x240) < (f.param_14))) != 0) && ((b((14.0) < (f.param_11))) != 0))) != 0) && ((b(((b((13.0) < (f.param_10))) != 0) && ((b(((b((f.dVar30) < (2.3))) != 0) && ((b((f.iVar5) == (0))) != 0))) != 0))) != 0))) != 0) && ((b((1.5) < (f.fVar25))) != 0))) != 0) && ((b(((b(((b((f.param_10) < (14.0))) != 0) && ((b((1.2) < (f.dVar30))) != 0))) != 0) && ((b((readI32(f.param_1.plus(0x278))) == (0))) != 0))) != 0))) != 0) { return 5068 } else { return 5035 }
        case 5070: f.dVar30 = f.fVar25; return 5069
        case 5071: return 45
        case 5072: writeF32(f.param_1.plus(0x22c), f32(readF32(f.param_1.plus(0x230)))); return 5071
        case 5073: if ((b((readF32(f.param_1.plus(0x230))) <= (readF32(f.param_1.plus(0x22c))))) != 0) { return 5072 } else { return 5071 }
        case 5074: f.fVar34 = f32(0.5); return 5071
        case 5075: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) * (f.dVar29))))); return 25
        case 5076: f.dVar38 = Foundation.exp(((((f.dVar75) * (DAT_0012f0d8))) * (f.dVar29))); return 5075
        case 5077: f.dVar29 = f.fVar34; return 5076
        case 5078: f.dVar75 = ((f.dVar28) + (-(14.5))); return 24
        case 5079: f.fVar34 = f32(readF32(f.param_1.plus(0x230))); return 5078
        case 5080: return 34
        case 5081: f.dVar75 = DAT_0012f120; return 5080
        case 5082: if ((b(((b(((b((f.param_10) <= (13.5))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar75 = DAT_0012f0e0; return DAT_0012f0e0 })(); return b((f.param_10) <= (13.0)) })()) != 0))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.dVar75 = DAT_0012f118; return DAT_0012f118 })(); return b((12.5) < (f.param_10)) })()) != 0))) != 0) { return 5081 } else { return 5080 }
        case 5083: f.dVar75 = DAT_0012f128; return 5082
        case 5084: return 33
        case 5085: if ((b((14.0) < (f.param_10))) != 0) { return 5084 } else { return 5083 }
        case 5086: if ((b((f.param_10) <= (14.5))) != 0) { return 5085 } else { return 5079 }
        case 5087: return 45
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep159(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 5088: f.fVar34 = f32(0.5); return 5087
        case 5089: writeF32(f.param_1.plus(0x22c), f32(f32(((f.dVar38) * (f.dVar75))))); return 23
        case 5090: f.dVar38 = Foundation.exp(f.dVar38); return 5089
        case 5091: f.dVar38 = ((((((f.param_10) + (-(15.0)))) * (DAT_0012f0d8))) * (f.dVar75)); return 22
        case 5092: f.dVar75 = readF32(f.param_1.plus(0x230)); return 5091
        case 5093: if ((b((15.0) < (f.param_10))) != 0) { return 5092 } else { return 5086 }
        case 5094: return 12
        case 5095: if ((b(((b((0) < (readI32(f.param_1.plus(0x25c))))) != 0) && ((b((DAT_0012ee90) < (f32((f32(Double((readI32(f.param_1.plus(0x264)))))) / (f32(Double((readI32(f.param_1.plus(0x25c)))))))))) != 0))) != 0) { return 5094 } else { return 5093 }
        case 5096: if ((b((f.iVar24) != (1))) != 0) { return 5095 } else { return 5071 }
        case 5097: if ((b(((b((readF32(f.param_1.plus(0x298))) < (2.8))) != 0) || ((b(((b((readF32(f.param_1.plus(0x298))) < (3.5))) != 0) && ((b((48.0) < (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0))) != 0) { return 5073 } else { return 5096 }
        case 5098: if ((b(((b(((b(((b(((b(((b((f.iVar5) == (0))) != 0) && ((b((13.1) < (f.param_11))) != 0))) != 0) && ((b((12.0) < (f.param_10))) != 0))) != 0) && ((b((f.fVar25) < (2.5))) != 0))) != 0) && ((b(((b((f.iVar24) == (0))) != 0) || ((b((1.0) < (f32((f.fVar37) - (readF32(f.param_1.plus(0x194))))))) != 0))) != 0))) != 0) && ((b(((b((0x240) < (f.param_14))) != 0) && ((b(((b((f32((f.fVar76) + (f.param_12))) < (DAT_0012eef8))) != 0) && ((b((readI32(f.param_1.plus(0x278))) == (0))) != 0))) != 0))) != 0))) != 0) { return 5097 } else { return 5070 }
        case 5099: f.fVar79 = f32(-(14.0)); return 5098
        case 5100: f.fVar76 = f32(f32((f.fVar70) - (f.param_10))); return 5099
        case 5101: f.iVar5 = readI32(f.param_1.plus(0x198)); return 5100
        case 5102: return 12
        case 5103: return 45
        case 5104: if ((b((readI32(f.param_1.plus(0x234))) < (2))) != 0) { return 5103 } else { return 5102 }
        case 5105: if ((b(((b((13.0) < (f.param_12))) != 0) && ((b(((b((f.fVar70) < (0.6))) != 0) || ((b((f.fVar31) < (0.6))) != 0))) != 0))) != 0) { return 5104 } else { return 5101 }
        case 5106: return 45
        case 5107: if ((b(((b(((b((f.dVar29) < (DAT_0012f078))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar79 = f32(readF32(f.param_1.plus(0x194))); return f32(readF32(f.param_1.plus(0x194))) })(); return b((f.fVar79) < (3.5)) })()) != 0))) != 0) && ((b(((b((1.2) < (f32((f.fVar37) - (f.fVar79))))) != 0) && ((b(((b((3.0) < (f.fVar79))) != 0) && ((b((6.5) < (readF32(f.param_1.plus(0x254))))) != 0))) != 0))) != 0))) != 0) { return 5106 } else { return 5105 }
        case 5108: f.dVar29 = f.fVar37; return 5107
        case 5109: return 10
        case 5110: if ((b((f.dVar75) <= (DAT_0012f0d0))) != 0) { return 5109 } else { return 5108 }
        case 5111: f.dVar75 = readF32(f.param_1.plus(0x270)); return 5110
        case 5112: return 10
        case 5113: if ((b(((b(((b((DAT_0012f0c8) <= (f.dVar38))) != 0) && ((b((9.0) <= (f.fVar61))) != 0))) != 0) || ((({ () -> Int32 in _ = ({ () -> Double in f.fVar37 = f32(readF32(f.param_1.plus(600))); return f32(readF32(f.param_1.plus(600))) })(); return b((9.5) <= (f.fVar37)) })()) != 0))) != 0) { return 5112 } else { return 5111 }
        case 5114: f.dVar38 = f.param_12; return 5113
        case 5115: f.bVar16 = b((1) != 0); return 21
        case 5116: writeF32(f.param_1.plus(0x22c), f32(f32(f.dVar38))); return 21
        case 5117: writeI32(f.param_1.plus(0x234), 2); return 5116
        case 5118: writeI32(f.param_1.plus(0x220), 1); return 5117
        case 5119: f.dVar38 = ((readF32(f.param_1.plus(0x230))) * (DAT_0012ee70)); return 5118
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep160(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 5120: f.iVar24 = 1; return 5119
        case 5121: if ((b((readF32(f.param_1.plus(0x194))) < (3.0))) != 0) { return 5120 } else { return 21 }
        case 5122: f.bVar16 = b((1) != 0); return 5121
        case 5123: if ((b((readF32(f.param_1.plus(0x2c))) <= (108.0))) != 0) { return 5115 } else { return 5122 }
        case 5124: return 9
        case 5125: if ((b(((b((0.5) <= (f.fVar31))) != 0) || ((b(!((f.bVar16) != 0))) != 0))) != 0) { return 5124 } else { return 5123 }
        case 5126: f.bVar16 = b((b((0x360) < (f.param_14))) != 0); return 5125
        case 5127: writeI32(f.param_1.plus(0x22c), f.uVar27); return 20
        case 5128: writeI32(f.param_1.plus(0x220), 0); return 19
        case 5129: f.iVar24 = 0; return 5128
        case 5130: f.uVar27 = readI32(f.param_1.plus(0x230)); return 5129
        case 5131: return 8
        case 5132: writeI32(f.param_1.plus(0x22c), readI32(f.param_1.plus(0x230))); return 5131
        case 5133: f.iVar24 = 0; return 5132
        case 5134: return 20
        case 5135: if ((b(((b(((b(((b((f.param_11) <= (13.2))) != 0) || ((b((f.iVar24) != (0))) != 0))) != 0) || ((b((f.param_12) <= (10.5))) != 0))) != 0) || ((b((0x35f) < (f.param_14))) != 0))) != 0) { return 5134 } else { return 5133 }
        case 5136: if ((b(((b((((b((f.param_14) < (0x361))) | ((f.bVar16) ^ 1))) != 0)) != 0) || ((b((readI32(f.param_1.plus(0x198))) != (0))) != 0))) != 0) { return 18 } else { return 5130 }
        case 5137: writeF32(f.param_1.plus(0x22c), f32(f32(((readF32(f.param_1.plus(0x230))) * (DAT_0012f0c0))))); return 20
        case 5138: return 19
        case 5139: f.uVar27 = readI32(f.param_1.plus(0x230)); return 5138
        case 5140: if ((b(((b((9.0) < (readF32(f.param_1.plus(0x1fc))))) != 0) && ((b((9.0) < (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0) { return 5139 } else { return 5137 }
        case 5141: return 7
        case 5142: f.dVar38 = 0.95; return 5141
        case 5143: f.fVar37 = f32(readF32(f.param_1.plus(0x230))); return 5142
        case 5144: if ((b((f.param_14) < (0x241))) != 0) { return 5143 } else { return 5140 }
        case 5145: if ((b(((b((0x360) < (f.param_14))) != 0) || ((b((((f.bVar16) ^ 1)) != 0)) != 0))) != 0) { return 5136 } else { return 5144 }
        case 5146: f.bVar16 = b((b((f.iVar24) == (1))) != 0); return 17
        case 5147: f.bVar14 = b((0) != 0); return 5146
        case 5148: f.iVar24 = readI32(f.param_1.plus(0x220)); return 5147
        case 5149: writeI32(f.param_1.plus(0x220), 0); return 16
        case 5150: return 5
        case 5151: if ((b(((b(((b(((b(((b((f.param_14) < (0x241))) != 0) || ((b((readF32(f.param_1.plus(0x1fc))) <= (9.0))) != 0))) != 0) || ((b((readF32(f.param_1.plus(0x1f8))) <= (9.0))) != 0))) != 0) || ((b(((b((f32((readF32(f.param_1.plus(0x160))) - (readF32(f.param_1.plus(0x194))))) <= (2.0))) != 0) || ((b((3.9) <= (readF32(f.param_1.plus(0x194))))) != 0))) != 0))) != 0) || ((b((48.0) <= (readF32(f.param_1.plus(0x1b0))))) != 0))) != 0) { return 5150 } else { return 15 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep161(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 5152: return 14
        case 5153: if ((b(((b((f32((f.fVar61) - (f.fVar37))) <= (0.7))) != 0) || ((b(((b(((b(((b((0x35f) < (f.param_14))) != 0) || ((b((f.fVar37) <= (0.0))) != 0))) != 0) || ((b((6.0) <= (f.fVar37))) != 0))) != 0) || ((b((f32((f32((readF32(f.param_1.plus(0x254))) - (f.fVar61))) / (f32((f.fVar61) - (f.fVar37))))) <= (2.0))) != 0))) != 0))) != 0) { return 5152 } else { return 5151 }
        case 5154: return 5
        case 5155: return 0
        case 5156: if ((b(((b(((b((f.fVar37) <= (0.0))) != 0) || ((b((5.8) <= (f.fVar37))) != 0))) != 0) || ((b(((b((readF32(f.param_1.plus(0x250))) <= (13.0))) != 0) || ((b(((b((0x35f) < (f.param_14))) != 0) || ((b((DAT_0012f0b0) <= (readF32(f.param_1.plus(0x1f8))))) != 0))) != 0))) != 0))) != 0) { return 5155 } else { return 5154 }
        case 5157: if ((b((0x35f) < (f.param_14))) != 0) { return 14 } else { return 5151 }
        case 5158: if ((b(((b((5.0) <= (f.fVar37))) != 0) || ((b((f.fVar37) <= (0.0))) != 0))) != 0) { return 5153 } else { return 5157 }
        case 5159: f.fVar37 = f32(readF32(f.param_1.plus(600))); return 5158
        case 5160: f.bVar12 = b((1) != 0); return 13
        case 5161: f.bVar1 = b((0) != 0); return 5160
        case 5162: f.bVar15 = b((b(uLt(((f.param_14) &- (0x121)), 0x11f))) != 0); return 5161
        case 5163: writeI32(f.param_1.plus(0x278), 1); return 5162
        case 5164: if ((b(((b((readF32(f.param_1.plus(600))) < (5.0))) != 0) || ((b((0.5) < (f32((f32((f32((readF32(f.param_1.plus(0x254))) - (f.fVar61))) - (f.fVar61))) - (readF32(f.param_1.plus(600))))))) != 0))) != 0) { return 5163 } else { return 5162 }
        case 5165: if ((b((f.param_14) < (0xc61))) != 0) { return 4843 } else { return 5164 }
        case 5166: f.fVar42 = f32(f.param_12); return 5165
        case 5167: writeF32(f.param_1.plus(0x1b8), f32(f.param_4)); return 5166
        case 5168: f.fVar31 = f32(f32((f.param_10) - (f.param_12))); return 5167
        case 5169: f.fVar70 = f32(f32((f.param_11) - (f.param_10))); return 5168
        case 5170: f.dVar28 = f.param_10; return 5169
        case 5171: f.fVar25 = f32(f32((f.param_11) - (f.param_12))); return 5170
        case 5172: f.fVar34 = f32(0.5); return 5171
        case 5173: f.fVar26 = f32(0.5); return 5172
        case 5174: writeI32(f.param_1.plus(0x1bc), 0); return 5173
        case 5175: writeF32(f.param_1.plus(0x1c0), f32(f.param_4)); return 5174
        case 5176: writeF32(f.param_1.plus(0x1c4), f32(f.fVar42)); return 5175
        case 5177: if ((b(((b((6.0) < (f32((f.fVar42) - (f.fVar34))))) != 0) && ((({ () -> Int32 in _ = ({ () -> Double in f.fVar42 = f32(f32((f32((readF32(f.param_1.plus(0x1c0))) - (f.param_4))) / (f32(Double((readI32(f.param_1.plus(0x1bc)))))))); return f32(f32((f32((readF32(f.param_1.plus(0x1c0))) - (f.param_4))) / (f32(Double((readI32(f.param_1.plus(0x1bc)))))))) })(); return b((readF32(f.param_1.plus(0x1c4))) < (f.fVar42)) })()) != 0))) != 0) { return 5176 } else { return 5175 }
        case 5178: f.fVar34 = f32(readF32(f.param_1.plus(0x158))); return 5177
        case 5179: f.fVar42 = f32(readF32(f.param_1.plus(0x168))); return 5178
        case 5180: f.fVar34 = f32(readF32(f.param_1.plus(0x178))); return 5177
        case 5181: f.fVar42 = f32(readF32(f.param_1.plus(0x174))); return 5180
        case 5182: if ((b((f.param_14) < (0x121))) != 0) { return 5179 } else { return 5181 }
        case 5183: if ((b(((b((f.dVar41) < (DAT_0012f030))) != 0) && ((b(((b((0.3) < (f.dVar41))) != 0) && ((b((4.5) < (f32((readF32(f.param_1.plus(0x1c0))) - (f.param_4))))) != 0))) != 0))) != 0) { return 5182 } else { return 5175 }
        default: fatalError("bad C state: \(pc)")
    }
}

private func ClippingfilterStep162(_ f: ClippingfilterFrame, _ pc: Int32) -> Int32 {
    switch pc {
        case 5184: writeI32(f.param_1.plus(0x1bc), ((readI32(f.param_1.plus(0x1bc))) &+ (1))); return 5173
        case 5185: if ((b(((b((f.param_14) < (0x1f))) != 0) || ((b((0.0) <= (f32((f.param_4) - (readF32(f.param_1.plus(0x1b8))))))) != 0))) != 0) { return 5183 } else { return 5184 }
        case 5186: f.dVar41 = f.param_4; return 5185
        case 5187: writeF32(f.param_1.plus(0x10), f32(f.param_10)); return 5186
        case 5188: if ((b((f.param_10) < (readF32(f.param_1.plus(0x10))))) != 0) { return 5187 } else { return 5186 }
        case 5189: writeF32(f.param_1.plus(0x1cc), f32(f.fVar61)); return 5188
        case 5190: writeF32(f.param_1.plus(0x1c8), f32(f32((readF32(f.param_1.plus(0x1c8))) + (f.param_4)))); return 5189
        case 5191: f.fVar61 = f32(f32((f32((readF32(f.param_1.plus(0x1c8))) + (f.param_4))) / (f32(Double((((f.param_14) &+ (1)))))))); return 5190
        default: fatalError("bad C state: \(pc)")
    }
}

private func Clipping_filter(_ param_1: Ptr, _ param_2: Ptr, _ param_3: Ptr, _ param_4: Double, _ param_5: Double, _ param_6: Double, _ param_7: Double, _ param_8: Double, _ param_9: Double, _ param_10: Double, _ param_11: Double, _ param_12: Double, _ param_13: Double, _ param_14: Int32) -> Int32 {
    let f: ClippingfilterFrame = ClippingfilterFrame(param_1, param_2, param_3, f32(param_4), f32(param_5), f32(param_6), f32(param_7), f32(param_8), f32(param_9), f32(param_10), f32(param_11), f32(param_12), f32(param_13), param_14)
    var pc: Int32 = 5191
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
            case 148: pc = ClippingfilterStep148(f, pc)
            case 149: pc = ClippingfilterStep149(f, pc)
            case 150: pc = ClippingfilterStep150(f, pc)
            case 151: pc = ClippingfilterStep151(f, pc)
            case 152: pc = ClippingfilterStep152(f, pc)
            case 153: pc = ClippingfilterStep153(f, pc)
            case 154: pc = ClippingfilterStep154(f, pc)
            case 155: pc = ClippingfilterStep155(f, pc)
            case 156: pc = ClippingfilterStep156(f, pc)
            case 157: pc = ClippingfilterStep157(f, pc)
            case 158: pc = ClippingfilterStep158(f, pc)
            case 159: pc = ClippingfilterStep159(f, pc)
            case 160: pc = ClippingfilterStep160(f, pc)
            case 161: pc = ClippingfilterStep161(f, pc)
            case 162: pc = ClippingfilterStep162(f, pc)
            default: fatalError("bad C chunk: \(pc)")
        }
        if (pc == C_DONE) { return f.result }
    }
}

private let V116_TEMPLATE_HEX: String = "0100000001000000414c474f524954484d2056312e312e364128323032355f30335f313729000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000976e9a3f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000009a99993f0000003f17b7d1380000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000a04100000000000000000000000000000000000000000000dc420000000000000000000000000000c03f0000c842000020410000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000c841000020410000000000002041000000000000000000000000000000000000000000002041000020410000204100002041000000000000000000000000000000000000204100000000000020410000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000c84200000000000000000000000000000000000000000000000000000000000000000000c03f0000c03f000000000000000000004842000048420000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000c842000000000000000000002041000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000a041000000000000c8420000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"

private func rf(_ p: Ptr, _ offset: Int32) -> Float {
    return Float(readF32(p.plus(offset)))
}

private func wf(_ p: Ptr, _ offset: Int32, _ value: Float) {
    return writeF32(p.plus(offset), Double(value))
}

private func ri(_ p: Ptr, _ offset: Int32) -> Int32 {
    return readI32(p.plus(offset))
}

private func wi(_ p: Ptr, _ offset: Int32, _ value: Int32) {
    return writeI32(p.plus(offset), value)
}

private func Judgment_of_current_abnormality(_ p: Ptr, _ rawValue: Double, _ temperature: Double, _ index: Int32) -> Int32 {
    if (p.buffer.isEmpty) { return 0 }
    let raw: Float = Float(rawValue)
    let temp: Float = Float(temperature)
    var flag: Int32
    if (raw > 70 && index < 60) {
        flag = 1
    } else {
        flag = 0
    }
    let previous: Float = rf(p, 0x0c)
    let mean: Float = (previous + raw) * 0.5
    let a: Float = previous - mean
    let b: Float = raw - mean
    let variance: Float = (a * a + b * b) * 0.5
    wi(p, 0x04, flag)
    wf(p, 0x08, previous)
    wf(p, 0x0c, raw)
    wf(p, 0x10, variance)
    if ((abs(rf(p, 0) - raw) > 3.5 && variance > 1 && index > 20 && flag == 0) || (raw < 1 && index < 60) || (Double(raw) <= 0.11 && index < 2880) || (temp < 29 && Double(raw) <= 0.3 && index < 2880) || (raw < 1 && index > 2879) || (ri(p, 0x18) == 1 && rf(p, 0x1c) > 0 && index > 20 && rf(p, 0x1c) < raw)) { flag = 1; wi(p, 0x04, 1) }
    if ((rf(p, 0x1c) < raw && index > 20 && flag == 0) || (index < 21 && raw < 10 && rf(p, 0x1c) < raw)) { wf(p, 0x1c, raw) }
    wf(p, 0, raw)
    wi(p, 0x18, flag)
    return flag
}

private func Abnormal_Judgement(_ p: Ptr, _ rawValue: Double, _ temperature: Double, _ index: Int32) -> Int32 {
    if (p.buffer.isEmpty) { return 0 }
    for offset in stride(from: Int32(0), through: Int32(0x34), by: Int(4)) {
        writeI32(p.plus(offset), readI32(p.plus(offset &+ 4)))
    }
    let current: Int32 = Judgment_of_current_abnormality(p.plus(0x44), rawValue, temperature, index)
    wf(p, 0x38, Float(current))
    wf(p, 0x3c, 0)
    var abnormalCount: Float = 0
    if (index > 14) {
        for offset in stride(from: Int32(0), through: Int32(0x34), by: Int(4)) {
            if (rf(p, offset) == 1) { abnormalCount += 1 }
        }
        if (current == 1) { abnormalCount += 1 }
        wf(p, 0x3c, abnormalCount)
    }
    let zeroStreak: Int32
    if (Float(rawValue) == 0) {
        zeroStreak = ri(p, 0x40) &+ 1
    } else {
        zeroStreak = 0
    }
    wi(p, 0x40, zeroStreak)
    var result: Int32
    if (Float(temperature) < 10) {
        result = 1
    } else if (Float(temperature) > 42) {
        result = 2
    } else {
        result = 0
    }
    if (zeroStreak >= 2) { return (result | 0x10) }
    if (abnormalCount >= 7) { result = (result | 0x20) }
    return result
}

private func Abnormal_Value_Correction(_ p: Ptr, _ sensitivity: Double, _ rawValue: Double, _ index: Int32) -> Double {
    if (p.buffer.isEmpty) { return 0.0 }
    let raw: Float = Float(rawValue)
    let old: [Float] = floatArray(19) { it in rf(p, 0x10 &+ it &* 4) }
    for i in (0 ..< Int32(old.count)) {
        wf(p, 0x0c &+ i &* 4, old[Int(i)])
    }
    var result: Float = raw
    if (index > 20) {
        let previous: Float = rf(p, 0x08)
        let delta: Float = raw - previous
        if (delta >= 1 && delta < 2) {
            result = (previous + raw) * 0.5
        } else {
            if (delta <= -1) {
                var average: Float = old[Int(0)] + 0
                for i in (Int32(1) ..< Int32(Int32(old.count))) {
                    average += old[Int(i)]
                }
                average = (average + raw) / 20
                if (average > previous) {
                    result = previous - 0.5
                } else if (average - raw < 3 && abs(raw - rf(p, 0x04)) < 0.5) {
                    result = (average + raw) * 0.5
                } else {
                    result = average
                }
            } else {
                if (delta >= 2) {
                    if (delta > 8 && raw >= 35) {
                        result = raw
                    } else {
                        var average: Float = old[Int(0)] + 0
                        for i in (Int32(1) ..< Int32(Int32(old.count))) {
                            average += old[Int(i)]
                        }
                        average = (average + raw) / 20
                        if (average < previous) {
                            result = previous + 0.3
                        } else {
                            result = average
                        }
                    }
                }
            }
        }
    }
    wf(p, 0x58, raw)
    wf(p, 0x04, raw)
    wf(p, 0x08, result)
    return Double(result)
}

private func Kalman_Filter(_ p: Ptr, _ measurementValue: Double, _ index: Int32) -> Double {
    if (p.buffer.isEmpty) { return 0.0 }
    let measurement: Float = Float(measurementValue)
    if (index <= 1) { wf(p, 0, measurement); return Double(measurement) }
    let state: Float = rf(p, 0)
    let pMinus: Float = rf(p, 0x18) + rf(p, 0x14)
    let gain: Float = pMinus / (pMinus + rf(p, 0x10))
    wf(p, 0x08, pMinus)
    wf(p, 0x0c, gain)
    let next: Float = gain * (measurement - state) + state
    wf(p, 0x04, state)
    wf(p, 0, next)
    wf(p, 0x18, pMinus * (1 - gain))
    return Double(next)
}

private func temperature_compensation(_ p: Ptr, _ temperatureValue: Double, _ inputValue: Double, _ index: Int32) -> Double {
    let temperature: Float = Float(temperatureValue)
    let input: Float = Float(inputValue)
    let buffer: [Float] = floatArray(10) { it in rf(p, it &* 4) }
    let lastAverage: Float = rf(p, 0x28)
    for i in (Int32(0) ..< Int32(9)) {
        wf(p, i &* 4, buffer[Int(i &+ 1)])
    }
    let selectedTemperature: Float
    if (temperature >= 42) {
        if ((lastAverage).isFinite && ((10 ... 42)).contains(lastAverage)) {
            selectedTemperature = lastAverage
        } else {
            selectedTemperature = 32.5
        }
    } else if (abs(lastAverage - rf(p, 0x2c)) <= 5) {
        selectedTemperature = Swift.max(temperature, 10)
    } else {
        selectedTemperature = 31.5
    }
    wf(p, 0x24, selectedTemperature)
    wf(p, 0x28, rf(p, 0x2c))
    let average: Float
    if (index < 9) {
        if (!(temperature).isFinite || temperature < 10 || temperature > 42) {
            average = 32.5
        } else {
            average = temperature
        }
    } else {
        var total: Float = buffer[Int(1)] + 0
        for i in (Int32(2) ... Int32(9)) {
            total += buffer[Int(i)]
        }
        average = (total + selectedTemperature) / 10
    }
    let runningSum: Float = average + rf(p, 0x34)
    wf(p, 0x34, runningSum)
    wf(p, 0x2c, average)
    wf(p, 0x30, runningSum / Float((index &+ 1)))
    let x: Double = Double(average)
    let polynomial: Float = Float((Foundation.pow(x, 5.0) * 0.00002677628435776569 + Foundation.pow(x, 3.0) * 0.061271119862794876 + Double(average * -0.03786363) + x * x * -0.7637396454811096 + Foundation.pow(x, 4.0) * -0.0019132299348711967 + Foundation.pow(x, 6.0) * -0.00000013804908860493015 + 65.21018525))
    return Double(Float(((Double(input) - 0.5) * (34.2 - Double(polynomial)) * 0.04 + Double(input))))
}

private func functionFilter(_ inputValue: Double, _ y: Ptr, _ x: Ptr, _ a: Ptr, _ b: Ptr, _ index: Int32) -> Double {
    let input: Float = Float(inputValue)
    if (index == 0) {
        let output: Float = rf(b, 0) * input
        wf(y, 0, output)
        wf(x, 0, input)
        return Double(output)
    }
    if (index == 1) {
        let output: Float = (rf(b, 0) * input + rf(b, 4) * rf(x, 0)) - rf(a, 4) * rf(y, 0)
        wf(y, 4, output)
        wf(x, 4, input)
        return Double(output)
    }
    let output: Float = ((rf(b, 0) * input + rf(b, 4) * rf(x, 4) + rf(b, 8) * rf(x, 0)) - rf(a, 4) * rf(y, 4)) - rf(a, 8) * rf(y, 0)
    let previousX: Float = rf(x, 4)
    wf(y, 8, output)
    wf(x, 4, input)
    wf(x, 0, previousX)
    wf(y, 0, rf(y, 4))
    wf(y, 4, output)
    return Double(output)
}

private func ESA_Compensate(_ p: Ptr, _ currentValue: Double, _ compensationValue: Double, _ index: Int32) -> Double {
    let current: Float = Float(currentValue)
    let compensation: Float = Float(compensationValue)
    let a: Float = rf(p, 4)
    let b: Float = rf(p, 8)
    let c: Float = rf(p, 0x0c)
    let d: Float = rf(p, 0x10)
    wf(p, 0, a)
    wf(p, 4, b)
    wf(p, 8, c)
    wf(p, 0x0c, d)
    wf(p, 0x10, compensation)
    return Double(((a + 0 + b + c + d + compensation) / 5 + current))
}

private let V116_DECONVOLUTION: [Double] = ([0.212986954, -0.0156069197, -0.0116342456, -0.00867279838, -0.00646517451, -0.00481949149, -0.00359270964, -0.00267819938, -0.00199647318, -0.0014882767, -0.00110943843, -0.00082703048, -0.000616506464, -0.000459568035, -0.000342574398, -0.000255356686, -0.000190334098, -0.000141854993, -0.000105705658, -0.0000787440606, -0.0000586267495, -0.0000436051657, -0.0000323736611, -0.0000239560144, -0.0000176205797, -0.0000128166926, -0.00000912680852, -0.00000623020949, -0.0000038751286, -0.00000185686662] as [Double])

private func Regular_deconvolution(_ p: Ptr, _ inputValue: Double, _ index: Int32) -> Double {
    let input: Float = Float(inputValue)
    for offset in stride(from: Int32(0x08), to: Int32(0xf0), by: Int(8)) {
        writeI64(p.plus(offset), readI64(p.plus(offset &+ 8)))
    }
    writeF64(p.plus(0xf0), Double(input))
    var sum: Float = 0
    var offset: Int32 = 0xf0
    for coefficient in V116_DECONVOLUTION {
        sum = Float((Double(sum) + readF64(p.plus(offset)) * coefficient))
        offset &-= 8
    }
    if (input < 3.5) {
        return Double(input)
    } else {
        return Double(Float((Double(sum) * (input > 15 ? 6.65 : 6.7))))
    }
}

private func Arrow_direction(_ p: Ptr, _ inputValue: Double, _ index: Int32) -> Int32 {
    if (p.buffer.isEmpty) { return 0 }
    let rounded: Float = (Float(clampToInt32((Float(inputValue) * 10 + 0.5))) / 10)
    let previousValue: Float = rf(p, 0x0c)
    let delta: Float = rounded - previousValue
    let absolute: Double = abs(Double(delta))
    wf(p, 0x08, rounded)
    var direction: Int32
    if (absolute >= 0.3) {
        if (absolute < 0.55) {
            if (delta >= 0) {
                direction = 1
            } else {
                direction = (0 &- 1)
            }
        } else {
            if (delta >= 0) {
                let previous: Int32 = ri(p, 4)
                if (compareUnsigned(previous &- 1, 2) < 0) {
                    direction = 2
                } else {
                    direction = 1
                }
            } else {
                let previous: Int32 = ri(p, 4)
                if (compareUnsigned(previous, (0 &- 2)) < 0) {
                    direction = (0 &- 1)
                } else {
                    direction = (0 &- 2)
                }
            }
        }
    } else if (rounded < 4.5 && absolute >= 0.1) {
        if (delta >= 0) {
            direction = 1
        } else {
            direction = (0 &- 1)
        }
    } else {
        direction = 0
    }
    wi(p, 0, direction)
    let downCount: Int32
    if (delta < -0.1) {
        downCount = ri(p, 0x18) &+ 1
    } else {
        downCount = 0
    }
    wi(p, 0x18, downCount)
    var upCount: Int32
    if (delta > 0.1) {
        upCount = ri(p, 0x14) &+ 1
    } else {
        upCount = 0
    }
    wi(p, 0x14, upCount)
    var steadyCount: Int32
    if (direction == 0) {
        steadyCount = ri(p, 0x1c) &+ 1
    } else {
        steadyCount = 0
    }
    wi(p, 0x1c, steadyCount)
    if (upCount >= 2 && direction == 0) { direction = 1; wi(p, 0, 1) }
    if (downCount >= 2 && direction == 0) { direction = (0 &- 1); wi(p, 0, (0 &- 1)) }
    var previousDirection: Int32 = ri(p, 4)
    var stable: Int32 = ri(p, 0x20)
    if (steadyCount >= 2) {
        if (previousDirection < (0 &- 1)) {
            direction = (0 &- 1)
        } else if (previousDirection > 1) {
            direction = 1
        } else {
        }
        wi(p, 0, direction)
    }
    if (previousDirection == direction) { stable &+= 1 } else { if (stable < 3) { stable = 0; previousDirection = direction } else { direction = previousDirection; wi(p, 0, direction); stable = 0 } }
    wi(p, 0x20, stable)
    if (index == 0) { direction = 5; wi(p, 0, 5) }
    wi(p, 4, direction)
    wf(p, 0x0c, rounded)
    wf(p, 0x10, previousValue)
    return direction
}

private func changeV116Sensitivity(_ decodedValue: Float) -> Float {
    let decoded: Double = Double(decodedValue)
    if (decoded < 0.85) {
        return 1.35
    } else if (decodedValue > 2.5) {
        return 1.45
    } else if (decoded < 0.9) {
        return 0.93
    } else if (decodedValue < 1) {
        return 1.02
    } else if (decoded < 1.1) {
        return 1.12
    } else if (decoded < 1.2) {
        return 1.22
    } else {
        let multiplier: Double
        if (decoded < 1.3) {
            multiplier = 0.95
        } else if (decoded < 1.4) {
            multiplier = 0.93
        } else if (decoded < 1.5) {
            multiplier = 0.92
        } else if (decoded < 1.6) {
            multiplier = 0.92
        } else if (decoded < 1.7) {
            multiplier = 0.92
        } else if (decoded < 1.8) {
            multiplier = 0.91
        } else if (decoded < 1.9) {
            multiplier = 0.9
        } else {
            multiplier = 0.89
        }
        return Float((decoded * multiplier))
    }
}

/** Exact managed port of the proprietary Sibionics Algorithm V1.1.6A state machine. */

private let CONTEXT_SIZE: Int32 = 0x9ac
let FAMILY_V116A: Int32 = 116
private let SNAPSHOT_MAGIC: Int32 = 0x53313136
/**
* 2 adds the held sensor-state terms. A version-1 snapshot still restores
* its exact context; see [restore].
*/
private let SNAPSHOT_VERSION: Int32 = 2
/** Written by 1.1.x: header and exact context, no held stage terms. */
private let CONTEXT_ONLY_SNAPSHOT_VERSION: Int32 = 1
private let HEADER_SIZE: Int32 = 12
/** offset (f32) + last ESA bits (i64) + hasStageState (i32). */
private let HELD_STATE_SIZE: Int32 = 16
/** ESA_Compensate's five-slot compensation history: ctx + 0x538, four bytes per slot. */
private let ESA_BUFFER_OFFSET: Int32 = 0x538
private let ESA_BUFFER_SLOTS: Int32 = 5
/** Regular_deconvolution stores its input at 0xf0 of its own context at ctx + 0x858. */
private let DECONVOLUTION_INPUT_OFFSET: Int32 = 0x858 &+ 0xf0
private func newContext(_ decodedSensitivity: Float) -> ByteBuffer {
    let template: String = V116_TEMPLATE_HEX
    precondition(Int32(template.count) == CONTEXT_SIZE &* 2)
    let bytes: ByteBuffer = ByteBuffer(count: CONTEXT_SIZE) { index in UInt8(truncatingIfNeeded: Int32(substring(template, index &* 2, index &* 2 &+ 2), radix: 16)!) }
    writeF32(Ptr(bytes).plus(0xdc), Double(changeV116Sensitivity(decodedSensitivity)))
    return bytes
}

final class SibionicsExactV116ACore {
    private var decodedSensitivity: Float
    private var context: ByteBuffer
    private(set) var latestChemicalSignal: SibionicsChemicalSignal?
    /**
    * Vendor sensor-state observation on the absolute glucose scale.
    *
    * The V1.1.6A pipeline has the same shape as V1.1.5G:
    *
    * ```
    *   ESA_Compensate(ctx+0x538, adjusted, ctx[0x510]) -> adjusted + mean(five compensations)
    *   Regular_deconvolution(ctx+0x858, esaOutput)
    * ```
    *
    * The ESA output *is* the calibrated observation — sensor-state
    * compensation applied, deconvolution not yet — and the deconvolution
    * stores its own input at offset 0xf0 of its context, so it can be read
    * back at `ctx + 0x858 + 0xf0` without re-deriving `adjusted`.
    *
    * That slot is only *written* on the vendor's five-sample correction
    * stage, so reading it directly gives a sample-and-held value that stands
    * still for four minutes and then jumps — it moved on 1 minute in 5, and
    * hid every turning point for up to four minutes. The front end behind it
    * runs every minute, so this republishes the held sensor-state terms
    * against the current one-minute chemical signal, exactly as V1.1.5G's
    * core does with `heldBase`/`heldEsaCompensation`. Within a stage the
    * vendor's own arithmetic is `chemical` plus a constant, so carrying that
    * constant is the identity, not an approximation.
    */
    private(set) var latestSensorObservation: SibionicsSensorObservation?
    /**
    * `esaOutput - chemical` as captured on the most recent correction stage:
    * the vendor's sensitivity/base/ESA sensor-state terms collapsed into the
    * one constant that separates the two within a stage.
    */
    private var heldCalibrationOffsetMmol: Float
    /** Raw bits of the last ESA output seen, used to detect a stage refresh. */
    private var lastStageEsaBits: Int64
    /** False until the first correction stage has produced sensor-state terms. */
    private var hasStageState: Bool
    init(_ decodedSensitivity: Float = 1.27) {
        let __v_decodedSensitivity: Float
        __v_decodedSensitivity = decodedSensitivity
        let __v_context: ByteBuffer
        __v_context = newContext(__v_decodedSensitivity)
        let __v_latestChemicalSignal: SibionicsChemicalSignal?
        __v_latestChemicalSignal = nil
        let __v_latestSensorObservation: SibionicsSensorObservation?
        __v_latestSensorObservation = nil
        let __v_heldCalibrationOffsetMmol: Float
        __v_heldCalibrationOffsetMmol = 0
        let __v_lastStageEsaBits: Int64
        __v_lastStageEsaBits = 0
        let __v_hasStageState: Bool
        __v_hasStageState = false
        self.decodedSensitivity = __v_decodedSensitivity
        self.context = __v_context
        self.latestChemicalSignal = __v_latestChemicalSignal
        self.latestSensorObservation = __v_latestSensorObservation
        self.heldCalibrationOffsetMmol = __v_heldCalibrationOffsetMmol
        self.lastStageEsaBits = __v_lastStageEsaBits
        self.hasStageState = __v_hasStageState
    }
    func configure(_ value: Float) {
        let normalized: Float = (takeIf(value) { it in (it).isFinite } ?? 1.27)
        if (Int32(bitPattern: (normalized).bitPattern) == Int32(bitPattern: (decodedSensitivity).bitPattern)) { return }
        decodedSensitivity = normalized
        reset()
    }
    func reset() {
        context = newContext(decodedSensitivity)
        latestChemicalSignal = nil
        latestSensorObservation = nil
        heldCalibrationOffsetMmol = 0
        lastStageEsaBits = 0
        hasStageState = false
    }
    func process(_ rawMmol: Float, _ temperatureC: Float, _ index: Int32) -> Float? {
        if (!(rawMmol).isFinite || rawMmol <= 0 || !(temperatureC).isFinite || index < 1) { latestChemicalSignal = nil; latestSensorObservation = nil; return nil }
        let trend: Ptr = Ptr(ByteBuffer(count: 4))
        let output: Float = Float(algorithm_convert_process(Ptr(context), Double(rawMmol), Double(temperatureC), 0.0, index, trend, 4.4, 11.1))
        let pointer: Ptr = Ptr(context)
        let filtered: Float = Float(readF32(pointer.plus(0x158)))
        let averageTemperature: Float = Float(readF32(pointer.plus(0x9a0)))
        let compensated: Float = temperatureCompensatedValue(filtered, averageTemperature)
        let activeSensitivity: Float = Float(readF32(pointer.plus(0xdc)))
        let qualityFlags: Int32 = readI32(pointer.plus(0x34))
        let chemical: Float
        if ((activeSensitivity).isFinite && activeSensitivity > 0) {
            chemical = Swift.max((compensated / activeSensitivity), 0)
        } else {
            chemical = Float.nan
        }
        latestChemicalSignal = SibionicsChemicalSignal(mmol: chemical, qualityFlags: qualityFlags)
        publishSensorObservation(pointer, chemical, activeSensitivity, qualityFlags, index)
        return takeIf(output) { it in (it).isFinite && it > 0 }
    }
    private func publishSensorObservation(_ pointer: Ptr, _ chemical: Float, _ activeSensitivity: Float, _ qualityFlags: Int32, _ index: Int32) {
        // Last value handed to the deconvolution, i.e. the ESA output. This
        // slot only changes on a correction stage; the minutes in between must
        // reuse its sensor-state terms rather than its stale absolute value.
        let stageEsa: Double = readF64(pointer.plus(DECONVOLUTION_INPUT_OFFSET))
        let stageEsaBits: Int64 = Int64(bitPattern: (stageEsa).bitPattern)
        let stageCalibrated: Float = Float(stageEsa)
        if (stageEsaBits != lastStageEsaBits && (stageCalibrated).isFinite && stageCalibrated > 0 && (chemical).isFinite) { lastStageEsaBits = stageEsaBits; heldCalibrationOffsetMmol = stageCalibrated - chemical; hasStageState = true }
        if (!hasStageState || !(chemical).isFinite || !(activeSensitivity).isFinite || activeSensitivity <= 0) { latestSensorObservation = nil; return }
        let calibrated: Float = chemical + heldCalibrationOffsetMmol
        if (!(calibrated).isFinite || calibrated <= 0) { latestSensorObservation = nil; return }
        var compensationSum: Float = 0
        for slot in (Int32(0) ..< Int32(ESA_BUFFER_SLOTS)) {
            compensationSum += Float(readF32(pointer.plus(ESA_BUFFER_OFFSET &+ slot &* 4)))
        }
        latestSensorObservation = SibionicsSensorObservation(calibratedMmol: calibrated, chemicalMmol: chemical, sensorStateCompensationMmol: compensationSum / Float(ESA_BUFFER_SLOTS), qualityFlags: qualityFlags, factorySensitivity: changeV116Sensitivity(decodedSensitivity), activeSensitivity: activeSensitivity, sensorAgeMinutes: index, family: FAMILY_V116A)
    }
    private func temperatureCompensatedValue(_ input: Float, _ averageTemperature: Float) -> Float {
        if (!(input).isFinite || !(averageTemperature).isFinite) { return Float.nan }
        let x: Double = Double(averageTemperature)
        let polynomial: Double = x * -0.03786363 + x * x * -0.7637396454811096 + Foundation.pow(x, 3.0) * 0.061271119862794876 + Foundation.pow(x, 4.0) * -0.0019132299348711967 + Foundation.pow(x, 5.0) * 0.00002677628435776569 + Foundation.pow(x, 6.0) * -0.00000013804908860493015 + 65.21018525
        return Float(((Double(input) - 0.5) * (34.2 - polynomial) * 0.04 + Double(input)))
    }
    func snapshot() -> ByteBuffer {
        let output: ByteBuffer = ByteBuffer(count: HEADER_SIZE &+ context.count &+ HELD_STATE_SIZE)
        let header: Ptr = Ptr(output)
        writeI32(header, SNAPSHOT_MAGIC)
        writeI32(header.plus(4), SNAPSHOT_VERSION)
        writeI32(header.plus(8), Int32(bitPattern: (decodedSensitivity).bitPattern))
        context.copyInto(output, HEADER_SIZE)
        let held: Ptr = Ptr(output).plus(HEADER_SIZE &+ context.count)
        writeI32(held, Int32(bitPattern: (heldCalibrationOffsetMmol).bitPattern))
        writeI64(held.plus(4), lastStageEsaBits)
        writeI32(held.plus(12), (hasStageState ? 1 : 0))
        return output
    }
    func stateHash() -> String {
        var hash: Int64 = 1469598103934665603
        context.bytes.forEach { byte in hash = (hash ^ ((Int64(byte) & 0xff))); hash &*= 1099511628211 }
        return String(format: "%016llx", hash)
    }
    func restore(_ snapshot: ByteBuffer?) -> Bool {
        if (snapshot == nil || snapshot!.count < HEADER_SIZE) { return false }
        let header: Ptr = Ptr(snapshot!)
        if (readI32(header) != SNAPSHOT_MAGIC) { return false }
        let version: Int32 = readI32(header.plus(4))
        let expectedSize: Int32
        switch version {
            case SNAPSHOT_VERSION: expectedSize = HEADER_SIZE &+ CONTEXT_SIZE &+ HELD_STATE_SIZE
            case CONTEXT_ONLY_SNAPSHOT_VERSION: expectedSize = HEADER_SIZE &+ CONTEXT_SIZE
            default:
                return false
        }
        if (snapshot!.count != expectedSize) { return false }
        if (readI32(header.plus(8)) != Int32(bitPattern: (decodedSensitivity).bitPattern)) { return false }
        context = snapshot!.copyOfRange(HEADER_SIZE, HEADER_SIZE &+ CONTEXT_SIZE)
        if (version == SNAPSHOT_VERSION) {
            let held: Ptr = Ptr(snapshot!).plus(HEADER_SIZE &+ CONTEXT_SIZE)
            heldCalibrationOffsetMmol = Float(bitPattern: UInt32(bitPattern: readI32(held)))
            lastStageEsaBits = readI64(held.plus(4))
            hasStageState = readI32(held.plus(12)) != 0
        } else {
            // A 1.1.x checkpoint has no held stage terms. The exact context is
            // complete, so the stock output continues unchanged; the observation
            // waits for the next stage refresh instead of latching the current
            // slot mid-stage (the five-minute sample-and-hold trap).
            heldCalibrationOffsetMmol = 0
            lastStageEsaBits = Int64(bitPattern: (readF64(Ptr(context).plus(DECONVOLUTION_INPUT_OFFSET))).bitPattern)
            hasStageState = false
        }
        latestChemicalSignal = nil
        latestSensorObservation = nil
        return true
    }
}
