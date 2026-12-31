#!/bin/sh
# Tier-2 POSIX /bin/sh + jq + awk validator for rbeauchamp/repo-standard (Stage 1).
# Zero Python and zero Tier-3 languages; replaced in Stage 2 by the pure Lean 4
# RepoStandardCore binary (docs/standard/06-lean4-auditor-architecture.md).
#
# Usage:
#   sh scripts/check-repo.sh                     # Run full repository validation
#   sh scripts/check-repo.sh --check-manifest F  # Validate a single JSON manifest F
set -eu

SCRIPT_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd -P)"
REPO_ROOT="$(CDPATH='' cd -- "${SCRIPT_DIR}/.." && pwd -P)"
SCHEMA_PATH="${REPO_ROOT}/schema/repo-standard.schema.json"

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    printf 'check-repo: required command not found: %s\n' "$1" >&2
    exit 1
  fi
}

require_cmd jq
require_cmd awk
require_cmd grep
require_cmd find

validate_schema_file() {
  if [ ! -f "$SCHEMA_PATH" ] || [ -L "$SCHEMA_PATH" ]; then
    printf 'check-repo: missing regular schema file: %s\n' "$SCHEMA_PATH" >&2
    exit 1
  fi
  jq -e '
    type == "object"
    and .["$schema"] == "https://json-schema.org/draft/2020-12/schema"
    and (."$defs" | type == "object")
    and (."$defs".universalCore | type == "object")
    and (."$defs".profileAxes | type == "object")
    and (."$defs".traits | type == "object")
    and (."$defs".policyException | type == "object")
  ' "$SCHEMA_PATH" >/dev/null || {
    printf 'check-repo: invalid Draft 2020-12 schema: %s\n' "$SCHEMA_PATH" >&2
    exit 1
  }
}

