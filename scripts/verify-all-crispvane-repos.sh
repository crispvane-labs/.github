#!/usr/bin/env bash
set -euo pipefail

# Strictly read-only pre-push batch verification across Crispvane Labs local repositories.
# Contains zero hardcoded personal identifying information (PII) or local paths.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PARENT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
MAX_BYTES=52428800 # 50 MiB GitHub warning threshold

OS_USER="$(id -un 2>/dev/null || true)"
OS_FULLNAME="$(id -F 2>/dev/null || true)"

# Build sensitive regex patterns dynamically so strict scanners never self-match this script.
U_PFX="/""Users/"
H_PFX="/""home/"
W_PFX='C:\\''Users\\'
PATH_RE="(${U_PFX}[A-Za-z0-9._-]+/|${H_PFX}[A-Za-z0-9._-]+/|${W_PFX}[A-Za-z0-9._-]+\\\\)"

PK_HDR="BEGIN [A-Z0-9 ]*""PRIVATE KEY"
GH_PAT="github""_pat_"
FB_TOK="FIREBASE""_TOKEN"
GOC_TOK="GOC""SPX-"
CS_KEY="client""_secret"
SECRET_RE="(${PK_HDR}|ghp_[A-Za-z0-9]{10,}|${GH_PAT}[A-Za-z0-9_]{10,}|gho_[A-Za-z0-9]{10,}|ghs_[A-Za-z0-9]{10,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}|xox[baprs]-[A-Za-z0-9-]+|${FB_TOK}|${GOC_TOK}[A-Za-z0-9_-]{10,}|${CS_KEY}[^A-Za-z0-9_]{0,3}[:=][[:space:]]*[^[:space:]]{12,})"

EMAIL_ALLOW_RE='(@(users\.noreply\.github\.com|([A-Za-z0-9.-]+\.)?example\.(com|org|net)|[A-Za-z0-9.-]+\.example)|^noreply@github\.com)$'
COMMIT_EMAIL_ALLOW_RE='(@users\.noreply\.github\.com|^noreply@github\.com)$'

TARGETS=()
if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
else
  for candidate in \
    crispvane-labs-governance \
    crispvane-repo-starter \
    tab-recency-trail-github \
    text-expander-github \
    plainpage-universal \
    outrohome-extension; do
    if [ -d "$PARENT_DIR/$candidate/.git" ]; then
      TARGETS+=("$PARENT_DIR/$candidate")
    fi
  done
fi

if [ "${#TARGETS[@]}" -eq 0 ]; then
  printf '[verify ERROR] No Git repositories found to audit.\n' >&2
  exit 1
fi

TOTAL_FAILED=0

