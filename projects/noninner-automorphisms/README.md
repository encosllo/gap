# GAP code for "The noninner automorphism conjecture for finite p-groups"

This directory contains the [GAP](https://www.gap-system.org) programs used for the computations
reported in

> L. Gong, J. Chen, J. Wu and E. Cosme Llópez, *The noninner automorphism conjecture for finite $p$-groups*.

together with the output of the runs (`logs/`). The computations are finite checks. The proofs in the paper
do not depend on them.

Notation follows the paper: $S$ is a normal elementary abelian subgroup of a finite $p$-group $G$, maximal
among them unless stated otherwise, $Z=Z(G)$, $P=G/S$, $C=C_G(S)$, $D=C/S$ and $Q=G/C$. Properties (H1)–(H5)
of the pair $(G,S)$ are those of Section 3. An automorphism $\alpha$ is quadratic if $[G,\alpha,\alpha]=1$ and
cubic if $[G,\alpha,\alpha,\alpha]=1$. Theorem and section numbers refer to the revised version of the paper.

## Requirements

GAP 4.16 or later, with the SmallGroups library (included in the standard GAP distribution).
The runs in `logs/` were made with GAP 4.16.1. The shell script needs `bash` and `xargs`. All commands
are run from this directory (`projects/noninner-automorphisms/`).

## Files

| File | Contents |
|---|---|
| `gap/lib.g` | Common functions: the commutator depth of an automorphism (`CommutatorDepth`), the maximal normal elementary abelian subgroups, and $\dim H^1(G/S,S)$ (`DimH1`). Must be loaded before the other scripts. |
| `gap/theorems.g` | Theorems A and B for the nonabelian $p$-groups of a range of orders. It also lists the groups without a quadratic noninner automorphism of order $p$. |
| `gap/section_3.g` | Section 3: search for pairs $(G,S)$ with (H1), (H2), (H3) and (H5), and for the configuration of Lemma 3.2. |
| `gap/proposition_7_2.g` | Proposition 7.2: the ordinary lifts for odd $p$, under the weaker hypotheses that its proof uses. |
| `gap/remark_7_4.g` | Remark 7.4 and Example 4.4, for the primes in the list `primes`. |
| `gap/example_a_2.g` | Example A.2: the extension of order 32 of the quaternion group. |
| `run_checks.sh` | Reproduces all the files in `logs/`. |
| `logs/` | Output of the runs. `logs/run_*.txt` records the machine, the software and the duration of each job of each run. |

## Usage

The first three scripts after `lib.g` read the range of orders from `nmin` and `nmax`. The optional variables
`skip`, `part` and `nparts` leave out orders and split a computation among several processes; see the header
of each script. For example:

```
gap -q -c 'nmin:=1;; nmax:=125;;' gap/lib.g gap/theorems.g
gap -q -c 'primes:=[13];;' gap/lib.g gap/remark_7_4.g
gap -q gap/lib.g gap/example_a_2.g
```

To reproduce all the logs (4 parallel processes, about 2 minutes):

```
./run_checks.sh
```

Output lines:
- `FAIL <tag> ...` for every failure of a statement (there are none). The tags are explained in the header of each
  script, and a line `FAILURES` before `FINAL` collects them.
- `theorems.g`: `CUBIC [n, i]` for every group without a quadratic noninner automorphism of order $p$.
- `section_3.g`: `PAIR [n, i]` for every pair with (H1), (H2), (H3) and (H5) (there are none), and `LEMMA32 [n, i] ...`
  for every group with the configuration of Lemma 3.2.
- `ORDER n: ...` gives the totals for each order. Every run ends with a line `FINAL`.

## Results

- **Theorems A and B** (`theorems.g`): no failures in the 397 nonabelian groups of orders $2^3$–$2^6$, $3^3$–$3^5$,
  $5^3$, $5^4$ and $7^3$. Exactly four of them have no quadratic noninner automorphism of order $p$:
  `SmallGroup(8,3)` $=D_8$, `SmallGroup(8,4)` $=Q_8$, `SmallGroup(32,8)` and `SmallGroup(32,50)`. In these groups there
  is a cubic one.
- **Section 3** (`section_3.g`): no pair $(G,S)$ satisfies (H1), (H2), (H3) and (H5) in the orders above and in $2^7$,
  $3^6$ and $5^5$. The configuration of Lemma 3.2 occurs exactly in `SmallGroup(8,4)` $=Q_8$, `SmallGroup(32,8)` and
  `SmallGroup(32,50)`.
- **Proposition 7.2** (`proposition_7_2.g`): no failures for 24 lifts in 4 configurations of order $3^5$ and 1536 lifts
  in 96 configurations of order $3^6$. The lifts are counted modulo conjugation by elements of $S$.
- **Remark 7.4 and Example 4.4** (`remark_7_4.g`): all claims verified for $p=3,5,7,11$.
- **Example A.2** (`example_a_2.g`): all claims verified.

## License

The code (all `.g` and `.sh` files) is released under the MIT License (see `LICENSE`).
The output of the computations in `logs/` is released under the Creative Commons Attribution 4.0
International License (CC BY 4.0; see `logs/LICENSE`).

## How to cite

Please cite the article above. Citation metadata for this code are in `CITATION.cff`.