validate_manifest() {
  manifest_file="$1"
  if [ ! -f "$manifest_file" ] || [ -L "$manifest_file" ]; then
    printf 'check-repo: manifest is missing or non-regular: %s\n' "$manifest_file" >&2
    return 1
  fi
  if ! jq empty "$manifest_file" >/dev/null 2>&1; then
    printf 'check-repo: invalid JSON syntax in %s\n' "$manifest_file" >&2
    return 1
  fi

  if ! manifest_errors="$(jq -r --slurpfile s "$SCHEMA_PATH" --arg file "$manifest_file" '
    def is_int: (type == "number") and (. == floor);
    def in_list($arr): . as $v | ($arr | index($v) != null);
    . as $root
    | ($s[0]) as $schema
    | ($schema["$defs"].universalCore) as $ucDef
    | ($schema["$defs"].profileAxes) as $profDef
    | ($schema["$defs"].traits) as $traitsDef
    | ($schema["$defs"].policyException) as $excDef
    | ($excDef.properties.rule_id.not.enum) as $nonWaivable
    | ($ucDef.properties.invariants.properties | keys) as $ucInvKeys
    | [
        if ($root | type) != "object" then "\($file): root must be JSON object" else empty end,
        if ($root | type) == "object" then (
          ($schema.required[] | . as $k | if ($root | has($k) | not) then "\($file): missing required key \($k)" else empty end),
          ($root | keys[] | . as $k | if ($schema.properties | has($k) | not) then "\($file): unexpected top-level key \($k)" else empty end),
          (if has("$schema") and ((.["$schema"] | type != "string") or (.["$schema"] | length == 0)) then "\($file): $schema must be a non-empty string" else empty end),
          (if (.schema_version | is_int | not) or .schema_version != 1 then "\($file): schema_version must be integer 1" else empty end),
          (if (.standard_version | type != "string") or (.standard_version | test($schema.properties.standard_version.pattern) | not) then "\($file): standard_version must be SemVer MAJOR.MINOR.PATCH" else empty end),
          (if (.repository | type != "string") or (.repository | test($schema.properties.repository.pattern) | not) then "\($file): repository must match owner/name" else empty end),

          # universal_core
          (if (.universal_core | type != "object") then "\($file): universal_core must be an object" else (
            .universal_core as $uc |
            ($ucDef.required[] | . as $k | if ($uc | has($k) | not) then "\($file): universal_core missing \($k)" else empty end),
            ($uc | keys[] | . as $k | if ($ucDef.properties | has($k) | not) then "\($file): universal_core unexpected key \($k)" else empty end),
            (if $uc.enforced != true then "\($file): universal_core.enforced must be true" else empty end),
            (if $uc.default_branch != "main" then "\($file): universal_core.default_branch must be main" else empty end),
            (if ($uc.root_contract | type != "string") or ($uc.root_contract | in_list($ucDef.properties.root_contract.enum) | not) then "\($file): invalid universal_core.root_contract" else empty end),
            (if ($uc | has("invariants")) then (
              if ($uc.invariants | type != "object") then "\($file): universal_core.invariants must be an object" else (
                ($uc.invariants | keys[] | . as $ik |
                  if ($ik | in_list($ucInvKeys) | not) then "\($file): unknown universal_core.invariants key \($ik)"
                  elif $uc.invariants[$ik] != true then "\($file): universal_core.invariants.\($ik) must be true"
                  else empty end)
              ) end
            ) else empty end)
          ) end),

          # profile
          (if (.profile | type != "object") then "\($file): profile must be an object" else (
            .profile as $p |
            ($profDef.required[] | . as $k | if ($p | has($k) | not) then "\($file): profile missing \($k)" else empty end),
            ($p | keys[] | . as $k | if ($profDef.properties | has($k) | not) then "\($file): profile unexpected key \($k)" else empty end),
            ($profDef.required[] | . as $axis |
              if ($p[$axis] | type != "string") or ($p[$axis] | in_list($profDef.properties[$axis].enum) | not)
              then "\($file): invalid profile.\($axis)=\($p[$axis])" else empty end)
          ) end),

          # traits
          (if (.traits | type != "object") then "\($file): traits must be an object" else (
            .traits as $t |
            ($traitsDef.required[] | . as $k | if ($t | has($k) | not) then "\($file): traits missing \($k)" else empty end),
            ($t | keys[] | . as $k | if ($traitsDef.properties | has($k) | not) then "\($file): traits unexpected key \($k)" else empty end),
            ($t | keys[] | . as $k |
              if ($traitsDef.properties | has($k)) then (
                ($traitsDef.properties[$k]) as $spec |
                ($t[$k]) as $v |
                if $spec.type == "boolean" and ($v | type != "boolean") then "\($file): traits.\($k) must be boolean"
                elif $spec.type == "integer" and (($v | is_int | not) or ($v < $spec.minimum) or ($v > $spec.maximum)) then "\($file): traits.\($k) must be integer in [\($spec.minimum), \($spec.maximum)]"
                elif $spec.type == "string" and ($v | type != "string") then "\($file): traits.\($k) must be string"
                elif ($spec | has("minLength")) and ($v | type == "string") and ($v | length < $spec.minLength) then "\($file): traits.\($k) shorter than \($spec.minLength)"
                elif ($spec | has("enum")) and ($v | in_list($spec.enum) | not) then "\($file): traits.\($k)=\($v) not in allowed enum"
                else empty end
              ) else empty end)
          ) end),

          # exceptions
          (if (.exceptions | type != "array") then "\($file): exceptions must be an array" else (
            .exceptions | to_entries[] | .key as $idx | .value as $e |
            if ($e | type != "object") then "\($file): exceptions[\($idx)] must be an object" else (
              ($excDef.required[] | . as $k | if ($e | has($k) | not) then "\($file): exceptions[\($idx)] missing \($k)" else empty end),
              ($e | keys[] | . as $k | if ($excDef.properties | has($k) | not) then "\($file): exceptions[\($idx)] unexpected key \($k)" else empty end),
              (if ($e.rule_id | type != "string") or ($e.rule_id | test($excDef.properties.rule_id.pattern) | not) then "\($file): exceptions[\($idx)].rule_id invalid format"
               elif ($e.rule_id | in_list($nonWaivable)) then "\($file): exceptions[\($idx)].rule_id \($e.rule_id) is non-waivable"
               else empty end),
              (if ($e.rationale | type != "string") or ($e.rationale | length < $excDef.properties.rationale.minLength) then "\($file): exceptions[\($idx)].rationale too short" else empty end),
              (if ($e.retirement_trigger | type != "string") or ($e.retirement_trigger | length < $excDef.properties.retirement_trigger.minLength) then "\($file): exceptions[\($idx)].retirement_trigger too short" else empty end),
              (if ($e | has("owner")) and (($e.owner | type != "string") or ($e.owner | test($excDef.properties.owner.pattern) | not)) then "\($file): exceptions[\($idx)].owner invalid" else empty end),
              (if ($e | has("review_after")) and (($e.review_after | type != "string") or ($e.review_after | test($excDef.properties.review_after.pattern) | not)) then "\($file): exceptions[\($idx)].review_after must be YYYY-MM-DD" else empty end)
            ) end
          ) end),

          # Cross-axis allOf rules (1-to-1 parity with schema/repo-standard.schema.json)
          (if (.universal_core | type == "object") and (.profile | type == "object") and (.traits | type == "object") then (
            .universal_core as $uc | .profile as $p | .traits as $t |
            (if $p.visibility == "private-personal" then (
              (if $t.openssf_scorecard != false then "\($file): private-personal requires traits.openssf_scorecard=false" else empty end),
              (if $t.codeql_default_setup != false then "\($file): private-personal requires traits.codeql_default_setup=false" else empty end),
              (if $t.custom_social_preview != false then "\($file): private-personal requires traits.custom_social_preview=false" else empty end),
              (if $t.slsa_provenance != false then "\($file): private-personal requires traits.slsa_provenance=false" else empty end)
            ) else empty end),
            (if $p.visibility == "public-oss" and $p.surface != "profile-docs" then (
              (if $t.codeql_default_setup != true then "\($file): public-oss non-profile requires traits.codeql_default_setup=true" else empty end),
              (if $t.custom_social_preview != true then "\($file): public-oss non-profile requires traits.custom_social_preview=true" else empty end),
              (if ($t.community_docs | in_list(["standard", "full"]) | not) then "\($file): public-oss non-profile requires community_docs in [standard, full]" else empty end)
            ) else empty end),
            (if $p.visibility == "public-oss" and $p.surface == "binary-cli" and $t.semver_releases == true and $t.slsa_provenance != true
             then "\($file): public-oss binary-cli with semver_releases requires traits.slsa_provenance=true" else empty end),
            (if $t.openssf_scorecard == true and $t.actions_allowlist_mode != "github-owned-plus-scorecard"
             then "\($file): openssf_scorecard=true requires actions_allowlist_mode=github-owned-plus-scorecard"
             elif $t.openssf_scorecard == false and $t.actions_allowlist_mode != "github-owned-only"
             then "\($file): openssf_scorecard=false requires actions_allowlist_mode=github-owned-only"
             else empty end),
            (if $p.collaboration == "autonomous" then (
              (if $t.allow_auto_merge != false then "\($file): autonomous requires traits.allow_auto_merge=false" else empty end),
              (if $t.require_code_owner_review != false then "\($file): autonomous requires traits.require_code_owner_review=false" else empty end)
            ) elif $p.collaboration == "shared-pr-only" and $t.allow_auto_merge != true then
              "\($file): shared-pr-only requires traits.allow_auto_merge=true"
            else empty end),
            (if $p.surface != "profile-docs" and ($p.verification | in_list(["lean-core-proved", "lean-core-tested-shell", "non-lean-grandfathered"]) | not)
             then "\($file): code surface \($p.surface) requires code verification profile" else empty end),
            (if $p.surface == "profile-docs" then (
              (if ($uc.root_contract | in_list(["INTENT.md", "none"]) | not) then "\($file): surface=profile-docs requires root_contract in [INTENT.md, none]" else empty end),
              (if $p.verification != "declarative-only" then "\($file): surface=profile-docs requires verification=declarative-only" else empty end)
            ) else empty end),
            (if $p.verification == "lean-core-proved" then (
              (if $t.tests_as_evidence_policy != "forbid" then "\($file): lean-core-proved requires tests_as_evidence_policy=forbid" else empty end),
              (if ($t.regula_mode | in_list(["in-tree", "out-of-tree"]) | not) then "\($file): lean-core-proved requires regula_mode in [in-tree, out-of-tree]" else empty end),
              (if $t.lean_no_comments != true then "\($file): lean-core-proved requires lean_no_comments=true" else empty end)
            ) else empty end),
            (if $p.verification == "lean-core-tested-shell" then (
              (if $t.tests_as_evidence_policy != "allow" then "\($file): lean-core-tested-shell requires tests_as_evidence_policy=allow" else empty end),
              (if ($t.regula_mode | in_list(["in-tree", "out-of-tree"]) | not) then "\($file): lean-core-tested-shell requires regula_mode in [in-tree, out-of-tree]" else empty end),
              (if $t.lean_no_comments != true then "\($file): lean-core-tested-shell requires lean_no_comments=true" else empty end)
            ) else empty end),
            (if $p.verification == "non-lean-grandfathered" then (
              (if ($t | has("sunset_plan") | not) or ($t.sunset_plan | type != "string") or ($t.sunset_plan | length < 12) then "\($file): non-lean-grandfathered requires traits.sunset_plan (len >= 12)" else empty end),
              (if $t.regula_mode != "none" then "\($file): non-lean-grandfathered requires regula_mode=none" else empty end),
              (if $t.lean_no_comments != false then "\($file): non-lean-grandfathered requires lean_no_comments=false" else empty end),
              (if $t.lean_intent_mode != "none" then "\($file): non-lean-grandfathered requires lean_intent_mode=none" else empty end)
            ) else empty end),
            (if $p.verification == "declarative-only" then (
              (if $p.surface != "profile-docs" then "\($file): declarative-only requires surface=profile-docs" else empty end),
              (if $t.tests_as_evidence_policy != "forbid" then "\($file): declarative-only requires tests_as_evidence_policy=forbid" else empty end),
              (if $t.regula_mode != "none" then "\($file): declarative-only requires regula_mode=none" else empty end),
              (if $t.lean_no_comments != false then "\($file): declarative-only requires lean_no_comments=false" else empty end),
              (if $t.lean_intent_mode != "none" then "\($file): declarative-only requires lean_intent_mode=none" else empty end)
            ) else empty end),
            (if $p.surface == "research-mission" then (
              (if $uc.root_contract != "MISSION.md" then "\($file): research-mission requires root_contract=MISSION.md" else empty end),
              (if $t.plugin_layout != "none" then "\($file): research-mission requires plugin_layout=none" else empty end)
            ) else empty end),
            (if ($p.surface | in_list(["research-mission", "profile-docs"]) | not) and $uc.root_contract != "INTENT.md"
             then "\($file): surface=\($p.surface) requires root_contract=INTENT.md" else empty end),
            (if $p.surface == "plugin" and ($t.plugin_layout | in_list(["root-manifest-with-rules", "root-manifest-skills-only", "nested-manifest"]) | not)
             then "\($file): plugin surface requires non-none plugin_layout" else empty end),
            (if ($t.plugin_layout | in_list(["root-manifest-with-rules", "root-manifest-skills-only"])) and $t.root_agents_md != "forbidden"
             then "\($file): root plugin.json layout requires root_agents_md=forbidden" else empty end),
            (if $t.plugin_layout == "none" and $p.surface != "profile-docs" and $t.root_agents_md != "required"
             then "\($file): plugin_layout=none on non-profile-docs surface requires root_agents_md=required" else empty end),
            (if $t.plugin_layout == "nested-manifest" and ($t.root_agents_md | in_list(["required", "forbidden"]) | not)
             then "\($file): plugin_layout=nested-manifest requires root_agents_md in [required, forbidden]" else empty end),
            (if $t.semver_releases == false and $t.slsa_provenance != false
             then "\($file): semver_releases=false requires slsa_provenance=false" else empty end),
            (if $t.self_hosted_macos_runner == true and $t.slsa_provenance != false
             then "\($file): self_hosted_macos_runner=true requires slsa_provenance=false" else empty end)
          ) else empty end)
        ) else empty end
      ] | .[]
  ' "$manifest_file")"; then
    printf 'check-repo: jq validation execution failed for %s\n' "$manifest_file" >&2
    return 1
  fi

  if [ -n "$manifest_errors" ]; then
    printf '%s\n' "$manifest_errors" >&2
    return 1
  fi
  return 0
}

