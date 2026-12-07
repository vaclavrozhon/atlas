import GroupA.Computation
import GroupC.Cube

namespace Atlas500.GroupC
open AtlasA
noncomputable section

def unary (n : ℕ) : Bits := List.replicate n true ++ [false]
def intBits (z : ℤ) : Bits := decide (z < 0) :: codeNat z.natAbs
def ratBits (z : ℚ) : Bits := intBits z.num ++ codeNat z.den
def listCode {A : Type} (enc : A → Bits) (xs : List A) := codeNat xs.length ++ xs.flatMap enc
def table {n m : ℕ} {A : Type} (enc : A → Bits) (t : Fin n → Fin m → A) : Bits :=
  (List.ofFn fun i => (List.ofFn fun j => enc (t i j)).flatten).flatten
def graphBits {n} (G : Graph n) : Bits := by
  classical exact unary n ++ table (fun b => [b]) (fun i j => decide (G.Adj i j))
def setBits {n : ℕ} (S : Finset (Fin n)) : Bits := List.ofFn fun i => decide (i ∈ S)
def oracle {t} (r : Cube t) (i : ℕ) := if h : i < t then r ⟨i,h⟩ else false
def execD (M : TM) (x : Bits) (t : ℕ) := M.exec x (fun _ => false) t (initial M)
def execR (M : TM) (x : Bits) {t : ℕ} (r : Cube t) := M.exec x (oracle r) t (initial M)
def outcome (M : TM) (x : Bits) (t : ℕ) (cond : Result → Prop) :=
  ∃ a, execD M x t = some a ∧ cond a
def everyRun (M : TM) (x : Bits) (t : ℕ) (cond : Result → Prop) :=
  ∀ r : Cube t, ∃ a, execR M x r = some a ∧ cond a
def chance (M : TM) (x : Bits) (t : ℕ) (cond : Result → Prop) : ℝ := by
  classical exact avg (fun r : Cube t => if ∃ a, execR M x r = some a ∧ cond a then 1 else 0)
def correct (P : Prop) (r : Result) := (r.yes = true ↔ P)
def detPoly (test : Bits → Result → Prop) : Prop :=
  ∃ (M : TM) (c d : ℕ), Deterministic M ∧ ∀ x, outcome M x (poly c d x.length) (test x)
def randomized (sp : Option (ℕ → ℕ)) (L : Lang) : Prop :=
  ∃ (M : TM) (a b : ℕ), ∀ x,
    let t := poly a b x.length
    everyRun M x t (fun r => within sp x.length r.work) ∧ 2/3 ≤ chance M x t (correct (L x))
def BPP (L : Lang) := randomized none L
def TCS0003 : Prop := ∀ L, BPP L → P L
def TCS0026 : Prop := ∀ L, (∃ c : ℕ, randomized (some fun n => (c+1)*logSize n) L) → LogClass true L
def TCS1005 : Prop := ∀ L, BPP L → ∀ k : ℕ, 0 < k → ∃ c : ℕ,
  Class true (some fun n => (c+1)*⌈(2:ℝ)^((n:ℝ)^(1/(k:ℝ)))⌉₊) none L

def AM (L : Lang) : Prop := by
  classical
  exact ∃ (V : Lang) (a b c d : ℕ), P V ∧ ∀ x,
    let prob := avg (fun r : Cube (poly a b x.length) =>
      if ∃ y : Cube (poly c d x.length), V (tuple [x,List.ofFn r,List.ofFn y]) then 1 else 0)
    (L x → 2/3 ≤ prob) ∧ (¬ L x → prob ≤ 1/3)
def TCS6699 : Prop := ∀ L, AM L → NP L

def countWitnesses (V : Lang) (w : ℕ) (x : Bits) : ℕ := by
  classical exact (Finset.univ.filter (fun a : Cube w => V (pair x (List.ofFn a)))).card
def sharpP (f : Bits → ℕ) := ∃ (V : Lang) (a b : ℕ), P V ∧
  ∀ x, f x = countWitnesses V (poly a b x.length) x
def TCS6820 : Prop := ∀ f, sharpP f → FP (fun x => bin (f x))
def TCS6821 : Prop := (∀ L, NP L → P L) → TCS6820

def TCS7222 : Prop := P (fun x => ∃ (n m : ℕ) (G : Graph n) (H : Graph m),
  x = graphBits G ++ graphBits H ∧ Nonempty (G ≃g H))

def TCS6592 : Prop := ∃ (M : TM) (f : ℕ → ℕ) (c : ℕ) (g : Bits → Bits),
  Deterministic M ∧ Computed g ∧ (∀ k, 0 < f k ∧ g (bin k) = bin (f k)) ∧
  (∃ a b : ℕ, ∀ x : Bits, (¬∃ (n : ℕ) (G : Graph n) (k : ℕ), x = graphBits G ++ bin k) →
    outcome M x (poly a b x.length) (fun r => r.yes = false)) ∧
  ∀ n (G : Graph n) (k : ℕ), let x := graphBits G ++ bin k
  outcome M x (f k * (x.length+2)^c) (correct (∃ S : Finset (Fin n), S.card = k ∧
    ∀ u ∈ S, ∀ v ∈ S, u ≠ v → G.Adj u v))

