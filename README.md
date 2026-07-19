# PseudoLibrary

Collected pseudopotential files for use as Julia artifacts.

The data in this repository are provided in a convenient fashion
via the [PseudoPotentialData](https://github.com/JuliaMolSim/PseudoPotentialData.jl)
package. Julia users, which want to use pseudopotentials in a calculation
will likely find it more useful to directly employ
[PseudoPotentialData](https://github.com/JuliaMolSim/PseudoPotentialData.jl).
An example showing these pseudopotentials in action with a DFT calculation
(using [DFTK.jl](https://dftk.org)) is given
in the [DFTK documentation](https://docs.dftk.org/stable/examples/pseudopotentials/).

*Note:* This branch is a relatively recent (Dec 2024) rewrite and does not yet contain
all pseudopotentials, which were ones made available here.
For an older version of the library offering a larger set of pseudopotentials,
see the [main branch](https://github.com/JuliaMolSim/PseudoLibrary/tree/main/).


## Available pseudopotentials

The currently available pseudopotential collections can be found in [the pseudos subfolder](/pseudos).
Each collection name starts with a prefix for the pseudopotential family, including quantifiers
such as `sr` (scalar relativistic) or `fr` (full relativistic). Next comes the XC functional
for which the pseudo was constructed (e.g. `pbe`, `lda`, `pbesol`), potentially followed
a version indication, the generating code and some details on the promised accuracy
(stringent, standard, loose).
The name closes in the file format in which the pseudos are stored (e.g. `upf`, `gth`, `psp8`),
which is also the extension used for all file names.

The list of available pseudo families
with links to further resources and the appropriate references:

### [PseudoDojo](http://www.pseudo-dojo.org) (prefixed dojo)

Norm-conserving pseudopotentials for multiple functionals and accuracy levels.
Some potentials are available for relativistic calculations.
Ecut recommendations are taken from the pseudo-dojo protocol.

```
M.J. van Setten, M. Giantomassi, E. Bousquet, M.J. Verstraete, D.R. Hamann, X. Gonze, G.-M. Rignanese,
The PseudoDojo: Training and grading a 85 element optimized norm-conserving pseudopotential table,
Computer Physics Communications,
Volume 226,
2018,
https://doi.org/10.1016/j.cpc.2018.01.012.
```

**Script.** The pseudodojo pseudopotentials have been added by running the script
```sh
julia --project=scripts scripts/add_pseudodojo.jl pseudos
```

**Collection-specific metadata.** Contains the following element-specific metadata:
* `cutoffs_normal`, `cutoffs_high`, `cutoffs_low`: Respective recommended cutoffs by PseudoDojo
* `rcut`: Recommended radial cutoff when integrating numeric pseudopotentials (in Bohrs).
   Equal to `5.99` for each element (the ABINIT hard-coded value, with respect
   to which PseudoDojo is developed and tested). This may be refined in future
   versions of the library.

**Deviations from upstream.** The pseudopotential files identified by
`dojo.nc.sr.pbe.v0_5.standard.upf` of the elements Bi, Pb, Po, Rn, Te, Tl are corrupted due
to a bug in ONCVPSP, which could not be easily fixed on the pseudodojo website itself.
We therefore fixed this bug locally in this library and make the correct files available as
`dojo.nc.sr.pbe.v0_5_1-fix.standard.upf`. Apart from the bugfix, this family is identical to
`dojo.nc.sr.pbe.v0_5.standard.upf`; we recommend you use
`dojo.nc.sr.pbe.v0_5_1-fix.standard.upf` in your calculations.

### [SG15 ONCV potentials](http://www.quantum-simulation.org/potentials/sg15_oncv/index.htm) (prefixed sg15)

Systematically obtained norm-conserving pseudopotentials for PBE.
Some potentials are available for relativistic calculations.

```
M. Schlipf, F. Gygi,
Optimization algorithm for the generation of ONCV pseudopotentials,
Computer Physics Communications,
Volume 196,
2015,
https://doi.org/10.1016/j.cpc.2015.05.011.
```

```
P. Scherpelz, M. Govoni, I. Hamada, G. Galli,
Implementation and Validation of Fully Relativistic GW Calculations: Spin-Orbit Coupling in Molecules, Nanocrystals, and Solids,
Journal of Chemical Theory and Computation,
Volume 12,
2016,
https://doi.org/10.1021/acs.jctc.6b00114
```

**Script.** The sg15 pseudopotentials have been added by running the script
```sh
julia --project=scripts scripts/add_sg15.jl pseudos
```
The script downloads the latest tarball (sg15_oncv_upf_2020-02-06.tar.gz) and splits
the files into the versions 1.0, 1.1 and 1.2 of the family.

**Collection-specific metadata.** Contains the following element-specific metadata:
* `sg15_filename`: Original filename of this pseudopotential file in the SG15 tarball.
* `rcut`: Recommended radial cutoff when integrating numeric pseudopotentials (in Bohrs).
   Equal to `10` for each element (the QuantumESPRESSO hard-coded value, with
   respect to which SG15 potentials have been developed and tested). This may
   be refined in future versions of the library.


### [CP2K GTH-type potentials](https://github.com/cp2k/cp2k-data/tree/master/potentials/Goedecker) (prefixed cp2k)

Analytic norm-conserving pseudopotentials.

```
C. Hartwigsen, S. Goedecker, J. Hutter,
Relativistic separable dual-space Gaussian pseudopotentials from H to Rn,
Physical Review B,
Volume 58,
1998,
https://doi.org/10.1103/PhysRevB.58.3641
```

```
S. Goedecker, M. Teter, J. Hutter,
Separable dual-space Gaussian pseudopotentials,
Physical Review B,
Volume 54,
1996,
https://doi.org/10.1103/PhysRevB.54.1703
```

**Script.** The cp2k pseudopotentials have been added by running the script
```sh
julia --project=scripts scripts/add_cp2k.jl pseudos
```
In running the script we categorised the pseudopotential files
into *smallcore*, *semicore* and *largecore*. The mapping from the original filenames
[used upstream](https://github.com/cp2k/cp2k-data/tree/master/potentials/Goedecker/cp2k)
is available in
[pseudos/cp2k.nc.sr.lda.v0_1.md](pseudos/cp2k.nc.sr.lda.v0_1.md)
and
[pseudos/cp2k.nc.sr.pbe.v0_1.md](pseudos/cp2k.nc.sr.pbe.v0_1.md).

**Collection-specific metadata.** Contains the following element-specific metadata:
* `n_valence_electrons`: Number of valence electrons
* `cp2k_filename`: The original file name used in the CP2K pseudopotential data repository.

### [SSSP pseudopotentials](https://materialscloud.org/discover/sssp) (prefixed sssp)

A mix of norm-conserving, ultrasoft, and PAW pseudopotentials.

```
G. Prandini, A. Marrazzo, I. E. Castelli, N. Mounet, N. Marzari,
Precision and efficiency in solid-state pseudopotential calculations,
npj Computational Materials,
Volume 4,
2018,
https://doi.org/10.1038/s41524-018-0127-2
```

**Script.** The SSSP pseudopotentials have been added by running the script
```sh
julia --project=scripts scripts/add_sssp.jl pseudos
```

**Collection-specific metadata.** Contains the following element-specific metadata:
* `sssp_md5`: The md5 hash of the pseudopotential file.
* `sssp_pseudopotential`: Original collection from which the pseudopotential was taken.
* `sssp_filename`: Original filename in the source family and consequently the SSSP.

### [SPMS potentials](https://github.com/SPARC-X/SPMS-psps) (prefixed spms)

Norm-conserving potentials for PBE obtained by an evolutionary Pareto optimization.

```
M. F. Shojaei, J. E. Pask, A. J. Medford, P, Suryanarayana,
Soft and transferable pseudopotentials from multi-objective optimization,
Computer Physics Communications,
Volume 283,
2023,
https://doi.org/10.1016/j.cpc.2022.108594
```

**Script.** The SPMS pseudopotentials have been added by running the script
```sh
julia --project=scripts scripts/add_spms.jl pseudos
```
The script clones the latest commit of the `SPMS-psps` repository for v1.0 as of April 2026 and retrieves the recommeded `Ecut`s from the copyright/info block written at the top of UPF and bottom of PSP8 files.

**Collection-specific metadata.**
Contains the following element-specific metadata:
* `cutoffs_low`, `cutoffs_high`: 10^{-3} and 10^{-4} Ha/atom (ONCVPSP) recommended cutoffs by SPMS. The default (i.e. `Ecut` value) corresponds to `high`.
* `rcut`: Recommended radial cutoff when integrating numeric pseudopotentials (in Bohrs).
   Equal to `5.99` for each element (the PseudoDojo/PSP8 value, with respect
   to which SPMS was developed).

### [pslibrary ultrasoft and PAW potentials](https://dalcorso.github.io/pslibrary/) (prefixed pslibrary)

Ultrasoft (`rrkjus`) and PAW (`kjpaw`) pseudopotentials generated with the `ld1.x`
atomic code, in scalar-relativistic and fully-relativistic (spin-orbit) flavours.
The files are taken unmodified from the official Quantum ESPRESSO distribution site
(https://pseudopotentials.quantum-espresso.org) and are licensed GPL-2.0-or-later
like the rest of the Quantum ESPRESSO ecosystem.

```
A. Dal Corso,
Pseudopotentials periodic table: From H to Pu,
Computational Materials Science,
Volume 95,
2014,
https://doi.org/10.1016/j.commatsci.2014.07.043
```

Currently only a subset of elements is included (Fe, Si in the scalar-relativistic
families; Bi, Fe, Pt, Si in the fully-relativistic ones); further elements can be
added incrementally as described below. The `default` extra tag means the variant
recommended on the pslibrary page for each element (pslibrary offers no accuracy
tiers) — e.g. the `spn` semicore variant for Fe and the `n` variant for Si.

**Script.** The pslibrary pseudopotentials have been added by running the script
```sh
julia --project=scripts scripts/add_pslibrary.jl pseudos
```
The script holds the per-element variant selection and pinned md5 checksums,
downloads exactly those files from the official Quantum ESPRESSO distribution
site, and derives the recommended cutoffs from the `wfc_cutoff`/`rho_cutoff`
fields of the UPF headers. To add an element, extend the tables at the top of
the script and re-run.

**Collection-specific metadata.** Contains the following element-specific metadata:
* `pslibrary_filename`: Original filename in the pslibrary/Quantum ESPRESSO distribution.
* `pslibrary_md5`: The md5 hash of the pseudopotential file.

## Structure of the Artifact.toml
Next to the usual entries to make the `Artifact.toml` useful to download
peudopotential information as a lazy artifact (using `LazyArtifacts`)
the `Artifact.toml` contains a rich set of metadata for each pseudopotential
family in form of a dictionary with the following keys:

- All keys of the `meta.toml` of the pseudopotential family as discussed below
  (e.g. `collection`, `relativistic`, `version`, `functional`, ...)
- `pseudolibrary_version`: The release version of `PseudoLibrary`

## Structure of the tarballs
- For each element a `element.extension` file (e.g. `Si.upf` or `Al.xml`)
- Optionally, of each element an `element.toml` file as described below,
  which typically contains additional per-element information such as
  `Ecut`, `supersampling`, `n_valence` etc.

## Maintenance tasks
### Adding a new pseudo family
- Add a folder with the pseudopotential files named as `element.extension`
  (e.g. `Si.upf` or `Al.xml`)
- Add a file `meta.toml` into the folder. This file should represent a dictionary
  with the following keys:
  * `collection`: The larger pseudopotential collection (e.g. `dojo` for pseudodojo)
  * `relativistic`: The model of relativistic effects used (e.g. `nr, `sr` or `fr`)
  * `version`: The version of this collection of pseudopotentials (e.g. `version`)
  * `type`: Pseudopotential type, such as `nc`, `paw`, `us` or `mixed`.
  * `functional` such as `lda`, `pbe`, `pbesol`
  * `extension`: The file extension of all files
  * `program`: Code used to generate the pseudopotentials
  * `extra`: List of some extra identifiers (e.g. `semicore` or `standard`)
- For each element you can add an `element.toml` file with additional metadata
  about this pseudopotential. Collection-specific fields are explained
  above in the *Available pseudopotentials* section. Common fields
  available for most pseudopotential collections include:
  * `Ecut`: A recommended kinetic energy cutoff value for the wavefunction
    to be employed with this pseudopotential.
    Note, that some libraries set this to `-1` to indicate *unknown*.
  * `supersamping`: A recommended supersampling to employ to make up the
    FFT grid used for densities and potentials. Many codes use the concept
    of a *density cutoff* instead of supersampling.
    The formula to convert between the two conventions is
    `Ecut_density = supersampling * supersampling * Ecut`, i.e. the square
    of the supersampling factor times the `Ecut` value above gives the
    density cutoff.

Note, that for most already existing
pseudopotential collections scripts have been employed to simplify the addition
of new families. These are indicated in the *Available Pseudopotentials*
section above.

### Releasing a new version
- Update the `LIBRARY_VERSION` variable in `scripts/make_artifacts.jl`
- Make a tag of the form `v0.0.0` and push the tag
- The CI will effectively call
  ```sh
  julia --project=scripts scripts/make_artifact.jl pseudos output
  ```
  to assemble a `Artifact.toml` and pack
  respective tarballs, which will then be made available as assets to this new release.
- Update the `Artifact.toml` in [PseudoPotentialData](https://github.com/JuliaMolSim/PseudoPotentialData.jl)
  and release a new version over there.
