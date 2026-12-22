extends Object
# Every animation of both fighters. A pose lists only what differs from REST.
# Angles in degrees: torso and head +x lean forward. Limbs -x swing forward, y turns them outwards, z lifts them sideways.
# Knees bend with +x, elbows with -x. Right limbs are mirrored, so the same numbers mean the same on both sides.
# Torso +y brings the right shoulder forward. air = 1 ignores the floor.
#
# A clip is a list of [seconds, pose, ease]. The recipe: wind up slowly, strike in a frame or two, hold, relax.

enum {LIN, OUT, IN, SOFT, BACK}

const REST := {
	hips = Vector3.ZERO, torso = Vector3.ZERO, head = Vector3.ZERO, spin = Vector3.ZERO, stick = Vector3(25, 0, 0),
	arm_l = Vector3(0, 0, 14), arm_r = Vector3(0, 0, 14), fore_l = Vector3(-15, 0, 0), fore_r = Vector3(-15, 0, 0),
	leg_l = Vector3(0, 0, 4), leg_r = Vector3(0, 0, 4), shin_l = Vector3.ZERO, shin_r = Vector3.ZERO,
	shift = Vector3.ZERO, size = Vector3.ONE, belly = Vector3.ONE, air = 0.0, face = "idle",
}

# ---------- shared ----------
const RUN_ARMS := {torso = Vector3(42, 0, 0), head = Vector3(-34, 0, 0), arm_l = Vector3(68, 0, 16), arm_r = Vector3(68, 0, 16), fore_l = Vector3(-6, 0, 0), fore_r = Vector3(-6, 0, 0), stick = Vector3(-60, 0, 0), face = "fight"}
const RUN_1 := {leg_l = Vector3(-72, 0, 2), shin_l = Vector3(30, 0, 0), leg_r = Vector3(38, 0, 2), shin_r = Vector3(48, 0, 0), size = Vector3(1, 0.96, 1.06)}
const RUN_2 := {leg_l = Vector3(-18, 0, 2), shin_l = Vector3(16, 0, 0), leg_r = Vector3(-6, 0, 2), shin_r = Vector3(112, 0, 0), shift = Vector3(0, 0.1, 0), size = Vector3(1, 1.06, 0.98)}
const RUN_3 := {leg_r = Vector3(-72, 0, 2), shin_r = Vector3(30, 0, 0), leg_l = Vector3(38, 0, 2), shin_l = Vector3(48, 0, 0), size = Vector3(1, 0.96, 1.06)}
const RUN_4 := {leg_r = Vector3(-18, 0, 2), shin_r = Vector3(16, 0, 0), leg_l = Vector3(-6, 0, 2), shin_l = Vector3(112, 0, 0), shift = Vector3(0, 0.1, 0), size = Vector3(1, 1.06, 0.98)}
const JUMP := {torso = Vector3(6, 0, 0), arm_l = Vector3(-150, 0, 20), fore_l = Vector3(-30, 0, 0), arm_r = Vector3(35, 0, 30), fore_r = Vector3(-50, 0, 0), leg_l = Vector3(-88, 0, 5), shin_l = Vector3(100, 0, 0), leg_r = Vector3(12, 0, 5), shin_r = Vector3(40, 0, 0), air = 1.0, size = Vector3(0.94, 1.12, 0.94), face = "yell"}
const FALL := {torso = Vector3(12, 0, 0), arm_l = Vector3(0, 0, 118), arm_r = Vector3(0, 0, 118), fore_l = Vector3(-35, 0, 0), fore_r = Vector3(-35, 0, 0), leg_l = Vector3(-40, 0, 14), shin_l = Vector3(60, 0, 0), leg_r = Vector3(8, 0, 14), shin_r = Vector3(50, 0, 0), air = 1.0, face = "fight"}
const LAND := {torso = Vector3(38, 0, 0), head = Vector3(-20, 0, 0), arm_l = Vector3(20, 0, 55), arm_r = Vector3(20, 0, 55), leg_l = Vector3(-85, 0, 22), shin_l = Vector3(105, 0, 0), leg_r = Vector3(-60, 0, 22), shin_r = Vector3(110, 0, 0), size = Vector3(1.18, 0.8, 1.18), face = "fight"}
const BLOCK := {torso = Vector3(22, 0, 0), head = Vector3(14, 0, 0), arm_l = Vector3(-78, -22, 0), arm_r = Vector3(-78, -22, 0), fore_l = Vector3(-88, -20, 0), fore_r = Vector3(-88, -20, 0), stick = Vector3(60, 0, 60), leg_l = Vector3(-45, 0, 10), shin_l = Vector3(62, 0, 0), leg_r = Vector3(18, 0, 10), shin_r = Vector3(48, 0, 0), size = Vector3(1.05, 0.94, 1.05), face = "fight"}
const HURT_A := {torso = Vector3(-34, 25, 0), head = Vector3(-38, 30, 0), arm_l = Vector3(-60, 30, 40), arm_r = Vector3(-50, 40, 50), fore_l = Vector3(-10, 0, 0), leg_l = Vector3(-50, 0, 8), shin_l = Vector3(20, 0, 0), leg_r = Vector3(12, 0, 8), shin_r = Vector3(35, 0, 0), size = Vector3(1, 0.94, 1.14), face = "hurt"}
const HURT_B := {torso = Vector3(36, -20, 0), head = Vector3(30, -35, 10), arm_l = Vector3(-70, 0, 20), arm_r = Vector3(-85, 0, 20), fore_l = Vector3(-20, 0, 0), leg_l = Vector3(-30, 0, 10), shin_l = Vector3(70, 0, 0), leg_r = Vector3(-15, 0, 10), shin_r = Vector3(70, 0, 0), shift = Vector3(0, 0, -0.18), belly = Vector3(1.2, 1, 0.55), face = "hurt"}
const FLAIL_A := {torso = Vector3(-30, 0, 0), head = Vector3(-25, 0, 0), arm_l = Vector3(-140, 0, 30), arm_r = Vector3(-60, 0, 60), leg_l = Vector3(-70, 0, 15), shin_l = Vector3(20, 0, 0), leg_r = Vector3(-30, 0, 20), shin_r = Vector3(70, 0, 0), air = 1.0, face = "hurt"}
const FLAIL_B := {torso = Vector3(-30, 0, 0), head = Vector3(-25, 0, 0), arm_l = Vector3(-60, 0, 60), arm_r = Vector3(-140, 0, 30), leg_l = Vector3(-30, 0, 20), shin_l = Vector3(70, 0, 0), leg_r = Vector3(-70, 0, 15), shin_r = Vector3(20, 0, 0), air = 1.0, face = "hurt"}
const LYING := {spin = Vector3(-88, 0, 0), shift = Vector3(0, 0, -0.74), arm_l = Vector3(0, 0, 95), arm_r = Vector3(0, 0, 100), leg_l = Vector3(-8, 0, 20), leg_r = Vector3(-35, 0, 14), shin_r = Vector3(60, 0, 0), air = 1.0, face = "ko"}
const CROUCH := {torso = Vector3(40, 0, 0), head = Vector3(-25, 0, 0), arm_l = Vector3(-55, 0, 25), arm_r = Vector3(-55, 0, 25), fore_l = Vector3(-10, 0, 0), leg_l = Vector3(-95, 0, 15), shin_l = Vector3(120, 0, 0), leg_r = Vector3(-50, 0, 15), shin_r = Vector3(125, 0, 0), face = "fight"}
const HORSE := {torso = Vector3(16, 0, 0), head = Vector3(-14, 0, 0), arm_l = Vector3(12, 0, 42), arm_r = Vector3(12, 0, 42), fore_l = Vector3(-105, 0, 0), fore_r = Vector3(-105, 0, 0), stick = Vector3(60, 0, 0), leg_l = Vector3(-52, 0, 38), shin_l = Vector3(66, 0, 0), leg_r = Vector3(-52, 0, 38), shin_r = Vector3(66, 0, 0), size = Vector3(1.06, 0.93, 1.06)}
const BURST := {torso = Vector3(-22, 0, 0), head = Vector3(-34, 0, 0), arm_l = Vector3(10, 0, 72), arm_r = Vector3(10, 0, 72), fore_l = Vector3(-60, 0, 0), fore_r = Vector3(-60, 0, 0), stick = Vector3(70, 0, 0), leg_l = Vector3(-22, 0, 30), shin_l = Vector3(26, 0, 0), leg_r = Vector3(-22, 0, 30), shin_r = Vector3(26, 0, 0), size = Vector3(0.95, 1.12, 0.95), face = "yell"}
const BRACE := {torso = Vector3(28, 0, 0), head = Vector3(6, 0, 0), arm_l = Vector3(-98, 12, 0), arm_r = Vector3(-98, 12, 0), fore_l = Vector3(-12, 0, 0), fore_r = Vector3(-12, 0, 0), stick = Vector3(0, 0, 80), leg_l = Vector3(-55, 0, 12), shin_l = Vector3(60, 0, 0), leg_r = Vector3(44, 0, 12), shin_r = Vector3(18, 0, 0), face = "shock"}
const SPLAT := {spin = Vector3(0, -65, 0), torso = Vector3(-4, 0, 0), arm_l = Vector3(0, 0, 135), arm_r = Vector3(0, 0, 112), fore_l = Vector3(0, 0, 25), fore_r = Vector3(0, 0, 20), leg_l = Vector3(0, 0, 42), shin_l = Vector3(0, 0, -20), leg_r = Vector3(0, 0, 55), shin_r = Vector3(0, 0, -30), size = Vector3(1.15, 1.05, 0.35), air = 1.0, face = "ko"}
const EAT := {torso = Vector3(-10, 0, 0), head = Vector3(-10, 0, 0), arm_l = Vector3(-80, -25, 0), arm_r = Vector3(-80, -25, 0), fore_l = Vector3(-80, 0, 0), fore_r = Vector3(-80, 0, 0), size = Vector3(1.05, 1.05, 1.05), belly = Vector3(1.25, 1.2, 1.3), face = "full"}
const FLURRY_L := {torso = Vector3(20, -48, 0), head = Vector3(-10, 30, 0), arm_l = Vector3(-95, 40, 0), fore_l = Vector3(0, 0, 0), arm_r = Vector3(35, 20, 15), fore_r = Vector3(-120, 0, 0), leg_l = Vector3(-55, 0, 10), shin_l = Vector3(52, 0, 0), leg_r = Vector3(40, 0, 10), shin_r = Vector3(26, 0, 0), size = Vector3(1, 1, 1.18), stick = Vector3(80, 0, 0), face = "yell"}
const FLURRY_R := {torso = Vector3(20, 48, 0), head = Vector3(-10, -30, 0), arm_r = Vector3(-95, 40, 0), fore_r = Vector3(0, 0, 0), arm_l = Vector3(35, 20, 15), fore_l = Vector3(-120, 0, 0), leg_l = Vector3(-55, 0, 10), shin_l = Vector3(52, 0, 0), leg_r = Vector3(40, 0, 10), shin_r = Vector3(26, 0, 0), size = Vector3(1, 1, 1.18), stick = Vector3(80, 0, 0), face = "yell"}

