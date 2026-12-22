# Theorems A and B for every nonabelian p-group G in the SmallGroups library with nmin <= |G| <= nmax.
#
# For every G the script runs over the conjugacy classes of Aut(G) and looks for noninner automorphisms
# f of order p. Conjugation in Aut(G) preserves the order, innerness and the commutator conditions.
# Checked statements (a line "FAIL <tag> [n, i]" is printed for every failure):
#   [A]  Theorem A: there is such an f.
#   [B]  Theorem B: f can be chosen with [G,f,f] = 1 if p is odd or Z(G) is noncyclic, and with
#        [G,f,f,f] = 1 otherwise.
# For every order it prints the number of nonabelian groups and the list of pairs [m, number of groups],
# where m is the least number of commutators with f that gives 1. A line "CUBIC [n, i]" is printed
# for every group with m = 3, that is, without a quadratic noninner automorphism of order p.
#
# Optional variables: skip (list of orders to leave out); part and nparts (only the groups
# SmallGroup(n, i) with i = part mod nparts).
#
# Usage:  gap -q -c 'nmin:=1;; nmax:=125;;' gap/lib.g gap/theorems.g
if not IsBound(skip) then skip := []; fi;
if not IsBound(part) then part := 1; fi;
if not IsBound(nparts) then nparts := 1; fi;

bad := rec(A := [], B := []);
Bad := function(tag, id)
  Add(bad.(tag), id); Print("FAIL ", tag, " ", id, "\n");
end;

# The least depth of a noninner automorphism of order p, or infinity if there is none.
LeastDepth := function(G, p)
  local A, iso, H, J, c, f, best;
  A := AutomorphismGroup(G);
  iso := IsomorphismPermGroup(A);
  H := Image(iso, A); J := Image(iso, InnerAutomorphismsAutomorphismGroup(A));
  best := infinity;
  for c in ConjugacyClasses(H) do
    f := Representative(c);
    if best > 2 and Order(f) = p and not f in J then
      best := Minimum(best, CommutatorDepth(G, PreImagesRepresentative(iso, f)));
    fi;
  od;
  return best;
end;

total := 0;
for n in PrimePowerOrders(nmin, nmax, skip) do
  p := Factors(n)[1]; depths := [];
  for i in IdsOfOrder(n, part, nparts) do
    G := SmallGroup(n, i);
    if not IsAbelian(G) then
      m := LeastDepth(G, p); Add(depths, m);
      if m = infinity then Bad("A", [n, i]); fi;
      if m > 3 or (m = 3 and (p > 2 or not IsCyclic(Centre(G)))) then Bad("B", [n, i]); fi;
      if m = 3 then Print("CUBIC ", [n, i], "\n"); fi;
    fi;
  od;
  Print("ORDER ", n, ": ", Length(depths), " nonabelian groups, least depths ", Collected(depths), "\n");
  total := total + Length(depths);
od;
Print("TOTAL ", total, " nonabelian groups\n");
Print("FAILURES ", bad, "\n");
Print("FINAL\n");
QUIT;
