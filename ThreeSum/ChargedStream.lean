import WidthBridge
import Adopted

/-! A unit-cost streaming front end feeding the exact upstream word RAM.
The raw input consists of three length-prefixed streams of machine words.
The front end measures the word width by ordinary word arithmetic. Both stages use
the same wide words. No materialized conversion is supplied to either stage. -/
namespace TCS500.ThreeSum.ChargedStream

/-- A straight-line trace records words emitted on the output port and ticks
charged. Concatenation denotes running the second trace after the first, using
the same output port. It does not stand for copying a materialized list. -/
structure Trace (W : Nat) where
  words : List (BitVec W)
  ticks : Nat

def seq {W : Nat} (a b : Trace W) : Trace W :=
  ⟨a.words ++ b.words, a.ticks + b.ticks⟩

/-- One loop test. A nonempty iteration also reads a word, multiplies by a
fixed coefficient, adds a fixed offset, writes the word, advances the input
and output cursors, decrements the remaining count, and jumps. -/
def scan {W : Nat} (slope offset : Int) : List (BitVec W) → Trace W
  | [] => ⟨[], 1⟩
  | v :: vs =>
    let tail := scan slope offset vs
    let out := BitVec.ofInt W slope * v + BitVec.ofInt W offset
    ⟨out :: tail.words, 9 + tail.ticks⟩

/-- A test and, on a nonempty iteration, a write of one, output-cursor
increment, counter decrement and jump. -/
def pad (W : Nat) : Nat → Trace W
  | 0 => ⟨[], 1⟩
  | n+1 => let t := pad W n; ⟨1 :: t.words, 5 + t.ticks⟩

private theorem scan_spec (W : Nat) (s c : Int) (xs : List Int) :
    scan s c (xs.map (BitVec.ofInt W)) =
      ⟨xs.map (fun v => BitVec.ofInt W (s * v + c)), 9 * xs.length + 1⟩ := by
  induction xs with
  | nil => rfl
  | cons v vs ih =>
    simp only [List.map_cons, List.length_cons, scan, ih, BitVec.ofInt_add, BitVec.ofInt_mul]
    congr 1 <;> omega

private theorem pad_spec (W n : Nat) :
    pad W n = ⟨List.replicate n 1, 5 * n + 1⟩ := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [pad, ih, List.replicate_succ]
    congr 1 <;> omega

/-- The front end receives raw integers in the two's-complement format of the
hardware. Mapping ofInt states how an ordinary mathematical input is supplied.
The actual scan consumes words. -/
structure Input (W : Nat) where
  a : List (BitVec W)
  b : List (BitVec W)
  c : List (BitVec W)

def raw (W : Nat) (x : Instance) : Input W :=
  ⟨x.left.map (BitVec.ofInt W), x.right.map (BitVec.ofInt W), x.target.map (BitVec.ofInt W)⟩

/-- Materialize the size header at address zero and append the emitted words at
addresses 1,2,... . Zero is the default contents of untouched memory. -/
def memory {W : Nat} (t : Trace W) : Int → BitVec W :=
  let cells := BitVec.ofNat W t.words.length :: t.words
  fun i => if i < 0 then 0 else cells.getD i.toNat 0

/-- Fuel only observes a run of the loop; instructions have no access to it. -/
def probe {W : Nat} : Nat → BitVec W → BitVec W → Option (BitVec W × Nat)
  | 0, _, _ => none
  | fuel+1, v, k => if v = 0 then some (k, 1) else
      (probe fuel (v+v) (k+1)).map fun (ans, cost) => (ans, cost+4)