# ---------- mihi ----------
const M_STAND := {torso = Vector3(12, -14, 0), head = Vector3(-6, 10, 0), arm_l = Vector3(-62, 6, 8), fore_l = Vector3(-88, 0, 0), arm_r = Vector3(-30, 8, 12), fore_r = Vector3(-108, 0, 0), leg_l = Vector3(-32, 0, 9), shin_l = Vector3(34, 0, 0), leg_r = Vector3(20, 0, 9), shin_r = Vector3(26, 0, 0)}
const M_BOB := {torso = Vector3(18, -14, 0), head = Vector3(-10, 10, 0), arm_l = Vector3(-54, 6, 14), fore_l = Vector3(-96, 0, 0), arm_r = Vector3(-24, 8, 18), fore_r = Vector3(-112, 0, 0), leg_l = Vector3(-44, 0, 11), shin_l = Vector3(56, 0, 0), leg_r = Vector3(12, 0, 11), shin_r = Vector3(46, 0, 0), size = Vector3(1.04, 0.95, 1.04), belly = Vector3(1.08, 0.92, 1.06)}
const M_JAB_WIND := {torso = Vector3(8, 30, 0), head = Vector3(0, -20, 0), arm_l = Vector3(15, 10, 15), fore_l = Vector3(-125, 0, 0), arm_r = Vector3(-55, 8, 8), fore_r = Vector3(-105, 0, 0), leg_l = Vector3(-20, 0, 8), shin_l = Vector3(40, 0, 0), leg_r = Vector3(10, 0, 8), shin_r = Vector3(40, 0, 0), size = Vector3(1.04, 0.96, 0.94), face = "fight"}
const M_JAB := {torso = Vector3(18, -42, 0), head = Vector3(-10, 30, 0), arm_l = Vector3(-94, 40, 0), fore_l = Vector3(0, 0, 0), arm_r = Vector3(10, 12, 12), fore_r = Vector3(-120, 0, 0), leg_l = Vector3(-52, 0, 8), shin_l = Vector3(40, 0, 0), leg_r = Vector3(36, 0, 8), shin_r = Vector3(16, 0, 0), size = Vector3(0.96, 0.98, 1.2), face = "yell"}
const M_CROSS_WIND := {torso = Vector3(6, -52, 0), head = Vector3(0, 35, 0), arm_r = Vector3(40, 20, 25), fore_r = Vector3(-120, 0, 0), arm_l = Vector3(-80, 20, 0), fore_l = Vector3(-60, 0, 0), leg_l = Vector3(-30, 0, 8), shin_l = Vector3(45, 0, 0), leg_r = Vector3(5, 0, 8), shin_r = Vector3(55, 0, 0), size = Vector3(1.05, 0.95, 0.92), face = "fight"}
const M_CROSS := {torso = Vector3(26, 58, 0), head = Vector3(-16, -40, 0), arm_r = Vector3(-96, 54, 0), fore_r = Vector3(0, 0, 0), arm_l = Vector3(30, 20, 20), fore_l = Vector3(-110, 0, 0), leg_l = Vector3(-66, 0, 8), shin_l = Vector3(56, 0, 0), leg_r = Vector3(48, 0, 8), shin_r = Vector3(6, 0, 0), size = Vector3(0.93, 0.96, 1.3), face = "yell"}
const M_UPPER_WIND := {torso = Vector3(48, -40, 0), head = Vector3(-35, 25, 0), arm_r = Vector3(45, 0, 20), fore_r = Vector3(-90, 0, 0), arm_l = Vector3(-70, 0, 10), fore_l = Vector3(-70, 0, 0), leg_l = Vector3(-85, 0, 14), shin_l = Vector3(100, 0, 0), leg_r = Vector3(-35, 0, 14), shin_r = Vector3(105, 0, 0), size = Vector3(1.14, 0.84, 1.14), face = "strain"}
const M_UPPER := {torso = Vector3(-16, 40, 0), head = Vector3(-30, -20, 0), arm_r = Vector3(-172, 0, 4), fore_r = Vector3(0, 0, 0), arm_l = Vector3(25, 0, 20), fore_l = Vector3(-60, 0, 0), leg_l = Vector3(-95, 0, 4), shin_l = Vector3(110, 0, 0), leg_r = Vector3(14, 0, 4), shin_r = Vector3(6, 0, 0), size = Vector3(0.86, 1.3, 0.86), shift = Vector3(0, 0.45, 0), face = "yell"}
const M_UPPER_SPIN := {spin = Vector3(0, 360, 0), torso = Vector3(-8, 20, 0), head = Vector3(-20, 0, 0), arm_r = Vector3(-170, 0, 6), fore_r = Vector3(-10, 0, 0), arm_l = Vector3(20, 0, 40), leg_l = Vector3(-60, 0, 8), shin_l = Vector3(90, 0, 0), leg_r = Vector3(10, 0, 8), shin_r = Vector3(30, 0, 0), shift = Vector3(0, 0.55, 0), face = "yell"}
const M_BUTT_DIVE := {torso = Vector3(30, 0, 0), head = Vector3(-10, 0, 0), spin = Vector3(-24, 0, 0), arm_l = Vector3(-165, 0, 20), arm_r = Vector3(-165, 0, 20), leg_l = Vector3(-120, 0, 14), shin_l = Vector3(12, 0, 0), leg_r = Vector3(-120, 0, 14), shin_r = Vector3(12, 0, 0), size = Vector3(0.95, 1.12, 0.95), air = 1.0, face = "yell"}
const M_BUTT_AIM := {spin = Vector3(0, -130, 0), hips = Vector3(16, 0, 0), torso = Vector3(46, 0, 0), head = Vector3(-44, 68, 0), arm_l = Vector3(-62, 0, 12), fore_l = Vector3(-6, 0, 0), arm_r = Vector3(-62, 0, 12), fore_r = Vector3(-6, 0, 0), leg_l = Vector3(-46, 0, 16), shin_l = Vector3(56, 0, 0), leg_r = Vector3(-46, 0, 16), shin_r = Vector3(56, 0, 0), face = "idle"}
const M_BUTT_STRAIN := {spin = Vector3(0, -130, 0), hips = Vector3(4, 0, 0), torso = Vector3(58, 0, 0), head = Vector3(-30, 50, 0), arm_l = Vector3(-72, 0, 14), fore_l = Vector3(-2, 0, 0), arm_r = Vector3(-72, 0, 14), fore_r = Vector3(-2, 0, 0), leg_l = Vector3(-72, 0, 18), shin_l = Vector3(88, 0, 0), leg_r = Vector3(-72, 0, 18), shin_r = Vector3(88, 0, 0), size = Vector3(1.12, 0.86, 1.06), belly = Vector3(1.3, 1.2, 1.35), face = "strain"}
const M_BUTT_FIRE := {spin = Vector3(0, -130, 0), hips = Vector3(28, 0, 0), torso = Vector3(26, 0, 0), head = Vector3(-52, 58, 0), arm_l = Vector3(-120, 0, 40), fore_l = Vector3(-10, 0, 0), arm_r = Vector3(-120, 0, 40), fore_r = Vector3(-10, 0, 0), leg_l = Vector3(-20, 0, 16), shin_l = Vector3(18, 0, 0), leg_r = Vector3(-64, 0, 16), shin_r = Vector3(50, 0, 0), size = Vector3(0.95, 1.04, 1.16), face = "yell"}
const M_PUSH_OUT := {spin = Vector3(0, -65, 0), torso = Vector3(4, 0, 0), arm_l = Vector3(0, 0, 92), arm_r = Vector3(0, 0, 92), fore_l = Vector3(0, 0, 4), fore_r = Vector3(0, 0, 4), leg_l = Vector3(0, 0, 30), leg_r = Vector3(0, 0, 30), face = "strain"}
const M_PUSH_LOSE := {spin = Vector3(0, -65, 0), torso = Vector3(6, 0, 0), arm_l = Vector3(0, 0, 100), arm_r = Vector3(0, 0, 100), fore_l = Vector3(0, 0, 78), fore_r = Vector3(0, 0, 78), leg_l = Vector3(0, 0, 14), leg_r = Vector3(0, 0, 14), face = "shock"}
const M_WIN_A := {hips = Vector3(0, 0, 14), torso = Vector3(-10, 0, -18), head = Vector3(0, 0, 14), arm_l = Vector3(0, 0, 150), arm_r = Vector3(0, 0, 100), fore_l = Vector3(0, 0, 30), fore_r = Vector3(0, 0, 70), leg_l = Vector3(-25, 0, 10), shin_l = Vector3(45, 0, 0), leg_r = Vector3(0, 0, 20), belly = Vector3(1.35, 1.0, 1.25), face = "happy"}
const M_WIN_B := {hips = Vector3(0, 0, -14), torso = Vector3(-10, 0, 18), head = Vector3(0, 0, -14), arm_l = Vector3(0, 0, 100), arm_r = Vector3(0, 0, 150), fore_l = Vector3(0, 0, 70), fore_r = Vector3(0, 0, 30), leg_r = Vector3(-25, 0, 10), shin_r = Vector3(45, 0, 0), leg_l = Vector3(0, 0, 20), belly = Vector3(1.0, 1.25, 1.1), face = "happy"}
const M_WIN_C := {spin = Vector3(0, 180, 0), hips = Vector3(20, 0, 0), torso = Vector3(20, 0, 0), arm_l = Vector3(0, 0, 60), arm_r = Vector3(0, 0, 60), fore_l = Vector3(0, 0, -110), fore_r = Vector3(0, 0, -110), leg_l = Vector3(-50, 0, 12), shin_l = Vector3(60, 0, 0), leg_r = Vector3(-50, 0, 12), shin_r = Vector3(60, 0, 0), face = "happy"}
const M_INTRO_A := {torso = Vector3(-10, 0, 0), head = Vector3(-14, 0, 0), arm_l = Vector3(-60, -30, 10), arm_r = Vector3(-50, -30, 10), fore_l = Vector3(-30, -60, 0), fore_r = Vector3(-40, -60, 0), leg_l = Vector3(0, 0, 14), leg_r = Vector3(0, 0, 14), belly = Vector3(1.15, 1.1, 1.2), face = "glint"}
const M_INTRO_B := {torso = Vector3(10, 34, 0), head = Vector3(-4, -24, 8), arm_r = Vector3(-88, 30, 0), fore_r = Vector3(-4, 0, 0), arm_l = Vector3(20, 0, 40), fore_l = Vector3(-100, 0, 0), leg_l = Vector3(-46, 0, 14), shin_l = Vector3(40, 0, 0), leg_r = Vector3(26, 0, 14), shin_r = Vector3(8, 0, 0), size = Vector3(0.98, 1.02, 1.1), face = "yell"}

