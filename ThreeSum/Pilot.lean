import EndStatement
import Std

/-! An input reduction from TCS500's three-list integer problem to the exact
single-list predicate used for the Big O Speedrun 3SUM challenge. -/
namespace TCS500.ThreeSum

structure Instance where
  left : List Int
  right : List Int
  target : List Int

def Instance.yes (x : Instance) : Prop :=
  ∃ a ∈ x.left, ∃ b ∈ x.right, ∃ c ∈ x.target, a + b = c

def leftTag (a : Int) := 8 * a + 1
def rightTag (b : Int) := 8 * b + 2
def targetTag (c : Int) := -8 * c - 3

def encode (x : Instance) : List Int :=
  x.left.map leftTag ++ x.right.map rightTag ++ x.target.map targetTag

private theorem mem_encode {x : Instance} {v : Int} :
    v ∈ encode x ↔ (∃ a ∈ x.left, leftTag a = v) ∨
      (∃ b ∈ x.right, rightTag b = v) ∨ (∃ c ∈ x.target, targetTag c = v) := by
  simp [encode, List.mem_map]

/-- Distinct positions and integer zero sum, using the upstream predicate itself. -/
abbrev upstreamYes (v : List Int) : Prop := EndStatement.ThreeSum.yes v.get

private theorem yes_of_values {x : Instance} {u v w : Int}
    (hu : u ∈ encode x) (hv : v ∈ encode x) (hw : w ∈ encode x)
    (h : u + v + w = 0) : x.yes := by
  rcases mem_encode.mp hu with ⟨a, ha, rfl⟩ | ⟨b, hb, rfl⟩ | ⟨c, hc, rfl⟩ <;>
    rcases mem_encode.mp hv with ⟨a', ha', rfl⟩ | ⟨b', hb', rfl⟩ | ⟨c', hc', rfl⟩ <;>
    rcases mem_encode.mp hw with ⟨a'', ha'', rfl⟩ | ⟨b'', hb'', rfl⟩ | ⟨c'', hc'', rfl⟩ <;>
    simp only [leftTag, rightTag, targetTag] at h <;>
    first | omega | solve
      | exact ⟨_, by assumption, _, by assumption, _, by assumption, by omega⟩

theorem encode_correct (x : Instance) : upstreamYes (encode x) ↔ x.yes := by
  constructor
  · rintro ⟨i, j, k, _, _, _, h⟩
    exact yes_of_values ((encode x).get_mem i) ((encode x).get_mem j) ((encode x).get_mem k) h
  · rintro ⟨a, ha, b, hb, c, hc, hsum⟩
    obtain ⟨i, hi⟩ := List.mem_iff_get.mp (mem_encode.mpr (Or.inl ⟨a, ha, rfl⟩))
    obtain ⟨j, hj⟩ := List.mem_iff_get.mp (mem_encode.mpr (Or.inr (Or.inl ⟨b, hb, rfl⟩)))
    obtain ⟨k, hk⟩ := List.mem_iff_get.mp (mem_encode.mpr (Or.inr (Or.inr ⟨c, hc, rfl⟩)))
    refine ⟨i, j, k, ?_, ?_, ?_, ?_⟩
    · rintro rfl
      simp only [leftTag, rightTag] at hi hj
      omega
    · rintro rfl
      simp only [rightTag, targetTag] at hj hk
      omega
    · rintro rfl
      simp only [leftTag, targetTag] at hi hk
      omega
    · rw [hi, hj, hk]
      simp only [leftTag, rightTag, targetTag]
      omega

/-! Padding guarantees that the upstream length controls the TCS500 universe
even when the input lists are all much shorter than the size parameter.
Real elements are multiples of four. A triple using one, two or three
padding elements therefore cannot sum to zero. -/

def padded (n : Nat) (x : Instance) : List Int :=
  (encode x).map (fun v => 4 * v) ++ List.replicate n 1

private theorem mem_padded {n : Nat} {x : Instance} {v : Int} (h : v ∈ padded n x) :
    (∃ z ∈ encode x, 4 * z = v) ∨ v = 1 := by
  simp only [padded, List.mem_append, List.mem_map, List.mem_replicate] at h
  exact h.imp_right And.right