theorem probe_from (W left i : Nat) (hi : i + left = W) :
    probe (left+1) (BitVec.ofNat W (2^i)) (BitVec.ofNat W i) =
      some (BitVec.ofNat W W, 4*left+1) := by
  induction left generalizing i with
  | zero =>
    have : i = W := by omega
    subst i
    have z : BitVec.ofNat W (2^W) = 0 := by apply BitVec.eq_of_toNat_eq; simp
    simp [probe, z]
  | succ left ih =>
    have lt : i < W := by omega
    have fits := Nat.pow_lt_pow_right (by decide : 1 < 2) lt
    have nz : BitVec.ofNat W (2^i) ≠ 0 := by
      intro eq
      have h := congrArg BitVec.toNat eq
      change (2^i) % (2^W) = (0 : Nat) at h
      rw [Nat.mod_eq_of_lt fits] at h
      have := Nat.pow_pos (n := i) (by decide : 0 < 2)
      omega
    rw [probe, if_neg nz]
    have dbl : BitVec.ofNat W (2^i) + BitVec.ofNat W (2^i) = BitVec.ofNat W (2^(i+1)) := by
      rw [BitVec.ofNat_add_ofNat, Nat.pow_succ, Nat.mul_two]
    have inc : BitVec.ofNat W i + 1 = BitVec.ofNat W (i+1) := BitVec.ofNat_add_ofNat _ _
    rw [dbl, inc, ih (i+1) (by omega)]
    simp only [Option.map_some]
    congr 2 <;> omega

/-- The padding count in finite-word arithmetic. The measured width occupies one word;
division is unsigned and a shift discards overflow. -/
def computeCount {W : Nat} (B limbs : Nat) (measured : BitVec W) : BitVec W :=
  let one := BitVec.ofNat W 1
  let small := measured / BitVec.ofNat W limbs
  let exponent := (small - one) / BitVec.ofNat W (B + 3) + one
  one <<< exponent.toNat

private abbrev countWord (B limbs W : Nat) : BitVec W :=
  computeCount B limbs (BitVec.ofNat W W)

/-- Fixed instructions outside the loops: three header reads, four input/output
cursor initializations, eight instructions for loading constants and for
padding count arithmetic, five coefficient/offset setup instructions (32 is
shared by the first two scans), and three instructions to compute and write
the header and transfer control. -/
def fixedTicks : Nat := 3 + 4 + 8 + 5 + 3

/-- The adjacent stream reads share an input cursor within each list. The
output cursor starts at address one, reserving address zero for the final
header. The cursor value after all writes is one more than the output length. -/
def emitInput {W : Nat} (B limbs : Nat) (measured : BitVec W) (x : Input W) : Trace W :=
  let count := (computeCount B limbs measured).toNat
  let t := seq (scan 32 4 x.a) (seq (scan 32 8 x.b)
    (seq (scan (-32) (-12) x.c) (pad W count)))
  ⟨t.words, t.ticks + fixedTicks⟩

/-- An observer supplies a fuel limit on the width-discovery loop. The program
can only compare and update the two words carrying its bit and its counter.
It neither reads the limit nor receives n. Two instructions initialize them. -/
def runEncoder {W : Nat} (B limbs fuel : Nat) (x : Input W) : Option (Trace W) := do
  let (measured, cost) ← probe fuel (BitVec.ofNat W 1) (BitVec.ofNat W 0)
  let body := emitInput B limbs measured x
  return ⟨body.words, body.ticks + 2 + cost⟩

private theorem as_tags (W count : Nat) (x : Instance) :
    ((x.left.map fun a => BitVec.ofInt W (32 * a + 4)) ++
      ((x.right.map fun a => BitVec.ofInt W (32 * a + 8)) ++
        ((x.target.map fun a => BitVec.ofInt W (-32 * a + -12)) ++
          List.replicate count 1))) =
      (padded count x).map (BitVec.ofInt W) := by
  simp only [padded, TCS500.ThreeSum.encode, List.map_append, List.map_map,
    List.map_replicate, List.append_assoc, Function.comp_def]
  congr 1
  · apply List.map_congr_left; intro a _; congr 1; simp only [leftTag]; omega
  · congr 1
    · apply List.map_congr_left; intro a _; congr 1; simp only [rightTag]; omega
    · congr 1
      · apply List.map_congr_left; intro a _; congr 1; simp only [targetTag]; omega

theorem encode_spec (B limbs W : Nat) (x : Instance) :
    let t := emitInput B limbs (BitVec.ofNat W W) (raw W x)
    let count := (countWord B limbs W).toNat
    t.words = (padded count x).map (BitVec.ofInt W) ∧
      t.ticks = 9 * (x.left.length + x.right.length + x.target.length) + 5 * count + 27 := by
  dsimp only [emitInput, raw, seq]
  rw [scan_spec, scan_spec, scan_spec, pad_spec]
  exact ⟨as_tags _ _ _, by dsimp only [fixedTicks, countWord]; omega⟩