# ---------- Meghana ----------
const G_STAND := {torso = Vector3(16, -24, 0), head = Vector3(-10, 18, 0), arm_r = Vector3(-34, 10, 20), fore_r = Vector3(-44, 0, 0), stick = Vector3(30, 0, 0), arm_l = Vector3(24, 10, 34), fore_l = Vector3(-60, 0, 0), leg_l = Vector3(-46, 0, 12), shin_l = Vector3(48, 0, 0), leg_r = Vector3(34, 0, 12), shin_r = Vector3(26, 0, 0), face = "fight"}
const G_BOB := {torso = Vector3(20, -20, 0), head = Vector3(-12, 16, 0), arm_r = Vector3(-28, 10, 26), fore_r = Vector3(-52, 0, 0), stick = Vector3(38, 0, 0), arm_l = Vector3(30, 10, 42), fore_l = Vector3(-52, 0, 0), leg_l = Vector3(-56, 0, 14), shin_l = Vector3(68, 0, 0), leg_r = Vector3(26, 0, 14), shin_r = Vector3(46, 0, 0), size = Vector3(1.03, 0.95, 1.03), face = "fight"}
const G_SLASH_WIND := {torso = Vector3(10, -70, 0), head = Vector3(0, 50, 0), arm_r = Vector3(-88, 70, 0), fore_r = Vector3(-50, 0, 0), stick = Vector3(40, 0, 0), arm_l = Vector3(-60, 0, 10), fore_l = Vector3(-40, 0, 0), leg_l = Vector3(-30, 0, 10), shin_l = Vector3(48, 0, 0), leg_r = Vector3(16, 0, 10), shin_r = Vector3(50, 0, 0), size = Vector3(1.05, 0.95, 0.95), face = "fight"}
const G_SLASH := {torso = Vector3(22, 62, 0), head = Vector3(-12, -45, 0), arm_r = Vector3(-88, 12, 0), fore_r = Vector3(0, 0, 0), stick = Vector3(88, 0, 0), arm_l = Vector3(30, 0, 50), fore_l = Vector3(-20, 0, 0), leg_l = Vector3(-64, 0, 10), shin_l = Vector3(54, 0, 0), leg_r = Vector3(46, 0, 10), shin_r = Vector3(8, 0, 0), size = Vector3(1.02, 0.95, 1.22), face = "yell"}
const G_RISE_WIND := {torso = Vector3(36, 40, 0), head = Vector3(-20, -30, 0), arm_r = Vector3(-20, -40, 0), fore_r = Vector3(-10, 0, 0), stick = Vector3(100, 0, 0), arm_l = Vector3(-30, 0, 20), leg_l = Vector3(-70, 0, 12), shin_l = Vector3(90, 0, 0), leg_r = Vector3(-10, 0, 12), shin_r = Vector3(80, 0, 0), size = Vector3(1.08, 0.88, 1.08), face = "fight"}
const G_RISE := {torso = Vector3(-6, -36, 0), head = Vector3(-10, 25, 0), arm_r = Vector3(-140, 40, 20), fore_r = Vector3(0, 0, 0), stick = Vector3(80, 0, 0), arm_l = Vector3(30, 0, 40), leg_l = Vector3(-50, 0, 10), shin_l = Vector3(30, 0, 0), leg_r = Vector3(34, 0, 10), shin_r = Vector3(4, 0, 0), size = Vector3(0.94, 1.14, 1.06), face = "yell"}
const G_GOLF_WIND := {torso = Vector3(24, -78, 0), head = Vector3(6, 60, 0), arm_r = Vector3(-120, 70, 0), fore_r = Vector3(-60, 0, 0), arm_l = Vector3(-110, -60, 0), fore_l = Vector3(-30, 0, 0), stick = Vector3(20, 0, 0), leg_l = Vector3(-40, 0, 18), shin_l = Vector3(50, 0, 0), leg_r = Vector3(-10, 0, 18), shin_r = Vector3(60, 0, 0), size = Vector3(1.1, 0.9, 1.0), face = "grin"}
const G_GOLF := {torso = Vector3(-14, 84, 0), head = Vector3(-14, -60, 0), arm_r = Vector3(-128, 20, 0), fore_r = Vector3(-4, 0, 0), arm_l = Vector3(-128, 10, 0), fore_l = Vector3(-30, 0, 0), stick = Vector3(84, 0, 0), leg_l = Vector3(-44, 0, 12), shin_l = Vector3(20, 0, 0), leg_r = Vector3(40, 0, 12), shin_r = Vector3(30, 0, 0), size = Vector3(0.92, 1.18, 1.12), shift = Vector3(0, 0.08, 0), face = "yell"}
const G_CHOP_WIND := {torso = Vector3(-26, 0, 0), head = Vector3(10, 0, 0), arm_r = Vector3(-175, 0, 10), fore_r = Vector3(-60, 0, 0), arm_l = Vector3(-170, 0, 6), fore_l = Vector3(-60, 0, 0), stick = Vector3(20, 0, 0), leg_l = Vector3(-30, 0, 8), shin_l = Vector3(100, 0, 0), leg_r = Vector3(-10, 0, 8), shin_r = Vector3(110, 0, 0), air = 1.0, size = Vector3(0.94, 1.14, 0.94), face = "yell"}
const G_CHOP := {torso = Vector3(50, 0, 0), head = Vector3(-30, 0, 0), arm_r = Vector3(-70, 0, 4), fore_r = Vector3(0, 0, 0), arm_l = Vector3(-70, 0, 0), fore_l = Vector3(0, 0, 0), stick = Vector3(80, 0, 0), leg_l = Vector3(-70, 0, 14), shin_l = Vector3(80, 0, 0), leg_r = Vector3(20, 0, 14), shin_r = Vector3(60, 0, 0), air = 1.0, size = Vector3(1, 1.05, 1.1), face = "yell"}
const G_SIGN := {torso = Vector3(0, 0, 0), head = Vector3(8, 0, 0), arm_l = Vector3(-52, -30, 6), arm_r = Vector3(-52, -30, 6), fore_l = Vector3(-76, 0, 0), fore_r = Vector3(-76, 0, 0), stick = Vector3(38, 0, 0), leg_l = Vector3(-8, 0, 22), shin_l = Vector3(10, 0, 0), leg_r = Vector3(-8, 0, 22), shin_r = Vector3(10, 0, 0), face = "glint"}
const G_CALL_A := {torso = Vector3(-24, 0, 0), head = Vector3(-26, 0, 0), arm_l = Vector3(-20, 0, 118), arm_r = Vector3(-20, 0, 118), fore_l = Vector3(-30, 0, 0), fore_r = Vector3(-30, 0, 0), stick = Vector3(60, 0, 0), leg_l = Vector3(-14, 0, 26), shin_l = Vector3(16, 0, 0), leg_r = Vector3(-14, 0, 26), shin_r = Vector3(16, 0, 0), size = Vector3(0.97, 1.06, 0.97), face = "yell"}
const G_CALL_B := {torso = Vector3(-18, 0, 0), head = Vector3(-34, 0, 4), arm_l = Vector3(-20, 0, 108), arm_r = Vector3(-20, 0, 108), fore_l = Vector3(-40, 0, 0), fore_r = Vector3(-40, 0, 0), stick = Vector3(60, 0, 0), leg_l = Vector3(-20, 0, 26), shin_l = Vector3(28, 0, 0), leg_r = Vector3(-20, 0, 26), shin_r = Vector3(28, 0, 0), face = "grin"}
const G_CLAP := {torso = Vector3(30, 0, 0), head = Vector3(-10, 0, 0), arm_l = Vector3(-92, -12, 0), arm_r = Vector3(-92, -12, 0), fore_l = Vector3(-4, 0, 0), fore_r = Vector3(-4, 0, 0), stick = Vector3(0, 0, 0), leg_l = Vector3(-50, 0, 16), shin_l = Vector3(56, 0, 0), leg_r = Vector3(24, 0, 16), shin_r = Vector3(20, 0, 0), size = Vector3(0.96, 0.96, 1.16), face = "yell"}
const G_WIN_A := {torso = Vector3(-22, 0, 0), head = Vector3(-24, 0, 0), arm_r = Vector3(-40, 20, 20), fore_r = Vector3(-110, 0, 0), stick = Vector3(-50, 0, 0), arm_l = Vector3(0, 0, 48), fore_l = Vector3(0, 0, -100), leg_l = Vector3(0, 0, 16), leg_r = Vector3(0, 0, 10), face = "grin"}
const G_WIN_B := {torso = Vector3(4, 0, 0), head = Vector3(-6, 0, 0), arm_r = Vector3(-34, 20, 24), fore_r = Vector3(-116, 0, 0), stick = Vector3(-50, 0, 0), arm_l = Vector3(0, 0, 52), fore_l = Vector3(0, 0, -106), leg_l = Vector3(-14, 0, 18), shin_l = Vector3(24, 0, 0), leg_r = Vector3(-14, 0, 12), shin_r = Vector3(24, 0, 0), size = Vector3(1.03, 0.95, 1.03), face = "happy"}
const G_TWIRL_A := {torso = Vector3(4, 10, 0), arm_r = Vector3(-95, 10, 0), fore_r = Vector3(-20, 0, 0), stick = Vector3(0, 0, 0), arm_l = Vector3(20, 0, 40), fore_l = Vector3(-80, 0, 0), leg_l = Vector3(-10, 0, 14), leg_r = Vector3(10, 0, 14), face = "glint"}
const G_TWIRL_B := {torso = Vector3(4, 10, 0), arm_r = Vector3(-95, 10, 0), fore_r = Vector3(-20, 0, 0), stick = Vector3(720, 0, 0), arm_l = Vector3(20, 0, 40), fore_l = Vector3(-80, 0, 0), leg_l = Vector3(-10, 0, 14), leg_r = Vector3(10, 0, 14), face = "glint"}
const G_POINT := {torso = Vector3(14, 44, 0), head = Vector3(-8, -34, 0), arm_r = Vector3(-90, 40, 0), fore_r = Vector3(0, 0, 0), stick = Vector3(806, 0, 0), arm_l = Vector3(30, 0, 50), fore_l = Vector3(-60, 0, 0), leg_l = Vector3(-52, 0, 14), shin_l = Vector3(46, 0, 0), leg_r = Vector3(36, 0, 14), shin_r = Vector3(8, 0, 0), size = Vector3(0.97, 1.0, 1.12), face = "yell"}

