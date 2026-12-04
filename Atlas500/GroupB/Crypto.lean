import GroupB.Statistical
import GroupB.Numerical

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical
def polynomialN (f : ℕ → ℕ) := ∃ C k : ℕ, ∀ n, f n ≤ polyBound C k n
def meanFin {α : Type} [Fintype α] (g : α → ℝ) := (∑ x, g x)/Fintype.card α
abbrev Experiment := ℕ → (Word → ℝ) → ℝ
def indist (nu : Bool) (X Y : Experiment) := ∀ D : Sampler Word Bool, fastSampler id (fun b => [b]) D →
  ∀ ad, adviceOK ad → (nu=false → ∀ n, ad n=[]) → negligible (fun n =>
    let f := fun w => mean D id (tuple [unary n,ad n,w]) (fun b => indicator (b=true))
    |X n f - Y n f|)

def leastPrime (n : ℕ) := sInf {p : ℕ | n≤p ∧ Nat.Prime p}
def noise (v : ℝ) (j : ℤ) := Real.exp (-Real.pi*j^2/v)
def modNoise (q : ℕ) (v : ℝ) (i : ℤ) := (∑' j : ℤ, if j%q=i%q then noise v j else 0)/(∑' j : ℤ, noise v j)
def lweExp (c : ℕ) (wide : Bool) (m : ℕ → ℕ) (structured : Bool) : Experiment := fun n f =>
  let q := leastPrime (n^c); let v : ℝ := if wide then n^2 else 4*n
  let enc := fun (A : Fin (m n) → Fin n → Fin q) (y : Fin (m n) → Fin q) =>
    tuple [encNat n,encNat (m n),encNat q,matWord (fun j : Fin q => encNat j.val) A,vector (fun j : Fin q => encNat j.val) y]
  meanFin (fun A => if structured then meanFin (fun s : Fin n → Fin q => ∑ y : Fin (m n) → Fin q,
    (∏ i, modNoise q v ((y i).val-(∑ j, ((A i j).val:ℤ)*(s j).val)))*f (enc A y)) else meanFin (fun y => f (enc A y)))
def lwe (c : ℕ) (wide : Bool) := ∀ m : ℕ → ℕ, polynomialN m → (∀ n, m n≥1) → indist true (lweExp c wide m true) (lweExp c wide m false)

def eqCircuit (c d : BC) := c.inputs=d.inputs ∧ c.outputs.length=d.outputs.length ∧ ∀ x : Cube c.inputs, c.run (List.ofFn x)=d.run (List.ofFn x)
def explicitBC (c : BC) := unary c.inputs++[false]++c.code
def obfuscation : Prop := ∃ O : Sampler (ℕ × BC) BC,
  let enc := fun (p : ℕ × BC) => tuple [unary p.1,explicitBC p.2]
  fastSampler enc explicitBC O ∧ (∀ n c, c.valid → ∀ r : Cube (randLen O enc (n,c)), let d := O.sample (n,c) (List.ofFn r)
    d.valid ∧ d.inputs=c.inputs ∧ d.outputs.length=c.outputs.length) ∧
  (∀ F : ℕ → BC, polynomialN (fun n => (explicitBC (F n)).length) → (∀ n, (F n).valid) →
    negligible (fun n => mean O enc (n,F n) (fun d => indicator (¬eqCircuit (F n) d)))) ∧
  ∀ F G : ℕ → BC, polynomialN (fun n => (explicitBC (F n)).length) →
    (∀ n, (F n).valid ∧ (G n).valid ∧ (explicitBC (F n)).length=(explicitBC (G n)).length ∧ eqCircuit (F n) (G n)) →
    indist true (fun n f => mean O enc (n,F n) (fun d => f (explicitBC d))) (fun n f => mean O enc (n,G n) (fun d => f (explicitBC d)))
def tcs6550 := lwe 4 true → obfuscation

def encryptMany (p : PKE) (n : ℕ) (key : Word) (f : List Word → ℝ) : Word → ℝ
  | [] => f []
  | b::bs => mean p.enc enc3 (n,key,b) (fun c => encryptMany p n key (fun cs => f (c::cs)) bs)
def fhe : Prop := ∃ (p : PKE) (E : Sampler Word Word) (D a : ℕ), securePKE true p ∧ fastSampler id id E ∧
  (∀ n c (K : Cube (randLen p.key unary n)) (cs : List Word), c.valid → c.outputs.length=1 → cs.length=c.inputs →
    let pk := (p.key.sample n (List.ofFn K)).1; let input := tuple ([unary n,pk,explicitBC c]++cs)
    (∀ z ∈ cs, ∃ (b : Bool) (u : Cube (randLen p.enc enc3 (n,pk,b))), p.enc.sample (n,pk,b) (List.ofFn u)=z) →
    ∀ r : Cube (randLen E id input), (E.sample input (List.ofFn r)).length ≤ polyBound D a n) ∧
  ∀ (F : ℕ → BC) (x : ℕ → Word), (∀ n, (F n).valid ∧ (F n).outputs.length=1 ∧ (x n).length=(F n).inputs) →
    polynomialN (fun n => (explicitBC (F n)).length) → negligible (fun n => mean p.key unary n (fun K =>
      encryptMany p n K.1 (fun cs => mean E id (tuple ([unary n,K.1,explicitBC (F n)]++cs)) (fun z =>
        indicator (p.dec (n,K.2,z) ≠ ((F n).run (x n)).head?))) (x n)))
