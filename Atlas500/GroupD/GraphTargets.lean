import GroupD.Codes
import GroupA.RAM
namespace TCS500.Full.D
open scoped BigOperators Classical
noncomputable section
abbrev UG := AtlasA.Graph
def cutVertices {n} (G : UG n) (S : Finset (Fin n)) := n-S.card≤1 ∨ ¬AtlasA.afterDeletionConnected G S

/-- Both orientations of each undirected edge and every vertex-list order are legal inputs. -/
def vertexConnectivity : Prop := ∃ (p : AtlasA.RAM.Program) (K : ℝ) (d : Nat) (h : Nat → ℝ),
  0 < K ∧ 4 ≤ d ∧ AtlasA.RAM.restricted false false false true true p ∧
  (∀ N ≥ 2, 1 ≤ h N) ∧
  Filter.Tendsto (fun N : Nat => Real.log (h N) / Real.log (N : ℝ)) Filter.atTop (nhds 0) ∧
  ∀ n ≥ 2, ∀ G : UG n, AtlasA.simple G →
  ∀ (vertices : List (Fin n)) (edges : List (Fin n × Fin n)),
    vertices.Perm (List.finRange n) →
    (edges.map (fun (u,v) => (min u v, max u v))).Perm (AtlasA.undirectedList G) →
    let N := n + edges.length
    let input := [n,edges.length] ++ vertices.map (fun v => v.val + 1) ++
      edges.flatMap (fun (a,b) => [a.val+1,b.val+1])
    AtlasA.RAM.detOut p ⌊K * N * h N⌋₊ (AtlasA.RAM.init (d*AtlasA.RAM.clog (n+2)) input []) fun y =>
      ∃ l : List (Fin n), l.Nodup ∧ y=l.length::l.map (fun v => v.val+1) ∧ cutVertices G l.toFinset ∧
        ∀ S, cutVertices G S → l.length ≤ S.card

def decomposition {n k} (G : UG n) (T : UG k) (B : Fin k → Finset (Fin n)) :=
  0<k ∧ AtlasA.simple T ∧ AtlasA.connected T ∧ AtlasA.edges T+1=k ∧
  (∀ v, ∃ i, v ∈ B i) ∧ (∀ u v, G u v=true → ∃ i, u ∈ B i ∧ v ∈ B i) ∧
  ∀ v i j, v ∈ B i → v ∈ B j → ∃ p, AtlasA.walk T i j p ∧ ∀ t ∈ p, v ∈ B t
def width {n k} (B : Fin k → Finset (Fin n)) : Int := (((List.ofFn fun i => (B i).card).foldl max 0 : Nat) : Int)-1
def planarTreewidth := ∃ (m : Machine) (C e : Nat), (∀ x, (detRun m x (C*(x.length+1)^e)).isSome) ∧
  ∀ n (G : UG n), AtlasA.simple G → AtlasA.plane G →
  let x := List.replicate n true ++ [false] ++ (List.finRange n).flatMap (fun i =>
    ((List.finRange n).filter (fun j => i<j)).map (G i))
  ∃ (k : Nat) (T : UG k) (B : Fin k → Finset (Fin n)), decomposition G T B ∧
    (∀ l (U : UG l) (A : Fin l → Finset (Fin n)), decomposition G U A → width B ≤ width A) ∧
    detRun m x (C*(x.length+1)^e) = some (true, decide (width B<0) :: bin (width B).natAbs)

def linearProduct := ∃ C N : Nat, ∀ n ≥ max 1 N, ∃ P : AtlasA.Circuit,
  P.valid (2*n) .dm ∧ P.gates.length ≤ C*n ∧ ∀ a b : Fin (2^n),
    P.eval .dm ((binWidth n a.val).reverse ++ (binWidth n b.val).reverse) = (binWidth (2*n) (a.val*b.val)).reverse

def shannon {n} (G : UG n) : ℝ := sSup {r | ∃ m : Nat, 0<m ∧ ∃ S : Finset (Fin m → Fin n),
  (∀ x ∈ S, ∀ y ∈ S, x≠y → ∃ j, x j≠y j ∧ G (x j) (y j)=false) ∧ r=(S.card:ℝ)^((1:ℝ)/m)}
def shannonComputable := ∃ m : Machine, ∀ n (G : UG n), AtlasA.simple G → ∀ k : Nat, 1≤k →
  ∃ (t : Nat) (q : ℚ), detRun m (AtlasA.graphCode G ++ code k) t=some (true,ratCode q) ∧ |(q:ℝ)-shannon G| ≤ (1/2:ℝ)^k

def differentEdges {n} (G H : UG n) := countTrue (fun e : Fin n × Fin n => e.1<e.2 ∧ G e.1 e.2 ≠ H e.1 e.2)
def inBall {n} (G : UG n) (r : Nat) (i j : Fin n) := ∃ p, AtlasA.walk G i j p ∧ p.length≤r
def nearRoot {n} (G H : UG n) (r : Nat) (i j : Fin n) := ∃ e : Equiv.Perm (Fin n),
  e i=j ∧ (∀ x, inBall G r i x ↔ inBall H r j (e x)) ∧
  ∀ x y, inBall G r i x → inBall G r i y → G x y=H (e x) (e y)