static var CLIPS := {
	m_stand = [[0.24, M_BOB, SOFT], [0.48, M_STAND, SOFT]],
	g_stand = [[0.3, G_BOB, SOFT], [0.6, G_STAND, SOFT]],
	run = [[0.07, with(RUN_ARMS, RUN_1), OUT], [0.14, with(RUN_ARMS, RUN_2), LIN], [0.21, with(RUN_ARMS, RUN_3), OUT], [0.28, with(RUN_ARMS, RUN_4), LIN]],
	jump = [[0.05, LAND, OUT], [0.13, JUMP, OUT], [0.4, JUMP, LIN], [0.6, FALL, SOFT]],
	land = [[0.05, LAND, OUT], [0.2, LAND, LIN]],
	block = [[0.05, BLOCK, OUT], [0.3, BLOCK, LIN]],
	hurt_a = [[0.04, HURT_A, OUT], [0.22, HURT_A, LIN]],
	hurt_b = [[0.04, HURT_B, OUT], [0.22, HURT_B, LIN]],
	launched = [[0.05, FLAIL_A, OUT], [0.17, with(FLAIL_B, {spin = Vector3(-120, 0, 0)}), LIN], [0.29, with(FLAIL_A, {spin = Vector3(-240, 0, 0)}), LIN], [0.41, with(FLAIL_B, {spin = Vector3(-360, 0, 0)}), LIN]],
	lying = [[0.08, LYING, OUT], [0.18, with(LYING, {shift = Vector3(0, 0, -0.6)}), OUT], [0.28, LYING, IN], [0.8, LYING, LIN]],
	getup = [[0.16, CROUCH, SOFT], [0.3, CROUCH, LIN]],
	eat = [[0.08, EAT, BACK], [0.18, with(EAT, {head = Vector3(6, 0, 0)}), SOFT], [0.28, EAT, SOFT], [0.4, EAT, LIN]],
	charge = [[0.12, HORSE, OUT], [0.6, HORSE, LIN]],
	burst = [[0.1, with(HORSE, {size = Vector3(1.15, 0.8, 1.15), face = "strain"}), OUT], [0.16, BURST, BACK], [0.9, BURST, LIN]],
	brace = [[0.08, BRACE, OUT], [0.5, BRACE, LIN]],
	splat = [[0.05, SPLAT, OUT], [0.5, SPLAT, LIN]],
	flurry = [[0.05, FLURRY_L, OUT], [0.1, FLURRY_R, OUT]],
	m_hit_1 = [[0.06, M_JAB_WIND, OUT], [0.1, M_JAB, OUT], [0.2, M_JAB, LIN], [0.32, M_STAND, SOFT]],
	m_hit_2 = [[0.08, M_CROSS_WIND, OUT], [0.12, M_CROSS, OUT], [0.25, M_CROSS, LIN], [0.38, M_STAND, SOFT]],
	m_hit_3 = [[0.13, M_UPPER_WIND, OUT], [0.17, M_UPPER, OUT], [0.27, M_UPPER, LIN], [0.42, M_UPPER_SPIN, OUT], [0.56, with(LAND, {spin = Vector3(0, 360, 0)}), IN], [0.62, with(M_STAND, {spin = Vector3(0, 360, 0)}), SOFT]],
	m_dive = [[0.1, M_BUTT_DIVE, OUT], [0.6, M_BUTT_DIVE, LIN]],
	m_aim = [[0.16, M_BUTT_AIM, BACK], [0.3, M_BUTT_AIM, LIN], [0.36, with(M_BUTT_AIM, {hips = Vector3(16, 0, 16)}), SOFT], [0.44, with(M_BUTT_AIM, {hips = Vector3(16, 0, -16)}), SOFT], [0.52, with(M_BUTT_AIM, {hips = Vector3(16, 0, 16)}), SOFT], [0.6, M_BUTT_AIM, SOFT]],
	m_strain = [[0.2, M_BUTT_STRAIN, SOFT], [1.0, M_BUTT_STRAIN, LIN]],
	m_fire = [[0.06, M_BUTT_FIRE, OUT], [0.12, with(M_BUTT_FIRE, {hips = Vector3(22, 0, 0)}), LIN]],
	m_push = [[0.1, M_PUSH_OUT, OUT], [0.5, M_PUSH_OUT, LIN]],
	m_push_lose = [[0.5, M_PUSH_LOSE, SOFT], [0.6, M_PUSH_LOSE, LIN]],
	m_win = [[0.2, M_WIN_A, SOFT], [0.4, M_WIN_B, SOFT], [0.6, M_WIN_A, SOFT], [0.8, M_WIN_B, SOFT], [0.95, M_WIN_C, OUT], [1.05, with(M_WIN_C, {hips = Vector3(20, 0, 18)}), SOFT], [1.15, with(M_WIN_C, {hips = Vector3(20, 0, -18)}), SOFT], [1.25, with(M_WIN_C, {hips = Vector3(20, 0, 18)}), SOFT], [1.35, with(M_WIN_C, {hips = Vector3(20, 0, -18)}), SOFT], [1.5, with(M_WIN_A, {spin = Vector3(0, 360, 0)}), OUT]],
	m_intro = [[0.2, M_INTRO_A, SOFT], [0.75, M_INTRO_A, LIN], [0.83, M_CROSS_WIND, OUT], [0.88, M_INTRO_B, BACK], [1.6, M_INTRO_B, LIN]],
	g_hit_1 = [[0.07, G_SLASH_WIND, OUT], [0.11, G_SLASH, OUT], [0.22, G_SLASH, LIN], [0.34, G_STAND, SOFT]],
	g_hit_2 = [[0.08, G_RISE_WIND, OUT], [0.12, G_RISE, OUT], [0.25, G_RISE, LIN], [0.38, G_STAND, SOFT]],
	g_hit_3 = [[0.16, G_GOLF_WIND, OUT], [0.2, G_GOLF, OUT], [0.44, G_GOLF, LIN], [0.6, G_STAND, SOFT]],
	g_dive = [[0.1, G_CHOP_WIND, OUT], [0.16, G_CHOP, OUT], [0.6, G_CHOP, LIN]],
	g_sign = [[0.18, G_SIGN, OUT], [0.9, G_SIGN, LIN]],
	g_call = [[0.12, G_CALL_A, BACK], [0.32, G_CALL_B, SOFT], [0.52, G_CALL_A, SOFT]],
	g_clap = [[0.12, with(G_CALL_A, {size = Vector3(1.05, 0.95, 1.05)}), SOFT], [0.17, G_CLAP, OUT], [0.8, G_CLAP, LIN]],
	g_win = [[0.14, G_WIN_A, OUT], [0.28, G_WIN_B, SOFT]],
	g_intro = [[0.12, G_TWIRL_A, OUT], [0.75, G_TWIRL_B, SOFT], [0.82, with(G_SLASH_WIND, {stick = Vector3(740, 0, 0)}), OUT], [0.87, G_POINT, BACK], [1.6, G_POINT, LIN]],
}


static func with(pose: Dictionary, extra: Dictionary) -> Dictionary:
	return pose.merged(extra, true)


static func full(pose: Dictionary) -> Dictionary:
	return pose.merged(REST)


static func eased(k: float, kind: int) -> float:
	k = clampf(k, 0.0, 1.0)
	match kind:
		OUT: return 1.0 - pow(1.0 - k, 3.0)
		IN: return k * k * k
		SOFT: return k * k * (3.0 - 2.0 * k)
		BACK: return 1.0 + 2.7 * pow(k - 1.0, 3.0) + 1.7 * pow(k - 1.0, 2.0)
	return k


static func mix(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var out := {}
	for key in REST:
		out[key] = b[key] if key == "face" else lerp(a[key], b[key], k)
	return out
