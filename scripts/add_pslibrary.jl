using Dates
using Downloads
using MD5
using PseudoPotentialIO
using TOML
include("common.jl")

# Fetches the pslibrary (https://dalcorso.github.io/pslibrary/) pseudopotentials from the
# official Quantum ESPRESSO distribution site and generates the per-element toml files.
#
# The only curated input is the tables below: which pseudization variant to take per
# element (the variant recommended on the pslibrary page -- this is what the `default`
# extra tag refers to; pslibrary has no accuracy tiers) and the pinned md5 checksums of
# the corresponding files. Recommended cutoffs come from the `wfc_cutoff`/`rho_cutoff`
# fields of the UPF headers. To add an element, extend the tables and re-run.

UPF_BASE_URL = "https://pseudopotentials.quantum-espresso.org/upf_files"
PSL_VERSION  = "1.0.0"

VARIANTS   = Dict("Bi" => "dn", "Fe" => "spn", "Pt" => "n", "Si" => "n")
ELEMENTS   = Dict("sr" => ["Fe", "Si"], "fr" => ["Bi", "Fe", "Pt", "Si"])
GENERATORS = Dict("us" => "rrkjus", "paw" => "kjpaw")

# md5 checksums of the pslibrary 1.0.0 files as distributed on
# pseudopotentials.quantum-espresso.org (pinned 2026-07-27).
MD5SUMS = Dict(
    "Fe.pbe-spn-rrkjus_psl.1.0.0.UPF"     => "72ea77fed8e64ab3a2ccf2804dfc1862",
    "Si.pbe-n-rrkjus_psl.1.0.0.UPF"       => "fa25574f73a70a4139f2adfbefec430c",
    "Fe.pbe-spn-kjpaw_psl.1.0.0.UPF"      => "fc81f059e5c5069939230b1155715ae8",
    "Si.pbe-n-kjpaw_psl.1.0.0.UPF"        => "c39c59da582df4a0d9f10159256ea34e",
    "Bi.rel-pbe-dn-rrkjus_psl.1.0.0.UPF"  => "0357e51b97995f252f8888940afc4c39",
    "Fe.rel-pbe-spn-rrkjus_psl.1.0.0.UPF" => "57a7fd110a1ff89f983a32c1f102ac5d",
    "Pt.rel-pbe-n-rrkjus_psl.1.0.0.UPF"   => "a47c136205c86157344a88ff5654cde3",
    "Si.rel-pbe-n-rrkjus_psl.1.0.0.UPF"   => "77c3404950e73786a2b09eb956f0773b",
    "Bi.rel-pbe-dn-kjpaw_psl.1.0.0.UPF"   => "a2fd874d7f712db44af558c1e47d3b28",
    "Fe.rel-pbe-spn-kjpaw_psl.1.0.0.UPF"  => "35347985ef08859638de3692e9baaf78",
    "Pt.rel-pbe-n-kjpaw_psl.1.0.0.UPF"    => "0dcc0e6bd842dd014541fe5e1bebba10",
    "Si.rel-pbe-n-kjpaw_psl.1.0.0.UPF"    => "d74f6caf6830ea4c2076867160cab1b0",
)

function original_filename(element, type, relativistic)
    rel_prefix = relativistic == "fr" ? "rel-" : ""
    "$(element).$(rel_prefix)pbe-$(VARIANTS[element])-$(GENERATORS[type])_psl.$(PSL_VERSION).UPF"
end

function add_element(element, type, relativistic, outputfolder)
    original = original_filename(element, type, relativistic)
    target   = joinpath(outputfolder, element * ".upf")
    @info "Downloading $original"
    Downloads.download(joinpath(UPF_BASE_URL, original), target)

    md5sum = bytes2hex(open(md5, target))
    if md5sum != MD5SUMS[original]
        error("md5 mismatch for $original: expected $(MD5SUMS[original]), got $md5sum")
    end

    elementmeta = Dict{String,Any}(
        "pslibrary_filename" => original,
        "pslibrary_md5"      => md5sum,
        "Ecut"               => -1,   # = unknown
        "supersampling"      => 2.0,
    )
    # Recommended cutoffs from the UPF header; wfc_cutoff/rho_cutoff are in Ry,
    # Ecut is stored in Hartree.
    header = load_psp_file(target).header
    if !isnothing(header.wfc_cutoff) && header.wfc_cutoff > 0
        elementmeta["Ecut"] = header.wfc_cutoff / 2
        if !isnothing(header.rho_cutoff) && header.rho_cutoff > 0
            elementmeta["supersampling"] = sqrt(header.rho_cutoff / header.wfc_cutoff)
        end
    end
    open(io -> TOML.print(io, elementmeta), joinpath(outputfolder, element * ".toml"), "w")
end

function make_meta(type, relativistic)
    Dict(
        "collection"   => "pslibrary",
        "type"         => type,
        "relativistic" => relativistic,
        "functional"   => "pbe",
        "version"      => PSL_VERSION,
        "program"      => "ld1.x",
        "extra"        => ["default"],
        "extension"    => "upf",
        "license"      => "GPL-2.0-or-later",
        "source"       => "https://dalcorso.github.io/pslibrary/",
    )
end

function main(pseudopath)
    mkpath(pseudopath)
    for type in ("us", "paw"), relativistic in ("sr", "fr")
        meta = make_meta(type, relativistic)
        outputfolder = joinpath(pseudopath, artifact_name(meta))
        @assert !isdir(outputfolder)  # Maybe we should add some update mechanism later
        mkdir(outputfolder)

        for element in ELEMENTS[relativistic]
            add_element(element, type, relativistic, outputfolder)
        end

        meta["extracted_on"] = string(Dates.now())
        open(io -> TOML.print(io, meta), joinpath(outputfolder, "meta.toml"), "w")
    end
end

(abspath(PROGRAM_FILE) == @__FILE__) && main(ARGS[1])
