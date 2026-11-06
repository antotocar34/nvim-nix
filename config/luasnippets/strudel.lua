-- LuaSnip snippets for Strudel (*.str / *.std buffers, filetype "strudel").
-- Bodies use LSP snippet syntax: $1/${1:default} are tab stops, $0 is the final cursor position.
-- Chainable method snippets have no leading dot: type `.` yourself, then the trigger (e.g. `.lpf<Tab>`).

local ls = require("luasnip")

local function snip(trig, desc, body)
  return ls.parser.parse_snippet({ trig = trig, desc = desc }, body)
end

return {
  -- Structure / tempo
  snip("cpm", "setcpm(bpm/beats per cycle)", "setcpm(${1:120}/${2:4})"),
  snip("cps", "setcps(cycles per second)", "setcps(${1:0.5})"),
  snip("pat", "$: labelled pattern (plays in parallel)", "\\$: $0"),
  snip("mute", "_$: muted pattern", "_\\$: $0"),
  snip("stack", "stack(...) patterns in parallel", "stack(\n  ${1},\n  ${2}\n)$0"),
  snip("cat", "cat(...) one pattern per cycle", "cat(${1}, ${2})$0"),
  snip("arrange", "arrange([cycles, pattern], ...)", "arrange(\n  [${1:4}, ${2:a}],\n  [${3:4}, ${4:b}],\n)$0"),
  snip("samples", "load a sample pack", "samples('${1:github:tidalcycles/dirt-samples}')"),
  snip("slider", "inline slider(value, min, max)", "slider(${1:0.5}, ${2:0}, ${3:1})"),
  snip("hush", "stop everything", "hush()"),

  -- Starter template
  snip("beat", "full starter: drums + bass", table.concat({
    "setcpm(${1:120}/4)",
    "",
    "\\$: s(\"bd*4\").bank(\"${2:RolandTR909}\")",
    "\\$: s(\"~ cp\").bank(\"${2}\")",
    "\\$: s(\"hh*8\").bank(\"${2}\").gain(\".4 .8\")",
    "\\$: note(\"${3:<c2 c2 eb2 g1>*4}\").s(\"sawtooth\").lpf(${4:600})",
    "$0",
  }, "\n")),

  -- Patterns
  snip("drums", "drum kit pattern", "s(\"${1:bd*4}, ${2:~ sd ~ sd}, ${3:hh*8}\").bank(\"${4:RolandTR909}\")$0"),
  snip("s", "s(\"...\") sound pattern", "s(\"${1:bd sd}\")$0"),
  snip("sb", "sound + bank", "s(\"${1:bd sd}\").bank(\"${2:RolandTR808}\")$0"),
  snip("euc", "euclidean rhythm", "s(\"${1:bd}(${2:3},${3:8})\")$0"),
  snip("note", "note pattern + synth", "note(\"${1:c3 e3 g3}\").s(\"${2:sawtooth}\")$0"),
  snip("n", "scale degrees", "n(\"${1:0 2 4 <6 7>}\").scale(\"${2:C:minor}\")$0"),
  snip("arp", "scale arpeggio", "n(\"${1:0 2 4 6}*2\").scale(\"${2:C4:minor}\").s(\"${3:triangle}\")$0"),
  snip("chord", "chord progression", "chord(\"${1:<Am7 Dm7 G7 C^7>}\").voicing()$0"),
  snip("bass", "filtered bassline", "note(\"${1:<c2 eb2 f2 g2>*2}\").s(\"${2:sawtooth}\").lpf(${3:400})$0"),
  snip("sig", "continuous signal in a range", "${1:sine}.range(${2:200}, ${3:2000}).slow(${4:4})"),

  -- Chainable methods (type the dot first)
  snip("lpf", "low-pass filter", "lpf(${1:800})"),
  snip("lpfq", "low-pass filter + resonance", "lpf(${1:800}).lpq(${2:5})"),
  snip("hpf", "high-pass filter", "hpf(${1:200})"),
  snip("sweep", "LFO filter sweep", "lpf(${1:sine}.range(${2:200}, ${3:2000}).slow(${4:8}))"),
  snip("vowel", "vowel filter", "vowel(\"${1:<a e i o>}\")"),
  snip("gain", "gain", "gain(${1:0.8})"),
  snip("pan", "pan", "pan(${1:sine.slow(4)})"),
  snip("room", "reverb", "room(${1:0.5})"),
  snip("delay", "delay", "delay(${1:0.5}).delaytime(${2:0.125}).delayfeedback(${3:0.5})"),
  snip("crush", "bitcrusher", "crush(${1:4})"),
  snip("shape", "waveshaping distortion", "shape(${1:0.5})"),
  snip("adsr", "envelope", "attack(${1:0.01}).decay(${2:0.1}).sustain(${3:0.5}).release(${4:0.2})"),
  snip("orbit", "separate effect bus", "orbit(${1:2})"),
  snip("fast", "speed up", "fast(${1:2})"),
  snip("slow", "slow down", "slow(${1:2})"),
  snip("ply", "repeat each event", "ply(${1:2})"),
  snip("struct", "impose a rhythm", "struct(\"${1:x ~ x x ~ x ~ x}\")"),
  snip("mask", "silence with a boolean pattern", "mask(\"${1:<1 [0 1]>}\")"),
  snip("degrade", "randomly drop events", "degradeBy(${1:0.3})"),
  snip("sometimes", "randomly apply a function", "sometimesBy(${1:0.5}, x => x.${2:speed(2)})"),
  snip("off", "offset copy", "off(${1:1/8}, x => x.${2:add(note(12))})"),
  snip("jux", "apply function to right channel", "jux(${1:rev})"),
  snip("chop", "chop samples", "chop(${1:8})"),
  snip("roll", "inline piano roll", "_pianoroll()"),
  snip("scope", "inline oscilloscope", "_scope()"),
}
