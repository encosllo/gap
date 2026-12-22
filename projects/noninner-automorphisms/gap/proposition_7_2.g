# Proposition 7.2: ordinary lifts for odd p, tested under the hypotheses that its proof uses, which are
# weaker than (H1)-(H5). No pair satisfying (H1)-(H5) is known.
#
# The script runs over the nonabelian p-groups G with p odd, nmin <= |G| <= nmax, and the normal elementary
# abelian subgroups S of G (not necessarily maximal) with |S| >= p^p such that P = G/S has a normal
# elementary abelian subgroup E of order p^2 with
#   U = E ∩ D of order p and central in P, and S free over k<y> for y in E \ U.
# For such a pair (a configuration) it finds the automorphisms F of G that induce the identity on G/S
# and act on S as 1 + z l, where z <> 0 is fixed by P and l is a nonzero invariant functional
# with l(z) = 0. Composing F with conjugation by an element of S changes the displacement
# a(g) = F(g) g^-1 by elements of [S,G], so one F in each class modulo these conjugations suffices.
# Checked statements (a line "FAIL <tag> [n, i]" is printed for every failure):
#   [SG]  F induces the identity on G/[S,G], that is, a(g) lies in [S,G] for every g.
#   [M]   l(a(g)) = 0 for every g, that is, a(g) lies in M = ker l.
#   [Q]   F has order p and [G,F,F] = 1.
# Since [S,G] and M are normal in G, it suffices to test a(g) for generators g of G.
#
# Optional variables: skip (list of orders to leave out); part and nparts (only the groups
# SmallGroup(n, i) with i = part mod nparts).
#
# Usage:  gap -q -c 'nmin:=243;; nmax:=243;;' gap/lib.g gap/proposition_7_2.g
if not IsBound(skip) then skip := []; fi;
if not IsBound(part) then part := 1; fi;
if not IsBound(nparts) then nparts := 1; fi;

bad := rec(SG := [], M := [], Q := []);
Bad := function(tag, id)
  if not id in bad.(tag) then Add(bad.(tag), id); Print("FAIL ", tag, " ", id, "\n"); fi;
end;

IsConfiguration := function(G, S, p)
  local C, nat, P, D, ZD, E, y;
  C := Centralizer(G, S);
  if Size(C) = Size(S) then return false; fi;
  nat := NaturalHomomorphismByNormalSubgroup(G, S);
  P := Image(nat); D := Image(nat, C); ZD := Intersection(D, Centre(P));
  for E in NormalSubgroups(P) do
    if Size(E) = p^2 and IsElementaryAbelian(E) and Size(Intersection(E, D)) = p
       and Size(Intersection(E, ZD)) = p then
      y := PreImagesRepresentative(nat, First(Elements(E), x -> not x in D));
      # S is free over k<y> if and only if dim S = p dim C_S(y)
      if Size(Centralizer(S, y))^p = Size(S) then return true; fi;
    fi;
  od;
  return false;
end;

# Representatives of the tuples (a(g_1), ..., a(g_d)) in S^d, for the generators gens = [g_1, ..., g_d],
# modulo the tuples (s g_j s^-1 g_j^-1)_j with s in S.
DisplacementTuples := function(S, gens, p)
  local pcs, r, prin, full, comp;
  pcs := Pcgs(S); r := Length(pcs);
  prin := List(pcs, s -> Concatenation(List(gens, g ->
            ExponentsOfPcElement(pcs, s*g*s^-1*g^-1))) * Z(p)^0);
  full := GF(p)^(r * Length(gens));
  comp := BaseSteinitzVectors(Basis(full), BaseMat(prin)).factorspace;
  return List(VectorSpace(GF(p), comp, Zero(full)), v -> List([1..Length(gens)], j ->
            PcElementByExponents(pcs, List(v{[(j-1)*r+1..j*r]}, IntFFE))));
end;

# Checks the lifts for a configuration (G, S) and returns their number.
CheckLifts := function(G, S, p, id)
  local gens, fixS, SG, a, F, im, M, count;
  gens := MinimalGeneratingSet(G); fixS := Intersection(S, Centre(G));
  SG := CommutatorSubgroup(S, G); count := 0;
  for a in DisplacementTuples(S, gens, p) do
    F := GroupHomomorphismByImages(G, G, gens, List([1..Length(gens)], j -> a[j]*gens[j]));
    if F = fail then continue; fi;
    im := Subgroup(S, List(GeneratorsOfGroup(S), s -> Image(F, s)*s^-1));         # <z>
    if Size(im) <> p or not IsSubset(fixS, im) then continue; fi;
    M := Subgroup(S, Filtered(Elements(S), s -> Image(F, s) = s));                # ker l
    if not IsSubset(M, im) or not IsNormal(G, M) then continue; fi;
    count := count + 1;
    if not ForAll(a, x -> x in SG) then Bad("SG", id); fi;
    if not ForAll(a, x -> x in M) then Bad("M", id); fi;
    if not (Order(F) = p and CommutatorDepth(G, F) = 2) then Bad("Q", id); fi;
  od;
  return count;
end;

CheckOrder := function(n)
  local p, confs, lifts, i, G, S;
  p := Factors(n)[1]; confs := 0; lifts := 0;
  for i in IdsOfOrder(n, part, nparts) do
    G := SmallGroup(n, i);
    if IsAbelian(G) then continue; fi;
    for S in Filtered(NormalSubgroups(G), N -> Size(N) >= p^p and IsElementaryAbelian(N)) do
      if IsConfiguration(G, S, p) then
        confs := confs + 1; lifts := lifts + CheckLifts(G, S, p, [n, i]);
      fi;
    od;
  od;
  Print("ORDER ", n, ": ", confs, " configurations, ", lifts, " lifts modulo conjugation by S\n");
end;

for n in Filtered(PrimePowerOrders(nmin, nmax, skip), IsOddInt) do CheckOrder(n); od;
Print("FAILURES ", bad, "\n");
Print("FINAL\n");
QUIT;
