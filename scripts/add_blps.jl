using Dates
using LibGit2
using PeriodicTable
using SHA
using TOML
include("common.jl")

const BLPS_REPO_URL = "https://github.com/PrincetonUniversity/BLPSLibrary.git"
const BLPS_COMMIT = "b3406622cd129478002ef16e53044e175321ad71"

function blps_source_files(functional, lithium_variant="")
    source_directory = functional == "lda" ? "LDA/real" : "GGA/real"
    suffix = functional == "lda" ? "lda.lps" : "gga.psp"
    sources = Dict{String,String}()
    for element in ["Mg", "Al", "Si", "P", "Ga", "As", "In", "Sb"]
        filename = "$(lowercase(element)).$suffix"
        sources[element] = joinpath(source_directory, filename)
    end
    lithium_filename = functional == "lda" ? "li.lda.lps" : "li.gga.psp.$(lithium_variant)"
    sources["Li"] = joinpath(source_directory, lithium_filename)
    return sources
end

function make_blps_meta(functional, extra)
    Dict(
        "collection" => "blps",
        "type" => "nc",
        "relativistic" => "nr",
        "functional" => functional,
        "version" => "1.0",
        "program" => "blps",
        "extra" => [extra],
        "extension" => "psp8",
        "license" => "CC BY-ND 4.0",
    )
end

function write_blps_notice(outputfolder, meta)
    notice = """
    # Redistribution notice
    The PSP8 files in `$(artifact_name(meta))` are copies of the real-space radial
    potentials in PrincetonUniversity/BLPSLibrary developed in the group of Emily A. Carter.
    Original filenames and SHA-256 checksums are recorded in the element TOML files.
    The BLPS files are licensed under Creative Commons Attribution-NoDerivatives 4.0
    International, which is included as a `LICENSE.md`. 
    """
    write(joinpath(outputfolder, "NOTICE.md"), notice)
end

function download_blps(meta, sources, pseudopath, upstream_root)
    pseudofolder = artifact_name(meta)
    check_valid_meta(meta, pseudofolder)
    outputfolder = joinpath(pseudopath, pseudofolder)
    @assert !isdir(outputfolder)  # Maybe we should add some update mechanism later

    @assert length(sources) == 9
    @assert all(source -> isfile(joinpath(upstream_root, source)), values(sources))

    @info "Extracting data to $outputfolder"
    mkdir(outputfolder)
    cp(joinpath(upstream_root, "LICENSE.md"), joinpath(outputfolder, "LICENSE.md"))
    write_blps_notice(outputfolder, meta)
    for element in keys(sources)
        source_relative = sources[element]
        source_path = joinpath(upstream_root, source_relative)
        output_path = joinpath(outputfolder, "$(element).psp8")
        cp(source_path, output_path)

        elementmeta = Dict(
            "blps_filename" => source_relative,
            "blps_sha256" => bytes2hex(open(sha256, source_path)),
        )
        open(io -> TOML.print(io, elementmeta), joinpath(outputfolder, "$(element).toml"), "w")
    end

    open(joinpath(outputfolder, "meta.toml"), "w") do io
        d = copy(meta)
        d["extracted_on"] = string(Dates.now())
        TOML.print(io, d)
    end
end

function main(pseudopath)
    mkpath(pseudopath)
    specifications = [
        ("lda", "canonical", ""),
        ("pbe", "li1", "1"),
        ("pbe", "li2", "2"),
    ]
    families = map(specifications) do (functional, extra, lithium_variant)
        sources = blps_source_files(functional, lithium_variant)
        meta = make_blps_meta(functional, extra)
        return (; meta, sources)
    end

    mktempdir() do directory
        @info "Downloading Princeton BLPS library at $BLPS_COMMIT"
        repo = LibGit2.clone(BLPS_REPO_URL, directory)
        LibGit2.checkout!(repo, BLPS_COMMIT)

        available_sources = [joinpath(upstream_directory, filename)
                             for upstream_directory in ("LDA/real", "GGA/real")
                             for filename in readdir(joinpath(directory, upstream_directory))]
        expected_sources = sort(unique(reduce(
            vcat, [collect(values(family.sources)) for family in families]
        )))
        @assert sort(available_sources) == expected_sources

        for (; meta, sources) in families
            download_blps(meta, sources, pseudopath, directory)
        end
    end
end

(abspath(PROGRAM_FILE) == @__FILE__) && main(ARGS[1])
