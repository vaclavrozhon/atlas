import Card

/-! The TCS500 input supplies three lengths. Its size bound n need not occur
in those lengths. The native word width determines a valid padding size. -/
namespace TCS500.ThreeSum.RAM

/-- Next power of two above the implicit size n, computed from native width
and the fixed universe exponent. For valid widths the exponent is ceil(w/q),
where q = B + 3. -/
def paddingSize (B w : Nat) : Nat := 2 ^ ((w - 1) / (B + 3) + 1)

theorem paddingSize_eq (n B : Nat) (hn : 2 ≤ n) :
    paddingSize B (width n B) = 2 ^ (n.log2 + 1) := by
  let q := B + 3
  have qpos : q ≠ 0 := by dsimp [q]; omega
  have lower : 2 ^ (n.log2 * q) < (n + 1) ^ q := by
    rw [Nat.pow_mul]
    exact Nat.pow_lt_pow_left (by have := Nat.log2_self_le (n := n) (by omega); omega) qpos
  have upper : (n + 1) ^ q ≤ 2 ^ ((n.log2 + 1) * q) := by
    rw [Nat.pow_mul]
    exact Nat.pow_le_pow_left (Nat.lt_log2_self (n := n)) q
  have pos := Nat.pow_pos (n := n.log2 * q) (by decide : 0 < 2)
  have nonzero : (n + 1) ^ q - 1 ≠ 0 := by omega
  have bits : ((n + 1) ^ q - 1).log2 / q = n.log2 := by
    apply Nat.div_eq_of_lt_le
    · exact (Nat.le_log2 nonzero).mpr (by omega)
    · exact (Nat.log2_lt nonzero).mpr (by omega)
  unfold paddingSize width
  simpa only [Nat.add_sub_cancel] using congrArg (fun k => 2 ^ (k + 1)) bits

theorem paddingSize_bounds (n B : Nat) (hn : 2 ≤ n) :
    n < paddingSize B (width n B) ∧ paddingSize B (width n B) ≤ 2 * n := by
  rw [paddingSize_eq n B hn]
  constructor
  · exact Nat.lt_log2_self (n := n)
  · rw [Nat.pow_succ, Nat.mul_comm]
    exact Nat.mul_le_mul_left 2 (Nat.log2_self_le (by omega))

/-- The representative size fits in a single native word. -/
theorem paddingSize_fits (n B : Nat) (hn : 2 ≤ n) :
    paddingSize B (width n B) < 2 ^ (width n B) := by
  have hM := (paddingSize_bounds n B hn).2
  have twice := Nat.mul_le_mul_right (n + 1) (by omega : 2 ≤ n + 1)
  have sq : (n + 1) ^ 2 ≤ (n + 1) ^ (B + 3) :=
    Nat.pow_le_pow_right (by omega) (by omega)
  rw [Nat.pow_two] at sq
  have big : 2 * n < (n + 1) ^ (B + 3) := by omega
  have ceil := Nat.lt_log2_self (n := (n + 1) ^ (B + 3) - 1)
  unfold width
  change paddingSize B (Nat.log2 ((n + 1) ^ (B + 3) - 1) + 1) ≤ 2 * n at hM
  omega

/-- The solver's virtual width is a fixed multiple of the native word width.
The encoded data depend only on the supplied lists, B, and the native width.
Execution starts after the conversion, on the upstream machine. -/
theorem run_from_native_width {r : Rat} (solver : EndStatement.ThreeSum.SolvedInTime r) (B : Nat) :
    ∃ (P : List EndStatement.Instr) (limbs K : Nat) (T : Nat → Nat),
      ∀ (n : Nat) (x : Instance), 2 ≤ n → x.lengthBound n → x.magnitudeBound (n ^ B) →
        let w := width n B
        let xs := padded (paddingSize B w) x
        let N := xs.length
        T N ^ r.den ≤ K * n ^ r.num.toNat ∧
          ∃ verdict memory,
            EndStatement.exec P (T N) 0 (EndStatement.loadWords (limbs * w) ((N : Int) :: xs)) =
              some (verdict, memory) ∧ (verdict = true ↔ x.yes) := by
  obtain ⟨P, b, K, T, solve⟩ := run_upstream solver B
  refine ⟨P, 3 * b + 1, K * 2 ^ r.num.toNat, T, ?_⟩
  intro n x hn hlen hmag
  let M := paddingSize B (width n B)
  have hM : n < M ∧ M ≤ 2 * n := paddingSize_bounds n B hn
  have hlen' : x.lengthBound M := by
    obtain ⟨hl, hr, ht⟩ := hlen
    exact ⟨by omega, by omega, by omega⟩
  have hmag' : x.magnitudeBound (M ^ B) := by
    obtain ⟨hl, hr, ht⟩ := hmag
    have larger := Nat.pow_le_pow_left (Nat.le_of_lt hM.1) B
    exact ⟨fun a ha => Nat.le_trans (hl a ha) larger, fun b hb => Nat.le_trans (hr b hb) larger,
      fun c hc => Nat.le_trans (ht c hc) larger⟩
  obtain ⟨time, run⟩ := solve M x (by omega) hlen' hmag'
  obtain ⟨hlo, hhi⟩ := padded_length M x hlen'
  have enough := wide_enough M (padded M x).length (width n B) b (by omega) hlo hhi
    (paddingSize_fits n B hn)
  constructor
  · have hp := Nat.mul_le_mul_left K (Nat.pow_le_pow_left hM.2 r.num.toNat)
    rw [Nat.mul_pow, ← Nat.mul_assoc] at hp
    exact Nat.le_trans time hp
  · exact run _ enough

end TCS500.ThreeSum.RAM
