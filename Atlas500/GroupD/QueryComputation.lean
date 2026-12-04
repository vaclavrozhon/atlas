import GroupD.Interactive
import GroupD.Online
namespace TCS500.Full.D
noncomputable section
open scoped BigOperators Classical
open AtlasA.RAM
abbrev FactRow (σ : Sig) := (i : Fin σ.length) × Tuple σ i Nat
def homFacts {σ} (I J : Finset (FactRow σ)) :=
  ∃ h : Nat → Nat, ∀ f ∈ I, (⟨f.1,h ∘ f.2⟩ : FactRow σ) ∈ J
def factBits {σ} (f : FactRow σ) := code f.1.val ++ (List.ofFn (fun i => code (f.2 i))).flatten
def ur {σ} (Q : Finset (FactRow σ) → Prop) (I : Finset (FactRow σ)) := (I.powerset.filter Q).card
def sharp (f : Bits → Nat) := ∃ (V : Lang) (p : Nat → Nat) (K k : Nat), inP V ∧
  (∀ n, p n≤K*(n+1)^k) ∧ AtlasA.FP (fun x => List.replicate (p x.length) true) ∧
  ∀ x, f x=countTrue (fun w : Fin (p x.length) → Bool => V (seqCode (fun b => [b]) x++List.ofFn w))
def reliability := ∀ σ : Sig, ∀ Q : Finset (FactRow σ) → Prop,
  (∀ I J, Q I → homFacts I J → Q J) →
  (∃ U : List (Finset (FactRow σ)), (∀ I, Q I ↔ ∃ H ∈ U, homFacts H I) ∧
    ∃ (M : Machine) (K k : Nat), ∀ db : List (FactRow σ × ℚ), (db.map Prod.fst).Nodup →
    (∀ f ∈ db, 0≤f.2 ∧ f.2≤1) →
    let x := seqCode (fun f => factBits f.1 ++ ratCode f.2) db
    let z := ∑ s : Finset (Fin db.length), if Q (s.image (fun i => db[i].1)) then
      ∏ i : Fin db.length, if i ∈ s then db[i].2 else 1-db[i].2 else 0
    detRun M x (K*(x.length+1)^k)=some (true,ratCode z)) ∨
  (∀ g : Bits → Bits, (∀ db : List (FactRow σ), db.Nodup → g (seqCode factBits db)=bin (ur Q db.toFinset)) →
    (∀ x, (¬∃ db : List (FactRow σ), db.Nodup ∧ x=seqCode factBits db) → g x=bin 0) →
    ∀ f, sharp f → cook (bin ∘ f) g)

structure Projection (σ : Sig) where
  vars : Nat
  atoms : List (Atom σ (Fin vars))
  safe : used atoms
  head : List (Fin vars)
  distinct : head.Nodup
def Projection.bits {σ} (q : Projection σ) := code q.vars++seqCode (atomBits (fun i => code i.val)) q.atoms++
  seqCode (fun i => code i.val) q.head
def Projection.answers {σ} (q : Projection σ) (I : Instance σ) (out : List Nat) :=
  ∃ v : Fin q.vars → Fin I.n, out=q.head.map (fun i => (v i).val+1) ∧ ∀ a ∈ q.atoms, holds I.interp v a
def constantDelay {σ} (q : Projection σ) := ∃ (B C : Nat) (p : Program), 0<B ∧ 0<C ∧ restricted false false false true true p ∧
  ∀ I : Instance σ, (∀ i, (I.rows i).Nodup) →
  let N := 1+I.n+∑ i, σ.get i*(I.rows i).length
  let w := B*clog (N+2)
  let inp := [0,I.n]++(List.finRange σ.length).flatMap (fun i => (I.rows i).length::(I.rows i).flatMap (fun t => List.ofFn (fun j => (t j).val+1)))
  let ini : Call w := {data:=inp,space:=2^w,clock:=some (C*N),correct:=fun _ => True}
  let item := fun (y : List Nat) => ({data:=[1],space:=2^w,clock:=some C,correct:=fun s => wordsOut s=1::y} : Call w)
  let finish : Call w := {data:=[1],space:=2^w,clock:=some C,correct:=fun s => wordsOut s=[0]}
  ∃ answers : List (List Nat), answers.Nodup ∧ (∀ y, y ∈ answers ↔ q.answers I y) ∧
    detSequence p (ini::(answers.map item)++[finish]) (C*(N+answers.length+1))
def enumerateCQ := decidableTM fun x => ∃ (σ : Sig) (q : Projection σ),
  (∀ r ∈ σ, 0<r) ∧ x=seqCode code σ++q.bits ∧ constantDelay q
end
end TCS500.Full.D