theorem padded_correct (n : Nat) (x : Instance) : upstreamYes (padded n x) ↔ x.yes := by
  constructor
  · rintro ⟨i, j, k, _, _, _, h⟩
    obtain (⟨a, ha, ea⟩ | ea) := mem_padded ((padded n x).get_mem i) <;>
      obtain (⟨b, hb, eb⟩ | eb) := mem_padded ((padded n x).get_mem j) <;>
      obtain (⟨c, hc, ec⟩ | ec) := mem_padded ((padded n x).get_mem k) <;>
      first | omega | exact yes_of_values ha hb hc (by omega)
  · intro hx
    obtain ⟨i, j, k, hij, hjk, hik, hs⟩ := (encode_correct x).mpr hx
    have grow : (encode x).length ≤ (padded n x).length := by simp [padded]
    have get_scaled (q : Fin (encode x).length) :
        (padded n x).get (q.castLE grow) = 4 * (encode x).get q := by
      simp only [padded, List.get_eq_getElem, Fin.castLE]
      rw [List.getElem_append_left (by simp), List.getElem_map]
    refine ⟨i.castLE grow, j.castLE grow, k.castLE grow, ?_, ?_, ?_, ?_⟩
    · exact fun e => hij (Fin.ext (congrArg (fun q : Fin (padded n x).length => q.val) e))
    · exact fun e => hjk (Fin.ext (congrArg (fun q : Fin (padded n x).length => q.val) e))
    · exact fun e => hik (Fin.ext (congrArg (fun q : Fin (padded n x).length => q.val) e))
    · rw [get_scaled, get_scaled, get_scaled]
      omega

def Instance.lengthBound (x : Instance) (n : Nat) : Prop :=
  x.left.length ≤ n ∧ x.right.length ≤ n ∧ x.target.length ≤ n

def Instance.magnitudeBound (x : Instance) (r : Nat) : Prop :=
  (∀ a ∈ x.left, a.natAbs ≤ r) ∧ (∀ b ∈ x.right, b.natAbs ≤ r) ∧
    (∀ c ∈ x.target, c.natAbs ≤ r)

theorem padded_length (n : Nat) (x : Instance) (hx : x.lengthBound n) :
    n ≤ (padded n x).length ∧ (padded n x).length ≤ 4 * n := by
  obtain ⟨hl, hr, ht⟩ := hx
  simp only [padded, encode, List.length_append, List.length_map, List.length_replicate]
  omega

private theorem encoded_magnitude {x : Instance} {r : Nat} (hx : x.magnitudeBound r)
    {z : Int} (hz : z ∈ encode x) : z.natAbs ≤ 8 * r + 3 := by
  obtain ⟨hl, hr, ht⟩ := hx
  rcases mem_encode.mp hz with ⟨a, ha, rfl⟩ | ⟨b, hb, rfl⟩ | ⟨c, hc, rfl⟩
  · have h := Int.natAbs_add_le (8 * a) 1
    simp only [Int.natAbs_mul] at h
    change (leftTag a).natAbs ≤ 8 * a.natAbs + 1 at h
    have := hl a ha
    omega
  · have h := Int.natAbs_add_le (8 * b) 2
    simp only [Int.natAbs_mul] at h
    change (rightTag b).natAbs ≤ 8 * b.natAbs + 2 at h
    have := hr b hb
    omega
  · have h := Int.natAbs_sub_le (-8 * c) 3
    simp only [Int.natAbs_mul] at h
    change (targetTag c).natAbs ≤ 8 * c.natAbs + 3 at h
    have := ht c hc
    omega

/-- Each element of the padded input satisfies the exact universe condition in
upstream SolvedInTime, with universe exponent B+6 independent of n. -/
theorem padded_magnitude (n B : Nat) (x : Instance) (hn : 2 ≤ n)
    (hlen : x.lengthBound n) (hmag : x.magnitudeBound (n ^ B))
    {z : Int} (hz : z ∈ padded n x) : z.natAbs ≤ (padded n x).length ^ (B + 6) := by
  have n_le := (padded_length n x hlen).1
  have hpow := Nat.pow_le_pow_left n_le B
  have h64 := Nat.pow_le_pow_left (Nat.le_trans hn n_le) 6
  change 64 ≤ (padded n x).length ^ 6 at h64
  have hbig := Nat.mul_le_mul hpow h64
  have hpos := Nat.one_le_pow B n (by omega)
  rw [Nat.pow_add]
  apply Nat.le_trans _ hbig
  rcases mem_padded hz with ⟨u, hu, rfl⟩ | rfl
  · have := encoded_magnitude hmag hu
    rw [Int.natAbs_mul]
    change 4 * u.natAbs ≤ n ^ B * 64
    omega
  · change 1 ≤ n ^ B * 64
    omega