def tcs6551 := (∀ c : ℕ, 3≤c → lwe c false) → fhe
def tcs7277 := (∃ p, securePKE true p) → fhe

def tcs7236 : Prop := ∃ (C : ℕ) (α : ℕ → ℝ) (M : Sampler Word Word) (E : Word → ℚ), C≥1 ∧ fastSampler id id M ∧ efficient id encRat E ∧
  (∀ ε : ℝ, 0<ε → ∃ N : ℕ, ∀ d≥N, α d≤ε) ∧ ∀ d≥2, 0≤α d ∧ α d≤1 ∧
  let n := d^C
  let enc := fun D : Fin n → Cube d => tuple [unary d,(List.ofFn (fun i => List.ofFn (D i))).flatten]
  (∀ D D' : Fin n → Cube d, (∃ i, ∀ j, j≠i → D j=D' j) → ∀ O : Set Word,
    mean M id (enc D) (fun s => indicator (s∈O)) ≤ Real.exp 1*mean M id (enc D') (fun s => indicator (s∈O))+1/(100*(n:ℝ)^2)) ∧
  ∀ D : Fin n → Cube d, mean M id (enc D) (fun s => indicator (∀ q : Fin d → Option Bool,
    let input := tuple [unary d,s,(List.ofFn q).flatMap (fun z => match z with | none => [false,false] | some b => [true,b])]
    |(E input:ℝ) - frac (fun i : Fin n => ∀ j b, q j=some b → D i j=b)| ≤ α d)) ≥ 2/3

def ncp : Language := fun w => ∃ a b : ℕ, a≥1 ∧ b≥1 ∧ ∃ (G : Fin a → Cube b) (y : Cube a) (t : ℕ), t≤a ∧
  w=tuple [encNat a,encNat b,(List.ofFn (fun i => List.ofFn (G i))).flatten,List.ofFn y,encNat t] ∧
  ∃ z : Cube b, (Finset.univ.filter (fun i => decide (lpnValue (G i) z) ≠ y i)).card≤t
def tcs6454 : Prop := ¬InBPP ncp → ∀ D : Sampler Word Bool, fastSampler id (fun b => [b]) D →
  ∀ k : ℕ, 1≤k → ∃ N : ℕ, ∀ h ≥ N, let n := h*h; let m := n*n
    let expA := fun (realNoise : Bool) => meanFin (fun A : Fin m → Cube n => meanFin (fun z : Cube n =>
      ∑ y : Cube m, (∏ i, if realNoise then (if y i=decide (lpnValue (A i) z) then 1-1/(h:ℝ) else 1/(h:ℝ)) else 1/2)*
        mean D id (tuple [unary n,(List.ofFn (fun i => List.ofFn (A i))).flatten,List.ofFn y]) (fun b => indicator (b=true))))
    |expA true-expA false| < 1/(n:ℝ)^k

def splitDec {k} (D : Word → Word) (k₀ : ℕ) (L R : Word) (o : Option (Cube k)) :=
  match o with | none => D (tuple [unary k₀,L,R])=[] | some m => D (tuple [unary k₀,L,R])=true::List.ofFn m
def tcs7454 : Prop := ∃ (l : ℕ → ℕ) (E : Sampler Word (Word × Word)) (D : Word → Word) (η : ℕ → ℝ),
  efficient unary unary l ∧ fastSampler id encPair E ∧ FP D ∧ negligible η ∧
  (∀ ε : ℝ, 0<ε → ∃ N : ℕ, ∀ k≥N, |(k:ℝ)/(2*l k)-1/2|≤ε) ∧
  ∀ k≥1, (∀ L R : Cube (l k), ∃ o : Option (Cube k), splitDec D k (List.ofFn L) (List.ofFn R) o) ∧
  (∀ m : Cube k, ∀ r : Cube (randLen E id (List.ofFn m)), let z := E.sample (List.ofFn m) (List.ofFn r)
    z.1.length=l k ∧ z.2.length=l k ∧ splitDec D k z.1 z.2 (some m)) ∧
  ∀ F G : Word → Word, (∀ w, w.length=l k → (F w).length=l k ∧ (G w).length=l k) →
  ∃ p : Option (Option (Cube k)) → ℝ, distribution p ∧ ∀ m : Cube k,
    (∑ o : Option (Cube k), |mean E id (List.ofFn m) (fun z => indicator (splitDec D k (F z.1) (G z.2) o))-
      (p (some o)+(if o=some m then p none else 0))|)/2 ≤ η k
end
end Atlas500.B