def TCS7035 : Prop := ∃ (M : TM) (A c d : ℕ), Deterministic M ∧
  ∀ n (R : Fin n → Fin n → Bool) (k : ℕ), k ≤ n →
  let x := unary n ++ table (fun b => [b]) R ++ codeNat k
  outcome M x ((A+1)*2^((c+1)*k)*(n+1)^d) (correct (∃ S : Finset (Fin n), S.card ≤ k ∧
    ∀ l, 1 ≤ l → ¬ cyclic (fun u v => R u v = true ∧ u ∉ S ∧ v ∉ S) l))

def TCS6728 : Prop := ∃ (M : TM) (K c d : ℕ), Deterministic M ∧ ∀ n (G : Graph n),
  outcome M (graphBits G) ((K+1)*2^n*(n+1)^c) (fun r =>
    r.output = bin (sInf {q : ℕ | G.Colorable q}) ∧ r.work ≤ (K+1)*(n+1)^d)

inductive Formula where
  | var (i : ℕ)
  | neg (a : Formula)
  | conj (a b : Formula)
  | disj (a b : Formula)

def Formula.enc : Formula → Bits
  | .var i => [false,false] ++ codeNat i
  | .neg a => [false,true] ++ a.enc
  | .conj a b => [true,false] ++ a.enc ++ b.enc
  | .disj a b => [true,true] ++ a.enc ++ b.enc

def Formula.eval (v : ℕ → Bool) : Formula → Bool
  | .var i => v i
  | .neg a => !(a.eval v)
  | .conj a b => a.eval v && b.eval v
  | .disj a b => a.eval v || b.eval v
def Formula.vars : Formula → Finset ℕ
  | .var i => {i}
  | .neg a => a.vars
  | .conj a b | .disj a b => a.vars ∪ b.vars

def proofSystem (f : Bits → Bits) := FP f ∧ ∀ w,
  (∃ x, f x = w) ↔ ∃ p : Formula, p.enc = w ∧ ∀ v, p.eval v = true
def TCS7162 : Prop := ∃ f, proofSystem f ∧ ∀ g, proofSystem g →
  ∃ h, FP h ∧ ∀ x, f (h x) = g x
def TCS6974 : Prop := ∃ (M : TM) (ε : ℚ) (K d : ℕ), 0 < ε ∧ ε < 1 ∧ Deterministic M ∧
  ∀ p : Formula, outcome M p.enc ((K+1)*⌈(2:ℝ)^((1-(ε:ℝ))*p.vars.card)⌉₊*(p.enc.length+1)^d)
    (correct (∃ v, p.eval v = true))

abbrev Mat2 := Fin 2 → Fin 2 → ℤ
def mul2 (A B : Mat2) (i j : Fin 2) := ∑ k, A i k * B k j
def TCS7193 : Prop := Recursive (fun x => ∃ A : List Mat2, x = listCode (table intBits) A ∧
  ∃ h ∈ A, ∃ t : List Mat2, (∀ B ∈ t, B ∈ A) ∧ t.foldl mul2 h = (fun _ _ => 0))

abbrev DyadicPt := (ℤ × ℕ) × (ℤ × ℕ)
def point (v : DyadicPt) : ℝ × ℝ := (v.1.1 / (2:ℝ)^v.1.2,v.2.1 / (2:ℝ)^v.2.2)
def ptBits (v : DyadicPt) := intBits v.1.1 ++ codeNat v.1.2 ++ intBits v.2.1 ++ codeNat v.2.2
def orbit (c : ℝ × ℝ) : ℕ → ℝ × ℝ
  | 0 => (0,0)
  | n+1 => let z := orbit c n; (z.1^2-z.2^2+c.1,2*z.1*z.2+c.2)
def mandel (c : ℝ × ℝ) := ∀ n, (orbit c n).1^2 + (orbit c n).2^2 ≤ 4
def near (a b : ℝ × ℝ) (k : ℕ) := (a.1-b.1)^2+(a.2-b.2)^2 ≤ (1/(2:ℝ)^k)^2
def TCS6105 : Prop := ∃ f, Computed f ∧ ∀ k, ∃ L : List DyadicPt, L ≠ [] ∧
  f (bin k) = listCode ptBits L ∧ (∀ v ∈ L, ∃ c, mandel c ∧ near (point v) c k) ∧
  ∀ c, mandel c → ∃ v ∈ L, near c (point v) k

end
end Atlas500.GroupC
