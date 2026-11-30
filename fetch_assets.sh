#!/bin/sh
# One-off: copy the photo and preprint PDFs off wordpress.com into this repo.
# Run from the repo root: sh fetch_assets.sh

set -eu                                   # stop on errors and unset variables

mkdir -p files img                        # PDFs go to files/, the photo to img/

base="https://peterracz.wordpress.com/wp-content/uploads"   # common URL prefix

# list of uploads paths, one per line, fed to the loop below
while read -r path; do
    name=$(basename "$path")              # file name without the date folders
    case "$name" in                       # pick target folder by extension
        *.png) dir="img" ;;               # images
        *)     dir="files" ;;             # everything else (PDFs)
    esac
    if curl -sSfL -o "$dir/$name" "$base/$path"; then   # download, fail on HTTP errors
        echo "ok    $dir/$name"           # report success
    else
        echo "FAIL  $base/$path"          # report failure, keep going
    fi
done <<EOF
2014/08/brandstetter_racz_beckner_sandoval_hay_bartneck.pdf
2014/08/racz_operationalising.pdf
2014/08/racz_papp_hay_morphology.pdf
2014/08/racz_papp_pitch_chapter.pdf
2014/08/racz_pierrehumbert_hay_papp_emergence.pdf
2014/08/racz_salience_dissertation_final_draft.pdf
2014/08/racz_schepacz_s_paper_acta.pdf
2015/04/morphological-conformity_submitted.pdf
2017/02/gradient_maori_phonotactics_te_reo.pdf
2018/02/racz_acta_2018.pdf
2018/07/rrt_attractors_of_variation_camera_ready.pdf
2020/08/soskraczlangspeech.pdf
2023/06/possession-trance-covaries-with-measures-of-social-rigidity-in-the-ethnographic-atlas.pdf
2023/08/en2.png
2024/08/racz_language_2020.pdf
2024/12/cllt-2024-0021_proof_v1.1.pdf
2025/01/racz_rebrus_variation.pdf
2026/04/the-wiley-blackwell-companion-to-diachronic-and-h-istorical-linguistics-2026-racz-salience.pdf
2026/06/lingvan_proof_racz.pdf
EOF