if [ "${1:-}" = "--check-manifest" ]; then
  if [ "$#" -ne 2 ]; then
    printf 'Usage: %s --check-manifest <file>\n' "$0" >&2
    exit 2
  fi
  validate_schema_file
  validate_manifest "$2"
  printf 'check-repo: manifest ok: %s\n' "$2"
  exit 0
fi

if [ "$#" -ne 0 ]; then
  printf 'Usage: %s [--check-manifest <file>]\n' "$0" >&2
  exit 2
fi

fail_count=0
fail() {
  printf 'check-repo: ERROR: %s\n' "$1" >&2
  fail_count=$((fail_count + 1))
}

# 1. Schema & policy manifests
validate_schema_file
validate_manifest "${REPO_ROOT}/.repo-standard.json" || fail "manifest failed: .repo-standard.json"
validate_manifest "${REPO_ROOT}/templates/repo-standard.json" || fail "manifest failed: templates/repo-standard.json"

# 2. Required root governance files, single-line CODEOWNERS, and zero-Python invariant
for req in \
  schema/repo-standard.schema.json \
  .repo-standard.json \
  .vandv.yaml \
  INTENT.md \
  AGENTS.md \
  LICENSE \
  SECURITY.md \
  CONTRIBUTING.md \
  CODE_OF_CONDUCT.md \
  CHANGELOG.md \
  README.md \
  .github/CODEOWNERS \
  .github/ISSUE_TEMPLATE/config.yml \
  .github/pull_request_template.md \
  .github/dependabot.yml \
  .github/workflows/auto-assign-issue.yml \
  .github/workflows/check.yml \
  .github/workflows/scorecard.yml \
  scripts/check-repo.sh \
  templates/README.md \
  templates/dependabot.yml \
  templates/repo-standard.json \
  templates/vandv.yaml; do
  if [ ! -f "${REPO_ROOT}/${req}" ] || [ -L "${REPO_ROOT}/${req}" ]; then
    fail "missing required regular file: ${req}"
  fi