private theorem memory_spec (W : Nat) (xs : List Int) (t : Trace W)
    (h : t.words = xs.map (BitVec.ofInt W)) :
    memory t = EndStatement.loadWords W ((xs.length : Int) :: xs) := by
  funext i
  simp only [memory, h, List.length_map, EndStatement.loadWords]
  split
  · rfl
  · change (((Int.ofNat xs.length :: xs).map (BitVec.ofInt W)).getD i.toNat 0) = _
    simp only [List.getD_eq_getElem?_getD, List.getElem?_map]
    cases (Int.ofNat xs.length :: xs)[i.toNat]? <;> rfl

private theorem width_bounds (n B : Nat) (hn : 2 ≤ n) :
    B + 3 ≤ RAM.width n B ∧ (n + 1) ^ (B + 3) ≤ 2 ^ (RAM.width n B) := by
  have positive := Nat.pow_pos (n := B+3) (by omega : 0 < n+1)
  have ceiling := Nat.lt_log2_self (n := (n + 1) ^ (B + 3) - 1)
  have hc : (n + 1) ^ (B + 3) ≤ 2 ^ RAM.width n B := by unfold RAM.width; omega
  exact ⟨(Nat.pow_le_pow_iff_right (by decide : 1 < 2)).mp
    (Nat.le_trans (Nat.pow_le_pow_left (by omega) _) hc), hc⟩

theorem countWord_correct (n B L : Nat) (hn : 2 ≤ n) (hL : 1 ≤ L) :
    let w := RAM.width n B
    (countWord B L (L*w)).toNat = RAM.paddingSize B w := by
  let w := RAM.width n B
  let W := L*w
  have hq : B+3 ≤ w := (width_bounds n B hn).1
  have ww : w ≤ W := Nat.le_mul_of_pos_left _ (by omega)
  have lw : L ≤ W := Nat.le_mul_of_pos_right _ (by omega)
  have cap := Nat.lt_two_pow_self (n := W)
  have ow : 1 < 2 ^ W := by omega
  have divL := Nat.mul_div_cancel_left w (by omega : 0 < L)
  have one : (BitVec.ofNat W 1).toNat = 1 := Nat.mod_eq_of_lt ow
  have first : BitVec.ofNat W W / BitVec.ofNat W L = BitVec.ofNat W w := by
    apply BitVec.eq_of_toNat_eq
    rw [BitVec.toNat_udiv]
    simp only [BitVec.toNat_ofNat, Nat.mod_eq_of_lt (by omega : W < 2 ^ W),
      Nat.mod_eq_of_lt (by omega : L < 2 ^ W), Nat.mod_eq_of_lt (by omega : w < 2 ^ W)]
    exact divL
  have sub : BitVec.ofNat W w - BitVec.ofNat W 1 = BitVec.ofNat W (w-1) :=
    BitVec.ofNat_sub_ofNat_of_le _ _ ow (by omega)
  have dexp : (w-1) / (B+3) + 1 < 2 ^ W := by
    have := Nat.div_le_self (w-1) (B+3); omega
  have ex : ((BitVec.ofNat W (w-1) / BitVec.ofNat W (B+3)) + BitVec.ofNat W 1).toNat =
      (w-1)/(B+3)+1 := by
    rw [BitVec.toNat_add, BitVec.toNat_udiv, one]
    simp only [BitVec.toNat_ofNat, Nat.mod_eq_of_lt (by omega : w-1 < 2 ^ W),
      Nat.mod_eq_of_lt (by omega : B+3 < 2 ^ W), Nat.mod_eq_of_lt dexp]
  change (countWord B L W).toNat = RAM.paddingSize B w
  dsimp only [countWord, computeCount]
  rw [first, sub, BitVec.toNat_shiftLeft, ex, one, Nat.shiftLeft_eq, Nat.one_mul]
  exact Nat.mod_eq_of_lt (Nat.lt_of_lt_of_le (RAM.paddingSize_fits n B hn)
    (Nat.pow_le_pow_right (by decide) ww))

