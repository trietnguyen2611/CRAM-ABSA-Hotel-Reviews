#!/usr/bin/env bash
set -euo pipefail

PAPER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${PAPER_DIR}"

MODE="default"
TEX_FILE="sn-article.tex"

case "${1:-}" in
    --clean)
        MODE="clean"
        ;;
    --package-crc)
        MODE="package-crc"
        ;;
    "")
        ;;
    *)
        TEX_FILE="${1}"
        ;;
esac

JOB_NAME="${TEX_FILE%.tex}"

REQUIRED_FIGS=(
    "chart_img/411_research_pipeline.png"
    "chart_img/412_model_architecture.png"
    "chart_img/43_aspect_frequency_distribution.png"
    "chart_img/44_aspect_sentiment_breakdown.png"
    "chart_img/49_cross_aspect_span_overlap.png"
    "chart_img/45_rationale_length_by_aspect.png"
    "chart_img/413_benchmark_comparison.png"
)

cleanup_aux() {
    rm -f \
        "${JOB_NAME}.aux" \
        "${JOB_NAME}.bbl" \
        "${JOB_NAME}.blg" \
        "${JOB_NAME}.bcf" \
        "${JOB_NAME}.run.xml" \
        "${JOB_NAME}.log" \
        "${JOB_NAME}.out" \
        "${JOB_NAME}.toc" \
        "${JOB_NAME}.lof" \
        "${JOB_NAME}.lot" \
        "${JOB_NAME}.fls" \
        "${JOB_NAME}.fdb_latexmk" \
        "${JOB_NAME}.synctex.gz" \
        "${JOB_NAME}.synctex(busy)" \
        "${JOB_NAME}.nav" \
        "${JOB_NAME}.snm" \
        "${JOB_NAME}.vrb" \
        "${JOB_NAME}.xdv" \
        "${JOB_NAME}.spl" \
        "${JOB_NAME}.brf" \
        "${JOB_NAME}.idx" \
        "${JOB_NAME}.ilg" \
        "${JOB_NAME}.ind" \
        "${JOB_NAME}.acn" \
        "${JOB_NAME}.acr" \
        "${JOB_NAME}.alg" \
        "${JOB_NAME}.glg" \
        "${JOB_NAME}.glo" \
        "${JOB_NAME}.gls" \
        "${JOB_NAME}.ist" \
        texput.log
}

if [[ "${MODE}" == "clean" ]]; then
    JOB_NAME="sn-article"
    cleanup_aux
    rm -f "${PAPER_DIR}"/*.aux
    echo "Cleaned auxiliary LaTeX files in: ${PAPER_DIR}"
    exit 0
fi

if [[ ! -f "${TEX_FILE}" ]]; then
    echo "ERROR: LaTeX source file not found: ${PAPER_DIR}/${TEX_FILE}"
    exit 1
fi

export PATH="/Library/TeX/texbin:/opt/homebrew/bin:/usr/local/bin:${PATH}"

if ! command -v pdflatex >/dev/null 2>&1; then
    echo "ERROR: pdflatex not found in PATH."
    exit 1
fi

echo "Compiling ${PAPER_DIR}/${TEX_FILE} ..."
echo "  -> Pass 1/3: pdflatex"
pdflatex -interaction=nonstopmode -halt-on-error "${TEX_FILE}" >/dev/null

if grep -q "\\\\bibdata" "${JOB_NAME}.aux" 2>/dev/null && ! grep -q "\\\\begin{thebibliography}" "${TEX_FILE}"; then
    if command -v bibtex >/dev/null 2>&1; then
        echo "  -> Running bibtex"
        bibtex "${JOB_NAME}" >/dev/null
    fi
fi

echo "  -> Pass 2/3: pdflatex"
pdflatex -interaction=nonstopmode -halt-on-error "${TEX_FILE}" >/dev/null

echo "  -> Pass 3/3: pdflatex"
pdflatex -interaction=nonstopmode -halt-on-error "${TEX_FILE}" >/dev/null

PAGE_INFO="$(grep -oE 'Output written on [^(]+\([0-9]+ pages?' "${JOB_NAME}.log" | tail -n 1 || true)"
UNDEF_WARN_COUNT="$(grep -cE 'LaTeX Warning: (Reference|Citation).*undefined|There were undefined references' "${JOB_NAME}.log" || true)"

if [[ "${UNDEF_WARN_COUNT}" -gt 0 ]]; then
    echo "WARNING: ${UNDEF_WARN_COUNT} undefined reference/citation warning(s) detected in ${JOB_NAME}.log:"
    grep -E 'LaTeX Warning: (Reference|Citation).*undefined|There were undefined references' "${JOB_NAME}.log" || true
fi

if [[ ! -f "${JOB_NAME}.pdf" ]]; then
    cleanup_aux
    echo "ERROR: Compilation failed; ${JOB_NAME}.pdf was not produced."
    exit 1
fi

if [[ "${MODE}" == "package-crc" ]]; then
    cp -f "${JOB_NAME}.pdf" "48_CRC.pdf"
    cp -f "${JOB_NAME}.pdf" "48__CRC.pdf"
    rm -f "${JOB_NAME}.pdf"

    for req_file in "sn-article.tex" "sn-bibliography.bib" "llncs.cls" "splncs04.bst" "README.txt"; do
        if [[ ! -f "${req_file}" ]]; then
            cleanup_aux
            echo "ERROR: Missing required CRC archive file: ${req_file}"
            exit 1
        fi
    done

    for fig_file in "${REQUIRED_FIGS[@]}"; do
        if [[ ! -f "${fig_file}" ]]; then
            cleanup_aux
            echo "ERROR: Missing required figure for CRC archive: ${fig_file}"
            exit 1
        fi
    done

    if ! command -v zip >/dev/null 2>&1; then
        cleanup_aux
        echo "ERROR: zip command not found in PATH."
        exit 1
    fi

    rm -f "48_CRC.zip"
    zip -q -9 -X "48_CRC.zip" \
        "sn-article.tex" \
        "sn-bibliography.bib" \
        "llncs.cls" \
        "splncs04.bst" \
        "README.txt" \
        "${REQUIRED_FIGS[@]}"

    cleanup_aux

    PDF_SIZE="$(du -h "48_CRC.pdf" | cut -f1 | xargs)"
    ZIP_SIZE="$(du -h "48_CRC.zip" | cut -f1 | xargs)"
    echo "CRC packaging complete:"
    echo "  - 48_CRC.pdf (${PDF_SIZE}) [${PAGE_INFO}]"
    echo "  - 48__CRC.pdf (${PDF_SIZE})"
    echo "  - 48_CRC.zip (${ZIP_SIZE})"
else
    cleanup_aux
    OUTPUT_PDF="${JOB_NAME}.pdf"
    if [[ "${TEX_FILE}" == "sn-article.tex" ]]; then
        OUTPUT_PDF="CRAM-ABSA Multi-Task Rationale Alignment for Aspect-Based Hotel Review Assessment.pdf"
        mv -f "${JOB_NAME}.pdf" "${OUTPUT_PDF}"
    fi
    PDF_SIZE="$(du -h "${OUTPUT_PDF}" | cut -f1 | xargs)"
    echo "Compilation complete: ${PAPER_DIR}/${OUTPUT_PDF} (${PDF_SIZE}) [${PAGE_INFO}]"
fi
