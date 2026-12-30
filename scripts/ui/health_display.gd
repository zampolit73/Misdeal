extends RefCounted
## Whole HP in hero readouts only. Keep fractions in combat and save data.
static func points(value: float) -> int:
	if value <= 0.0:
		return 0
	# 180 * 1.1 can produce 198.00000000000003. Only suppress machine noise.
	var nearest := roundi(value)
	if nearest > 0 and absf(value - nearest) < 1.0e-9:
		return nearest
	return ceili(value)