private theorem total_bound {p q n C K front back : Nat} (hn : 0 < n) (hp : p ≤ q)
    (hf : front ≤ C*n) (ht : back^p ≤ K*n^q) :
    (front + back)^p ≤ (2^p * (K + C^p)) * n^q := by
  by_cases h : front ≤ back
  · have x := Nat.pow_le_pow_left (by omega : front+back ≤ 2*back) p
    rw [Nat.mul_pow] at x
    have y := Nat.mul_le_mul_left (2^p) ht
    have z := Nat.mul_le_mul_right (n^q) (Nat.mul_le_mul_left (2^p) (Nat.le_add_right K (C^p)))
    rw [← Nat.mul_assoc] at y
    exact Nat.le_trans x (Nat.le_trans y z)
  · have x := Nat.pow_le_pow_left (by omega : front+back ≤ 2*(C*n)) p
    rw [Nat.mul_pow, Nat.mul_pow, ← Nat.mul_assoc] at x
    have y := Nat.mul_le_mul_left (2^p*C^p) (Nat.pow_le_pow_right hn hp)
    have z := Nat.mul_le_mul_right (n^q) (Nat.mul_le_mul_left (2^p) (Nat.le_add_left (C^p) K))
    exact Nat.le_trans x (Nat.le_trans y z)

/-- Complete deterministic time for the specified composed machine. The width
is one fixed multiple (depending only on B) of the TCS500 width. The encoder
measures W with ordinary word operations and scans the three raw arrays.
The interface requires the output header and all array addresses to fit. -/
def Statement : Prop :=
  ∀ B : Nat, 1 ≤ B → ∃ (L K : Nat) (P : List EndStatement.Instr), 0 < L ∧
    ∀ (n : Nat) (x : Instance), 2 ≤ n → x.lengthBound n → x.magnitudeBound (n ^ B) →
      let W := L * RAM.width n B
      ∃ (fuel : Nat) (front : Trace W), runEncoder B L fuel (raw W x) = some front ∧
      n^B < 2 ^ (W-1) ∧ front.words.length + 1 < 2 ^ (W-1) ∧
      ∃ (ticks : Nat) (verdict : Bool) (finalMemory : Int → BitVec W),
        EndStatement.exec P ticks 0 (memory front) = some (verdict, finalMemory) ∧
        (verdict = true ↔ x.yes) ∧ (front.ticks + ticks)^1250 ≤ K * n^2499