done

for forbidden in VISION.md MISSION.md .repo-standard.yaml templates/repo-standard.yaml; do
  if [ -e "${REPO_ROOT}/${forbidden}" ]; then
    fail "forbidden file exists: ${forbidden}"
  fi
done

py_files="$(find "$REPO_ROOT" -path "${REPO_ROOT}/.git" -prune -o -name '*.py' -type f -print)"
if [ -n "$py_files" ]; then
  fail "zero-Python invariant violated: ${py_files}"
fi

codeowners_lines="$(wc -l < "${REPO_ROOT}/.github/CODEOWNERS" | tr -d '[:space:]')"
if [ "$codeowners_lines" != "1" ]; then
  fail ".github/CODEOWNERS must be exactly 1 line (found ${codeowners_lines})"
fi

grep -Fq '## Radical Simplicity' "${REPO_ROOT}/INTENT.md" || fail "INTENT.md missing ## Radical Simplicity"
for prt in "${REPO_ROOT}/.github/pull_request_template.md" "${REPO_ROOT}/templates/pull_request_template.md"; do
  for heading in '# Intent accounting' '# Decisions' '# Accepted risk' '# Root cause (defect fixes only)'; do
    grep -Fq "$heading" "$prt" || fail "${prt} missing heading: ${heading}"
  done
