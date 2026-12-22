# Section 3: the configurations of Proposition 3.1 and Lemma 3.2 in the nonabelian p-groups G of the
# SmallGroups library with nmin <= |G| <= nmax.
#
# The script runs over all pairs (G, S) with Z(G) cyclic and S maximal among the normal elementary
# abelian subgroups of G. The centre is cyclic in both configurations. It prints
#   PAIR [n, i]     if (G, S) satisfies (H1), (H2), (H3) and (H5). By Step 6 of the proof of
#                   Proposition 3.1, (H1)-(H3) imply (H4), so (H4) needs no test. The paper
#                   says that there is no such pair in the orders of logs/.
#   LEMMA32 [n, i] |Q| = <q>, <m> subgroups S
#                   if m > 0 of the subgroups S satisfy the hypotheses of Lemma 3.2: |Z| = 2, Z <= S,
#                   D central in P and elementary abelian of order 4, S = kQ as a module, x^2 = z
#                   for every x in C \ S, and lifts of distinct nontrivial elements of D have
#                   commutator z. Expected: [8, 4], [32, 8] and [32, 50].
# The condition S = kQ is tested by |S| = 2^|Q|. Indeed S^P has dimension one, so S embeds in kQ.
#
# Optional variables: skip (list of orders to leave out); part and nparts (only the groups
# SmallGroup(n, i) with i = part mod nparts).
#
# Usage:  gap -q -c 'nmin:=1;; nmax:=125;;' gap/lib.g gap/section_3.g
if not IsBound(skip) then skip := []; fi;
if not IsBound(part) then part := 1; fi;
if not IsBound(nparts) then nparts := 1; fi;

# (H1), (H2), (H3) and (H5) for a pair (G, S) with cyclic centre Z. Then Z[p] <= S by maximality of S,
# and S^P = Z[p] has dimension one.
IsPairH := function(G, S, Z, C, p)
  return IsAbelian(C) and Size(C) > Size(S) and IsCyclic(C/S)                # (H1)
     and Size(Omega(C, p)) = Size(S)                                         # (H1), C[p] = S
     and IsSubset(Agemo(C, p), Z)                                            # (H2)
     and Size(S) >= p^2 and (p > 2 or Size(S) >= 8)                          # (H5)
     and DimH1(G, S) = 1;                                                    # (H3)
end;

IsLemma32 := function(G, S, Z, C)
  local z, T;
  if not (Size(Z) = 2 and IsSubset(S, Z) and Index(C, S) = 4 and IsElementaryAbelian(C/S)
          and IsSubset(S, CommutatorSubgroup(G, C)) and Size(S) = 2^Index(G, C)) then
    return false;
  fi;
  z := First(Elements(Z), x -> x <> One(G));
  T := Filtered(List(RightTransversal(C, S)), x -> not x in S);
  return ForAll(Elements(C), x -> x in S or x^2 = z)
     and ForAll(Combinations(T, 2), c -> Comm(c[1], c[2]) = z);
end;

pairs := []; excep := [];
CheckOrder := function(n)
  local p, ngroups, npairs, i, G, Z, m, q, S, C;
  p := Factors(n)[1]; ngroups := 0; npairs := 0;
  for i in IdsOfOrder(n, part, nparts) do
    G := SmallGroup(n, i);
    if IsAbelian(G) then continue; fi;
    ngroups := ngroups + 1; Z := Centre(G);
    if not IsCyclic(Z) then continue; fi;
    m := 0;
    for S in MaximalNormalElementaryAbelian(G) do
      npairs := npairs + 1; C := Centralizer(G, S);
      if IsPairH(G, S, Z, C, p) then Print("PAIR ", [n, i], "\n"); AddSet(pairs, [n, i]); fi;
      if p = 2 and IsLemma32(G, S, Z, C) then m := m + 1; q := Index(G, C); fi;
    od;
    if m > 0 then
      Print("LEMMA32 ", [n, i], " |Q| = ", q, ", ", m, " subgroups S\n"); AddSet(excep, [n, i]);
    fi;
  od;
  Print("ORDER ", n, ": ", ngroups, " nonabelian groups, ", npairs, " pairs (G, S) with cyclic centre\n");
end;

for n in PrimePowerOrders(nmin, nmax, skip) do CheckOrder(n); od;
Print("PAIRS ", pairs, "\n");
Print("LEMMA32 GROUPS ", excep, "\n");
Print("FINAL\n");
QUIT;