set_option exponentiation.threshold 2600 in
theorem ofPublished (proof : Adopted.PublishedBound) : Statement := by
  intro B _
  obtain ⟨P, b, K, T, solve⟩ := run_upstream proof B
  let L := 3*b + 5
  refine ⟨L, 2^1250 * (K * 2^2499 + (52 + 4*L*(B+3))^1250), P, by dsimp [L]; omega, ?_⟩
  intro n x hn hlen hmag
  let w := RAM.width n B
  let W := L*w
  let M := RAM.paddingSize B w
  have q_le_w : B+3 ≤ w := (width_bounds n B hn).1
  have hM : n < M ∧ M ≤ 2*n := RAM.paddingSize_bounds n B hn
  have hl : x.lengthBound M := by
    obtain ⟨a, d, e⟩ := hlen
    exact ⟨by omega, by omega, by omega⟩
  have hm : x.magnitudeBound (M^B) := by
    obtain ⟨a,d,e⟩ := hmag
    have grow := Nat.pow_le_pow_left (Nat.le_of_lt hM.1) B
    exact ⟨fun v hv => Nat.le_trans (a v hv) grow, fun v hv => Nat.le_trans (d v hv) grow,
      fun v hv => Nat.le_trans (e v hv) grow⟩
  obtain ⟨bound, correct⟩ := solve M x (by omega) hl hm
  have ht : T (padded M x).length ^ 1250 ≤ (K * 2^2499) * n ^ 2499 := by
    have hbase : T (padded M x).length ^ 1250 ≤ K * M ^ 2499 := by
      simpa only [show (1.9992 : Rat).den = 1250 by decide +kernel,
        show (1.9992 : Rat).num.toNat = 2499 by decide +kernel] using bound
    have grow := Nat.mul_le_mul_left K (Nat.pow_le_pow_left hM.2 2499)
    rw [Nat.mul_pow, ← Nat.mul_assoc] at grow
    exact Nat.le_trans hbase grow
  obtain ⟨hlo, hhi⟩ := padded_length M x hl
  have need := wide_enough M (padded M x).length w b (by omega) hlo hhi
    (RAM.paddingSize_fits n B hn)
  have mult : (3*b+1)*w ≤ W :=
    Nat.mul_le_mul_right w (show 3*b+1 ≤ L by dsimp [L]; omega)
  obtain ⟨v, m, exec, verdict⟩ := correct W (Nat.le_trans need mult)
  let body := emitInput B L (BitVec.ofNat W W) (raw W x)
  let front : Trace W := ⟨body.words, body.ticks + 2 + (4*W+1)⟩
  have measured := probe_from W W 0 (by omega)
  change probe (W+1) (BitVec.ofNat W 1) (BitVec.ofNat W 0) = _ at measured
  have ran : runEncoder B L (W+1) (raw W x) = some front := by
    simp only [runEncoder, measured]
    rfl
  obtain ⟨words, cost⟩ := encode_spec B L W x
  have sizeWord : (countWord B L W).toNat = M :=
    countWord_correct n B L hn (by dsimp [L]; omega)
  rw [sizeWord] at words cost
  have mem := memory_spec W (padded M x) front words
  have length : front.words.length = (padded M x).length := by
    simpa only [List.length_map] using congrArg List.length words
  have four : w+4 ≤ W := by
    have enough := Nat.mul_le_mul_right w (by dsimp [L]; omega : 5 ≤ L)
    omega
  have pow : 8 * 2^w ≤ 2^(W-1) := by
    have hh := Nat.pow_le_pow_right (by decide : 0 < 2) (by omega : w+3 ≤ W-1)
    rw [Nat.pow_add] at hh
    omega
  have Mfits : M < 2^w := RAM.paddingSize_fits n B hn
  have addrs : front.words.length+1 < 2^(W-1) := by omega
  have inputFits : n^B < 2^(W-1) := by
    have u : n^B ≤ (n+1)^B := Nat.pow_le_pow_left (Nat.le_succ n) B
    have v := Nat.pow_le_pow_right (by omega : 0 < n+1) (by omega : B ≤ B+3)
    have lim : (n+1) ^ (B+3) ≤ 2^w := (width_bounds n B hn).2
    have pos := Nat.pow_pos (n := w) (by decide : 0 < 2)
    omega
  have wsize : w ≤ n*(B+3) := by
    have n1 := Nat.lt_two_pow_self (n := n)
    have hh : (n+1)^(B+3) ≤ (2^n)^(B+3) := Nat.pow_le_pow_left n1 (B+3)
    rw [← Nat.pow_mul] at hh
    have nm1 : (n+1) ^ (B+3) - 1 ≠ 0 := by
      have hq : (2 : Nat) ^ (B+3) ≤ (n+1) ^ (B+3) := Nat.pow_le_pow_left (by omega) _
      have h2 := Nat.one_lt_two_pow (n := B+3) (by omega)
      omega
    have hlog := (Nat.log2_lt nm1).mpr (show (n+1)^(B+3)-1 < 2^(n*(B+3)) by omega)
    dsimp [w, RAM.width]; omega
  have budgetW : W ≤ (L*(B+3))*n := by
    have h := Nat.mul_le_mul_left L wsize
    simpa only [W, Nat.mul_comm n (B+3), Nat.mul_assoc] using h
  have cf : front.ticks ≤ (52+4*L*(B+3))*n := by
    obtain ⟨a,d,e⟩ := hlen
    change body.ticks = _ at cost
    change body.ticks + 2 + (4*W+1) ≤ _
    rw [Nat.add_mul, Nat.mul_assoc 4 L, Nat.mul_assoc 4 _ n]
    omega
  refine ⟨W+1, front, ran, inputFits, addrs, T (padded M x).length, v, m, ?_, verdict, ?_⟩
  · change EndStatement.exec P _ 0 (memory front) = _
    rw [mem]
    exact exec
  · exact total_bound (by omega) (by decide) cf ht

end TCS500.ThreeSum.ChargedStream