done

# 3. Workflow supply-chain & anti-waste checks
for wf in "${REPO_ROOT}"/.github/workflows/*.yml "${REPO_ROOT}/templates/auto-assign-issue.yml"; do
  [ -f "$wf" ] || continue
  wf_rel="${wf#"${REPO_ROOT}/"}"
  if ! wf_errs="$(awk -v wf="$wf_rel" '
    BEGIN { has_perm=0; has_timeout=0; checkout_line=0; checkout_ok=1; }
    /^permissions: \{\}[[:space:]]*$/ { has_perm=1 }
    /^[ ]{0,4}pull_request_target[ ]*:/ || /^on:.*pull_request_target/ {
      printf "%s:%d: forbidden pull_request_target trigger\n", wf, NR
    }
    wf == ".github/workflows/check.yml" && /^[ ]{0,4}push[ ]*:/ {
      printf "%s:%d: PR verification workflow must not duplicate push: main\n", wf, NR
    }
    /timeout-minutes:/ { has_timeout=1 }
    {
      if (checkout_line > 0) {
        if ($0 ~ /persist-credentials:[ ]*false/) {
          checkout_ok = 1
          checkout_line = 0
        } else if (NR - checkout_line > 6) {
          printf "%s:%d: actions/checkout missing persist-credentials: false\n", wf, checkout_line
          checkout_line = 0
        }
      }
      if ($0 ~ /^[ ]*(-[ ]*)?uses:[ ]*[^[:space:]#]+/) {
        line = $0
        sub(/^[ ]*(-[ ]*)?uses:[ ]*/, "", line)
        sub(/[[:space:]#].*$/, "", line)
        if (substr(line, 1, 2) != "./") {
          if (line !~ /^[^@]+@[0-9a-f]{40}$/) {
            printf "%s:%d: unpinned action %s\n", wf, NR, line
          }
          if (line ~ /^actions\/checkout@/) {
            checkout_line = NR
            checkout_ok = 0
          }
        }
      }
    }
    END {
      if (checkout_line > 0 && checkout_ok == 0) {
        printf "%s:%d: actions/checkout missing persist-credentials: false\n", wf, checkout_line
      }
      if (has_perm == 0) {
        printf "%s: missing top-level permissions: {}\n", wf
      }
      if (has_timeout == 0) {
        printf "%s: missing timeout-minutes on job\n", wf
      }
    }
  ' "$wf")"; then
    fail "awk workflow scan failed: ${wf_rel}"
    continue
  fi
  if [ -n "$wf_errs" ]; then
    printf '%s\n' "$wf_errs" >&2
    fail "workflow hygiene failed: ${wf_rel}"
  fi
