extends RefCounted
## WIZARD 2.0 IV. One score per live Keeper, driven by the unpaused table.
## Angles are radians in the existing head axes (yaw, pitch, roll).
## Nothing here reads a card, advances the game clock, or consumes RNG.

var cue := "calm"
var focus := -1
var focus_age := 0.0
var eye_return := 0.0
var head_return := 0.0
var stare := 0.0
var study := 0.0
var inclination := 0.0
var warning := 0.0
var challenge := 0.0

var head := Vector3.ZERO
var body := Vector3.ZERO
var eyes := Vector2.ZERO
var brow := Vector2.ZERO
var cheek := Vector2.ZERO
var press := 0.0
var blink := 0.0
var stillness := 0.0
var air := 0.0
var shoulders := 0.0
var hand := Vector3.ZERO
var roll := 0.0
var finger := Vector2.ZERO
var speech_accent := 0.0

# Attack, hold and release have independent lengths. Flat parts are
# deliberate fixation points, including a held breath before a refusal.
static func beat(t: float, a: float, b: float, c: float, d: float) -> float:
	return smoothstep(a,b,t)*(1.0-smoothstep(c,d,t))


# Focus is the visible button, not the prospective outcome. Do not
# restart the question when the mouse and keyboard name the same card.
func focus_on(index: int, delta: float) -> void:
	if focus!=index:
		focus = index
		focus_age = 0.0
	focus_age = minf(5.40,focus_age+delta)
	var t := focus_age
	var near := 1.0 if focus>=0 else 0.0
	var side := -1.0 if focus==0 else 1.0
	var catch := 1.0-exp(-23.0*delta)
	var follow := 1.0-exp(-12.0*delta)
	var read := near*beat(t,0.035,0.36,0.67,1.19)
	study = lerpf(study,read,follow)
	inclination = lerpf(inclination,side*read,follow)
	# The pupil leaves the card well before the neck. When the gaze
	# meets the player the dealer waits, then checks the card again.
	# After the short glance he reads the card again. On a long pause
	# meet the player once, then resume reading. No card data is sampled.
	var held := beat(t,2.48,2.63,4.32,4.53)
	var settle := beat(t,2.65,3.06,4.45,5.03)
	stare = lerpf(stare,near*settle,follow)
	var glance := beat(t,0.69,0.80,1.75,1.91)+held
	var turn := beat(t,0.82,1.18,1.88,2.34)+settle
	eye_return = lerpf(eye_return,near*glance,catch)
	head_return = lerpf(head_return,near*turn,follow)
	var doubt := near*warning*beat(t,0.27,0.71,1.19,1.82)
	challenge = lerpf(challenge,doubt,follow)