/-- A virtual word occupying a fixed number of native words meets upstream's
width requirement. The factor depends on its constant b, never on n or B.
The hypothesis n < 2^w says the native word can address the input size. -/
theorem wide_enough (n N w b : Nat) (hn : 2 ≤ n) (hN : n ≤ N) (hsize : N ≤ 4 * n)
    (hw : n < 2 ^ w) : b * (N.log2 + 1) ≤ (3 * b + 1) * w := by
  have hlogn := (Nat.log2_lt (n := n) (by omega)).mpr hw
  have four_n : 4 * n = 2 * (2 * n) := by omega
  have double_log : (4 * n).log2 = n.log2 + 2 := by
    rw [four_n, Nat.log2_two_mul (by omega), Nat.log2_two_mul (by omega)]
  have log_le : N.log2 ≤ (4 * n).log2 :=
    (Nat.le_log2 (by omega)).mpr (Nat.le_trans (Nat.log2_self_le (by omega : N ≠ 0)) hsize)
  have hbits : N.log2 + 1 ≤ 3 * w := by omega
  calc
    b * (N.log2 + 1) ≤ b * (3 * w) := Nat.mul_le_mul_left _ hbits
    _ = (3 * b) * w := by rw [← Nat.mul_assoc, Nat.mul_comm b]
    _ ≤ (3 * b + 1) * w := Nat.mul_le_mul_right _ (by omega)

/-- Apply any actual upstream solver at exponent r to the converted inputs.
This is execution on the original machine, initialized with the encoded data. -/
theorem run_upstream {r : Rat} (solver : EndStatement.ThreeSum.SolvedInTime r) (B : Nat) :
    ∃ (P : List EndStatement.Instr) (b K : Nat) (T : Nat → Nat),
      ∀ (n : Nat) (x : Instance), 2 ≤ n → x.lengthBound n → x.magnitudeBound (n ^ B) →
        let xs := padded n x
        let N := xs.length
        T N ^ r.den ≤ K * n ^ r.num.toNat ∧
          ∀ W ≥ b * (Nat.log2 N + 1), ∃ verdict memory,
            EndStatement.exec P (T N) 0 (EndStatement.loadWords W ((N : Int) :: xs)) =
              some (verdict, memory) ∧ (verdict = true ↔ x.yes) := by
  obtain ⟨P, b, T, ⟨K, htime⟩, solve⟩ := solver (B + 6)
  refine ⟨P, b, K * 4 ^ r.num.toNat, T, ?_⟩
  intro n x hn hlen hmag
  dsimp only
  obtain ⟨hlo, hhi⟩ := padded_length n x hlen
  constructor
  · have ht := htime (padded n x).length (Nat.le_trans hn hlo)
    have hp := Nat.mul_le_mul_left K (Nat.pow_le_pow_left hhi r.num.toNat)
    rw [Nat.mul_pow, ← Nat.mul_assoc] at hp
    exact Nat.le_trans ht hp
  · intro W hW
    let xs := padded n x
    have seq : List.ofFn xs.get = xs := by
      have get_eq : xs.get = fun i => xs[i.val] := funext fun _ => List.get_eq_getElem
      rw [get_eq, List.ofFn_getElem]
    have poly : ∀ z ∈ EndStatement.ThreeSum.input xs.get, z.natAbs ≤ xs.length ^ (B + 6) := by
      change ∀ z ∈ List.ofFn xs.get, _
      rw [seq]
      exact fun _ => padded_magnitude n B x hn hlen hmag
    obtain ⟨v, m, hrun, hv, _⟩ := solve xs.length xs.get poly W hW
    change EndStatement.exec P (T xs.length) 0
      (EndStatement.loadWords W ((xs.length : Int) :: List.ofFn xs.get)) = some (v, m) at hrun
    rw [seq] at hrun
    exact ⟨v, m, hrun, hv.trans (padded_correct n x)⟩

end TCS500.ThreeSum