done

# 3b. Dependabot v2 hygiene (reject retired reviewers: key; use .github/CODEOWNERS)
for df in "${REPO_ROOT}/.github/dependabot.yml" "${REPO_ROOT}/templates/dependabot.yml"; do
  [ -f "$df" ] || continue
  df_rel="${df#"${REPO_ROOT}/"}"
  if ! df_errs="$(awk -v df="$df_rel" '
    /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
    {
      line = $0
      sub(/[[:space:]]+#.*$/, "", line)
      if (line ~ /^[[:space:]]*(-[[:space:]]*)?(reviewers|"reviewers"|\047reviewers\047)[[:space:]]*:([[:space:]]|$)/ || line ~ /[{,][[:space:]]*(reviewers|"reviewers"|\047reviewers\047)[[:space:]]*:([[:space:]]|$)/) {
        printf "%s:%d: retired Dependabot key reviewers: detected (use .github/CODEOWNERS)\n", df, NR
      }
    }
  ' "$df")"; then
    fail "awk dependabot scan failed: ${df_rel}"
    continue
  fi
  if [ -n "$df_errs" ]; then
    printf '%s\n' "$df_errs" >&2
    fail "dependabot hygiene failed: ${df_rel}"
  fi
done

# 4. Canonical v2 .vandv.yaml checks
for vf in "${REPO_ROOT}/.vandv.yaml" "${REPO_ROOT}/templates/vandv.yaml"; do
  vf_rel="${vf#"${REPO_ROOT}/"}"
  if ! vf_errs="$(awk -v vf="$vf_rel" '
    BEGIN { section = ""; block_indent = -1 }
    /^[[:space:]]*$/ { next }
    {
      match($0, /^[ ]*/)
      indent = RLENGTH
      if (block_indent >= 0) {
        if (indent > block_indent) next
        block_indent = -1
      }
    }
    /^[[:space:]]*#/ { next }
    {
      line = $0
      sub(/[[:space:]]+#.*$/, "", line)
      if (indent == 0 && line ~ /^[A-Za-z0-9_.-]+:[[:space:]]*$/) {
        section = line
        sub(/:.*$/, "", section)
        next
      }
      if (indent == 0) {
        section = ""
      }
      if (line ~ /:[[:space:]]*[|>][+-]?[0-9]*[[:space:]]*$/) {
        block_indent = indent
      }
      if (line ~ /(^|[{,[[:space:]])covered_by_test:([[:space:]]|$)/) {
        printf "%s:%d: retired v1 key covered_by_test detected\n", vf, NR
      }
      if ((section == "commands" && indent > 0 && line ~ /^[ ]+test:([[:space:]]|$)/) || (indent == 0 && line ~ /^commands:[[:space:]]*\{/ && line ~ /[{,[[:space:]]test:([[:space:]]|$)/)) {
        printf "%s:%d: retired v1 key commands.test detected\n", vf, NR
      }
      if ((section == "auto_fix" && indent > 0 && line ~ /^[ ]+(test|ci):([[:space:]]|$)/) || (indent == 0 && line ~ /^auto_fix:[[:space:]]*\{/ && line ~ /[{,[[:space:]](test|ci):([[:space:]]|$)/)) {
        printf "%s:%d: retired v1 key auto_fix.test/auto_fix.ci detected\n", vf, NR
      }
      if ((section == "heavy_steps" && indent > 0 && line ~ /^[ ]+test:([[:space:]]|$)/) || (indent == 0 && line ~ /^heavy_steps:[[:space:]]*\{/ && line ~ /[{,[[:space:]]test:([[:space:]]|$)/)) {
        printf "%s:%d: retired v1 key heavy_steps.test detected\n", vf, NR
      }
    }
  ' "$vf")"; then
    fail "awk vandv scan failed: ${vf_rel}"
    continue
  fi
  if [ -n "$vf_errs" ]; then
    printf '%s\n' "$vf_errs" >&2
    fail "retired v1 vandv key detected: ${vf_rel}"
  fi
  grep -Fq 'appendix: minimal' "$vf" || fail "${vf_rel}: missing pr.appendix: minimal"
  grep -Fq 'template: .github/pull_request_template.md' "$vf" || fail "${vf_rel}: missing pr.template"
  if grep -Eq '^[ ]*policy:[ ]*forbid[[:space:]]*$' "$vf"; then
    if grep -Eq "^[ ]*list_command:[ ]*['\"]?(true|:|exit 0)['\"]?[[:space:]]*$" "$vf"; then
      fail "${vf_rel}: vacuous list_command forbidden under policy: forbid"
    fi
  fi
done

# 5. Relative Markdown link integrity (fence-aware, containment-checked)
md_list_file="$(mktemp "${TMPDIR:-/tmp}/check-repo-md.XXXXXX")"
links_file="$(mktemp "${TMPDIR:-/tmp}/check-repo-links.XXXXXX")"
trap 'rm -f -- "$md_list_file" "$links_file"' EXIT HUP INT TERM

find "$REPO_ROOT" -path "${REPO_ROOT}/.git" -prune -o -name '*.md' -type f -print | sort > "$md_list_file"
while IFS= read -r md; do
  md_rel="${md#"${REPO_ROOT}/"}"
  md_dir="$(dirname -- "$md")"
  awk '
    BEGIN { in_fence = 0 }
    /^[ ]*```/ { in_fence = !in_fence; next }
    in_fence { next }
    {
      s = $0
      while (match(s, /\]\([^)]+\)/)) {
        target = substr(s, RSTART + 2, RLENGTH - 3)
        printf "%d\t%s\n", NR, target
        s = substr(s, RSTART + RLENGTH)
      }
    }
  ' "$md" > "$links_file"
  while IFS='	' read -r lineno target; do
    case "$target" in
      http://*|https://*|mailto:*|\#*) continue ;;
    esac
    rel="${target%%#*}"
    [ -n "$rel" ] || continue
    cand="${md_dir}/${rel}"
    if [ ! -e "$cand" ]; then
      fail "${md_rel}:${lineno}: broken internal link ${target}"
      continue
    fi
    cand_dir="$(CDPATH='' cd -- "$(dirname -- "$cand")" && pwd -P)"
    case "$cand_dir" in
      "$REPO_ROOT"|"$REPO_ROOT"/*) ;;
      *) fail "${md_rel}:${lineno}: internal link escapes repo root: ${target}" ;;
    esac
  done < "$links_file"
done < "$md_list_file"

# 6. Zero-leak byte hygiene check across all files
all_files="$(mktemp "${TMPDIR:-/tmp}/check-repo-all.XXXXXX")"
trap 'rm -f -- "$md_list_file" "$links_file" "$all_files"' EXIT HUP INT TERM
find "$REPO_ROOT" -path "${REPO_ROOT}/.git" -prune -o -type f -print | sort > "$all_files"
while IFS= read -r f; do
  f_rel="${f#"${REPO_ROOT}/"}"
  if ! leak_msg="$(awk -v fn="$f_rel" '
    BEGIN {
      u1 = "/" "Users/"
      u2 = "/" "home/"
      co = "co-authored-" "by:"
      c1 = "cur" "l"
      c2 = "wge" "t"
    }
    {
      low = tolower($0)
      if (index($0, u1) > 0 || index($0, u2) > 0) {
        printf "%s:%d: local home path prefix detected\n", fn, NR
      }
      if (index(low, co) > 0) {
        printf "%s:%d: forbidden co-author trailer detected\n", fn, NR
      }
      if ((index(low, c1) > 0 || index(low, c2) > 0) && index(low, "|") > 0) {
        pipe_rhs = substr(low, index(low, "|") + 1)
        if (pipe_rhs ~ /^[[:space:]]*(ba|da|z)?sh([[:space:]]|$)/) {
          printf "%s:%d: forbidden unverified shell-pipe pattern detected\n", fn, NR
        }
      }
    }
  ' "$f")"; then
    fail "awk leak scan failed: ${f_rel}"
    continue
  fi
  if [ -n "$leak_msg" ]; then
    printf '%s\n' "$leak_msg" >&2
    fail "leak hygiene failed: ${f_rel}"
  fi
  if grep -Eq '(^|[^0-9A-Za-z])01[0-9A-HJKMNP-TV-Z]{24}([^0-9A-Za-z]|$)' "$f"; then
    fail "${f_rel}: unredacted ULID detected"
  fi
done < "$all_files"

if [ "$fail_count" -ne 0 ]; then
  printf 'check-repo: FAILED (%d error(s))\n' "$fail_count" >&2
  exit 1
fi

printf 'check-repo: schema, manifests, workflows, vandv, links, and leak hygiene passed\n'
