#!/usr/bin/env nu

def main [
    input?: string
] {
    let script_dir = ($env.CURRENT_FILE | path dirname)
    let repo_root  = ($script_dir | path dirname)
    let pres_dir   = ($repo_root | path join "presentation")
    let html_dir   = ($pres_dir | path join "svg" "html")
    let gen_dir    = ($pres_dir | path join "svg" "gen")

    if not ($html_dir | path exists) {
        error make { msg: $"mkSvg: missing directory ($html_dir)" }
    }
    if not ($gen_dir | path exists) {
        mkdir $gen_dir
    }

    let files = if ($input | is-empty) {
        ls $html_dir
        | where type == "file"
        | where name =~ '\.html$'
        | get name
    } else {
        let abs = ($input | path expand)
        if not ($abs | path exists) {
            error make { msg: $"mkSvg: missing file ($abs)" }
        }
        [$abs]
    }

    if ($files | is-empty) {
        error make { msg: "mkSvg: no .html files to process" }
    }

    for file in $files {
        let stem   = ($file | path parse | get stem)
        let output = ($gen_dir | path join $"($stem).svg")

        print $"mkSvg: ($file) -> ($output)"

        let result = (open --raw $file | pup 'svg' | complete)
        if $result.exit_code != 0 {
            print --stderr $"mkSvg: pup failed on ($file): ($result.stderr)"
            continue
        }

        let raw_svg = $result.stdout
        if ($raw_svg | str trim | is-empty) {
            print --stderr $"mkSvg: warning: no <svg> element found in ($file)"
            continue
        }

        let final_svg = if ($raw_svg | str contains 'xmlns="http://www.w3.org/2000/svg"') {
            $raw_svg
        } else {
            $raw_svg | str replace '<svg' '<svg xmlns="http://www.w3.org/2000/svg"'
        }

        $final_svg | save --force $output
        print $"mkSvg: wrote ($output)"
    }
}
