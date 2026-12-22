# Remark 7.4 and Example 4.4, for the primes p in the list primes (by default 3, 5, 7 and 11).
#
#   G = < t, x | t^(p^3) = x^p = 1, x^-1 t x = t^(1+p^2) >,  z = t^(p^2),  S = < x, z >.
# Checked statements (a line "FAIL <tag> p = <p>" is printed for every failure):
#   [H]     S is a maximal normal elementary abelian subgroup, (H1), (H3), (H4) and (H5) hold,
#           and (H2) fails, although Z(G) is cyclic.
#   [E44]   Example 4.4: t -> tx, x -> x defines a noninner automorphism of order p.
#   [F]     F(t) = xt, F(x) = xz defines an automorphism of order p with
#           F^j(t) = x^j z^binomial(j,2) t and F^j(x) = x z^j for 0 <= j <= 2p. It induces the
#           identity on G/S, acts on S as 1 + z l with l(x) = 1 and l(z) = 0, and is not quadratic.
#   [INN]   for all i, j, the assignment t -> t z^i, x -> x z^j is conjugation by t^j x^-i. Hence every
#           automorphism that induces the identity on G/<z> is inner.
#
# Usage:  gap -q gap/lib.g gap/remark_7_4.g
#         gap -q -c 'primes:=[13];;' gap/lib.g gap/remark_7_4.g
if not IsBound(primes) then primes := [3, 5, 7, 11]; fi;

bad := [];
Bad := function(tag, p)
  Add(bad, [tag, p]); Print("FAIL ", tag, " p = ", p, "\n");
end;

# dim H^1(<v>, V) = dim ker(1 + v + ... + v^(m-1)) - dim (v-1)V for a cyclic group of order m, where v
# acts on V as the matrix mat.
DimH1Cyclic := function(mat, m)
  local d;
  d := Length(mat);
  return d - RankMat(Sum([0..m-1], i -> mat^i)) - RankMat(mat - mat^0);
end;

CheckPrime := function(p)
  local fr, G, iso, t, x, z, S, C, Zn, pcs, mat, F, Fj, j, h, i, ok;
  fr := FreeGroup("t", "x");
  iso := IsomorphismPcGroup(fr / [fr.1^(p^3), fr.2^p, fr.2^-1*fr.1*fr.2*fr.1^-(1+p^2)]);
  G := Image(iso);
  t := Image(iso, Source(iso).1); x := Image(iso, Source(iso).2); z := t^(p^2);
  S := Subgroup(G, [x, z]); C := Centralizer(G, S); Zn := Centre(G);
  # Action of t on S by conjugation on the left, in the basis x, z (rows are images)
  pcs := function(s)
    return First(Cartesian([0..p-1], [0..p-1]), e -> x^e[1]*z^e[2] = s) * Z(p)^0;
  end;
  mat := [pcs(t*x*t^-1), pcs(t*z*t^-1)];
  if not (Size(G) = p^4 and IsNormal(G, S) and IsElementaryAbelian(S) and Size(S) = p^2
          and IsAbelian(C) and Size(Omega(C, p)) = p^2 and Index(C, S) = p              # (H1), (H5)
          and IsCyclic(Zn) and not IsSubset(Agemo(C, p), Zn)                            # not (H2)
          and Size(Intersection(S, Zn)) = p and DimH1(G, S) = 1                         # (H3)
          and Index(G, S) = p^2 and Index(G, C) = p
          and DimH1Cyclic(mat, p^2) = 1 and DimH1Cyclic(mat, p) = 1) then               # (H4)
    Bad("H", p);
  fi;
  # C[p] = S, and a normal elementary abelian subgroup containing S lies in C, so S is maximal.
  F := GroupHomomorphismByImages(G, G, [t, x], [t*x, x]);
  if F = fail or not (IsBijective(F) and Order(F) = p and not IsInnerAutomorphism(F)) then
    Bad("E44", p); fi;
  F := GroupHomomorphismByImages(G, G, [t, x], [x*t, x*z]);
  if F = fail then Bad("F", p); else
    ok := IsBijective(F) and Order(F) = p and Image(F, z) = z and CommutatorDepth(G, F) > 2;
    Fj := IdentityMapping(G);
    for j in [0..2*p] do
      ok := ok and Image(Fj, t) = x^j*z^Binomial(j, 2)*t and Image(Fj, x) = x*z^j;
      Fj := Fj * F;
    od;
    if not ok then Bad("F", p); fi;
  fi;
  ok := true;
  for i in [0..p-1] do for j in [0..p-1] do
    h := t^j*x^-i;
    ok := ok and h*t*h^-1 = t*z^i and h*x*h^-1 = x*z^j;
  od; od;
  if not ok then Bad("INN", p); fi;
  Print("PRIME ", p, ": |G| = ", Size(G), ", checked\n");
end;

for p in primes do CheckPrime(p); od;
Print("FAILURES ", bad, "\n");
Print("FINAL\n");
QUIT;
