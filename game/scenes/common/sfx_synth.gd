class_name SfxSynth
extends RefCounted
## Placeholder sound effects generated in code, until real audio exists.

const MIX_RATE := 44100


## A drum thump: a pitch-dropping sine with a fast decay.
static func drum(accent: bool = false) -> AudioStreamWAV:
	var start_hz := 160.0 if accent else 120.0
	return _make(0.18, func(t: float) -> float:
		var hz := lerpf(start_hz, 50.0, minf(t / 0.12, 1.0))
		return sin(TAU * hz * t) * exp(-t * 18.0) * (1.0 if accent else 0.8))


## A wooden "thwack": a short noisy click.
static func thwack() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	return _make(0.08, func(t: float) -> float:
		return (rng.randf_range(-1.0, 1.0) * 0.6 + sin(TAU * 900.0 * t) * 0.4) * exp(-t * 60.0))


## A low buzz for mistakes.
static func buzz() -> AudioStreamWAV:
	return _make(0.25, func(t: float) -> float:
		return signf(sin(TAU * 90.0 * t)) * 0.25 * exp(-t * 8.0))


static func _make(seconds: float, sample: Callable) -> AudioStreamWAV:
	var count := int(seconds * MIX_RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var v: float = sample.call(float(i) / MIX_RATE)
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = data
	return wav