# Sample only signals which have already been revealed by the stage.
# Filter the combined score so a stronger outcome can interrupt another.
func advance(dt: float, t: float, danger: bool, line_time: float, syllables: PackedVector2Array, recorded: bool) -> void:
	if dt<=0.0:
		return
	var quick := 1.0-exp(-24.0*dt)
	var weight := 1.0-exp(-14.0*dt)
	warning = lerpf(warning,float(danger),weight)
	# One small preparatory intake per printed line. A stress anticipates
	# the open vowel. The jaw itself stays under the existing viseme driver.
	var stress := 0.0
	var intake := 0.0
	if not recorded and not syllables.is_empty():
		intake = beat(line_time,0.0,0.155,0.19,0.55)
		var idx := floori((line_time-0.075)*12.0)
		if idx>=0 and idx<syllables.size():
			var pause := idx==0 or syllables[idx-1].is_zero_approx()
			stress = syllables[idx].x*(1.0 if pause else 0.19)
	speech_accent = lerpf(speech_accent,stress,1.0-exp(-9.0*dt))
	var direction := Vector3.ZERO
	var lean := Vector3.ZERO
	var glance := Vector2.ZERO
	var arches := Vector2.ZERO
	var corners := Vector2.ZERO
	var tension := 0.0
	var close := 0.0
	var pause_air := 0.0
	var chest := 0.0
	var shrug := 0.0
	var lift := Vector3.ZERO
	var turn := 0.0
	var fingers := Vector2.ZERO
	var first := beat(t,0.01,0.21,0.39,0.78)
	var hold := beat(t,0.14,0.56,0.96,1.88)
	var late := beat(t,0.45,0.86,1.14,1.94)
	match cue:
		"smirk","satisfaction","contempt","condescension":
			# One cheek starts it. Chin rises after the smile has caught.
			var scorn := cue=="contempt" or cue=="condescension"
			var amount := 0.68 if cue=="satisfaction" else 1.0
			var curl := beat(t,0.12,0.45,0.91,1.69)*amount
			var away := 1.0 if scorn else -1.0
			direction = Vector3(away*0.102*late,-0.087*hold+0.029*first,away*0.113*hold)*amount
			lean = Vector3(-away*0.086*hold,0.024*first,-0.098*late)*amount
			glance = Vector2(-away*0.61*late,-0.0025*hold)
			arches = Vector2(-0.29,0.48)*first+Vector2(-0.13,0.22)*late
			corners = Vector2(0.45,-0.096)*curl
			if not scorn:
				# The dealer shows his hand only after the outcome. Lead with
				# the right arch, then pull the same corner against the tilt.
				var arch := beat(t,0.025,0.31,0.77,1.39)*amount
				arches = Vector2(-0.34,0.79)*arch+Vector2(-0.10,0.15)*late*amount
				corners = Vector2(-0.32,0.84)*curl
			tension = 0.22*first
			close = 0.91*beat(t,1.16,1.24,1.27,1.42)
			pause_air = hold*0.86
			chest = 0.43*first-0.71*late
			shrug = 0.041*late
			if cue=="smirk":
				# He lets the player see the smile before he draws away.
				# Keep the eyes on them through the turn, then look down.
				var relish := beat(t,0.38,0.78,1.02,1.61)
				var retreat := beat(t,0.86,1.34,1.52,2.08)
				direction += Vector3(-0.081,0.031,-0.078)*relish
				direction.y -= 0.056*retreat
				lean += Vector3(0.046,-0.006,0.156)*relish
				lean.z -= 0.075*retreat
				glance += Vector2(0.24*relish,-0.003*retreat)
				arches.y += 0.26*relish
				close = 0.91*beat(t,1.34,1.43,1.50,1.65)
				chest += 0.39*relish-0.26*retreat
			# Roll the signet out, open the index before the middle,
			# then set the hand down. No straight interpolation of the bones.
			var raise := beat(t,0.19,0.55,0.80,1.40)*(1.0 if scorn else 0.50)*amount
			var brush := beat(t,0.54,0.91,1.03,1.47)*amount
			lift = Vector3(-0.143*raise+0.106*brush,0.158*raise+0.077*brush,0.097*raise-0.051*brush)
			turn = 0.212*raise-0.084*brush
			fingers = Vector2(beat(t,0.12,0.42,0.68,1.16),beat(t,0.41,0.75,0.91,1.31))*amount
		"fury","irritation":
			# Catch the breath, compress forward. A victory then earns
			# the same grudging nod as respect, after the eyes drop.
			var force := 1.0 if cue=="fury" else 0.60
			var recoil := beat(t,0.0,0.14,0.19,0.47)*force
			var lock := beat(t,0.22,0.54,0.94,1.31)*force
			var concede := beat(t,1.33,1.69,1.77,2.21) if cue=="fury" else 0.0
			direction = Vector3(-0.049*lock,-0.087*recoil+0.084*lock+0.132*concede,0.056*recoil-0.042*lock)
			lean = Vector3(-0.045*lock,-0.044*lock-0.027*concede,0.184*lock-0.113*recoil)
			glance = Vector2(0.25*lock,0.005*lock-0.005*concede)
			arches = Vector2(0.39,0.34)*recoil-Vector2(0.19,0.24)*lock
			corners = Vector2(-0.14,-0.19)*lock
			tension = 0.56*lock
			close = beat(t,1.29,1.39,1.44,1.61)*force
			chest = 0.84*recoil-0.42*lock-0.68*concede
			pause_air = lock
			shrug = 0.052*recoil
			if cue=="fury":
				# A win disarms him. Turn aside, clamp the jaw, then
				# meet the player's eye again just before the grudging nod.
				var balk := beat(t,0.12,0.48,0.78,1.25)
				direction += Vector3(0.224,-0.068,0.122)*balk
				lean += Vector3(-0.081,0.032,-0.104)*balk
				glance.x -= 0.96*beat(t,0.34,0.56,0.81,1.17)
				arches += Vector2(-0.23,0.17)*balk
				tension += 0.24*balk
				shrug -= 0.054*balk
		"respect","disappointment":
			var assent := cue=="respect"
			var nod := beat(t,0.29,0.67,0.83,1.35)
			direction.y = 0.163*nod-0.030*first-0.019*late
			direction.x = -0.11*late if not assent else 0.0
			direction.z = -0.046*late if not assent else 0.022*first
			lean = Vector3(0.0,-0.026*nod,0.062*nod)
			glance = Vector2(0.0,-0.005*first+0.002*late)
			close = beat(t,0.30,0.40,0.48,0.65)
			chest = -0.78*hold
			pause_air = 0.57*first
		"shock","anxiety","curiosity","suspicion":
			var recoil := cue=="shock" or cue=="anxiety"
			var strength := 1.0 if cue=="shock" or cue=="suspicion" else 0.67
			direction = Vector3(0.082*late,(-0.103 if recoil else 0.049)*first,-0.097*hold)*strength
			lean = Vector3(0.067*late,0.036*first,(-0.141*first if recoil else 0.117*hold))*strength
			glance = Vector2(-0.47*late,0.002*first)
			arches = (Vector2(0.24,0.35) if recoil else Vector2(-0.24,0.42))*first
			pause_air = 0.83*hold
			chest = 0.72*first-0.35*late
			close = 0.86*beat(t,0.93,1.00,1.03,1.18)
	# The long look is a single question. Wait for the eyes to catch up,
	# then let one brow, the head and the shoulders follow in succession.
	# Equal on either card. An explicit response takes priority immediately.
	if focus>=0 and (cue=="calm" or t>=2.22):
		var arch := beat(focus_age,2.74,3.01,3.48,4.13)
		var ask := beat(focus_age,2.90,3.37,3.86,4.41)
		var closer := beat(focus_age,3.02,3.56,3.99,4.60)
		arches += Vector2(0.68,-0.28)*arch
		direction += Vector3(0.035,0.040,-0.114)*ask
		lean += Vector3(0.059,-0.035,0.158)*closer
		shrug += 0.039*closer
		corners += Vector2(0.37,-0.09)*closer
	head = head.lerp(direction,weight)
	body = body.lerp(lean,weight)
	eyes = eyes.lerp(glance,quick)
	brow = brow.lerp(arches,quick)
	cheek = cheek.lerp(corners,weight)
	press = lerpf(press,tension,weight)
	blink = lerpf(blink,close,1.0-exp(-44.0*dt))
	stillness = lerpf(stillness,pause_air,weight)
	air = lerpf(air,chest+0.48*intake,weight)
	shoulders = lerpf(shoulders,shrug,weight)
	hand = hand.lerp(lift,weight)
	roll = lerpf(roll,turn,weight)
	finger = finger.lerp(fingers,quick)


# A shorter intake and a long release. The resting shoulders and the
# face use the same air supply, with a brief suspension under scrutiny.
func breathe(phase: float, voice: float) -> float:
	var cycle := fposmod(phase+1.19,TAU)/TAU
	var rise := beat(cycle,0.0,0.35,0.405,1.0)
	var breath := (rise*2.0-1.0)*(0.87+0.14*sin(phase*0.48))
	var hold := maxf(stillness,0.86*challenge)
	return clampf(breath*(1.0-0.62*hold)*(1.0-0.31*voice)+air,-1.21,1.24)
