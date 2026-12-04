import GroupB.Adaptive

namespace Atlas500.B
open scoped BigOperators
noncomputable section
open Classical

def corr {n} (g : Cube n → Bool) (p : Cube n → ℝ) := dollars n (fun x => (if g x then 1 else -1)*(2*p x-1))
def tcs5434 : Prop := ∀ d m k : ℕ, 1≤d → 2≤m → 1≤k → ∃ (A F : TM) (σ : ℕ → ℝ) (N : ℕ),
  (∀ C : ℝ, ∃ n₀ : ℕ, ∀ n≥n₀, C*logtwo n≤σ n) ∧ ∀ n≥N, let T := ⌊(2:ℝ)^((n:ℝ)-σ n)⌋₊
    ∀ p : Cube n → ℝ, (∀ x, 0≤p x ∧ p x≤1) →
    (∀ s : Cube T, ∃ (l : List (Cube n)), simBound A (unary n) T s=some (tuple (l.map List.ofFn)) ∧
      ∀ y : Cube l.length, ∀ r : Cube (16*T), ∃ c : BC, c.valid ∧ c.inputs=n ∧ c.outputs.length=1 ∧
      simBound F (tuple [unary n,List.ofFn s,tuple (l.map List.ofFn),List.ofFn y]) (16*T) r=some c.code) ∧
    dollars T (fun s => sSup {v : ℝ | ∃ l : List (Cube n), simBound A (unary n) T s=some (tuple (l.map List.ofFn)) ∧
      v=∑ y : Cube l.length, (∏ i, if y i then p l[i] else 1-p l[i]) * frac (fun r : Cube (16*T) =>
        ∃ c : BC, simBound F (tuple [unary n,List.ofFn s,tuple (l.map List.ofFn),List.ofFn y]) (16*T) r=some c.code ∧
          ∀ (g : List WideGate) (o : ℕ), refsOK n d g o → (∀ e∈g, (∀ t, e.1=.modG t → t=m) ∧ (e.1=.inv → e.2.length=1)) →
          g.length+(g.flatMap Prod.snd).length≤n^k → corr (fun x => wideValue (List.ofFn x) g o) p-(2:ℝ)^(-(n:ℝ)^(99/100:ℝ)) ≤ corr (prediction c) p)}) ≥ 1/3

structure Episodic (H s : ℕ) where
  trans : Fin H → Fin s → Bool → Fin s → ℝ
  reward : Fin s → Bool → ℝ
def Episodic.valid {H s} (M : Episodic H s) := (∀ h z a, distribution (M.trans h z a)) ∧
  ∀ z a, 0≤M.reward z a ∧ M.reward z a≤1
abbrev Policy (H s : ℕ) := Fin (H+1) → Fin s → Bool
def policyValue {H s} (M : Episodic H s) (π : Policy H s) (init : Fin s) :=
  ∑ path : Fin (H+1) → Fin s, if path 0=init then
    (∏ i : Fin H, M.trans i (path i.castSucc) (π i.castSucc (path i.castSucc)) (path i.succ))*
      M.reward (path (Fin.last H)) (π (Fin.last H) (path (Fin.last H))) else 0
structure EpTrace (h s : ℕ) where
  pos : Fin h → Fin s
  action : Cube h
  reward : Bool
  deriving Fintype
def record {h s} (e : EpTrace h s) := tuple [vector (fun z : Fin s => encNat z.val) e.pos,List.ofFn e.action,[e.reward]]
def episodeWeight {H s} (M : Episodic H s) (init : Fin s) (A : Word → ℝ) (hist : Word) (e : EpTrace (H+1) s) :=
  if e.pos 0≠init then 0 else
  (∏ i : Fin (H+1), let pre := (List.finRange i.val).map (fun j => tuple [encNat (e.pos ⟨j.val,by omega⟩).val,[e.action ⟨j.val,by omega⟩]])
    let p := A (tuple [hist,tuple pre,encNat (e.pos i).val])
    if e.action i then p else 1-p) *
  (∏ i : Fin H, M.trans i (e.pos i.castSucc) (e.action i.castSucc) (e.pos i.succ))*
  (let r := M.reward (e.pos (Fin.last H)) (e.action (Fin.last H)); if e.reward then r else 1-r)
def learnEpisodes {H s} (policies : Finset (Policy H s)) (init : Fin s) (ε : ℝ) := sInf {t : ℕ |
  ∃ (A : Word → ℝ) (out : Word → policies → ℝ), (∀ w, 0≤A w ∧ A w≤1 ∧ distribution (out w)) ∧
  ∀ M : Episodic H s, M.valid →
    (∑ ep : Fin t → EpTrace (H+1) s, (∏ j, episodeWeight M init A (tuple (((List.ofFn ep).take j.val).map record)) (ep j))*
      (∑ π : policies, out (tuple ((List.ofFn ep).map record)) π*indicator
        (∀ p∈policies, policyValue M p init≤policyValue M π.val init+ε))) ≥ 2/3}
def tcs7447 (guess : (H s : ℕ) → Finset (Policy H s) → Fin s → ℝ → ℝ) : Prop := ∃ c C : ℝ, 0<c ∧ c≤C ∧
  ∀ H s (policies : Finset (Policy H s)) (init : Fin s) (ε : ℝ), policies.Nonempty → 0<ε → ε<1/2 →
  c*guess H s policies init ε ≤ (learnEpisodes policies init ε:ℝ)+1 ∧ (learnEpisodes policies init ε:ℝ)+1 ≤ C*guess H s policies init ε
end
end Atlas500.B
