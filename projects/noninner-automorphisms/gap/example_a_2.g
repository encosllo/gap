# Example A.2: a two-generator extension E of the quaternion group.
#
# In C_8^2 : <t>, where t interchanges the coordinates, a = (1,-1), b = (0,2)t, E = <a, b>,
# V = <(4,0), (0,4)> and U = <(4,4)>.
# Checked statements (a line "FAIL <tag>" is printed for every failure):
#   [E]   |E| = 32, V is normal in E, elementary abelian of order 4, and P = E/V is isomorphic to Q_8.
#   [H1]  dim V^P = 1 and dim H^1(P/N, V) = dim H^1(P, V) = 1, where N = Z(P) acts trivially on V.
#   [D]   d(E) = d(E/U) = d(P) = 2. Hence dim H^1(E/U, U) = dim H^1(P, U) = 2.
#
# Usage:  gap -q gap/lib.g gap/example_a_2.g

bad := [];
Check := function(tag, ok)
  if not ok then Add(bad, tag); Print("FAIL ", tag, "\n"); fi;
end;
NumberGens := H -> Length(AbelianInvariants(H / FrattiniSubgroup(H)));

x := (1,2,3,4,5,6,7,8); y := (9,10,11,12,13,14,15,16);
t := Product([1..8], i -> (i, i+8));
a := x*y^-1; b := y^2*t;
ext := Group(a, b); V := Subgroup(ext, [x^4, y^4]); U := Subgroup(ext, [x^4*y^4]);
Check("E", Size(ext) = 32 and IsNormal(ext, V) and Size(V) = 4 and IsElementaryAbelian(V)
           and IdGroup(ext/V) = [8, 4]);

# The module V for P and for P/N, given by the matrices of a and b in the basis (4,0), (0,4).
# A cocycle is determined by its values v, w at a, b, and a pair (v, w) defines a cocycle if and only if the
# affine maps with linear parts a, b and translations v, w satisfy the relations of the group.
# If there are 2^c such pairs, then dim H^1 = c - (dim V - dim V^H).
one := IdentityMat(2, GF(2)); swap := [[0,1],[1,0]] * Z(2)^0;
Lift := function(v, m)  # affine map w -> w m + v as a 3 x 3 matrix
  return [ Concatenation(m[1], [0*Z(2)]), Concatenation(m[2], [0*Z(2)]), Concatenation(v, [Z(2)^0]) ];
end;
DimH1V := function(rels)
  local cnt, v, w, A, B, fixed;
  cnt := 0;
  for v in GF(2)^2 do for w in GF(2)^2 do
    A := Lift(v, one); B := Lift(w, swap);
    if ForAll(rels, r -> IsOne(r(A, B))) then cnt := cnt + 1; fi;
  od; od;
  fixed := 2 - RankMat(swap - one);
  return LogInt(cnt, 2) - (2 - fixed);
end;
h1P := DimH1V([ function(A, B) return A^4; end, function(A, B) return A^2*B^-2; end,
                function(A, B) return B^-1*A*B*A; end ]);                       # P = Q_8
h1PN := DimH1V([ function(A, B) return A^2; end, function(A, B) return B^2; end,
                 function(A, B) return Comm(A, B); end ]);                      # P/N = C_2^2
Check("H1", ForAll([x^4, y^4], v -> v^a = v) and (x^4)^b = y^4 and (y^4)^b = x^4
            and Size(Centralizer(V, ext)) = 2 and h1P = 1 and h1PN = 1);
ranks := [NumberGens(ext), NumberGens(ext/U), NumberGens(ext/V)];
Check("D", ranks = [2, 2, 2]);
Print("|E| = ", Size(ext), ", E/V = ", IdGroup(ext/V), ", dim H^1(P,V) = ", h1P, ", dim H^1(P/N,V) = ",
      h1PN, ", [d(E), d(E/U), d(E/V)] = ", ranks, "\n");
Print("FAILURES ", bad, "\n");
Print("FINAL\n");
QUIT;
