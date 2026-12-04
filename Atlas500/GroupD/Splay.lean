import GroupD.BitMachine
namespace TCS500.Full.D
inductive SearchTree where | nil | node (left : SearchTree) (key : Int) (right : SearchTree)
namespace SearchTree
def inorder : SearchTree → List Int | nil => [] | node l k r => l.inorder++[k]++r.inorder
def rooted (t : SearchTree) (x : Int) := ∃ l r, t=node l x r
inductive Ctx where | hole | left (c : Ctx) (p : Int) (r : SearchTree) | right (l : SearchTree) (p : Int) (c : Ctx)
def Ctx.put : Ctx → SearchTree → SearchTree
  | .hole,t => t | .left c p r,t => node (c.put t) p r | .right l p c,t => node l p (c.put t)
inductive Rot : SearchTree → SearchTree → Prop where
  | r (c : Ctx) (a b d) (x y) : Rot (c.put (node (node a x b) y d)) (c.put (node a x (node b y d)))
  | l (c : Ctx) (a b d) (x y) : Rot (c.put (node a x (node b y d))) (c.put (node (node a x b) y d))
inductive Lift (x : Int) : SearchTree → Nat → SearchTree → Prop where
  | zigR (a b d y) : Lift x (node (node a x b) y d) 1 (node a x (node b y d))
  | zigL (a b d y) : Lift x (node a y (node b x d)) 1 (node (node a y b) x d)
  | ll (c : Ctx) (a b h d y z) : Lift x (c.put (node (node (node a x b) y h) z d)) 2
      (c.put (node a x (node b y (node h z d))))
  | rr (c : Ctx) (a b h d y z) : Lift x (c.put (node a z (node b y (node h x d)))) 2
      (c.put (node (node (node a z b) y h) x d))
  | lr (c : Ctx) (a b h d y z) : Lift x (c.put (node (node a y (node b x h)) z d)) 2
      (c.put (node (node a y b) x (node h z d)))
  | rl (c : Ctx) (a b h d y z) : Lift x (c.put (node a z (node (node b x h) y d))) 2
      (c.put (node (node a z b) x (node h y d)))
inductive Serve (x : Int) : SearchTree → Nat → SearchTree → Prop where
  | done (t) : rooted t x → Serve x t 0 t
  | more {t u v a b} : Lift x t a u → Serve x u b v → Serve x t (a+b) v
inductive Execution (serve : Int → SearchTree → Nat → SearchTree → Prop) : SearchTree → List Int → Nat → Prop where
  | empty (t) : Execution serve t [] 0
  | next {t u x xs a b} : serve x t a u → Execution serve u xs b → Execution serve t (x::xs) (1+a+b)
def offline (x : Int) (t : SearchTree) (r : Nat) (u : SearchTree) :=
  ∃ p : List SearchTree, p.length=r ∧ (t::p).getLast?=some u ∧ (t::p).IsChain Rot ∧ rooted u x
def leftDepth : SearchTree → Nat | nil => 0 | node nil _ _ => 0 | node (node a k b) _ _ => 1+leftDepth (node a k b)
def rightDepth : SearchTree → Nat | nil => 0 | node _ _ nil => 0 | node _ _ (node a k b) => 1+rightDepth (node a k b)
inductive Deque : SearchTree → Nat → SearchTree → Prop where
  | insMin (t x) : (∀ y ∈ t.inorder, x<y) → Deque t 1 (node nil x t)
  | insMax (t x) : (∀ y ∈ t.inorder, y<x) → Deque t 1 (node t x nil)
  | delMin {t x r a} : (∀ y ∈ t.inorder, x≤y) → Serve x t a (node nil x r) → Deque t (1+t.leftDepth+a) r
  | delMax {t x l a} : (∀ y ∈ t.inorder, y≤x) → Serve x t a (node l x nil) → Deque t (1+t.rightDepth+a) l
inductive Work : SearchTree → Nat → Nat → Prop where
  | nil (t) : Work t 0 0
  | step {t u a m b} : Deque t a u → Work u m b → Work t (m+1) (a+b)
end SearchTree
open SearchTree
def splayOptimal := ∃ C : Nat, ∀ n ≥ 1, ∀ t u : SearchTree, t.inorder=(List.range n).map Int.ofNat →
  u.inorder=t.inorder → ∀ xs : List Int, (∀ x ∈ xs, x ∈ t.inorder) → ∀ a b,
  Execution Serve t xs a → Execution offline u xs b → a≤C*(b+n)
def dequeConjecture := ∃ C : Nat, ∀ t : SearchTree, t.inorder.Pairwise (· < ·) →
  ∀ m w, Work t m w → w≤C*(t.inorder.length+m)
end TCS500.Full.D
