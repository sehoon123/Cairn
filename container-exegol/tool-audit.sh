#!/bin/bash
# Verify all /opt/tools entries: find invocation path, test execution
OUT=/tmp/tool_audit.tsv
: > "$OUT"

audit_one() {
    d="$1"
    name=$(basename "$d")
    # 1) is there a command on PATH?
    cmd=""
    for c in "$name" "$(echo "$name" | tr '[:upper:]' '[:lower:]')" ; do
        p=$(command -v "$c" 2>/dev/null) && { cmd="$c"; break; }
    done
    # 2) venv with binaries?
    venv=""
    for v in "$d/venv/bin" "$d/.venv/bin" "$d/bin"; do
        if [ -d "$v" ] && ls "$v"/*.py "$v"/* >/dev/null 2>&1; then venv="$v"; break; fi
    done
    # 3) direct binaries/scripts in the tool dir
    bins=$(find "$d" -maxdepth 2 -type f \( -name "*.py" -o -perm -u+x \) 2>/dev/null | grep -vE 'venv|\.venv|test|__pycache__|/lib/|setup|install|Makefile|README' | head -3 | tr '\n' ';')

    if [ -n "$cmd" ]; then
        ver=$(timeout 12 "$cmd" --version 2>&1 | head -1 | cut -c1-60)
        [ -z "$ver" ] && ver=$(timeout 12 "$cmd" -V 2>&1 | head -1 | cut -c1-60)
        rc="PATH-OK"
        [ -z "$ver" ] && rc="PATH-RUNS-NOVERSION"
        printf '%s\t%s\t%s\t%s\n' "$name" "$rc" "$cmd" "$ver" >> "$OUT"
    elif [ -n "$venv" ]; then
        # try first plausible executable in venv
        first=$(ls "$venv" 2>/dev/null | grep -viE 'activate|pip|python|wheel|setuptools|sitecustomize|distutils' | head -1)
        if [ -n "$first" ]; then
            ver=$(timeout 12 "$venv/$first" --version 2>&1 | head -1 | cut -c1-60)
            rc="VENV-OK"; [ -z "$ver" ] && rc="VENV-RUNS-NOVERSION"
            printf '%s\t%s\t%s\t%s\n' "$name" "$rc" "$venv/$first" "$ver" >> "$OUT"
        else
            printf '%s\t%s\t%s\t\n' "$name" "VENV-NOENTRY" "$venv" >> "$OUT"
        fi
    else
        printf '%s\t%s\t%s\t\n' "$name" "NOT-ON-PATH" "$bins" >> "$OUT"
    fi
}
export -f audit_one
export OUT

ls -d /opt/tools/*/ | xargs -P 8 -I{} bash -c 'audit_one "$@"' _ {} 2>/dev/null

echo "== 결과 요약 =="
cut -f2 "$OUT" | sort | uniq -c | sort -rn
