# Common functions for the computations in
#   L. Gong, J. Chen, J. Wu, E. Cosme Llopez, "The noninner automorphism conjecture for finite p-groups".
# Load this file before any of the other scripts:  gap -q gap/lib.g gap/<script>.g
#
# Notation (as in the paper):
#   S   a normal elementary abelian subgroup of G (maximal among them, unless stated otherwise)
#   Z = Z(G),  P = G/S,  C = C_G(S),  D = C/S,  Q = G/C
#   an automorphism f of G is quadratic if [G,f,f] = 1 and cubic if [G,f,f,f] = 1

SizeScreen([200, 24]);  # avoids line breaks inside the output lines

# The orders p^m with nmin <= p^m <= nmax and m >= 3 (groups of order p and p^2 are abelian),
# without those in the list skip.
PrimePowerOrders := function(nmin, nmax, skip)
  return Filtered([nmin..nmax], n -> n > 1 and IsPrimePowerInt(n) and Length(Factors(n)) >= 3
                                     and not n in skip);
end;

# The ids i of the groups SmallGroup(n, i) with i = part mod nparts.
IdsOfOrder := function(n, part, nparts)
  return Filtered([1..NumberSmallGroups(n)], i -> (i - part) mod nparts = 0);
end;

# [H, f] = < h^-1 f(h) : h in H > for an f-invariant subgroup H. By the identity
# (xy)^-1 f(xy) = (x^-1 f(x))^y y^-1 f(y), it is the normal closure in H of the elements
# h^-1 f(h), where h runs over generators of H.
CommutatorWithAut := function(H, f)
  return NormalClosure(H, Subgroup(H, List(GeneratorsOfGroup(H), h -> h^-1 * Image(f, h))));
end;

# The least m with [G, f, ..., f] = 1 (m times f). It is finite if G is a p-group and f has
# order a power of p.
CommutatorDepth := function(G, f)
  local H, m;
  H := G; m := 0;
  while Size(H) > 1 do H := CommutatorWithAut(H, f); m := m + 1; od;
  return m;
end;

# The subgroups of G that are maximal among the normal elementary abelian subgroups.
MaximalNormalElementaryAbelian := function(G)
  local el;
  el := Filtered(NormalSubgroups(G), IsElementaryAbelian);
  return Filtered(el, N -> not ForAny(el, M -> Size(M) > Size(N) and IsSubset(M, N)));
end;

# dim H^1(G/S, S) for a normal elementary abelian subgroup S of G.
DimH1 := function(G, S)
  local oc;
  oc := OneCocycles(G, S);
  return Dimension(oc.oneCocycles) - Dimension(oc.oneCoboundaries);
end;