def planarLocal := ∀ ε : ℝ, 0<ε → ∃ r : Nat, 1≤r ∧ ∀ n : Nat, 1≤n → ∀ G H : UG n,
  AtlasA.simple G → AtlasA.simple H → AtlasA.plane G → AtlasA.plane H →
  (∃ e : Equiv.Perm (Fin n), ∀ i, nearRoot G H r i (e i)) →
  ∃ e : Equiv.Perm (Fin n), (differentEdges G (fun i j => H (e i) (e j)):ℝ) ≤ ε*n

def proper {n c} (G : UG n) (f : Fin n → Fin c) := ∀ i j, G i j=true → f i ≠ f j

def colourGraphCode {n} (G : UG n) := List.replicate n true ++ [false] ++ AtlasA.matrix G

def colourThree := ∃ c : Nat, 3 ≤ c ∧ randomPoly
  (fun x => ∃ (n : Nat) (G : UG n), 1 ≤ n ∧ x=colourGraphCode G ∧ AtlasA.simple G ∧
    ∃ f : Fin n → Fin 3, proper G f)
  (fun x y => ∃ (n : Nat) (G : UG n) (f : Fin n → Fin c), 1 ≤ n ∧ x=colourGraphCode G ∧
    proper G f ∧ y=((List.ofFn fun i => binWidth (c.log2+1) ((f i).val+1))).flatten) false

abbrev Forbidden := List ((k : Nat) × UG k)
def inSample {n} (F : Forbidden) (G : UG n) (S : Finset (Fin n)) :=
  ∃ H ∈ F, ∃ f, AtlasA.induced f H.2 G ∧ ∀ i, f i ∈ S
def hereditarySample (F : Forbidden) := ∃ C a : Nat, 1≤C ∧ 1≤a ∧ ∀ ε : ℚ, 0<ε → ε<1 →
  ∀ n : Nat, 1≤n → ∀ G : UG n, AtlasA.simple G →
  (∀ H : UG n, AtlasA.simple H → AtlasA.forbiddenFree H F → ε*n^2 < (differentEdges G H:ℚ)) →
  let s := min n ⌈(C:ℚ)/ε^a⌉₊
  2*(n.choose s) ≤ 3*countTrue (fun S : Finset (Fin n) => S.card=s ∧ inSample F G S)
def hereditaryClassifier := decidableTM fun x => ∃ F : Forbidden,
  x=seqCode (fun H => AtlasA.graphCode H.2) F ∧ (∀ H ∈ F, AtlasA.simple H.2) ∧ hereditarySample F

def copyOn {h n} (H : UG h) (G : UG n) (s : Finset (Fin n)) := ∃ f : Fin h → Fin n,
  Function.Injective f ∧ (∀ v, f v ∈ s) ∧ ∀ i j, H i j=true → G (f i) (f j)=true
def removalFar {h n} (H : UG h) (G : UG n) (ε : ℚ) := ∀ J : UG n,
  AtlasA.simple J → AtlasA.subgraph J G → ¬copyOn H J Finset.univ → ε*n^2 < 2*(differentEdges G J:ℚ)
def removalBounds (B : (h : Nat) → UG h → ℚ → Nat → ℝ) := ∀ h (H : UG h),
  AtlasA.simple H → AtlasA.connected H → 2≤AtlasA.edges H → ∃ c C : ℝ, 0<c ∧ c≤C ∧
  ∀ ε : ℚ, 0<ε → ε<1 → ∀ n ≥ h, (∃ G : UG n, AtlasA.simple G ∧ removalFar H G ε) →
  let counts := {v : Nat | ∃ G : UG n, AtlasA.simple G ∧ removalFar H G ε ∧
    v=countTrue (fun S : Finset (Fin n) => S.card=h ∧ copyOn H G S)}
  0<B h H ε n ∧ c*B h H ε n ≤ (sInf counts:Nat) ∧ (sInf counts:Nat) ≤ C*B h H ε n
/-- The labelled three-vertex complete graph. A three-element vertex set
supporting a copy counts once regardless of the labelling. -/
def trianglePattern : UG 3 := fun i j => decide (i ≠ j)

def quasipolynomialTriangleRemoval : Prop :=
  ∃ C ε₀ : ℝ, 0 < C ∧ 0 < ε₀ ∧ ε₀ ≤ 1/2 ∧
    ∀ ε : ℝ, 0 < ε → ε ≤ ε₀ → ∀ n ≥ 1, ∀ G : UG n,
    AtlasA.simple G →
    (∀ J : UG n, AtlasA.simple J → AtlasA.subgraph J G →
      ¬copyOn trianglePattern J Finset.univ → ε * (n : ℝ)^2 ≤ (differentEdges G J : ℝ)) →
    (n : ℝ)^3 * Real.exp (-C * (Real.log (1/ε))^2) ≤
      (countTrue (fun S : Finset (Fin n) => S.card = 3 ∧ copyOn trianglePattern G S) : ℝ)
end
end TCS500.Full.D