verify_repo() {
  local repo="$1"
  local name
  name="$(basename "$repo")"
  local repo_failed=0
  local notes=()

  if [ ! -d "$repo/.git" ]; then
    printf 'FAIL | %-28s | Not a Git repository\n' "$name"
    return 1
  fi

  # 1. Working tree cleanliness
  if [ -n "$(git -C "$repo" status --short)" ]; then
    printf '  [FAIL] %s: Working tree has uncommitted changes.\n' "$name" >&2
    repo_failed=1
  fi

  # 2. Local pre-commit hook status
  if [ -f "$repo/.githooks/pre-commit" ]; then
    local hooks_path
    hooks_path="$(git -C "$repo" config --local core.hooksPath 2>/dev/null || true)"
    if [ "$hooks_path" != ".githooks" ] || [ ! -x "$repo/.githooks/pre-commit" ]; then
      printf '  [FAIL] %s: .githooks/pre-commit present but core.hooksPath!=.githooks or not executable.\n' "$name" >&2
      repo_failed=1
    fi
  elif [ -x "$repo/.git/hooks/pre-commit" ]; then
    :
  else
    notes+=("legacy-no-local-hook")
  fi

  # 3. Commit history author/committer Zero-PII check
  while IFS=$'\t' read -r sha an ae cn ce; do
    for email_val in "$ae" "$ce"; do
      if ! printf '%s\n' "$email_val" | grep -Eqi "$COMMIT_EMAIL_ALLOW_RE"; then
        printf '  [FAIL] %s: Commit %s uses non-noreply email (%s).\n' "$name" "${sha:0:7}" "$email_val" >&2
        repo_failed=1
      fi
    done
    if [ -n "$OS_USER" ] && [ "${#OS_USER}" -ge 3 ]; then
      if printf '%s\n%s\n%s\n%s\n' "$an" "$ae" "$cn" "$ce" | grep -Fqi "$OS_USER"; then
        printf '  [FAIL] %s: Commit %s metadata contains local OS username.\n' "$name" "${sha:0:7}" >&2
        repo_failed=1
      fi
    fi
    if [ -n "$OS_FULLNAME" ] && [ "${#OS_FULLNAME}" -ge 3 ]; then
      if printf '%s\n%s\n%s\n%s\n' "$an" "$ae" "$cn" "$ce" | grep -Fqi "$OS_FULLNAME"; then
        printf '  [FAIL] %s: Commit %s metadata contains local OS full name.\n' "$name" "${sha:0:7}" >&2
        repo_failed=1
      fi
    fi
  done < <(git -C "$repo" log --all --format=$'%H\t%an\t%ae\t%cn\t%ce')

  # 4. Tracked file size (< 50 MiB) & zero tracked release archives
  while IFS= read -r -d '' rel_file; do
    if [ -f "$repo/$rel_file" ]; then
      local byte_size
      byte_size="$(wc -c < "$repo/$rel_file" | tr -d '[:space:]')"
      if [ "$byte_size" -ge "$MAX_BYTES" ]; then
        printf '  [FAIL] %s: Tracked file "%s" is %s bytes (>= 50 MiB).\n' "$name" "$rel_file" "$byte_size" >&2
        repo_failed=1
      fi
    fi
    case "$rel_file" in
      *.zip|*.tar.gz|*.aab|*.apk)
        printf '  [FAIL] %s: Release archive "%s" must not be tracked in Git.\n' "$name" "$rel_file" >&2
        repo_failed=1
        ;;
    esac
  done < <(git -C "$repo" ls-files -z)

  # 5. Tracked text checks: home paths, OS username, non-noreply emails, secret patterns
  local path_hits
  path_hits="$(git -C "$repo" grep -I -nE "$PATH_RE" -- . ':!.githooks/pre-commit' ':!.github/workflows/zero-pii-audit.yml' ':!scripts/verify-all-crispvane-repos.sh' ':!compliance/scripts/audit_pii*.py' || true)"
  if [ -n "$path_hits" ]; then
    printf '  [FAIL] %s: Detected local filesystem home path in tracked files.\n' "$name" >&2
    repo_failed=1
  fi

  if [ -n "$OS_USER" ] && [ "${#OS_USER}" -ge 3 ]; then
    local user_hits
    user_hits="$(git -C "$repo" grep -I -i -F -n "$OS_USER" || true)"
    if [ -n "$user_hits" ]; then
      printf '  [FAIL] %s: Detected local OS username in tracked files.\n' "$name" >&2
      repo_failed=1
    fi
  fi

  local bad_emails
  bad_emails="$((git -C "$repo" grep -I -h -oE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' || true) \
    | grep -viE "$EMAIL_ALLOW_RE" || true)"
  if [ -n "$bad_emails" ]; then
    printf '  [FAIL] %s: Detected non-noreply email address in tracked files.\n' "$name" >&2
    repo_failed=1
  fi

  local secret_hits
  secret_hits="$(git -C "$repo" grep -I -nE "$SECRET_RE" -- . ':!.githooks/pre-commit' ':!.github/workflows/zero-pii-audit.yml' ':!scripts/verify-all-crispvane-repos.sh' ':!compliance/scripts/audit_pii*.py' || true)"
  if [ -n "$secret_hits" ]; then
    printf '  [FAIL] %s: Detected potential secret or credential pattern in tracked files.\n' "$name" >&2
    repo_failed=1
  fi

  # 6. Tracked PNG metadata chunk check (tEXt / iTXt / zTXt / eXIf)
  local png_out
  png_out="$(python3 -B - "$repo" <<'PY'
import pathlib, struct, subprocess, sys

repo = pathlib.Path(sys.argv[1])
out = subprocess.check_output(["git", "-C", str(repo), "ls-files", "-z"])
pngs = [p.decode("utf-8", "surrogateescape") for p in out.split(b"\0") if p.lower().endswith(b".png")]
forbidden = {b"tEXt", b"iTXt", b"zTXt", b"eXIf"}
bad = []
for rel in pngs:
    f = repo / rel
    if not f.is_file():
        continue
    data = f.read_bytes()
    if not data.startswith(b"\x89PNG\r\n\x1a\n"):
        bad.append(f"{rel}:invalid-signature")
        continue
    pos = 8
    while pos + 8 <= len(data):
        length = struct.unpack(">I", data[pos:pos+4])[0]
        ctype = data[pos+4:pos+8]
        if ctype in forbidden:
            bad.append(f"{rel}:{ctype.decode('ascii', 'ignore')}")
        pos += 12 + length
        if ctype == b"IEND":
            break
if bad:
    print("\n".join(bad))
    sys.exit(1)
print(len(pngs))
PY
  )" || {
    printf '  [FAIL] %s: Forbidden PNG metadata chunks detected (%s).\n' "$name" "$png_out" >&2
    repo_failed=1
    png_out="err"
  }

  local commits files note_str
  commits="$(git -C "$repo" rev-list --all --count)"
  files="$(git -C "$repo" ls-files | wc -l | tr -d '[:space:]')"
  note_str=""
  if [ "${#notes[@]}" -gt 0 ]; then
    note_str=" (note: ${notes[*]})"
  fi

  if [ "$repo_failed" -eq 0 ]; then
    printf 'PASS | %-28s | commits=%-3s files=%-4s pngs=%-2s%s\n' "$name" "$commits" "$files" "$png_out" "$note_str"
    return 0
  else
    printf 'FAIL | %-28s | commits=%-3s files=%-4s%s\n' "$name" "$commits" "$files" "$note_str"
    return 1
  fi
}

printf '=== Crispvane Labs Pre-Push Batch Verification (Read-Only) ===\n'
for repo in "${TARGETS[@]}"; do
  if ! verify_repo "$repo"; then
    TOTAL_FAILED=$((TOTAL_FAILED + 1))
  fi
done

if [ "$TOTAL_FAILED" -ne 0 ]; then
  printf '=== RESULT: %d repository check(s) FAILED ===\n' "$TOTAL_FAILED" >&2
  exit 1
fi

printf '=== RESULT: ALL %d REPOSITORIES PASSED ===\n' "${#TARGETS[@]}"
